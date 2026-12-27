package com.safeyoutube.safeyoutube

import android.app.Activity
import android.app.AppOpsManager
import android.app.KeyguardManager
import android.app.usage.UsageEvents
import android.app.usage.UsageStatsManager
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.content.IntentFilter
import android.content.pm.PackageManager
import android.media.AudioManager
import android.os.Build
import android.os.PowerManager
import android.os.Process
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodChannel

/**
 * Traz o Burrow de volta para a frente quando a criança está num jogo e o
 * tempo acaba, quando o pai pausa pelo celular, ou quando ela chega a um app
 * que o pai não liberou. Quem decide quando é o Dart (`ForaDoBurrow`); aqui
 * ficam só as chamadas ao sistema.
 *
 * Um app comum não fecha outro app, e do Android 10 em diante nem abre tela
 * estando no fundo. A tela inicial padrão pode: o Android sempre a deixa
 * abrir, porque é o que o botão de início faz. Trazer o Burrow é isto mesmo,
 * apertar o início por ela, e o jogo vai para o fundo como iria pelo botão.
 *
 * Por isso só funciona com o Burrow sendo a tela inicial. No aparelho em que
 * ele é um app comum (o celular do pai), [trazer] não faz nada, e nem deve:
 * ali o Burrow se abriria por cima do que o pai estivesse usando.
 *
 * E não traz:
 *  * com a tela apagada ou travada: o Burrow abriria atrás da tela de
 *    bloqueio. O Dart tenta de novo, e a tela acesa resolve;
 *  * no meio de uma ligação, nem com o telefone tocando. Quem diz é o modo
 *    do áudio, que não pede permissão nenhuma e cobre também as chamadas de
 *    vídeo dos apps de mensagem. Cortar a ligação do avô não é papel do
 *    tempo de tela; acabada a ligação, o Dart tenta de novo.
 *
 * Saber QUAL app está na tela ([naFrente]) é outra coisa: o Android só conta
 * a quem tem o "Acesso ao uso", que o pai liga nos ajustes do Android. Sem
 * ele, o tempo e a pausa continuam valendo, e os apps não liberados não.
 */
