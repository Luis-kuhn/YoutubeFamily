/// O formato de troca — um objeto JSON por linha (JSONL).
///
/// **Este arquivo é o único que conhece os nomes das chaves**, e conhece nas
/// DUAS direções: o exportador escreve por aqui e o validador lê por aqui. Um
/// nome que mude num lado sem mudar no outro é um arquivo que sai e não
/// entra — e o teste de ida-e-volta existe para nunca deixar isso passar.
///
/// JSONL, e não um documento JSON único, porque colagem trunca: linha a linha
/// dá para recusar só a última e dizer QUAL linha caiu. E JSONL sem nenhuma
/// extensão nossa — nada de comentário no topo — porque é assim que `jq`,
/// `pandas.read_json(lines=True)` e o carregador do BigQuery leem sem
/// adaptador.
///
/// Nada aqui depende de Flutter nem de Drift: o mesmo código vai rodar na
/// borda do servidor quando a sincronização existir (§14).
library;

import 'dart:convert';

import 'package:crypto/crypto.dart';

import '../dados/enums.dart';
import '../l10n/idioma.dart';

const nomeDoFormato = 'safeyoutube/1';

/// Teto por linha. Objeto aninhado absurdo e linha gigante morrem aqui,
/// antes do `jsonDecode` — o Fire Stick é 32-bit e o parser não pode ser o
/// que derruba o app.
const limiteDeCaracteresPorLinha = 16 * 1024;

/// Tetos do arquivo inteiro, pelo mesmo motivo.
const limiteDeCaracteres = 1024 * 1024;
const limiteDeLinhas = 20000;

/// O que uma linha vira. O valor de `t`.
///
/// **Estáveis para sempre.** Renomear um destes é invalidar todo arquivo já
/// exportado por aí — inclusive o que a avó guardou no e-mail.
enum TipoDeRegistro {
  video,
  permissao,
  fonte,
  videoDaFonte,
  perfil,
  colecao,
  itemDaColecao,
  acessoDoPerfil,
  regraDeTempo,

  /// O fundo da home de um perfil (esquema 15). Um aparelho de antes dele
  /// recusa a linha como tipo desconhecido, e nem chega a lê-la: o esquema
  /// novo já o faz parar e pedir para atualizar o app.
  fundo;

  static TipoDeRegistro? porNome(String nome) {
    for (final t in TipoDeRegistro.values) {
      if (t.name == nome) return t;
    }
    return null;
  }
}

/// Uma linha recusada, com endereço.
///
/// Nada é recusado em silêncio (mesmo princípio da §13.4): toda recusa tem
/// número de linha e um motivo escrito para uma pessoa ler.
class Recusa {
  const Recusa(this.linha, this.motivo);

  /// 1-based. Zero quando o problema é do arquivo, não de uma linha.
  final int linha;

  final String motivo;

  @override
  String toString() =>
      linha == 0 ? motivo : Idioma.textos.trocaRecusaLinha(linha, motivo);
}

/// Um registro pronto para virar linha, ou já lido de uma.
///
/// As duas colunas de `ColunasDeCatalogo` estão na base porque TODA linha as
/// carrega: é o que faz cada linha ser autossuficiente para a mesclagem, e é
/// o que o `pull` da nuvem vai precisar mandar.
sealed class Registro {
  const Registro({this.atualizadoEm, this.deletadoEm});

  final DateTime? atualizadoEm;
  final DateTime? deletadoEm;

  TipoDeRegistro get tipo;

  /// Os campos próprios do tipo. Nulos são removidos na serialização.
  Map<String, Object?> get proprios;

  Map<String, Object?> paraJson() {
    final j = <String, Object?>{
      't': tipo.name,
      ...proprios,
      'atualizadoEm': _iso(atualizadoEm),
      'deletadoEm': _iso(deletadoEm),
    };
    // Só nulo sai. `false` e `0` são valores de verdade e ficam — um
    // `ativo:false` que sumisse viraria `true` no destino, pelo padrão da
    // coluna, e o perfil removido ressuscitaria.
    j.removeWhere((_, v) => v == null);
    return j;
  }
}

