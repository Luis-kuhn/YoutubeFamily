import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:safeyoutube/dados/banco.dart';
import 'package:safeyoutube/dados/enums.dart';
import 'package:safeyoutube/ingestao/cliente_youtube.dart';
import 'package:safeyoutube/ingestao/feed_rss.dart';
import 'package:safeyoutube/ingestao/importador.dart';
import 'package:safeyoutube/ingestao/link.dart';
import 'package:safeyoutube/ingestao/sincronizador_de_fontes.dart';

void main() {
  late Banco banco;
  final feedGalinha = File('test/fixtures/feed_canal_galinha.xml')
      .readAsStringSync();
  final feed404 = File('test/fixtures/feed_canal_404.html').readAsStringSync();
  final feedComShorts = File('test/fixtures/feed_canal_com_shorts.xml')
      .readAsStringSync();
  final feedSoVideos = File('test/fixtures/feed_so_videos_com_shorts.xml')
      .readAsStringSync();

  String json200(String id) => jsonEncode({
    'title': 'Vídeo $id',
    'author_name': 'Galinha Pintadinha',
    'thumbnail_url': 'https://i2.ytimg.com/vi/$id/hqdefault.jpg',
  });

  SincronizadorDeFontes montar({
    required String Function(Uri) responderFeed,
    bool oembedSempreOk = true,
  }) {
    final cliente = ClienteYoutube(
      http_: MockClient((req) async {
        if (req.url.path.contains('/feeds/videos.xml')) {
          return http.Response(
            responderFeed(req.url),
            200,
            headers: {'content-type': 'text/xml; charset=utf-8'},
          );
        }
        if (req.url.path.contains('/oembed')) {
          final v = req.url.queryParameters['url']!.split('v=').last;
          return oembedSempreOk
              ? http.Response(
                  json200(v),
                  200,
                  headers: {'content-type': 'application/json; charset=utf-8'},
                )
              : http.Response('', 404);
        }
        return http.Response('', 404);
      }),
      esperaEntreRequisicoes: Duration.zero,
    );
    return SincronizadorDeFontes(
      banco: banco,
      cliente: cliente,
      importador: Importador(banco: banco, cliente: cliente),
    );
  }

  setUp(() async {
    banco = Banco(NativeDatabase.memory());
    await banco
        .into(banco.familias)
        .insert(
          FamiliasCompanion.insert(
            id: 'f1',
            nome: 'Casa',
            criadaEm: DateTime.utc(2026),
          ),
        );
  });
  tearDown(() => banco.close());

  group('cadastrar canal — fluxo ponta a ponta contra feed real', () {
    test('canal já em UC… traz os 15 vídeos para o pai revisar', () async {
      final s = montar(responderFeed: (_) => feedGalinha);
      final link = LeitorDeLink.ler(
        'https://www.youtube.com/channel/UCBAb_DK4GYZqZR9MFA7y2Xg',
      ) as LinkDeCanal;

      final resultado = await s.cadastrar(
        link: link,
        familiaId: 'f1',
        urlOriginal: 'https://www.youtube.com/channel/UCBAb_DK4GYZqZR9MFA7y2Xg',
      );

      expect(resultado, isNotNull);
      final (fonte, sync) = resultado!;
      expect(fonte.titulo, 'Galinha Pintadinha');
      expect(sync.ok, isTrue);
      expect(sync.novos, 15);
      // Esperam o pai, e NÃO a fila de pré-voo: a área de pais roda o
      // pré-voo sozinha em tudo que está em `pendentes`, e um upload que
      // ninguém escolheu iria direto para as crianças.
      expect((await banco.paraRevisar('f1')).length, 15);
      expect(await banco.pendentes('f1'), isEmpty);
    });

    test('seguir de novo o mesmo canal não cria uma segunda fonte', () async {
      final s = montar(responderFeed: (_) => feedGalinha);
      const url = 'https://www.youtube.com/channel/UCBAb_DK4GYZqZR9MFA7y2Xg';
      final link = LeitorDeLink.ler(url) as LinkDeCanal;

      final (primeira, _) = (await s.cadastrar(
        link: link,
        familiaId: 'f1',
        urlOriginal: url,
      ))!;
      final (segunda, _) = (await s.cadastrar(
        link: link,
        familiaId: 'f1',
        urlOriginal: url,
      ))!;

      expect(segunda.id, primeira.id);
      expect(await banco.fontesDaFamilia('f1'), hasLength(1));
    });

    test('canal de confiança pula a revisão e vai para o pré-voo', () async {
      final s = montar(responderFeed: (_) => feedGalinha);
      final link = LeitorDeLink.ler(
        'https://www.youtube.com/channel/UCBAb_DK4GYZqZR9MFA7y2Xg',
      ) as LinkDeCanal;

      await s.cadastrar(
        link: link,
        familiaId: 'f1',
        urlOriginal: 'x',
        autoAprovar: true,
      );

      // Nada espera o pai, mas nada chega à criança sem o pré-voo: tudo
      // está em `pendentes`, que a área de pais verifica sozinha.
      expect(await banco.paraRevisar('f1'), isEmpty);
      final estados = await banco.select(banco.videosDaFamilia).get();
      expect(estados, isNotEmpty);
      expect(estados.every((v) => v.estado == EstadoDoVideo.pendente), isTrue);
      expect(estados.every((v) => v.liberadoSozinho), isTrue);
      expect(await banco.pendentes('f1'), hasLength(estados.length));
    });

    test('a ordem da playlist/canal é preservada em VideoDaFonte', () async {
      final s = montar(responderFeed: (_) => feedGalinha);
      final link = LeitorDeLink.ler(
        'https://www.youtube.com/channel/UCBAb_DK4GYZqZR9MFA7y2Xg',
      ) as LinkDeCanal;
      final (fonte, _) = (await s.cadastrar(
        link: link,
        familiaId: 'f1',
        urlOriginal: 'x',
      ))!;

      final ordem =
          await (banco.select(banco.videosDaFonte)
                ..where((v) => v.fonteId.equals(fonte.id))
                ..orderBy([(v) => OrderingTerm.asc(v.posicao)]))
              .get();
      expect(ordem.map((v) => v.posicao).toList(), List.generate(15, (i) => i));
    });

    test('@handle resolve para UC… antes de sincronizar', () async {
      var pedidoDeHandle = false;
      final cliente = ClienteYoutube(
        http_: MockClient((req) async {
          if (req.url.path == '/@GalinhaPintadinha') {
            pedidoDeHandle = true;
            return http.Response(
              '<link rel="canonical" '
              'href="https://www.youtube.com/channel/UCBAb_DK4GYZqZR9MFA7y2Xg">',
              200,
            );
          }
          if (req.url.path.contains('/feeds/videos.xml')) {
            expect(
              req.url.queryParameters['playlist_id'],
              'UULFBAb_DK4GYZqZR9MFA7y2Xg',
            );
            return http.Response(feedGalinha, 200);
          }
          return http.Response(json200('x'), 200);
        }),
        esperaEntreRequisicoes: Duration.zero,
      );
      final s = SincronizadorDeFontes(
        banco: banco,
        cliente: cliente,
        importador: Importador(banco: banco, cliente: cliente),
      );

      final link = LeitorDeLink.ler(
        'https://www.youtube.com/@GalinhaPintadinha',
      ) as LinkDeCanalPorNome;
      final resultado = await s.cadastrar(
        link: link,
        familiaId: 'f1',
        urlOriginal: 'x',
      );

      expect(pedidoDeHandle, isTrue);
      expect(resultado!.$1.youtubeId, 'UCBAb_DK4GYZqZR9MFA7y2Xg');
    });

    test('handle que não resolve não cadastra fonte quebrada', () async {
      final cliente = ClienteYoutube(
        http_: MockClient(
          (_) async => http.Response('sem canonical aqui', 200),
        ),
      );
      final s = SincronizadorDeFontes(
        banco: banco,
        cliente: cliente,
        importador: Importador(banco: banco, cliente: cliente),
      );
      final link = LeitorDeLink.ler(
        'https://www.youtube.com/@NaoExiste',
      ) as LinkDeCanalPorNome;

      final resultado = await s.cadastrar(
        link: link,
        familiaId: 'f1',
        urlOriginal: 'x',
      );
      expect(resultado, isNull);
      expect(await banco.select(banco.fontes).get(), isEmpty);
    });
  });

  group('canal inexistente — HTML 404, não XML', () {
    test('sincronizar não estoura, e o SyncLog registra o erro', () async {
      final s = montar(responderFeed: (_) => feed404);
      final link = LeitorDeLink.ler(
        'https://www.youtube.com/channel/UC_INEXISTENTE_XXXXXXXXXX',
      ) as LinkDeCanal;

      final resultado = await s.cadastrar(
        link: link,
        familiaId: 'f1',
        urlOriginal: 'x',
      );
      final (_, sync) = resultado!;

      expect(sync.ok, isFalse);
      expect(sync.erro, isNotNull);

      final logs = await banco.select(banco.registrosDeSync).get();
      expect(logs.single.erro, isNotNull);
      expect(logs.single.terminadoEm, isNotNull);
    });
  });

  group('sincronizar de novo não duplica', () {
    test('segundo sync do mesmo canal não cria vídeo repetido', () async {
      final s = montar(responderFeed: (_) => feedGalinha);
      final link = LeitorDeLink.ler(
        'https://www.youtube.com/channel/UCBAb_DK4GYZqZR9MFA7y2Xg',
      ) as LinkDeCanal;
      final (fonte, _) = (await s.cadastrar(
        link: link,
        familiaId: 'f1',
        urlOriginal: 'x',
      ))!;

      await s.sincronizar(fonte);

      expect((await banco.select(banco.videos).get()).length, 15);
      expect((await banco.select(banco.videosDaFonte).get()).length, 15);
    });
  });

  group('Shorts não entram', () {
    const canal = 'UCX6OQ3DkcsbYNE6H8uQQuVA';
    const url = 'https://www.youtube.com/channel/$canal';
    final link = LeitorDeLink.ler(url) as LinkDeCanal;
    final idsDeShorts = LeitorDeFeed.ler(feedComShorts).itens
        .where((i) => i.ehShort)
        .map((i) => i.videoId)
        .toSet();

    Future<Set<String>> idsTrazidos() async =>
        (await banco.select(banco.videos).get())
            .map((v) => v.youtubeId)
            .toSet();

    test('canal busca a lista só de vídeos, com o nome do canal', () async {
      final pedidos = <Map<String, String>>[];
      final s = montar(
        responderFeed: (uri) {
          pedidos.add(uri.queryParameters);
          return uri.queryParameters['playlist_id'] ==
                  'UULF${canal.substring(2)}'
              ? feedSoVideos
              : feedComShorts;
        },
      );

      final (fonte, sync) = (await s.cadastrar(
        link: link,
        familiaId: 'f1',
        urlOriginal: url,
      ))!;

      expect(pedidos, hasLength(1));
      expect(sync.novos, 15);
      expect((await idsTrazidos()).intersection(idsDeShorts), isEmpty);
      expect(fonte.titulo, 'MrBeast');
    });

    test('sem a lista só de vídeos, o feed do canal é filtrado', () async {
      final s = montar(
        responderFeed: (uri) => uri.queryParameters.containsKey('playlist_id')
            ? feed404
            : feedComShorts,
      );

      final (fonte, sync) = (await s.cadastrar(
        link: link,
        familiaId: 'f1',
        urlOriginal: url,
      ))!;

      expect(sync.ok, isTrue);
      expect(sync.novos, 6);
      expect((await idsTrazidos()).intersection(idsDeShorts), isEmpty);
      expect(await banco.paraRevisar('f1'), hasLength(6));
      expect(fonte.titulo, 'MrBeast');
    });

    test('nem com autoAprovar um Short chega às crianças', () async {
      final s = montar(responderFeed: (_) => feedComShorts);
      await s.cadastrar(
        link: link,
        familiaId: 'f1',
        urlOriginal: url,
        autoAprovar: true,
      );
      expect((await idsTrazidos()).intersection(idsDeShorts), isEmpty);
    });

    test('playlist que mistura Shorts também é filtrada', () async {
      final s = montar(responderFeed: (_) => feedComShorts);
      final playlist = LeitorDeLink.ler(
        'https://www.youtube.com/playlist?list=PLabcdefghijklmnopqrstuvwxyz012345',
      ) as LinkDePlaylist;

      final (_, sync) = (await s.cadastrar(
        link: playlist,
        familiaId: 'f1',
        urlOriginal: 'x',
      ))!;

      expect(sync.novos, 6);
      expect((await idsTrazidos()).intersection(idsDeShorts), isEmpty);
    });
  });

  group('vídeos de canal que o oEmbed recusa', () {
    test('não viram revisão nem cobrança em "não foi possível"', () async {
      final s = montar(
        responderFeed: (_) => feedGalinha,
        oembedSempreOk: false,
      );
      final link = LeitorDeLink.ler(
        'https://www.youtube.com/channel/UCBAb_DK4GYZqZR9MFA7y2Xg',
      ) as LinkDeCanal;

      final resultado = await s.cadastrar(
        link: link,
        familiaId: 'f1',
        urlOriginal: 'x',
      );
      final (_, sync) = resultado!;

      expect(sync.recusados, 15);
      expect(sync.novos, 0);
      expect(await banco.pendentes('f1'), isEmpty);
      expect(await banco.paraRevisar('f1'), isEmpty);
      // "Não foi possível" existe para o link que o pai COLOU e que não deu
      // certo. Upload de canal que ninguém pediu e que nem toca não é
      // pendência do pai.
      expect(await banco.naoFoiPossivel('f1'), isEmpty);
    });
  });
}
