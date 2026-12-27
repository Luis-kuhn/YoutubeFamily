/// O controle por perto pela rede local: o mesmo Wi-Fi, ou o tablet no
/// roteador do celular do pai.
///
/// Não pede permissão nenhuma no Android (só a `INTERNET`, que o app já
/// tem), não passa por servidor e não precisa de internet: os dois
/// aparelhos se falam direto, dentro da rede.
///
/// * **Busca:** o celular grita "tem Burrow aí?" por UDP em broadcast, na
///   porta [portaDaBusca]. Cada tablet anunciando responde direto ao
///   celular, com o id, o nome e a porta TCP em que está ouvindo.
/// * **Conversa:** TCP nessa porta, um objeto JSON por linha.
///
/// O broadcast vai para 255.255.255.255 e também para o fim de faixa de
/// cada rede do aparelho (x.y.z.255). Com o roteador do celular ligado, o
/// 255.255.255.255 pode sair pelos dados móveis em vez de pela rede do
/// roteador; o x.y.z.255 da rede do roteador é que chega ao tablet.
library;

import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'meio.dart';
import 'mensagens.dart';

/// A porta UDP em que os tablets ouvem a busca. Fixa: é o único número que
/// os dois lados precisam saber de antemão.
const portaDaBusca = 47851;

const _pergunta = 'burrow-controle?';

/// Teto de uma linha recebida. As mensagens do protocolo têm poucas
/// centenas de bytes; uma linha sem fim é alguém mandando lixo.
const _maiorLinha = 16 * 1024;

class RedeLocal implements MeioDoControle {
  RedeLocal({
    this.porta = portaDaBusca,
    Future<List<InternetAddress>> Function()? destinosDaBusca,
  }) : _destinosDaBusca = destinosDaBusca ?? _broadcasts;

  /// A porta da busca. Os testes usam outra, para não brigar com um app
  /// aberto na mesma máquina.
  final int porta;

  final Future<List<InternetAddress>> Function() _destinosDaBusca;

  @override
  String get nome => 'rede local';

  @override
  Future<bool> disponivel() async => true;

  @override
  Future<Anuncio> anunciar(Apresentacao eu) async {
    final servidor = await ServerSocket.bind(InternetAddress.anyIPv4, 0);
    final RawDatagramSocket ouvido;
    try {
      ouvido = await RawDatagramSocket.bind(
        InternetAddress.anyIPv4,
        porta,
        reuseAddress: true,
      );
    } catch (_) {
      await servidor.close();
      rethrow;
    }
    return _AnuncioNaRede(servidor, ouvido, eu);
  }

  @override
  Stream<Encontrado> buscar({
    Duration duracao = const Duration(seconds: 3),
  }) async* {
    final socket = await RawDatagramSocket.bind(InternetAddress.anyIPv4, 0)
      ..broadcastEnabled = true;
    final saida = StreamController<Encontrado>();
    final pergunta = utf8.encode(_pergunta);
    final destinos = await _destinosDaBusca();

    // Pergunta de novo a cada meio segundo: UDP perde pacote, e um tablet
    // que acabou de abrir o app responde na segunda pergunta.
    void perguntar() {
      for (final destino in destinos) {
        try {
          socket.send(pergunta, destino, porta);
        } on SocketException {
          // Uma rede que caiu no meio não impede as outras.
        }
      }
    }

    final repeticao = Timer.periodic(
      const Duration(milliseconds: 500),
      (_) => perguntar(),
    );
    final fim = Timer(duracao, () {
      repeticao.cancel();
      socket.close();
      unawaited(saida.close());
    });
    socket.listen((evento) {
      if (evento != RawSocketEvent.read) return;
      final pacote = socket.receive();
      if (pacote == null) return;
      final encontrado = _lerResposta(pacote);
      if (encontrado != null && !saida.isClosed) saida.add(encontrado);
    });
    perguntar();

    try {
      yield* saida.stream;
    } finally {
      fim.cancel();
      repeticao.cancel();
      socket.close();
    }
  }

  Encontrado? _lerResposta(Datagram pacote) {
    try {
      final json = jsonDecode(utf8.decode(pacote.data));
      if (json is! Map || json['app'] != 'burrow') return null;
      final id = json['id'];
      final nome = json['nome'];
      final portaTcp = json['porta'];
      if (id is! String || nome is! String || portaTcp is! int) return null;
      return Encontrado(
        apresentacao: Apresentacao(
          id: id,
          nome: nome,
          pareando: json['pareando'] == true,
        ),
        meio: this,
        endereco: (pacote.address, portaTcp),
      );
    } on FormatException {
      return null;
    }
  }

