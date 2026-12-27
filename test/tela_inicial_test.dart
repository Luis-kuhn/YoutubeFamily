import 'dart:async';

import 'package:drift/native.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:safeyoutube/auth/tela_inicial.dart';
import 'package:safeyoutube/dados/banco.dart';
import 'package:safeyoutube/main.dart';
import 'package:safeyoutube/telas/home_crianca.dart';
import 'package:safeyoutube/telas/seletor_de_perfil.dart';
import 'package:safeyoutube/ui/modo_tv.dart';

import 'apoio_este_aparelho.dart';

/// O Burrow como tela inicial do aparelho: o botão de início, a situação como
/// o Android a conta, e o cartão dos ajustes.
///
/// A troca de tela inicial em si (o apelido no manifesto, a caixa do Android,
/// o Voltar que não fecha) é do Android e não roda aqui — foi conferida no
/// emulador.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const canal = MethodChannel('safeyoutube/tela_inicial');
  final chamadas = <String>[];

  // O que o "Android" de mentira responde.
  var situacao = 'desligada';
  var respostaAoLigar = 'recusada';

  late Banco banco;
  final agora = DateTime.utc(2026, 12, 13, 12);

  setUp(() async {
    banco = Banco(NativeDatabase.memory());
    await banco
        .into(banco.familias)
        .insert(
          FamiliasCompanion.insert(id: 'f1', nome: 'Casa', criadaEm: agora),
        );
    await banco
        .into(banco.perfisDeCrianca)
        .insert(
          PerfisDeCriancaCompanion.insert(
            id: 'p1',
            familiaId: 'f1',
            nome: 'Ana',
          ),
        );
    chamadas.clear();
    situacao = 'desligada';
    respostaAoLigar = 'recusada';
    TelaInicial.ouvirOBotaoDeInicio();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(canal, (chamada) async {
          chamadas.add(chamada.method);
          switch (chamada.method) {
            case 'situacao':
              return situacao;
            case 'ligar':
              return respostaAoLigar;
            case 'desligar':
              situacao = 'desligada';
              return null;
          }
          return null;
        });
  });

  tearDown(() async {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(canal, null);
    ModoTv.ativo.value = false;
    await banco.close();
  });

  /// O Android entregando o botão de início ao Dart.
  Future<void> apertarInicio(WidgetTester tester) async {
    await tester.binding.defaultBinaryMessenger.handlePlatformMessage(
      'safeyoutube/tela_inicial',
      const StandardMethodCodec().encodeMethodCall(
        const MethodCall('botaoHome'),
      ),
      (_) {},
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));
  }

  group('situação', () {
    test('ligada e desligada, como o Android diz', () async {
      expect(await TelaInicial.situacao(), SituacaoDaTelaInicial.desligada);
      situacao = 'ligada';
      expect(await TelaInicial.situacao(), SituacaoDaTelaInicial.ligada);
    });

    test('a TV fica de fora', () async {
      situacao = 'indisponivel';
      expect(await TelaInicial.situacao(), SituacaoDaTelaInicial.indisponivel);
    });

    test('fora do Android não há tela inicial, nem chamada ao canal', () async {
      debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
      try {
        expect(
          await TelaInicial.situacao(),
          SituacaoDaTelaInicial.indisponivel,
        );
        expect(await TelaInicial.ligar(), PedidoDaTelaInicial.indisponivel);
        await TelaInicial.desligar();
        expect(chamadas, isEmpty);
      } finally {
        debugDefaultTargetPlatformOverride = null;
      }
    });
  });

  group('o botão de início', () {
    Future<void> montarApp(WidgetTester tester) async {
      tester.view.physicalSize = const Size(1600, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        MaterialApp(
          navigatorKey: TelaInicial.navegador,
          home: SessaoDoApp(
            banco: banco,
            familiaId: 'f1',
            child: const SeletorDePerfil(),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 300));
    }

    Future<void> entrarNaAna(WidgetTester tester) async {
      await tester.tap(find.text('Ana'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 600));
      expect(find.byType(HomeCrianca), findsOneWidget);
    }

    /// Uma tela qualquer por cima — o vídeo, o teclado do PIN, a área de
    /// pais. Para o botão de início só importa que não é a home.
    Future<void> abrirPorCima(WidgetTester tester, String nome) async {
      unawaited(
        TelaInicial.navegador.currentState!.push(
          MaterialPageRoute<void>(builder: (_) => Scaffold(body: Text(nome))),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 600));
      expect(find.text(nome), findsOneWidget);
    }

    testWidgets('do meio do vídeo, volta para a home do perfil', (
      tester,
    ) async {
      await montarApp(tester);
      await entrarNaAna(tester);
      await abrirPorCima(tester, 'vídeo');
      await abrirPorCima(tester, 'teclado do PIN');

      await apertarInicio(tester);

      expect(find.text('vídeo'), findsNothing);
      expect(find.text('teclado do PIN'), findsNothing);
      // A home da Ana, e não a escolha de perfil: a criança não perde o
      // perfil por apertar o botão.
      expect(find.byType(HomeCrianca), findsOneWidget);
    });

    testWidgets('fecha a área de pais aberta na escolha de perfil', (
      tester,
    ) async {
      await montarApp(tester);
      await abrirPorCima(tester, 'área de pais');

      await apertarInicio(tester);

      expect(find.text('área de pais'), findsNothing);
      expect(find.byType(SeletorDePerfil), findsOneWidget);
      expect(find.byType(HomeCrianca), findsNothing);
    });

    testWidgets('já na home, fica nela', (tester) async {
      await montarApp(tester);
      await entrarNaAna(tester);

      await apertarInicio(tester);

      expect(find.byType(HomeCrianca), findsOneWidget);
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
      await tester.ensureVisible(find.text(texto));
      await tester.tap(find.text(texto));
      await tester.pumpAndSettle();
    }

    testWidgets('desligada, o pai pede ao Android', (tester) async {
      respostaAoLigar = 'ligada';
      await montar(tester);
      expect(find.text('Transforme este aparelho num Burrow'), findsOneWidget);

      await tocar(tester, 'Usar como tela inicial');

      expect(chamadas, contains('ligar'));
    });

    testWidgets('se o pai diz não ao Android, o cartão explica', (
      tester,
    ) async {
      await montar(tester);

      await tocar(tester, 'Usar como tela inicial');

      expect(
        find.textContaining('A tela inicial continua a de antes'),
        findsOneWidget,
      );
      expect(find.text('Usar como tela inicial'), findsOneWidget);
    });

    testWidgets('com o app travado na tela, pede para soltar a trava antes', (
      tester,
    ) async {
      respostaAoLigar = 'travado';
      await montar(tester);

      await tocar(tester, 'Usar como tela inicial');

      expect(find.textContaining('Desligue a trava antes'), findsOneWidget);
    });

    testWidgets('na volta da lista do Android, o cartão vê que virou', (
      tester,
    ) async {
      // Antes do Android 10: o pai escolhe o Burrow nos ajustes do Android.
      respostaAoLigar = 'ajustes';
      await montar(tester);
      await tocar(tester, 'Usar como tela inicial');
      expect(find.textContaining('Escolha o Burrow'), findsOneWidget);

      situacao = 'ligada';
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pumpAndSettle();

      expect(find.text('Parar de usar'), findsOneWidget);
    });

    testWidgets('ligada, parar de usar devolve a tela inicial de antes', (
      tester,
    ) async {
      situacao = 'ligada';
      await montar(tester);
      expect(find.text('Este aparelho é um Burrow'), findsOneWidget);

      await tocar(tester, 'Parar de usar');

      expect(chamadas, contains('desligar'));
      expect(find.text('Usar como tela inicial'), findsOneWidget);
      expect(
        find.text('O aparelho voltou para a tela inicial de antes.'),
        findsOneWidget,
      );
    });

    testWidgets('a TV não mostra o cartão', (tester) async {
      situacao = 'indisponivel';
      await montar(tester);
      expect(find.text('Só o Burrow na tela'), findsNothing);
    });
  });
}
