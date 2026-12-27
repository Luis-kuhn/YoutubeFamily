// Fotografa a abertura quadro a quadro e a marca em vários tamanhos, para
// conferir desenho e movimento sem aparelho.
//
// Fica fora de `test/` para não rodar com o `flutter test` normal, e só
// importa a abertura e a marca: compila mesmo com outra tela do app pela
// metade. Para gerar:
//
//     PREVIA_SAIDA=build/previa-abertura flutter test tool/previa/abertura_test.dart
//
// Sai um PNG por quadro (30 por segundo) em `quadros-<aparelho>/`, o último
// quadro de cada aparelho e uma folha da marca. Para virar vídeo, o ffmpeg
// que vem com o Remotion do `marketing/` serve:
//
//     marketing/node_modules/@remotion/compositor-darwin-arm64/ffmpeg \
//       -framerate 30 -i build/previa-abertura/quadros-celular/%03d.png \
//       -pix_fmt yuv420p abertura.mp4
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:safeyoutube/kid/cores.dart';
import 'package:safeyoutube/ui/abertura.dart';
import 'package:safeyoutube/ui/marca.dart';

final _saida = Platform.environment['PREVIA_SAIDA'] ?? 'build/previa-abertura';

const _aparelhos = <(String, Size, double)>[
  ('celular', Size(800, 360), 2.0),
  ('tv', Size(960, 540), 2.0),
  ('tablet', Size(1024, 640), 1.5),
];

Future<void> _fonte(String familia, List<String> arquivos) async {
  final l = FontLoader(familia);
  for (final a in arquivos) {
    l.addFont(Future.value(ByteData.sublistView(File(a).readAsBytesSync())));
  }
  await l.load();
}

void main() {
  final chave = GlobalKey();

  setUpAll(() async {
    final sdk =
        '${Platform.environment['FLUTTER_ROOT'] ?? '/opt/homebrew/share/flutter'}'
        '/bin/cache/artifacts/material_fonts';
    await _fonte('Roboto', [
      for (final p in ['Regular', 'Medium', 'Bold', 'Black'])
        '$sdk/Roboto-$p.ttf',
    ]);
    Directory(_saida).createSync(recursive: true);
  });

  Future<void> gravar(WidgetTester tester, String arquivo) async {
    // A marca é imagem: decodificar antes de fotografar.
    await tester.runAsync(() async {
      for (final e in find.byType(Image).evaluate()) {
        await precacheImage((e.widget as Image).image, e);
      }
    });
    await tester.pump();
    await tester.runAsync(() async {
      final ro =
          chave.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      final img = await ro.toImage(pixelRatio: tester.view.devicePixelRatio);
      final png = await img.toByteData(format: ui.ImageByteFormat.png);
      File(arquivo)
        ..parent.createSync(recursive: true)
        ..writeAsBytesSync(png!.buffer.asUint8List());
    });
  }

  Widget moldura(Widget filho) => MaterialApp(
    debugShowCheckedModeBanner: false,
    theme: ThemeData(fontFamily: 'Roboto'),
    home: RepaintBoundary(key: chave, child: filho),
  );

  for (final (aparelho, tamanho, dpr) in _aparelhos) {
    testWidgets('$aparelho: abertura quadro a quadro', (tester) async {
      tester.view.physicalSize = tamanho * dpr;
      tester.view.devicePixelRatio = dpr;
      addTearDown(tester.view.reset);

      var terminou = false;
      await tester.pumpWidget(
        moldura(TelaDeAbertura(aoTerminar: () => terminou = true)),
      );
      // Só o celular sai em vídeo; os outros aparelhos conferem a
      // composição no último quadro.
      final todos = aparelho == 'celular';
      var i = 0;
      while (!terminou && i < 150) {
        if (todos) {
          await gravar(
            tester,
            '$_saida/quadros-$aparelho/${i.toString().padLeft(3, '0')}.png',
          );
        }
        await tester.pump(const Duration(microseconds: 33333));
        i++;
      }
      await tester.pumpWidget(
        moldura(TelaDeAbertura(aoTerminar: () {}, parado: true)),
      );
      await tester.pump();
      await gravar(tester, '$_saida/$aparelho-final.png');
    });
  }

  testWidgets('folha da marca', (tester) async {
    tester.view.physicalSize = const Size(1200, 560) * 2;
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);

    Widget celula(Color fundo, Widget filho) => Expanded(
      child: Container(
        color: fundo,
        padding: const EdgeInsets.all(24),
        alignment: Alignment.center,
        child: filho,
      ),
    );

    await tester.pumpWidget(
      moldura(
        Material(
          color: CoresCrianca.fundo,
          child: Row(
            children: [
              celula(
                CoresCrianca.fundo,
                const Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    LogoBurrow(altura: 96),
                    SizedBox(height: 28),
                    LogoBurrow(altura: 48),
                    SizedBox(height: 28),
                    LogoBurrow(altura: 30),
                    SizedBox(height: 28),
                    Cabaninha(altura: 30),
                  ],
                ),
              ),
              celula(
                CoresCrianca.violeta,
                const Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    LogoBurrow(altura: 96, escuro: true),
                    SizedBox(height: 28),
                    LogoBurrow(altura: 48, escuro: true),
                    SizedBox(height: 28),
                    LogoBurrow(altura: 30, escuro: true),
                    SizedBox(height: 28),
                    Cabaninha(altura: 30, escuro: true),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
    await gravar(tester, '$_saida/marca.png');
  });
}
