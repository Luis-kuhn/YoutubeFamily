import 'dart:typed_data';

import 'package:safeyoutube/sincronia/conta_google.dart';
import 'package:safeyoutube/sincronia/provedor.dart';

/// O Google Drive em memória. Nenhum teste fala com o Google de verdade.
///
/// Como o do MiaLuceApp: modo sem internet, uma fila de falhas, conta
/// trocável e ganchos para outro aparelho "gravar no meio" de uma rodada.
class DriveFalso implements ProvedorDeArquivos {
  String conta = 'pai@gmail.com';
  bool semInternet = false;

  /// Lançadas uma a uma, na próxima chamada que houver.
  final falhas = <ErroDoDrive>[];

  final arquivos = <String, ArquivoFalso>{};

  int chamadas = 0;
  int baixados = 0;
  int gravados = 0;

  /// Roda uma vez, logo antes de responder à próxima [versao] — o momento
  /// entre a rodada baixar e gravar, em que outro aparelho pode gravar.
  Future<void> Function()? antesDaVersao;

  /// Roda uma vez, logo depois do próximo [criar].
  Future<void> Function()? depoisDeCriar;

  var _seq = 0;
  var _relogio = DateTime.utc(2026, 12, 1);

  void _chamar() {
    chamadas++;
    if (semInternet) throw const ErroDoDrive(TipoDeErro.semInternet);
    if (falhas.isNotEmpty) throw falhas.removeAt(0);
  }

  ArquivoRemoto _remoto(ArquivoFalso a) => ArquivoRemoto(
    id: a.id,
    nome: a.nome,
    criadoEm: a.criadoEm,
    versao: a.versao,
  );

  /// Um arquivo posto direto, sem contar como chamada da rodada.
  ArquivoFalso por(String nome, Uint8List dados, {DateTime? criadoEm}) {
    final a = ArquivoFalso(
      id: 'arq${_seq++}',
      nome: nome,
      criadoEm:
          criadoEm ?? (_relogio = _relogio.add(const Duration(seconds: 1))),
      dados: dados,
    );
    arquivos[a.id] = a;
    return a;
  }

  List<ArquivoFalso> comNome(String nome) =>
      arquivos.values.where((a) => a.nome == nome).toList()
        ..sort((a, b) => a.criadoEm.compareTo(b.criadoEm));

  @override
  Future<ArquivoRemoto?> procurar(String nome) async {
    _chamar();
    final achados = comNome(nome);
    return achados.isEmpty ? null : _remoto(achados.first);
  }

  @override
  Future<int> versao(String id) async {
    _chamar();
    final gancho = antesDaVersao;
    antesDaVersao = null;
    await gancho?.call();
    final a = arquivos[id];
    if (a == null) throw const ErroDoDrive(TipoDeErro.naoExiste);
    return a.versao;
  }

  @override
  Future<Uint8List> baixar(String id) async {
    _chamar();
    baixados++;
    final a = arquivos[id];
    if (a == null) throw const ErroDoDrive(TipoDeErro.naoExiste);
    return a.dados;
  }

  @override
  Future<ArquivoRemoto> criar(String nome, Uint8List dados) async {
    _chamar();
    gravados++;
    final a = por(nome, dados);
    final gancho = depoisDeCriar;
    depoisDeCriar = null;
    await gancho?.call();
    return _remoto(a);
  }

  @override
  Future<ArquivoRemoto> substituir(String id, Uint8List dados) async {
    _chamar();
    gravados++;
    final a = arquivos[id];
    if (a == null) throw const ErroDoDrive(TipoDeErro.naoExiste);
    a
      ..dados = dados
      // Como o de verdade: sobe, mas não de 1 em 1.
      ..versao += 2;
    return _remoto(a);
  }

  @override
  Future<void> apagar(String id) async {
    _chamar();
    arquivos.remove(id);
  }

  @override
  Future<String> email() async {
    _chamar();
    return conta;
  }
}

class ArquivoFalso {
  ArquivoFalso({
    required this.id,
    required this.nome,
    required this.criadoEm,
    required this.dados,
  });

  final String id;
  final String nome;
  final DateTime criadoEm;
  Uint8List dados;
  int versao = 1;
}

/// A escolha de conta do Google, sem Google.
class ContaFalsa implements ContaDoGoogle {
  ContaFalsa({this.resposta = const Conexao.ok('token-1')});

  Conexao resposta;
  String? tokenSilencioso = 'token-silencioso';
  int desconexoes = 0;

  @override
  Future<Conexao> conectar() async => resposta;

  @override
  Future<String?> token(String email, {String? velho}) async => tokenSilencioso;

  @override
  Future<void> desconectar(String? token) async => desconexoes++;
}
