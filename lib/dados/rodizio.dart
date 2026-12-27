/// Rodízio de vídeos por categoria — docs/rodizio-automatico.md, §3.
///
/// **A prateleira é calculada, nunca gravada.** Sai da configuração da
/// categoria, dos itens dela, da data e de uma ordem fixa por vídeo. É o que
/// faz a TV da avó, que só recebe o catálogo pela troca, mostrar os mesmos
/// vídeos que o tablet da sala sem nenhum estado a mais viajar: não existe
/// "quem está na prateleira" para ficar velho ou divergir.
///
/// Nada aqui lê o relógio. `agora` é sempre do chamador: um cálculo de
/// semana com `DateTime.now()` por dentro passa no teste hoje e quebra na
/// segunda-feira seguinte.
library;

import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';

/// Quantos vídeos à vista o pai pode escolher. Botões, não campo numérico —
/// o controle remoto não digita bem.
const opcoesDePorVez = [4, 6, 8, 12];

/// Padrão de "trocar toda": segunda.
const diaDeTrocaPadrao = 1;

/// Quanto tempo um vídeo recém-posto na categoria fica à vista por fora da
/// conta, para o pai que acabou de adicionar não achar que não funcionou.
const folgaDeRecemChegado = Duration(days: 7);

/// Um item da categoria que pode entrar na conta: o vídeo está aprovado e
/// apto NA FAMÍLIA. Bloqueado, pendente ou inapto não ocupa vaga — a conta
/// é da família, e não do perfil, senão cada filho veria uma prateleira
/// diferente na mesma categoria.
@immutable
///
/// Inclui o item TIRADO da categoria ([removidoEm]): ele continua contando
/// no ciclo até a próxima troca, só não aparece. Ver [calcularPrateleira].
class ItemElegivel {
  const ItemElegivel({
    required this.videoId,
    this.youtubeId,
    this.adicionadoEm,
    this.removidoEm,
  });

  final String videoId;

  /// O que decide o lugar do vídeo no ciclo. Tem que ser o `youtubeId`, e
  /// não o [videoId]: o id interno é outro em cada aparelho (o importador
  /// da troca cria o seu), e com ele a TV da avó montava outra prateleira.
  /// Medido no teste de ida e volta.
  final String? youtubeId;

  String get chaveDoCiclo => youtubeId ?? videoId;

  /// Quando entrou na categoria (`ItensDaColecao.atualizadoEm`). `null` =
  /// antigo, sem folga.
  final DateTime? adicionadoEm;

  /// Quando saiu (`ItensDaColecao.deletadoEm`). `null` = está lá.
  final DateTime? removidoEm;

  bool get atual => removidoEm == null;
}

/// O que a categoria mostra nesta semana.
@immutable
class PrateleiraDaSemana {
  const PrateleiraDaSemana({
    required this.aVista,
    required this.voltaram,
    required this.recemChegados,
    required this.semanasAteVoltar,
    required this.proximaTroca,
    required this.girando,
  });

  /// Os videoIds à vista — a janela da semana mais os recém-chegados.
  final Set<String> aVista;

  /// Subconjunto de [aVista]: já estiveram na prateleira antes, descansaram
  /// e voltaram nesta semana. É o "🔄 Voltou!".
  final Set<String> voltaram;

  /// Subconjunto de [aVista]: à vista por terem acabado de chegar, e não
  /// pela vez deles no ciclo.
  final Set<String> recemChegados;

  /// Para cada guardado, em quantas trocas ele volta (1 = na próxima).
  final Map<String, int> semanasAteVoltar;

  /// Meia-noite local do próximo dia de troca.
  final DateTime proximaTroca;

  /// `false` quando a categoria tem até [porVez] vídeos: tudo à vista, nada
  /// gira.
  final bool girando;

  Set<String> get guardados => semanasAteVoltar.keys.toSet();
}

