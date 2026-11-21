import 'dart:io';

import 'package:drift/drift.dart' hide isNull;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:safeyoutube/dados/banco.dart';
import 'package:safeyoutube/telas/troca_de_catalogo.dart';
import 'package:safeyoutube/troca/exportador.dart';
import 'package:safeyoutube/troca/pasta_de_troca.dart';
import 'package:safeyoutube/ui/modo_tv.dart';

/// A tela de troca vista pelo controle remoto — §12.
///
/// O risco real deste projeto nunca foi a lógica: foi o botão que o controle
/// não alcança. Já aconteceu de ser **impossível liberar um vídeo** porque os
/// alvos não eram focáveis. Aqui o alvo crítico é "Importar": se o controle
/// não chegar nele, o catálogo não atravessa.
void main() {
  late Banco banco;

  setUp(() async {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
    banco = Banco(NativeDatabase.memory());
    await banco
        .into(banco.familias)
        .insert(
          FamiliasCompanion.insert(
            id: 'f1',
            nome: 'Casa',
            criadaEm: DateTime.utc(2026, 9, 1),
          ),
        );
    await banco
        .into(banco.perfisDeCrianca)
        .insert(
          PerfisDeCriancaCompanion.insert(
            id: 'p1',
            familiaId: 'f1',
            nome: 'Heloisa',
            atualizadoEm: Value(DateTime.utc(2026, 9, 5)),
          ),
        );
    await banco.definirRegraDeTempo(perfilId: 'p1', minutosPorDia: 60);

    ModoTv.ativo.value = true;
    FocusManager.instance.highlightStrategy =
        FocusHighlightStrategy.alwaysTraditional;
  });

  tearDown(() async {
    ModoTv.ativo.value = false;
    await banco.close();
  });

  /// Sem pasta por padrão: os testes de colagem não podem depender do que
  /// houver na pasta de documentos de quem roda o teste.
  Future<void> montar(
    WidgetTester tester,
    ModoDaTroca modo, {
    Directory? pasta,
  }) async {
    tester.view.physicalSize = const Size(1920, 1080);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MaterialApp(
        home: TelaTrocaDeCatalogo(
          banco: banco,
          familiaId: 'f1',
          comecarEm: modo,
          pasta: () async => pasta,
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 300));
  }

  /// Disco de verdade não anda no relógio falso do `testWidgets`: cada volta
  /// deixa o I/O real acontecer e depois redesenha.
  Future<void> esperarDisco(WidgetTester tester, bool Function() pronto) async {
    for (var i = 0; i < 40 && !pronto(); i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 20)),
      );
      await tester.pump(const Duration(milliseconds: 50));
    }
  }

  Directory pastaTemporaria() {
    final pasta = Directory.systemTemp.createTempSync('troca_tela_');
    addTearDown(() => pasta.deleteSync(recursive: true));
    return pasta;
  }

  String? focado() => FocusManager.instance.primaryFocus?.debugLabel;

  Future<bool> alcancar(
    WidgetTester tester,
    LogicalKeyboardKey direcao,
    String alvo, {
    int passos = 14,
  }) async {
    for (var i = 0; i < passos && focado() != alvo; i++) {
      await tester.sendKeyEvent(direcao);
      await tester.pump(const Duration(milliseconds: 300));
    }
    return focado() == alvo;
  }

  testWidgets('a saída mostra em português o que vai no texto', (tester) async {
    await montar(tester, ModoDaTroca.exportar);

    // O pai lê isto, não o JSON.
    expect(find.textContaining('Heloisa'), findsWidgets);
    expect(find.textContaining('60 min/dia'), findsWidgets);
  });

  testWidgets('o controle alcança "Copiar"', (tester) async {
    await montar(tester, ModoDaTroca.exportar);
    expect(
      await alcancar(tester, LogicalKeyboardKey.arrowDown, 'copiar'),
      isTrue,
      reason: 'foco parou em ${focado()}',
    );
  });

  testWidgets('o controle alcança "Conferir" sem ficar preso no campo', (
    tester,
  ) async {
    // O campo fechado é um botão; o TextField só existe depois de aberto de
    // propósito — é o bug que `CampoDeTextoTv` documenta.
    await montar(tester, ModoDaTroca.importar);
    expect(
      await alcancar(tester, LogicalKeyboardKey.arrowDown, 'conferir'),
      isTrue,
      reason: 'foco parou em ${focado()}',
    );
  });

  testWidgets('colar texto que não é catálogo explica, e não grava nada', (
    tester,
  ) async {
    await montar(tester, ModoDaTroca.importar);

    // Abre o campo (ele vira TextField), digita e confirma.
    await tester.tap(find.text('Colar o catálogo'));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.enterText(find.byType(TextField), 'bom dia');
    await tester.pump(const Duration(milliseconds: 300));

    // Concluir o campo já dispara a conferência — é o `onSubmitted` do
    // teclado da Fire OS, que é como se sai dele no aparelho.
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.textContaining('não é JSON'), findsWidgets);
    expect(
      find.text('Importar'),
      findsNothing,
      reason: 'não pode oferecer gravar o que não foi conferido',
    );
  });

  group('por arquivo — o caminho do adb', () {
    testWidgets(
      'o controle alcança "Salvar arquivo", e o catálogo cai na pasta',
      (tester) async {
        final pasta = pastaTemporaria();
        await montar(tester, ModoDaTroca.exportar, pasta: pasta);
        await esperarDisco(
          tester,
          () => find.text('Salvar arquivo').evaluate().isNotEmpty,
        );

        expect(
          await alcancar(
            tester,
            LogicalKeyboardKey.arrowRight,
            'salvar-arquivo',
          ),
          isTrue,
          reason: 'foco parou em ${focado()}',
        );
        await tester.sendKeyEvent(LogicalKeyboardKey.select);
        await esperarDisco(tester, () => pasta.listSync().isNotEmpty);
        await esperarDisco(
          tester,
          () => find.textContaining('Salvo:').evaluate().isNotEmpty,
        );

        final salvo = File(
          '${pasta.path}/${PastaDeTroca.nomePara(DateTime.now())}',
        );
        expect(salvo.existsSync(), isTrue);
        // Parte única: arquivo não passa pela ponte do QR, não tem o que cortar.
        final texto = salvo.readAsStringSync();
        expect(texto, isNot(contains('"parte"')));
        expect(texto, contains('Heloisa'));
        expect(find.textContaining('adb pull'), findsOneWidget);
      },
    );

    testWidgets(
      'o arquivo que o adb empurrou aparece, o controle chega nele, e importa',
      (tester) async {
        // O outro aparelho: uma casa com a Manu.
        final la = Banco(NativeDatabase.memory());
        addTearDown(la.close);
        await la
            .into(la.familias)
            .insert(
              FamiliasCompanion.insert(
                id: 'f1',
                nome: 'Casa da avó',
                criadaEm: DateTime.utc(2026, 9, 1),
              ),
            );
        await la
            .into(la.perfisDeCrianca)
            .insert(
              PerfisDeCriancaCompanion.insert(
                id: 'p-manu',
                familiaId: 'f1',
                nome: 'Manu',
                atualizadoEm: Value(DateTime.utc(2026, 9, 5)),
              ),
            );
        final pasta = pastaTemporaria();
        File('${pasta.path}/safeyoutube-2026-09-06.txt')
            .writeAsStringSync(await Exportador(la).texto(familiaId: 'f1'));

        await montar(tester, ModoDaTroca.importar, pasta: pasta);
        await esperarDisco(
          tester,
          () => find
              .textContaining('safeyoutube-2026-09-06.txt')
              .evaluate()
              .isNotEmpty,
        );

        expect(
          await alcancar(
            tester,
            LogicalKeyboardKey.arrowDown,
            'arquivo:safeyoutube-2026-09-06.txt',
          ),
          isTrue,
          reason: 'foco parou em ${focado()}',
        );
        await tester.sendKeyEvent(LogicalKeyboardKey.select);
        await esperarDisco(
          tester,
          () => find
              .text('Isto é o que vai entrar neste aparelho')
              .evaluate()
              .isNotEmpty,
        );
        expect(find.textContaining('Manu'), findsWidgets);
        expect(
          await banco.perfisDaFamilia('f1'),
          hasLength(1),
          reason: 'conferir não grava nada',
        );

        // O caminho de verdade no controle: ↑ sobe a coluna até "Conferir",
        // e "Importar" está ao lado dele.
        expect(
          await alcancar(tester, LogicalKeyboardKey.arrowUp, 'conferir'),
          isTrue,
          reason: 'foco parou em ${focado()}',
        );
        expect(
          await alcancar(tester, LogicalKeyboardKey.arrowRight, 'importar'),
          isTrue,
          reason: 'foco parou em ${focado()}',
        );
        await tester.sendKeyEvent(LogicalKeyboardKey.select);
        await tester.pump(const Duration(milliseconds: 300));

        final nomes = (await banco.perfisDaFamilia('f1')).map((p) => p.nome);
        expect(nomes, containsAll(['Heloisa', 'Manu']));
      },
    );

    testWidgets('abrir um arquivo no meio da colagem não estraga as partes', (
      tester,
    ) async {
      // Colar quatro partes pelo QR dá trabalho. O arquivo não pode ser
      // recusado por "ser de outra exportação" que as partes, nem cancelar
      // ele pode jogar fora o que já tinha sido colado.
      final exportador = Exportador(banco);
      final pasta = pastaTemporaria();
      File('${pasta.path}/safeyoutube-2026-09-06.txt')
          .writeAsStringSync(await exportador.texto(familiaId: 'f1'));
      final partes = await exportador.partes(
        familiaId: 'f1',
        lote: 'lote-1',
        maxPorParte: 10,
      );
      expect(partes, hasLength(2));

      Future<void> colar(String texto) async {
        await tester.tap(find.text('Colar o catálogo'));
        await tester.pump(const Duration(milliseconds: 300));
        await tester.enterText(find.byType(TextField), texto);
        await tester.testTextInput.receiveAction(TextInputAction.done);
        await tester.pump(const Duration(milliseconds: 300));
      }

      await montar(tester, ModoDaTroca.importar, pasta: pasta);
      await colar(partes.first);
      expect(find.textContaining('Parte 1 de 2 recebida'), findsOneWidget);

      await esperarDisco(
        tester,
        () =>
            find.textContaining('safeyoutube-2026-09-06').evaluate().isNotEmpty,
      );
      await tester.tap(find.textContaining('safeyoutube-2026-09-06'));
      await esperarDisco(
        tester,
        () => find
            .text('Isto é o que vai entrar neste aparelho')
            .evaluate()
            .isNotEmpty,
      );
      expect(
        find.text('Isto é o que vai entrar neste aparelho'),
        findsOneWidget,
        reason: 'o arquivo inteiro não pode ser julgado contra as partes',
      );

      await tester.tap(find.text('Cancelar'));
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.textContaining('Arquivo descartado'), findsOneWidget);

      // A parte 2 fecha o conjunto com a 1, que continuou guardada.
      await colar(partes[1]);
      expect(find.textContaining('Falta colar'), findsNothing);
      expect(
        find.text('Isto é o que vai entrar neste aparelho'),
        findsOneWidget,
      );
    });

    testWidgets('sem pasta, os botões de arquivo nem aparecem', (tester) async {
      await montar(tester, ModoDaTroca.exportar);
      expect(find.text('Salvar arquivo'), findsNothing);
      expect(find.text('Copiar o texto'), findsOneWidget);
    });
  });
}
