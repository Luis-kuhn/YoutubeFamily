// Gera os cenários de fundo das telas a partir das artes de referência em
// `arte/`, e grava em `assets/cenarios/`:
//
// - `seletor.jpg`  fundo da escolha de perfil (urso, raposa, borboleta…);
// - `home.jpg`     fundo da home (borboleta, ursinho, passarinho…);
// - `abertura.jpg` o banner inteiro, como está na arte.
//
// As artes de tela vêm com a interface desenhada por cima (logo, botões,
// cards). Aqui essa interface é apagada — cada linha do retângulo vira a
// transição suave entre as cores das bordas dele — e o app desenha a
// interface de verdade no lugar. Depois a arte é estendida para cima até
// 16:9 com o céu do topo, para caber na TV sem cortar os bichinhos dos
// lados: em telas mais largas, o app corta essa faixa de céu.
//
//     flutter test tool/marca/cenarios_test.dart
//
// Precisa do `sips` (macOS) para converter para JPEG.
import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';

const _destino = 'assets/cenarios';
final _rascunho = Directory.systemTemp.createTempSync('cenarios');

class _Img {
  _Img(this.w, this.h, this.px);
  final int w, h;
  final Uint8List px;

  int i(int x, int y) => (y * w + x) * 4;
}

Future<_Img> _ler(String caminho) async {
  final codec = await ui.instantiateImageCodec(File(caminho).readAsBytesSync());
  final img = (await codec.getNextFrame()).image;
  final d = await img.toByteData(format: ui.ImageByteFormat.rawStraightRgba);
  return _Img(
    img.width,
    img.height,
    Uint8List.fromList(d!.buffer.asUint8List()),
  );
}

/// Média de um bloco, para a borda não herdar um brilho ou confete isolado.
List<double> _media(_Img m, int x0, int x1, int y0, int y1) {
  final s = [0.0, 0.0, 0.0];
  var n = 0;
  for (var y = math.max(0, y0); y < math.min(m.h, y1); y++) {
    for (var x = math.max(0, x0); x < math.min(m.w, x1); x++) {
      final i = m.i(x, y);
      s[0] += m.px[i];
      s[1] += m.px[i + 1];
      s[2] += m.px[i + 2];
      n++;
    }
  }
  return [for (final v in s) v / n];
}

/// Apaga o retângulo: cada linha vira o degradê entre as bordas esquerda e
/// direita; um borrão vertical tira o "listrado" entre linhas; e as bordas
/// de cima e de baixo se costuram na arte que continua ali.
void _apagar(
  _Img m,
  int x0,
  int y0,
  int x1,
  int y1, {
  bool costurarEmbaixo = true,
}) {
  const bloco = 10, raio = 24, lado = 40, costura = 48;
  final w = x1 - x0, h = y1 - y0;
  final a = Float64List(w * h * 3);
  for (var y = y0; y < y1; y++) {
    final esq = _media(m, x0 - bloco, x0, y - bloco, y + bloco);
    final dir = _media(m, x1, x1 + bloco, y - bloco, y + bloco);
    for (var x = x0; x < x1; x++) {
      final t = (x - x0) / (w - 1);
      for (var c = 0; c < 3; c++) {
        a[((y - y0) * w + x - x0) * 3 + c] = esq[c] + (dir[c] - esq[c]) * t;
      }
    }
  }
  // Linhas de fora, para a costura (antes de mexer em qualquer pixel).
  List<int>? linha(int y) => (y < 0 || y >= m.h)
      ? null
      : [
          for (var x = x0; x < x1; x++)
            for (var c = 0; c < 3; c++) m.px[m.i(x, y) + c],
        ];
  final acima = linha(y0 - 1);
  final abaixo = costurarEmbaixo ? linha(y1) : null;

  for (var x = x0; x < x1; x++) {
    // Perto dos lados o borrão some, para casar com a arte de fora.
    final pesoDoBorrao = math.min(1.0, math.min(x - x0, x1 - 1 - x) / lado);
    for (var y = y0; y < y1; y++) {
      final ya = math.max(y0, y - raio), yb = math.min(y1, y + raio + 1);
      for (var c = 0; c < 3; c++) {
        var soma = 0.0;
        for (var k = ya; k < yb; k++) {
          soma += a[((k - y0) * w + x - x0) * 3 + c];
        }
        final cru = a[((y - y0) * w + x - x0) * 3 + c];
        var v = cru + (soma / (yb - ya) - cru) * pesoDoBorrao;
        final k = (x - x0) * 3 + c;
        if (acima != null && y - y0 < costura) {
          final t = (y - y0) / costura;
          v = acima[k] + (v - acima[k]) * t;
        }
        if (abaixo != null && y1 - 1 - y < costura) {
          final t = (y1 - 1 - y) / costura;
          v = abaixo[k] + (v - abaixo[k]) * t;
        }
        m.px[m.i(x, y) + c] = v.round().clamp(0, 255);
      }
    }
  }
}

