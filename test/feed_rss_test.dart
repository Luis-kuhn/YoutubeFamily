import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:safeyoutube/ingestao/feed_rss.dart';

/// Testes contra fixtures baixadas do YouTube real em 2026-08-29 — não são
/// XML inventado. `feed_canal_404.html` é a página de erro HTML que o
/// YouTube devolve para um channel_id inexistente: não é XML, e o parser
/// precisa engolir isso sem estourar.
void main() {
  String ler(String nome) => File('test/fixtures/$nome').readAsStringSync();

  group('feed de canal real (Galinha Pintadinha)', () {
    late ResultadoDoFeed r;
    setUp(() => r = LeitorDeFeed.ler(ler('feed_canal_galinha.xml')));

    test('lê o título do canal', () {
      expect(r.titulo, 'Galinha Pintadinha');
    });

    test('lê exatamente o teto de 15 itens', () {
      expect(r.ok, isTrue);
      expect(r.itens.length, 15);
      expect(r.bateuNoTeto, 15);
    });

    test('cada item tem os campos que a ingestão precisa', () {
      final primeiro = r.itens.first;
      expect(primeiro.videoId, hasLength(11));
      expect(primeiro.titulo, isNotEmpty);
      expect(primeiro.canalId, 'UCBAb_DK4GYZqZR9MFA7y2Xg');
      expect(primeiro.canalTitulo, 'Galinha Pintadinha');
      expect(primeiro.thumbUrl, contains('ytimg.com'));
      expect(primeiro.publicadoEm.year, greaterThan(2000));
    });

    test('a posição é a ordem de aparição no documento', () {
      expect(
        r.itens.map((i) => i.posicao).toList(),
        List.generate(15, (i) => i),
      );
    });

    test('não há vídeo repetido no mesmo feed', () {
      final ids = r.itens.map((i) => i.videoId).toSet();
      expect(ids.length, r.itens.length);
    });
  });

  group('feed de playlist real', () {
    late ResultadoDoFeed r;
    setUp(() => r = LeitorDeFeed.ler(ler('feed_playlist.xml')));

    test('também tem o mesmo teto de 15 — não é exclusividade de canal', () {
      expect(r.itens.length, 15);
    });

    test('a posição vem da ordem no documento — o YouTube não manda '
        'yt:position', () {
      // Medido: o campo simplesmente não existe na resposta real.
      expect(
        r.itens.map((i) => i.posicao).toList(),
        List.generate(15, (i) => i),
      );
    });
  });

  group('Shorts — fixtures reais de 2026-11-21', () {
    test('o feed do canal marca os Shorts pelo link /shorts/', () {
      final r = LeitorDeFeed.ler(ler('feed_canal_com_shorts.xml'));
      expect(r.itens, hasLength(15));
      expect(r.itens.where((i) => i.ehShort), hasLength(9));
    });

    test('a lista UULF… (uploads só de vídeos) não traz Short algum', () {
      final r = LeitorDeFeed.ler(ler('feed_so_videos_com_shorts.xml'));
      expect(r.itens, hasLength(15));
      expect(r.itens.where((i) => i.ehShort), isEmpty);
      // E se chama "Videos", não pelo nome do canal.
      expect(r.titulo, 'Videos');
      expect(r.itens.first.canalTitulo, 'MrBeast');
    });

    test('feed sem Shorts não marca nada', () {
      final r = LeitorDeFeed.ler(ler('feed_canal_galinha.xml'));
      expect(r.itens.where((i) => i.ehShort), isEmpty);
    });
  });

  group('canal inexistente devolve HTML, não XML', () {
    test('não estoura — devolve resultado com erro legível', () {
      final r = LeitorDeFeed.ler(ler('feed_canal_404.html'));
      expect(r.ok, isFalse);
      expect(r.itens, isEmpty);
      expect(r.erro, isNotNull);
    });
  });

  group('casos sintéticos', () {
    test('feed atom válido mas sem nenhum entry', () {
      const xml = '''
        <feed xmlns="http://www.w3.org/2005/Atom">
          <title>Canal Vazio</title>
        </feed>
      ''';
      final r = LeitorDeFeed.ler(xml);
      expect(r.ok, isFalse);
      expect(r.titulo, 'Canal Vazio');
      expect(r.erro, contains('vazio'));
    });

    test('entry sem videoId é descartada, não derruba o feed inteiro', () {
      const xml = '''
        <feed xmlns:yt="http://www.youtube.com/xml/schemas/2015"
              xmlns="http://www.w3.org/2005/Atom">
          <title>Canal</title>
          <entry>
            <title>Sem id de vídeo</title>
            <published>2026-01-01T00:00:00+00:00</published>
          </entry>
          <entry>
            <yt:videoId>aaaaaaaaaaa</yt:videoId>
            <title>Este tem tudo</title>
            <published>2026-01-02T00:00:00+00:00</published>
          </entry>
        </feed>
      ''';
      final r = LeitorDeFeed.ler(xml);
      expect(r.itens.length, 1);
      expect(r.itens.single.videoId, 'aaaaaaaaaaa');
    });

    test('xml completamente quebrado não estoura', () {
      final r = LeitorDeFeed.ler('isto < não > é xml válido &');
      expect(r.ok, isFalse);
    });

    test('texto vazio não estoura', () {
      final r = LeitorDeFeed.ler('');
      expect(r.ok, isFalse);
    });
  });
}
