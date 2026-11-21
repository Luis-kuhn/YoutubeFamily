import 'package:drift/drift.dart' hide isNull;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:safeyoutube/dados/banco.dart';
import 'package:safeyoutube/dados/enums.dart';
import 'package:safeyoutube/kid/video_card.dart';
import 'package:safeyoutube/telas/home_crianca.dart';
import 'package:safeyoutube/ui/modo_tv.dart';

/// A seção "Recomendados" — os vídeos que ninguém pôs numa coleção — em
/// grade, não em fileira.
///
/// Ela é a única seção da home que cresce sem teto: toda importação joga
/// vídeo ali até alguém categorizar. Em fileira horizontal, o card do fim
/// ficava a dezenas de toques de `→` da criança, e não havia como ver
/// quantos ainda faltavam. O que se garante aqui é que o conjunto quebra em
/// linhas, que o número de colunas sai da largura da tela (e não de uma
/// constante), e que a seta desce de uma linha para a outra — sem isso a
/// grade seria bonita e intransitável no controle remoto.
void main() {
  late Banco banco;
  late PerfilDeCrianca perfil;
  final agora = DateTime.utc(2026, 8, 30);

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
    for (var i = 0; i < 12; i++) {
      final id = 'v$i';
      await banco
          .into(banco.videos)
          .insert(
            VideosCompanion.insert(
              id: id,
              youtubeId: 'yt00000$i'.padRight(11, 'x').substring(0, 11),
              titulo: 'Vídeo $i',
              thumbUrl: 'https://example.com/$id.jpg',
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
              criadoEm: agora,
            ),
          );
    }
    perfil = await (banco.select(
      banco.perfisDeCrianca,
    )..where((p) => p.id.equals('p1'))).getSingle();
  });

  tearDown(() async {
    ModoTv.ativo.value = false;
    await banco.close();
  });

  Future<void> montar(WidgetTester tester, Size tela) async {
    tester.view.physicalSize = tela;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        home: HomeCrianca(banco: banco, perfil: perfil),
      ),
    );
    // `pumpAndSettle` não serve: o mascote anima em laço infinito e a árvore
    // nunca fica quieta. O que se mede aqui assenta num quadro.
    await tester.pump(const Duration(milliseconds: 300));
  }

  /// Quantos cards por linha — pela geometria de verdade, não pelo widget.
  List<int> colunasPorLinha(WidgetTester tester) {
    final cards = find.byType(VideoCardCrianca);
    final porTopo = <double, int>{};
    for (var i = 0; i < tester.widgetList(cards).length; i++) {
      final topo = tester.getRect(cards.at(i)).top.roundToDouble();
      porTopo[topo] = (porTopo[topo] ?? 0) + 1;
    }
    final topos = porTopo.keys.toList()..sort();
    return [for (final t in topos) porTopo[t]!];
  }

  testWidgets('tela larga e tela estreita quebram em número diferente de '
      'colunas', (tester) async {
    await montar(tester, const Size(1920, 1080));
    final largas = colunasPorLinha(tester);

    await montar(tester, const Size(740, 360));
    final estreitas = colunasPorLinha(tester);

    expect(
      largas.length,
      greaterThan(1),
      reason:
          'com 12 vídeos até a tela larga tem de quebrar em linhas — '
          'uma fileira só é o problema que a grade veio resolver',
    );
    expect(
      largas.first,
      greaterThan(estreitas.first),
      reason:
          'o número de colunas tem de sair da largura disponível; se for '
          'igual nos dois tamanhos, voltou a ser constante',
    );
  });

  testWidgets('a seta para baixo passa de uma linha da grade para a outra', (
    tester,
  ) async {
    ModoTv.ativo.value = true;
    FocusManager.instance.highlightStrategy =
        FocusHighlightStrategy.alwaysTraditional;

    await montar(tester, const Size(1280, 800));
    final colunas = colunasPorLinha(tester).first;

    // O autofocus da home cai no primeiro card da grade (é a única seção
    // com conteúdo aqui).
    final antes = tester.getRect(find.byType(VideoCardCrianca).first);

    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.pump(const Duration(milliseconds: 300));

    final focado = find.byWidgetPredicate(
      (w) => w is Focus && w.focusNode?.hasPrimaryFocus == true,
    );
    final depois = tester.getRect(
      find.ancestor(of: focado, matching: find.byType(VideoCardCrianca)).first,
    );

    expect(
      depois.top,
      greaterThan(antes.top),
      reason:
          'sem descer de linha, tudo abaixo da primeira fila fica '
          'inalcançável pelo controle',
    );
    expect(
      colunas,
      greaterThan(1),
      reason: 'o teste só prova alguma coisa se houver mais de uma coluna',
    );
  });
}
