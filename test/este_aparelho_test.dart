import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:safeyoutube/auth/trava_no_app.dart';
import 'package:safeyoutube/dados/banco.dart';
import 'package:safeyoutube/auth/atalho_da_trava.dart';
import 'package:safeyoutube/player/limite_de_volume.dart';
import 'package:safeyoutube/telas/area_de_pais.dart';
import 'package:safeyoutube/telas/tutorial_dos_pais.dart';
import 'package:safeyoutube/ui/modo_tv.dart';

import 'apoio_este_aparelho.dart';

/// A aba "Este aparelho" (era a tela "À prova de criança"): o Burrow como
/// tela inicial em destaque, a barra do Android, a trava, a trava rápida e o
/// volume. Os canais nativos são de mentira: o que o Android responde é o
/// que cada teste escolhe.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const canalDoAparelho = MethodChannel('safeyoutube/dispositivo');
  const canalDaTelaInicial = MethodChannel('safeyoutube/tela_inicial');
  const canalDaVolta = MethodChannel('safeyoutube/volta');
  const canalDosApps = MethodChannel('safeyoutube/apps');

  var comCanais = true;
  var telaInicial = 'desligada';
  var travado = false;
  var podeVigiar = true;
  final portasAbertas = <Object?>[];

  late Banco banco;
  final agora = DateTime.utc(2026, 12, 17, 12);

  setUp(() async {
    banco = Banco(NativeDatabase.memory());
    await banco
        .into(banco.familias)
        .insert(
          FamiliasCompanion.insert(id: 'f1', nome: 'Casa', criadaEm: agora),
        );
    comCanais = true;
    telaInicial = 'desligada';
    travado = false;
    final mensageiro =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    mensageiro.setMockMethodCallHandler(canalDoAparelho, (chamada) async {
      if (!comCanais) return null;
      switch (chamada.method) {
        case 'volumeLimitavel':
        case 'travaDisponivel':
          return true;
        case 'travadoNoApp':
          return travado;
        case 'protecaoDaTrava':
          return {'temSenhaDeTela': true, 'pedeSenhaParaSoltar': true};
      }
      return null;
    });
    mensageiro.setMockMethodCallHandler(canalDaTelaInicial, (chamada) async {
      if (!comCanais) return null;
      return chamada.method == 'situacao' ? telaInicial : null;
    });
    podeVigiar = true;
    portasAbertas.clear();
    mensageiro.setMockMethodCallHandler(canalDaVolta, (chamada) async {
      return chamada.method == 'podeVigiar' ? podeVigiar : null;
    });
    mensageiro.setMockMethodCallHandler(canalDosApps, (chamada) async {
      if (chamada.method != 'abrirComoPai') return null;
      portasAbertas.add((chamada.arguments as Map)['porta']);
      return true;
    });
  });

  tearDown(() async {
    await LimiteDeVolume.definir(null);
    TravaNoApp.reiniciar();
    final mensageiro =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    mensageiro.setMockMethodCallHandler(canalDoAparelho, null);
    mensageiro.setMockMethodCallHandler(canalDaTelaInicial, null);
    mensageiro.setMockMethodCallHandler(canalDaVolta, null);
    mensageiro.setMockMethodCallHandler(canalDosApps, null);
    ModoTv.ativo.value = false;
    AtalhoDaTrava.reiniciar();
    await banco.close();
  });

  Future<void> montar(
    WidgetTester tester,
    Widget tela, {
    Size tamanho = const Size(1600, 900),
  }) async {
    tester.view.physicalSize = tamanho;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MaterialApp(home: tela));
    await tester.pumpAndSettle();
  }

  Widget aba() => telaEsteAparelho(banco);

  /// A lista só monta o que está perto da vista: rola até achar.
  Future<void> achar(WidgetTester tester, Finder alvo) async {
    await tester.scrollUntilVisible(alvo, 200);
    // Inteiro na tela: só "visível" pode deixar o meio, onde o toque cai,
    // fora da vista.
    await tester.ensureVisible(alvo);
    await tester.pumpAndSettle();
    expect(alvo, findsOneWidget);
  }

  group('a aba', () {
    testWidgets('abre no destaque da tela inicial e traz os outros cartões', (
      tester,
    ) async {
      await LimiteDeVolume.definir(60);
      await montar(tester, aba());

      expect(find.text('Transforme este aparelho num Burrow'), findsOneWidget);
      expect(find.text('Usar como tela inicial'), findsOneWidget);
      expect(find.text('Só abrem os apps que você liberar'), findsOneWidget);
      await achar(tester, find.text('Barra do Android'));
      await achar(tester, find.text('Sem sair do Burrow'));
      await achar(tester, find.text('Trava rápida'));
      await achar(tester, find.text('Ouvidos protegidos'));

      // A trava rápida vem ligada; a tela inicial e a trava, não.
      expect(find.text('Desligar o atalho'), findsOneWidget);
      expect(find.text('Até 60%'), findsNWidgets(2));
      expect(
        find.byWidgetPredicate(
          (w) =>
              w is Semantics && w.properties.label == 'Limite do volume: 60%',
        ),
        findsOneWidget,
      );
    });

    testWidgets('sem limite, tocar em limitar liga o selo', (tester) async {
      await montar(tester, aba());
      await achar(tester, find.text('Limitar o volume'));
      expect(find.text('Sem limite'), findsOneWidget);

      await tester.tap(find.text('Limitar o volume'));
      await tester.pumpAndSettle();
      expect(find.text('Até ${LimiteDeVolume.inicial}%'), findsNWidgets(2));
    });

    testWidgets('com tela inicial e trava ligadas os cartões acompanham', (
      tester,
    ) async {
      telaInicial = 'ligada';
      travado = true;
      TravaNoApp.carregar(ligada: true);
      await montar(tester, aba());

      expect(find.text('Este aparelho é um Burrow'), findsOneWidget);
      expect(find.text('Parar de usar'), findsOneWidget);
      await achar(tester, find.text('Sem sair do Burrow'));
      expect(find.text('Travado agora'), findsWidgets);
    });

    testWidgets(
      'com a tela inicial ligada, diz que os outros apps são barrados',
      (tester) async {
        telaInicial = 'ligada';
        await montar(tester, aba());

        expect(find.text('Este aparelho é um Burrow'), findsOneWidget);
        expect(
          find.textContaining('Os apps que você não liberou ficam barrados'),
          findsOneWidget,
        );
        expect(find.text('Permitir'), findsNothing);
      },
    );

    testWidgets(
      'sem o Acesso ao uso, o cartão pede e abre a lista do Android',
      (tester) async {
        telaInicial = 'ligada';
        podeVigiar = false;
        await montar(tester, aba());

        expect(find.text('Falta permitir'), findsOneWidget);
        expect(
          find.textContaining('Falta um passo para barrar'),
          findsOneWidget,
        );

        await tester.tap(find.text('Permitir'));
        await tester.pumpAndSettle();
        expect(portasAbertas, ['acessoAoUso']);

        // O pai ligou nos ajustes do Android e voltou.
        podeVigiar = true;
        tester.binding.handleAppLifecycleStateChanged(
          AppLifecycleState.inactive,
        );
        tester.binding.handleAppLifecycleStateChanged(
          AppLifecycleState.resumed,
        );
        await tester.pumpAndSettle();
        expect(find.text('Falta permitir'), findsNothing);
        expect(find.text('Este aparelho é um Burrow'), findsOneWidget);
      },
    );

    testWidgets('tocar numa barra do medidor muda o limite', (tester) async {
      await LimiteDeVolume.definir(50);
      await montar(tester, aba());
      await achar(tester, find.byKey(const ValueKey('barra-do-volume-80')));

      await tester.tap(find.byKey(const ValueKey('barra-do-volume-80')));
      await tester.pumpAndSettle();
      expect(LimiteDeVolume.percentual, 80);
      expect(await tester.runAsync(banco.volumeMaximo), 80);
      expect(find.text('Até 80%'), findsNWidgets(2));

      await tester.tap(find.byKey(const ValueKey('barra-do-volume-10')));
      await tester.pumpAndSettle();
      expect(LimiteDeVolume.percentual, 10);
    });

    testWidgets('no celular deitado nada estoura', (tester) async {
      await LimiteDeVolume.definir(60);
      telaInicial = 'ligada';
      TravaNoApp.carregar(ligada: true);
      await montar(tester, aba(), tamanho: const Size(800, 360));
      expect(tester.takeException(), isNull);

      // Desligado e com a trava solta: textos e botões de outro tamanho.
      await tester.tap(find.text('Parar de usar'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });
  });

  group('na área de pais', () {
    Widget areaDePais({AbaDosPais? aba}) => AreaDePais(
      banco: banco,
      familiaId: 'f1',
      superficieDoPreVoo: const SizedBox.shrink(),
      abaInicial: aba ?? AbaDosPais.controle,
    );

    testWidgets('abre em Controle, com os tablets da família', (tester) async {
      await montar(
        tester,
        AreaDePais(
          banco: banco,
          familiaId: 'f1',
          superficieDoPreVoo: const SizedBox.shrink(),
        ),
      );
      expect(
        find.text('Os tablets da família, daqui do celular'),
        findsOneWidget,
      );
      // Sem o controle por perto (num teste ele não nasce).
      expect(find.text('Nada para controlar neste aparelho.'), findsOneWidget);
    });

    testWidgets('a aba Este aparelho chega pelo toque e diz o que falta', (
      tester,
    ) async {
      await montar(tester, areaDePais());
      expect(find.text('Transforme este aparelho num Burrow'), findsNothing);

      await tester.tap(find.text('Este aparelho'));
      await tester.pumpAndSettle();
      expect(find.text('Transforme este aparelho num Burrow'), findsOneWidget);
      expect(
        find.text('Para o aparelho que fica com a criança'),
        findsOneWidget,
        reason: 'o cabeçalho diz o que já está ligado neste aparelho',
      );
    });

    testWidgets('ligar algo na aba muda o cabeçalho na hora', (tester) async {
      await montar(tester, areaDePais(aba: AbaDosPais.esteAparelho));
      await achar(tester, find.text('Limitar o volume'));
      await tester.tap(find.text('Limitar o volume'));
      await tester.pumpAndSettle();
      expect(find.text('1 de 3 proteções ligadas'), findsOneWidget);
    });

    testWidgets('sem canal nativo, só sobra a barra do Android', (
      tester,
    ) async {
      comCanais = false;
      await montar(tester, areaDePais(aba: AbaDosPais.esteAparelho));
      expect(find.text('Transforme este aparelho num Burrow'), findsNothing);
      expect(find.text('Barra do Android'), findsOneWidget);
    });

    testWidgets('na TV a aba não existe', (tester) async {
      ModoTv.ativo.value = true;
      await montar(tester, areaDePais());
      expect(find.text('Este aparelho'), findsNothing);
      expect(find.text('Controle'), findsOneWidget);
    });

    testWidgets('no celular deitado nenhuma aba estoura', (tester) async {
      telaInicial = 'ligada';
      for (final aba in AbaDosPais.values) {
        await montar(
          tester,
          areaDePais(aba: aba),
          tamanho: const Size(800, 360),
        );
        expect(tester.takeException(), isNull, reason: aba.rotulo);
      }
    });
  });

  group('no tutorial', () {
    testWidgets('o último passo fala da tela e não estoura no celular', (
      tester,
    ) async {
      await montar(
        tester,
        const TutorialDosPais(primeiraVez: false),
        tamanho: const Size(800, 360),
      );
      expect(find.text('Deixe o aparelho à prova de criança'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('na TV o passo não aparece', (tester) async {
      ModoTv.ativo.value = true;
      await montar(tester, const TutorialDosPais(primeiraVez: false));
      expect(find.text('Deixe o aparelho à prova de criança'), findsNothing);
    });
  });
}
