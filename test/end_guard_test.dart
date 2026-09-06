import 'package:flutter_test/flutter_test.dart';
import 'package:safeyoutube/player/end_guard.dart';

void main() {
  group('duração desconhecida', () {
    test('duração zero não produz ponto de corte', () {
      expect(EndGuard.pontoDeCorte(Duration.zero), isNull);
    });

    test('o bug da spec: posição 0 com duração 0 não corta', () {
      // Com "duração − 2s" literal isto pausaria o vídeo no segundo zero,
      // porque o alvo seria −2s e 0 >= −2.
      expect(
        EndGuard.deveCortar(posicao: Duration.zero, duracao: Duration.zero),
        isFalse,
      );
    });

    test('duração negativa não produz ponto de corte', () {
      expect(EndGuard.pontoDeCorte(const Duration(seconds: -5)), isNull);
    });
  });

  group('vídeo longo: manda a margem fixa de 2s', () {
    test('10 minutos corta em 9:58', () {
      expect(
        EndGuard.pontoDeCorte(const Duration(minutes: 10)),
        const Duration(minutes: 9, seconds: 58),
      );
    });

    test('2 horas corta 2s antes do fim', () {
      expect(
        EndGuard.pontoDeCorte(const Duration(hours: 2)),
        const Duration(hours: 1, minutes: 59, seconds: 58),
      );
    });
  });

  group('vídeo curto: manda a fração, o vídeo continua tocando', () {
    test('20s é o ponto onde as duas regras se encontram', () {
      expect(
        EndGuard.pontoDeCorte(const Duration(seconds: 20)),
        const Duration(seconds: 18),
      );
    });

    test('Short de 3s corta em 2.7s, não em 1s', () {
      expect(
        EndGuard.pontoDeCorte(const Duration(seconds: 3)),
        const Duration(milliseconds: 2700),
      );
    });

    test('Short de 2s ainda toca 1.8s em vez de nunca começar', () {
      final corte = EndGuard.pontoDeCorte(const Duration(seconds: 2))!;
      expect(corte, const Duration(milliseconds: 1800));
      expect(corte, greaterThan(Duration.zero));
    });
  });

  group('comparação de posição', () {
    const duracao = Duration(minutes: 10);

    test('antes do corte não corta', () {
      expect(
        EndGuard.deveCortar(
          posicao: const Duration(minutes: 9, seconds: 57),
          duracao: duracao,
        ),
        isFalse,
      );
    });

    test('exatamente no corte já corta', () {
      expect(
        EndGuard.deveCortar(
          posicao: const Duration(minutes: 9, seconds: 58),
          duracao: duracao,
        ),
        isTrue,
      );
    });

    test('depois do corte corta', () {
      expect(
        EndGuard.deveCortar(
          posicao: const Duration(minutes: 9, seconds: 59),
          duracao: duracao,
        ),
        isTrue,
      );
    });
  });
}
