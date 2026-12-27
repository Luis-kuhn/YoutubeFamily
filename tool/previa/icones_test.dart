// Folha de contato dos ícones do Burrow (lib/ui/icones.dart), em três
// tamanhos, sobre fundo creme. Para gerar:
//
//     PREVIA_SAIDA=<pasta> flutter test tool/previa/icones_test.dart
import 'dart:io';
import 'dart:ui' show ImageByteFormat;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:safeyoutube/kid/cores.dart';
import 'package:safeyoutube/ui/icones.dart';

final _saida = Platform.environment['PREVIA_SAIDA'] ?? 'build/previa';

void main() {
  testWidgets('folha de ícones', (tester) async {
    final sdk =
        '${Platform.environment['FLUTTER_ROOT'] ?? '/opt/homebrew/share/flutter'}'
        '/bin/cache/artifacts/material_fonts';
    final fonte = FontLoader('MaterialIcons')
      ..addFont(
        Future.value(
          ByteData.sublistView(
            File('$sdk/MaterialIcons-Regular.otf').readAsBytesSync(),
          ),
        ),
      );
    await fonte.load();
    final chave = GlobalKey();
    tester.view.physicalSize = const Size(1400, 1300);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        debugShowCheckedModeBanner: false,
        home: RepaintBoundary(
          key: chave,
          child: Container(
            color: CoresCrianca.cream,
            padding: const EdgeInsets.all(16),
            child: Wrap(
              spacing: 14,
              runSpacing: 14,
              children: [
                for (final i in Icone.values)
                  SizedBox(
                    width: 150,
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            FichaDeIcone(i, tamanho: 64),
                            const SizedBox(width: 6),
                            FichaDeIcone(i, tamanho: 36),
                            const SizedBox(width: 6),
                            IconeBurrow(i, tamanho: 18),
                          ],
                        ),
                        Text(i.name, style: const TextStyle(fontSize: 11)),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
    final ro =
        chave.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    await tester.runAsync(() async {
      final img = await ro.toImage(pixelRatio: 1);
      final png = await img.toByteData(format: ImageByteFormat.png);
      Directory(_saida).createSync(recursive: true);
      File('$_saida/icones.png').writeAsBytesSync(png!.buffer.asUint8List());
    });
  });
}
