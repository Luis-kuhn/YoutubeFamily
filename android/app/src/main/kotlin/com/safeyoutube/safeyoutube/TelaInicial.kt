package com.safeyoutube.safeyoutube

import android.app.Activity
import android.app.ActivityManager
import android.app.role.RoleManager
import android.content.ComponentName
import android.content.Intent
import android.content.pm.PackageManager
import android.os.Build
import android.provider.Settings
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodChannel

/**
 * O Burrow como tela inicial do aparelho — o "Usar como tela inicial" dos
 * ajustes.
 *
 * O botão de início sempre volta ao Burrow, o Voltar na primeira tela não sai
 * dele, e o que não está no Burrow (ajustes do Android, Play Store, os outros
 * apps) some da vista da criança sem deixar de existir. Quem chegar a um deles
 * por outro caminho — a cortina de notificações, um anúncio dentro do jogo —
 * é trazido de volta, se o pai deu ao Burrow o "Acesso ao uso"
 * (`VoltaAoBurrow.naFrente`, `ForaDoBurrow` no Dart). Prender a criança no
 * Burrow, sem jogo nenhum, é outra coisa (a "Trava no Burrow").
 *
 * Quem decide é o pai, aparelho por aparelho: o apelido `TelaInicialDoAparelho`
 * do manifesto nasce desligado, e só este código o liga. O celular do pai, onde
 * ninguém liga, continua com a tela inicial dele, e o Burrow nem aparece na
 * lista de telas iniciais de lá. A escolha mora no próprio Android (o apelido
 * ligado e o papel de tela inicial), não no banco: é por isso que a troca de
 * catálogo entre aparelhos nunca a leva junto.
 *
 * Um Flutter só, sempre. Aberto pelo ícone, o app é uma tarefa comum; aberto
 * pelo botão de início, o Android cria outra instância, na tarefa da tela
 * inicial. As duas vivas ao mesmo tempo seriam dois motores com o mesmo banco
 * aberto — um não veria o que o outro grava. Por isso [aoAbrir]: a instância
 * da tela inicial fecha as outras, e uma aberta pelo ícone com o Burrow já
 * sendo a tela inicial cede a vez em vez de abrir uma segunda. Ao deixar de
 * ser tela inicial, a instância dela sai junto ([desligar]).
 *
 * Quem fecha é a instância NOVA, e não a antiga ao receber o "sim" da caixa
 * do Android, porque no Android 16 (conferido no emulador) o próprio sistema
 * abre a tela inicial nova assim que o pai confirma. A antiga vai para o fundo
 * e só receberia a resposta se alguém voltasse a ela.
 */
