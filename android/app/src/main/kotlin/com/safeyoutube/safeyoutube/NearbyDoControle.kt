package com.safeyoutube.safeyoutube

import android.app.Activity
import android.content.pm.PackageManager
import android.os.Build
import com.google.android.gms.nearby.Nearby
import com.google.android.gms.nearby.connection.AdvertisingOptions
import com.google.android.gms.nearby.connection.ConnectionInfo
import com.google.android.gms.nearby.connection.ConnectionLifecycleCallback
import com.google.android.gms.nearby.connection.ConnectionResolution
import com.google.android.gms.nearby.connection.DiscoveredEndpointInfo
import com.google.android.gms.nearby.connection.DiscoveryOptions
import com.google.android.gms.nearby.connection.EndpointDiscoveryCallback
import com.google.android.gms.nearby.connection.Payload
import com.google.android.gms.nearby.connection.PayloadCallback
import com.google.android.gms.nearby.connection.PayloadTransferUpdate
import com.google.android.gms.nearby.connection.Strategy
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodChannel

/**
 * O controle por perto pelo Nearby Connections: Bluetooth e Wi-Fi direto
 * entre os dois aparelhos, sem rede nenhuma em volta. O lado Dart é
 * `lib/controle/nearby.dart`; o protocolo (pareamento, assinatura) é todo
 * de lá, e aqui só passam textos.
 *
 * **Só Android 13 em diante.** Antes dele o Nearby exige a permissão de
 * localização, e a política de Famílias da Play não deixa app para crianças
 * pedi-la. O manifesto tira as permissões de localização que a biblioteca
 * traz; no Android 10 a 12 o controle usa só a rede local.
 *
 * As conexões são aceitas sem conferência: quem pode o quê é decidido pelo
 * protocolo, com a chave do pareamento.
 */
class NearbyDoControle(private val activity: Activity, private val temGoogle: () -> Boolean) {
    private val cliente by lazy { Nearby.getConnectionsClient(activity) }
    private var canal: MethodChannel? = null
    private var pedidoDePermissao: ((Boolean) -> Unit)? = null

    /** Conexões pedidas por este aparelho, esperando o resultado. */
    private val conectando = mutableMapOf<String, MethodChannel.Result>()

    /** Endpoints que chegaram ao anúncio e ainda não viraram conexão. */
    private val recebendo = mutableSetOf<String>()

    fun conectar(mensageiro: BinaryMessenger) {
        val canal = MethodChannel(mensageiro, "safeyoutube/nearby")
        this.canal = canal
        canal.setMethodCallHandler { chamada, resposta ->
            when (chamada.method) {
                "disponivel" -> resposta.success(disponivel)
                "permitir" -> permitir { resposta.success(it) }
                "anunciar" -> anunciar(chamada.argument<String>("nome")!!, resposta)
                "pararDeAnunciar" -> {
                    cliente.stopAdvertising()
                    resposta.success(null)
                }
                "buscar" -> buscar(resposta)
                "pararDeBuscar" -> {
                    cliente.stopDiscovery()
                    resposta.success(null)
                }
                "conectar" -> {
                    val endpoint = chamada.argument<String>("endpoint")!!
                    conectando[endpoint]?.error("substituido", null, null)
                    conectando[endpoint] = resposta
                    cliente.requestConnection(NOME_DE_QUEM_PEDE, endpoint, ciclo)
                        .addOnFailureListener { erro ->
                            conectando.remove(endpoint)?.error("conectar", erro.message, null)
                        }
                }
                "enviar" -> {
                    val endpoint = chamada.argument<String>("endpoint")!!
                    val texto = chamada.argument<String>("texto")!!
                    cliente.sendPayload(endpoint, Payload.fromBytes(texto.toByteArray()))
                    resposta.success(null)
                }
                "fechar" -> {
                    cliente.disconnectFromEndpoint(chamada.argument<String>("endpoint")!!)
                    resposta.success(null)
                }
                else -> resposta.notImplemented()
            }
        }
    }

    private val disponivel: Boolean
        get() = Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU && temGoogle()

