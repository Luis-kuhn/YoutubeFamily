/// O Google Drive de verdade: a pasta escondida do app (`appDataFolder`)
/// pela API REST v3, com o `http` que o app já usa.
///
/// Portado do AppAmamenta (`lib/sincronia/drive/drive_google.dart`), sem o
/// envio por sessão: o catálogo inteiro fica bem abaixo de 5 MB (o formato
/// da troca já para em 1 MB), então todo envio vai de uma vez. Aqui os erros
/// do Google viram [TipoDeErro]; a rodada e o controle não sabem de HTTP.
library;

import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'dart:typed_data';

import 'package:http/http.dart' as http;

import 'provedor.dart';

/// Pede a chave ao Google. [velho] nulo: a que houver; [velho] dado: essa
/// foi recusada, quero outra. Nulo de volta: o pai precisa conectar de novo.
typedef PedirToken = Future<String?> Function(String? velho);

const _api = 'www.googleapis.com';
const _camposDoArquivo = 'id,name,createdTime,version';

/// Uma chamada que passa disto vira "sem internet". Sem teto, uma rede ruim
/// deixa a sincronização "rodando" para sempre (lição do MiaLuceApp).
const _tempoDaChamada = Duration(minutes: 2);

class DriveDoGoogle implements ProvedorDeArquivos {
  DriveDoGoogle(this._cliente, this._pedirToken);

  final http.Client _cliente;
  final PedirToken _pedirToken;
  String? _atual;
  final _sorteio = Random.secure();

  /// A chave em uso, para esquecê-la ao desconectar.
  String? get tokenAtual => _atual;

  @override
  Future<ArquivoRemoto?> procurar(String nome) async {
    final r = await _json(
      'GET',
      _uri('/drive/v3/files', {
        'spaces': 'appDataFolder',
        'q': "name = '${escaparNome(nome)}' and trashed = false",
        'fields': 'files($_camposDoArquivo)',
        'pageSize': '1',
        // O Drive aceita nomes repetidos. Dois aparelhos criando o arquivo
        // na mesma hora deixam dois; o mais antigo é o oficial, sempre.
        'orderBy': 'createdTime',
      }),
    );
    final files = r['files'] as List? ?? const [];
    return files.isEmpty ? null : _arquivo(files.first as Map<String, dynamic>);
  }

  @override
  Future<int> versao(String id) async {
    final r = await _json(
      'GET',
      _uri('/drive/v3/files/${Uri.encodeComponent(id)}', {'fields': 'version'}),
    );
    return _inteiro(r['version']);
  }

  @override
  Future<Uint8List> baixar(String id) async {
    final r = await _chamar(
      'GET',
      _uri('/drive/v3/files/${Uri.encodeComponent(id)}', {'alt': 'media'}),
    );
    return r.bodyBytes;
  }

  @override
  Future<ArquivoRemoto> criar(String nome, Uint8List dados) async {
    final metadados = jsonEncode({
      'name': nome,
      'parents': ['appDataFolder'],
    });
    final fronteira = _fronteira();
    final corpo = BytesBuilder(copy: false)
      ..add(
        utf8.encode(
          '--$fronteira\r\n'
          'Content-Type: application/json; charset=UTF-8\r\n\r\n'
          '$metadados\r\n'
          '--$fronteira\r\n'
          'Content-Type: text/plain; charset=UTF-8\r\n\r\n',
        ),
      )
      ..add(dados)
      ..add(utf8.encode('\r\n--$fronteira--'));
    final r = await _chamar(
      'POST',
      _uri('/upload/drive/v3/files', {
        'uploadType': 'multipart',
        'fields': _camposDoArquivo,
      }),
      tipo: 'multipart/related; boundary=$fronteira',
      corpo: corpo.takeBytes(),
    );
    return _arquivo(_decodificar(r));
  }

  @override
  Future<ArquivoRemoto> substituir(String id, Uint8List dados) async {
    final r = await _chamar(
      'PATCH',
      _uri('/upload/drive/v3/files/${Uri.encodeComponent(id)}', {
        'uploadType': 'media',
        'fields': _camposDoArquivo,
      }),
      tipo: 'text/plain; charset=UTF-8',
      corpo: dados,
    );
    return _arquivo(_decodificar(r));
  }

  @override
  Future<void> apagar(String id) async {
    await _chamar(
      'DELETE',
      _uri('/drive/v3/files/${Uri.encodeComponent(id)}', const {}),
    );
  }

  @override
  Future<String> email() async {
    final r = await _json(
      'GET',
      _uri('/drive/v3/about', {'fields': 'user(emailAddress)'}),
    );
    final usuario = r['user'] as Map<String, dynamic>? ?? const {};
    final email = usuario['emailAddress'] as String?;
    if (email == null || email.isEmpty) {
      throw const ErroDoDrive(TipoDeErro.desconhecido, 'about sem e-mail');
    }
    return email;
  }

  // --- Por dentro ---------------------------------------------------------

  Future<Map<String, dynamic>> _json(String metodo, Uri uri) async =>
      _decodificar(await _chamar(metodo, uri));

