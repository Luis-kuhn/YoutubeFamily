import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:safeyoutube/dados/banco.dart';
import 'package:safeyoutube/main.dart';
import 'package:safeyoutube/telas/seletor_de_perfil.dart';
import 'package:safeyoutube/telas/tempo_de_tela.dart';
import 'package:safeyoutube/tempo/politica_de_tempo.dart';
import 'package:safeyoutube/ui/modo_tv.dart';

/// As telas do tempo de tela, operadas por controle remoto — §9 e §12.
///
/// O banco já é coberto por `tempo_de_tela_test.dart`; o que se prova aqui é
/// o que só aparece montado: que a criança barrada vê a mensagem em vez da
/// roda de avatares, e que os steppers da área de pais são ALCANÇÁVEIS pela
/// seta — a armadilha que a `TelaPerfis` documenta (o que não é focável não
/// existe num Fire Stick).
void main() {
  late Banco banco;
  final agora = DateTime.utc(2026, 9, 5, 12);

  setUp(() async {
    banco = Banco(NativeDatabase.memory());
    await banco
        .into(banco.familias)
        .insert(
          FamiliasCompanion.insert(id: 'f1', nome: 'Casa', criadaEm: agora),
        );
    await banco
        .into(banco.perfisDeCrianca)
        .insert(
          PerfisDeCriancaCompanion.insert(
            id: 'p1',
            familiaId: 'f1',
            nome: 'Ana',
          ),
        );
    ModoTv.ativo.value = true;
    FocusManager.instance.highlightStrategy =
        FocusHighlightStrategy.alwaysTraditional;
  });

  tearDown(() async {
    ModoTv.ativo.value = false;
    await banco.close();
  });

  Future<void> montar(WidgetTester tester, Widget tela) async {
    tester.view.physicalSize = const Size(1920, 1080);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MaterialApp(
        home: SessaoDoApp(banco: banco, familiaId: 'f1', child: tela),
      ),
    );
    await tester.pump(const Duration(milliseconds: 300));
  }

  String? focado() => FocusManager.instance.primaryFocus?.debugLabel;

  /// Põe o foco num nó pelo rótulo, sem depender do caminho até ele.
  void focar(String rotulo) {
    FocusManager.instance.rootScope.descendants
        .firstWhere((n) => n.debugLabel == rotulo)
        .requestFocus();
  }

  Future<void> tecla(WidgetTester tester, LogicalKeyboardKey k) async {
    await tester.sendKeyEvent(k);
    await tester.pump(const Duration(milliseconds: 300));
  }

  /// Percorre a tela com uma direção e devolve tudo que recebeu foco.
  Future<Set<String>> varrer(
    WidgetTester tester,
    LogicalKeyboardKey direcao, {
    int passos = 14,
  }) async {
    final vistos = <String>{};
    for (var i = 0; i < passos; i++) {
      await tecla(tester, direcao);
      final onde = focado();
      if (onde != null) vistos.add(onde);
    }
    return vistos;
  }

  group('seletor de perfil', () {
    testWidgets('sem regra, entrar no perfil abre a home', (tester) async {
      await montar(tester, const SeletorDePerfil());
      await tester.tap(find.text('Ana'));
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.text('Acabou o tempo de hoje'), findsNothing);
      expect(find.text('Agora não é hora de assistir'), findsNothing);
    });

    testWidgets('fora da janela, a criança vê o recado do horário', (
      tester,
    ) async {
      // Uma faixa que já fechou, seja qual for a hora em que o teste rodar:
      // início e fim na mesma hora do dia, com o "agora" fora dela.
      final hora = DateTime.now().hour;
      await banco.definirRegraDeTempo(
        perfilId: 'p1',
        horaInicio: (hora + 2) % 24,
        horaFim: (hora + 3) % 24,
      );

      await montar(tester, const SeletorDePerfil());
      await tester.tap(find.text('Ana'));
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.text('Agora não é hora de assistir'), findsOneWidget);
      // Minuto extra não abre faixa de horário — oferecer o botão faria o
      // adulto digitar o PIN e não ver nada mudar.
      expect(find.text('Mais tempo'), findsNothing);
    });

    testWidgets('dia que a regra não cobre fala do DIA, sem "Mais tempo"', (
      tester,
    ) async {
      await banco.definirRegraDeTempo(perfilId: 'p1', minutosPorDia: 60);
      // A regra cobre todo dia MENOS hoje, seja qual for o dia em que o teste
      // rodar. `diasSemana` não passa por `definirRegraDeTempo` — só o
      // importador de catálogo a escreve, que é justamente por onde o
      // bloqueio por dia chega no aparelho.
      final hoje = PoliticaDeTempo.diaDaSemana(DateTime.now());
      final outros = [
        for (var d = 0; d < 7; d++)
          if (d != hoje) d,
      ];
      await (banco.update(banco.regrasDeTempo)
            ..where((r) => r.perfilId.equals('p1')))
          .write(RegrasDeTempoCompanion(diasSemana: Value(outros.join(','))));
      await banco.definirPin(hash: 'h', salt: 's');

      await montar(tester, const SeletorDePerfil());
      await tester.tap(find.text('Ana'));
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.text('Hoje não é dia de assistir'), findsOneWidget);
      // Minuto extra soma ao limite do dia; não abre um dia que a regra não
      // cobre — mesmo motivo pelo qual a faixa de horário não oferece.
      expect(find.text('Mais tempo'), findsNothing);
    });

    testWidgets('limite estourado oferece "Mais tempo", e ele é focável', (
      tester,
    ) async {
      await banco.definirRegraDeTempo(perfilId: 'p1', minutosPorDia: 1);
      final evento = await banco.iniciarEvento(perfilId: 'p1', videoId: 'v1');
      await banco.acumularNoEvento(
        eventoId: evento,
        segundos: 120,
        posicaoSeg: 120,
      );
      // O botão só existe com PIN no aparelho: sem ele, seria a própria
      // criança liberando o próprio tempo.
      await banco.definirPin(hash: 'h', salt: 's');

      await montar(tester, const SeletorDePerfil());
      await tester.tap(find.text('Ana'));
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.text('Acabou o tempo de hoje'), findsOneWidget);
      expect(find.text('Mais tempo'), findsOneWidget);

      final vistos = await varrer(tester, LogicalKeyboardKey.arrowRight);
      vistos.addAll(await varrer(tester, LogicalKeyboardKey.arrowLeft));
      expect(
        vistos,
        containsAll(['mais-tempo', 'voltar-do-bloqueio']),
        reason: 'botão que a seta não alcança não existe num Fire Stick',
      );
    });
  });

  group('tela de tempo na área de pais', () {
    Future<void> abrir(WidgetTester tester) =>
        montar(tester, TelaTempoDeTela(banco: banco, familiaId: 'f1'));

    testWidgets('perfil sem regra abre como "Sem limite"', (tester) async {
      await abrir(tester);
      expect(find.text('Ana'), findsOneWidget);
      expect(find.text('Sem limite'), findsOneWidget);
    });

    testWidgets('o + grava o limite e o − volta para sem limite', (
      tester,
    ) async {
      await abrir(tester);

      // O `+` do stepper de minutos.
      final mais = find.descendant(
        of: find.byType(TelaTempoDeTela),
        matching: find.text('+'),
      );
      await tester.tap(mais.first);
      await tester.pump(const Duration(milliseconds: 300));

      expect((await banco.regraDeTempo('p1'))!.minutosPorDia, 15);
      expect(find.text('15 min'), findsOneWidget);

      final menos = find.descendant(
        of: find.byType(TelaTempoDeTela),
        matching: find.text('−'),
      );
      await tester.tap(menos.first);
      await tester.pump(const Duration(milliseconds: 300));

      // Zero é "sem limite", não "não pode nada": um limite de zero minuto
      // trancaria a criança para sempre.
      expect((await banco.regraDeTempo('p1'))!.minutosPorDia, isNull);
      expect(find.text('Sem limite'), findsOneWidget);
    });

    testWidgets('a pausa por sessão sobrevive a mexer nos minutos', (
      tester,
    ) async {
      await abrir(tester);
      final mais = find.descendant(
        of: find.byType(TelaTempoDeTela),
        matching: find.text('+'),
      );

      // Sem faixa de horário: o último `+` é o da pausa, o primeiro o dos
      // minutos.
      await tester.tap(mais.last);
      await tester.pump(const Duration(milliseconds: 300));
      expect((await banco.regraDeTempo('p1'))!.videosPorSessao, 1);
      expect(find.text('1 vídeo'), findsOneWidget);

      // `definirRegraDeTempo` grava a linha inteira: se a tela esquecesse
      // de repassar a pausa, mexer nos minutos a apagaria calada.
      await tester.tap(mais.first);
      await tester.pump(const Duration(milliseconds: 300));
      final regra = (await banco.regraDeTempo('p1'))!;
      expect(regra.minutosPorDia, 15);
      expect(regra.videosPorSessao, 1);
    });

    testWidgets('pôr horário grava a faixa e mostra os dois steppers', (
      tester,
    ) async {
      await abrir(tester);

      await tester.tap(find.text('Pôr horário'));
      await tester.pump(const Duration(milliseconds: 300));

      final regra = await banco.regraDeTempo('p1');
      expect(regra!.horaInicio, 9);
      expect(regra.horaFim, 20);
      expect(find.text('Começa'), findsOneWidget);
      expect(find.text('Termina'), findsOneWidget);
      expect(find.text('Tirar horário'), findsOneWidget);
    });

    testWidgets('a seta alcança os dois lados de cada stepper', (tester) async {
      await abrir(tester);
      await tester.tap(find.text('Pôr horário'));
      await tester.pump(const Duration(milliseconds: 300));

      // Asserção direta, e não uma varredura por direção como a de
      // `foco_area_de_pais_test`: a política direcional do Flutter guarda o
      // caminho percorrido e o refaz quando a direção inverte, então uma
      // varredura solta deixa botões de fora sem que eles sejam
      // inalcançáveis de verdade. O gesto que interessa aqui é curto e
      // específico — estou na linha, ando para o lado.
      for (final linha in ['minutos-Ana', 'inicio-Ana', 'fim-Ana']) {
        focar('$linha-menos');
        await tester.pump(const Duration(milliseconds: 300));
        await tecla(tester, LogicalKeyboardKey.arrowRight);
        expect(
          focado(),
          '$linha-mais',
          reason: 'o + de $linha não é alcançável a partir do −',
        );
      }
    });

    testWidgets('descer do botão de horário cai no stepper de baixo', (
      tester,
    ) async {
      await abrir(tester);
      await tester.tap(find.text('Pôr horário'));
      await tester.pump(const Duration(milliseconds: 300));

      // Guarda o alinhamento em coluna dos controles do cartão: a travessia
      // direcional escolhe por sobreposição horizontal, e é isso que faz
      // descer do botão de horário cair no primeiro stepper da faixa em vez
      // de num vizinho arbitrário.
      focar('janela-Ana');
      await tester.pump(const Duration(milliseconds: 300));
      await tecla(tester, LogicalKeyboardKey.arrowDown);

      expect(focado(), isNot('janela-Ana'));
      expect(focado(), startsWith('inicio-Ana'));
    });
  });
}