class RegistroDeVideo extends Registro {
  const RegistroDeVideo({
    required this.youtubeId,
    required this.titulo,
    this.thumbUrl,
    this.duracaoSeg,
    this.canalId,
    this.canalTitulo,
    this.publicadoEm,
    required this.aptidao,
    this.motivoInapto,
    super.atualizadoEm,
    super.deletadoEm,
  });

  final String youtubeId;
  final String titulo;

  /// Só é escrita quando NÃO é a canônica derivável do `youtubeId` — o que
  /// quase nunca acontece. Corta o campo mais longo do arquivo sem perder
  /// informação nenhuma.
  final String? thumbUrl;

  final int? duracaoSeg;
  final String? canalId;
  final String? canalTitulo;
  final DateTime? publicadoEm;
  final Aptidao aptidao;
  final String? motivoInapto;

  @override
  TipoDeRegistro get tipo => TipoDeRegistro.video;

  @override
  Map<String, Object?> get proprios => {
    'youtubeId': youtubeId,
    'titulo': titulo,
    'thumbUrl': thumbUrl,
    'duracaoSeg': duracaoSeg,
    'canalId': canalId,
    'canalTitulo': canalTitulo,
    'publicadoEm': _iso(publicadoEm),
    'aptidao': aptidao.name,
    'motivoInapto': motivoInapto,
  };
}

/// A permissão — §4. Referencia vídeo por `youtubeId`, nunca pelo id
/// interno: ver §3 do plano.
class RegistroDePermissao extends Registro {
  const RegistroDePermissao({
    required this.youtubeId,
    required this.estado,
    this.origemFonteId,
    this.aprovadoEm,
    super.atualizadoEm,
    super.deletadoEm,
  });

  final String youtubeId;
  final EstadoDoVideo estado;
  final String? origemFonteId;
  final DateTime? aprovadoEm;

  @override
  TipoDeRegistro get tipo => TipoDeRegistro.permissao;

  @override
  Map<String, Object?> get proprios => {
    'youtubeId': youtubeId,
    'estado': estado.name,
    'origemFonteId': origemFonteId,
    'aprovadoEm': _iso(aprovadoEm),
  };
}

class RegistroDeFonte extends Registro {
  const RegistroDeFonte({
    required this.id,
    required this.tipoDeFonte,
    required this.youtubeId,
    required this.urlOriginal,
    this.titulo,
    this.thumbUrl,
    required this.autoAprovar,
    required this.ativo,
    super.atualizadoEm,
    super.deletadoEm,
  });

  final String id;
  final TipoDeFonte tipoDeFonte;
  final String youtubeId;
  final String urlOriginal;
  final String? titulo;
  final String? thumbUrl;
  final bool autoAprovar;
  final bool ativo;

  @override
  TipoDeRegistro get tipo => TipoDeRegistro.fonte;

  @override
  Map<String, Object?> get proprios => {
    'id': id,
    'tipo': tipoDeFonte.name,
    'youtubeId': youtubeId,
    'urlOriginal': urlOriginal,
    'titulo': titulo,
    'thumbUrl': thumbUrl,
    'autoAprovar': autoAprovar,
    'ativo': ativo,
  };
}

class RegistroDeVideoDaFonte extends Registro {
  const RegistroDeVideoDaFonte({
    required this.fonteId,
    required this.youtubeId,
    required this.posicao,
    super.atualizadoEm,
    super.deletadoEm,
  });

  final String fonteId;
  final String youtubeId;
  final int posicao;

  @override
  TipoDeRegistro get tipo => TipoDeRegistro.videoDaFonte;

  @override
  Map<String, Object?> get proprios => {
    'fonteId': fonteId,
    'youtubeId': youtubeId,
    'posicao': posicao,
  };
}

