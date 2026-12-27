/// Uma rodada de sincronização com o Google Drive: baixa, mescla e envia.
///
/// **O Drive guarda um arquivo só**, `catalogo.jsonl`, no mesmo formato da
/// troca de catálogo (`lib/troca/formato.dart`). O AppAmamenta e o
/// MiaLuceApp precisaram de manifesto e de um arquivo por tabela porque
/// guardam meses de registros e fotos; o catálogo da família cabe em poucas
/// centenas de KB, e o formato da troca já para em 1 MB. Com um arquivo só
/// não há manifesto apontando para partes, nem partes órfãs para limpar.
///
/// **A mescla é a da troca de catálogo**: o [ImportadorDeCatalogo] já
/// resolve registro por registro (vence o `atualizadoEm` mais novo, o
/// empate fica com quem já estava aqui, exclusão viaja como `deletadoEm`).
/// A rodada não reinventa nada disso; ela só decide quando baixar, quando
/// enviar e como não pisar no envio de outro aparelho.
///
/// Nada aqui sabe de Google nem de Flutter: o Drive chega por
/// [ProvedorDeArquivos], e os testes usam um Drive falso em memória.
library;

import 'dart:convert';
import 'dart:typed_data';

import 'package:drift/drift.dart' show BooleanExpressionOperators;
import 'package:flutter/foundation.dart' show debugPrint;

import '../dados/banco.dart';
import '../dados/unir_repetidos.dart';
import '../l10n/idioma.dart';
import '../troca/exportador.dart';
import '../troca/formato.dart';
import '../troca/importador_de_catalogo.dart';
import '../troca/resumo.dart';
import 'estado_do_drive.dart';
import 'provedor.dart';

/// O nome do arquivo na pasta escondida do app. **Estável para sempre**:
/// trocar é fazer cada aparelho achar que o Drive está vazio.
const nomeDoArquivoNoDrive = 'catalogo.jsonl';

/// Quantas vezes a rodada recomeça quando outro aparelho grava no meio dela.
const tentativasPorRodada = 4;

/// O nome, no Drive, da foto de fundo [nome] da pasta dos fundos. Também
/// estável para sempre: é por ele que os outros aparelhos a acham.
String nomeDaFotoNoDrive(String nome) => 'fundo-$nome';

/// Foto maior que isto não vai: o seletor de fotos já reduz a 1920 px, e um
/// arquivo enorme aqui é coisa estranha, não um fundo.
const _maiorFoto = 8 * 1024 * 1024;

/// As fotos de fundo deste aparelho, como a rodada as enxerga — sem saber de
/// pasta, de Flutter nem de galeria (`FotosDaGaleria` é a de verdade).
abstract interface class ArquivosDeFundo {
  /// Os bytes da foto [nome], ou nulo se este aparelho não a tem.
  Future<Uint8List?> ler(String nome);

  Future<void> gravar(String nome, Uint8List dados);
}

/// Como a rodada terminou. Cada valor tem uma ação clara na tela.
enum Situacao {
  /// Tudo que este aparelho sabe está no Drive, e vice-versa.
  emDia,

  /// Sem rede. Resolve sozinho: a próxima rodada tenta de novo.
  semInternet,

  /// A permissão do Google venceu ou foi tirada: "Conectar de novo".
  reconectar,

  /// O Drive respondeu com outra conta que não a escolhida ao conectar.
  /// Nunca sincroniza assim: os catálogos nunca se encontrariam.
  contaDiferente,

  /// O Drive do pai está sem espaço.
  driveCheio,

  /// O Google pediu calma. Tenta de novo mais tarde.
  limite,

  /// O catálogo do Drive veio de uma versão mais nova do app.
  atualizarApp,

  /// Qualquer outra coisa. A tela mostra o detalhe técnico curto.
  falha,
}

