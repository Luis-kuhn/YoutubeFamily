import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:safeyoutube/dados/banco.dart';
import 'package:safeyoutube/dados/enums.dart';
import 'package:safeyoutube/telas/colecoes.dart';
import 'package:safeyoutube/telas/rodizio_da_categoria.dart';
import 'package:safeyoutube/ui/modo_tv.dart';

/// A tela do rodízio de uma categoria — docs/rodizio-automatico.md, §5.1.
void main() {
  late Banco banco;
  late String musica;
  // Segunda-feira, 23/11/2026.
  final agora = DateTime(2026, 11, 23, 10);
  final antigo = agora.subtract(const Duration(days: 40));

  setUp(() async {
    banco = Banco(NativeDatabase.memory());
    await banco
        .into(banco.familias)
        .insert(
          FamiliasCompanion.insert(id: 'f1', nome: 'Casa', criadaEm: antigo),
        );
    musica = await banco.criarColecao(
      familiaId: 'f1',
      nome: 'Música',
      icone: '🎵',
    );
    for (var i = 0; i < 12; i++) {
      final id = 'v$i';
      await banco
          .into(banco.videos)
          .insert(
            VideosCompanion.insert(
              id: id,
              youtubeId: 'video${i.toString().padLeft(2, '0')}abcd',
              titulo: 'Vídeo $i',
              thumbUrl: 'https://i.ytimg.com/vi/x/hqdefault.jpg',
              aptidao: const Value(Aptidao.ok),
            ),
          );
      await banco
          .into(banco.videosDaFamilia)
          .insert(
            VideosDaFamiliaCompanion.insert(
              id: 'fv$i',
              familiaId: 'f1',
              videoId: id,
              estado: EstadoDoVideo.aprovado,
              criadoEm: antigo,
            ),
          );
      await banco.porNaColecao(colecaoId: musica, videoId: id, agora: antigo);
    }
  });

  tearDown(() async {
    ModoTv.ativo.value = false;
    await banco.close();
  });

  Future<void> montar(WidgetTester tester, Widget tela) async {
    tester.view.physicalSize = const Size(1920, 1080);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MaterialApp(home: Scaffold(body: tela)));
    await tester.pumpAndSettle();
  }

  Widget tela() => TelaRodizioDaCategoria(
    banco: banco,
    familiaId: 'f1',
    colecaoId: musica,
    relogio: () => agora,
  );

  Future<void> tocar(WidgetTester tester, String texto) async {
    await tester.tap(find.text(texto));
    await tester.pumpAndSettle();
  }

  testWidgets('ligar mostra a prateleira e os guardados', (tester) async {
    await montar(tester, tela());
    expect(find.text('Desligado'), findsOneWidget);
    expect(find.textContaining('na prateleira'), findsNothing);

    await tocar(tester, 'Desligado');
    expect(find.text('Ligado'), findsOneWidget);
    // Padrão: 8 à vista.
    expect(
      find.text(
        '8 na prateleira esta semana · 4 guardados · '
        'próxima troca segunda, 30/11',
      ),
      findsOneWidget,
    );

    await tocar(tester, '4');
    expect(
      find.textContaining('4 na prateleira esta semana · 8 guardados'),
      findsOneWidget,
    );
    expect(
      find.textContaining('guardado — volta'),
      findsNWidgets(8),
      reason: 'cada guardado diz quando volta',
    );
  });

  testWidgets('o dia de troca muda a próxima troca', (tester) async {
    await banco.definirRodizio(colecaoId: musica, porVez: 4, agora: antigo);
    await montar(tester, tela());
    await tocar(tester, 'qui');
    expect(find.textContaining('próxima troca quinta, 26/11'), findsOneWidget);
  });

  testWidgets('"Trocar agora" troca a prateleira', (tester) async {
    await banco.definirRodizio(colecaoId: musica, porVez: 4, agora: antigo);
    final antes = (await banco.prateleirasDoRodizio(
      'f1',
      agora: agora,
    ))[musica]!.aVista;
    await montar(tester, tela());

    await tocar(tester, 'Trocar agora');
    final depois = (await banco.prateleirasDoRodizio(
      'f1',
      agora: agora,
    ))[musica]!.aVista;
    expect(depois.intersection(antes), isEmpty);
  });

  testWidgets('com poucos vídeos, avisa que ainda não gira', (tester) async {
    await banco.definirRodizio(colecaoId: musica, porVez: 12, agora: antigo);
    await montar(tester, tela());
    expect(
      find.text(
        'Tem 12 vídeos liberados — o rodízio começa quando passar de 12.',
      ),
      findsOneWidget,
    );
    expect(find.text('Trocar agora'), findsNothing);
  });

  testWidgets('desligar devolve tudo à vista', (tester) async {
    await banco.definirRodizio(colecaoId: musica, porVez: 4, agora: antigo);
    await montar(tester, tela());
    await tocar(tester, 'Ligado');
    expect(find.text('Desligado'), findsOneWidget);
    expect((await banco.colecoesDaFamilia('f1')).single.rodizioPorVez, isNull);
  });

  testWidgets('a lista de categorias mostra o rodízio e abre a tela', (
    tester,
  ) async {
    await banco.definirRodizio(colecaoId: musica, porVez: 8, agora: antigo);
    await montar(tester, TelaColecoes(banco: banco, familiaId: 'f1'));
    expect(find.text('12 vídeos · rodízio de 8 por vez'), findsOneWidget);

    await tocar(tester, 'Rodízio');
    expect(find.text('Rodízio — Música'), findsOneWidget);
  });

  testWidgets('o controle alcança todos os grupos de botões', (tester) async {
    ModoTv.ativo.value = true;
    FocusManager.instance.highlightStrategy =
        FocusHighlightStrategy.alwaysTraditional;
    await banco.definirRodizio(colecaoId: musica, porVez: 4, agora: antigo);
    await montar(tester, tela());

    final vistos = <String>{};
    for (final direcao in [
      LogicalKeyboardKey.arrowDown,
      LogicalKeyboardKey.arrowRight,
      LogicalKeyboardKey.arrowDown,
      LogicalKeyboardKey.arrowRight,
    ]) {
      for (var i = 0; i < 10; i++) {
        await tester.sendKeyEvent(direcao);
        await tester.pump(const Duration(milliseconds: 200));
        final onde = FocusManager.instance.primaryFocus?.debugLabel;
        if (onde != null) vistos.add(onde);
      }
    }

    expect(vistos, contains('rodizio-ligar'));
    expect(vistos.where((v) => v.startsWith('rodizio-porvez-')), isNotEmpty);
    expect(vistos.where((v) => v.startsWith('rodizio-dia-')), isNotEmpty);
    expect(vistos, contains('rodizio-trocar-agora'));
  });
}
