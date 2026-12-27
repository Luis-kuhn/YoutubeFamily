import 'dart:async';

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:safeyoutube/auth/atalho_da_trava.dart';
import 'package:safeyoutube/auth/pin.dart';
import 'package:safeyoutube/auth/trava_no_app.dart';
import 'package:safeyoutube/dados/banco.dart';
import 'package:safeyoutube/main.dart';

import 'apoio_este_aparelho.dart';

import 'package:safeyoutube/telas/seletor_de_perfil.dart';
import 'package:safeyoutube/ui/item_focavel.dart';
import 'package:safeyoutube/ui/camada_da_trava.dart';
import 'package:safeyoutube/ui/modo_tv.dart';

/// A "Trava rápida": segurar o cadeado dos Pais por um segundo trava o app;
/// o mesmo gesto com o app travado pede o PIN e destrava. Vem ligada.
///
/// As cenas de travar e destravar são testadas chamando o gesto direto
/// ([AtalhoDaTrava.acionar]); o segurar de um segundo, no grupo do cadeado.
/// A fixação e a pergunta "Fixar app?" são do Android e foram conferidas no
/// emulador.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const dispositivo = MethodChannel('safeyoutube/dispositivo');
  final chamadas = <String>[];

  // O que o "Android" de mentira responde.
  var disponivel = true;
  var travado = false;

  late Banco banco;

  setUp(() {
    banco = Banco(NativeDatabase.memory());
    chamadas.clear();
    disponivel = true;
    travado = false;
    final mensageiro =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    mensageiro.setMockMethodCallHandler(dispositivo, (chamada) async {
      switch (chamada.method) {
        case 'travaDisponivel':
          return disponivel;
        case 'travadoNoApp':
          return travado;
        case 'voltouDoBloqueio':
          return false;
        case 'protecaoDaTrava':
          return {'temSenhaDeTela': true, 'pedeSenhaParaSoltar': true};
        case 'travarNoApp':
          chamadas.add(chamada.method);
          return true;
        case 'soltarDoApp':
          chamadas.add(chamada.method);
          travado = false;
          return null;
      }
      return null;
    });
    // Cada teste começa com o app na frente.
    TestWidgetsFlutterBinding.instance.handleAppLifecycleStateChanged(
      AppLifecycleState.resumed,
    );
  });

  tearDown(() async {
    AtalhoDaTrava.reiniciar();
    TravaNoApp.reiniciar();
    final mensageiro =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    mensageiro.setMockMethodCallHandler(dispositivo, null);
    ModoTv.ativo.value = false;
    await banco.close();
  });

  /// O gesto aconteceu (o segurar de um segundo é do grupo do cadeado).
  Future<void> fazerOGesto(WidgetTester tester) async {
    unawaited(AtalhoDaTrava.acionar());
    await tester.pump();
  }

  /// O app como no aparelho: a camada do cadeado acima do navegador.
  Future<void> montar(
    WidgetTester tester, {
    bool ligado = true,
    Widget tela = const Scaffold(body: Text('home')),
  }) async {
    tester.view.physicalSize = const Size(1600, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    final navegador = GlobalKey<NavigatorState>();
    AtalhoDaTrava.instalar(banco: banco, navegador: navegador, ligado: ligado);
    await tester.pumpWidget(
      MaterialApp(
        navigatorKey: navegador,
        builder: (context, child) => CamadaDaTrava(child: child!),
        home: SessaoDoApp(banco: banco, familiaId: 'f1', child: tela),
      ),
    );
    await tester.pump(const Duration(milliseconds: 300));
  }

  /// Espera o Android "pensar": cada conferida da fixação é a cada 250 ms.
  Future<void> conferidas(WidgetTester tester, int quantas) async {
    for (var i = 0; i < quantas; i++) {
      await tester.pump(const Duration(milliseconds: 250));
    }
  }

  Future<void> definirPin(WidgetTester tester, String pin) async {
    await tester.runAsync(() async {
      final gerado = await Pin.criarHash(pin);
      await banco.definirPin(hash: gerado.hash, salt: gerado.salt);
    });
  }

  /// Digita no teclado do PIN e deixa a conferência (num isolate à parte)
  /// terminar de verdade.
  Future<void> digitar(WidgetTester tester, String digitos) async {
    for (final d in digitos.split('')) {
      await tester.tap(find.text(d));
      await tester.pump();
    }
    for (var i = 0; i < 6; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 250)),
      );
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  group('no banco', () {
    test('sem nada gravado, o atalho vem ligado', () async {
      expect(await banco.atalhoDaTrava(), isTrue);
    });

    test('gravar outro ajuste do aparelho não o desliga', () async {
      await banco.definirEsconderBarrasDoSistema(false);
      expect(await banco.atalhoDaTrava(), isTrue);
    });

    test('liga e desliga sem mexer na trava nem no resto', () async {
      await banco.definirTravarNoApp(true);
      await banco.definirVolumeMaximo(40);
      await banco.definirAtalhoDaTrava(true);
      expect(await banco.atalhoDaTrava(), isTrue);
      expect(await banco.travarNoApp(), isTrue);
      expect(await banco.volumeMaximo(), 40);

      await banco.definirTravarNoApp(false);
      expect(await banco.atalhoDaTrava(), isTrue);
      await banco.definirAtalhoDaTrava(false);
      expect(await banco.atalhoDaTrava(), isFalse);
    });

    test('quem vem da versão 11 ganha a coluna sem perder o resto', () async {
      await banco.close();
      banco = Banco(
        NativeDatabase.memory(
          setup: (bd) {
            bd.execute(
              'CREATE TABLE "ajustes_do_aparelho" ('
              '"id" TEXT NOT NULL, '
              '"esconder_barras" INTEGER NOT NULL DEFAULT 1 '
              'CHECK ("esconder_barras" IN (0, 1)), '
              '"volume_maximo" INTEGER NULL, '
              '"travar_no_app" INTEGER NOT NULL DEFAULT 0 '
              'CHECK ("travar_no_app" IN (0, 1)), '
              'PRIMARY KEY ("id"))',
            );
            bd.execute(
              "INSERT INTO ajustes_do_aparelho VALUES ('aparelho', 0, 30, 1)",
            );
            bd.execute('PRAGMA user_version = 11');
          },
        ),
      );

      // A coluna chega com o padrão de hoje: ligada.
      expect(await banco.atalhoDaTrava(), isTrue);
      expect(await banco.travarNoApp(), isTrue);
      expect(await banco.volumeMaximo(), 30);
      await banco.definirAtalhoDaTrava(false);
      expect(await banco.atalhoDaTrava(), isFalse);
    });
  });

  group('travar', () {
    /// Até a pergunta do Android abrir: a cena do gesto e o pedido.
    Future<void> ateAPergunta(WidgetTester tester) async {
      await tester.pump(AtalhoDaTrava.duracaoDoGesto);
      await tester.pump(const Duration(milliseconds: 300));
    }

    /// Deixa a espera calada pela resposta acabar, para o teste não
    /// terminar com timer pendente.
    Future<void> terminarAEspera(WidgetTester tester) async {
      await tester.pump(const Duration(seconds: 31));
      await tester.pumpAndSettle();
    }

    testWidgets('desligado, o gesto não faz nada', (tester) async {
      await montar(tester, ligado: false);
      await fazerOGesto(tester);
      await ateAPergunta(tester);
      expect(chamadas, isEmpty);
      expect(find.text('Travando…'), findsNothing);
    });

    testWidgets('mostra o cadeado aberto e então pede para fixar', (
      tester,
    ) async {
      await montar(tester);
      await fazerOGesto(tester);
      await tester.pump(const Duration(milliseconds: 300));

      // Primeiro o adulto vê que o gesto pegou...
      expect(find.text('Travando…'), findsWidgets);
      expect(find.text('Confirme na pergunta do Android'), findsOneWidget);
      expect(chamadas, isEmpty);

      // ...depois vem a pergunta do Android, e a cena sai da frente dela.
      await ateAPergunta(tester);
      expect(chamadas, ['travarNoApp']);
      expect(find.text('Travando…'), findsNothing);
      // Ainda não fixou: nada gravado.
      expect(await tester.runAsync(banco.travarNoApp), isFalse);
      await terminarAEspera(tester);
    });

    testWidgets('o adulto confirma: o cadeado volta, fecha e liga a trava', (
      tester,
    ) async {
      await montar(tester);
      await fazerOGesto(tester);
      await ateAPergunta(tester);

      // O "Entendi" na caixa do Android, segundos depois.
      await conferidas(tester, 8);
      travado = true;
      await conferidas(tester, 2);

      expect(find.text('Travado no Burrow!'), findsWidgets);
      expect(await tester.runAsync(banco.travarNoApp), isTrue);
      expect(TravaNoApp.ligada, isTrue);

      // A cena vai embora sozinha.
      await tester.pump(AtalhoDaTrava.duracaoDoFecho);
      await tester.pumpAndSettle();
      expect(find.text('Travado no Burrow!'), findsNothing);
      expect(AtalhoDaTrava.cena.value, isNull);
    });

    testWidgets('o adulto diz não: nada fica na tela e nada é gravado', (
      tester,
    ) async {
      await montar(tester);
      await fazerOGesto(tester);
      await ateAPergunta(tester);
      await terminarAEspera(tester);

      expect(find.text('Travando…'), findsNothing);
      expect(find.text('Travado no Burrow!'), findsNothing);
      expect(await tester.runAsync(banco.travarNoApp), isFalse);
      expect(TravaNoApp.ligada, isFalse);
    });

    testWidgets('repetir o gesto depois de um não pergunta de novo', (
      tester,
    ) async {
      await montar(tester);
      await fazerOGesto(tester);
      await ateAPergunta(tester);
      await conferidas(tester, 4);

      await fazerOGesto(tester);
      await ateAPergunta(tester);
      expect(chamadas, ['travarNoApp', 'travarNoApp']);

      // Uma fixação, uma cena só: a espera do primeiro pedido acabou.
      travado = true;
      await conferidas(tester, 2);
      expect(find.text('Travado no Burrow!'), findsWidgets);
      await tester.pump(AtalhoDaTrava.duracaoDoFecho);
      await tester.pumpAndSettle();
      expect(AtalhoDaTrava.cena.value, isNull);
    });

    testWidgets('a cena não deixa tocar no app por baixo', (tester) async {
      var tocou = false;
      await montar(
        tester,
        tela: Scaffold(
          body: Center(
            child: TextButton(
              onPressed: () => tocou = true,
              child: const Text('botão da criança'),
            ),
          ),
        ),
      );
      await fazerOGesto(tester);
      await tester.pump(const Duration(milliseconds: 300));

      await tester.tap(find.text('botão da criança'), warnIfMissed: false);
      expect(tocou, isFalse);
      await ateAPergunta(tester);
      await terminarAEspera(tester);
    });

    testWidgets('na TV, ou sem fixação, o gesto não faz nada', (tester) async {
      disponivel = false;
      await montar(tester);
      await fazerOGesto(tester);
      await ateAPergunta(tester);
      expect(chamadas, isEmpty);
      expect(find.text('Travando…'), findsNothing);
    });
  });

  group('destravar', () {
    setUp(() => travado = true);

    Future<void> comATravaLigada(WidgetTester tester) async {
      await definirPin(tester, '1234');
      await tester.runAsync(() => banco.definirTravarNoApp(true));
      TravaNoApp.carregar(ligada: true);
    }

    testWidgets('o PIN certo abre o cadeado e solta no fim da cena', (
      tester,
    ) async {
      await comATravaLigada(tester);
      await montar(tester);
      await fazerOGesto(tester);
      await tester.pumpAndSettle();
      expect(find.text('PIN para destravar'), findsOneWidget);

      await digitar(tester, '1234');
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.text('Destravado!'), findsWidgets);
      // Solta só no fim: com a senha para soltar ligada, o Android tranca o
      // aparelho na hora, e a cena ficaria escondida atrás do bloqueio.
      expect(chamadas, isEmpty);

      await tester.pump(AtalhoDaTrava.duracaoDaAbertura);
      await tester.pumpAndSettle();
      expect(chamadas, ['soltarDoApp']);
      expect(find.text('Destravado!'), findsNothing);
      expect(await tester.runAsync(banco.travarNoApp), isFalse);
      expect(TravaNoApp.ligada, isFalse);
    });

    testWidgets('o PIN errado não destrava', (tester) async {
      await comATravaLigada(tester);
      await montar(tester);
      await fazerOGesto(tester);
      await tester.pumpAndSettle();

      await digitar(tester, '9999');
      expect(find.text('PIN incorreto.'), findsOneWidget);
      expect(chamadas, isEmpty);
      expect(await tester.runAsync(banco.travarNoApp), isTrue);
    });

    testWidgets('com o teclado aberto, outro gesto não abre outro', (
      tester,
    ) async {
      await comATravaLigada(tester);
      await montar(tester);
      await fazerOGesto(tester);
      await tester.pumpAndSettle();
      await fazerOGesto(tester);
      await tester.pumpAndSettle();
      expect(find.text('PIN para destravar'), findsOneWidget);
    });
  });

  group('o cadeado dos Pais', () {
    /// Monta o seletor e espera o Android dizer que a trava existe: antes
    /// disso o cadeado não tem anel e segurar é tocar.
    Future<void> montarOSeletor(
      WidgetTester tester, {
      required bool ligado,
    }) async {
      await montar(tester, ligado: ligado, tela: const SeletorDePerfil());
      await tester.pump();
      await tester.pump();
      final cadeado = tester.widget<ItemFocavel>(
        find.byWidgetPredicate(
          (w) => w is ItemFocavel && w.debugRotulo == 'avatar-pais',
        ),
      );
      expect(cadeado.aoSegurar != null, ligado);
    }

    Future<void> ateOFim(WidgetTester tester) async {
      await tester.pump(const Duration(seconds: 32));
      await tester.pumpAndSettle();
    }

    /// Põe o dedo no cadeado, espera [quanto] e solta.
    Future<void> segurar(WidgetTester tester, Duration quanto) async {
      final dedo = await tester.startGesture(
        tester.getCenter(find.text('Pais')),
      );
      // O primeiro quadro só dá a largada no anel.
      await tester.pump();
      await tester.pump(quanto);
      await dedo.up();
      await tester.pump();
    }

    testWidgets('um segundo no cadeado trava, com o atalho ligado', (
      tester,
    ) async {
      await montarOSeletor(tester, ligado: true);
      await segurar(tester, const Duration(milliseconds: 1050));
      expect(find.text('Travando…'), findsWidgets);

      await tester.pump(AtalhoDaTrava.duracaoDoGesto);
      expect(chamadas, ['travarNoApp']);
      await ateOFim(tester);
    });

    testWidgets('soltar antes do segundo não trava nem abre a porta', (
      tester,
    ) async {
      await montarOSeletor(tester, ligado: true);
      await segurar(tester, const Duration(milliseconds: 700));
      await tester.pumpAndSettle();
      expect(chamadas, isEmpty);
      expect(find.text('Travando…'), findsNothing);
      // A porta dos pais é do toque rápido.
      expect(find.byType(SeletorDePerfil), findsOneWidget);
      expect(find.text('Pais'), findsOneWidget);
    });

    testWidgets('com o atalho desligado, segurar não trava', (tester) async {
      await montarOSeletor(tester, ligado: false);
      await segurar(tester, const Duration(milliseconds: 1200));
      await tester.pumpAndSettle();
      expect(chamadas, isEmpty);
      expect(find.text('Travando…'), findsNothing);
    });

    testWidgets('ligar nos ajustes vale na hora no seletor', (tester) async {
      await montarOSeletor(tester, ligado: false);
      AtalhoDaTrava.definir(ligado: true);
      await tester.pump();
      await segurar(tester, const Duration(milliseconds: 1050));
      await tester.pump(AtalhoDaTrava.duracaoDoGesto);
      expect(chamadas, ['travarNoApp']);
      await ateOFim(tester);
    });
  });

  group('nos ajustes', () {
    Future<void> montarOsAjustes(WidgetTester tester) async {
      tester.view.physicalSize = const Size(1600, 1400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(MaterialApp(home: telaEsteAparelho(banco)));
      await tester.pumpAndSettle();
    }

    testWidgets('vem ligada; o pai desliga e liga de novo', (tester) async {
      await montarOsAjustes(tester);
      await tester.scrollUntilVisible(find.text('Trava rápida'), 200);
      await tester.ensureVisible(find.text('Desligar o atalho'));
      await tester.pumpAndSettle();
      expect(find.textContaining('por 1 segundo'), findsOneWidget);

      await tester.tap(find.text('Desligar o atalho'));
      await tester.pumpAndSettle();
      expect(await tester.runAsync(banco.atalhoDaTrava), isFalse);
      expect(AtalhoDaTrava.ligado.value, isFalse);
      expect(find.text('Ligar o atalho'), findsOneWidget);

      await tester.tap(find.text('Ligar o atalho'));
      await tester.pumpAndSettle();
      expect(await tester.runAsync(banco.atalhoDaTrava), isTrue);
      expect(AtalhoDaTrava.ligado.value, isTrue);
    });

    testWidgets('sem fixação no aparelho, o cartão nem aparece', (
      tester,
    ) async {
      disponivel = false;
      await montarOsAjustes(tester);
      expect(find.text('Trava rápida'), findsNothing);
    });
  });
}