class ResultadoDaRodada {
  const ResultadoDaRodada(
    this.situacao, {
    required this.estado,
    this.recebidos = 0,
    this.enviou = false,
    this.detalhe,
  });

  final Situacao situacao;

  /// O estado para gravar. Só muda numa rodada [Situacao.emDia].
  final EstadoDoDrive estado;

  /// Quantos registros do Drive mudaram alguma coisa neste aparelho.
  final int recebidos;

  /// Se este aparelho gravou o arquivo no Drive.
  final bool enviou;

  final String? detalhe;
}

/// O que já existe no Drive, lido sem gravar nada aqui — para o pai decidir
/// se junta o catálogo deste aparelho com o de lá.
class EspiadaNoDrive {
  const EspiadaNoDrive({this.gerado, this.resumo, this.atualizarApp = false});

  final DateTime? gerado;
  final ResumoDaTroca? resumo;
  final bool atualizarApp;
}

class RodadaDoDrive {
  RodadaDoDrive({
    required this.banco,
    required this.familiaId,
    required this.provedor,
    this.fundos,
    Set<String>? fotosNoDrive,
    ImportadorDeCatalogo? importador,
  }) : fotosNoDrive = fotosNoDrive ?? {},
       _importador = importador ?? ImportadorDeCatalogo(banco: banco);

  final Banco banco;
  final String familiaId;
  final ProvedorDeArquivos provedor;

  /// As fotos de fundo deste aparelho. Nulo: a rodada não mexe em foto
  /// nenhuma (os testes que não precisam delas).
  final ArquivosDeFundo? fundos;

  /// As fotos que este aparelho já sabe que estão no Drive. Vem de quem
  /// chama e sobrevive entre rodadas: sem ela, cada rodada procuraria cada
  /// foto de novo.
  final Set<String> fotosNoDrive;

  final ImportadorDeCatalogo _importador;

  Future<ResultadoDaRodada> rodar(
    EstadoDoDrive estado, {
    DateTime? agora,
  }) async {
    final momento = agora ?? DateTime.now();
    var recebidos = 0;
    try {
      final email = await provedor.email();
      if (estado.email != null &&
          email.toLowerCase() != estado.email!.toLowerCase()) {
        return ResultadoDaRodada(Situacao.contaDiferente, estado: estado);
      }

      for (var tentativa = 0; tentativa < tentativasPorRodada; tentativa++) {
        try {
          final r = await _tentar(estado, momento);
          recebidos += r.recebidos;
          if (r.recomecar) continue;
          return ResultadoDaRodada(
            r.situacao,
            estado: r.estado ?? estado,
            recebidos: recebidos,
            enviou: r.enviou,
          );
        } on ErroDoDrive catch (e) {
          // O arquivo sumiu entre achar e usar (outro aparelho apagou a
          // cópia dele, ou o pai limpou o Drive): começa de novo.
          if (e.tipo == TipoDeErro.naoExiste) continue;
          rethrow;
        }
      }
      return ResultadoDaRodada(
        Situacao.falha,
        estado: estado,
        recebidos: recebidos,
        detalhe: Idioma.textos.driveMuitasMudancas,
      );
    } on ErroDoDrive catch (e) {
      return ResultadoDaRodada(
        switch (e.tipo) {
          TipoDeErro.semInternet => Situacao.semInternet,
          TipoDeErro.reconectar => Situacao.reconectar,
          TipoDeErro.driveCheio => Situacao.driveCheio,
          TipoDeErro.limite => Situacao.limite,
          TipoDeErro.naoExiste || TipoDeErro.desconhecido => Situacao.falha,
        },
        estado: estado,
        recebidos: recebidos,
        detalhe: e.detalhe.isEmpty ? null : e.detalhe,
      );
    } catch (e) {
      // Nunca o conteúdo nem o e-mail: só o tipo do erro.
      return ResultadoDaRodada(
        Situacao.falha,
        estado: estado,
        recebidos: recebidos,
        detalhe: e.runtimeType.toString(),
      );
    }
  }

