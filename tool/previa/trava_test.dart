// Fotografa a "Trava rápida" quadro a quadro, por cima do seletor de perfil,
// para conferir a animação sem aparelho: o anel que se enche enquanto o dedo
// segura o cadeado dos Pais, e depois a cena do cadeado.
//
// Fica fora de `test/` para não rodar com o `flutter test` normal. Para gerar:
//
//     flutter test tool/previa/trava_test.dart
//
// Saída em `build/previa/trava/` (ou na pasta de `PREVIA_SAIDA`). Usa a
// Roboto do SDK, como as outras prévias.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:drift/drift.dart' hide Column;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:safeyoutube/auth/atalho_da_trava.dart';
import 'package:safeyoutube/dados/banco.dart';
import 'package:safeyoutube/main.dart';
import 'package:safeyoutube/telas/seletor_de_perfil.dart';
import 'package:safeyoutube/ui/camada_da_trava.dart';
import 'package:safeyoutube/ui/modo_tv.dart';

final _saida =
    '${Platform.environment['PREVIA_SAIDA'] ?? 'build/previa'}/trava';

Future<void> _fonte(String familia, List<String> arquivos) async {
  final l = FontLoader(familia);
  for (final a in arquivos) {
    l.addFont(Future.value(ByteData.sublistView(File(a).readAsBytesSync())));
  }
  await l.load();
}

void main() {
  late Banco banco;
  final chave = GlobalKey();

  setUpAll(() async {
    final sdk =
        '${Platform.environment['FLUTTER_ROOT'] ?? '/opt/homebrew/share/flutter'}'
        '/bin/cache/artifacts/material_fonts';
    await _fonte('MaterialIcons', ['$sdk/MaterialIcons-Regular.otf']);
    await _fonte('Roboto', [
      for (final p in ['Thin', 'Light', 'Regular', 'Medium', 'Bold', 'Black'])
        '$sdk/Roboto-$p.ttf',
    ]);
    Directory(_saida).createSync(recursive: true);
  });

  setUp(() async {
    banco = Banco(NativeDatabase.memory());
    await banco
        .into(banco.familias)
        .insert(
          FamiliasCompanion.insert(
            id: 'f1',
            nome: 'Casa',
            criadaEm: DateTime.now(),
          ),
        );
    await banco.definirPin(hash: 'x', salt: 'y');
    for (final (id, nome, cor) in const [
      ('p1', 'Ana', '#FF715B'),
      ('p2', 'Theo', '#4E3BB8'),
    ]) {
      await banco
          .into(banco.perfisDeCrianca)
          .insert(
            PerfisDeCriancaCompanion.insert(
              id: id,
              familiaId: 'f1',
              nome: nome,
              corTema: Value(cor),
            ),
          );
    }
  });

  tearDown(() async {
    AtalhoDaTrava.cena.value = null;
    ModoTv.ativo.value = false;
    await banco.close();
  });

  /// Cada quadro: (nome do arquivo, cena, tempo desde o começo da cena).
  const quadros = <(String, CenaDaTrava, int)>[
    ('1-gesto', CenaDaTrava.fechando, 500),
    ('2-travou-200', CenaDaTrava.travou, 200),
    ('3-travou-450', CenaDaTrava.travou, 450),
    ('4-travou-600', CenaDaTrava.travou, 600),
    ('5-travou-800', CenaDaTrava.travou, 800),
    ('6-travou-1200', CenaDaTrava.travou, 1200),
    ('7-destravou-300', CenaDaTrava.destravou, 300),
    ('8-destravou-600', CenaDaTrava.destravou, 600),
    ('9-destravou-850', CenaDaTrava.destravou, 850),
    ('10-destravou-1200', CenaDaTrava.destravou, 1200),
  ];

  /// O anel em volta do cadeado, com o dedo segurando há tantos ms.
  for (final ms in const [250, 500, 800]) {
    testWidgets('0-anel-$ms', (tester) async {
      tester.view.physicalSize = const Size(800, 360) * 2.5;
      tester.view.devicePixelRatio = 2.5;
      addTearDown(tester.view.reset);
      FocusManager.instance.highlightStrategy =
          FocusHighlightStrategy.alwaysTouch;
      // O anel só existe onde a fixação de tela existe.
      const canal = MethodChannel('safeyoutube/dispositivo');
      final mensageiro =
          TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
      mensageiro.setMockMethodCallHandler(canal, (chamada) async {
        return switch (chamada.method) {
          'travaDisponivel' => true,
          'travadoNoApp' => false,
          _ => null,
        };
      });
      addTearDown(() => mensageiro.setMockMethodCallHandler(canal, null));

      await tester.pumpWidget(
        RepaintBoundary(
          key: chave,
          child: MaterialApp(
            debugShowCheckedModeBanner: false,
            theme: temaDoApp(),
            builder: (context, child) => CamadaDaTrava(child: child!),
            home: SessaoDoApp(
              banco: banco,
              familiaId: 'f1',
              child: const SeletorDePerfil(),
            ),
          ),
        ),
      );
      for (var i = 0; i < 5; i++) {
        await tester.pump(const Duration(milliseconds: 200));
      }

      final dedo = await tester.startGesture(
        tester.getCenter(find.text('Pais')),
      );
      await tester.pump();
      for (var t = 0; t < ms; t += 16) {
        await tester.pump(const Duration(milliseconds: 16));
      }

      await tester.runAsync(() async {
        final ro =
            chave.currentContext!.findRenderObject()! as RenderRepaintBoundary;
        final img = await ro.toImage(pixelRatio: 1);
        final png = await img.toByteData(format: ui.ImageByteFormat.png);
        File('$_saida/0-anel-$ms.png')
            .writeAsBytesSync(png!.buffer.asUint8List());
      });

      await dedo.up();
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(minutes: 1));
    });
  }

  for (final (nome, cena, ms) in quadros) {
    testWidgets(nome, (tester) async {
      tester.view.physicalSize = const Size(800, 360) * 2.5;
      tester.view.devicePixelRatio = 2.5;
      addTearDown(tester.view.reset);
      FocusManager.instance.highlightStrategy =
          FocusHighlightStrategy.alwaysTouch;

      await tester.pumpWidget(
        RepaintBoundary(
          key: chave,
          child: MaterialApp(
            debugShowCheckedModeBanner: false,
            theme: temaDoApp(),
            builder: (context, child) => CamadaDaTrava(child: child!),
            home: SessaoDoApp(
              banco: banco,
              familiaId: 'f1',
              child: const SeletorDePerfil(),
            ),
          ),
        ),
      );
      for (var i = 0; i < 5; i++) {
        await tester.pump(const Duration(milliseconds: 200));
      }

      AtalhoDaTrava.cena.value = cena;
      await tester.pump();
      // Quadro a quadro, como na tela: um salto só pularia o ponto em que a
      // entrada termina e o golpe começa.
      for (var t = 0; t < ms; t += 16) {
        await tester.pump(const Duration(milliseconds: 16));
      }

      await tester.runAsync(() async {
        final ro =
            chave.currentContext!.findRenderObject()! as RenderRepaintBoundary;
        final img = await ro.toImage(pixelRatio: 1);
        final png = await img.toByteData(format: ui.ImageByteFormat.png);
        File('$_saida/$nome.png').writeAsBytesSync(png!.buffer.asUint8List());
      });

      AtalhoDaTrava.cena.value = null;
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(minutes: 1));
    });
  }
}
