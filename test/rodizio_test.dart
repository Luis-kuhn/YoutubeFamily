import 'package:flutter_test/flutter_test.dart';
import 'package:safeyoutube/dados/rodizio.dart';

/// O cálculo da prateleira do rodízio — docs/rodizio-automatico.md, §3.
///
/// Tudo com `agora` fixo e em horário LOCAL: a troca acontece à meia-noite
/// de quem está com o aparelho, não à meia-noite UTC.
void main() {
  // Segunda-feira, 23/11/2026.
  final segunda = DateTime(2026, 11, 23, 10);
  final desde = DateTime(2026, 11, 2, 9); // também uma segunda

  List<ItemElegivel> itens(int quantos) => [
    for (var i = 0; i < quantos; i++) ItemElegivel(videoId: 'v$i'),
  ];

  PrateleiraDaSemana calcular({
    int total = 20,
    int porVez = 8,
    int dia = 1,
    DateTime? agora,
    DateTime? inicio,
    List<ItemElegivel>? lista,
  }) => calcularPrateleira(
    colecaoId: 'c1',
    itens: lista ?? itens(total),
    porVez: porVez,
    dia: dia,
    desde: inicio ?? desde,
    agora: agora ?? segunda,
  );

  group('a semana', () {
    test('o início da semana é a meia-noite do dia de troca', () {
      expect(inicioDaSemana(segunda, 1), DateTime(2026, 11, 23));
      expect(
        inicioDaSemana(DateTime(2026, 11, 29, 23, 59), 1),
        DateTime(2026, 11, 23),
      );
      // Domingo = 0.
      expect(inicioDaSemana(segunda, 0), DateTime(2026, 11, 22));
    });

    test('domingo 23h59 ainda é a semana k; segunda 00h00 já é k+1', () {
      final k = semanaDoRodizio(
        desde: desde,
        agora: DateTime(2026, 11, 29, 23, 59),
        dia: 1,
      );
      final k1 = semanaDoRodizio(
        desde: desde,
        agora: DateTime(2026, 11, 30),
        dia: 1,
      );
      expect(k1, k + 1);
    });

    test('o dia de troca escolhido é respeitado', () {
      // Troca às quartas: segunda e terça ainda são a semana anterior.
      final terca = semanaDoRodizio(
        desde: desde,
        agora: DateTime(2026, 11, 24, 20),
        dia: 3,
      );
      final quarta = semanaDoRodizio(
        desde: desde,
        agora: DateTime(2026, 11, 25, 0, 1),
        dia: 3,
      );
      expect(quarta, terca + 1);
    });

    test('atravessa o horário de verão sem perder uma troca', () {
      // Semanas seguidas, por um ano inteiro: k cresce de um em um.
      var anterior = semanaDoRodizio(desde: desde, agora: desde, dia: 1);
      for (var s = 1; s <= 53; s++) {
        final k = semanaDoRodizio(
          desde: desde,
          agora: DateTime(2026, 11, 2 + 7 * s, 0, 30),
          dia: 1,
        );
        expect(k, anterior + 1, reason: 'semana $s');
        anterior = k;
      }
    });

    test('a próxima troca é o próximo dia de troca, à meia-noite', () {
      expect(calcular().proximaTroca, DateTime(2026, 11, 30));
      expect(
        calcular(agora: DateTime(2026, 11, 29, 22)).proximaTroca,
        DateTime(2026, 11, 30),
      );
    });
  });

  group('a prateleira', () {
    test('mostra porVez vídeos', () {
      expect(calcular().aVista, hasLength(8));
      expect(calcular().guardados, hasLength(12));
      expect(calcular().girando, isTrue);
    });

    test('com até porVez vídeos, tudo à vista e nada gira', () {
      final p = calcular(total: 8);
      expect(p.aVista, hasLength(8));
      expect(p.girando, isFalse);
      expect(p.guardados, isEmpty);
      expect(p.voltaram, isEmpty);
    });

    test('duas semanas seguidas não repetem enquanto há vídeo de sobra', () {
      final esta = calcular();
      final proxima = calcular(agora: segunda.add(const Duration(days: 7)));
      expect(esta.aVista.intersection(proxima.aVista), isEmpty);
    });

    test('em ⌈total/porVez⌉ semanas, todo vídeo passa pela prateleira', () {
      final vistos = <String>{};
      for (var s = 0; s < 3; s++) {
        vistos.addAll(
          calcular(agora: segunda.add(Duration(days: 7 * s))).aVista,
        );
      }
      expect(vistos, hasLength(20));
    });

    test('é o mesmo resultado em qualquer ordem de entrada', () {
      final a = calcular(lista: itens(20));
      final b = calcular(lista: itens(20).reversed.toList());
      expect(a.aVista, b.aVista);
    });

    test('a ordem do ciclo não depende da ordem de inserção', () {
      List<ItemElegivel> de(List<String> ids) => [
        for (final id in ids) ItemElegivel(videoId: id),
      ];
      expect(
        ordemDoCiclo('c1', de(['a', 'b', 'c', 'd'])),
        ordemDoCiclo('c1', de(['d', 'c', 'b', 'a'])),
      );
    });

    test('a ordem segue o youtubeId, não o id interno do aparelho', () {
      // Mesmo vídeo, ids internos diferentes — como depois da troca.
      final aqui = ordemDoCiclo('c1', [
        for (var i = 0; i < 6; i++)
          ItemElegivel(videoId: 'local-$i', youtubeId: 'yt$i'),
      ]);
      final la = ordemDoCiclo('c1', [
        for (var i = 0; i < 6; i++)
          ItemElegivel(videoId: 'outro-$i', youtubeId: 'yt$i'),
      ]);
      expect(
        aqui.map((id) => id.split('-').last),
        la.map((id) => id.split('-').last),
      );
    });

    test('vídeo posto no meio da semana não mexe na prateleira', () {
      final antes = calcular(total: 20);
      final depois = calcular(
        lista: [
          ...itens(20),
          ItemElegivel(videoId: 'novo', adicionadoEm: segunda),
        ],
      );
      expect(depois.aVista.difference({'novo'}), antes.aVista);
      expect(depois.recemChegados, {'novo'});
    });

    test('vídeo tirado no meio da semana some sem mexer no resto', () {
      final antes = calcular(total: 20);
      final tirado = antes.aVista.first;
      final depois = calcular(
        lista: [
          for (final i in itens(20))
            i.videoId == tirado
                ? ItemElegivel(
                    videoId: tirado,
                    removidoEm: segunda.add(const Duration(hours: 1)),
                  )
                : i,
        ],
        agora: segunda.add(const Duration(hours: 2)),
      );
      expect(depois.aVista, antes.aVista.difference({tirado}));
    });

    test('vídeo tirado antes da troca já sai da conta', () {
      final lista = [
        for (final i in itens(9))
          i.videoId == 'v0'
              ? ItemElegivel(
                  videoId: 'v0',
                  removidoEm: segunda.subtract(const Duration(days: 3)),
                )
              : i,
      ];
      // 8 restantes, 8 por vez: parou de girar.
      final p = calcular(lista: lista);
      expect(p.girando, isFalse);
      expect(p.aVista, hasLength(8));
      expect(p.aVista, isNot(contains('v0')));
    });

    test('"Trocar agora" (recuar o início 7 dias) é a semana seguinte', () {
      final trocado = calcular(inicio: desde.subtract(const Duration(days: 7)));
      final semanaQueVem = calcular(
        agora: segunda.add(const Duration(days: 7)),
      );
      expect(trocado.aVista, semanaQueVem.aVista);
    });

    test('relógio antes do início não quebra a conta', () {
      final p = calcular(agora: DateTime(2026, 10, 1));
      expect(p.aVista, hasLength(8));
      expect(p.voltaram, isEmpty);
    });
  });

  group('recém-chegados', () {
    test('aparecem por cima da conta durante 7 dias', () {
      final ciclo = ordemDoCiclo('c1', itens(20));
      final guardado = calcular().guardados.first;
      expect(ciclo, contains(guardado));

      final lista = [
        for (final i in itens(20))
          i.videoId == guardado
              ? ItemElegivel(
                  videoId: guardado,
                  adicionadoEm: segunda.subtract(const Duration(days: 2)),
                )
              : i,
      ];
      final p = calcular(lista: lista);
      expect(p.aVista, contains(guardado));
      expect(p.aVista, hasLength(9));
      expect(p.recemChegados, {guardado});
      expect(p.guardados, isNot(contains(guardado)));
    });

    test('depois de 7 dias voltam a esperar a vez', () {
      final guardado = calcular().guardados.first;
      final lista = [
        for (final i in itens(20))
          i.videoId == guardado
              ? ItemElegivel(
                  videoId: guardado,
                  adicionadoEm: segunda.subtract(const Duration(days: 8)),
                )
              : i,
      ];
      expect(calcular(lista: lista).aVista, isNot(contains(guardado)));
    });
    test('carimbo no futuro (relógio adiantado de outro aparelho) aparece', () {
      final p = calcular(
        lista: [
          ...itens(20),
          ItemElegivel(
            videoId: 'adiantado',
            adicionadoEm: segunda.add(const Duration(days: 3)),
          ),
        ],
      );
      expect(p.aVista, contains('adiantado'));
    });
  });

  group('"🔄 Voltou!"', () {
    test('só marca quem já esteve na prateleira antes', () {
      // 20 vídeos, 8 por vez. Semanas 0 e 1: todo mundo na primeira
      // passagem. Semana 2: a janela dá a volta e pega 4 da semana 0 —
      // esses voltaram; os outros 4 estreiam.
      for (var s = 0; s < 2; s++) {
        final p = calcular(
          inicio: segunda,
          agora: segunda.add(Duration(days: 7 * s)),
        );
        expect(p.voltaram, isEmpty, reason: 'semana $s');
      }
      final semana0 = calcular(inicio: segunda).aVista;
      final semana2 = calcular(
        inicio: segunda,
        agora: segunda.add(const Duration(days: 14)),
      );
      expect(semana2.voltaram, hasLength(4));
      expect(semana0, containsAll(semana2.voltaram));
      expect(semana2.aVista, containsAll(semana2.voltaram));
    });

    test('quem estava à vista na semana anterior não "voltou"', () {
      final esta = calcular();
      final anterior = calcular(
        agora: segunda.subtract(const Duration(days: 7)),
      );
      expect(esta.voltaram.intersection(anterior.aVista), isEmpty);
    });
  });

  group('guardados', () {
    test('cada guardado sabe em quantas trocas volta', () {
      final p = calcular();
      expect(p.semanasAteVoltar.values, everyElement(inInclusiveRange(1, 3)));
      for (final MapEntry(key: id, value: s) in p.semanasAteVoltar.entries) {
        final la = calcular(agora: segunda.add(Duration(days: 7 * s)));
        expect(la.aVista, contains(id), reason: '$id volta em $s');
      }
    });
  });

  group('escondidosPeloRodizio — §3.3', () {
    final prateleira = PrateleiraDaSemana(
      aVista: const {'a'},
      voltaram: const {},
      recemChegados: const {},
      semanasAteVoltar: const {'b': 1},
      proximaTroca: DateTime(2026, 11, 30),
      girando: true,
    );

    test('guardado na única categoria some', () {
      expect(
        escondidosPeloRodizio(
          categoriasDoVideo: {
            'a': {'c1'},
            'b': {'c1'},
          },
          prateleiras: {'c1': prateleira},
        ),
        {'b'},
      );
    });

    test('guardado numa e presente numa categoria sem rodízio fica', () {
      expect(
        escondidosPeloRodizio(
          categoriasDoVideo: {
            'b': {'c1', 'c2'},
          },
          prateleiras: {'c1': prateleira},
        ),
        isEmpty,
      );
    });

    test('vídeo sem categoria nunca é escondido', () {
      expect(
        escondidosPeloRodizio(
          categoriasDoVideo: const {},
          prateleiras: {'c1': prateleira},
        ),
        isEmpty,
      );
    });
  });
}