/// Início do ciclo quando a categoria não diz — um arquivo de troca que
/// trouxe `porVez` sem `desde`. Uma segunda, para a conta não depender de
/// qual dia de troca foi escolhido.
final inicioDoCicloPadrao = DateTime(2026, 1, 5);

/// Meia-noite local do dia de troca mais recente, até [momento] inclusive.
///
/// [dia] segue a convenção de `RegrasDeTempo.diasSemana`: 0 = domingo.
DateTime inicioDaSemana(DateTime momento, int dia) {
  final local = momento.toLocal();
  final hoje = DateTime(local.year, local.month, local.day);
  final diaDart = dia == 0 ? DateTime.sunday : dia;
  final atras = (hoje.weekday - diaDart) % 7;
  return DateTime(hoje.year, hoje.month, hoje.day - atras);
}

/// Quantas trocas houve entre [desde] e [agora]. Negativa se [agora] vem
/// antes (relógio voltou), o que só desloca a janela.
int semanaDoRodizio({
  required DateTime desde,
  required DateTime agora,
  required int dia,
}) {
  final a = inicioDaSemana(desde, dia);
  final b = inicioDaSemana(agora, dia);
  // Em horas e arredondado: um dia com horário de verão tem 23 ou 25 h, e
  // `inDays` truncaria uma semana de 167 h para 6 dias.
  final dias = (b.difference(a).inHours / 24).round();
  return (dias / 7).floor();
}

/// A ordem do ciclo: fixa por vídeo, independente da ordem de inserção.
///
/// `sha1`, e não `String.hashCode`: este número precisa ser o mesmo no
/// celular, na TV e no web, e o `hashCode` não promete isso. Hoje
/// `porNaColecao` grava todo item com `ordem` 0, então a ordem do item não
/// serviria; e uma ordem por inserção empurraria o ciclo inteiro a cada
/// vídeo novo. O `colecaoId` entra no hash para o mesmo vídeo em duas
/// categorias não cair sempre na mesma fase das duas. Ele viaja igual na
/// troca; o id interno do vídeo não (ver [ItemElegivel.youtubeId]).
///
/// Devolve os [ItemElegivel.videoId], na ordem do ciclo.
List<String> ordemDoCiclo(String colecaoId, Iterable<ItemElegivel> itens) {
  final porVideo = {for (final i in itens) i.videoId: i.chaveDoCiclo};
  final comChave =
      [
        for (final MapEntry(key: id, value: chave) in porVideo.entries)
          (sha1.convert(utf8.encode('$colecaoId:$chave')).toString(), id),
      ]..sort((a, b) {
        final c = a.$1.compareTo(b.$1);
        return c != 0 ? c : a.$2.compareTo(b.$2);
      });
  return [for (final (_, id) in comChave) id];
}

