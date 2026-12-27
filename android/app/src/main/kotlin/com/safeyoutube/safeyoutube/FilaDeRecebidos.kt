package com.safeyoutube.safeyoutube

import android.content.Context
import org.json.JSONObject
import java.io.File
import java.util.UUID

/**
 * Links que chegaram pelo "Compartilhar" do Android e ainda esperam o pai.
 *
 * Mora num arquivo próprio, fora do banco do Drift, de propósito: quem grava
 * aqui é a [ReceberCompartilhamentoActivity], que não sobe o Flutter, e o
 * banco só é aberto pelo lado Dart. Também não é catálogo — nada daqui vira
 * vídeo, permissão ou fonte antes de um adulto tocar em "Liberar" dentro da
 * área de pais (docs/compartilhar-do-youtube.md, §1).
 *
 * Uma linha JSON por LINK, não por compartilhamento: uma mensagem do WhatsApp
 * com três links vira três linhas, e o pai pode liberar uma e descartar as
 * outras sem que a decisão de uma arraste as demais.
 *
 * A activity de compartilhar e a MainActivity rodam no mesmo processo, então
 * o `synchronized` basta para as duas não se atropelarem no arquivo.
 */
object FilaDeRecebidos {
    private const val ARQUIVO = "recebidos.jsonl"

    /** Acima disto, recusa. Ninguém compartilha 200 vídeos sem abrir o app. */
    const val LIMITE = 200

    /** Só o começo de um texto gigante é lido — um livro colado não é pedido. */
    private const val MAXIMO_DO_TEXTO = 16 * 1024
    private const val MAXIMO_DA_URL = 2048

    /**
     * Mesmo padrão de `LeitorDeLink.extrairLinks`, no Dart. Aqui ele só
     * separa um link por linha; quem decide se o link presta é o Dart.
     */
    private val urlNoTexto = Regex(
        """(?<![\w.-])(?:https?://)?(?:[a-z0-9-]+\.)*""" +
            """(?:youtube\.com|youtu\.be|youtube-nocookie\.com)/[^\s<>"“”‘’]*""",
        RegexOption.IGNORE_CASE,
    )
    private val pontuacaoNoFim = Regex("""[.,;:!?)\]}'…»]+$""")

    sealed class Resultado {
        data class Guardados(val quantos: Int) : Resultado()
        object JaEstavam : Resultado()
        object SemLink : Resultado()
        object Cheia : Resultado()
    }

    @Synchronized
    fun guardar(contexto: Context, texto: String, assunto: String?): Resultado {
        val links = urlNoTexto.findAll(texto.take(MAXIMO_DO_TEXTO))
            .map { it.value.replace(pontuacaoNoFim, "") }
            .filter { it.isNotEmpty() && it.length <= MAXIMO_DA_URL }
            .distinct()
            .toList()
        if (links.isEmpty()) return Resultado.SemLink

        val atuais = ler(contexto)
        val jaGuardados = atuais.map { it.getString("texto") }.toSet()
        val novos = links.filter { it !in jaGuardados }
        if (novos.isEmpty()) return Resultado.JaEstavam
        if (atuais.size + novos.size > LIMITE) return Resultado.Cheia

        // O assunto do compartilhamento (o título do vídeo, quando o app
        // manda) só vale se o texto tinha UM link — com vários, não dá para
        // saber de qual deles é.
        val titulo = assunto?.trim()?.takeIf { links.size == 1 && it.isNotEmpty() }
        val agora = System.currentTimeMillis()
        val linhas = atuais + novos.map { link ->
            JSONObject()
                .put("id", UUID.randomUUID().toString())
                .put("texto", link)
                .put("assunto", titulo ?: JSONObject.NULL)
                .put("recebidoEm", agora)
        }
        gravar(contexto, linhas)
        return Resultado.Guardados(novos.size)
    }

    /** Para o canal: o Dart recebe mapas simples, sem JSON no meio. */
    @Synchronized
    fun listar(contexto: Context): List<Map<String, Any?>> =
        ler(contexto).map { linha ->
            mapOf(
                "id" to linha.getString("id"),
                "texto" to linha.getString("texto"),
                "assunto" to linha.optString("assunto").takeIf {
                    !linha.isNull("assunto") && it.isNotEmpty()
                },
                "recebidoEm" to linha.optLong("recebidoEm"),
            )
        }

    @Synchronized
    fun esquecer(contexto: Context, ids: Collection<String>) {
        if (ids.isEmpty()) return
        val atuais = ler(contexto)
        val restantes = atuais.filter { it.getString("id") !in ids }
        if (restantes.size != atuais.size) gravar(contexto, restantes)
    }

    private fun arquivo(contexto: Context) = File(contexto.filesDir, ARQUIVO)

    /** Linha quebrada (app morto no meio de uma gravação antiga) é pulada. */
    private fun ler(contexto: Context): List<JSONObject> {
        val f = arquivo(contexto)
        if (!f.exists()) return emptyList()
        return f.readLines().mapNotNull { linha ->
            try {
                JSONObject(linha).takeIf { it.has("id") && it.has("texto") }
            } catch (_: Exception) {
                null
            }
        }
    }

    /** Grava num temporário e troca: nunca deixa o arquivo pela metade. */
    private fun gravar(contexto: Context, linhas: List<JSONObject>) {
        val destino = arquivo(contexto)
        val temporario = File(contexto.filesDir, "$ARQUIVO.tmp")
        temporario.writeText(
            linhas.joinToString(separator = "") { "${it}\n" },
        )
        if (!temporario.renameTo(destino)) {
            destino.delete()
            temporario.renameTo(destino)
        }
    }
}
