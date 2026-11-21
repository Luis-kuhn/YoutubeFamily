import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:safeyoutube/dados/banco.dart';
import 'package:safeyoutube/telas/perfis.dart';
import 'package:safeyoutube/ui/modo_tv.dart';

/// A tela de perfis vista pelo controle remoto — §12 e §13.6.
///
/// Ela era a última tela ainda no formato anterior à camada de foco: campo
/// de texto cru, bolinhas de cor em `GestureDetector` (que não é focável) e
/// um "Remover" que marcava `ativo = false` numa lista que não filtrava por
/// `ativo` — ou seja, no aparelho o botão parecia morto.
void main() {
  late Banco banco;

  setUp(() async {
    banco = Banco(NativeDatabase.memory());
    await banco
        .into(banco.familias)
        .insert(
          FamiliasCompanion.insert(
            id: 'f1',
            nome: 'Casa',
            criadaEm: DateTime.utc(2026, 9, 5),
          ),
        );

    ModoTv.ativo.value = true;
    FocusManager.instance.highlightStrategy =
        FocusHighlightStrategy.alwaysTraditional;
  });

  tearDown(() async {
    ModoTv.ativo.value = false;
    await banco.close();
  });

  group('banco', () {
    test('criar aparece para o pai e para a criança, com a cor', () async {
      await banco.criarPerfil(
        familiaId: 'f1',
        nome: 'Heloisa',
        corTema: '#6FCBD8',
      );

      final lista = await banco.perfisDaFamilia('f1');
      expect(lista.single.nome, 'Heloisa');
      expect(lista.single.corTema, '#6FCBD8');
    });

    test('remover some da lista do pai — não só da criança', () async {
      // O bug: a tela do pai lia sem filtrar `ativo`, então o perfil
      // removido sumia no seletor da criança e continuava aqui.
      final id = await banco.criarPerfil(familiaId: 'f1', nome: 'Heloisa');
      await banco.removerPerfil(id);

      expect(await banco.perfisDaFamilia('f1'), isEmpty);
    });

    test(
      'perfil desativado pela versão antiga não volta para a lista',
      () async {
        // O build anterior escrevia só `ativo = false`, e essas linhas já
        // existem no aparelho: sem o filtro de `ativo`, todo perfil que o pai
        // já tinha removido reapareceria na lista dele.
        final id = await banco.criarPerfil(familiaId: 'f1', nome: 'Heloisa');
        await (banco.update(banco.perfisDeCrianca)
              ..where((p) => p.id.equals(id)))
            .write(const PerfisDeCriancaCompanion(ativo: Value(false)));

        expect(await banco.perfisDaFamilia('f1'), isEmpty);
      },
    );

    test('remover é lógico — o servidor precisa do rastro', () async {
      final id = await banco.criarPerfil(familiaId: 'f1', nome: 'Heloisa');
      await banco.removerPerfil(id);

      // Só `ativo = false` (o que a tela fazia antes) não viaja como
      // exclusão: sumiria daqui e voltaria no pull do outro aparelho.
      final crua = await banco.select(banco.perfisDeCrianca).getSingle();
      expect(crua.ativo, isFalse);
      expect(crua.deletadoEm, isNotNull);
    });
  });

  group('controle remoto', () {
    Future<void> montar(WidgetTester tester) async {
      // Uma TV de verdade: a travessia direcional decide por geometria.
      tester.view.physicalSize = const Size(1920, 1080);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        MaterialApp(
          home: TelaPerfis(banco: banco, familiaId: 'f1'),
        ),
      );
      await tester.pump(const Duration(milliseconds: 300));
    }

    String? focado() => FocusManager.instance.primaryFocus?.debugLabel;

    Future<void> tecla(WidgetTester tester, LogicalKeyboardKey k) async {
      await tester.sendKeyEvent(k);
      await tester.pump(const Duration(milliseconds: 300));
    }

    /// Anda na direção pedida até o foco casar com o alvo, ou desiste.
    Future<bool> alcancar(
      WidgetTester tester,
      LogicalKeyboardKey direcao,
      Pattern alvo, {
      int passos = 12,
    }) async {
      bool chegou() {
        final rotulo = focado();
        return rotulo != null && rotulo.startsWith(alvo);
      }

      for (var i = 0; i < passos && !chegou(); i++) {
        await tecla(tester, direcao);
      }
      return chegou();
    }

    testWidgets('a tela abre com foco em algum lugar', (tester) async {
      await montar(tester);
      expect(focado(), 'voltar');
    });

    testWidgets('todas as cores são alcançáveis pelo controle', (tester) async {
      // Eram `GestureDetector`: o controle passava por cima e toda criança
      // saía com a cor padrão, sem jeito nenhum de trocar.
      await montar(tester);

      // A descida entra na fileira de cores; daí é a seta lateral que
      // percorre as cinco.
      expect(
        await alcancar(tester, LogicalKeyboardKey.arrowDown, RegExp(r'^cor-')),
        isTrue,
      );

      final vistas = <String>{};
      for (var i = 0; i < 8; i++) {
        final rotulo = focado();
        if (rotulo != null && rotulo.startsWith('cor-')) vistas.add(rotulo);
        await tecla(tester, LogicalKeyboardKey.arrowLeft);
      }

      expect(vistas, hasLength(5), reason: 'cores alcançadas: $vistas');
    });

    testWidgets('a seta não fica presa no campo de texto', (tester) async {
      // O campo fechado é um botão; o `TextField` só existe depois do OK.
      await montar(tester);
      expect(
        await alcancar(tester, LogicalKeyboardKey.arrowDown, 'criar-perfil'),
        isTrue,
        reason: 'o foco parou em ${focado()} antes de chegar em Criar',
      );
    });

    testWidgets('criar sem nome avisa em vez de não fazer nada', (
      tester,
    ) async {
      await montar(tester);
      expect(
        await alcancar(tester, LogicalKeyboardKey.arrowDown, 'criar-perfil'),
        isTrue,
      );
      await tecla(tester, LogicalKeyboardKey.select);

      expect(find.textContaining('Escreva o nome'), findsOneWidget);
    });

    testWidgets('remover pede confirmação e o foco fica no mesmo botão', (
      tester,
    ) async {
      await banco.criarPerfil(familiaId: 'f1', nome: 'Heloisa');
      await montar(tester);

      expect(
        await alcancar(tester, LogicalKeyboardKey.arrowDown, 'remover-Heloisa'),
        isTrue,
      );

      // Primeiro OK arma; um OK sozinho não pode apagar o perfil da criança.
      await tecla(tester, LogicalKeyboardKey.select);
      expect(find.text('Tem certeza?'), findsOneWidget);
      expect(await banco.perfisDaFamilia('f1'), hasLength(1));
      // Trocar o botão por outros dois remontaria a linha e jogaria o foco
      // num nó descartado — é o mesmo bug de remontagem da §12.
      expect(focado(), 'remover-Heloisa');

      // Segundo OK remove de verdade.
      await tecla(tester, LogicalKeyboardKey.select);
      expect(await banco.perfisDaFamilia('f1'), isEmpty);
      expect(find.text('Heloisa'), findsNothing);
    });

    testWidgets('sair do botão desarma a confirmação', (tester) async {
      await banco.criarPerfil(familiaId: 'f1', nome: 'Heloisa');
      await montar(tester);
      expect(
        await alcancar(tester, LogicalKeyboardKey.arrowDown, 'remover-Heloisa'),
        isTrue,
      );

      await tecla(tester, LogicalKeyboardKey.select);
      expect(find.text('Tem certeza?'), findsOneWidget);

      // No controle não existe clicar fora: desistir é levar a seta embora.
      await tecla(tester, LogicalKeyboardKey.arrowUp);
      expect(find.text('Tem certeza?'), findsNothing);
      expect(await banco.perfisDaFamilia('f1'), hasLength(1));
    });

    testWidgets('depois de remover, o foco continua vivo', (tester) async {
      // Foco em nó que saiu da árvore = nenhuma seta responde. No controle
      // isso é indistinguível de app travado.
      await banco.criarPerfil(familiaId: 'f1', nome: 'Heloisa');
      await montar(tester);
      expect(
        await alcancar(tester, LogicalKeyboardKey.arrowDown, 'remover-Heloisa'),
        isTrue,
      );

      await tecla(tester, LogicalKeyboardKey.select);
      await tecla(tester, LogicalKeyboardKey.select);
      await tester.pump(const Duration(milliseconds: 300));

      expect(focado(), 'criar-perfil');
    });
  });
}