class TelaInicial(
    private val activity: Activity,
    private val ehTv: () -> Boolean,
    private val travadoNoApp: () -> Boolean,
) {
    private val apelido = ComponentName(
        activity,
        "${MainActivity::class.java.name.substringBeforeLast('.')}.TelaInicialDoAparelho",
    )

    private var canal: MethodChannel? = null

    /** A resposta ao Dart que espera a caixa "Usar como tela inicial?". */
    private var pedidoPendente: MethodChannel.Result? = null

    /**
     * Abriu os ajustes de tela inicial do Android (antes do Android 10, ou sem
     * a caixa do sistema). A resposta chega na volta para o app.
     */
    private var esperandoOsAjustes = false

    /**
     * Se ESTA instância é a da tela inicial — aberta pelo botão de início ou
     * pelo aparelho ligando. Lida no `onCreate`: o `intent` da criação não
     * muda depois.
     */
    val abertaComoTelaInicial: Boolean =
        activity.intent?.hasCategory(Intent.CATEGORY_HOME) == true

    /** A TV fica de fora: o Fire OS não deixa trocar a tela inicial. */
    private val disponivel: Boolean
        get() = !ehTv()

    private val apelidoLigado: Boolean
        get() = activity.packageManager.getComponentEnabledSetting(apelido) ==
            PackageManager.COMPONENT_ENABLED_STATE_ENABLED

    /** Se o Burrow é a tela inicial do aparelho agora. */
    val ehATelaInicial: Boolean
        get() {
            if (!apelidoLigado) return false
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
                val papeis = activity.getSystemService(RoleManager::class.java)
                if (papeis != null && papeis.isRoleAvailable(RoleManager.ROLE_HOME)) {
                    return papeis.isRoleHeld(RoleManager.ROLE_HOME)
                }
            }
            val quem = activity.packageManager.resolveActivity(
                intencaoDeInicio(),
                PackageManager.MATCH_DEFAULT_ONLY,
            )
            return quem?.activityInfo?.packageName == activity.packageName
        }

    /**
     * Chamar no `onCreate`: garante um Burrow só. A instância da tela inicial
     * fecha as tarefas que o ícone tenha aberto antes; uma aberta pelo ícone,
     * com o Burrow já sendo a tela inicial, vai para ela e se fecha.
     */
    fun aoAbrir() {
        if (abertaComoTelaInicial) {
            fecharAsOutrasTarefas()
        } else if (disponivel && ehATelaInicial) {
            entrarComoTelaInicial()
        }
    }

    /**
     * Só as tarefas cuja base é a MainActivity: a do "Compartilhar"
     * (`ReceberCompartilhamentoActivity`) tem tarefa própria e se fecha
     * sozinha.
     */
    private fun fecharAsOutrasTarefas() {
        val atividades = activity.getSystemService(ActivityManager::class.java) ?: return
        val principal = MainActivity::class.java.name
        for (tarefa in atividades.appTasks) {
            val info = try {
                tarefa.taskInfo
            } catch (_: IllegalArgumentException) {
                continue // já fechou
            }
            val id = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
                info.taskId
            } else {
                @Suppress("DEPRECATION")
                info.persistentId
            }
            if (id == activity.taskId) continue
            // Tarefa sem processo (o app foi atualizado ou morto) não tem
            // activity de base, só a intenção que a abriu.
            val base = info.baseActivity?.className ?: info.baseIntent?.component?.className
            if (base != principal && base != apelido.className) continue
            try {
                tarefa.finishAndRemoveTask()
            } catch (_: Exception) {
            }
        }
    }

    /** Chamar no `configureFlutterEngine`. */
    fun conectar(mensageiro: BinaryMessenger) {
        canal = MethodChannel(mensageiro, NOME_DO_CANAL).also {
            it.setMethodCallHandler { chamada, resposta ->
                when (chamada.method) {
                    "situacao" -> resposta.success(situacao())
                    "ligar" -> ligar(resposta)
                    "desligar" -> {
                        desligar()
                        resposta.success(null)
                    }
                    else -> resposta.notImplemented()
                }
            }
        }
    }

    /**
     * O botão de início, com o Burrow já sendo a tela inicial: o Android
     * entrega a intenção de volta para esta instância em vez de criar outra.
     * Quem decide para onde a criança vai é o Dart.
     *
     * `naFrente` separa os dois toques que um launcher trata diferente: com o
     * Burrow já na tela, o botão leva à página principal; voltando de um jogo,
     * a criança reencontra a seção de onde saiu. O mesmo critério do
     * Launcher3: a janela já tem o foco quando a intenção chega.
     */
    fun aoReceberIntencao(intencao: Intent) {
        if (intencao.hasCategory(Intent.CATEGORY_HOME)) {
            canal?.invokeMethod("botaoHome", mapOf("naFrente" to activity.hasWindowFocus()))
        }
    }

    /** A resposta da caixa do sistema. Devolve se o pedido era nosso. */
    fun aoReceberResultado(codigo: Int): Boolean {
        if (codigo != PEDIDO_DO_PAPEL) return false
        val resposta = pedidoPendente ?: return true
        pedidoPendente = null
        if (ehATelaInicial) {
            resposta.success("ligada")
            entrarComoTelaInicial()
        } else {
            // Disse não: o apelido volta a ficar desligado, para o Burrow não
            // ficar na lista de telas iniciais de um aparelho que não o quer.
            ligarApelido(false)
            resposta.success("recusada")
        }
        return true
    }

    /** Chamar no `onResume`: é a volta dos ajustes de tela inicial. */
    fun aoVoltarParaFrente() {
        if (!esperandoOsAjustes) return
        esperandoOsAjustes = false
        if (ehATelaInicial) {
            entrarComoTelaInicial()
        } else {
            ligarApelido(false)
        }
    }

    private fun situacao(): String = when {
        !disponivel -> "indisponivel"
        ehATelaInicial -> "ligada"
        else -> "desligada"
    }

    private fun ligar(resposta: MethodChannel.Result) {
        if (!disponivel) return resposta.success("indisponivel")
        if (ehATelaInicial) return resposta.success("ligada")
        // Fixado na tela, o Android não abre a caixa de outro app por cima — a
        // pergunta nunca apareceria.
        if (travadoNoApp()) return resposta.success("travado")

        ligarApelido(true)
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
            val papeis = activity.getSystemService(RoleManager::class.java)
            if (papeis != null && papeis.isRoleAvailable(RoleManager.ROLE_HOME)) {
                // Um pedido por vez: um toque duplo no botão não pode deixar
                // uma resposta sem dono.
                pedidoPendente?.success("recusada")
                pedidoPendente = resposta
                try {
                    activity.startActivityForResult(
                        papeis.createRequestRoleIntent(RoleManager.ROLE_HOME),
                        PEDIDO_DO_PAPEL,
                    )
                    return
                } catch (_: Exception) {
                    pedidoPendente = null
                }
            }
        }
        abrirOsAjustes(resposta)
    }

    /**
     * Antes do Android 10 não há caixa: o pai escolhe o Burrow na lista de
     * telas iniciais dos ajustes do Android, e a volta para o app conta o
     * resultado ([aoVoltarParaFrente]).
     */
    private fun abrirOsAjustes(resposta: MethodChannel.Result) {
        try {
            activity.startActivity(Intent(Settings.ACTION_HOME_SETTINGS))
            esperandoOsAjustes = true
            resposta.success("ajustes")
        } catch (_: Exception) {
            ligarApelido(false)
            resposta.success("recusada")
        }
    }

    /**
     * Devolve o aparelho à tela inicial de antes. Aberta como tela inicial,
     * esta instância sai junto e leva o pai até a outra — ficar no fundo a
     * deixaria viva ao lado da que o ícone abriria depois.
     */
    private fun desligar() {
        ligarApelido(false)
        if (!abertaComoTelaInicial) return
        try {
            activity.startActivity(intencaoDeInicio())
            activity.finishAndRemoveTask()
        } catch (_: Exception) {
            // Nenhuma outra tela inicial (não acontece num aparelho de
            // verdade). Fica onde está: sair daqui seria cair no nada.
        }
    }

    /**
     * Cede a vez para a instância da tela inicial, que o Android cria ao
     * receber a intenção de início. Aberta pelo ícone, esta fecha; a nova abre
     * com a abertura do coelho, e é ela que o botão de início vai achar.
     */
    private fun entrarComoTelaInicial() {
        if (abertaComoTelaInicial) return
        try {
            activity.startActivity(intencaoDeInicio())
            activity.finishAndRemoveTask()
        } catch (_: Exception) {
            // Sem a instância nova, esta continua sendo o app. O botão de
            // início cria a outra na primeira vez.
        }
    }

    private fun ligarApelido(ligado: Boolean) {
        activity.packageManager.setComponentEnabledSetting(
            apelido,
            if (ligado) {
                PackageManager.COMPONENT_ENABLED_STATE_ENABLED
            } else {
                PackageManager.COMPONENT_ENABLED_STATE_DISABLED
            },
            PackageManager.DONT_KILL_APP,
        )
    }

    private fun intencaoDeInicio() = Intent(Intent.ACTION_MAIN)
        .addCategory(Intent.CATEGORY_HOME)
        .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)

    private companion object {
        const val NOME_DO_CANAL = "safeyoutube/tela_inicial"
        const val PEDIDO_DO_PAPEL = 4701
    }
}