    private val permissoes: Array<String>
        get() = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
            arrayOf(
                android.Manifest.permission.BLUETOOTH_ADVERTISE,
                android.Manifest.permission.BLUETOOTH_CONNECT,
                android.Manifest.permission.BLUETOOTH_SCAN,
                android.Manifest.permission.NEARBY_WIFI_DEVICES,
            )
        } else {
            emptyArray()
        }

    private fun temPermissoes(): Boolean = permissoes.all {
        activity.checkSelfPermission(it) == PackageManager.PERMISSION_GRANTED
    }

    /**
     * Pede "Dispositivos por perto" (uma pergunta só no Android, para as
     * quatro). Só a tela do controle chama, com o adulto na frente.
     */
    private fun permitir(pronto: (Boolean) -> Unit) {
        if (!disponivel) return pronto(false)
        if (temPermissoes()) return pronto(true)
        pedidoDePermissao?.invoke(false)
        pedidoDePermissao = pronto
        activity.requestPermissions(permissoes, PEDIDO_DE_PERMISSAO)
    }

    /** Repassado pela MainActivity. */
    fun aoResponderPermissao(codigo: Int) {
        if (codigo != PEDIDO_DE_PERMISSAO) return
        val pronto = pedidoDePermissao ?: return
        pedidoDePermissao = null
        pronto(temPermissoes())
    }

    private fun anunciar(nome: String, resposta: MethodChannel.Result) {
        if (!disponivel || !temPermissoes()) return resposta.success(false)
        // Parar antes: é assim que o nome (que leva o "pareando") muda.
        cliente.stopAdvertising()
        cliente.startAdvertising(
            nome,
            SERVICO,
            ciclo,
            AdvertisingOptions.Builder().setStrategy(ESTRATEGIA).build(),
        )
            .addOnSuccessListener { resposta.success(true) }
            .addOnFailureListener { resposta.success(false) }
    }

    private fun buscar(resposta: MethodChannel.Result) {
        if (!disponivel || !temPermissoes()) return resposta.success(false)
        cliente.stopDiscovery()
        cliente.startDiscovery(
            SERVICO,
            descoberta,
            DiscoveryOptions.Builder().setStrategy(ESTRATEGIA).build(),
        )
            .addOnSuccessListener { resposta.success(true) }
            .addOnFailureListener { resposta.success(false) }
    }

    private val descoberta = object : EndpointDiscoveryCallback() {
        override fun onEndpointFound(endpoint: String, info: DiscoveredEndpointInfo) {
            canal?.invokeMethod(
                "encontrado",
                mapOf("endpoint" to endpoint, "nome" to info.endpointName),
            )
        }

        override fun onEndpointLost(endpoint: String) = Unit
    }

    private val ciclo = object : ConnectionLifecycleCallback() {
        override fun onConnectionInitiated(endpoint: String, info: ConnectionInfo) {
            if (info.isIncomingConnection) recebendo.add(endpoint)
            cliente.acceptConnection(endpoint, mensagens)
        }

        override fun onConnectionResult(endpoint: String, resultado: ConnectionResolution) {
            val deu = resultado.status.isSuccess
            conectando.remove(endpoint)?.let { resposta ->
                if (deu) resposta.success(true) else resposta.error("conectar", null, null)
                return
            }
            if (recebendo.remove(endpoint) && deu) {
                canal?.invokeMethod("recebida", mapOf("endpoint" to endpoint))
            }
        }

        override fun onDisconnected(endpoint: String) {
            canal?.invokeMethod("fechou", mapOf("endpoint" to endpoint))
        }
    }

    private val mensagens = object : PayloadCallback() {
        override fun onPayloadReceived(endpoint: String, payload: Payload) {
            val bytes = payload.asBytes() ?: return
            if (bytes.size > MAIOR_MENSAGEM) return
            canal?.invokeMethod(
                "mensagem",
                mapOf("endpoint" to endpoint, "texto" to String(bytes)),
            )
        }

        override fun onPayloadTransferUpdate(endpoint: String, update: PayloadTransferUpdate) = Unit
    }

    fun parar() {
        // Sem o Nearby disponível (Fire TV, Android 12 e antes) o cliente
        // nunca foi criado, e não é ao fechar o app que vale criá-lo.
        if (!disponivel) return
        cliente.stopAdvertising()
        cliente.stopDiscovery()
        cliente.stopAllEndpoints()
    }

    private companion object {
        const val SERVICO = "com.burrowkids.app.controle"

        /** Um celular para vários tablets, e cada tablet ouvindo um de cada vez. */
        val ESTRATEGIA: Strategy = Strategy.P2P_STAR

        /** Quem pede a conexão não precisa se apresentar: o protocolo faz isso. */
        const val NOME_DE_QUEM_PEDE = "burrow"

        const val PEDIDO_DE_PERMISSAO = 4711
        const val MAIOR_MENSAGEM = 16 * 1024
    }
}
