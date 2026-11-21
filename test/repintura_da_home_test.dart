import 'package:drift/drift.dart' hide isNull;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:safeyoutube/dados/banco.dart';
import 'package:safeyoutube/dados/enums.dart';
import 'package:safeyoutube/kid/video_card.dart';
import 'package:safeyoutube/telas/home_crianca.dart';

/// A home parada não pode repintar os cards.
///
/// O mascote e as nuvens animam em laço infinito. Sem `RepaintBoundary`
/// em volta deles, cada quadro dessas animações repintava a camada inteira
/// da rota — todos os cards, miniaturas, bordas e sombras, 60x por segundo,
/// com a criança só olhando. No Fire Stick isso era a home "travada".
///
/// Antes da correção, a camada dos cards era o viewport da rolagem — e o
/// mascote mora no cabeçalho, DENTRO dessa rolagem. Cada quadro dele
/// redesenhava a home inteira.
///
/// Como se mede: repintar uma camada joga fora os [PictureLayer] dela e
/// grava novos. Se os desenhos debaixo da camada de cada card são os mesmos
/// objetos antes e depois de um segundo de animação, nada ali foi
/// repintado. Funciona para qualquer camada — o contador de pintura do
/// [RenderRepaintBoundary] não serviria, porque o viewport não é um.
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
    for (var i = 0; i < 8; i++) {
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

  tearDown(() => banco.close());

  /// A camada em que este objeto é de fato desenhado.
  RenderObject camadaDe(RenderObject objeto) {
    RenderObject? atual = objeto;
    while (atual != null && !atual.isRepaintBoundary) {
      atual = atual.parent;
    }
    return atual!;
  }

  /// Todos os desenhos gravados debaixo de uma camada.
  Set<PictureLayer> desenhosDe(Layer camada) {
    final achados = <PictureLayer>{};
    void visitar(Layer? l) {
      for (; l != null; l = l.nextSibling) {
        if (l is PictureLayer) achados.add(l);
        if (l is ContainerLayer) visitar(l.firstChild);
      }
    }

    if (camada is PictureLayer) achados.add(camada);
    if (camada is ContainerLayer) visitar(camada.firstChild);
    return achados;
  }

  testWidgets('as animações decorativas não repintam os cards', (tester) async {
    tester.view.physicalSize = const Size(1920, 1080);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MaterialApp(
        home: HomeCrianca(banco: banco, perfil: perfil),
      ),
    );
    // Deixa o banco responder, as miniaturas falharem (não há rede no
    // teste) e qualquer animação de foco terminar. `pumpAndSettle` não
    // serve: o mascote nunca assenta.
    await tester.pump(const Duration(seconds: 1));
    // O `pump` acima é UM quadro só; o que ele disparou (o erro da
    // miniatura, por exemplo) ainda pinta no quadro seguinte. Medido: sem
    // estes quadros de aquecimento, todo card pinta exatamente uma vez no
    // primeiro quadro medido e nunca mais.
    for (var i = 0; i < 5; i++) {
      await tester.pump(const Duration(milliseconds: 16));
    }

    final cards = find.byType(VideoCardCrianca);
    expect(cards, findsWidgets);
    final camadas = {
      for (final e in tester.elementList(cards)) camadaDe(e.renderObject!),
    };
    final antes = {for (final c in camadas) c: desenhosDe(c.debugLayer!)};

    // Um segundo de home parada: só mascote e nuvens se mexendo.
    for (var i = 0; i < 60; i++) {
      await tester.pump(const Duration(milliseconds: 16));
    }

    for (final c in camadas) {
      expect(
        desenhosDe(c.debugLayer!),
        antes[c],
        reason:
            'a camada onde os cards são desenhados (${c.runtimeType}) '
            'repintou com a home parada — alguma animação perdeu o '
            'RepaintBoundary e voltou a arrastar os cards junto',
      );
    }
  });
}
