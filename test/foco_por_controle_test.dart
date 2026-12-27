import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:safeyoutube/dados/banco.dart';
import 'package:safeyoutube/telas/home_crianca.dart';
import 'package:safeyoutube/ui/modo_tv.dart';

/// Navegação por controle remoto na home da criança — §12.
///
/// Este arquivo existe por causa de um bug real, encontrado num Fire Stick
/// de verdade: descer uma seta a partir do menu caía direto no campo de
/// busca (abrindo o teclado de tela cheia da Fire OS), e "Perfil" ficava
/// inalcançável. A causa é que o `TextField` da busca era focável o tempo
/// todo e a travessia direcional o escolhia por proximidade geométrica —
/// `FocusTraversalGroup` não impede isso, porque ele ordena o Tab e não
/// bloqueia a seta de sair do grupo.
///
/// O menu era um rail lateral; hoje "Buscar" e o perfil moram na barra do
/// topo, e o campo de busca só existe depois de "Buscar" ser ativado. Os
/// testes continuam valendo para a barra nova.
///
/// O teste também pegou um segundo bug: com o catálogo vazio (o estado de
/// um aparelho recém-instalado) NENHUM item ficava focado ao abrir, porque
/// o único `autofocus` morava no primeiro card de vídeo — e não havia card.
/// A primeira seta então caía no coelho, que era a porta dos pais.
///
/// Nenhum teste pegava isso: os 143 que existiam eram de consulta ao banco
/// e de lógica pura. Numa interface cujo único meio de entrada é um controle
/// de cinco teclas, "o foco vai para onde deve" é comportamento de produto,
/// não detalhe de implementação.
void main() {
  late Banco banco;
  late PerfilDeCrianca perfil;

  setUp(() async {
    banco = Banco(NativeDatabase.memory());
    await banco
        .into(banco.familias)
        .insert(
          FamiliasCompanion.insert(
            id: 'f1',
            nome: 'Casa',
            criadaEm: DateTime.utc(2026, 8, 30),
          ),
        );
    await banco
        .into(banco.perfisDeCrianca)
        .insert(
          PerfisDeCriancaCompanion.insert(
            id: 'p1',
            familiaId: 'f1',
            nome: 'Heloisa',
          ),
        );
    perfil = await (banco.select(
      banco.perfisDeCrianca,
    )..where((p) => p.id.equals('p1'))).getSingle();

    // O modo TV normalmente liga sozinho na primeira seta; aqui já entra
    // ligado para que a travessia seja direcional desde o primeiro quadro.
    ModoTv.ativo.value = true;
    FocusManager.instance.highlightStrategy =
        FocusHighlightStrategy.alwaysTraditional;
  });

  tearDown(() async {
    ModoTv.ativo.value = false;
    await banco.close();
  });

  Future<void> montar(WidgetTester tester) async {
    // Uma TV de verdade, não os 800×600 padrão do teste: a travessia
    // direcional decide por geometria, então a medida importa.
    tester.view.physicalSize = const Size(1920, 1080);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MaterialApp(
        home: HomeCrianca(banco: banco, perfil: perfil),
      ),
    );
    // `pumpAndSettle` não serve aqui: o mascote e as nuvens animam em laço
    // infinito, então a árvore nunca fica quieta e o teste estoura o teto de
    // espera. Bombear um tempo fixo basta — o que se mede é foco, que
    // assenta num quadro.
    await tester.pump(const Duration(milliseconds: 300));
  }

  String? focado() => FocusManager.instance.primaryFocus?.debugLabel;

  testWidgets('com catálogo vazio, a home ainda abre com algo focado', (
    tester,
  ) async {
    // Num aparelho recém-instalado não existe prateleira, e era exatamente
    // aí que a tela abria morta: sem foco, nenhuma seta fazia nada.
    await montar(tester);
    expect(focado(), 'topo-Buscar');
  });

  testWidgets('de Buscar, a seta → passa por Temas e chega em Perfil, não '
      'no campo de busca', (tester) async {
    await montar(tester);

    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await tester.pump(const Duration(milliseconds: 300));
    expect(focado(), 'topo-Temas');

    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await tester.pump(const Duration(milliseconds: 300));
    expect(
      focado(),
      'topo-Perfil',
      reason:
          'Perfil é a saída para o seletor — ficar inalcançável prende '
          'a criança dentro do perfil errado',
    );
  });

  testWidgets('o campo de busca nunca recebe foco por seta', (tester) async {
    await montar(tester);

    // Muito mais setas do que itens existem: se o campo for alcançável por
    // travessia em qualquer ponto, este laço encontra.
    for (final direcao in [
      LogicalKeyboardKey.arrowDown,
      LogicalKeyboardKey.arrowRight,
      LogicalKeyboardKey.arrowLeft,
      LogicalKeyboardKey.arrowUp,
    ]) {
      for (var i = 0; i < 4; i++) {
        await tester.sendKeyEvent(direcao);
        await tester.pump(const Duration(milliseconds: 300));
        expect(
          focado(),
          startsWith('topo-'),
          reason:
              'a seta $direcao saiu da barra e caiu num alvo que não devia '
              'ser focável por controle',
        );
      }
    }
  });

  testWidgets('ativar "Buscar" é o que entrega o foco ao campo', (
    tester,
  ) async {
    await montar(tester);
    expect(focado(), 'topo-Buscar');

    await tester.sendKeyEvent(LogicalKeyboardKey.select);
    await tester.pump(const Duration(milliseconds: 300));

    // O campo passa a existir e recebe o foco — é o único caminho até ele,
    // e é deliberado.
    expect(
      find
          .byType(EditableText)
          .evaluate()
          .any((e) => (e.widget as EditableText).focusNode.hasFocus),
      isTrue,
      reason:
          'Buscar existe para abrir o teclado; se nem assim focar, a '
          'busca ficou inutilizável no controle',
    );
  });

  testWidgets('fechar a busca devolve o foco a "Buscar"', (tester) async {
    await montar(tester);
    await tester.sendKeyEvent(LogicalKeyboardKey.select);
    await tester.pump(const Duration(milliseconds: 300));

    await tester.tap(find.byIcon(Icons.close_rounded));
    await tester.pump(const Duration(milliseconds: 300));

    // O "fechar" sumiu junto com o campo; se o foco ficasse nele, a tela
    // pararia de responder ao controle.
    expect(find.byType(EditableText), findsNothing);
    expect(focado(), 'topo-Buscar');
  });
}
