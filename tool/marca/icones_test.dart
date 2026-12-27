// Gera o ícone do app, o banner da Fire TV e os ícones de iOS e web a partir
// da marca (`lib/ui/marca.dart`) — a cabaninha creme sobre o violeta.
//
// Fica fora de `test/` para não rodar com o `flutter test` normal. Para gerar
// (só num Mac: usa a Roboto do SDK e o `sips`):
//
//     flutter test tool/marca/icones_test.dart
//     sh tool/marca/sem_alfa.sh
//
// Escreve direto nas pastas de recursos de `android/`, `ios/` e `web/`.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:safeyoutube/kid/cores.dart';
import 'package:safeyoutube/ui/marca.dart';

const _android = 'android/app/src/main/res';
const _ios = 'ios/Runner/Assets.xcassets/AppIcon.appiconset';

Future<void> _fonte(String familia, List<String> arquivos) async {
  final l = FontLoader(familia);
  for (final a in arquivos) {
    l.addFont(Future.value(ByteData.sublistView(File(a).readAsBytesSync())));
  }
  await l.load();
}

/// A cabaninha creme sobre o violeta da marca, com a altura do emblema em
/// [emblema] e o centro dele em [centro] (pixels da caixa).
Widget _cena({
  required Size caixa,
  required Offset centro,
  required double emblema,
  bool dobras = false,
  Widget? texto,
}) {
  final largura = emblema * Marca.proporcaoDoEmblema;
  return SizedBox.fromSize(
    size: caixa,
    child: Stack(
      clipBehavior: Clip.hardEdge,
      children: [
        Positioned.fill(
          child: dobras
              ? const CustomPaint(painter: PintorDoBanner())
              : const ColoredBox(color: CoresCrianca.violeta),
        ),
        Positioned(
          left: centro.dx - largura / 2,
          top: centro.dy - emblema / 2,
          child: Cabaninha(altura: emblema, escuro: true),
        ),
        ?texto,
      ],
    ),
  );
}

/// O ícone quadrado, igual ao da loja (512 lógicos).
Widget _iconeQuadrado() => _cena(
  caixa: const Size(512, 512),
  centro: const Offset(256, 262),
  emblema: 236,
);

/// A camada da frente do ícone adaptativo (108dp = 432 lógicos).
///
/// O lançador mostra só os 72dp do meio (e às vezes corta mais, num
/// círculo), então a cabaninha cabe nos 66dp centrais; o violeta sangra até
/// a borda para nenhuma máscara achar um canto vazio.
Widget _frenteAdaptativa() => _cena(
  caixa: const Size(432, 432),
  centro: const Offset(216, 220),
  emblema: 150,
);

/// O banner da Fire TV e do Android TV (320×180dp = 640×360 lógicos): o
/// banner ilustrado da marca, o mesmo da abertura.
Widget _banner() => const SizedBox(
  width: 640,
  height: 360,
  child: Image(
    image: AssetImage('assets/cenarios/abertura.jpg'),
    fit: BoxFit.cover,
    alignment: Alignment.bottomCenter,
  ),
);

/// Cantos arredondados para os ícones de Android antigo (antes do 8), que
/// não recortam nada sozinhos.
Widget _arredondado(Widget filho) =>
    ClipRRect(borderRadius: BorderRadius.circular(512 * 0.2), child: filho);

void main() {
  final chave = GlobalKey();

  setUpAll(() async {
    final sdk =
        '${Platform.environment['FLUTTER_ROOT'] ?? '/opt/homebrew/share/flutter'}'
        '/bin/cache/artifacts/material_fonts';
    await _fonte('Roboto', ['$sdk/Roboto-Black.ttf']);
  });

  Future<void> gravar(
    WidgetTester tester,
    Widget desenho,
    Size logico,
    Map<String, double> saidas,
  ) async {
    tester.view.physicalSize = logico;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: DefaultTextStyle(
          style: const TextStyle(fontFamily: 'Roboto'),
          child: Center(
            child: RepaintBoundary(key: chave, child: desenho),
          ),
        ),
      ),
    );
    // Emblema e nome são imagens: decodificar antes de fotografar.
    await tester.runAsync(() async {
      for (final e in find.byType(Image).evaluate()) {
        await precacheImage((e.widget as Image).image, e);
      }
    });
    await tester.pump();
    await tester.runAsync(() async {
      final ro =
          chave.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      for (final MapEntry(key: caminho, value: largura) in saidas.entries) {
        final img = await ro.toImage(pixelRatio: largura / logico.width);
        final png = await img.toByteData(format: ui.ImageByteFormat.png);
        File(caminho)
          ..createSync(recursive: true)
          ..writeAsBytesSync(png!.buffer.asUint8List());
      }
    });
  }

  testWidgets('android: ícone legado', (tester) async {
    await gravar(tester, _arredondado(_iconeQuadrado()), const Size(512, 512), {
      '$_android/mipmap-mdpi/ic_launcher.png': 48,
      '$_android/mipmap-hdpi/ic_launcher.png': 72,
      '$_android/mipmap-xhdpi/ic_launcher.png': 96,
      '$_android/mipmap-xxhdpi/ic_launcher.png': 144,
      '$_android/mipmap-xxxhdpi/ic_launcher.png': 192,
    });
  });

  testWidgets('android: ícone adaptativo', (tester) async {
    await gravar(tester, _frenteAdaptativa(), const Size(432, 432), {
      '$_android/mipmap-mdpi/ic_launcher_art.png': 108,
      '$_android/mipmap-hdpi/ic_launcher_art.png': 162,
      '$_android/mipmap-xhdpi/ic_launcher_art.png': 216,
      '$_android/mipmap-xxhdpi/ic_launcher_art.png': 324,
      '$_android/mipmap-xxxhdpi/ic_launcher_art.png': 432,
    });
  });

  testWidgets('android: banner da TV', (tester) async {
    await gravar(tester, _banner(), const Size(640, 360), {
      '$_android/drawable-xhdpi/banner.png': 640,
      '$_android/drawable-xxhdpi/banner.png': 960,
      '$_android/drawable-xxxhdpi/banner.png': 1280,
    });
  });

  testWidgets('ios e web', (tester) async {
    final ios = <String, double>{
      for (final (lado, escalas) in const [
        (20.0, [1, 2, 3]),
        (29.0, [1, 2, 3]),
        (40.0, [1, 2, 3]),
        (60.0, [2, 3]),
        (76.0, [1, 2]),
        (83.5, [2]),
        (1024.0, [1]),
      ])
        for (final e in escalas)
          '$_ios/Icon-App-${_nome(lado)}x${_nome(lado)}@${e}x.png': lado * e,
    };
    await gravar(tester, _iconeQuadrado(), const Size(512, 512), {
      ...ios,
      'web/favicon.png': 16,
      'web/icons/Icon-192.png': 192,
      'web/icons/Icon-512.png': 512,
      'web/icons/Icon-maskable-192.png': 192,
      'web/icons/Icon-maskable-512.png': 512,
    });
  });
}

String _nome(double lado) =>
    lado == lado.roundToDouble() ? lado.toInt().toString() : lado.toString();
