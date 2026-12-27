package com.safeyoutube.safeyoutube

import android.content.Context
import android.content.res.Configuration
import java.util.Locale

/**
 * A língua que o pai escolheu nos Ajustes do app, para os textos nativos.
 *
 * O Flutter conta cada escolha pelo canal `safeyoutube/dispositivo`
 * (lib/l10n/lingua_do_android.dart). Quem mostra texto sem o Flutter — os
 * avisos do [ReceberCompartilhamentoActivity] — usa [aplicar] para falar a
 * mesma língua do app. Sem escolha, nada muda: o Android acha sozinho a do
 * aparelho, ou o inglês de `values/`, como o Flutter.
 */
object LinguaDoApp {
    private const val ARQUIVO = "lingua_do_app"
    private const val CHAVE = "codigo"

    /** [codigo] `null` apaga a escolha: volta a valer a do aparelho. */
    fun guardar(contexto: Context, codigo: String?) {
        val editor = contexto.getSharedPreferences(ARQUIVO, Context.MODE_PRIVATE).edit()
        if (codigo == null) editor.remove(CHAVE) else editor.putString(CHAVE, codigo)
        editor.apply()
    }

    /** O [base] com a língua escolhida no app, se houver uma. */
    fun aplicar(base: Context): Context {
        val codigo = base.getSharedPreferences(ARQUIVO, Context.MODE_PRIVATE)
            .getString(CHAVE, null) ?: return base
        val locale = Locale.forLanguageTag(codigo)
        val configuracao = Configuration(base.resources.configuration)
        configuracao.setLocale(locale)
        configuracao.setLayoutDirection(locale)
        return base.createConfigurationContext(configuracao)
    }
}
