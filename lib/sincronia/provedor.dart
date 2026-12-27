/// A pasta escondida do app no Google Drive, como a rodada a enxerga.
///
/// Mesmo desenho do AppAmamenta e do MiaLuceApp: uma interface pequena,
/// sem nada do Google, para a rodada (`rodada.dart`) ser testada com o Drive
/// falso em memória (`test/sincronia/drive_falso.dart`). O Drive de verdade
/// é `drive_google.dart`, o único arquivo daqui que fala HTTP.
library;

import 'dart:typed_data';

/// Um arquivo da pasta do app. [versao] só se compara (igual ou mudou): no
/// Drive de verdade ela sobe de 2 em 2, sem garantia de passo.
class ArquivoRemoto {
  const ArquivoRemoto({
    required this.id,
    required this.nome,
    required this.criadoEm,
    required this.versao,
  });

  final String id;
  final String nome;
  final DateTime criadoEm;
  final int versao;
}

/// O que deu errado numa chamada, já traduzido para o que a tela entende.
enum TipoDeErro {
  /// Sem rede, ou a rede caiu no meio: tenta sozinho quando ela voltar.
  semInternet,

  /// A permissão do Google venceu ou foi tirada: o pai conecta de novo.
  reconectar,

  /// O Drive do pai está sem espaço: reconectar não resolve.
  driveCheio,

  /// Chamadas demais em pouco tempo: espera e tenta de novo.
  limite,

  /// O arquivo não existe mais (outro aparelho ou o pai apagou).
  naoExiste,

  /// Qualquer outra coisa (5xx, resposta estranha).
  desconhecido,
}

/// Erro de uma chamada ao Drive. [detalhe] é curto e nunca leva dado da
/// família (nem conteúdo, nem e-mail).
class ErroDoDrive implements Exception {
  const ErroDoDrive(this.tipo, [this.detalhe = '']);

  final TipoDeErro tipo;
  final String detalhe;

  @override
  String toString() =>
      'ErroDoDrive(${tipo.name}${detalhe.isEmpty ? '' : ': $detalhe'})';
}

/// A pasta do app no Drive (`appDataFolder`). O Drive aceita dois arquivos
/// com o mesmo nome, por isso [procurar] sempre devolve o mais antigo.
abstract interface class ProvedorDeArquivos {
  /// O mais antigo com esse nome (por [ArquivoRemoto.criadoEm]), ou nulo.
  Future<ArquivoRemoto?> procurar(String nome);

  /// A versão atual do arquivo; [TipoDeErro.naoExiste] se ele sumiu.
  Future<int> versao(String id);

  Future<Uint8List> baixar(String id);

  /// Cria um arquivo novo, mesmo que já exista outro com esse nome.
  Future<ArquivoRemoto> criar(String nome, Uint8List dados);

  /// Troca o conteúdo; a versão muda.
  Future<ArquivoRemoto> substituir(String id, Uint8List dados);

  Future<void> apagar(String id);

  /// O e-mail da conta dona do Drive. Vem do `about` do próprio Drive, sem
  /// precisar de escopo de identidade.
  Future<String> email();
}
