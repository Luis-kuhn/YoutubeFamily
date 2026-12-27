import 'package:drift/native.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:safeyoutube/apps/apps_da_crianca.dart';
import 'package:safeyoutube/apps/apps_do_aparelho.dart';
import 'package:safeyoutube/auth/tela_inicial.dart';
import 'package:safeyoutube/auth/trava_no_app.dart';
import 'package:safeyoutube/dados/banco.dart';
import 'package:safeyoutube/main.dart';
import 'package:safeyoutube/telas/apps_da_crianca.dart';
import 'package:safeyoutube/telas/area_de_pais.dart';
import 'package:safeyoutube/telas/home_crianca.dart';
import 'package:safeyoutube/telas/seletor_de_perfil.dart';
import 'package:safeyoutube/troca/exportador.dart';

/// Os apps do aparelho que o pai libera por perfil: o banco, o canal com o
/// Android, a tela de escolher e a home que os mostra.
///
/// O Android aqui é de mentira. Listar os apps da gaveta de verdade, os
/// ícones e abrir o app foram conferidos no emulador.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const canal = MethodChannel('safeyoutube/apps');
  final chamadas = <MethodCall>[];
  var disponivel = true;

  /// A gaveta do aparelho de mentira, como o Android a manda.
  final gaveta = <Map<String, Object?>>[
    {'pacote': 'com.exemplo.blocos', 'nome': 'Blocos', 'tipo': 'jogo'},
    {'pacote': 'com.exemplo.camera', 'nome': 'Câmera', 'tipo': 'camera'},
    {'pacote': 'com.exemplo.galeria', 'nome': 'Galeria', 'tipo': 'galeria'},
    {'pacote': 'com.exemplo.piano', 'nome': 'Piano', 'tipo': 'jogo'},
  ];

  late Banco banco;
  final agora = DateTime.utc(2026, 12, 13, 12);

  setUp(() async {
    banco = Banco(NativeDatabase.memory());
    await banco
        .into(banco.familias)
        .insert(
          FamiliasCompanion.insert(id: 'f1', nome: 'Casa', criadaEm: agora),
        );
    for (final (id, nome) in [('p1', 'Ana'), ('p2', 'Bia')]) {
      await banco
          .into(banco.perfisDeCrianca)
          .insert(
            PerfisDeCriancaCompanion.insert(
              id: id,
              familiaId: 'f1',
              nome: nome,
            ),
          );
    }
    chamadas.clear();
    disponivel = true;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(canal, (chamada) async {
          chamadas.add(chamada);
          switch (chamada.method) {
            case 'disponivel':
              return disponivel;
            case 'listar':
              final pacotes = (chamada.arguments as Map?)?['pacotes'] as List?;
              return [
                for (final app in gaveta)
                  if (pacotes == null || pacotes.contains(app['pacote'])) app,
              ];
            case 'abrir':
              return true;
          }
          return null;
        });
  });

  tearDown(() async {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(canal, null);
    TravaNoApp.reiniciar();
    debugDefaultTargetPlatformOverride = null;
    await banco.close();
  });

  Future<void> liberar(String perfilId, String pacote) => banco
      .definirAppLiberado(perfilId: perfilId, pacote: pacote, liberado: true);

  group('no banco', () {
    test('libera, lista e tira, perfil por perfil', () async {
      await liberar('p1', 'com.exemplo.blocos');
      await liberar('p1', 'com.exemplo.piano');
      // Liberar de novo não duplica nem dá erro.
      await liberar('p1', 'com.exemplo.blocos');

      expect(await banco.pacotesLiberados('p1'), {
        'com.exemplo.blocos',
        'com.exemplo.piano',
      });
      expect(await banco.pacotesLiberados('p2'), isEmpty);

      await banco.definirAppLiberado(
        perfilId: 'p1',
        pacote: 'com.exemplo.blocos',
        liberado: false,
      );
      expect(await banco.pacotesLiberados('p1'), {'com.exemplo.piano'});
    });

    test('o perfil removido leva os apps dele', () async {
      await liberar('p1', 'com.exemplo.blocos');
      await liberar('p2', 'com.exemplo.piano');

      await banco.removerPerfil('p1');

      expect(await banco.pacotesLiberados('p1'), isEmpty);
      expect(await banco.pacotesLiberados('p2'), {'com.exemplo.piano'});
    });

    test('não vão na troca de catálogo: são só deste aparelho', () async {
      await liberar('p1', 'com.exemplo.blocos');

      final texto = await Exportador(banco)
          .texto(familiaId: 'f1', agora: agora);

      expect(texto, contains('Ana'));
      expect(texto, isNot(contains('com.exemplo.blocos')));
    });
  });

  group('do Android para a home', () {
    test('sem nada liberado, nem pergunta ao Android', () async {
      expect(await AppsDoAparelho(banco).liberados('p1'), isEmpty);
      expect(chamadas, isEmpty);
    });

    test('pede só os liberados, cada um com o seu tipo', () async {
      await liberar('p1', 'com.exemplo.piano');
      await liberar('p1', 'com.exemplo.camera');

      final apps = await AppsDoAparelho(banco).liberados('p1');

      expect(chamadas.single.method, 'listar');
      expect(
        (chamadas.single.arguments as Map)['pacotes'],
        unorderedEquals(['com.exemplo.piano', 'com.exemplo.camera']),
      );
      expect(
        {for (final a in apps) a.nome: a.tipo},
        {'Câmera': TipoDeApp.camera, 'Piano': TipoDeApp.jogo},
      );
    });

    test('o app desinstalado some sozinho', () async {
      await liberar('p1', 'com.exemplo.piano');
      await liberar('p1', 'com.exemplo.desinstalado');

      final apps = await AppsDoAparelho(banco).liberados('p1');

      expect(apps.map((a) => a.pacote), ['com.exemplo.piano']);
    });

    test('com a trava ligada, nenhum app aparece', () async {
      await liberar('p1', 'com.exemplo.piano');
      TravaNoApp.carregar(ligada: true);

      expect(await AppsDoAparelho(banco).liberados('p1'), isEmpty);
    });

    test('abrir manda o pacote ao Android', () async {
      const piano = AppDaCrianca(
        pacote: 'com.exemplo.piano',
        nome: 'Piano',
        tipo: TipoDeApp.jogo,
      );

      await AppsDoAparelho(banco).abrir(piano);

      expect(chamadas.single.method, 'abrir');
      expect(chamadas.single.arguments, {'pacote': 'com.exemplo.piano'});
    });

    test('fora do Android não há app nenhum', () async {
      debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
      await liberar('p1', 'com.exemplo.piano');

      expect(await AppsDoAparelho.disponivel(), isFalse);
      expect(await AppsDoAparelho.instalados(), isEmpty);
      expect(await AppsDoAparelho(banco).liberados('p1'), isEmpty);
      expect(chamadas, isEmpty);
    });
  });

  group('a tela do pai', () {
    Future<void> montar(WidgetTester tester) async {
      tester.view.physicalSize = const Size(1600, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        MaterialApp(
          home: TelaDeAppsDaCrianca(banco: banco, familiaId: 'f1'),
        ),
      );
      await tester.pumpAndSettle();
    }

    Future<void> tocar(WidgetTester tester, String texto) async {
      await tester.ensureVisible(find.text(texto));
      await tester.tap(find.text(texto));
      await tester.pumpAndSettle();
    }

    testWidgets('mostra a gaveta inteira, tudo escondido', (tester) async {
      await montar(tester);

      for (final nome in ['Blocos', 'Câmera', 'Galeria', 'Piano']) {
        expect(find.text(nome), findsOneWidget);
      }
      expect(find.text('Escondido'), findsNWidgets(4));
    });

    testWidgets('tocar libera para o perfil, e tocar de novo tira', (
      tester,
    ) async {
      await montar(tester);

      await tocar(tester, 'Piano');
      expect(find.text('Em Jogos'), findsOneWidget);
      expect(await banco.pacotesLiberados('p1'), {'com.exemplo.piano'});

      await tocar(tester, 'Piano');
      expect(find.text('Em Jogos'), findsNothing);
      expect(await banco.pacotesLiberados('p1'), isEmpty);
    });

    testWidgets('a câmera vai para Fotos', (tester) async {
      await montar(tester);

      await tocar(tester, 'Câmera');

      expect(find.text('Em Fotos'), findsOneWidget);
    });

    testWidgets('cada perfil tem os seus apps', (tester) async {
      await liberar('p2', 'com.exemplo.blocos');
      await montar(tester);

      // Abre no primeiro perfil, a Ana, que não tem nada.
      expect(find.text('Ana · 0'), findsOneWidget);
      expect(find.text('Em Jogos'), findsNothing);

      await tocar(tester, 'Bia · 1');
      expect(find.text('Em Jogos'), findsOneWidget);

      await tocar(tester, 'Piano');
      expect(find.text('Bia · 2'), findsOneWidget);
      expect(await banco.pacotesLiberados('p1'), isEmpty);
    });

    testWidgets('com a trava ligada, avisa que os apps ficam escondidos', (
      tester,
    ) async {
      TravaNoApp.carregar(ligada: true);
      await montar(tester);

      expect(find.textContaining('A trava no'), findsOneWidget);
    });
  });

  group('na aba Crianças', () {
    Future<void> montar(WidgetTester tester) async {
      tester.view.physicalSize = const Size(1600, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        MaterialApp(
          home: AreaDePais(
            banco: banco,
            familiaId: 'f1',
            superficieDoPreVoo: const SizedBox.shrink(),
            abaInicial: AbaDosPais.criancas,
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    testWidgets('o botão embaixo da criança abre os apps só dela', (
      tester,
    ) async {
      await liberar('p1', 'com.exemplo.piano');
      await montar(tester);
      expect(find.text('1 liberado'), findsOneWidget);
      expect(find.text('Nenhum liberado'), findsOneWidget);

      await tester.tap(find.text('1 liberado'));
      await tester.pumpAndSettle();

      expect(find.byType(TelaDeAppsDaCrianca), findsOneWidget);
      // Já é a Ana: sem a escolha de perfil.
      expect(find.textContaining('Bia ·'), findsNothing);
      expect(find.text('Ana'), findsOneWidget);
    });

    testWidgets('sem apps para liberar (a TV), o botão não aparece', (
      tester,
    ) async {
      disponivel = false;
      await montar(tester);

      expect(find.text('Apps'), findsNothing);
      expect(find.text('Histórico'), findsNWidgets(2));
    });
  });

  testWidgets('na home da criança, os liberados viram "Jogos" e "Fotos"', (
    tester,
  ) async {
    await liberar('p1', 'com.exemplo.piano');
    await liberar('p1', 'com.exemplo.galeria');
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

    await tester.tap(find.text('Ana'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));
    expect(find.byType(HomeCrianca), findsOneWidget);

    expect(find.text('Jogos'), findsOneWidget);
    expect(find.text('Fotos'), findsOneWidget);

    await tester.tap(find.text('Jogos'));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(find.text('Piano'));
    await tester.pump(const Duration(milliseconds: 300));

    expect(chamadas.last.method, 'abrir');
    expect(chamadas.last.arguments, {'pacote': 'com.exemplo.piano'});
  });
}