  /// Uma chamada com a chave. Recusada a chave (401, ou 403 que não seja
  /// de espaço nem de pausa), pede outra uma vez; recusada de novo, o pai
  /// precisa conectar.
  Future<http.Response> _chamar(
    String metodo,
    Uri uri, {
    String? tipo,
    List<int>? corpo,
  }) async {
    var token = _atual ??= await _pedirToken(null);
    if (token == null) throw const ErroDoDrive(TipoDeErro.reconectar);
    for (var vez = 0; ; vez++) {
      final pedido = http.Request(metodo, uri)
        ..headers['Authorization'] = 'Bearer $token';
      if (tipo != null) pedido.headers['Content-Type'] = tipo;
      if (corpo != null) pedido.bodyBytes = corpo;
      final http.Response r;
      try {
        r = await http.Response.fromStream(await _cliente.send(pedido))
            .timeout(_tempoDaChamada);
      } on TimeoutException {
        throw const ErroDoDrive(TipoDeErro.semInternet, 'tempo esgotado');
      } on SocketException {
        throw const ErroDoDrive(TipoDeErro.semInternet);
      } on TlsException {
        throw const ErroDoDrive(TipoDeErro.semInternet, 'tls');
      } on HttpException {
        throw const ErroDoDrive(TipoDeErro.semInternet, 'http');
      } on http.ClientException {
        throw const ErroDoDrive(TipoDeErro.semInternet, 'cliente');
      }
      if (r.statusCode >= 200 && r.statusCode < 300) return r;
      final erro = traduzirErro(r.statusCode, r.body);
      if (erro.tipo != TipoDeErro.reconectar || vez > 0) throw erro;
      final novo = await _pedirToken(token);
      _atual = novo;
      if (novo == null) throw erro;
      token = novo;
    }
  }

  Uri _uri(String caminho, Map<String, String> consulta) =>
      Uri.https(_api, caminho, consulta.isEmpty ? null : consulta);

  String _fronteira() =>
      'burrow${List.generate(24, (_) => _sorteio.nextInt(16).toRadixString(16)).join()}';

  static Map<String, dynamic> _decodificar(http.Response r) {
    if (r.bodyBytes.isEmpty) return const {};
    try {
      final v = jsonDecode(utf8.decode(r.bodyBytes));
      if (v is Map<String, dynamic>) return v;
    } on FormatException {
      // cai no erro abaixo
    }
    throw const ErroDoDrive(TipoDeErro.desconhecido, 'resposta estranha');
  }

  static ArquivoRemoto _arquivo(Map<String, dynamic> f) {
    final id = f['id'] as String?;
    if (id == null) {
      throw const ErroDoDrive(TipoDeErro.desconhecido, 'arquivo sem id');
    }
    return ArquivoRemoto(
      id: id,
      nome: f['name'] as String? ?? '',
      criadoEm:
          DateTime.tryParse(f['createdTime'] as String? ?? '') ??
          DateTime.fromMillisecondsSinceEpoch(0, isUtc: true),
      versao: _inteiro(f['version']),
    );
  }

  static int _inteiro(Object? v) => switch (v) {
    final int i => i,
    final String s => int.tryParse(s) ?? 0,
    _ => 0,
  };
}

/// Aspas e barras no nome, para a consulta `name = '...'` do Drive.
String escaparNome(String nome) =>
    nome.replaceAll(r'\', r'\\').replaceAll("'", r"\'");

/// A resposta de erro do Google, já no tipo que a rodada entende.
///
/// A ordem importa: 403 também é como o Google diz "Drive cheio" e "calma,
/// muitas chamadas". Só o que sobra de 401/403 é a chave recusada.
ErroDoDrive traduzirErro(int codigo, String corpo) {
  final motivos = <String>{};
  try {
    final erro = (jsonDecode(corpo) as Map<String, dynamic>)['error'];
    if (erro is Map<String, dynamic>) {
      for (final lista in [erro['errors'], erro['details']]) {
        if (lista is! List) continue;
        for (final e in lista) {
          if (e is Map && e['reason'] is String) motivos.add(e['reason']);
        }
      }
      if (erro['status'] is String) motivos.add(erro['status'] as String);
    }
  } catch (_) {
    // corpo que não é JSON: fica só o código
  }
  bool tem(String m) => motivos.contains(m) || corpo.contains('"$m"');
  final detalhe = 'HTTP $codigo';
  if (codigo == 403 && tem('storageQuotaExceeded')) {
    return ErroDoDrive(TipoDeErro.driveCheio, detalhe);
  }
  const pausas = [
    'rateLimitExceeded',
    'userRateLimitExceeded',
    'dailyLimitExceeded',
    'quotaExceeded',
    'RESOURCE_EXHAUSTED',
  ];
  if (codigo == 429 || (codigo == 403 && pausas.any(tem))) {
    return ErroDoDrive(TipoDeErro.limite, detalhe);
  }
  if (codigo == 404) return ErroDoDrive(TipoDeErro.naoExiste, detalhe);
  if (codigo == 401 || codigo == 403) {
    return ErroDoDrive(TipoDeErro.reconectar, detalhe);
  }
  return ErroDoDrive(TipoDeErro.desconhecido, detalhe);
}