  /// O que há no Drive, sem gravar nada. Nulo: o Drive está vazio.
  Future<EspiadaNoDrive?> espiar() async {
    final arquivo = await provedor.procurar(nomeDoArquivoNoDrive);
    if (arquivo == null) return null;
    final lido = _ler(await provedor.baixar(arquivo.id));
    if (lido.atualizarApp) return const EspiadaNoDrive(atualizarApp: true);
    // Estragado conta como vazio: a primeira rodada o troca pelo daqui.
    if (lido.estragado) return null;
    final conferencia = await _importador.conferir(
      lido.dados,
      familiaId: familiaId,
    );
    if (conferencia.aceitos.isEmpty) return null;
    return EspiadaNoDrive(gerado: lido.gerado, resumo: conferencia.resumo);
  }

  // --- Por dentro ---------------------------------------------------------

  Future<_Tentativa> _tentar(EstadoDoDrive estado, DateTime agora) async {
    // Perfis e categorias repetidos que já estavam aqui (de uma junção
    // anterior a esta versão do app) viram um só antes de comparar: o
    // catálogo que sai daqui já vai sem eles.
    await UniaoDeRepetidos(banco).unir(familiaId, agora: agora);

    var local = await _catalogoLocal();
    final arquivo = await provedor.procurar(nomeDoArquivoNoDrive);

    // O caminho de quase toda rodada: ninguém mudou nada desde a última.
    // Custa a busca acima e a leitura do banco, sem baixar nada.
    if (arquivo != null &&
        arquivo.id == estado.arquivoId &&
        arquivo.versao == estado.versao &&
        local.soma == estado.somaLocal) {
      // As fotos não entram na soma: uma que ainda não chegou (ou não
      // subiu) é tentada de novo aqui, sem baixar o catálogo.
      await _trocarFotos();
      return _Tentativa.emDia(
        estado.emDia(
          arquivoId: arquivo.id,
          versao: arquivo.versao,
          somaLocal: local.soma,
          agora: agora,
        ),
      );
    }

    var remoto = const <String, _Linha>{};
    var estragado = false;
    var recebidos = 0;
    if (arquivo != null) {
      final lido = _ler(await provedor.baixar(arquivo.id));
      if (lido.atualizarApp) {
        return const _Tentativa(Situacao.atualizarApp);
      }
      // Estragado (soma não bate, cabeçalho ilegível): não aplica nada e
      // envia o daqui no lugar. Nada se perde: o que só estava lá continua
      // no banco de quem enviou, que reenvia na rodada dele.
      estragado = lido.estragado;
      if (!estragado) {
        final conferencia = await _importador.conferir(
          lido.dados,
          familiaId: familiaId,
          agora: agora,
        );
        recebidos = await _importador.aplicar(
          conferencia,
          familiaId: familiaId,
          agora: agora,
        );
        remoto = lido.porChave;
        if (recebidos > 0) local = await _catalogoLocal();
      }
    }

    // Antes de enviar o catálogo: quem receber uma linha de fundo apontando
    // para uma foto já a encontra no Drive.
    await _trocarFotos();

    if (!_precisaEnviar(local.porChave, remoto, temArquivo: arquivo != null) &&
        !estragado) {
      return _Tentativa.emDia(
        estado.emDia(
          arquivoId: arquivo?.id,
          versao: arquivo?.versao,
          somaLocal: local.soma,
          agora: agora,
        ),
        recebidos: recebidos,
      );
    }

    final dados = _texto(_uniao(local.porChave, remoto), agora);

    final ArquivoRemoto gravado;
    if (arquivo == null) {
      final novo = await provedor.criar(nomeDoArquivoNoDrive, dados);
      // Dois aparelhos criando na primeira vez deixam dois arquivos. O
      // oficial é o mais antigo; se não for o nosso, o nosso sai e a
      // próxima tentativa mescla o oficial.
      final oficial = await provedor.procurar(nomeDoArquivoNoDrive);
      if (oficial != null && oficial.id != novo.id) {
        await _apagarEmSilencio(novo.id);
        return _Tentativa.recomecar(recebidos);
      }
      gravado = novo;
    } else {
      // O Drive não tem trava. Conferir a versão logo antes de gravar pega
      // quase todo envio de outro aparelho no meio desta rodada; o que
      // escapar (a janela entre conferir e gravar) volta sozinho, porque o
      // outro aparelho continua com os dados no banco e reenvia na rodada
      // dele ao ver que o Drive não tem o que ele tem.
      if (await provedor.versao(arquivo.id) != arquivo.versao) {
        return _Tentativa.recomecar(recebidos);
      }
      gravado = await provedor.substituir(arquivo.id, dados);
    }

    return _Tentativa.emDia(
      estado.emDia(
        arquivoId: gravado.id,
        versao: gravado.versao,
        somaLocal: local.soma,
        agora: agora,
      ),
      recebidos: recebidos,
      enviou: true,
    );
  }

