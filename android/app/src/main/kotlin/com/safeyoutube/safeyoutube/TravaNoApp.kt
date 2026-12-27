package com.safeyoutube.safeyoutube

import android.app.Activity
import android.app.ActivityManager
import android.app.Application
import android.app.KeyguardManager
import android.content.Context
import android.os.Build
import android.os.Bundle
import android.os.PowerManager
import android.provider.Settings

/**
 * A "Trava no Burrow" dos ajustes: a fixação de tela do Android.
 *
 * Fixado, o app ocupa o aparelho. O botão de início e o de apps recentes
 * param de funcionar, a cortina de notificações não desce e nenhum outro app
 * abre por cima. Quem liga e desliga é o Dart (`TravaNoApp`); aqui ficam só
 * as chamadas ao sistema e o que o Dart não consegue ver.
 *
 * O limite que nenhum app passa: sem ser dono do aparelho (MDM), o Android
 * sempre deixa SOLTAR a fixação segurando Voltar e Visão geral, ou deslizando
 * para cima e segurando. O que impede a criança de fazer isso é a opção do
 * próprio Android de pedir a senha de tela para soltar — [pedeSenhaParaSoltar]
 * conta ao pai se ela está valendo.
 *
 * Cada [travar] mostra o pedido do sistema ("Fixar app?"): sem ser dono do
 * aparelho, não há como fixar sem um adulto confirmar.
 */
class TravaNoApp(
    private val activity: Activity,
    private val ehTv: () -> Boolean,
) : Application.ActivityLifecycleCallbacks {
    private val atividades =
        activity.getSystemService(Context.ACTIVITY_SERVICE) as ActivityManager
    private val tela =
        activity.getSystemService(Context.KEYGUARD_SERVICE) as KeyguardManager
    private val energia =
        activity.getSystemService(Context.POWER_SERVICE) as PowerManager

    private var naFrente = false

    /**
     * Se a última saída da frente foi a tela apagando ou o bloqueio do
     * aparelho subindo, e não alguém trocando de app.
     *
     * O Dart fixa o app de novo quando ele volta do fundo, mas não quando
     * volta do bloqueio. Soltar a fixação com a senha de tela tranca o
     * aparelho por um instante; sem esta distinção, o app voltaria da
     * senha pedindo para fixar outra vez na cara de quem acabou de soltar.
     */
    var voltouDoBloqueio = false
        private set

    /** Chamar no `onCreate`, antes do primeiro `onResume`. */
    fun acompanhar() {
        activity.application.registerActivityLifecycleCallbacks(this)
    }

    /**
     * A TV fica de fora: o Android TV e a Fire TV não têm o pedido de
     * fixação, e o botão de início do controle remoto não se deixa segurar.
     */
    val disponivel: Boolean
        get() = !ehTv()

    val travado: Boolean
        get() = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
            atividades.lockTaskModeState != ActivityManager.LOCK_TASK_MODE_NONE
        } else {
            @Suppress("DEPRECATION")
            atividades.isInLockTaskMode
        }

    /**
     * Pede ao sistema para fixar. Devolve se o pedido saiu — o pedido, não a
     * fixação: ela só acontece quando alguém confirma na caixa do sistema.
     *
     * Só com o app na frente. Fora dela, o Android mostraria a caixa por cima
     * do app que estiver aberto, e confirmar puxaria o Burrow para a frente.
     */
    fun travar(): Boolean {
        if (!disponivel || !naFrente) return false
        if (travado) return true
        return try {
            activity.startLockTask()
            true
        } catch (_: Exception) {
            false
        }
    }

    /**
     * Solta a fixação. Se a opção de pedir a senha para soltar estiver
     * ligada, o Android tranca o aparelho aqui também — mesmo o app pedindo.
     */
    fun soltar() {
        if (!travado) return
        try {
            activity.stopLockTask()
        } catch (_: Exception) {
            // Fixado por outro caminho (a tela de apps recentes, um MDM): não
            // é nosso para soltar. Quem fixou solta pelo mesmo caminho.
        }
    }

    /** Se o aparelho tem senha, PIN ou padrão na tela de bloqueio. */
    val temSenhaDeTela: Boolean
        get() = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
            tela.isDeviceSecure
        } else {
            tela.isKeyguardSecure
        }

    /**
     * Se soltar a fixação pede a senha de tela. `null` = o Android não deixou
     * ler a opção.
     *
     * A opção é `lock_to_app_exit_locked`, que não é pública. Quando ninguém
     * mexeu nela, o próprio Android a trata como ligada se houver senha de
     * tela — o mesmo padrão é usado aqui. E sem senha de tela ela não
     * protege nada: o aparelho tranca e qualquer um destranca.
     */
    val pedeSenhaParaSoltar: Boolean?
        get() {
            if (!temSenhaDeTela) return false
            return try {
                Settings.Secure.getInt(activity.contentResolver, OPCAO_PEDIR_SENHA, 1) != 0
            } catch (_: Exception) {
                null
            }
        }

    private fun ehEsta(outra: Activity) = outra === activity

    override fun onActivityResumed(outra: Activity) {
        if (ehEsta(outra)) naFrente = true
    }

    override fun onActivityPaused(outra: Activity) {
        if (ehEsta(outra)) naFrente = false
    }

    override fun onActivityStopped(outra: Activity) {
        if (!ehEsta(outra)) return
        // Duas checagens: a tela pode apagar segundos antes de o bloqueio
        // subir, e o bloqueio pode subir com a tela acesa (soltar a fixação).
        voltouDoBloqueio = tela.isKeyguardLocked || !energia.isInteractive
    }

    override fun onActivityStarted(outra: Activity) {}

    override fun onActivityCreated(outra: Activity, estado: Bundle?) {}

    override fun onActivitySaveInstanceState(outra: Activity, estado: Bundle) {}

    override fun onActivityDestroyed(outra: Activity) {
        if (ehEsta(outra)) activity.application.unregisterActivityLifecycleCallbacks(this)
    }

    private companion object {
        const val OPCAO_PEDIR_SENHA = "lock_to_app_exit_locked"
    }
}
