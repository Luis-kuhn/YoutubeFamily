package com.safeyoutube.safeyoutube

import android.app.UiModeManager
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.content.res.Configuration
import android.os.Build
import android.provider.Settings
import android.view.KeyEvent
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private val canal = "safeyoutube/dispositivo"
    private val travaDeVolume by lazy { TravaDeVolume(this) }
    private val travaNoApp by lazy { TravaNoApp(this) { ehTv() } }

    // Criada no configureFlutterEngine, ainda no onCreate: é dali que ela lê
    // se esta instância foi aberta como tela inicial.
    private val telaInicial by lazy {
        TelaInicial(this, ehTv = { ehTv() }, travadoNoApp = { travaNoApp.travado })
    }
    private val appsDoAparelho by lazy { AppsDoAparelho(this) { ehTv() } }
    private val voltaAoBurrow by lazy { VoltaAoBurrow(this) { telaInicial.ehATelaInicial } }
    private val nearby by lazy { NearbyDoControle(this) { temServicosDoGoogle() } }

    override fun onResume() {
        super.onResume()
        travaDeVolume.aoVoltarParaFrente()
        telaInicial.aoVoltarParaFrente()
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        telaInicial.aoReceberIntencao(intent)
    }

    /** A resposta da caixa "Usar como tela inicial?" do Android. */
    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        super.onActivityResult(requestCode, resultCode, data)
        telaInicial.aoReceberResultado(requestCode)
    }

    /**
     * O Voltar na primeira tela do app. Como app comum, fecha; como tela
     * inicial, não faz nada — fechar a tela inicial só faria o Android abri-la
     * de novo, com a abertura do coelho no meio.
     */
    override fun popSystemNavigator(): Boolean = telaInicial.abertaComoTelaInicial

    /**
     * Na primeira tela o Flutter solta o Voltar para o sistema decidir — e o
     * sistema fecha a activity antes de [popSystemNavigator] ser chamado
     * (Android 13+, visto no Android 16). Como tela inicial, o Flutter fica
     * com o Voltar sempre, e a primeira tela chega até [popSystemNavigator].
     */
    override fun setFrameworkHandlesBack(frameworkHandlesBack: Boolean) {
        super.setFrameworkHandlesBack(frameworkHandlesBack || telaInicial.abertaComoTelaInicial)
    }

    override fun onRequestPermissionsResult(
        requestCode: Int,
        permissions: Array<out String>,
        grantResults: IntArray,
    ) {
        super.onRequestPermissionsResult(requestCode, permissions, grantResults)
        nearby.aoResponderPermissao(requestCode)
    }

    override fun onDestroy() {
        nearby.parar()
        super.onDestroy()
    }

    override fun onPause() {
        travaDeVolume.aoSairDaFrente()
        super.onPause()
    }

    /**
     * Antes do Flutter e antes do sistema: é o único ponto em que a tecla de
     * volume ainda pode ser segurada. Depois dali o volume já subiu. E é por
     * aqui que passa a tecla mesmo com a WebView do player no foco.
     */
    override fun dispatchKeyEvent(event: KeyEvent): Boolean {
        if (travaDeVolume.tecla(event)) return true
        return super.dispatchKeyEvent(event)
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        // Aqui, no onCreate: precisa ver o primeiro onResume para saber se o
        // app está na frente.
        travaNoApp.acompanhar()
        telaInicial.conectar(flutterEngine.dartExecutor.binaryMessenger)
        telaInicial.aoAbrir()
        appsDoAparelho.conectar(flutterEngine.dartExecutor.binaryMessenger)
        voltaAoBurrow.conectar(flutterEngine.dartExecutor.binaryMessenger)
        nearby.conectar(flutterEngine.dartExecutor.binaryMessenger)

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, canal)
            .setMethodCallHandler { chamada, resposta ->
                when (chamada.method) {
                    "ehTv" -> resposta.success(ehTv())
                    // A língua escolhida nos Ajustes — ver LinguaDoApp.
                    "definirLingua" -> {
                        LinguaDoApp.guardar(applicationContext, chamada.arguments as? String)
                        resposta.success(null)
                    }
                    // A caixa "📥 Recebidos" da área de pais — ver
                    // FilaDeRecebidos.
                    "recebidos" -> resposta.success(FilaDeRecebidos.listar(applicationContext))
                    "esquecerRecebidos" -> {
                        val ids = chamada.arguments as? List<*> ?: emptyList<Any>()
                        FilaDeRecebidos.esquecer(applicationContext, ids.filterIsInstance<String>())
                        resposta.success(null)
                    }
                    // O "Volume máximo" dos ajustes — ver TravaDeVolume.
                    "volumeLimitavel" -> resposta.success(travaDeVolume.limitavel)
                    "travarVolume" -> {
                        val percentual = (chamada.arguments as? Number)?.toInt()
                        if (percentual == null) {
                            resposta.error("argumento", "percentual ausente", null)
                        } else {
                            travaDeVolume.travar(percentual)
                            resposta.success(null)
                        }
                    }
                    // O controle por perto (lib/controle/).
                    "colocarVolume" -> {
                        val percentual = (chamada.arguments as? Number)?.toInt()
                        if (percentual == null) {
                            resposta.error("argumento", "percentual ausente", null)
                        } else {
                            travaDeVolume.colocar(percentual)
                            resposta.success(null)
                        }
                    }
                    "nomeDoAparelho" -> resposta.success(nomeDoAparelho())
                    "soltarVolume" -> {
                        travaDeVolume.soltar()
                        resposta.success(null)
                    }
                    // A "Trava no Burrow" dos ajustes — ver TravaNoApp.
                    "travaDisponivel" -> resposta.success(travaNoApp.disponivel)
                    "travadoNoApp" -> resposta.success(travaNoApp.travado)
                    "travarNoApp" -> resposta.success(travaNoApp.travar())
                    "soltarDoApp" -> {
                        travaNoApp.soltar()
                        resposta.success(null)
                    }
                    "protecaoDaTrava" -> resposta.success(
                        mapOf(
                            "temSenhaDeTela" to travaNoApp.temSenhaDeTela,
                            "pedeSenhaParaSoltar" to travaNoApp.pedeSenhaParaSoltar,
                        ),
                    )
                    "voltouDoBloqueio" -> resposta.success(travaNoApp.voltouDoBloqueio)
                    // O cartão "Google Drive" dos ajustes (lib/sincronia/).
                    "temServicosDoGoogle" -> resposta.success(temServicosDoGoogle())
                    else -> resposta.notImplemented()
                }
            }
    }

    /**
     * O nome que o dono deu ao aparelho nas configurações ("Tablet da Ana"),
     * ou o modelo, se não houver. É o que o celular do pai mostra na lista do
     * controle por perto.
     */
    private fun nomeDoAparelho(): String {
        val dado = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.N_MR1) {
            try {
                Settings.Global.getString(contentResolver, Settings.Global.DEVICE_NAME)
            } catch (_: Exception) {
                null
            }
        } else {
            null
        }
        return dado?.takeIf { it.isNotBlank() } ?: Build.MODEL
    }

    /**
     * Se o aparelho tem os serviços do Google, sem os quais a escolha de conta
     * do `google_sign_in` não abre. A Fire TV não tem. Olha o pacote em vez
     * de perguntar à biblioteca do Play Services, que só os plugins enxergam;
     * o `<queries>` do manifesto é o que deixa o Android 11+ responder.
     */
    private fun temServicosDoGoogle(): Boolean = try {
        packageManager.getApplicationInfo("com.google.android.gms", 0).enabled
    } catch (_: PackageManager.NameNotFoundException) {
        false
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