/// A prateleira da semana de uma categoria — §3.2.
///
/// **Quem conta no ciclo é congelado no início da semana.** O início da
/// janela é `k·n mod L`, e mudar `L` no meio da semana deslocaria esse
/// início por um valor qualquer depois de algumas voltas — a prateleira
/// inteira trocaria porque o pai pôs um vídeo. Por isso:
///
///  * vídeo posto DEPOIS da troca não entra na conta até a próxima; aparece
///    como recém-chegado, por fora;
///  * vídeo tirado depois da troca continua contando até a próxima; só não
///    aparece.
///
/// Bloquear ou aprovar um vídeo no meio da semana ainda muda `L` — é o pai
/// mexendo na área de pais, não a criança assistindo, e a conta se acerta
/// na troca seguinte.
PrateleiraDaSemana calcularPrateleira({
  required String colecaoId,
  required List<ItemElegivel> itens,
  required int porVez,
  required int dia,
  required DateTime? desde,
  required DateTime agora,
}) {
  final inicio = inicioDaSemana(agora, dia);
  final proximaTroca = DateTime(inicio.year, inicio.month, inicio.day + 7);
  final n = porVez < 1 ? 1 : porVez;

  final atuais = {
    for (final i in itens)
      if (i.atual) i.videoId,
  };
  final recem = <String>{
    for (final i in itens)
      // Carimbo no futuro também conta: veio de um aparelho com o relógio
      // adiantado, pela troca. Sem isto o item não seria membro do ciclo
      // (entrou "depois" da troca) nem recém-chegado — e sumiria.
      if (i.atual &&
          i.adicionadoEm != null &&
          agora.difference(i.adicionadoEm!) < folgaDeRecemChegado)
        i.videoId,
  };
  final membros = [
    for (final i in itens)
      if ((i.adicionadoEm == null || !i.adicionadoEm!.isAfter(inicio)) &&
          (i.removidoEm == null || i.removidoEm!.isAfter(inicio)))
        i,
  ];

  final ciclo = ordemDoCiclo(colecaoId, membros);
  final total = ciclo.length;

  if (total <= n) {
    return PrateleiraDaSemana(
      aVista: atuais,
      voltaram: const {},
      recemChegados: const {},
      semanasAteVoltar: const {},
      proximaTroca: proximaTroca,
      girando: false,
    );
  }

  final k = semanaDoRodizio(
    desde: desde ?? inicioDoCicloPadrao,
    agora: agora,
    dia: dia,
  );

  bool naJanela(int posicao, int semana) {
    final inicioDaJanela = (semana * n) % total;
    final distancia = (posicao - inicioDaJanela) % total;
    return distancia < n;
  }

  final janela = <String>{};
  final voltaram = <String>{};
  final semanasAteVoltar = <String, int>{};
  // Em ⌈total/n⌉ semanas a janela passa por todas as posições.
  final voltaCompleta = (total + n - 1) ~/ n;

  for (var p = 0; p < total; p++) {
    final id = ciclo[p];
    if (!atuais.contains(id)) continue;
    if (naJanela(p, k)) {
      janela.add(id);
      // Já esteve antes: a primeira passagem da posição p é na semana p ~/ n.
      // Posições mudam quando a conta muda de uma semana para outra — é só
      // uma etiqueta, e o erro possível é um "Voltou!" a menos ou a mais.
      final primeiraVez = p ~/ n;
      if (!naJanela(p, k - 1) && k > primeiraVez && !recem.contains(id)) {
        voltaram.add(id);
      }
    } else if (!recem.contains(id)) {
      for (var s = 1; s <= voltaCompleta; s++) {
        if (naJanela(p, k + s)) {
          semanasAteVoltar[id] = s;
          break;
        }
      }
    }
  }

  // Recém-chegado que já ganhou a vez no ciclo não é "extra".
  final extras = recem.difference(janela);
  return PrateleiraDaSemana(
    aVista: {...janela, ...extras},
    voltaram: voltaram,
    recemChegados: extras,
    semanasAteVoltar: semanasAteVoltar,
    proximaTroca: proximaTroca,
    girando: true,
  );
}

/// Quem fica escondido de um perfil por causa do rodízio — §3.3.
///
/// Um vídeo some **só se** está guardado em pelo menos uma categoria com
/// rodízio **e** não está à vista em nenhuma outra categoria que vale para o
/// perfil. Aparecer numa basta.
///
/// [categoriasDoVideo]: para cada vídeo, as categorias que valem para o
/// perfil e o contêm. [prateleiras]: só as categorias com rodízio.
Set<String> escondidosPeloRodizio({
  required Map<String, Set<String>> categoriasDoVideo,
  required Map<String, PrateleiraDaSemana> prateleiras,
}) {
  final escondidos = <String>{};
  for (final MapEntry(key: videoId, value: categorias)
      in categoriasDoVideo.entries) {
    var guardadoEmAlguma = false;
    var aVistaEmAlguma = false;
    for (final c in categorias) {
      final prateleira = prateleiras[c];
      if (prateleira == null || prateleira.aVista.contains(videoId)) {
        aVistaEmAlguma = true;
        break;
      }
      guardadoEmAlguma = true;
    }
    if (guardadoEmAlguma && !aVistaEmAlguma) escondidos.add(videoId);
  }
  return escondidos;
}