/// Estende para cima até 16:9 com o céu do topo, borrado na horizontal para
/// uma nuvem encostada na borda não virar uma listra.
_Img _estender(_Img m) {
  final alto = (m.w * 9 / 16).round();
  final extra = alto - m.h;
  if (extra <= 0) return m;
  const amostra = 6, raio = 320, costura = 120;

  final topo = [for (var x = 0; x < m.w; x++) _media(m, x, x + 1, 0, amostra)];
  final ceu = List.generate(m.w, (x) {
    final a = math.max(0, x - raio), b = math.min(m.w, x + raio + 1);
    final s = [0.0, 0.0, 0.0];
    for (var k = a; k < b; k++) {
      for (var c = 0; c < 3; c++) {
        s[c] += topo[k][c];
      }
    }
    return [for (final v in s) v / (b - a)];
  });

  final novo = _Img(m.w, alto, Uint8List(m.w * alto * 4));
  for (var y = 0; y < alto; y++) {
    for (var x = 0; x < m.w; x++) {
      final o = novo.i(x, y);
      novo.px[o + 3] = 255;
      if (y < extra) {
        for (var c = 0; c < 3; c++) {
          novo.px[o + c] = ceu[x][c].round();
        }
        continue;
      }
      final yo = y - extra;
      final i = m.i(x, yo);
      // Costura: as primeiras linhas da arte se misturam com o céu liso.
      final t = math.min(1.0, yo / costura);
      for (var c = 0; c < 3; c++) {
        novo.px[o + c] = (ceu[x][c] + (m.px[i + c] - ceu[x][c]) * t).round();
      }
    }
  }
  return novo;
}

Future<void> _gravar(_Img m, String nome) async {
  final buffer = await ui.ImmutableBuffer.fromUint8List(m.px);
  final descritor = ui.ImageDescriptor.raw(
    buffer,
    width: m.w,
    height: m.h,
    pixelFormat: ui.PixelFormat.rgba8888,
  );
  // 1920 de largura: a TV em 1080p; o app decodifica menor no celular.
  final codec = await descritor.instantiateCodec(
    targetWidth: 1920,
    targetHeight: (1920 * m.h / m.w).round(),
  );
  final img = (await codec.getNextFrame()).image;
  final png = await img.toByteData(format: ui.ImageByteFormat.png);
  final temp = File('${_rascunho.path}/$nome.png')
    ..writeAsBytesSync(png!.buffer.asUint8List());
  final r = Process.runSync('sips', [
    '-s', 'format', 'jpeg', //
    '-s', 'formatOptions', '86',
    temp.path,
    '--out', '$_destino/$nome.jpg',
  ]);
  expect(r.exitCode, 0, reason: '${r.stderr}');
  // ignore: avoid_print
  print('$nome.jpg ${img.width}x${img.height}');
}

/// Retângulos da arte de 2986×1280 que têm interface desenhada.
const _interfaceDoSeletor = [
  (1003, 160, 1962, 395), // logo, entre as duas nuvens
  (896, 395, 2069, 1190), // título, perfis e nomes
];
const _interfaceDaHome = [
  (213, 0, 2884, 256), // barra do topo (e a nuvem colada nela)
  (222, 256, 1915, 1280), // títulos e cards
];

void main() {
  test('gera os cenários', () async {
    Directory(_destino).createSync(recursive: true);
    await TestWidgetsFlutterBinding.ensureInitialized().runAsync(() async {
      final seletor = await _ler('arte/1797562291079.jpg');
      for (final (a, b, c, d) in _interfaceDoSeletor) {
        _apagar(seletor, a, b, c, d);
      }
      await _gravar(_estender(seletor), 'seletor');

      final home = await _ler('arte/1797562003996.jpg');
      // A barra não se costura embaixo: ali começa o outro recorte, que se
      // costura nela depois de ela já estar limpa.
      final (a, b, c, d) = _interfaceDaHome[0];
      _apagar(home, a, b, c, d, costurarEmbaixo: false);
      final (e, f, g, h) = _interfaceDaHome[1];
      _apagar(home, e, f, g, h);
      await _gravar(_estender(home), 'home');

      await _gravar(
        _estender(await _ler('arte/1797561995740.jpg')),
        'abertura',
      );
    });
  });
}
