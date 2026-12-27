package com.safeyoutube.safeyoutube

import android.app.Activity
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.content.IntentFilter
import android.media.AudioManager
import android.os.Build
import android.os.Handler
import android.os.Looper
import android.view.KeyEvent

/**
 * Teto do volume de mídia enquanto um vídeo toca — o "Volume máximo" dos
 * ajustes.
 *
 * Quem liga e desliga é o Dart (`LimiteDeVolume`), ao entrar e sair da tela
 * do vídeo. Aqui fica só o que o Dart não alcança: o volume do aparelho e a
 * tecla física.
 *
 * Três portas por onde o volume sobe, e uma defesa para cada:
 *
 *  * **Tecla de volume**: [tecla] consome o "aumentar" antes do sistema e
 *    sobe um passo só se ainda couber debaixo do teto. Apertar mais não faz
 *    nada — nem um pico de meio segundo, que é o que sobraria se a tecla
 *    passasse e o volume fosse baixado depois.
 *  * **Barra de volume na tela** (arrastar o controle que aparece com a
 *    tecla, o painel de som, os botões de um fone Bluetooth): não passam por
 *    tecla nenhuma. O aviso de volume mudado do sistema chega na hora e o
 *    volume volta para o teto.
 *  * **Troca de saída** (fone plugado no meio do vídeo): o Android guarda um
 *    volume para cada saída, e o do fone pode estar alto. Não há aviso
 *    garantido para isso, então uma conferida a cada segundo cobre o resto.
 *
 * Só vale com o app na frente. Com a criança em outro app não há mais vídeo
 * nosso tocando, e segurar o volume dos outros seria abuso.
 */
class TravaDeVolume(private val activity: Activity) {
    private val audio = activity.getSystemService(Context.AUDIO_SERVICE) as AudioManager
    private val principal = Handler(Looper.getMainLooper())

    /** Índice máximo permitido no stream de mídia. `null` = sem trava. */
    private var teto: Int? = null
    private var naFrente = false
    private var vigiando = false

    private val aviso = object : BroadcastReceiver() {
        override fun onReceive(context: Context, intent: Intent) = baixarSePassou()
    }

    private val conferida = object : Runnable {
        override fun run() {
            baixarSePassou()
            principal.postDelayed(this, INTERVALO_MS)
        }
    }

    /**
     * Com volume fixo o Android ignora qualquer pedido de mudança — é o caso
     * de aparelhos que entregam o som a um receiver ou à TV, que tem o
     * próprio volume.
     */
    val limitavel: Boolean
        get() = !audio.isVolumeFixed

    fun travar(percentual: Int) {
        if (!limitavel) return
        val maximo = audio.getStreamMaxVolume(STREAM)
        // Arredonda para baixo: com 15 passos, 50% vira 7 (47%), nunca 8
        // (53%). O teto prometido ao pai não pode ser passado. E nunca zero:
        // 10% num aparelho de poucos passos não pode virar mudo.
        teto = (maximo * percentual / 100).coerceIn(1, maximo)
        // Sem vídeo tocando ainda, a tecla mexeria no volume da campainha.
        activity.volumeControlStream = STREAM
        baixarSePassou()
        if (naFrente) vigiar()
    }

    /**
     * Põe o volume de mídia em [percentual] agora, arredondando para baixo
     * como o [travar]. É o controle por perto: o pai mudou o volume máximo
     * pelo celular e quer ouvir o tablet naquele volume, mais alto num lugar
     * barulhento ou mais baixo num silencioso, sem a criança apertar nada.
     */
    fun colocar(percentual: Int) {
        if (!limitavel) return
        val maximo = audio.getStreamMaxVolume(STREAM)
        val indice = (maximo * percentual / 100).coerceIn(1, maximo)
        seguro { audio.setStreamVolume(STREAM, indice, 0) }
    }

    fun soltar() {
        teto = null
        activity.volumeControlStream = AudioManager.USE_DEFAULT_STREAM_TYPE
        pararDeVigiar()
    }

    fun aoVoltarParaFrente() {
        naFrente = true
        if (teto == null) return
        // Fora do app o volume pode ter subido à vontade.
        baixarSePassou()
        vigiar()
    }

    fun aoSairDaFrente() {
        naFrente = false
        pararDeVigiar()
    }

    /** `true` = a tecla foi tratada aqui e não segue para o sistema. */
    fun tecla(evento: KeyEvent): Boolean {
        val limite = teto ?: return false
        if (evento.keyCode != KeyEvent.KEYCODE_VOLUME_UP) return false
        // O soltar da tecla também é consumido: deixar só ele passar faria o
        // sistema tratar uma tecla que nunca começou.
        if (evento.action == KeyEvent.ACTION_DOWN) {
            val direcao = if (audio.getStreamVolume(STREAM) < limite) {
                AudioManager.ADJUST_RAISE
            } else {
                // Mostra a barra parada no teto: sem resposta nenhuma, a
                // tecla pareceria quebrada.
                AudioManager.ADJUST_SAME
            }
            seguro { audio.adjustStreamVolume(STREAM, direcao, AudioManager.FLAG_SHOW_UI) }
            baixarSePassou()
        }
        return true
    }

    private fun baixarSePassou() {
        val limite = teto ?: return
        seguro {
            if (audio.getStreamVolume(STREAM) > limite) {
                audio.setStreamVolume(STREAM, limite, 0)
            }
        }
    }

    private fun vigiar() {
        if (vigiando) return
        vigiando = true
        val filtro = IntentFilter(ACAO_VOLUME_MUDOU)
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
            // O aviso vem do sistema, que entrega mesmo a quem não é
            // exportado. Exportar só abriria a porta para outro app.
            activity.registerReceiver(aviso, filtro, Context.RECEIVER_NOT_EXPORTED)
        } else {
            activity.registerReceiver(aviso, filtro)
        }
        principal.postDelayed(conferida, INTERVALO_MS)
    }

    private fun pararDeVigiar() {
        if (!vigiando) return
        vigiando = false
        activity.unregisterReceiver(aviso)
        principal.removeCallbacks(conferida)
    }

    /**
     * Alguns aparelhos recusam mudar volume em certos modos (não perturbe,
     * chamada em curso) com `SecurityException`. Não conseguir baixar o
     * volume uma vez não pode derrubar o vídeo — a próxima conferida tenta
     * de novo.
     */
    private inline fun seguro(acao: () -> Unit) {
        try {
            acao()
        } catch (recusa: SecurityException) {
            // Fica para a próxima conferida.
        }
    }

    private companion object {
        const val STREAM = AudioManager.STREAM_MUSIC
        const val INTERVALO_MS = 1000L

        /**
         * Não está na API pública, mas é o aviso que o próprio sistema manda
         * a cada mudança de volume, de qualquer origem, desde sempre.
         */
        const val ACAO_VOLUME_MUDOU = "android.media.VOLUME_CHANGED_ACTION"
    }
}