class RegistroDePerfil extends Registro {
  const RegistroDePerfil({
    required this.id,
    required this.nome,
    this.avatar,
    this.corTema,
    required this.ativo,
    super.atualizadoEm,
    super.deletadoEm,
  });

  final String id;
  final String nome;
  final String? avatar;
  final String? corTema;
  final bool ativo;

  @override
  TipoDeRegistro get tipo => TipoDeRegistro.perfil;

  @override
  Map<String, Object?> get proprios => {
    'id': id,
    'nome': nome,
    'avatar': avatar,
    'corTema': corTema,
    'ativo': ativo,
  };
}

class RegistroDeColecao extends Registro {
  const RegistroDeColecao({
    required this.id,
    required this.nome,
    this.icone,
    required this.ordem,
    this.rodizioPorVez,
    this.rodizioDia = 1,
    this.rodizioDesde,
    super.atualizadoEm,
    super.deletadoEm,
  });

  final String id;
  final String nome;
  final String? icone;
  final int ordem;

  /// Rodízio (docs/rodizio-automatico.md, §4.2): só a configuração viaja.
  /// A prateleira da semana é calculada igual em todo aparelho a partir
  /// dela — não há estado do rodízio para levar.
  final int? rodizioPorVez;
  final int rodizioDia;
  final DateTime? rodizioDesde;

  @override
  TipoDeRegistro get tipo => TipoDeRegistro.colecao;

  @override
  Map<String, Object?> get proprios => {
    'id': id,
    'nome': nome,
    'icone': icone,
    'ordem': ordem,
    // Categoria sem rodízio não ganha chave nenhuma: o arquivo de quem não
    // usa o recurso fica idêntico ao de antes.
    if (rodizioPorVez != null) ...{
      'rodizioPorVez': rodizioPorVez,
      'rodizioDia': rodizioDia,
      'rodizioDesde': _iso(rodizioDesde),
    },
  };
}

class RegistroDeItemDaColecao extends Registro {
  const RegistroDeItemDaColecao({
    required this.colecaoId,
    required this.youtubeId,
    required this.ordem,
    super.atualizadoEm,
    super.deletadoEm,
  });

  final String colecaoId;
  final String youtubeId;
  final int ordem;

  @override
  TipoDeRegistro get tipo => TipoDeRegistro.itemDaColecao;

  @override
  Map<String, Object?> get proprios => {
    'colecaoId': colecaoId,
    'youtubeId': youtubeId,
    'ordem': ordem,
  };
}

class RegistroDeAcessoDoPerfil extends Registro {
  const RegistroDeAcessoDoPerfil({
    required this.perfilId,
    required this.colecaoId,
    super.atualizadoEm,
    super.deletadoEm,
  });

  final String perfilId;
  final String colecaoId;

  @override
  TipoDeRegistro get tipo => TipoDeRegistro.acessoDoPerfil;

  @override
  Map<String, Object?> get proprios => {
    'perfilId': perfilId,
    'colecaoId': colecaoId,
  };
}

class RegistroDeRegraDeTempo extends Registro {
  const RegistroDeRegraDeTempo({
    required this.id,
    required this.perfilId,
    this.minutosPorDia,
    this.horaInicio,
    this.horaFim,
    required this.diasSemana,
    this.videosPorSessao,
    super.atualizadoEm,
    super.deletadoEm,
  });

  final String id;
  final String perfilId;
  final int? minutosPorDia;
  final int? horaInicio;
  final int? horaFim;

  /// Array de inteiros de verdade, 0 = domingo.
  ///
  /// A coluna é CSV porque SQLite não tem tipo array; o arquivo não precisa
  /// herdar a limitação. Quem grava re-serializa.
  final List<int> diasSemana;

  /// Pausa depois de N vídeos seguidos. Ausente no arquivo = sem pausa,
  /// que é também o que um arquivo de antes deste campo quer dizer.
  final int? videosPorSessao;

  @override
  TipoDeRegistro get tipo => TipoDeRegistro.regraDeTempo;

