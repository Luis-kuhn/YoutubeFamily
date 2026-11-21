import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:safeyoutube/auth/pin.dart';
import 'package:safeyoutube/auth/tentativas_da_porta.dart';
import 'package:safeyoutube/dados/banco.dart';
import 'package:safeyoutube/dados/enums.dart';
import 'package:safeyoutube/telas/teclado_de_pin.dart';

/// O PIN é a única trava da área de pais. Se ele aceitar o PIN errado, a
/// criança administra o catálogo; se rejeitar o certo, o pai fica de fora.
void main() {
  group('hash e conferência', () {
    test('o PIN certo confere', () async {
      final r = await Pin.criarHash('1234');
      expect(
        await Pin.conferir(
          pin: '1234',
          hashArmazenado: r.hash,
          saltArmazenado: r.salt,
        ),
        isTrue,
      );
    });

    test('o PIN errado não confere', () async {
      final r = await Pin.criarHash('1234');
      expect(
        await Pin.conferir(
          pin: '9999',
          hashArmazenado: r.hash,
          saltArmazenado: r.salt,
        ),
        isFalse,
      );
    });

    test('PINs diferentes produzem hashes diferentes', () async {
      final a = await Pin.criarHash('1234');
      final b = await Pin.criarHash('4321');
      expect(a.hash, isNot(b.hash));
    });

    test(
      'o mesmo PIN produz hashes diferentes em chamadas diferentes',
      () async {
        // O salt é aleatório a cada chamada — dois pais com o mesmo PIN não
        // podem ter o mesmo hash gravado, senão um vazamento do banco de um
        // revelaria o PIN do outro por comparação direta.
        final a = await Pin.criarHash('1234');
        final b = await Pin.criarHash('1234');
        expect(a.salt, isNot(b.salt));
        expect(a.hash, isNot(b.hash));
      },
    );

    test('salt errado não confere mesmo com o PIN certo', () async {
      final a = await Pin.criarHash('1234');
      final b = await Pin.criarHash('5678');
      expect(
        await Pin.conferir(
          pin: '1234',
          hashArmazenado: a.hash,
          saltArmazenado: b.salt,
        ),
        isFalse,
      );
    });
  });

  test('um hash gravado antes desta versão continua conferindo', () async {
    // Gerado pelo código anterior, que recriava o `Hmac` a cada rodada.
    // Reaproveitar o objeto não pode mudar o resultado: se mudasse, todo
    // pai com PIN definido ficaria trancado fora da área de pais.
    expect(
      await Pin.conferir(
        pin: '1234',
        hashArmazenado: _hashLegado,
        saltArmazenado: _saltLegado,
      ),
      isTrue,
    );
  });

  group('regra do atraso', () {
    test('os primeiros 4 erros não bloqueiam', () {
      for (var erros = 1; erros <= 4; erros++) {
        expect(LimiteDeTentativas.bloqueioDepoisDe(erros), isNull);
      }
    });

    test('o quinto erro bloqueia 5s, e cada erro seguinte dobra', () {
      expect(
        LimiteDeTentativas.bloqueioDepoisDe(5),
        const Duration(seconds: 5),
      );
      expect(
        LimiteDeTentativas.bloqueioDepoisDe(6),
        const Duration(seconds: 10),
      );
      expect(
        LimiteDeTentativas.bloqueioDepoisDe(7),
        const Duration(seconds: 20),
      );
    });

    test('o teto de 5 minutos vale para sempre, por mais que se insista', () {
      // Com a contagem persistida ela cresce sem limite. Sem travar as
      // dobras antes do shift, `5 << 62` estoura para negativo e o teto de
      // 5 minutos vira 5 segundos para quem mais tentou.
      for (final erros in [11, 12, 66, 67, 1000]) {
        expect(
          LimiteDeTentativas.bloqueioDepoisDe(erros),
          const Duration(minutes: 5),
          reason: '$erros erros',
        );
      }
    });
  });

  group('contagem no banco', () {
    late Banco banco;
    final agora = DateTime(2026, 11, 20, 18);

    setUp(() => banco = Banco(NativeDatabase.memory()));
    tearDown(() => banco.close());

    Future<void> errar(int vezes, PortaDoPin porta) async {
      for (var i = 0; i < vezes; i++) {
        await banco.registrarErroNaPorta(porta, agora: agora);
      }
    }

    test(
      '5 erros fecham a porta pelo tempo certo, e ela reabre sozinha',
      () async {
        await errar(4, PortaDoPin.pin);
        expect(await banco.esperaDaPorta(PortaDoPin.pin, agora: agora), isNull);

        await errar(1, PortaDoPin.pin);
        expect(
          await banco.esperaDaPorta(PortaDoPin.pin, agora: agora),
          const Duration(seconds: 5),
        );
        expect(
          await banco.esperaDaPorta(
            PortaDoPin.pin,
            agora: agora.add(const Duration(seconds: 5)),
          ),
          isNull,
        );
      },
    );

    test('a contagem continua depois do bloqueio vencer', () async {
      await errar(5, PortaDoPin.pin);
      // Passado o bloqueio, o próximo erro já fecha de novo, por mais
      // tempo — não volta a ter 4 tentativas livres.
      await banco.registrarErroNaPorta(
        PortaDoPin.pin,
        agora: agora.add(const Duration(minutes: 1)),
      );
      expect(
        await banco.esperaDaPorta(
          PortaDoPin.pin,
          agora: agora.add(const Duration(minutes: 1)),
        ),
        const Duration(seconds: 10),
      );
    });

    test('acertar zera a contagem', () async {
      await errar(5, PortaDoPin.pin);
      await banco.registrarAcertoNaPorta(PortaDoPin.pin);
      expect(await banco.esperaDaPorta(PortaDoPin.pin, agora: agora), isNull);

      // Depois de zerado, precisa de 5 erros de novo para bloquear.
      await errar(4, PortaDoPin.pin);
      expect(await banco.esperaDaPorta(PortaDoPin.pin, agora: agora), isNull);
    });

    test('PIN e desafio contam separado', () async {
      // Quem esqueceu o PIN chega ao desafio depois de errá-lo várias
      // vezes — não pode encontrar o desafio já bloqueado.
      await errar(5, PortaDoPin.pin);
      expect(
        await banco.esperaDaPorta(PortaDoPin.desafio, agora: agora),
        isNull,
      );
    });

    test('definir um PIN novo zera os erros do antigo', () async {
      await errar(5, PortaDoPin.pin);
      await banco.definirPin(hash: 'h', salt: 's');
      expect(await banco.esperaDaPorta(PortaDoPin.pin, agora: agora), isNull);
    });
  });

  group('teclado', () {
    late Banco banco;

    setUp(() => banco = Banco(NativeDatabase.memory()));
    tearDown(() => banco.close());

    Future<void> abrirTeclado(WidgetTester tester, PortaDoPin porta) async {
      tester.view.physicalSize = const Size(1920, 1080);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        MaterialApp(
          // Chave nova a cada abertura: é um teclado NOVO, com `State`
          // novo, exatamente como os três toques no coelho o recriam.
          key: UniqueKey(),
          home: TecladoDePin(
            tentativas: TentativasDaPorta(banco, porta),
            aoConferir: (_) async => false,
          ),
        ),
      );
      await tester.pump();
    }

    Future<void> digitar(WidgetTester tester, String digitos) async {
      for (final d in digitos.split('')) {
        await tester.tap(find.text(d));
        await tester.pump();
      }
      await tester.pump(const Duration(milliseconds: 50));
    }

    testWidgets('fechar e reabrir o teclado não zera o bloqueio', (
      tester,
    ) async {
      await abrirTeclado(tester, PortaDoPin.pin);
      for (var i = 0; i < 5; i++) {
        await digitar(tester, '9999');
      }

      // Sai do teclado e volta: a brecha era exatamente esta.
      await tester.pumpWidget(const SizedBox());
      await abrirTeclado(tester, PortaDoPin.pin);
      await digitar(tester, '1234');

      expect(find.textContaining('Muitas tentativas'), findsOneWidget);
    });

    testWidgets('a mesma brecha fechada no desafio do "Esqueci o PIN"', (
      tester,
    ) async {
      await abrirTeclado(tester, PortaDoPin.desafio);
      for (var i = 0; i < 5; i++) {
        await digitar(tester, '9999');
      }
      await tester.pumpWidget(const SizedBox());
      await abrirTeclado(tester, PortaDoPin.desafio);
      await digitar(tester, '1234');

      expect(find.textContaining('Muitas tentativas'), findsOneWidget);
    });
  });
}

/// Hash do PIN `1234` gerado pela versão anterior de `Pin._derivar`.
const _hashLegado = 'pclBSOwxnCKgQuoI7ZPaZTqQCIIJc0aWGjN9O+hx4oI=';
const _saltLegado = 'sAKhYKm4GTq+5yD+tTJZKw==';
