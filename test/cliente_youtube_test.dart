import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:safeyoutube/dados/enums.dart';
import 'package:safeyoutube/ingestao/cliente_youtube.dart';

void main() {
  const id = 'dQw4w9WgXcQ';

  String corpoOk() => jsonEncode({
    'title': 'Coelho pulando',
    'author_name': 'Canal do Coelho',
    'author_url': 'https://www.youtube.com/@coelho',
    'thumbnail_url': 'https://i2.ytimg.com/vi/$id/hqdefault.jpg',
  });

  ClienteYoutube comResposta(http.Response Function() responder, {int? conta}) {
    return ClienteYoutube(
      http_: MockClient((_) async => responder()),
      timeout: const Duration(milliseconds: 200),
      esperaEntreRequisicoes: Duration.zero,
    );
  }

  group('tradução de status — §6.1', () {
    test('200 traz os dados', () async {
      final c = comResposta(() => http.Response(corpoOk(), 200));
      final r = await c.oembed(id);
      expect(r.encontrado, isTrue);
      expect(r.dados!.titulo, 'Coelho pulando');
      expect(r.dados!.canalTitulo, 'Canal do Coelho');
    });

    test('A INVARIANTE: 200 nunca promove para OK', () async {
      // Medido contra 33 vídeos reais: o oEmbed devolveu 200 para todos,
      // inclusive os que só o player julga. Se 200 escrevesse OK, um vídeo
      // ficaria visível para a criança sem nunca passar pelo pré-voo.
      final c = comResposta(() => http.Response(corpoOk(), 200));
      final r = await c.oembed(id);
      expect(r.aptidao, Aptidao.naoVerificado);
      expect(r.aptidao, isNot(Aptidao.ok));
    });

    test('401 é embed desativado', () async {
      final c = comResposta(() => http.Response('', 401));
      expect((await c.oembed(id)).aptidao, Aptidao.semEmbed);
    });

    test('403 é embed desativado', () async {
      final c = comResposta(() => http.Response('', 403));
      expect((await c.oembed(id)).aptidao, Aptidao.semEmbed);
    });

    test('404 é indisponível', () async {
      final c = comResposta(() => http.Response('', 404));
      expect((await c.oembed(id)).aptidao, Aptidao.indisponivel);
    });
  });

  group('falha inconclusiva não pode virar reprovação — §16.1', () {
    test('429 vira NAO_VERIFICADO, não SEM_EMBED', () async {
      final c = comResposta(() => http.Response('', 429));
      final r = await c.oembed(id);
      expect(r.aptidao, Aptidao.naoVerificado);
      expect(r.aptidao, isNot(Aptidao.semEmbed));
    });

    test('500 vira NAO_VERIFICADO', () async {
      final c = comResposta(() => http.Response('', 500));
      expect((await c.oembed(id)).aptidao, Aptidao.naoVerificado);
    });

    test('timeout vira NAO_VERIFICADO', () async {
      final c = ClienteYoutube(
        http_: MockClient((_) async {
          await Future<void>.delayed(const Duration(seconds: 2));
          return http.Response(corpoOk(), 200);
        }),
        timeout: const Duration(milliseconds: 100),
      );
      expect((await c.oembed(id)).aptidao, Aptidao.naoVerificado);
    });

    test('corpo ilegível com 200 não vira aprovação', () async {
      final c = comResposta(() => http.Response('isso nao e json', 200));
      final r = await c.oembed(id);
      expect(r.aptidao, Aptidao.naoVerificado);
      expect(r.encontrado, isFalse);
    });
  });

  group('retry e cache — §6.7', () {
    test('500 é tentado duas vezes; 404 só uma', () async {
      var chamadas = 0;
      final c500 = ClienteYoutube(
        http_: MockClient((_) async {
          chamadas++;
          return http.Response('', 500);
        }),
        timeout: const Duration(milliseconds: 200),
      );
      await c500.oembed(id);
      expect(chamadas, 2, reason: '5xx merece segunda tentativa');

      chamadas = 0;
      final c404 = ClienteYoutube(
        http_: MockClient((_) async {
          chamadas++;
          return http.Response('', 404);
        }),
      );
      await c404.oembed(id);
      expect(chamadas, 1, reason: '404 é veredito, não tenta de novo');
    });

    test('resposta boa vem do cache na segunda vez', () async {
      var chamadas = 0;
      final c = ClienteYoutube(
        http_: MockClient((_) async {
          chamadas++;
          return http.Response(corpoOk(), 200);
        }),
      );
      await c.oembed(id);
      await c.oembed(id);
      expect(chamadas, 1);
    });

    test('falha de rede NÃO entra no cache', () async {
      // Guardar um soluço de rede transformaria 8 segundos de instabilidade
      // num veredito de 10 minutos.
      var chamadas = 0;
      final c = ClienteYoutube(
        http_: MockClient((_) async {
          chamadas++;
          return http.Response('', 503);
        }),
        timeout: const Duration(milliseconds: 200),
      );
      await c.oembed(id);
      final depoisDaPrimeira = chamadas;
      await c.oembed(id);
      expect(chamadas, greaterThan(depoisDaPrimeira));
    });
  });

  group('resolução de canal — §6.4', () {
    test('extrai o UC do rel=canonical', () {
      const html =
          '<link rel="canonical" href="https://www.youtube.com/channel/UCBAb_DK4GYZqZR9MFA7y2Xg">';
      expect(
        ClienteYoutube.canalCanonico(html),
        'UCBAb_DK4GYZqZR9MFA7y2Xg',
      );
    });

    test('A ARMADILHA: ignora "channelId", que aponta para canal irmão', () {
      // Medido na página real da Galinha Pintadinha: o rel=canonical dá o
      // canal certo e o primeiro "channelId" do HTML dá "Galinha Pintadinha
      // Mini". Como o id fica gravado para sempre, pegar o errado entrega
      // para a criança os uploads de outro canal, sem aviso.
      const html = '''
        <script>{"channelId":"UCs125V_JnMSSBG9U4rY9-aQ"}</script>
        <link rel="canonical" href="https://www.youtube.com/channel/UCBAb_DK4GYZqZR9MFA7y2Xg">
      ''';
      final id = ClienteYoutube.canalCanonico(html);
      expect(id, 'UCBAb_DK4GYZqZR9MFA7y2Xg');
      expect(id, isNot('UCs125V_JnMSSBG9U4rY9-aQ'));
    });

    test('sem canonical devolve nulo, para o pai informar /channel/UC…', () {
      expect(ClienteYoutube.canalCanonico('<html>nada aqui</html>'), isNull);
    });
  });

  group('thumbnails — §6.3', () {
    test('hqdefault é o padrão porque sempre existe', () {
      expect(ClienteYoutube.thumb(id), contains('hqdefault'));
      expect(ClienteYoutube.thumb(id, alta: true), contains('maxresdefault'));
    });

    test('a allowlist aceita os subdomínios que o RSS realmente usa', () {
      for (final host in ['i', 'i1', 'i2', 'i3', 'i4']) {
        expect(
          ClienteYoutube.hostDeThumbPermitido(
            'https://$host.ytimg.com/vi/$id/hqdefault.jpg',
          ),
          isTrue,
          reason: '$host.ytimg.com apareceu em feed real',
        );
      }
    });

    test('recusa host de fora e http sem tls', () {
      expect(
        ClienteYoutube.hostDeThumbPermitido('https://ytimg.com.mau.co/x.jpg'),
        isFalse,
      );
      expect(
        ClienteYoutube.hostDeThumbPermitido('http://i.ytimg.com/x.jpg'),
        isFalse,
      );
    });
  });
}
