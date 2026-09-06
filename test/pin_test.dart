import 'package:flutter_test/flutter_test.dart';
import 'package:safeyoutube/auth/pin.dart';

/// O PIN é a única trava da área de pais. Se ele aceitar o PIN errado, a
/// criança administra o catálogo; se rejeitar o certo, o pai fica de fora.
void main() {
  group('hash e conferência', () {
    test('o PIN certo confere', () {
      final r = Pin.criarHash('1234');
      expect(
        Pin.conferir(pin: '1234', hashArmazenado: r.hash, saltArmazenado: r.salt),
        isTrue,
      );
    });

    test('o PIN errado não confere', () {
      final r = Pin.criarHash('1234');
      expect(
        Pin.conferir(pin: '9999', hashArmazenado: r.hash, saltArmazenado: r.salt),
        isFalse,
      );
    });

    test('PINs diferentes produzem hashes diferentes', () {
      final a = Pin.criarHash('1234');
      final b = Pin.criarHash('4321');
      expect(a.hash, isNot(b.hash));
    });

    test('o mesmo PIN produz hashes diferentes em chamadas diferentes', () {
      // O salt é aleatório a cada chamada — dois pais com o mesmo PIN não
      // podem ter o mesmo hash gravado, senão um vazamento do banco de um
      // revelaria o PIN do outro por comparação direta.
      final a = Pin.criarHash('1234');
      final b = Pin.criarHash('1234');
      expect(a.salt, isNot(b.salt));
      expect(a.hash, isNot(b.hash));
    });

    test('salt errado não confere mesmo com o PIN certo', () {
      final a = Pin.criarHash('1234');
      final b = Pin.criarHash('5678');
      expect(
        Pin.conferir(pin: '1234', hashArmazenado: a.hash, saltArmazenado: b.salt),
        isFalse,
      );
    });
  });

  group('limite de tentativas', () {
    test('as primeiras 4 tentativas erradas não bloqueiam', () {
      final limite = LimiteDeTentativas();
      for (var i = 0; i < 4; i++) {
        limite.registrarErro();
      }
      expect(limite.espera, isNull);
    });

    test('a quinta tentativa errada bloqueia', () {
      final limite = LimiteDeTentativas();
      for (var i = 0; i < 5; i++) {
        limite.registrarErro();
      }
      expect(limite.espera, isNotNull);
    });

    test('o bloqueio cresce a cada erro adicional', () {
      final limite = LimiteDeTentativas();
      for (var i = 0; i < 5; i++) {
        limite.registrarErro();
      }
      final primeiro = limite.espera!;
      limite.registrarErro();
      final segundo = limite.espera!;
      expect(segundo, greaterThan(primeiro));
    });

    test('acertar zera o contador', () {
      final limite = LimiteDeTentativas();
      for (var i = 0; i < 5; i++) {
        limite.registrarErro();
      }
      limite.registrarAcerto();
      expect(limite.espera, isNull);

      // Depois de zerado, precisa de 5 erros de novo para bloquear — não
      // continua de onde parou.
      for (var i = 0; i < 4; i++) {
        limite.registrarErro();
      }
      expect(limite.espera, isNull);
    });
  });
}
