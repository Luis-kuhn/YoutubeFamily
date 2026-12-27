import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:safeyoutube/dados/banco.dart';
import 'package:safeyoutube/dados/enums.dart';
import 'package:safeyoutube/ingestao/link.dart';
import 'package:safeyoutube/ingestao/recebidos.dart';
import 'package:safeyoutube/telas/area_de_pais.dart';
import 'package:safeyoutube/ui/modo_tv.dart';

/// A caixa "📥 Recebidos" — o que chega pelo "Compartilhar" do Android
/// (docs/compartilhar-do-youtube.md).
///
/// **A regra que este arquivo guarda.** Compartilhar não pede PIN, então
/// quem compartilha pode ser qualquer um com o aparelho na mão. Nada da
/// caixa pode virar linha no catálogo antes de um adulto, já dentro da área
/// de pais, tocar em "Liberar". Se virasse `pendente`, o próximo pré-voo o
/// aprovaria sozinho.
class _CaixaNaMemoria implements CaixaDeRecebidos {
  _CaixaNaMemoria(this.fila);

  final List<Recebido> fila;
  final esquecidos = <String>[];

  @override
  Future<List<Recebido>> ler() async => List.of(fila);

  @override
  Future<void> esquecer(Iterable<String> ids) async {
    esquecidos.addAll(ids);
    fila.removeWhere((r) => ids.contains(r.id));
  }
}