  /// Este aparelho tem algo que o Drive não tem: registro que lá não existe,
  /// ou mais novo que o de lá.
  ///
  /// Não é "o arquivo daqui ficou diferente do de lá". O importador guarda
  /// algumas coisas do aparelho de propósito (o empate fica com quem já
  /// estava, e um `ok` medido aqui não vira `naoVerificado` de lá), e aí os
  /// dois lados ficam diferentes com o mesmo carimbo. Comparar o texto
  /// faria cada aparelho reenviar o seu a cada rodada, para sempre.
  static bool _precisaEnviar(
    Map<String, _Linha> local,
    Map<String, _Linha> remoto, {
    required bool temArquivo,
  }) {
    if (!temArquivo) return local.isNotEmpty;
    for (final MapEntry(key: chave, value: daqui) in local.entries) {
      final dela = remoto[chave];
      if (dela == null || _maisNovo(daqui.carimbo, dela.carimbo)) return true;
    }
    return false;
  }

  /// O que vai para o Drive: o catálogo daqui, mais o que só existe lá e
  /// este aparelho não aceitou (uma linha recusada aqui, com data adiantada
  /// por exemplo, não pode sumir do Drive por causa deste aparelho).
  static List<String> _uniao(
    Map<String, _Linha> local,
    Map<String, _Linha> remoto,
  ) {
    final saida = <String>[];
    for (final MapEntry(key: chave, value: daqui) in local.entries) {
      final dela = remoto[chave];
      saida.add(
        dela != null && _maisNovo(dela.carimbo, daqui.carimbo)
            ? dela.texto
            : daqui.texto,
      );
    }
    for (final MapEntry(key: chave, value: dela) in remoto.entries) {
      if (!local.containsKey(chave)) saida.add(dela.texto);
    }
    // Ordem fixa: o mesmo catálogo dá sempre o mesmo arquivo e a mesma
    // soma, em qualquer aparelho, lido do banco em qualquer ordem.
    return saida..sort();
  }

  Uint8List _texto(List<String> linhas, DateTime agora) {
    final cabecalho = linhaDeCabecalho(
      Cabecalho(
        esquema: banco.schemaVersion,
        gerado: agora,
        registros: linhas.length,
        soma: somaDe(linhas),
        origem: 'sincronização pelo Google Drive',
      ),
    );
    return Uint8List.fromList(utf8.encode([cabecalho, ...linhas].join('\n')));
  }

  Future<_Catalogo> _catalogoLocal() async {
    final porChave = <String, _Linha>{};
    for (final r in await Exportador(banco).registros(familiaId)) {
      final json = r.paraJson();
      final chave = chaveDaLinha(json);
      if (chave == null) continue;
      porChave[chave] = _Linha(jsonEncode(json), r.atualizadoEm);
    }
    final ordenadas = porChave.values.map((l) => l.texto).toList()..sort();
    return _Catalogo(porChave, somaDe(ordenadas));
  }

