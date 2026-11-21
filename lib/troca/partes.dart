/// Colagem em partes — §2.3 do plano.
///
/// O Fire Stick abre um QR quando o campo de texto ganha foco: o pai lê pelo
/// celular e escreve de lá. É o caminho de importação na TV que não exige
/// `adb`, então é o que serve para a casa da avó. O que essa ponte não
/// aguenta é um catálogo inteiro numa tacada — daí a exportação sair em
/// partes numeradas, e esta classe juntá-las de volta.
///
/// O corte é **sempre** em quebra de linha: cada parte continua sendo JSONL
/// válido, e uma parte que chegou torta é recolada sozinha sem refazer o
/// resto.
library;

import 'formato.dart';

/// Ponto de partida, não constante sagrada: é limite prático da ponte de
/// digitação da Fire OS, que não dá para deduzir — tem que medir no aparelho.
const caracteresPorParteNaTv = 4000;

/// Normaliza um texto colado em linhas de dados.
///
/// Existe UMA definição de "as linhas do corpo", usada para escrever e para
/// conferir a soma. Se o exportador e o importador discordassem sobre um
/// `\r` a mais, toda colagem falharia na verificação — e a mensagem diria
/// "arquivo corrompido" para um arquivo intacto.
List<String> normalizarLinhas(String texto) =>
    texto.split('\n').map((l) => l.trim()).where((l) => l.isNotEmpty).toList();

/// Corta o corpo em partes já com cabeçalho, prontas para colar.
///
/// [maxPorParte] conta caracteres do corpo. Uma linha maior que isso sai
/// sozinha na parte dela: cortar no meio de um objeto JSON produziria duas
/// metades que não são JSON — exatamente o que o formato existe para evitar.
List<String> cortarEmPartes(
  List<String> linhasDeDados, {
  required int esquema,
  required DateTime gerado,
  required String lote,
  String? origem,
  int maxPorParte = caracteresPorParteNaTv,
}) {
  final soma = somaDe(linhasDeDados);
  final grupos = <List<String>>[];
  var atual = <String>[];
  var tamanho = 0;

  for (final linha in linhasDeDados) {
    if (atual.isNotEmpty && tamanho + linha.length + 1 > maxPorParte) {
      grupos.add(atual);
      atual = <String>[];
      tamanho = 0;
    }
    atual.add(linha);
    tamanho += linha.length + 1;
  }
  if (atual.isNotEmpty || grupos.isEmpty) grupos.add(atual);

  return [
    for (var i = 0; i < grupos.length; i++)
      [
        linhaDeCabecalho(
          Cabecalho(
            esquema: esquema,
            gerado: gerado,
            registros: linhasDeDados.length,
            soma: soma,
            origem: origem,
            lote: lote,
            parte: i + 1,
            de: grupos.length,
            somaDaParte: somaDe(grupos[i]),
          ),
        ),
        ...grupos[i],
      ].join('\n'),
  ];
}

/// O que uma colagem produziu.
sealed class ResultadoDeParte {
  const ResultadoDeParte();
}

class ParteAceita extends ResultadoDeParte {
  const ParteAceita({
    required this.parte,
    required this.total,
    required this.recebidas,
    required this.faltando,
    required this.repetida,
  });

  final int parte;
  final int total;
  final int recebidas;

  /// Números que ainda faltam, em ordem — é o que a tela mostra.
  final List<int> faltando;

  /// Já tinha sido colada antes. Não é erro: colar duas vezes acontece.
  final bool repetida;

  bool get completo => faltando.isEmpty;
}

class ParteRecusada extends ResultadoDeParte {
  const ParteRecusada(this.recusa);
  final Recusa recusa;
}

/// Junta as partes coladas, em qualquer ordem.
///
/// Guarda o texto, não o conteúdo interpretado: quem julga os registros é o
/// validador, depois que o conjunto fecha. Aqui só se cuida de o conjunto ser
/// o mesmo conjunto e estar inteiro.
class MontadorDePartes {
  MontadorDePartes({required this.esquemaLocal});

