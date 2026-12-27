import 'package:drift/native.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:safeyoutube/auth/trava_no_app.dart';
import 'package:safeyoutube/dados/banco.dart';
import 'package:safeyoutube/ui/modo_tv.dart';

import 'apoio_este_aparelho.dart';

/// A "Trava no Burrow": a escolha gravada no aparelho, quando o app pede ao
/// Android para fixar a tela, e o cartão dos ajustes.
///
/// A fixação em si (`startLockTask`, a caixa "Fixar app?", o gesto de soltar)
/// é do Android e não roda aqui — foi conferida no emulador.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const canal = MethodChannel('safeyoutube/dispositivo');
  final chamadas = <String>[];

  // O que o "Android" de mentira responde.
  var disponivel = true;
  var travado = false;
  var voltouDoBloqueio = false;
  var temSenhaDeTela = true;
  bool? pedeSenhaParaSoltar = true;

  late Banco banco;

  setUp(() {
    banco = Banco(NativeDatabase.memory());
    chamadas.clear();
    disponivel = true;
    travado = false;
    voltouDoBloqueio = false;
    temSenhaDeTela = true;
    pedeSenhaParaSoltar = true;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(canal, (chamada) async {
          switch (chamada.method) {
            case 'travaDisponivel':
              return disponivel;
            case 'travadoNoApp':
              return travado;
            case 'voltouDoBloqueio':
              return voltouDoBloqueio;
            case 'protecaoDaTrava':
              return {
                'temSenhaDeTela': temSenhaDeTela,
                'pedeSenhaParaSoltar': pedeSenhaParaSoltar,
              };
            case 'travarNoApp':
            case 'soltarDoApp':
              chamadas.add(chamada.method);
              return chamada.method == 'travarNoApp' ? true : null;
          }
          return null;
        });
  });

  tearDown(() async {
    TravaNoApp.reiniciar();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(canal, null);
    ModoTv.ativo.value = false;
    await banco.close();
  });

  group('no banco', () {
    test('sem nada gravado, a trava vem desligada', () async {
      expect(await banco.travarNoApp(), isFalse);
    });

    test('liga e desliga', () async {
      await banco.definirTravarNoApp(true);
      expect(await banco.travarNoApp(), isTrue);
      await banco.definirTravarNoApp(false);
      expect(await banco.travarNoApp(), isFalse);
    });

    test(
      'não apaga a barra do Android nem o volume, nem o contrário',
      () async {
        await banco.definirEsconderBarrasDoSistema(false);
        await banco.definirVolumeMaximo(40);
        await banco.definirTravarNoApp(true);
        expect(await banco.esconderBarrasDoSistema(), isFalse);
        expect(await banco.volumeMaximo(), 40);

        await banco.definirEsconderBarrasDoSistema(true);
        await banco.definirVolumeMaximo(null);
        expect(await banco.travarNoApp(), isTrue);
      },
    );

    test('quem vem da versão 9 ganha a coluna sem perder o resto', () async {
      await banco.close();
      // A tabela como a versão 9 a criava, com a barra mostrada e volume.
      banco = Banco(
        NativeDatabase.memory(
          setup: (bd) {
            bd.execute(
              'CREATE TABLE "ajustes_do_aparelho" ('
              '"id" TEXT NOT NULL, '
              '"esconder_barras" INTEGER NOT NULL DEFAULT 1 '
              'CHECK ("esconder_barras" IN (0, 1)), '
              '"volume_maximo" INTEGER NULL, '
              'PRIMARY KEY ("id"))',
            );
            bd.execute(
              "INSERT INTO ajustes_do_aparelho VALUES ('aparelho', 0, 30)",
            );
            bd.execute('PRAGMA user_version = 9');
          },
        ),
      );

      expect(await banco.travarNoApp(), isFalse);
      expect(await banco.esconderBarrasDoSistema(), isFalse);
      expect(await banco.volumeMaximo(), 30);
      await banco.definirTravarNoApp(true);
      expect(await banco.travarNoApp(), isTrue);
    });
  });

  group('quando o app pede para fixar', () {
    /// Alguém trocou de app (ou a tela apagou) e voltou.
    void irAoFundoEVoltar(WidgetTester tester) {
      for (final estado in [
        AppLifecycleState.inactive,
        AppLifecycleState.hidden,
        AppLifecycleState.paused,
        AppLifecycleState.hidden,
        AppLifecycleState.inactive,
        AppLifecycleState.resumed,
      ]) {
        tester.binding.handleAppLifecycleStateChanged(estado);
      }
    }

    setUp(() {
      // Cada teste começa com o app na frente.
      TestWidgetsFlutterBinding.instance.handleAppLifecycleStateChanged(
        AppLifecycleState.resumed,
      );
    });

    testWidgets('desligada, abrir o app não mexe em nada', (tester) async {
      TravaNoApp.carregar(ligada: false);
      await TravaNoApp.comecar();
      irAoFundoEVoltar(tester);
      await tester.pump();
      expect(chamadas, isEmpty);
    });

    testWidgets('ligada, fixa ao abrir o app', (tester) async {
      TravaNoApp.carregar(ligada: true);
      await TravaNoApp.comecar();
      expect(chamadas, ['travarNoApp']);
    });

    testWidgets('ligada, fixa de novo ao voltar de outro app', (tester) async {
      TravaNoApp.carregar(ligada: true);
      await TravaNoApp.comecar();
      chamadas.clear();

      irAoFundoEVoltar(tester);
      await tester.pump();
      expect(chamadas, ['travarNoApp']);
    });

    testWidgets('não fixa ao voltar do bloqueio de tela', (tester) async {
      // Soltar pela senha de tela tranca o aparelho: ao destrancar, quem
      // soltou não pode dar de cara com o pedido de fixar outra vez.
      TravaNoApp.carregar(ligada: true);
      await TravaNoApp.comecar();
      chamadas.clear();

      voltouDoBloqueio = true;
      irAoFundoEVoltar(tester);
      await tester.pump();
      expect(chamadas, isEmpty);
    });

    testWidgets('a caixa "Fixar app?" do Android não repete a pergunta', (
      tester,
    ) async {
      // A caixa só tira o foco do app. Se o "Não" nela contasse como voltar
      // do fundo, a pergunta reapareceria para sempre.
      TravaNoApp.carregar(ligada: true);
      await TravaNoApp.comecar();
      chamadas.clear();

      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pump();
      expect(chamadas, isEmpty);
    });

    testWidgets('desligar solta e para de fixar ao voltar', (tester) async {
      TravaNoApp.carregar(ligada: true);
      await TravaNoApp.comecar();
      await TravaNoApp.definir(ligada: false);
      expect(chamadas, ['travarNoApp', 'soltarDoApp']);
      chamadas.clear();

      irAoFundoEVoltar(tester);
      await tester.pump();
      expect(chamadas, isEmpty);
    });
  });

  group('situação', () {
    test('TV e aparelhos sem fixação ficam de fora', () async {
      disponivel = false;
      expect(await TravaNoApp.situacao(), SituacaoDaTrava.indisponivel);
    });

    test('solta e travada, como o Android diz', () async {
      expect(await TravaNoApp.situacao(), SituacaoDaTrava.solta);
      travado = true;
      expect(await TravaNoApp.situacao(), SituacaoDaTrava.travada);
    });

    test('fora do Android não há trava, nem chamada ao canal', () async {
      debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
      try {
        expect(await TravaNoApp.situacao(), SituacaoDaTrava.indisponivel);
        expect(await TravaNoApp.protecao(), isNull);
        TravaNoApp.carregar(ligada: true);
        await TravaNoApp.travar();
        expect(chamadas, isEmpty);
      } finally {
        debugDefaultTargetPlatformOverride = null;
      }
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

    Future<bool?> gravado(WidgetTester tester) =>
        tester.runAsync<bool>(banco.travarNoApp);

    testWidgets('o pai liga: grava e pede para fixar na hora', (tester) async {
      await montar(tester);
      expect(find.text('Sem sair do Burrow'), findsOneWidget);

      await tocar(tester, 'Ligar a trava');
      expect(await gravado(tester), isTrue);
      expect(TravaNoApp.ligada, isTrue);
      expect(chamadas, ['travarNoApp']);
      // O pai ainda não confirmou na caixa do Android.
      expect(find.text('Travar agora'), findsOneWidget);
    });

    testWidgets('depois de confirmar no Android, o cartão diz que travou', (
      tester,
    ) async {
      await montar(tester);
      await tocar(tester, 'Ligar a trava');

      // O pai toca em "Entendi" na caixa do sistema, e o app volta a ter
      // o foco.
      travado = true;
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pumpAndSettle();

      expect(find.textContaining('Travado agora'), findsOneWidget);
      expect(find.text('Travar agora'), findsNothing);
    });

    testWidgets('se o Android fixa depois de devolver o foco, o cartão vê', (
      tester,
    ) async {
      // Foi o que aconteceu no emulador: o foco voltou antes de o Android
      // terminar de fixar, e o cartão ficou dizendo "solto".
      await montar(tester);
      await tocar(tester, 'Ligar a trava');
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pumpAndSettle();
      expect(find.text('Travar agora'), findsOneWidget);

      travado = true;
      await tester.pump(const Duration(seconds: 1));
      await tester.pumpAndSettle();
      expect(find.textContaining('Travado agora'), findsOneWidget);
    });

    testWidgets('o pai desliga: grava e solta', (tester) async {
      await tester.runAsync(() => banco.definirTravarNoApp(true));
      TravaNoApp.carregar(ligada: true);
      travado = true;
      await montar(tester);

      await tocar(tester, 'Desligar a trava');
      expect(await gravado(tester), isFalse);
      expect(chamadas, ['soltarDoApp']);
      expect(find.text('Ligar a trava'), findsOneWidget);
    });

    testWidgets('sem senha de tela, avisa que qualquer um solta', (
      tester,
    ) async {
      TravaNoApp.carregar(ligada: true);
      travado = true;
      temSenhaDeTela = false;
      pedeSenhaParaSoltar = false;
      await montar(tester);
      expect(find.textContaining('não tem senha de tela'), findsOneWidget);
    });

    testWidgets('sem pedir senha para soltar, mostra o passo que falta', (
      tester,
    ) async {
      TravaNoApp.carregar(ligada: true);
      travado = true;
      pedeSenhaParaSoltar = false;
      await montar(tester);
      expect(find.textContaining('Falta um passo'), findsOneWidget);
    });

    testWidgets('TV não mostra o cartão', (tester) async {
      disponivel = false;
      await montar(tester);
      expect(find.text('Sem sair do Burrow'), findsNothing);
    });
  });
}
