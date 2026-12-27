package com.safeyoutube.safeyoutube

import android.app.Activity
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.content.pm.ResolveInfo
import android.graphics.Bitmap
import android.graphics.Canvas
import android.graphics.drawable.Drawable
import android.net.Uri
import android.os.Build
import android.os.Handler
import android.os.Looper
import android.provider.MediaStore
import android.provider.Settings
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodChannel
import java.io.ByteArrayOutputStream
import java.text.Collator
import java.util.concurrent.Executors

/**
 * Os apps instalados que o pai pode liberar para a criança, e quem os abre.
 *
 * "App" aqui é o que aparece na gaveta de apps do Android: tem uma atividade
 * MAIN/LAUNCHER. É também o que o manifesto declara em `<queries>` — sem
 * isso, do Android 11 em diante a lista volta quase vazia.
 *
 * Ficam de fora o próprio Burrow e as portas que só os pais usam: a Play
 * Store e os ajustes do Android. Liberar uma delas para a criança desfaria a
 * tela inicial inteira, e é por isso que nem aparecem para escolher.
 *
 * A câmera e a galeria são reconhecidas pelo Android, não pelo nome: é
 * câmera quem atende "tirar foto", e galeria quem se declara galeria. Vão
 * para a seção "Fotos" da home; o resto vai para "Jogos".
 *
 * Também é a porta dos pais para o resto do aparelho ([abrirComoPai]) e quem
 * repara nos apps instalados desde a última visita à área dos pais
 * ([novos]), para o pai decidir se a criança pode usar.
 */