  final int esquemaLocal;

  final _partes = <int, List<String>>{};
  Cabecalho? _primeiro;

  Cabecalho? get cabecalho => _primeiro;
  bool get vazio => _partes.isEmpty;
  bool get completo => _primeiro != null && _partes.length == _primeiro!.de;

  void limpar() {
    _partes.clear();
    _primeiro = null;
  }

  ResultadoDeParte aceitar(String colado) {
    if (colado.length > limiteDeCaracteres) {
      return const ParteRecusada(Recusa(0, 'texto grande demais'));
    }

    final linhas = normalizarLinhas(colado);
    if (linhas.isEmpty) {
      return const ParteRecusada(Recusa(0, 'não veio nada'));
    }
    if (linhas.length > limiteDeLinhas) {
      return const ParteRecusada(Recusa(0, 'linhas demais'));
    }

    final lido = lerCabecalho(linhas.first, esquemaLocal: esquemaLocal);
    if (lido is Recusa) return ParteRecusada(lido);
    final cabecalho = lido as Cabecalho;
    final corpo = linhas.sublist(1);

    // A soma da parte confere ESTA colagem na hora, antes de qualquer
    // acumulação: é ela que pega o texto que veio cortado pela ponte.
    if (cabecalho.emPartes && somaDe(corpo) != cabecalho.somaDaParte) {
      return ParteRecusada(
        Recusa(
          0,
          'a parte ${cabecalho.parte} chegou incompleta ou alterada. '
          'Cole ela de novo, do começo ao fim.',
        ),
      );
    }

    final anterior = _primeiro;
    if (anterior != null) {
      // O erro silencioso mais provável desta tela: casar a parte 2 de uma
      // exportação com a parte 3 de outra. As duas colam, as duas conferem
      // sozinhas, e o resultado é um catálogo que nunca existiu.
      if (anterior.lote != cabecalho.lote) {
        return const ParteRecusada(
          Recusa(
            0,
            'esta parte é de outra exportação. Use as partes de uma '
            'exportação só, ou comece de novo.',
          ),
        );
      }
      if (anterior.de != cabecalho.de || anterior.soma != cabecalho.soma) {
        return const ParteRecusada(
          Recusa(0, 'esta parte não combina com as que já foram coladas.'),
        );
      }
    } else {
      _primeiro = cabecalho;
    }

    final repetida = _partes.containsKey(cabecalho.parte);
    _partes[cabecalho.parte] = corpo;

    final faltando = [
      for (var i = 1; i <= cabecalho.de; i++)
        if (!_partes.containsKey(i)) i,
    ];

    return ParteAceita(
      parte: cabecalho.parte,
      total: cabecalho.de,
      recebidas: _partes.length,
      faltando: faltando,
      repetida: repetida,
    );
  }

  /// O corpo inteiro, na ordem das partes — só quando tudo chegou.
  ///
  /// Devolve [Recusa] quando o conjunto fechado não bate com o que o
  /// cabeçalho promete: contagem e soma do TODO, que nenhuma parte sozinha
  /// consegue garantir.
  Object corpo() {
    final cabecalho = _primeiro;
    if (cabecalho == null || !completo) {
      return const Recusa(0, 'ainda faltam partes');
    }

    final linhas = [for (var i = 1; i <= cabecalho.de; i++) ..._partes[i]!];

    if (linhas.length != cabecalho.registros) {
      return Recusa(
        0,
        'o arquivo diz ter ${cabecalho.registros} registros e chegaram '
        '${linhas.length}. Recomece a colagem.',
      );
    }
    if (somaDe(linhas) != cabecalho.soma) {
      return const Recusa(
        0,
        'o conjunto não confere. Recomece a colagem, ou exporte de novo.',
      );
    }
    return linhas;
  }
}
