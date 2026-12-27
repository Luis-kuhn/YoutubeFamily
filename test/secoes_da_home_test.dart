import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:safeyoutube/apps/apps_da_crianca.dart';
import 'package:safeyoutube/auth/tela_inicial.dart';
import 'package:safeyoutube/dados/banco.dart';
import 'package:safeyoutube/dados/unir_repetidos.dart';
import 'package:safeyoutube/main.dart';
import 'package:safeyoutube/telas/home_crianca.dart';
import 'package:safeyoutube/ui/modo_tv.dart';

/// As seções da home da criança — Vídeos, Jogos e Fotos — com apps
/// inventados. A lista real de apps liberados (e abri-los no Android) não
/// roda aqui.
class _AppsDeMentira extends FonteDeApps {
  _AppsDeMentira(this.apps);

  final List<AppDaCrianca> apps;
  final abertos = <String>[];

  @override
  Future<List<AppDaCrianca>> liberados(String perfilId) async => apps;

  @override
  Future<void> abrir(AppDaCrianca app) async => abertos.add(app.pacote);
}

/// Cada perfil com os seus apps, como o Android devolve.
class _AppsPorPerfil extends FonteDeApps {
  _AppsPorPerfil(this.porPerfil);

  final Map<String, List<AppDaCrianca>> porPerfil;

  @override
  Future<List<AppDaCrianca>> liberados(String perfilId) async =>
      porPerfil[perfilId] ?? const [];

  @override
  Future<void> abrir(AppDaCrianca app) async {}
}

const _minecraft = AppDaCrianca(
  pacote: 'com.exemplo.minecraft',
  nome: 'Minecraft',
  tipo: TipoDeApp.jogo,
);
const _pintar = AppDaCrianca(
  pacote: 'com.exemplo.pintar',
  nome: 'Pintar e colorir',
  tipo: TipoDeApp.jogo,
);
const _camera = AppDaCrianca(
  pacote: 'com.android.camera',
  nome: 'Câmera',
  tipo: TipoDeApp.camera,
);
const _galeria = AppDaCrianca(
  pacote: 'com.android.gallery',
  nome: 'Galeria',
  tipo: TipoDeApp.galeria,
);

