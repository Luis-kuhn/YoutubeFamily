import 'package:flutter_test/flutter_test.dart';
import 'package:safeyoutube/dados/enums.dart';
import 'package:safeyoutube/troca/formato.dart';
import 'package:safeyoutube/troca/validador.dart';

/// As linhas hostis da §5 do plano, uma a uma.
///
/// O arquivo chega por WhatsApp e pendrive e pode ter sido editado por
/// qualquer um. Cada teste aqui é um jeito conhecido de sujar o banco por
/// dentro — e este é o mesmo código que vai guardar a borda do servidor
/// quando a sincronização existir (§14).
void main() {
  final agora = DateTime.utc(2026, 9, 6, 17);

  Object ler(String linha) {
    final lida = lerLinhaDeDados(1, linha);
    if (lida is Recusa) return lida;
    return validarLinha(lida as LinhaLida, agora: agora);
  }

  String motivo(Object o) => (o as Recusa).motivo;

  group('tipo é conferido, nunca convertido', () {
    test('número em texto não vira número', () {
      final r = ler(
        '{"t":"regraDeTempo","id":"r1","perfilId":"p1",'
        '"minutosPorDia":"60"}',
      );
      expect(r, isA<Recusa>());
      expect(motivo(r), contains('inteiro'));
    });

    test('fracionário em campo inteiro é recusa', () {
      expect(
        ler('{"t":"colecao","id":"c1","nome":"X","ordem":1.5}'),
        isA<Recusa>(),
      );
    });

    test('1e309 (Infinity) é recusa', () {
      expect(
        ler('{"t":"colecao","id":"c1","nome":"X","ordem":1e309}'),
        isA<Recusa>(),
      );
    });

    test('objeto aninhado onde se espera escalar é recusa', () {
      expect(
        ler('{"t":"perfil","id":"p1","nome":{"a":{"b":"c"}}}'),
        isA<Recusa>(),
      );
    });

    test('booleano onde se espera texto é recusa', () {
      expect(ler('{"t":"perfil","id":"p1","nome":true}'), isA<Recusa>());
    });

    test('texto onde se espera booleano é recusa', () {
      expect(
        ler('{"t":"perfil","id":"p1","nome":"Manu","ativo":"sim"}'),
        isA<Recusa>(),
      );
    });
  });

  group('datas', () {
    test('carimbo no futuro é recusado', () {
      // Sem isto, uma linha com atualizadoEm em 2999 ganha TODA mesclagem
      // futura: é o jeito silencioso de fixar um vídeo aprovado que ninguém
      // mais consegue bloquear.
      final r = ler(
        '{"t":"permissao","youtubeId":"dQw4w9WgXcQ",'
        '"estado":"aprovado","atualizadoEm":"2999-01-01T00:00:00Z"}',
      );
      expect(r, isA<Recusa>());
      expect(motivo(r), contains('futuro'));
    });

    test('carimbo velho demais é recusado', () {
      expect(
        ler(
          '{"t":"perfil","id":"p1","nome":"Manu",'
          '"atualizadoEm":"1999-01-01T00:00:00Z"}',
        ),
        isA<Recusa>(),
      );
    });

    test('mas publicadoEm antigo é legítimo — vídeo de 2012 existe', () {
      final r = ler(
        '{"t":"video","youtubeId":"dQw4w9WgXcQ","titulo":"X",'
        '"aptidao":"ok","publicadoEm":"2012-03-04T00:00:00Z"}',
      );
      expect(r, isA<RegistroDeVideo>());
      expect((r as RegistroDeVideo).publicadoEm, DateTime.utc(2012, 3, 4));
    });

    test('data ilegível é recusada', () {
      expect(
        ler('{"t":"perfil","id":"p1","nome":"Manu","atualizadoEm":"ontem"}'),
        isA<Recusa>(),
      );
    });
  });

  group('valores fechados', () {
    test('estado desconhecido recusa a linha, não cai num padrão', () {
      // Um `estado` ilegível que virasse "pendente" mudaria decisão que o
      // pai já tomou.
      final r = ler(
        '{"t":"permissao","youtubeId":"dQw4w9WgXcQ",'
        '"estado":"liberadinho"}',
      );
      expect(r, isA<Recusa>());
      expect(motivo(r), contains('liberadinho'));
    });

    test(
      'chave repetida: o dart:convert fica com a última, e ela é validada',
      () {
        final r = ler(
          '{"t":"permissao","youtubeId":"dQw4w9WgXcQ",'
          '"estado":"aprovado","estado":"bloqueado"}',
        );
        expect((r as RegistroDePermissao).estado, EstadoDoVideo.bloqueado);
      },
    );

    test('dia da semana fora de 0…6 é recusado', () {
      expect(
        ler(
          '{"t":"regraDeTempo","id":"r1","perfilId":"p1",'
          '"diasSemana":[0,7]}',
        ),
        isA<Recusa>(),
      );
    });

    test('diasSemana ausente é a semana inteira', () {
      final r = ler('{"t":"regraDeTempo","id":"r1","perfilId":"p1"}');
      expect((r as RegistroDeRegraDeTempo).diasSemana, [0, 1, 2, 3, 4, 5, 6]);
    });

    test('videosPorSessao ausente é sem pausa — arquivo de antes do campo', () {
      final r = ler('{"t":"regraDeTempo","id":"r1","perfilId":"p1"}');
      expect((r as RegistroDeRegraDeTempo).videosPorSessao, isNull);
    });

    test('videosPorSessao zero ou fora da faixa é recusado', () {
      for (final valor in ['0', '101', '"3"']) {
        expect(
          ler(
            '{"t":"regraDeTempo","id":"r1","perfilId":"p1",'
            '"videosPorSessao":$valor}',
          ),
          isA<Recusa>(),
          reason: valor,
        );
      }
    });

    test('minutosPorDia fora da faixa é recusado', () {
      expect(
        ler(
          '{"t":"regraDeTempo","id":"r1","perfilId":"p1",'
          '"minutosPorDia":99999}',
        ),
        isA<Recusa>(),
      );
    });
  });

  group('endereços', () {
    test(
      'thumb de host estranho não descarta o vídeo: cai para a canônica',
      () {
        final r = ler(
          '{"t":"video","youtubeId":"dQw4w9WgXcQ","titulo":"X",'
          '"aptidao":"ok","thumbUrl":"https://rastreador.example/pixel.jpg"}',
        );
        expect(r, isA<RegistroDeVideo>());
        expect((r as RegistroDeVideo).thumbUrl, contains('ytimg.com'));
        expect(r.thumbUrl, contains('dQw4w9WgXcQ'));
      },
    );

    test('ytimg com subdomínio numerado é aceita como veio', () {
      final r = ler(
        '{"t":"video","youtubeId":"dQw4w9WgXcQ","titulo":"X",'
        '"aptidao":"ok","thumbUrl":"https://i3.ytimg.com/vi/dQw4w9WgXcQ/hq.jpg"}',
      );
      expect((r as RegistroDeVideo).thumbUrl, startsWith('https://i3.ytimg'));
    });

    test('fonte com url que não é do YouTube é recusada', () {
      final r = ler(
        '{"t":"fonte","id":"f1","tipo":"canal",'
        '"youtubeId":"UCabcdefghijklmnopqrstuv",'
        '"urlOriginal":"https://evil.example/x"}',
      );
      expect(r, isA<Recusa>());
      expect(motivo(r), contains('YouTube'));
    });

    test('javascript: na url é recusado', () {
      expect(
        ler(
          '{"t":"fonte","id":"f1","tipo":"canal",'
          '"youtubeId":"UCabcdefghijklmnopqrstuv",'
          '"urlOriginal":"javascript:alert(1)"}',
        ),
        isA<Recusa>(),
      );
    });
  });

  group('ids', () {
    test('id de vídeo com tamanho errado é recusado', () {
      expect(
        ler(
          '{"t":"video","youtubeId":"curto","titulo":"X",'
          '"aptidao":"ok"}',
        ),
        isA<Recusa>(),
      );
    });

    test('canal cadastrado por handle é recusado — o RSS exige o UC…', () {
      final r = ler(
        '{"t":"fonte","id":"f1","tipo":"canal",'
        '"youtubeId":"@GalinhaPintadinha",'
        '"urlOriginal":"https://www.youtube.com/@GalinhaPintadinha"}',
      );
      expect(r, isA<Recusa>());
      expect(motivo(r), contains('fonte do tipo'));
    });

    test('id com aspas e espaço é recusado', () {
      expect(
        ler('{"t":"colecao","id":"c1\' OR 1=1 --","nome":"X"}'),
        isA<Recusa>(),
      );
    });
  });

  group('texto', () {
    test('caractere de controle é removido do nome', () {
      final r = ler('{"t":"perfil","id":"p1","nome":"Hel\\u0000oisa"}');
      expect((r as RegistroDePerfil).nome, 'Heloisa');
    });

    test('nome gigante é recusado', () {
      final r = ler('{"t":"perfil","id":"p1","nome":"${'a' * 200}"}');
      expect(r, isA<Recusa>());
    });

    test('nome vazio é recusado', () {
      expect(ler('{"t":"perfil","id":"p1","nome":"   "}'), isA<Recusa>());
    });
  });
}
