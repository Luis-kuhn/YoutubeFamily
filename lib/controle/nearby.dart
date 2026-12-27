/// O controle por perto pelo Nearby Connections (Bluetooth e Wi-Fi direto),
/// para quando não há rede nenhuma em volta. O lado nativo é
/// `NearbyDoControle.kt`.
///
/// Só no Android 13 em diante e com os serviços do Google; nos outros,
/// [disponivel] diz que não e fica só a rede local. Precisa da permissão
/// "Dispositivos por perto", que a tela do controle pede com o adulto na
/// frente ([permitir]); sem ela, este meio fica de fora calado.
library;

import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import 'meio.dart';

class Nearby implements MeioDoControle {
  static const _canal = MethodChannel('safeyoutube/nearby');

  static bool _instalado = false;
  static _AnuncioNearby? _anuncio;
  static final _buscas = <StreamController<Encontrado>>{};
  static final _conexoes = <String, _ConexaoNearby>{};

  @override
  String get nome => 'por perto';

  static bool get _noAndroid =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  @override
  Future<bool> disponivel() => _chamar<bool>('disponivel', falha: false);

  /// Pede a permissão "Dispositivos por perto". `true` se já tinha ou se o
  /// adulto deixou.
  static Future<bool> permitir() => _chamar<bool>('permitir', falha: false);

  @override
  Future<Anuncio> anunciar(Apresentacao eu) async {
    _instalar();
    final anuncio = _AnuncioNearby(eu);
    if (!await anuncio._publicar()) {
      throw StateError('Nearby não anunciou (sem permissão?)');
    }
    _anuncio = anuncio;
    return anuncio;
  }

  @override
  Stream<Encontrado> buscar({
    Duration duracao = const Duration(seconds: 3),
  }) async* {
    _instalar();
    final saida = StreamController<Encontrado>();
    _buscas.add(saida);
    if (_buscas.length == 1 && !await _chamar<bool>('buscar', falha: false)) {
      _buscas.remove(saida);
      return;
    }
    final fim = Timer(duracao, saida.close);
    try {
      yield* saida.stream;
    } finally {
      fim.cancel();
      _buscas.remove(saida);
      if (_buscas.isEmpty) await _chamar<void>('pararDeBuscar');
    }
  }

  @override
  Future<Conexao> conectar(Encontrado tablet) async {
    final endpoint = tablet.endereco as String;
    final conexao = _conexoes[endpoint] = _ConexaoNearby(endpoint);
    try {
      await _canal.invokeMethod<bool>('conectar', {'endpoint': endpoint});
    } on PlatformException {
      _conexoes.remove(endpoint);
      rethrow;
    }
    return conexao;
  }

  static void _instalar() {
    if (_instalado) return;
    _instalado = true;
    _canal.setMethodCallHandler((chamada) async {
      final args = (chamada.arguments as Map).cast<String, Object?>();
      final endpoint = args['endpoint'] as String;
      switch (chamada.method) {
        case 'encontrado':
          final apresentacao = _lerNome(args['nome'] as String? ?? '');
          if (apresentacao == null) return;
          final achado = Encontrado(
            apresentacao: apresentacao,
            meio: Nearby(),
            endereco: endpoint,
          );
          for (final b in _buscas) {
            if (!b.isClosed) b.add(achado);
          }
        case 'recebida':
          final anuncio = _anuncio;
          if (anuncio == null) {
            await _chamar<void>('fechar', argumentos: {'endpoint': endpoint});
            return;
          }
          final conexao = _conexoes[endpoint] = _ConexaoNearby(endpoint);
          anuncio._conexoes.add(conexao);
        case 'mensagem':
          final conexao = _conexoes[endpoint];
          if (conexao == null) return;
          try {
            final json = jsonDecode(args['texto'] as String);
            if (json is Map<String, Object?>) conexao._chegou.add(json);
          } on FormatException {
            // Lixo não interrompe a conversa; o protocolo decide.
          }
        case 'fechou':
          await _conexoes.remove(endpoint)?._chegou.close();
      }
    });
  }

  /// O nome do anúncio leva quem o tablet é, curto: o Nearby manda o nome
  /// junto da descoberta, antes de qualquer conexão.
  static String _nomeDoAnuncio(Apresentacao eu) {
    final nome = eu.nome.length > 24 ? eu.nome.substring(0, 24) : eu.nome;
    return 'b1|${eu.pareando ? 1 : 0}|${eu.id}|$nome';
  }

  static Apresentacao? _lerNome(String texto) {
    final partes = texto.split('|');
    if (partes.length < 4 || partes[0] != 'b1') return null;
    return Apresentacao(
      id: partes[2],
      nome: partes.sublist(3).join('|'),
      pareando: partes[1] == '1',
    );
  }

  static Future<T> _chamar<T>(
    String metodo, {
    Map<String, Object?>? argumentos,
    T? falha,
  }) async {
    if (!_noAndroid) return falha as T;
    try {
      return (await _canal.invokeMethod<T>(metodo, argumentos)) ?? falha as T;
    } on PlatformException {
      return falha as T;
    } on MissingPluginException {
      return falha as T;
    }
  }
}

class _AnuncioNearby implements Anuncio {
  _AnuncioNearby(this._eu);

  Apresentacao _eu;
  final _conexoes = StreamController<Conexao>.broadcast();

  Future<bool> _publicar() => Nearby._chamar<bool>(
    'anunciar',
    argumentos: {'nome': Nearby._nomeDoAnuncio(_eu)},
    falha: false,
  );

  @override
  Stream<Conexao> get conexoes => _conexoes.stream;

  @override
  set apresentacao(Apresentacao nova) {
    if (nova.pareando == _eu.pareando && nova.nome == _eu.nome) return;
    _eu = nova;
    unawaited(_publicar());
  }

  @override
  Future<void> parar() async {
    if (Nearby._anuncio == this) Nearby._anuncio = null;
    await Nearby._chamar<void>('pararDeAnunciar');
    await _conexoes.close();
  }
}

class _ConexaoNearby implements Conexao {
  _ConexaoNearby(this._endpoint);

  final String _endpoint;
  final _chegou = StreamController<Map<String, Object?>>.broadcast();

  @override
  Stream<Map<String, Object?>> get mensagens => _chegou.stream;

  @override
  void enviar(Map<String, Object?> mensagem) => unawaited(
    Nearby._chamar<void>(
      'enviar',
      argumentos: {'endpoint': _endpoint, 'texto': jsonEncode(mensagem)},
    ),
  );

  @override
  Future<void> fechar() async {
    await Nearby._chamar<void>('fechar', argumentos: {'endpoint': _endpoint});
    Nearby._conexoes.remove(_endpoint);
    if (!_chegou.isClosed) await _chegou.close();
  }
}