  @override
  Map<String, Object?> get proprios => {
    'id': id,
    'perfilId': perfilId,
    'minutosPorDia': minutosPorDia,
    'horaInicio': horaInicio,
    'horaFim': horaFim,
    'diasSemana': diasSemana,
    'videosPorSessao': videosPorSessao,
  };
}

/// O fundo da home de um perfil — `FundosDosPerfis`. Um por perfil, como a
/// regra de tempo: quem casa as duas pontas é o `perfilId`.
///
/// [foto] é só o NOME do arquivo na pasta dos fundos, nunca um caminho: o
/// arquivo em si vai pelo Google Drive, ao lado do catálogo, e um aparelho
/// que não o tem mostra o [tema] (ou o cenário de sempre).
class RegistroDeFundo extends Registro {
  const RegistroDeFundo({
    required this.perfilId,
    this.tema,
    this.foto,
    this.usaFoto = false,
    super.atualizadoEm,
    super.deletadoEm,
  });

  final String perfilId;
  final String? tema;
  final String? foto;
  final bool usaFoto;

  @override
  TipoDeRegistro get tipo => TipoDeRegistro.fundo;

  @override
  Map<String, Object?> get proprios => {
    'perfilId': perfilId,
    'tema': tema,
    'foto': foto,
    'usaFoto': usaFoto,
  };
}

/// A primeira linha do arquivo — o único objeto sem `t`.
class Cabecalho {
  const Cabecalho({
    required this.esquema,
    required this.gerado,
    required this.registros,
    required this.soma,
    this.origem,
    this.lote,
    this.parte = 1,
    this.de = 1,
    this.somaDaParte,
  });

  /// `schemaVersion` do Drift que gerou o arquivo.
  final int esquema;

  final DateTime gerado;

  /// Contagem e soma do arquivo INTEIRO, repetidas em toda parte. É o que
  /// pega colagem truncada — sem elas, meio catálogo entra achando que
  /// entrou inteiro.
  final int registros;
  final String soma;

  /// Texto livre de quem exportou. Decoração: nunca é lido como dado (§5).
  final String? origem;

  /// Identifica a exportação. Impede casar a parte 2 de ontem com a parte 3
  /// de hoje — o erro silencioso mais provável da colagem em partes.
  final String? lote;

  final int parte;
  final int de;

  /// Soma só desta parte, para conferir a colagem na hora.
  final String? somaDaParte;

  bool get emPartes => de > 1;

  Map<String, Object?> paraJson() {
    final j = <String, Object?>{
      'formato': nomeDoFormato,
      'esquema': esquema,
      'gerado': _iso(gerado),
      'origem': origem,
      'lote': lote,
      'parte': emPartes ? parte : null,
      'de': emPartes ? de : null,
      'registros': registros,
      'soma': soma,
      'somaDaParte': emPartes ? somaDaParte : null,
    };
    j.removeWhere((_, v) => v == null);
    return j;
  }
}

/// `sha256:` do corpo — as linhas de dados unidas por `\n`, em UTF-8.
///
/// O cabeçalho fica de fora de propósito: ele CARREGA a soma, então não pode
/// entrar na conta.
String somaDe(Iterable<String> linhasDeDados) =>
    'sha256:${sha256.convert(utf8.encode(linhasDeDados.join('\n'))).toString()}';

String linhaDe(Registro registro) => jsonEncode(registro.paraJson());

String linhaDeCabecalho(Cabecalho cabecalho) =>
    jsonEncode(cabecalho.paraJson());

/// O que uma linha crua virou depois do `jsonDecode` — ainda SEM validação
/// de conteúdo: aqui só se pergunta se é JSON, se é objeto e se tem `t`.
/// Quem julga os valores é o validador.
class LinhaLida {
  const LinhaLida(this.numero, this.tipo, this.json);
  final int numero;
  final TipoDeRegistro tipo;
  final Map<String, Object?> json;
}

