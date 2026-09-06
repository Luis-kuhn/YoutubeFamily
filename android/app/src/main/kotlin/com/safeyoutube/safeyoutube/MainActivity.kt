package com.safeyoutube.safeyoutube

import android.app.UiModeManager
import android.content.Context
import android.content.pm.PackageManager
import android.content.res.Configuration
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private val canal = "safeyoutube/dispositivo"

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, canal)
            .setMethodCallHandler { chamada, resposta ->
                when (chamada.method) {
                    "ehTv" -> resposta.success(ehTv())
                    else -> resposta.notImplemented()
                }
            }
    }

    /**
     * Duas checagens porque nenhuma sozinha cobre a Fire TV com confiança.
     *
     * FEATURE_LEANBACK é o sinal canônico do Android TV, mas alguns Fire
     * Sticks antigos respondem melhor ao UiModeManager. Basta uma das duas
     * dizer que sim.
     */
    private fun ehTv(): Boolean {
        val temLeanback = packageManager.hasSystemFeature(PackageManager.FEATURE_LEANBACK)
        val uiMode = (getSystemService(Context.UI_MODE_SERVICE) as UiModeManager)
        val modoTelevisao = uiMode.currentModeType == Configuration.UI_MODE_TYPE_TELEVISION
        return temLeanback || modoTelevisao
    }
}