  _Lido _ler(Uint8List bytes) {
    final texto = utf8.decode(bytes, allowMalformed: true);
    final linhas = texto.split('\n').where((l) => l.trim().isNotEmpty).toList();
    if (linhas.isEmpty) return const _Lido.estragado();

    // Esquema mais novo vem antes de qualquer outra checagem: mesclar
    // dados de um esquema que este app não conhece perde colunas.
    try {
      final cru = jsonDecode(linhas.first);
      if (cru is Map &&
          cru['esquema'] is int &&
          (cru['esquema'] as int) > banco.schemaVersion) {
        return const _Lido.atualizarApp();
      }
    } on FormatException {
      return const _Lido.estragado();
    }

    final cabecalho = lerCabecalho(
      linhas.first,
      esquemaLocal: banco.schemaVersion,
    );
    if (cabecalho is! Cabecalho) return const _Lido.estragado();
    final dados = linhas.sublist(1);
    // Envio cortado no meio, ou arquivo mexido à mão.
    if (somaDe(dados) != cabecalho.soma) return const _Lido.estragado();

    final porChave = <String, _Linha>{};
    for (final linha in dados) {
      final Object? cru;
      try {
        cru = jsonDecode(linha);
      } on FormatException {
        continue;
      }
      if (cru is! Map<String, Object?>) continue;
      final chave = chaveDaLinha(cru);
      if (chave == null) continue;
      final carimbo = cru['atualizadoEm'];
      porChave[chave] = _Linha(
        linha,
        carimbo is String ? DateTime.tryParse(carimbo) : null,
      );
    }
    return _Lido(dados, porChave, cabecalho.gerado);
  }

  /// Sobe as fotos de fundo daqui que o Drive não tem, e desce as que os
  /// perfis usam e este aparelho não tem.
  ///
  /// Falha numa foto não derruba a rodada: o catálogo é o que importa, e a
  /// foto é tentada de novo na rodada seguinte. Enquanto ela não chega, a
  /// home mostra o tema guardado (ou o cenário de sempre).
  Future<void> _trocarFotos() async {
    final fundos = this.fundos;
    if (fundos == null) return;

    final linhas = await (banco.select(
      banco.fundosDosPerfis,
    )..where((f) => f.deletadoEm.isNull() & f.foto.isNotNull())).get();
    var chegou = false;
    for (final nome in {for (final l in linhas) l.foto!}) {
      // Já passou pelo Drive nesta vida do app (subiu ou desceu daqui):
      // está lá e está aqui.
      if (!_nomeSeguro.hasMatch(nome) || fotosNoDrive.contains(nome)) continue;
      try {
        final daqui = await fundos.ler(nome);
        if (daqui != null) {
          if (daqui.length > _maiorFoto) continue;
          final noDrive = await provedor.procurar(nomeDaFotoNoDrive(nome));
          if (noDrive == null) {
            await provedor.criar(nomeDaFotoNoDrive(nome), daqui);
          }
          fotosNoDrive.add(nome);
        } else {
          final noDrive = await provedor.procurar(nomeDaFotoNoDrive(nome));
          if (noDrive == null) continue;
          final dados = await provedor.baixar(noDrive.id);
          if (dados.isEmpty || dados.length > _maiorFoto) continue;
          await fundos.gravar(nome, dados);
          fotosNoDrive.add(nome);
          chegou = true;
        }
      } on ErroDoDrive catch (e) {
        // Sem internet ou sem permissão, o resto da rodada também cai, e
        // diz isso na tela. O resto é desta foto só.
        if (e.tipo == TipoDeErro.semInternet ||
            e.tipo == TipoDeErro.reconectar) {
          rethrow;
        }
        debugPrint('Foto de fundo não passou pelo Drive: ${e.tipo.name}');
      }
    }
    // A foto não muda o banco, mas a home precisa saber que ela chegou
    // para trocar o fundo: avisa como se a tabela dos fundos tivesse mudado.
    if (chegou) banco.markTablesUpdated([banco.fundosDosPerfis]);
  }