void main() {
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
  });

  tearDown(() async {
    ModoTv.ativo.value = false;
    await banco.close();
  });

  Future<PerfilDeCrianca> ana(WidgetTester tester) async =>
      (await tester.runAsync(
        () => (banco.select(
          banco.perfisDeCrianca,
        )..where((p) => p.id.equals('p1'))).getSingle(),
      ))!;

  /// Monta a home da Ana por cima de uma raiz, como o seletor de perfil faz,
  /// e devolve o que a home entregar ao sair.
  Future<Future<bool?>> montar(
    WidgetTester tester,
    FonteDeApps apps, {
    Size tela = const Size(1600, 900),
  }) async {
    tester.view.physicalSize = tela;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    final perfil = await ana(tester);

    await tester.pumpWidget(
      MaterialApp(
        navigatorKey: TelaInicial.navegador,
        home: SessaoDoApp(
          banco: banco,
          familiaId: 'f1',
          child: const Scaffold(body: Text('escolha de perfil')),
        ),
      ),
    );
    final saida = TelaInicial.navegador.currentState!.push<bool>(
      MaterialPageRoute(
        settings: const RouteSettings(name: HomeCrianca.nomeDaRota),
        builder: (_) => HomeCrianca(banco: banco, perfil: perfil, apps: apps),
      ),
    );
    await assentar(tester);
    return saida;
  }

  testWidgets('sem apps, a home é a de sempre: o logo e nenhuma seção', (
    tester,
  ) async {
    final semantica = tester.ensureSemantics();
    await montar(tester, _AppsDeMentira([]));

    // O logo do Burrow abre a barra, como na arte; o nome da criança fica
    // no chip do perfil, e não num "Oi" solto.
    expect(find.bySemanticsLabel('Burrow'), findsOneWidget);
    expect(find.textContaining('Oi,'), findsNothing);
    semantica.dispose();
    expect(find.text('Vídeos'), findsNothing);
    expect(find.text('Jogos'), findsNothing);
    expect(find.text('Buscar'), findsOneWidget);
  });

  testWidgets(
    'a Ana juntada à outra Ana: a home passa para a que ficou, com os jogos '
    'dela',
    (tester) async {
      // A sincronização trouxe outra "Ana", de id menor, com o Minecraft
      // liberado. A home aberta na que sai não pode ficar sem os jogos.
      await montar(
        tester,
        _AppsPorPerfil({
          'p0': [_minecraft],
        }),
      );
      expect(find.text('Jogos'), findsNothing);

      await tester.runAsync(() async {
        await banco
            .into(banco.perfisDeCrianca)
            .insert(
              PerfisDeCriancaCompanion.insert(
                id: 'p0',
                familiaId: 'f1',
                nome: 'Ana',
              ),
            );
        await UniaoDeRepetidos(banco).unir('f1', agora: agora);
      });
      await assentar(tester);

      expect(find.text('Jogos'), findsOneWidget);
      expect(find.text('escolha de perfil'), findsNothing);
    },
  );

  testWidgets('o perfil apagado em outro aparelho volta à escolha de perfil', (
    tester,
  ) async {
    await montar(tester, _AppsDeMentira([]));
    expect(find.text('escolha de perfil'), findsNothing);

    await tester.runAsync(() => banco.removerPerfil('p1', agora: agora));
    await assentar(tester);

    expect(find.text('escolha de perfil'), findsOneWidget);
  });

  testWidgets('só com jogos: Vídeos e Jogos, sem Fotos', (tester) async {
    await montar(tester, _AppsDeMentira([_minecraft, _pintar]));

    expect(find.text('Vídeos'), findsOneWidget);
    expect(find.text('Jogos'), findsOneWidget);
    expect(find.text('Fotos'), findsNothing);
    // Abre nos vídeos, como sempre.
    expect(find.text('Minecraft'), findsNothing);
  });

  testWidgets('em Jogos, a grade aparece e o "Buscar" sai', (tester) async {
    await montar(tester, _AppsDeMentira([_minecraft, _pintar]));

    await tester.tap(find.text('Jogos'));
    await assentar(tester);

    expect(find.text('Minecraft'), findsOneWidget);
    expect(find.text('Pintar e colorir'), findsOneWidget);
    expect(find.text('Buscar'), findsNothing);
  });

  testWidgets('tocar num jogo abre o app', (tester) async {
    final apps = _AppsDeMentira([_minecraft, _pintar]);
    await montar(tester, apps);
    await tester.tap(find.text('Jogos'));
    await assentar(tester);

    await tester.tap(find.text('Pintar e colorir'));
    await assentar(tester);

    expect(apps.abertos, ['com.exemplo.pintar']);
  });

  testWidgets('câmera e galeria vão para Fotos, e não para Jogos', (
    tester,
  ) async {
    await montar(tester, _AppsDeMentira([_camera, _galeria]));

    expect(find.text('Jogos'), findsNothing);
    await tester.tap(find.text('Fotos'));
    await assentar(tester);

    expect(find.text('Câmera e fotos'), findsOneWidget);
    expect(find.text('Câmera'), findsOneWidget);
    expect(find.text('Galeria'), findsOneWidget);
  });

  testWidgets('com o tempo acabado, o jogo não abre e a criança sai da home', (
    tester,
  ) async {
    final apps = _AppsDeMentira([_minecraft]);
    final saida = await montar(tester, apps);
    await tester.tap(find.text('Jogos'));
    await assentar(tester);

    // Uma faixa de horário que já fechou, seja qual for a hora do teste.
    final hora = DateTime.now().hour;
    await tester.runAsync(
      () => banco.definirRegraDeTempo(
        perfilId: 'p1',
        horaInicio: (hora + 2) % 24,
        horaFim: (hora + 3) % 24,
      ),
    );
    await tester.tap(find.text('Minecraft'));
    await assentar(tester);

    expect(apps.abertos, isEmpty);
    // `true` é o recado ao seletor de perfil para mostrar o bloqueio.
    expect(await saida, isTrue);
  });

  testWidgets('o tempo acabou lá fora: na volta, a criança sai da home', (
    tester,
  ) async {
    final apps = _AppsDeMentira([_minecraft]);
    final saida = await montar(tester, apps);
    await tester.tap(find.text('Jogos'));
    await assentar(tester);
    await tester.tap(find.text('Minecraft'));
    await assentar(tester);
    expect(apps.abertos, ['com.exemplo.minecraft']);

    // O jogo cobre o Burrow, e lá fora a faixa de horário fecha.
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
    await assentar(tester);
    final hora = DateTime.now().hour;
    await tester.runAsync(
      () => banco.definirRegraDeTempo(
        perfilId: 'p1',
        horaInicio: (hora + 2) % 24,
        horaFim: (hora + 3) % 24,
      ),
    );

    // O Burrow volta para a frente (trazido pelo `ForaDoBurrow`).
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await assentar(tester);

    expect(await saida, isTrue);
  });

  testWidgets('com tempo sobrando, a volta de um jogo fica na home', (
    tester,
  ) async {
    await montar(tester, _AppsDeMentira([_minecraft]));
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
    await assentar(tester);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await assentar(tester);

    expect(find.text('escolha de perfil'), findsNothing);
    expect(find.text('Buscar'), findsOneWidget);
  });

  group('o botão de início', () {
    testWidgets('com a criança no Burrow, volta para Vídeos', (tester) async {
      await montar(tester, _AppsDeMentira([_minecraft]));
      await tester.tap(find.text('Jogos'));
      await assentar(tester);
      expect(find.text('Minecraft'), findsOneWidget);

      TelaInicial.voltarParaACrianca(jaNaFrente: true);
      await assentar(tester);

      expect(find.text('Minecraft'), findsNothing);
      expect(find.text('Buscar'), findsOneWidget);
    });

    testWidgets('voltando de um jogo, continua em Jogos', (tester) async {
      await montar(tester, _AppsDeMentira([_minecraft]));
      await tester.tap(find.text('Jogos'));
      await assentar(tester);

      TelaInicial.voltarParaACrianca();
      await assentar(tester);

      expect(find.text('Minecraft'), findsOneWidget);
    });
  });

  testWidgets('no celular, as seções ficam só com o ícone', (tester) async {
    final semantica = tester.ensureSemantics();
    // Celular pequeno: num de 800px os rótulos já cabem ao lado do logo.
    await montar(
      tester,
      _AppsDeMentira([_minecraft, _camera]),
      tela: const Size(640, 320),
    );

    expect(find.text('Jogos'), findsNothing);
    // Continuam com nome para o leitor de tela.
    expect(find.bySemanticsLabel('Jogos'), findsOneWidget);
    expect(find.bySemanticsLabel('Fotos'), findsOneWidget);
    semantica.dispose();
  });

  testWidgets('pelo controle remoto: a seção abre e a seta desce aos jogos', (
    tester,
  ) async {
    ModoTv.ativo.value = true;
    FocusManager.instance.highlightStrategy =
        FocusHighlightStrategy.alwaysTraditional;
    final apps = _AppsDeMentira([_minecraft, _pintar]);
    await montar(tester, apps);

    FocusManager.instance.rootScope.descendants
        .firstWhere((n) => n.debugLabel == 'secao-jogos')
        .requestFocus();
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await assentar(tester);
    expect(find.text('Minecraft'), findsOneWidget);

    // A seta desce para o cartão que está embaixo da pílula — qual deles
    // depende da largura, como em qualquer grade da home.
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await assentar(tester);
    final focado = FocusManager.instance.primaryFocus?.debugLabel ?? '';
    expect(focado, startsWith('app-'));

    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await assentar(tester);
    expect(apps.abertos, [focado.substring('app-'.length)]);
  });
}

/// Os vídeos vêm do banco em memória e os apps de um `Future` — alguns
/// quadros com tempo real no meio para os dois chegarem.
Future<void> assentar(WidgetTester tester) async {
  for (var i = 0; i < 3; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 20)),
    );
    await tester.pump(const Duration(milliseconds: 300));
  }
}
