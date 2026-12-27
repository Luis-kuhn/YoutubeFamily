package com.safeyoutube.safeyoutube

import android.app.Activity
import android.content.Context
import android.content.Intent
import android.os.Bundle
import android.widget.Toast

/**
 * O destino do "Compartilhar" do Android: guarda o link e some.
 *
 * Não é a [MainActivity] de propósito (docs/compartilhar-do-youtube.md, §2).
 * Subir o Flutter aqui tocaria a abertura de seis segundos a cada link,
 * giraria o celular para paisagem no meio do YouTube (`sensorLandscape`) e,
 * com o app aberto no modo criança, poderia criar uma segunda instância
 * abrindo o mesmo SQLite. Esta activity não tem tela: lê o texto, grava em
 * [FilaDeRecebidos], mostra um aviso e fecha. Quem compartilhou continua
 * onde estava.
 *
 * Não pede PIN — é o passo que este recurso existe para tirar. Por isso
 * mesmo ela só GUARDA: o que chega aqui não fica visível para criança
 * nenhuma até um adulto liberar na área de pais.
 */
class ReceberCompartilhamentoActivity : Activity() {
    /** Os avisos na língua escolhida nos Ajustes do app — ver [LinguaDoApp]. */
    override fun attachBaseContext(base: Context) {
        super.attachBaseContext(LinguaDoApp.aplicar(base))
    }

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        receber(intent)
        finish()
    }

    private fun receber(intent: Intent?) {
        if (intent?.action != Intent.ACTION_SEND) return
        val texto = intent.getCharSequenceExtra(Intent.EXTRA_TEXT)?.toString()
        val assunto = intent.getCharSequenceExtra(Intent.EXTRA_SUBJECT)?.toString()

        // Os textos estão em res/values*/strings.xml, na língua do app: a do
        // aparelho, ou a que o pai escolheu nos Ajustes.
        val aviso = if (texto.isNullOrBlank()) {
            getString(R.string.recebido_sem_link)
        } else {
            when (val r = FilaDeRecebidos.guardar(applicationContext, texto, assunto)) {
                is FilaDeRecebidos.Resultado.Guardados ->
                    if (r.quantos == 1) {
                        getString(R.string.recebido_guardado)
                    } else {
                        resources.getQuantityString(
                            R.plurals.recebidos_guardados, r.quantos, r.quantos,
                        )
                    }
                FilaDeRecebidos.Resultado.JaEstavam ->
                    getString(R.string.recebido_ja_estava)
                FilaDeRecebidos.Resultado.SemLink ->
                    getString(R.string.recebido_sem_link)
                FilaDeRecebidos.Resultado.Cheia ->
                    getString(R.string.recebidos_cheia)
            }
        }
        Toast.makeText(applicationContext, aviso, Toast.LENGTH_LONG).show()
    }
}
