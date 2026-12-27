import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:safeyoutube/dados/banco.dart';
import 'package:safeyoutube/player/limite_de_volume.dart';
import 'package:safeyoutube/ui/modo_tv.dart';

import 'apoio_este_aparelho.dart';

/// O "Volume máximo" dos ajustes: a escolha gravada no aparelho e a trava
/// ligada só enquanto um vídeo está aberto.
///
/// O que acontece com a tecla de volume fica no Android
/// (`TravaDeVolume.kt`) e não roda aqui — foi conferido no emulador.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const canal = MethodChannel('safeyoutube/dispositivo');
  final chamadas = <MethodCall>[];
  var limitavel = true;

  late Banco banco;

  setUp(() {
    banco = Banco(NativeDatabase.memory());
    chamadas.clear();
    limitavel = true;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(canal, (chamada) async {
          if (chamada.method == 'volumeLimitavel') return limitavel;
          chamadas.add(chamada);
          return null;
        });
  });

  tearDown(() async {
    await LimiteDeVolume.definir(null);
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(canal, null);
    ModoTv.ativo.value = false;
    await banco.close();
  });

  List<String> metodos() => [for (final c in chamadas) c.method];

  group('no banco', () {
    test('sem nada gravado, não há limite', () async {
      expect(await banco.volumeMaximo(), isNull);
    });

    test('grava, muda e tira o limite', () async {
      await banco.definirVolumeMaximo(20);
      expect(await banco.volumeMaximo(), 20);
      await banco.definirVolumeMaximo(50);
      expect(await banco.volumeMaximo(), 50);
      await banco.definirVolumeMaximo(null);
      expect(await banco.volumeMaximo(), isNull);
    });

    test('o volume e a barra do Android não apagam um ao outro', () async {
      await banco.definirEsconderBarrasDoSistema(false);
      await banco.definirVolumeMaximo(30);
      expect(await banco.esconderBarrasDoSistema(), isFalse);

      await banco.definirEsconderBarrasDoSistema(true);
      expect(await banco.volumeMaximo(), 30);
    });

    test('quem vem da versão 8 ganha a coluna sem perder a barra', () async {
      // Fecha o banco do `setUp` e põe este no lugar, para o `tearDown`
      // fechar o certo e o drift não ver dois abertos ao mesmo tempo.
      await banco.close();
      // A tabela como a versão 8 a criava, com a barra já mostrada.
      banco = Banco(
        NativeDatabase.memory(
          setup: (bd) {
            bd.execute(
              'CREATE TABLE "ajustes_do_aparelho" ('
              '"id" TEXT NOT NULL, '
              '"esconder_barras" INTEGER NOT NULL DEFAULT 1 '
              'CHECK ("esconder_barras" IN (0, 1)), '
              'PRIMARY KEY ("id"))',
            );
            bd.execute(
              "INSERT INTO ajustes_do_aparelho VALUES ('aparelho', 0)",
            );
            bd.execute('PRAGMA user_version = 8');
          },
        ),
      );

      expect(await banco.volumeMaximo(), isNull);
      expect(await banco.esconderBarrasDoSistema(), isFalse);
      await banco.definirVolumeMaximo(20);
      expect(await banco.volumeMaximo(), 20);
    });
  });

  group('a trava', () {
    test('sem limite, o vídeo não mexe no volume', () async {
      await LimiteDeVolume.entrarNoVideo();
      await LimiteDeVolume.sairDoVideo();
      expect(chamadas, isEmpty);
    });

    test('com limite, trava ao abrir o vídeo e solta ao sair', () async {
      await LimiteDeVolume.definir(20);
      expect(chamadas, isEmpty, reason: 'fora do vídeo não trava nada');

      await LimiteDeVolume.entrarNoVideo();
      expect(metodos(), ['travarVolume']);
      expect(chamadas.single.arguments, 20);

      await LimiteDeVolume.sairDoVideo();
      expect(metodos(), ['travarVolume', 'soltarVolume']);
    });

    test('um vídeo que abre antes do outro fechar continua travado', () async {
      await LimiteDeVolume.definir(50);
      await LimiteDeVolume.entrarNoVideo();
      await LimiteDeVolume.entrarNoVideo();
      await LimiteDeVolume.sairDoVideo();
      expect(metodos().last, 'travarVolume');

      await LimiteDeVolume.sairDoVideo();
      expect(metodos().last, 'soltarVolume');
    });

    test('mudar o limite com o vídeo aberto vale na hora', () async {
      await LimiteDeVolume.definir(50);
      await LimiteDeVolume.entrarNoVideo();
      await LimiteDeVolume.definir(30);
      expect(chamadas.last.arguments, 30);

      await LimiteDeVolume.definir(null);
      expect(metodos().last, 'soltarVolume');
      await LimiteDeVolume.sairDoVideo();
    });
  });

  group('nos ajustes', () {
    Future<void> montar(WidgetTester tester) async {
      tester.view.physicalSize = const Size(1600, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(MaterialApp(home: telaEsteAparelho(banco)));
      await tester.pumpAndSettle();
    }

    Future<void> tocar(WidgetTester tester, String texto) async {
      await tester.tap(find.text(texto));
      await tester.pumpAndSettle();
    }

    Future<int?> gravado(WidgetTester tester) =>
        tester.runAsync<int?>(banco.volumeMaximo);

    testWidgets('o pai liga, ajusta e tira o limite', (tester) async {
      await montar(tester);
      expect(find.text('Ouvidos protegidos'), findsOneWidget);

      await tocar(tester, 'Limitar o volume');
      // O selo do título e o texto do medidor.
      expect(find.text('Até 50%'), findsNWidgets(2));
      expect(await gravado(tester), 50);

      for (var i = 0; i < 3; i++) {
        await tocar(tester, '−');
      }
      // O selo do título e o texto do medidor.
      expect(find.text('Até 20%'), findsNWidgets(2));
      expect(find.textContaining('param no limite marcado'), findsOneWidget);
      expect(LimiteDeVolume.percentual, 20);
      expect(await gravado(tester), 20);

      await tocar(tester, 'Tirar o limite');
      expect(find.textContaining('Até '), findsNothing);
      expect(LimiteDeVolume.percentual, isNull);
      expect(await gravado(tester), isNull);
    });

    testWidgets('não desce de 10% nem passa de 90%', (tester) async {
      await montar(tester);
      await tocar(tester, 'Limitar o volume');
      for (var i = 0; i < 6; i++) {
        await tocar(tester, '−');
      }
      // O selo do título e o texto do medidor.
      expect(find.text('Até 10%'), findsNWidgets(2));

      for (var i = 0; i < 10; i++) {
        await tocar(tester, '+');
      }
      // O selo do título e o texto do medidor.
      expect(find.text('Até 90%'), findsNWidgets(2));
    });

    testWidgets('aparelho de volume fixo não mostra o cartão', (tester) async {
      limitavel = false;
      await montar(tester);
      expect(find.text('Ouvidos protegidos'), findsNothing);
    });

    testWidgets('na TV o cartão não aparece', (tester) async {
      ModoTv.ativo.value = true;
      await montar(tester);
      expect(find.text('Ouvidos protegidos'), findsNothing);
    });
  });
}
