import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:safeyoutube/dados/banco.dart';
import 'package:safeyoutube/telas/area_de_pais.dart';
import 'package:safeyoutube/telas/todos_os_apps.dart';

/// A porta dos pais com o Burrow como tela inicial: a Play Store, os ajustes
/// do Android e os outros apps, abertos de dentro da área dos pais, e a
/// pergunta sobre os apps instalados desde a última visita.
///
/// O Android aqui é de mentira. Abrir fora dos apps recentes e achar os apps
/// novos pela data de instalação foram conferidos no emulador.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const canalDaTelaInicial = MethodChannel('safeyoutube/tela_inicial');
  const canalDosApps = MethodChannel('safeyoutube/apps');
  final chamadas = <MethodCall>[];

  // O que o "Android" de mentira responde.
  var situacao = 'ligada';
  var temLoja = true;
  var novos = <Map<String, Object?>>[];

  const minecraft = {
    'pacote': 'com.exemplo.minecraft',
    'nome': 'Minecraft',
    'tipo': 'jogo',
  };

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
    situacao = 'ligada';
    temLoja = true;
    novos = [];

    final mensageiro =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    mensageiro.setMockMethodCallHandler(canalDaTelaInicial, (chamada) async {
      return chamada.method == 'situacao' ? situacao : null;
    });
    mensageiro.setMockMethodCallHandler(canalDosApps, (chamada) async {
      chamadas.add(chamada);
      switch (chamada.method) {
        case 'temLoja':
          return temLoja;
        case 'abrirComoPai':
          return true;
        case 'novos':
          return novos;
        case 'listar':
          return [
            {'pacote': 'com.exemplo.piano', 'nome': 'Piano', 'tipo': 'jogo'},
          ];
      }
      return null;
    });
  });

  tearDown(() async {
    final mensageiro =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    mensageiro.setMockMethodCallHandler(canalDaTelaInicial, null);
    mensageiro.setMockMethodCallHandler(canalDosApps, null);
    await banco.close();
  });

  Future<void> montar(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1600, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        // A porta do aparelho e os apps novos moram na aba Controle.
        home: AreaDePais(
          banco: banco,
          familiaId: 'f1',
          superficieDoPreVoo: const SizedBox.shrink(),
          abaInicial: AbaDosPais.esteAparelho,
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 300));
  }

  Future<void> tocar(WidgetTester tester, String texto) async {
    await tester.ensureVisible(find.text(texto));
    await tester.tap(find.text(texto));
    // Dois quadros: no primeiro depois de abrir uma tela, o Flutter a monta
    // ainda escondida (é como as transições medem a página), e quem a
    // procura nesse quadro não acha nada.
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));
  }

  Iterable<MethodCall> chamadasDe(String metodo) =>
      chamadas.where((c) => c.method == metodo);

  group('a porta para o resto do aparelho', () {
    testWidgets('abre a Play Store e os ajustes do Android', (tester) async {
      await montar(tester);

      await tocar(tester, 'Play Store');
      await tocar(tester, 'Ajustes do Android');

      expect(chamadasDe('abrirComoPai').map((c) => c.arguments), [
        {'porta': 'loja'},
        {'porta': 'ajustes'},
      ]);
    });

    testWidgets('sem a Play Store no aparelho, o atalho dela some', (
      tester,
    ) async {
      temLoja = false;
      await montar(tester);

      expect(find.text('Play Store'), findsNothing);
      expect(find.text('Ajustes do Android'), findsOneWidget);
    });

    testWidgets('fora da tela inicial, não há porta nem pergunta', (
      tester,
    ) async {
      situacao = 'desligada';
      novos = [minecraft];
      await montar(tester);

      expect(find.text('Play Store'), findsNothing);
      expect(find.text('Todos os apps'), findsNothing);
      expect(find.text('Minecraft'), findsNothing);
      // O celular do pai instala apps o tempo todo: perguntar por eles lá
      // seria só barulho.
      expect(chamadasDe('novos'), isEmpty);
    });

    testWidgets('"Todos os apps" lista a gaveta e abre como pai', (
      tester,
    ) async {
      await montar(tester);

      await tocar(tester, 'Todos os apps');
      expect(find.byType(TelaDeTodosOsApps), findsOneWidget);
      await tocar(tester, 'Piano');

      expect(chamadasDe('abrirComoPai').single.arguments, {
        'pacote': 'com.exemplo.piano',
      });
    });
  });

  group('os apps novos', () {
    testWidgets('o pai libera para um perfil e encerra', (tester) async {
      novos = [minecraft];
      await montar(tester);

      expect(find.text('Apps novos (1)'), findsOneWidget);
      expect(find.text('Liberar para Bia'), findsOneWidget);

      await tocar(tester, 'Liberar para Ana');
      expect(find.text('Liberado para Ana'), findsOneWidget);
      expect(await banco.pacotesLiberados('p1'), {'com.exemplo.minecraft'});
      expect(await banco.pacotesLiberados('p2'), isEmpty);

      await tocar(tester, 'Pronto');
      expect(chamadasDe('esquecerNovo').single.arguments, {
        'pacote': 'com.exemplo.minecraft',
      });
      expect(find.text('Minecraft'), findsNothing);
      // Encerrar não desfaz o que foi liberado.
      expect(await banco.pacotesLiberados('p1'), {'com.exemplo.minecraft'});
    });

    testWidgets('"Deixar escondido" encerra sem liberar nada', (tester) async {
      novos = [minecraft];
      await montar(tester);

      await tocar(tester, 'Deixar escondido');

      expect(chamadasDe('esquecerNovo'), hasLength(1));
      expect(find.text('Minecraft'), findsNothing);
      expect(await banco.pacotesLiberados('p1'), isEmpty);
    });

    testWidgets('voltando da Play Store, o app recém-instalado aparece', (
      tester,
    ) async {
      await montar(tester);
      expect(find.text('Minecraft'), findsNothing);

      novos = [minecraft];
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
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.text('Minecraft'), findsOneWidget);
    });
  });
}