  Future<void> _apagarEmSilencio(String id) async {
    try {
      await provedor.apagar(id);
    } on ErroDoDrive {
      // Sobra um arquivo repetido no Drive, que ninguém lê: a busca sempre
      // pega o mais antigo.
    }
  }
}

/// A identidade de uma linha da troca, a mesma em todo aparelho: tipo mais
/// a chave natural. Vídeo é pelo `youtubeId`, nunca pelo id interno, que é
/// outro em cada aparelho. Nulo: linha sem tipo conhecido ou sem chave.
String? chaveDaLinha(Map<String, Object?> json) {
  String? s(String campo) {
    final v = json[campo];
    return v is String && v.isNotEmpty ? v : null;
  }

  final tipo = TipoDeRegistro.porNome(s('t') ?? '');
  if (tipo == null) return null;
  final partes = switch (tipo) {
    TipoDeRegistro.video || TipoDeRegistro.permissao => [s('youtubeId')],
    TipoDeRegistro.fonte ||
    TipoDeRegistro.perfil ||
    TipoDeRegistro.colecao => [s('id')],
    TipoDeRegistro.videoDaFonte => [s('fonteId'), s('youtubeId')],
    TipoDeRegistro.itemDaColecao => [s('colecaoId'), s('youtubeId')],
    TipoDeRegistro.acessoDoPerfil => [s('perfilId'), s('colecaoId')],
    // Uma regra por perfil: é o perfil, e não o id, que o importador casa.
    // O fundo, idem.
    TipoDeRegistro.regraDeTempo || TipoDeRegistro.fundo => [s('perfilId')],
  };
  if (partes.any((p) => p == null)) return null;
  return '${tipo.name}:${partes.join(':')}';
}

/// O mesmo padrão do validador para o nome de uma foto: sem barra nem "..".
final _nomeSeguro = RegExp(
  r'^[A-Za-z0-9_-]{1,100}\.(jpg|jpeg|png|webp|gif|heic|heif)$',
);

/// Sem carimbo nunca é mais novo, como no importador.
bool _maisNovo(DateTime? a, DateTime? b) =>
    a != null && (b == null || a.isAfter(b));

class _Linha {
  const _Linha(this.texto, this.carimbo);
  final String texto;
  final DateTime? carimbo;
}

class _Catalogo {
  const _Catalogo(this.porChave, this.soma);
  final Map<String, _Linha> porChave;
  final String soma;
}

class _Lido {
  const _Lido(this.dados, this.porChave, this.gerado)
    : estragado = false,
      atualizarApp = false;

  const _Lido.estragado()
    : dados = const [],
      porChave = const {},
      gerado = null,
      estragado = true,
      atualizarApp = false;

  const _Lido.atualizarApp()
    : dados = const [],
      porChave = const {},
      gerado = null,
      estragado = false,
      atualizarApp = true;

  final List<String> dados;
  final Map<String, _Linha> porChave;
  final DateTime? gerado;
  final bool estragado;
  final bool atualizarApp;
}

class _Tentativa {
  const _Tentativa(this.situacao)
    : estado = null,
      recebidos = 0,
      enviou = false,
      recomecar = false;

  const _Tentativa.emDia(
    EstadoDoDrive this.estado, {
    this.recebidos = 0,
    this.enviou = false,
  }) : situacao = Situacao.emDia,
       recomecar = false;

  const _Tentativa.recomecar(this.recebidos)
    : situacao = Situacao.emDia,
      estado = null,
      enviou = false,
      recomecar = true;

  final Situacao situacao;
  final EstadoDoDrive? estado;
  final int recebidos;
  final bool enviou;
  final bool recomecar;
}
