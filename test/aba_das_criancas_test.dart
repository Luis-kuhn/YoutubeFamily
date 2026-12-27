import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:safeyoutube/dados/banco.dart';
import 'package:safeyoutube/telas/area_de_pais.dart';
import 'package:safeyoutube/telas/historico.dart';
import 'package:safeyoutube/telas/perfis.dart';
import 'package:safeyoutube/telas/tempo_de_tela.dart';

/// A aba Crianças: um cartão por criança, e embaixo de cada uma o que é só
/// dela — o que assistiu, o tempo de tela e os apps (estes só onde há apps
/// para liberar; num teste o canal nativo não responde, e eles não vêm).
void main() {
  late Banco banco;
  final agora = DateTime.utc(2026, 12, 19, 12);

  setUp(() async {
    banco = Banco(NativeDatabase.memory());
    await banco
        .into(banco.familias)
        .insert(
          FamiliasCompanion.insert(id: 'f1', nome: 'Casa', criadaEm: agora),
        );
  });

  tearDown(() => banco.close());

  Future<void> criancas() async {
    for (final (id, nome) in [('p1', 'Ana'), ('p2', 'Bia')]) {
      await banco
          .into(banco.perfisDeCrianca)
          .insert(
            PerfisDeCriancaCompanion.insert(
              id: id,
              familiaId: 'f1',
              nome: nome,
            ),
          );
    }
    await banco.definirRegraDeTempo(
      perfilId: 'p1',
      minutosPorDia: 60,
      agora: agora,
    );
  }

  Future<void> montar(
    WidgetTester tester, {
    Size tamanho = const Size(1600, 900),
  }) async {
    tester.view.physicalSize = tamanho;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        home: AreaDePais(
          banco: banco,
          familiaId: 'f1',
          superficieDoPreVoo: const SizedBox.shrink(),
          abaInicial: AbaDosPais.criancas,
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('cada criança mostra o tempo de hoje contra o limite dela', (
    tester,
  ) async {
    await criancas();
    await montar(tester);

    expect(find.text('Ana'), findsOneWidget);
    expect(find.text('Bia'), findsOneWidget);
    expect(find.text('0 de 60 min hoje'), findsOneWidget);
    expect(find.text('Sem limite · 0 min hoje'), findsOneWidget);
    expect(find.text('O que assistiu'), findsNWidgets(2));
    expect(find.text('Adicionar ou remover crianças'), findsOneWidget);
  });

  testWidgets('o tempo de tela abre só o da criança', (tester) async {
    await criancas();
    await montar(tester);

    await tester.tap(find.text('0 de 60 min hoje'));
    await tester.pumpAndSettle();

    expect(find.byType(TelaTempoDeTela), findsOneWidget);
    // No cabeçalho e no cartão da regra.
    expect(find.text('Ana'), findsWidgets);
    expect(find.text('Bia'), findsNothing);
  });

  testWidgets('o histórico abre já na criança, sem a escolha', (tester) async {
    await criancas();
    await montar(tester);

    await tester.tap(
      find
          .byWidgetPredicate((w) => w is Text && w.data == 'O que assistiu')
          .last,
    );
    await tester.pumpAndSettle();

    expect(find.byType(TelaHistorico), findsOneWidget);
    expect(find.text('Bia'), findsOneWidget, reason: 'o nome no cabeçalho');
    expect(find.text('Ana'), findsNothing);
  });

  testWidgets('sem crianças, convida a criar a primeira', (tester) async {
    await montar(tester);

    expect(find.text('Nenhuma criança ainda'), findsOneWidget);
    await tester.tap(find.text('Adicionar criança'));
    await tester.pumpAndSettle();
    expect(find.byType(TelaPerfis), findsOneWidget);
  });

  testWidgets('no celular em pé, nada estoura', (tester) async {
    await criancas();
    await montar(tester, tamanho: const Size(390, 844));
    expect(tester.takeException(), isNull);
  });
}