  @override
  Future<Conexao> conectar(Encontrado tablet) async {
    final (endereco, portaTcp) = tablet.endereco as (InternetAddress, int);
    final socket = await Socket.connect(
      endereco,
      portaTcp,
      timeout: const Duration(seconds: 5),
    );
    return ConexaoPorLinhas(socket);
  }

  /// 255.255.255.255 e o fim de faixa de cada rede IPv4 do aparelho,
  /// supondo /24, que é o que roteador de casa e roteador de celular usam.
  static Future<List<InternetAddress>> _broadcasts() async {
    final destinos = <String>{'255.255.255.255'};
    try {
      for (final interface in await NetworkInterface.list(
        type: InternetAddressType.IPv4,
        includeLoopback: false,
      )) {
        for (final endereco in interface.addresses) {
          final partes = endereco.rawAddress;
          destinos.add('${partes[0]}.${partes[1]}.${partes[2]}.255');
        }
      }
    } on SocketException {
      // Sem a lista, fica o 255.255.255.255.
    }
    return [for (final d in destinos) InternetAddress(d)];
  }
}

class _AnuncioNaRede implements Anuncio {
  _AnuncioNaRede(this._servidor, this._ouvido, this._eu) {
    _ouvido.listen((evento) {
      if (evento != RawSocketEvent.read) return;
      final pacote = _ouvido.receive();
      if (pacote == null) return;
      if (utf8.decode(pacote.data, allowMalformed: true) != _pergunta) return;
      final resposta = utf8.encode(
        jsonEncode({
          'app': 'burrow',
          'v': versaoDoProtocolo,
          'id': _eu.id,
          'nome': _eu.nome,
          'pareando': _eu.pareando,
          'porta': _servidor.port,
        }),
      );
      try {
        _ouvido.send(resposta, pacote.address, pacote.port);
      } on SocketException {
        // A próxima pergunta tenta de novo.
      }
    });
  }

  final ServerSocket _servidor;
  final RawDatagramSocket _ouvido;
  Apresentacao _eu;

  @override
  set apresentacao(Apresentacao nova) => _eu = nova;

  @override
  Stream<Conexao> get conexoes => _servidor.map(ConexaoPorLinhas.new);

  @override
  Future<void> parar() async {
    _ouvido.close();
    await _servidor.close();
  }
}

/// Um socket TCP com um objeto JSON por linha.
class ConexaoPorLinhas implements Conexao {
  ConexaoPorLinhas(this._socket) {
    _mensagens = _ler().asBroadcastStream();
  }

  final Socket _socket;
  late final Stream<Map<String, Object?>> _mensagens;

  @override
  Stream<Map<String, Object?>> get mensagens => _mensagens;

  Stream<Map<String, Object?>> _ler() async* {
    final acumulado = BytesBuilder(copy: false);
    try {
      await for (final pedaco in _socket) {
        var inicio = 0;
        for (var i = 0; i < pedaco.length; i++) {
          if (pedaco[i] != 0x0A) continue;
          acumulado.add(Uint8List.sublistView(pedaco, inicio, i));
          inicio = i + 1;
          final linha = acumulado.takeBytes();
          final mensagem = _decodificar(linha);
          if (mensagem != null) yield mensagem;
        }
        acumulado.add(Uint8List.sublistView(pedaco, inicio));
        if (acumulado.length > _maiorLinha) {
          await fechar();
          return;
        }
      }
    } on SocketException {
      // Conexão caiu: a conversa acaba aqui.
    }
  }

  static Map<String, Object?>? _decodificar(List<int> linha) {
    try {
      final json = jsonDecode(utf8.decode(linha));
      return json is Map<String, Object?> ? json : null;
    } on FormatException {
      return null;
    }
  }

  @override
  void enviar(Map<String, Object?> mensagem) {
    try {
      _socket.add(utf8.encode('${jsonEncode(mensagem)}\n'));
    } on SocketException {
      // Quem espera a resposta vê a conexão fechar.
    } on StateError {
      // Idem: socket já fechado.
    }
  }

  @override
  Future<void> fechar() async {
    try {
      await _socket.close();
    } on SocketException {
      // Já estava fechado.
    }
    _socket.destroy();
  }
}