class AppsDoAparelho(
    private val activity: Activity,
    private val ehTv: () -> Boolean,
) {
    private val preferencias by lazy {
        activity.getSharedPreferences("apps_do_aparelho", Context.MODE_PRIVATE)
    }

    // Desenhar e comprimir dezenas de ícones leva tempo: fora da thread da
    // tela, uma por vez.
    private val trabalho = Executors.newSingleThreadExecutor()
    private val principal = Handler(Looper.getMainLooper())

    fun conectar(mensageiro: BinaryMessenger) {
        MethodChannel(mensageiro, "safeyoutube/apps").setMethodCallHandler { chamada, resposta ->
            when (chamada.method) {
                // Na TV não há gaveta de apps para a criança: a home fica só
                // com os vídeos, e os ajustes nem oferecem a escolha.
                "disponivel" -> resposta.success(!ehTv())
                "listar" -> {
                    if (ehTv()) return@setMethodCallHandler resposta.success(emptyList<Any>())
                    val pacotes = chamada.argument<List<String>>("pacotes")?.toSet()
                    val lado = chamada.argument<Int>("lado") ?: 144
                    emSegundoPlano(resposta) { listar(pacotes, lado) }
                }
                "abrir" -> resposta.success(abrir(chamada.argument<String>("pacote")))
                "temLoja" -> resposta.success(
                    activity.packageManager.getLaunchIntentForPackage(LOJA) != null,
                )
                "abrirComoPai" -> resposta.success(
                    abrirComoPai(chamada.argument("porta"), chamada.argument("pacote")),
                )
                "novos" -> {
                    if (ehTv()) return@setMethodCallHandler resposta.success(emptyList<Any>())
                    val lado = chamada.argument<Int>("lado") ?: 144
                    emSegundoPlano(resposta) { novos(lado) }
                }
                "esquecerNovo" -> {
                    val pacote = chamada.argument<String>("pacote")
                    if (pacote != null) guardarPendentes(pendentes() - pacote)
                    resposta.success(null)
                }
                else -> resposta.notImplemented()
            }
        }
    }

    /**
     * Os apps da gaveta, em ordem alfabética. [so] limita aos pacotes pedidos
     * — a home só precisa dos liberados, e só deles desenha o ícone. [lado] é
     * o tamanho do ícone em pixels: grande na home, menor na lista do pai.
     */
    private fun listar(so: Set<String>?, lado: Int): List<Map<String, Any?>> {
        val pm = activity.packageManager
        val lancaveis = pm.queryIntentActivities(
            Intent(Intent.ACTION_MAIN).addCategory(Intent.CATEGORY_LAUNCHER),
            0,
        )
        val deFora = portasDosPais(pm) + activity.packageName
        val cameras = pacotesQueAtendem(pm, Intent(MediaStore.INTENT_ACTION_STILL_IMAGE_CAMERA))
        val galerias = pacotesQueAtendem(
            pm,
            Intent.makeMainSelectorActivity(Intent.ACTION_MAIN, Intent.CATEGORY_APP_GALLERY),
        )

        val porPacote = linkedMapOf<String, ResolveInfo>()
        for (info in lancaveis) {
            val pacote = info.activityInfo.packageName
            if (pacote in deFora) continue
            if (so != null && pacote !in so) continue
            // Um app com dois ícones na gaveta entra uma vez só: a criança
            // libera o app, não a atividade.
            porPacote.putIfAbsent(pacote, info)
        }

        val ordem = Collator.getInstance()
        return porPacote.values
            .map { info -> info to info.loadLabel(pm).toString() }
            .sortedWith { a, b -> ordem.compare(a.second, b.second) }
            .map { (info, nome) ->
                val pacote = info.activityInfo.packageName
                mapOf(
                    "pacote" to pacote,
                    "nome" to nome,
                    "tipo" to when (pacote) {
                        in cameras -> "camera"
                        in galerias -> "galeria"
                        else -> "jogo"
                    },
                    "icone" to png(info.loadIcon(pm), lado),
                )
            }
    }

    private fun emSegundoPlano(resposta: MethodChannel.Result, tarefa: () -> Any) {
        trabalho.execute {
            val resultado = try {
                tarefa()
            } catch (erro: Exception) {
                principal.post { resposta.error("apps", erro.message, null) }
                return@execute
            }
            principal.post { resposta.success(resultado) }
        }
    }

    /**
     * Abre, para o pai, a Play Store (`porta` = "loja"), os ajustes do Android
     * ("ajustes"), a chave do "Acesso ao uso" ("acessoAoUso") ou qualquer app
     * ([pacote]).
     *
     * Fora dos apps recentes, de propósito: com o Burrow como tela inicial, o
     * botão de recentes é o outro caminho da criança para fora. Uma Play
     * Store que o pai deixou aberta ficaria lá, a um toque dela.
     *
     * `CLEAR_TASK` porque o "fora dos recentes" só vale para quem abre a
     * tarefa: sem ele, uma tarefa antiga do mesmo app (aberta antes de o
     * Burrow ser a tela inicial) voltaria para a frente com o lugar dela
     * nos recentes.
     */
    private fun abrirComoPai(porta: String?, pacote: String?): Boolean {
        val pm = activity.packageManager
        if (porta == "acessoAoUso") return abrirAcessoAoUso()
        val intencao = when (porta) {
            "loja" -> pm.getLaunchIntentForPackage(LOJA)
            "ajustes" -> Intent(Settings.ACTION_SETTINGS)
            else -> pacote?.let { pm.getLaunchIntentForPackage(it) }
        } ?: return false
        return iniciar(comoPai(intencao))
    }

    /**
     * A chave do Burrow em "Acesso ao uso" (`VoltaAoBurrow.podeVigiar`). Do
     * Android 10 em diante dá para cair direto nela; antes, e onde o
     * fabricante não oferece, vai a lista inteira, e o pai acha o Burrow.
     */
    private fun abrirAcessoAoUso(): Boolean {
        val direto = Intent(Settings.ACTION_USAGE_ACCESS_SETTINGS)
            .setData(Uri.fromParts("package", activity.packageName, null))
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q && iniciar(comoPai(direto))) return true
        return iniciar(comoPai(Intent(Settings.ACTION_USAGE_ACCESS_SETTINGS)))
    }

    private fun comoPai(intencao: Intent): Intent = intencao.addFlags(
        Intent.FLAG_ACTIVITY_NEW_TASK or
            Intent.FLAG_ACTIVITY_CLEAR_TASK or
            Intent.FLAG_ACTIVITY_EXCLUDE_FROM_RECENTS,
    )

    /**
     * Os apps instalados desde a última vez que o pai olhou, e que ele ainda
     * não decidiu se a criança usa.
     *
     * "Desde quando" fica guardado aqui, e não na memória do Dart: instalar
     * um jogo grande pela Play Store pode tirar o Burrow da memória, e a
     * pergunta não pode morrer junto. Na primeira vez, só marca o momento —
     * o que já estava instalado antes não vira pergunta.
     *
     * Os apps ficam pendentes até o pai decidir ([esquecerNovo] no canal),
     * mesmo que ele saia da área dos pais sem responder.
     */
    private fun novos(lado: Int): List<Map<String, Any?>> {
        val agora = System.currentTimeMillis()
        val desde = preferencias.getLong(VISTOS_ATE, -1L)
        preferencias.edit().putLong(VISTOS_ATE, agora).apply()
        if (desde < 0) return emptyList()

        val pm = activity.packageManager
        val recemInstalados = pm.queryIntentActivities(
            Intent(Intent.ACTION_MAIN).addCategory(Intent.CATEGORY_LAUNCHER),
            0,
        ).map { it.activityInfo.packageName }.toSet().filter { pacote ->
            val instaladoEm = try {
                infoDoPacote(pm, pacote).firstInstallTime
            } catch (erro: PackageManager.NameNotFoundException) {
                return@filter false
            }
            instaladoEm > desde
        }
        val pendentes = pendentes() + recemInstalados
        // Só os que continuam instalados; o desinstalado sai da fila.
        val apps = listar(pendentes, lado)
        guardarPendentes(apps.map { it["pacote"] as String }.toSet())
        return apps
    }

    private fun pendentes(): Set<String> =
        preferencias.getStringSet(PENDENTES, emptySet())?.toSet() ?: emptySet()

    // Um conjunto novo a cada vez: o Android não grava de novo o mesmo
    // objeto que devolveu no getStringSet.
    private fun guardarPendentes(pacotes: Set<String>) {
        preferencias.edit().putStringSet(PENDENTES, HashSet(pacotes)).apply()
    }

    private fun infoDoPacote(pm: PackageManager, pacote: String) =
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
            pm.getPackageInfo(pacote, PackageManager.PackageInfoFlags.of(0))
        } else {
            @Suppress("DEPRECATION")
            pm.getPackageInfo(pacote, 0)
        }

    /** Abre o app por cima do Burrow, numa tarefa dele. */
    private fun abrir(pacote: String?): Boolean {
        if (pacote == null) return false
        val intencao = activity.packageManager.getLaunchIntentForPackage(pacote) ?: return false
        return iniciar(intencao.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK))
    }

    private fun iniciar(intencao: Intent): Boolean = try {
        activity.startActivity(intencao)
        true
    } catch (erro: Exception) {
        // Desinstalado entre a lista e o toque, ou desativado pelo sistema.
        false
    }


    /**
     * O ícone em PNG, num quadrado de [lado] pixels. Ícones adaptáveis saem
     * com a forma do próprio aparelho, como na gaveta.
     */
    private fun png(icone: Drawable, lado: Int): ByteArray {
        val bitmap = Bitmap.createBitmap(lado, lado, Bitmap.Config.ARGB_8888)
        val tela = Canvas(bitmap)
        icone.setBounds(0, 0, lado, lado)
        icone.draw(tela)
        val saida = ByteArrayOutputStream()
        bitmap.compress(Bitmap.CompressFormat.PNG, 100, saida)
        bitmap.recycle()
        return saida.toByteArray()
    }

    companion object {
        private const val LOJA = "com.android.vending"

        /**
         * A Play Store e os ajustes do Android, onde quer que morem. Nunca
         * vão para a criança, e a vigia (`VoltaAoBurrow.naFrente`) os barra
         * mesmo onde não têm ícone na gaveta.
         */
        fun portasDosPais(pm: PackageManager): Set<String> =
            setOf(LOJA) + pacotesQueAtendem(pm, Intent(Settings.ACTION_SETTINGS))

        private fun pacotesQueAtendem(pm: PackageManager, intencao: Intent): Set<String> =
            pm.queryIntentActivities(intencao, 0).map { it.activityInfo.packageName }.toSet()

        private const val VISTOS_ATE = "vistosAte"
        private const val PENDENTES = "pendentes"
    }
}
