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
import 'package:safeyoutube/ingestao/importador.dart';
import 'package:safeyoutube/ingestao/link.dart';
import 'package:safeyoutube/ingestao/sincronizador_de_fontes.dart';

void main() {
  late Banco banco;
  final feedGalinha = File('test/fixtures/feed_canal_galinha.xml').readAsStringSync();
  final feed404 = File('test/fixtures/feed_canal_404.html').readAsStringSync();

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
    await banco.into(banco.familias).insert(
      FamiliasCompanion.insert(id: 'f1', nome: 'Casa', criadaEm: DateTime.utc(2026)),
    );
  });
  tearDown(() => banco.close());

  group('cadastrar canal — fluxo ponta a ponta contra feed real', () {
    test('canal já em UC… traz os 15 vídeos como pendentes', () async {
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
      expect((await banco.pendentes('f1')).length, 15);
    });

    test('autoAprovar entra aprovado, não pendente', () async {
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

      expect(await banco.pendentes('f1'), isEmpty);
      final estados = await banco.select(banco.videosDaFamilia).get();
      expect(estados.every((v) => v.estado == EstadoDoVideo.aprovado), isTrue);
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

      final ordem = await (banco.select(banco.videosDaFonte)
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
            expect(req.url.queryParameters['channel_id'], 'UCBAb_DK4GYZqZR9MFA7y2Xg');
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

      final link = LeitorDeLink.ler('https://www.youtube.com/@GalinhaPintadinha')
          as LinkDeCanalPorNome;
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
        http_: MockClient((_) async => http.Response('sem canonical aqui', 200)),
      );
      final s = SincronizadorDeFontes(
        banco: banco,
        cliente: cliente,
        importador: Importador(banco: banco, cliente: cliente),
      );
      final link =
          LeitorDeLink.ler('https://www.youtube.com/@NaoExiste') as LinkDeCanalPorNome;

      final resultado = await s.cadastrar(link: link, familiaId: 'f1', urlOriginal: 'x');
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

      final resultado = await s.cadastrar(link: link, familiaId: 'f1', urlOriginal: 'x');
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

  group('vídeos que o oEmbed recusa entram em "não foi possível"', () {
    test('canal com vídeos ruins não vira 15 pendentes', () async {
      final s = montar(responderFeed: (_) => feedGalinha, oembedSempreOk: false);
      final link = LeitorDeLink.ler(
        'https://www.youtube.com/channel/UCBAb_DK4GYZqZR9MFA7y2Xg',
      ) as LinkDeCanal;

      final resultado = await s.cadastrar(link: link, familiaId: 'f1', urlOriginal: 'x');
      final (_, sync) = resultado!;

      expect(sync.recusados, 15);
      expect(sync.novos, 0);
      expect(await banco.pendentes('f1'), isEmpty);
      expect((await banco.naoFoiPossivel('f1')).length, 15);
    });
  });
}