void main() {
  final agora = DateTime.utc(2026, 11, 21, 14);

  Recebido recebido(
    String id,
    String texto, {
    String? assunto,
    int minutos = 0,
  }) => Recebido(
    id: id,
    texto: texto,
    assunto: assunto,
    recebidoEm: agora.add(Duration(minutes: minutos)),
  );

  group('ItemRecebido.agrupar', () {
    test('um link vira um item com o título do compartilhamento', () {
      final itens = ItemRecebido.agrupar([
        recebido('r1', 'https://youtu.be/aaaaaaaaaaa?si=x', assunto: 'Vulcões'),
      ]);
      expect(itens.single.ids, ['r1']);
      expect(itens.single.titulo, 'Vulcões');
      expect(itens.single.link, isA<LinkDeVideo>());
      expect(itens.single.thumbUrl, contains('aaaaaaaaaaa'));
    });

    test('o mesmo vídeo com ?si= diferentes vira um item só', () {
      final itens = ItemRecebido.agrupar([
        recebido('r1', 'https://youtu.be/aaaaaaaaaaa?si=x'),
        recebido('r2', 'https://www.youtube.com/watch?v=aaaaaaaaaaa&si=y'),
      ]);
      expect(itens, hasLength(1));
      expect(itens.single.ids, unorderedEquals(['r1', 'r2']));
    });

    test('canal e playlist pedem "Seguir", não "Liberar"', () {
      final itens = ItemRecebido.agrupar([
        recebido('r1', 'https://youtube.com/@MundoBita?si=x'),
        recebido('r2', 'https://youtube.com/playlist?list=PLabc', minutos: 1),
      ]);
      expect(itens.map((i) => i.ehFonte), [true, true]);
      expect(itens.map((i) => i.thumbUrl), [isNull, isNull]);
    });

    test('link que o leitor recusa aparece recusado, com o motivo', () {
      final itens = ItemRecebido.agrupar([
        recebido('r1', 'https://www.youtube.com/playlist?list=RDabc'),
      ]);
      expect(itens.single.recusado, isTrue);
      expect(itens.single.descricao, contains('mix'));
    });

    test('na ordem em que chegaram', () {
      final itens = ItemRecebido.agrupar([
        recebido('tarde', 'youtu.be/bbbbbbbbbbb', minutos: 5),
        recebido('cedo', 'youtu.be/aaaaaaaaaaa'),
      ]);
      expect(itens.map((i) => i.ids.single), ['cedo', 'tarde']);
    });
  });

  group('a seção na área de pais', () {
    late Banco banco;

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

    Future<void> montar(WidgetTester tester, _CaixaNaMemoria caixa) async {
      tester.view.physicalSize = const Size(1920, 1080);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        MaterialApp(
          home: AreaDePais(
            banco: banco,
            familiaId: 'f1',
            superficieDoPreVoo: const SizedBox.shrink(),
            caixaDeRecebidos: caixa,
            abaInicial: AbaDosPais.videos,
          ),
        ),
      );
      // A busca de títulos pelo oEmbed roda por trás; num teste a rede
      // responde 400 para tudo, e o espaçamento entre requisições é de
      // 300 ms.
      for (var i = 0; i < 6; i++) {
        await tester.pump(const Duration(milliseconds: 500));
      }
    }

    Future<int> linhasNoCatalogo() async =>
        (await banco.select(banco.videos).get()).length +
        (await banco.select(banco.videosDaFamilia).get()).length +
        (await banco.select(banco.fontes).get()).length;

    testWidgets('caixa vazia não mostra a seção', (tester) async {
      await montar(tester, _CaixaNaMemoria([]));
      expect(find.textContaining('Recebidos ('), findsNothing);
    });

    testWidgets('nada da caixa entra no catálogo antes de "Liberar"', (
      tester,
    ) async {
      final caixa = _CaixaNaMemoria([
        recebido('r1', 'https://youtu.be/aaaaaaaaaaa', assunto: 'Vulcões'),
        recebido('r2', 'https://youtube.com/@MundoBita', minutos: 1),
      ]);
      await montar(tester, caixa);

      expect(find.text('Recebidos (2)'), findsOneWidget);
      expect(find.text('Vulcões'), findsOneWidget);
      expect(find.text('Aprovar todos (2)'), findsOneWidget);
      expect(
        await linhasNoCatalogo(),
        0,
        reason: 'abrir a área de pais com algo na caixa não pode importar nada',
      );
      expect(caixa.esquecidos, isEmpty);
    });

    testWidgets('"Descartar" esquece sem importar nada', (tester) async {
      final caixa = _CaixaNaMemoria([
        recebido('r1', 'https://youtu.be/aaaaaaaaaaa', assunto: 'Vulcões'),
      ]);
      await montar(tester, caixa);

      await tester.tap(find.text('Descartar'));
      await tester.pump(const Duration(milliseconds: 300));

      expect(caixa.esquecidos, ['r1']);
      expect(find.textContaining('Recebidos ('), findsNothing);
      expect(await linhasNoCatalogo(), 0);
    });

    testWidgets('link recusado só tem "Descartar"', (tester) async {
      await montar(
        tester,
        _CaixaNaMemoria([
          recebido('r1', 'https://www.youtube.com/playlist?list=RDabc'),
        ]),
      );
      expect(find.text('Descartar'), findsOneWidget);
      expect(find.text('Liberar'), findsNothing);
      expect(find.text('Seguir'), findsNothing);
    });

    testWidgets('"Liberar" passa pelo caminho da colagem e tira da caixa', (
      tester,
    ) async {
      // Já liberado antes: o importador encontra o vídeo, a rede de teste
      // (400 para tudo) não derruba o "ok" do pré-voo, e nada cai em
      // "Ainda verificando" — o pré-voo de verdade não roda num teste.
      await banco
          .into(banco.videos)
          .insert(
            VideosCompanion.insert(
              id: 'v1',
              youtubeId: 'aaaaaaaaaaa',
              titulo: 'Vulcões para crianças',
              thumbUrl: 'https://i.ytimg.com/vi/aaaaaaaaaaa/hqdefault.jpg',
              aptidao: const Value(Aptidao.ok),
            ),
          );
      await banco
          .into(banco.videosDaFamilia)
          .insert(
            VideosDaFamiliaCompanion.insert(
              id: 'fv1',
              familiaId: 'f1',
              videoId: 'v1',
              estado: EstadoDoVideo.aprovado,
              criadoEm: agora,
            ),
          );
      final caixa = _CaixaNaMemoria([
        recebido('r1', 'https://youtu.be/aaaaaaaaaaa?si=x'),
        recebido('r2', 'https://youtu.be/bbbbbbbbbbb', minutos: 1),
      ]);
      await montar(tester, caixa);
      expect(find.text('Recebidos (2)'), findsOneWidget);

      await tester.tap(find.text('Liberar').first);
      for (var i = 0; i < 6; i++) {
        await tester.pump(const Duration(milliseconds: 500));
      }

      expect(caixa.esquecidos, ['r1'], reason: 'só o item tocado sai');
      expect(find.text('Recebidos (1)'), findsOneWidget);
      expect(find.text('1 link adicionado.'), findsOneWidget);
      final permissoes = await banco.select(banco.videosDaFamilia).get();
      expect(permissoes.single.estado, EstadoDoVideo.aprovado);
    });

    testWidgets('"Aprovar todos" libera tudo da caixa de uma vez', (
      tester,
    ) async {
      // Os dois já liberados antes: o pré-voo de verdade não roda num teste.
      for (final (id, yt) in [('v1', 'aaaaaaaaaaa'), ('v2', 'bbbbbbbbbbb')]) {
        await banco
            .into(banco.videos)
            .insert(
              VideosCompanion.insert(
                id: id,
                youtubeId: yt,
                titulo: 'Vídeo $id',
                thumbUrl: 'https://i.ytimg.com/vi/$yt/hqdefault.jpg',
                aptidao: const Value(Aptidao.ok),
              ),
            );
        await banco
            .into(banco.videosDaFamilia)
            .insert(
              VideosDaFamiliaCompanion.insert(
                id: 'f$id',
                familiaId: 'f1',
                videoId: id,
                estado: EstadoDoVideo.aprovado,
                criadoEm: agora,
              ),
            );
      }
      final caixa = _CaixaNaMemoria([
        recebido('r1', 'https://youtu.be/aaaaaaaaaaa'),
        recebido('r2', 'https://youtu.be/bbbbbbbbbbb', minutos: 1),
        // Recusado: fica para o pai descartar.
        recebido('r3', 'https://www.youtube.com/playlist?list=RDabc'),
      ]);
      await montar(tester, caixa);
      expect(find.text('Recebidos (3)'), findsOneWidget);

      await tester.tap(find.text('Aprovar todos (2)'));
      for (var i = 0; i < 6; i++) {
        await tester.pump(const Duration(milliseconds: 500));
      }

      expect(caixa.esquecidos, unorderedEquals(['r1', 'r2']));
      expect(find.text('Recebidos (1)'), findsOneWidget);
      expect(find.text('Descartar'), findsOneWidget);
    });

    testWidgets('o controle alcança "Liberar" e "Descartar"', (tester) async {
      ModoTv.ativo.value = true;
      FocusManager.instance.highlightStrategy =
          FocusHighlightStrategy.alwaysTraditional;
      await montar(
        tester,
        _CaixaNaMemoria([recebido('r1', 'https://youtu.be/aaaaaaaaaaa')]),
      );

      final vistos = <String>{};
      for (final direcao in [
        LogicalKeyboardKey.arrowDown,
        LogicalKeyboardKey.arrowRight,
      ]) {
        for (var i = 0; i < 14; i++) {
          await tester.sendKeyEvent(direcao);
          await tester.pump(const Duration(milliseconds: 300));
          final onde = FocusManager.instance.primaryFocus?.debugLabel;
          if (onde != null) vistos.add(onde);
        }
      }

      expect(vistos, contains('liberar-recebido-r1'));
      expect(vistos, contains('descartar-recebido-r1'));
    });
  });
}
