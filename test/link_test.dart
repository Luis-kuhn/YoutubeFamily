import 'package:flutter_test/flutter_test.dart';
import 'package:safeyoutube/ingestao/link.dart';

/// Testes do parser da §6.5. Todas as formas que a especificação manda
/// aceitar, e todas as que manda recusar.
void main() {
  const id = 'dQw4w9WgXcQ';

  LinkDeVideo video(String entrada) => LeitorDeLink.ler(entrada) as LinkDeVideo;

  group('formas de vídeo', () {
    test('watch?v=', () {
      expect(video('https://www.youtube.com/watch?v=$id').videoId, id);
    });

    test('youtu.be encurtado', () {
      expect(video('https://youtu.be/$id').videoId, id);
    });

    test('shorts', () {
      expect(video('https://www.youtube.com/shorts/$id').videoId, id);
    });

    test('embed', () {
      expect(video('https://www.youtube.com/embed/$id').videoId, id);
    });

    test('id puro de 11 caracteres', () {
      expect(video(id).videoId, id);
    });

    test('sem protocolo', () {
      expect(video('youtube.com/watch?v=$id').videoId, id);
    });

    test('com espaço em volta, como sai de um copiar e colar', () {
      expect(video('  https://youtu.be/$id  ').videoId, id);
    });

    test('m.youtube.com, que é o que sai do compartilhar do celular', () {
      expect(video('https://m.youtube.com/watch?v=$id').videoId, id);
    });

    test('parâmetros extras de rastreio não atrapalham', () {
      expect(video('https://youtu.be/$id?si=AbC123&t=42').videoId, id);
    });
  });

  group('ao vivo', () {
    test('é reconhecido e vem sinalizado', () {
      final r = video('https://www.youtube.com/live/$id');
      expect(r.videoId, id);
      expect(r.aoVivo, isTrue);
    });

    test('vídeo comum não é sinalizado como ao vivo', () {
      expect(video('https://youtu.be/$id').aoVivo, isFalse);
    });
  });

  group('a ambiguidade que precisa virar pergunta', () {
    test('watch com list devolve os dois, sem decidir', () {
      final r = video('https://www.youtube.com/watch?v=$id&list=PL123abc');
      expect(r.videoId, id);
      expect(r.playlistId, 'PL123abc');
      expect(r.ambiguo, isTrue);
    });

    test('watch sem list não é ambíguo', () {
      expect(video('https://www.youtube.com/watch?v=$id').ambiguo, isFalse);
    });

    test('lista imprestável é descartada, mas o vídeo é aproveitado', () {
      // Colar da barra de endereço enquanto se assiste algo da fila "assistir
      // mais tarde" traz &list=WL junto. O vídeo continua bom.
      final r = video('https://www.youtube.com/watch?v=$id&list=WL');
      expect(r.videoId, id);
      expect(r.playlistId, isNull);
      expect(r.ambiguo, isFalse);
    });
  });

  group('playlists', () {
    test('PL é aceita', () {
      final r = LeitorDeLink.ler(
        'https://www.youtube.com/playlist?list=PLabc123',
      );
      expect((r as LinkDePlaylist).playlistId, 'PLabc123');
    });

    test('UU (uploads do canal) é aceita', () {
      final r = LeitorDeLink.ler(
        'https://www.youtube.com/playlist?list=UUabc123',
      );
      expect(r, isA<LinkDePlaylist>());
    });

    for (final caso in {
      'WL': 'assistir mais tarde',
      'LL': 'curtidos',
      'FLabc': 'favoritos',
      'RDabc': 'mix automático',
    }.entries) {
      test('${caso.key} é recusada (${caso.value})', () {
        final r = LeitorDeLink.ler(
          'https://www.youtube.com/playlist?list=${caso.key}',
        );
        expect(r, isA<LinkRecusado>());
      });
    }
  });

  group('canais', () {
    test('/channel/UC… já está no formato do RSS', () {
      final r = LeitorDeLink.ler(
        'https://www.youtube.com/channel/UCBAb_DK4GYZqZR9MFA7y2Xg',
      );
      expect((r as LinkDeCanal).canalId, 'UCBAb_DK4GYZqZR9MFA7y2Xg');
    });

    test('/channel/ com id que não começa em UC é recusado', () {
      final r = LeitorDeLink.ler('https://www.youtube.com/channel/XYZ123');
      expect(r, isA<LinkRecusado>());
    });

    test('@handle precisa de resolução por rede', () {
      final r = LeitorDeLink.ler('https://www.youtube.com/@GalinhaPintadinha');
      expect((r as LinkDeCanalPorNome).nome, 'GalinhaPintadinha');
    });

    test('/c/nome precisa de resolução por rede', () {
      final r = LeitorDeLink.ler('https://www.youtube.com/c/MundoBita');
      expect((r as LinkDeCanalPorNome).nome, 'MundoBita');
    });

    test('/user/nome precisa de resolução por rede', () {
      final r = LeitorDeLink.ler('https://www.youtube.com/user/antigo');
      expect((r as LinkDeCanalPorNome).nome, 'antigo');
    });
  });

  group('recusas', () {
    test('outro site', () {
      final r = LeitorDeLink.ler('https://vimeo.com/12345');
      expect((r as LinkRecusado).motivo, contains('vimeo.com'));
    });

    test('vazio', () {
      expect(LeitorDeLink.ler('   '), isA<LinkRecusado>());
    });

    test('id de vídeo com tamanho errado', () {
      expect(
        LeitorDeLink.ler('https://youtu.be/curto'),
        isA<LinkRecusado>(),
      );
    });

    test('id com caractere inválido', () {
      expect(
        LeitorDeLink.ler('https://www.youtube.com/watch?v=abc!defghij'),
        isA<LinkRecusado>(),
      );
    });

    test('home do YouTube', () {
      expect(LeitorDeLink.ler('https://www.youtube.com'), isA<LinkRecusado>());
    });

    test('watch sem o parâmetro v', () {
      expect(
        LeitorDeLink.ler('https://www.youtube.com/watch'),
        isA<LinkRecusado>(),
      );
    });

    test('resultados de busca não viram fonte', () {
      expect(
        LeitorDeLink.ler('https://www.youtube.com/results?search_query=gato'),
        isA<LinkRecusado>(),
      );
    });
  });
}
