import 'package:flutter_test/flutter_test.dart';
import 'package:safeyoutube/ingestao/link.dart';

/// Achar links do YouTube no meio de um texto livre — o que chega pelo
/// "Compartilhar" do Android (docs/compartilhar-do-youtube.md, §3.2).
void main() {
  const id = 'dQw4w9WgXcQ';
  List<String> extrair(String texto) => LeitorDeLink.extrairLinks(texto);

  group('o que o app do YouTube manda', () {
    test('só a URL, com o ?si= do compartilhar', () {
      expect(extrair('https://youtu.be/$id?si=Ab12Cd34'), [
        'https://youtu.be/$id?si=Ab12Cd34',
      ]);
    });

    test('o ?si= não atrapalha o leitor', () {
      final link = LeitorDeLink.ler(extrair('https://youtu.be/$id?si=x').first);
      expect((link as LinkDeVideo).videoId, id);
    });

    test('shorts com ?si=', () {
      final links = extrair('https://youtube.com/shorts/$id?si=x');
      expect((LeitorDeLink.ler(links.single) as LinkDeVideo).videoId, id);
    });

    test('canal por @handle com ?si=', () {
      final links = extrair('https://youtube.com/@GalinhaPintadinha?si=x');
      expect(
        (LeitorDeLink.ler(links.single) as LinkDeCanalPorNome).nome,
        'GalinhaPintadinha',
      );
    });

    test('playlist com ?si=', () {
      final links = extrair('https://youtube.com/playlist?list=PLabc&si=x');
      expect(
        (LeitorDeLink.ler(links.single) as LinkDePlaylist).playlistId,
        'PLabc',
      );
    });

    test('frase com a URL no fim, como versões antigas do app', () {
      expect(
        extrair(
          'Assista "Galinha Pintadinha" no YouTube: https://youtu.be/$id',
        ),
        ['https://youtu.be/$id'],
      );
    });
  });

  group('mensagens de WhatsApp e afins', () {
    test('vários links no meio do texto, com emoji', () {
      final texto =
          'Oi! 😍 a escola mandou estes:\n'
          '1) https://www.youtube.com/watch?v=aaaaaaaaaaa\n'
          '2) youtu.be/bbbbbbbbbbb — esse é ótimo\n'
          'e o canal m.youtube.com/@MundoBita 🐻';
      expect(extrair(texto), [
        'https://www.youtube.com/watch?v=aaaaaaaaaaa',
        'youtu.be/bbbbbbbbbbb',
        'm.youtube.com/@MundoBita',
      ]);
    });

    test('pontuação colada no fim sai', () {
      expect(extrair('olha esse: https://youtu.be/$id!'), [
        'https://youtu.be/$id',
      ]);
      expect(extrair('(https://youtu.be/$id).'), ['https://youtu.be/$id']);
      expect(extrair('vê youtu.be/$id…'), ['youtu.be/$id']);
    });

    test('aspas curvas em volta', () {
      expect(extrair('“https://youtu.be/$id”'), ['https://youtu.be/$id']);
    });

    test('o mesmo link duas vezes vira um', () {
      expect(extrair('https://youtu.be/$id e de novo https://youtu.be/$id'), [
        'https://youtu.be/$id',
      ]);
    });

    test('mantém a ordem em que apareceram', () {
      expect(extrair('youtu.be/bbbbbbbbbbb youtu.be/aaaaaaaaaaa'), [
        'youtu.be/bbbbbbbbbbb',
        'youtu.be/aaaaaaaaaaa',
      ]);
    });
  });

  group('o que não é link do YouTube', () {
    test('texto sem link nenhum', () {
      expect(extrair('Mãe, posso ver o do vulcão?'), isEmpty);
    });

    test('link de outro site', () {
      expect(extrair('https://vimeo.com/123 e https://example.com/x'), isEmpty);
    });

    test('youtube.com dentro de outro domínio não conta', () {
      expect(extrair('https://naoyoutube.com/watch?v=$id'), isEmpty);
      expect(extrair('https://youtube.com.golpe.net/x'), isEmpty);
    });

    test('palavra solta de 11 letras não vira vídeo', () {
      expect(extrair('assistimos o dQw4w9WgXcQ ontem'), isEmpty);
    });

    test('mix do YouTube é extraído, e o leitor recusa com o motivo', () {
      final links = extrair('https://www.youtube.com/playlist?list=RDabc');
      final link = LeitorDeLink.ler(links.single);
      expect(link, isA<LinkRecusado>());
      expect((link as LinkRecusado).motivo, contains('mix'));
    });
  });
}
