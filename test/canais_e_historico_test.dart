import 'dart:convert';

import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:safeyoutube/dados/banco.dart';
import 'package:safeyoutube/dados/enums.dart';
import 'package:safeyoutube/ingestao/cliente_youtube.dart';
import 'package:safeyoutube/ingestao/importador.dart';
import 'package:safeyoutube/telas/historico.dart';

/// Canais seguidos e o histórico do pai — §13.
///
/// O que se prova aqui é quem decide sobre cada vídeo: upload de canal
/// espera o pai, link colado vai sozinho para o pré-voo, e o histórico
/// mostra ao pai até o que a criança já não pode mais ver.
void main() {
  late Banco banco;
  final agora = DateTime(2026, 11, 20, 18);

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
            nome: 'Nina',
          ),
        );
    await banco
        .into(banco.perfisDeCrianca)
        .insert(
          PerfisDeCriancaCompanion.insert(
            id: 'p2',
            familiaId: 'f1',
            nome: 'Léo',
          ),
        );
    await banco
        .into(banco.fontes)
        .insert(
          FontesCompanion.insert(
            id: 'canal',
            familiaId: 'f1',
            tipo: TipoDeFonte.canal,
            youtubeId: 'UCxxxxxxxxxxxxxxxxxxxxxx',
            urlOriginal: 'x',
            criadoEm: agora,
          ),
        );
  });
  tearDown(() => banco.close());

  /// Um vídeo e a permissão da família sobre ele.
  Future<void> video(
    String id, {
    EstadoDoVideo estado = EstadoDoVideo.pendente,
    String? origem,
    Aptidao aptidao = Aptidao.naoVerificado,
    bool liberadoSozinho = false,
  }) async {
    await banco
        .into(banco.videos)
        .insert(
          VideosCompanion.insert(
            id: id,
            youtubeId: id.padRight(11, '0'),
            titulo: 'Vídeo $id',
            thumbUrl: 'https://i.ytimg.com/vi/$id/hqdefault.jpg',
            aptidao: Value(aptidao),
          ),
        );
    await banco
        .into(banco.videosDaFamilia)
        .insert(
          VideosDaFamiliaCompanion.insert(
            id: 'perm-$id',
            familiaId: 'f1',
            videoId: id,
            estado: estado,
            origemFonteId: Value(origem),
            liberadoSozinho: Value(liberadoSozinho),
            criadoEm: agora,
          ),
        );
  }

  group('quem decide sobre cada vídeo', () {
    test(
      'upload de canal espera o pai; link colado vai para o pré-voo',
      () async {
        await video('docanal', origem: 'canal');
        await video('colado');

        expect((await banco.paraRevisar('f1')).map((i) => i.video.id), [
          'docanal',
        ]);
        expect((await banco.pendentes('f1')).map((i) => i.video.id), [
          'colado',
        ]);
      },
    );

    test('vídeo de canal já liberado sai da revisão', () async {
      await video(
        'docanal',
        origem: 'canal',
        estado: EstadoDoVideo.aprovado,
        aptidao: Aptidao.ok,
      );
      expect(await banco.paraRevisar('f1'), isEmpty);
      expect((await banco.aprovados('f1')).map((i) => i.video.id), ['docanal']);
    });

    test(
      'colar à mão um vídeo que esperava revisão é o "sim" do pai',
      () async {
        await video('abcdefghijk', origem: 'canal');
        final importador = Importador(banco: banco, cliente: _clienteOk());

        await importador.importar(
          'https://youtu.be/abcdefghijk',
          familiaId: 'f1',
        );
        expect(await banco.paraRevisar('f1'), isEmpty);
        expect((await banco.pendentes('f1')).map((i) => i.video.id), [
          'abcdefghijk',
        ]);
      },
    );
  });

  group('canal de confiança', () {
    Future<Fonte> fonte() => (banco.select(
      banco.fontes,
    )..where((f) => f.id.equals('canal'))).getSingle();

    test(
      'o que chega sozinho vai para o pré-voo, não para a revisão',
      () async {
        await video('confiado', origem: 'canal', liberadoSozinho: true);
        await video('revisar', origem: 'canal');

        expect((await banco.pendentes('f1')).map((i) => i.video.id), [
          'confiado',
        ]);
        expect((await banco.paraRevisar('f1')).map((i) => i.video.id), [
          'revisar',
        ]);
      },
    );

    test('ligar não libera o que já esperava revisão', () async {
      await video('esperando', origem: 'canal');

      await banco.definirAutoAprovar('canal', true, agora: agora);

      expect((await fonte()).autoAprovar, isTrue);
      expect((await banco.paraRevisar('f1')).map((i) => i.video.id), [
        'esperando',
      ]);
      expect(await banco.pendentes('f1'), isEmpty);
    });

    test(
      'desligar devolve à revisão o que ainda não passou pelo pré-voo',
      () async {
        await banco.definirAutoAprovar('canal', true, agora: agora);
        await video('travado', origem: 'canal', liberadoSozinho: true);
        await video(
          'ja-liberado',
          origem: 'canal',
          estado: EstadoDoVideo.aprovado,
          aptidao: Aptidao.ok,
          liberadoSozinho: true,
        );

        await banco.definirAutoAprovar('canal', false, agora: agora);

        expect((await fonte()).autoAprovar, isFalse);
        expect(await banco.pendentes('f1'), isEmpty);
        expect((await banco.paraRevisar('f1')).map((i) => i.video.id), [
          'travado',
        ]);
        // O que já chegou às crianças fica, e com a marca: é por ela que o
        // pai acha, em "Liberados", o que entrou sem ele olhar.
        final liberados = await banco.aprovados('f1');
        expect(liberados.map((i) => i.video.id), ['ja-liberado']);
        expect(liberados.single.permissao.liberadoSozinho, isTrue);
      },
    );
  });

  group('parar de seguir', () {
    test(
      'some com o que esperava revisão e mantém o que foi liberado',
      () async {
        await video('esperando', origem: 'canal');
        await video(
          'liberado',
          origem: 'canal',
          estado: EstadoDoVideo.aprovado,
          aptidao: Aptidao.ok,
        );

        await banco.pararDeSeguir('canal', agora: agora);

        expect(await banco.fontesDaFamilia('f1'), isEmpty);
        expect(await banco.paraRevisar('f1'), isEmpty);
        expect((await banco.aprovados('f1')).map((i) => i.video.id), [
          'liberado',
        ]);
        // Exclusão lógica: a fonte continua lá, marcada, para a exclusão
        // poder viajar no arquivo de texto.
        final fonte = await (banco.select(
          banco.fontes,
        )..where((f) => f.id.equals('canal'))).getSingle();
        expect(fonte.deletadoEm, agora);
      },
    );
  });

  group('histórico', () {
    Future<void> assistir(
      String perfil,
      String videoId,
      DateTime quando,
      int segundos,
    ) async {
      final id = await banco.iniciarEvento(
        perfilId: perfil,
        videoId: videoId,
        agora: quando,
      );
      if (segundos > 0) {
        await banco.acumularNoEvento(
          eventoId: id,
          segundos: segundos,
          posicaoSeg: segundos,
        );
      }
    }

    setUp(() async {
      await video('a', estado: EstadoDoVideo.aprovado, aptidao: Aptidao.ok);
      await video('b', estado: EstadoDoVideo.aprovado, aptidao: Aptidao.ok);
    });

    test('mostra o que o perfil viu, do mais novo para o mais velho', () async {
      await assistir('p1', 'a', agora.subtract(const Duration(hours: 3)), 60);
      await assistir('p1', 'b', agora.subtract(const Duration(hours: 1)), 90);

      final itens = await banco.historico(
        'p1',
        desde: agora.subtract(const Duration(days: 7)),
      );
      expect(itens.map((i) => i.video.id), ['b', 'a']);
      expect(itens.first.evento.segundosAssistidos, 90);
    });

    test('não mistura perfis, nem traz o que é anterior ao recorte', () async {
      await assistir('p2', 'a', agora, 60);
      await assistir('p1', 'b', agora.subtract(const Duration(days: 9)), 60);

      final itens = await banco.historico(
        'p1',
        desde: agora.subtract(const Duration(days: 7)),
      );
      expect(itens, isEmpty);
    });

    test('abrir e voltar na hora não conta como assistido', () async {
      await assistir('p1', 'a', agora, 0);
      expect(
        await banco.historico(
          'p1',
          desde: agora.subtract(const Duration(days: 1)),
        ),
        isEmpty,
      );
    });

    test('vídeo bloqueado depois de assistido continua aparecendo', () async {
      // Ao contrário de tudo que a criança vê: o pai precisa saber o que JÁ
      // passou na tela, mesmo que hoje não passe mais.
      await assistir('p1', 'a', agora, 60);
      await (banco.update(
        banco.videosDaFamilia,
      )..where((p) => p.videoId.equals('a'))).write(
        const VideosDaFamiliaCompanion(estado: Value(EstadoDoVideo.bloqueado)),
      );

      final itens = await banco.historico(
        'p1',
        desde: agora.subtract(const Duration(days: 1)),
      );
      expect(itens, hasLength(1));
      expect(itens.single.permissao?.estado, EstadoDoVideo.bloqueado);
    });
  });

  group('tela de histórico', () {
    testWidgets('agrupa por dia, soma o tempo e oferece Bloquear', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(1920, 1080);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await video('a', estado: EstadoDoVideo.aprovado, aptidao: Aptidao.ok);
      final hoje = await banco.iniciarEvento(
        perfilId: 'p1',
        videoId: 'a',
        agora: agora.subtract(const Duration(hours: 2)),
      );
      await banco.acumularNoEvento(
        eventoId: hoje,
        segundos: 600,
        posicaoSeg: 600,
      );
      final ontem = await banco.iniciarEvento(
        perfilId: 'p1',
        videoId: 'a',
        agora: agora.subtract(const Duration(days: 1)),
      );
      await banco.acumularNoEvento(
        eventoId: ontem,
        segundos: 30,
        posicaoSeg: 30,
      );

      await tester.pumpWidget(
        MaterialApp(
          home: TelaHistorico(banco: banco, familiaId: 'f1', agora: agora),
        ),
      );
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.text('Hoje · 10 min'), findsOneWidget);
      expect(find.text('Ontem · menos de 1 min'), findsOneWidget);

      await tester.tap(find.text('Bloquear').first);
      await tester.pump(const Duration(milliseconds: 300));

      final permissao = await (banco.select(
        banco.videosDaFamilia,
      )..where((p) => p.videoId.equals('a'))).getSingle();
      expect(permissao.estado, EstadoDoVideo.bloqueado);
      // Continua na lista, agora marcado — e sem o botão, que não teria o
      // que fazer.
      expect(find.textContaining('bloqueado depois'), findsWidgets);
      expect(find.text('Bloquear'), findsNothing);
    });
  });

  group('pausa por sessão na regra de tempo', () {
    test('é gravada e lida junto da regra', () async {
      await banco.definirRegraDeTempo(perfilId: 'p1', videosPorSessao: 3);
      expect((await banco.regraDeTempo('p1'))!.videosPorSessao, 3);
    });

    test('não bloqueia nada sozinha', () async {
      // Uma regra só com pausa existe como linha, mas não restringe o tempo.
      await banco.definirRegraDeTempo(perfilId: 'p1', videosPorSessao: 3);
      expect(
        (await banco.situacaoDeTempo('p1', agora: agora)).liberado,
        isTrue,
      );
    });
  });
}

ClienteYoutube _clienteOk() => ClienteYoutube(
  http_: MockClient((req) async {
    if (req.url.path.contains('/oembed')) {
      return http.Response(
        jsonEncode({
          'title': 'Um vídeo',
          'author_name': 'Canal',
          'thumbnail_url': 'https://i.ytimg.com/vi/x/hqdefault.jpg',
        }),
        200,
        headers: {'content-type': 'application/json; charset=utf-8'},
      );
    }
    return http.Response('', 404);
  }),
  esperaEntreRequisicoes: Duration.zero,
);