class VoltaAoBurrow(
    private val activity: Activity,
    private val ehATelaInicial: () -> Boolean,
) {
    private val energia = activity.getSystemService(Context.POWER_SERVICE) as PowerManager
    private val tela = activity.getSystemService(Context.KEYGUARD_SERVICE) as KeyguardManager
    private val audio = activity.getSystemService(Context.AUDIO_SERVICE) as AudioManager
    private val uso = activity.getSystemService(Context.USAGE_STATS_SERVICE) as UsageStatsManager
    private val operacoes = activity.getSystemService(Context.APP_OPS_SERVICE) as AppOpsManager

    /** Até onde os eventos de uso já foram lidos, em milissegundos de relógio. */
    private var lidoAte = 0L

    /** O último app que os eventos de uso puseram na frente. */
    private var ultimoNaFrente: String? = null

    /** Se cada pacote é barrável. Não muda enquanto ele existir. */
    private val barravel = HashMap<String, Boolean>()

    /** A Play Store e os ajustes do Android: barráveis sempre. */
    private val portasDosPais by lazy { AppsDoAparelho.portasDosPais(activity.packageManager) }

    fun conectar(mensageiro: BinaryMessenger) {
        ouvirATelaApagar(activity.applicationContext)
        MethodChannel(mensageiro, "safeyoutube/volta").setMethodCallHandler { chamada, resposta ->
            when (chamada.method) {
                "telaEmUso" -> resposta.success(telaEmUso())
                "trazer" -> resposta.success(trazer())
                "podeVigiar" -> resposta.success(podeVigiar())
                "naFrente" -> resposta.success(naFrente())
                "apagadas" -> resposta.success(apagadas)
                else -> resposta.notImplemented()
            }
        }
    }

    /** A tela acesa e destravada: é só esse tempo que conta como tela. */
    private fun telaEmUso(): Boolean = energia.isInteractive && !tela.isKeyguardLocked

    private fun emLigacao(): Boolean {
        val modo = audio.mode
        if (modo == AudioManager.MODE_IN_CALL ||
            modo == AudioManager.MODE_IN_COMMUNICATION ||
            modo == AudioManager.MODE_RINGTONE
        ) {
            return true
        }
        return Build.VERSION.SDK_INT >= Build.VERSION_CODES.R &&
            modo == AudioManager.MODE_CALL_SCREENING
    }

    /**
     * Devolve o que aconteceu, para o Dart saber se tenta de novo: "trouxe",
     * "naoEhTelaInicial", "telaApagada", "ligacao" ou "falhou".
     */
    private fun trazer(): String {
        if (!ehATelaInicial()) return "naoEhTelaInicial"
        if (!telaEmUso()) return "telaApagada"
        if (emLigacao()) return "ligacao"
        // A intenção do botão de início, presa ao Burrow: o Android a entrega
        // à instância da tela inicial (`TelaInicial.aoReceberIntencao`), que
        // leva a criança de volta à home do perfil.
        val inicio = Intent(Intent.ACTION_MAIN)
            .addCategory(Intent.CATEGORY_HOME)
            .setPackage(activity.packageName)
            .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
        return try {
            activity.startActivity(inicio)
            "trouxe"
        } catch (_: Exception) {
            "falhou"
        }
    }

    /**
     * Se o pai já ligou o Burrow em "Acesso ao uso" nos ajustes do Android.
     * É uma permissão especial: não há caixa de pedir, só a lista dos
     * ajustes, que a área dos pais abre (`AppsDoAparelho`, porta
     * "acessoAoUso").
     */
    private fun podeVigiar(): Boolean {
        val modo = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
            operacoes.unsafeCheckOpNoThrow(
                AppOpsManager.OPSTR_GET_USAGE_STATS,
                Process.myUid(),
                activity.packageName,
            )
        } else {
            @Suppress("DEPRECATION")
            operacoes.checkOpNoThrow(
                AppOpsManager.OPSTR_GET_USAGE_STATS,
                Process.myUid(),
                activity.packageName,
            )
        }
        // "Padrão" quer dizer que quem decide é a permissão comum, que alguns
        // fabricantes usam no lugar da operação.
        if (modo == AppOpsManager.MODE_DEFAULT) {
            return activity.checkSelfPermission(android.Manifest.permission.PACKAGE_USAGE_STATS) ==
                PackageManager.PERMISSION_GRANTED
        }
        return modo == AppOpsManager.MODE_ALLOWED
    }

    /**
     * O app na frente agora: `{pacote, barravel}`, ou `null` quando é o
     * próprio Burrow ou não há como saber (sem o "Acesso ao uso").
     *
     * O Android anota cada tela que vem para a frente. Lê só o que chegou
     * desde a última pergunta, com uma folga para anotação atrasada; o Dart
     * pergunta a cada fração de segundo enquanto a criança está fora.
     *
     * `barravel`: o app tem ícone na gaveta do Android — é o que a criança
     * usaria e o que o pai pode liberar, a mesma lista do "Escolher apps" —,
     * ou é a Play Store ou os ajustes do Android, que nem sempre têm ícone
     * (no emulador, a Play Store não tem) e nunca são da criança. O resto
     * são peças do sistema que aparecem POR CIMA de um app: o pedido de
     * permissão de um jogo, a escolha do "Compartilhar", a tela de apps
     * recentes da tela inicial antiga. Barrar essas quebraria o jogo
     * liberado; o app que se abrir a partir delas é julgado por si.
     */
    private fun naFrente(): Map<String, Any>? {
        if (!podeVigiar()) return null
        val agora = System.currentTimeMillis()
        val desde = if (lidoAte == 0L) agora - JANELA_INICIAL else lidoAte - FOLGA
        val eventos = try {
            uso.queryEvents(desde, agora)
        } catch (_: Exception) {
            null
        } ?: return null
        val evento = UsageEvents.Event()
        while (eventos.hasNextEvent()) {
            eventos.getNextEvent(evento)
            if (evento.eventType == VEIO_PARA_A_FRENTE) ultimoNaFrente = evento.packageName
        }
        lidoAte = agora
        val pacote = ultimoNaFrente ?: return null
        if (pacote == activity.packageName) return null
        val podeBarrar = barravel.getOrPut(pacote) {
            pacote in portasDosPais ||
                activity.packageManager.getLaunchIntentForPackage(pacote) != null
        }
        return mapOf("pacote" to pacote, "barravel" to podeBarrar)
    }

    private companion object {
        /** Na primeira pergunta, quanto para trás procurar quem está na frente. */
        const val JANELA_INICIAL = 10 * 60 * 1000L

        const val FOLGA = 2000L

        // O mesmo número, com nome novo do Android 10 em diante.
        @Suppress("DEPRECATION")
        val VEIO_PARA_A_FRENTE = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
            UsageEvents.Event.ACTIVITY_RESUMED
        } else {
            UsageEvents.Event.MOVE_TO_FOREGROUND
        }

        /**
         * Quantas vezes a tela apagou desde que o processo subiu. O Dart
         * compara antes e depois: o pai que abriu a Play Store e largou o
         * tablet não deixa a loja aberta para quem acender a tela em seguida.
         *
         * Por aviso do Android, e não perguntando de tempos em tempos: com a
         * tela apagada o processador dorme, e a pergunta seguinte já chegaria
         * com ela acesa de novo.
         */
        @Volatile
        var apagadas = 0

        private var ouvindo = false

        fun ouvirATelaApagar(contexto: Context) {
            if (ouvindo) return
            ouvindo = true
            val receptor = object : BroadcastReceiver() {
                override fun onReceive(contexto: Context, intencao: Intent) {
                    apagadas++
                }
            }
            val filtro = IntentFilter(Intent.ACTION_SCREEN_OFF)
            // Do processo inteiro, e não da activity: vive enquanto o
            // Burrow viver, que é o tempo em que há alguém para avisar.
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
                contexto.registerReceiver(receptor, filtro, Context.RECEIVER_NOT_EXPORTED)
            } else {
                contexto.registerReceiver(receptor, filtro)
            }
        }
    }
}