/// Lê uma linha de dados. Devolve [LinhaLida] ou [Recusa] — nunca estoura.
///
/// `jsonDecode` que falha recusa AQUELA linha, não o arquivo: é o motivo de
/// o formato ser por linha.
Object lerLinhaDeDados(int numero, String linha) {
  if (linha.length > limiteDeCaracteresPorLinha) {
    return Recusa(numero, Idioma.textos.formatoLinhaLonga(linha.length));
  }

  final Object? cru;
  try {
    cru = jsonDecode(linha);
  } on FormatException catch (e) {
    return Recusa(numero, Idioma.textos.formatoJsonInvalido(e.message));
  }

  if (cru is! Map<String, Object?>) {
    return Recusa(numero, Idioma.textos.formatoEsperavaObjeto);
  }

  final t = cru['t'];
  if (t is! String) {
    return Recusa(numero, Idioma.textos.formatoFaltaTipo);
  }

  final tipo = TipoDeRegistro.porNome(t);
  if (tipo == null) {
    // Recusa com aviso, nunca silêncio: pode ser app mais novo, pode ser
    // arquivo mexido. Quem decide é o pai, lendo o relatório.
    return Recusa(numero, Idioma.textos.formatoTipoDesconhecido(t));
  }

  return LinhaLida(numero, tipo, cru);
}

/// Lê o cabeçalho. Mesma regra: devolve [Cabecalho] ou [Recusa].
Object lerCabecalho(String linha, {required int esquemaLocal}) {
  if (linha.length > limiteDeCaracteresPorLinha) {
    return Recusa(1, Idioma.textos.formatoCabecalhoLongo);
  }

  final Object? cru;
  try {
    cru = jsonDecode(linha);
  } on FormatException {
    return Recusa(1, Idioma.textos.formatoPrimeiraLinhaNaoEJson);
  }

  if (cru is! Map<String, Object?>) {
    return Recusa(1, Idioma.textos.formatoCabecalhoNaoEObjeto);
  }

  if (cru['formato'] != nomeDoFormato) {
    return Recusa(1, Idioma.textos.formatoDesconhecido('${cru['formato']}'));
  }

  final esquema = cru['esquema'];
  if (esquema is! int) {
    return Recusa(1, Idioma.textos.formatoCabecalhoSem('esquema'));
  }
  if (esquema > esquemaLocal) {
    return Recusa(
      1,
      Idioma.textos.formatoVersaoMaisNova(esquema, esquemaLocal),
    );
  }

  final gerado = cru['gerado'];
  final quando = gerado is String ? DateTime.tryParse(gerado) : null;
  if (quando == null) {
    return Recusa(1, Idioma.textos.formatoCabecalhoSem('gerado'));
  }

  final registros = cru['registros'];
  if (registros is! int || registros < 0) {
    return Recusa(1, Idioma.textos.formatoCabecalhoSem('registros'));
  }

  final soma = cru['soma'];
  if (soma is! String || soma.isEmpty) {
    return Recusa(1, Idioma.textos.formatoCabecalhoSem('soma'));
  }

  final de = cru['de'] ?? 1;
  final parte = cru['parte'] ?? 1;
  if (de is! int || parte is! int || de < 1 || parte < 1 || parte > de) {
    return Recusa(1, Idioma.textos.formatoNumeracaoInvalida);
  }
  if (de > 1 && cru['lote'] is! String) {
    return Recusa(1, Idioma.textos.formatoParteSemLote);
  }
  if (de > 1 && cru['somaDaParte'] is! String) {
    return Recusa(1, Idioma.textos.formatoParteSem('somaDaParte'));
  }

  final origem = cru['origem'];
  final lote = cru['lote'];
  final somaDaParte = cru['somaDaParte'];

  return Cabecalho(
    esquema: esquema,
    gerado: quando,
    registros: registros,
    soma: soma,
    origem: origem is String ? origem : null,
    lote: lote is String ? lote : null,
    parte: parte,
    de: de,
    somaDaParte: somaDaParte is String ? somaDaParte : null,
  );
}

String? _iso(DateTime? d) => d?.toUtc().toIso8601String();
