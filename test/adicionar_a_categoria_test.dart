import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:safeyoutube/dados/banco.dart';
import 'package:safeyoutube/dados/enums.dart';
import 'package:safeyoutube/telas/colecoes.dart';
import 'package:safeyoutube/ui/modo_tv.dart';

/// Encher uma categoria em lote, pela tela — do botão na linha da categoria
/// até a contagem voltar atualizada.
void main() {
  late Banco banco;
  final agora = DateTime.utc(2026, 9, 5, 12);

  Future<void> semearVideo(String id, {DateTime? aprovadoEm}) async {
    await banco
        .into(banco.videos)
        .insert(
          VideosCompanion.insert(
            id: id,
            youtubeId: '${id}xxxxxxxxxx'.substring(0, 11),
            titulo: 'Vídeo $id',
            thumbUrl: 'https://i2.ytimg.com/vi/$id/hqdefault.jpg',
            aptidao: const Value(Aptidao.ok),
          ),
        );
    await banco
        .into(banco.videosDaFamilia)
        .insert(
          VideosDaFamiliaCompanion.insert(
            id: 'fv-$id',
            familiaId: 'f1',
            videoId: id,
            estado: EstadoDoVideo.aprovado,
            aprovadoEm: Value(aprovadoEm),
            criadoEm: agora,
          ),
        );
  }

  setUp(() async {
    banco = Banco(NativeDatabase.memory());
    await banco
        .into(banco.familias)
        .insert(
          FamiliasCompanion.insert(id: 'f1', nome: 'Casa', criadaEm: agora),
        );
  });

  tearDown(() async {
    ModoTv.ativo.value = false;
    await banco.close();
  });

  Future<void> montar(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1920, 1080);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MaterialApp(
        home: TelaColecoes(banco: banco, familiaId: 'f1'),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> tocar(WidgetTester tester, String texto) async {
    await tester.tap(find.text(texto));
    await tester.pumpAndSettle();
  }

  testWidgets('marca alguns, adiciona, e a categoria mostra quantos', (
    tester,
  ) async {
    final musica = await banco.criarColecao(familiaId: 'f1', nome: 'Música');
    await semearVideo('v1');
    await semearVideo('v2');
    await semearVideo('v3');
    await montar(tester);

    expect(find.text('Vazia'), findsOneWidget);
    await tocar(tester, 'Adicionar vídeos');

    expect(find.text('Vídeo v1'), findsOneWidget);
    expect(find.text('Vídeo v3'), findsOneWidget);
    await tocar(tester, 'Vídeo v1');
    await tocar(tester, 'Vídeo v3');
    expect(find.text('Adicionar (2)'), findsOneWidget);

    await tocar(tester, 'Adicionar (2)');

    // De volta à lista de categorias, com a contagem nova.
    expect(find.text('2 vídeos'), findsOneWidget);
    expect(await banco.quantosPorColecao('f1'), {musica: 2});

    // E da próxima vez só sobra o que ninguém organizou.
    await tocar(tester, 'Adicionar vídeos');
    expect(find.text('Vídeo v1'), findsNothing);
    expect(find.text('Vídeo v2'), findsOneWidget);
    expect(find.text('Vídeo v3'), findsNothing);
  });

  testWidgets('marcar todos e desmarcar todos', (tester) async {
    await banco.criarColecao(familiaId: 'f1', nome: 'Música');
    await semearVideo('v1');
    await semearVideo('v2');
    await montar(tester);
    await tocar(tester, 'Adicionar vídeos');

    await tocar(tester, 'Marcar todos');
    expect(find.text('Adicionar (2)'), findsOneWidget);
    await tocar(tester, 'Desmarcar todos');
    expect(find.text('Adicionar'), findsOneWidget);

    // Sem nada marcado, confirmar não faz nada e não sai da tela.
    await tocar(tester, 'Adicionar');
    expect(find.text('Marcar todos'), findsOneWidget);
  });

  testWidgets('sem vídeo solto, diz isso em vez de lista vazia', (
    tester,
  ) async {
    final musica = await banco.criarColecao(familiaId: 'f1', nome: 'Música');
    await semearVideo('v1');
    await banco.porNaColecao(colecaoId: musica, videoId: 'v1');
    await montar(tester);
    await tocar(tester, 'Adicionar vídeos');

    expect(
      find.text('Todos os vídeos aprovados já estão em alguma categoria.'),
      findsOneWidget,
    );
  });

  testWidgets('o controle remoto chega em tudo e o OK marca', (tester) async {
    ModoTv.ativo.value = true;
    FocusManager.instance.highlightStrategy =
        FocusHighlightStrategy.alwaysTraditional;
    final musica = await banco.criarColecao(familiaId: 'f1', nome: 'Música');
    await semearVideo('v1');
    await montar(tester);

    String? focado() => FocusManager.instance.primaryFocus?.debugLabel;
    Future<void> tecla(LogicalKeyboardKey k) async {
      await tester.sendKeyEvent(k);
      await tester.pump(const Duration(milliseconds: 300));
    }

    // Na lista de categorias, descer até o botão da linha.
    final vistos = <String>{};
    for (var i = 0; i < 16 && focado() != 'adicionar-videos-Música'; i++) {
      await tecla(
        i < 10 ? LogicalKeyboardKey.arrowDown : LogicalKeyboardKey.arrowLeft,
      );
      vistos.add(focado() ?? '');
    }
    expect(focado(), 'adicionar-videos-Música', reason: 'vistos: $vistos');
    await tecla(LogicalKeyboardKey.select);
    await tester.pumpAndSettle();

    // Na tela de lote: descer até o vídeo, OK marca.
    for (var i = 0; i < 6 && focado() != 'marcar-v1'; i++) {
      await tecla(LogicalKeyboardKey.arrowDown);
    }
    expect(focado(), 'marcar-v1');
    await tecla(LogicalKeyboardKey.select);
    expect(find.text('Adicionar (1)'), findsOneWidget);

    // Subir até o confirmar e apertar OK.
    for (var i = 0; i < 6 && focado() != 'adicionar-marcados'; i++) {
      await tecla(
        i < 1 ? LogicalKeyboardKey.arrowUp : LogicalKeyboardKey.arrowRight,
      );
    }
    expect(focado(), 'adicionar-marcados');
    await tecla(LogicalKeyboardKey.select);
    await tester.pumpAndSettle();

    expect(await banco.quantosPorColecao('f1'), {musica: 1});
  });
}
