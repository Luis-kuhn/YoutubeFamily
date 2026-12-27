// Recorta a marca da arte original (`arte/`) e grava as peças que o app usa
// em `assets/marca/`:
//
// - `cabaninha.png`        o emblema colorido, para fundo claro;
// - `cabaninha_creme.png`  o mesmo emblema com o pano violeta em creme, para
//                          fundo violeta (a abertura, o banner);
// - `nome.png`             o wordmark "Burrow" em violeta;
// - `nome_creme.png`       o wordmark em creme;
// - `logo_adesivo.png`     emblema + nome com contorno branco e sombra, o
//                          "adesivo" das telas claras;
// - `cabaninha_adesivo.png` só o emblema, no mesmo estilo.
//
// A fonte é `arte/1797561076497.png` (logo horizontal sobre transparente).
// Rodar de novo só quando a arte mudar:
//
//     flutter test tool/marca/arte_test.dart
//
// Fica fora de `test/` para não rodar com o `flutter test` normal.
import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';

const _origem = 'arte/1797561076497.png';
const _destino = 'assets/marca';

/// Altura final das peças, em pixels: dá ~4x no maior uso (a abertura na TV).
const _alturaFinal = 384;

const _violeta = (78, 59, 184);
const _lavanda = (168, 156, 250);
const _creme = (255, 249, 239);

class _Pixels {
  _Pixels(this.largura, this.altura, this.rgba);
  final int largura, altura;
  final Uint8List rgba;

  int alfa(int x, int y) => rgba[(y * largura + x) * 4 + 3];
}

Future<_Pixels> _ler(String caminho) async {
  final codec = await ui.instantiateImageCodec(File(caminho).readAsBytesSync());
  final imagem = (await codec.getNextFrame()).image;
  final dados = await imagem.toByteData(
    format: ui.ImageByteFormat.rawStraightRgba,
  );
  return _Pixels(imagem.width, imagem.height, dados!.buffer.asUint8List());
}

/// Caixa dos pixels visíveis dentro das colunas [x0, x1).
(int, int, int, int) _caixa(_Pixels p, int x0, int x1) {
  var l = x1, t = p.altura, r = x0, b = 0;
  for (var y = 0; y < p.altura; y++) {
    for (var x = x0; x < x1; x++) {
      if (p.alfa(x, y) > 8) {
        l = math.min(l, x);
        r = math.max(r, x + 1);
        t = math.min(t, y);
        b = math.max(b, y + 1);
      }
    }
  }
  return (l, t, r, b);
}

/// O primeiro vão largo de colunas vazias depois do emblema: é onde o
/// emblema acaba e o nome começa.
int _vao(_Pixels p, int inicio) {
  var vazias = 0;
  var dentro = false;
  for (var x = inicio; x < p.largura; x++) {
    var cheia = false;
    for (var y = 0; y < p.altura; y++) {
      if (p.alfa(x, y) > 8) {
        cheia = true;
        break;
      }
    }
    if (cheia) {
      if (dentro && vazias > p.largura * 0.02) return x - vazias ~/ 2;
      dentro = true;
      vazias = 0;
    } else if (dentro) {
      vazias++;
    }
  }
  throw StateError('não achei o vão entre o emblema e o nome');
}

/// Troca o violeta por creme, mantendo a lavanda e as bordas suaves: cada
/// pixel azulado é projetado na reta violeta→lavanda, e a ponta violeta da
/// reta vira creme.
Uint8List _emCreme(Uint8List rgba) {
  final saida = Uint8List.fromList(rgba);
  final dv = (
    _lavanda.$1 - _violeta.$1,
    _lavanda.$2 - _violeta.$2,
    _lavanda.$3 - _violeta.$3,
  );
  final norma = dv.$1 * dv.$1 + dv.$2 * dv.$2 + dv.$3 * dv.$3;
  for (var i = 0; i < saida.length; i += 4) {
    final r = saida[i], g = saida[i + 1], b = saida[i + 2];
    // Só os azulados: coral e amarelo passam intactos.
    if (b < r + 25 || b < g + 25) continue;
    var t =
        ((r - _violeta.$1) * dv.$1 +
            (g - _violeta.$2) * dv.$2 +
            (b - _violeta.$3) * dv.$3) /
        norma;
    t = t.clamp(0.0, 1.0);
    if (t >= 0.98) continue;
    saida[i] = (_creme.$1 + (_lavanda.$1 - _creme.$1) * t).round();
    saida[i + 1] = (_creme.$2 + (_lavanda.$2 - _creme.$2) * t).round();
    saida[i + 2] = (_creme.$3 + (_lavanda.$3 - _creme.$3) * t).round();
  }
  return saida;
}

Future<void> _gravar(
  _Pixels p,
  (int, int, int, int) caixa,
  String nome, {
  bool creme = false,
}) async {
  final (l, t, r, b) = caixa;
  final w = r - l, h = b - t;
  final recorte = Uint8List(w * h * 4);
  for (var y = 0; y < h; y++) {
    final de = ((t + y) * p.largura + l) * 4;
    recorte.setRange(y * w * 4, (y + 1) * w * 4, p.rgba, de);
  }
  final pixels = creme ? _emCreme(recorte) : recorte;

  final buffer = await ui.ImmutableBuffer.fromUint8List(pixels);
  final descritor = ui.ImageDescriptor.raw(
    buffer,
    width: w,
    height: h,
    pixelFormat: ui.PixelFormat.rgba8888,
  );
  final escala = _alturaFinal / h;
  final codec = await descritor.instantiateCodec(
    targetWidth: (w * escala).round(),
    targetHeight: _alturaFinal,
  );
  final imagem = (await codec.getNextFrame()).image;
  final png = await imagem.toByteData(format: ui.ImageByteFormat.png);
  File('$_destino/$nome').writeAsBytesSync(png!.buffer.asUint8List());
  // ignore: avoid_print
  print('$nome ${imagem.width}x${imagem.height}');
}

/// O "adesivo": a peça com um contorno branco grosso e arredondado em volta
/// e uma sombra violeta suave embaixo, como nas telas de referência.
Future<void> _gravarAdesivo(
  _Pixels p,
  (int, int, int, int) caixa,
  String nome,
) async {
  final (l, t, r, b) = caixa;
  final alto = b - t;
  final borda = (alto * 0.075).round();
  final queda = (alto * 0.035).round();
  final margem = borda + queda + borda;
  final w = r - l + margem * 2, h = alto + margem * 2;

  // Alfa da peça na tela nova.
  final alfa = Float64List(w * h);
  for (var y = 0; y < alto; y++) {
    for (var x = 0; x < r - l; x++) {
      alfa[(y + margem) * w + x + margem] = p.alfa(x + l, y + t) / 255;
    }
  }

  // Distância até a peça (chanfro 3-4, duas passadas): o contorno é tudo
  // que está a menos de [borda] dela, com a beirada suavizada.
  const inf = 1e9;
  final d = Float64List(w * h);
  for (var i = 0; i < d.length; i++) {
    d[i] = alfa[i] > 0.5 ? 0 : inf;
  }
  double ler(int x, int y) =>
      (x < 0 || y < 0 || x >= w || y >= h) ? inf : d[y * w + x];
  for (var y = 0; y < h; y++) {
    for (var x = 0; x < w; x++) {
      final i = y * w + x;
      d[i] = [
        d[i],
        ler(x - 1, y) + 3,
        ler(x, y - 1) + 3,
        ler(x - 1, y - 1) + 4,
        ler(x + 1, y - 1) + 4,
      ].reduce(math.min);
    }
  }
  for (var y = h - 1; y >= 0; y--) {
    for (var x = w - 1; x >= 0; x--) {
      final i = y * w + x;
      d[i] = [
        d[i],
        ler(x + 1, y) + 3,
        ler(x, y + 1) + 3,
        ler(x + 1, y + 1) + 4,
        ler(x - 1, y + 1) + 4,
      ].reduce(math.min);
    }
  }
  final contorno = Float64List(w * h);
  for (var i = 0; i < d.length; i++) {
    contorno[i] = ((borda - d[i] / 3) + 0.5).clamp(0.0, 1.0);
  }

  // Sombra: o contorno, descido e borrado (duas passadas de caixa).
  var sombra = Float64List(w * h);
  for (var y = 0; y < h; y++) {
    for (var x = 0; x < w; x++) {
      final yo = y - queda;
      if (yo >= 0) sombra[y * w + x] = contorno[yo * w + x];
    }
  }
  final raio = math.max(1, (alto * 0.03).round());
  for (var passada = 0; passada < 2; passada++) {
    final h1 = Float64List(w * h);
    for (var y = 0; y < h; y++) {
      var soma = 0.0;
      for (var x = -raio; x < w + raio; x++) {
        if (x + raio < w) soma += sombra[y * w + x + raio];
        if (x - raio - 1 >= 0) soma -= sombra[y * w + x - raio - 1];
        if (x >= 0 && x < w) h1[y * w + x] = soma / (2 * raio + 1);
      }
    }
    final v1 = Float64List(w * h);
    for (var x = 0; x < w; x++) {
      var soma = 0.0;
      for (var y = -raio; y < h + raio; y++) {
        if (y + raio < h) soma += h1[(y + raio) * w + x];
        if (y - raio - 1 >= 0) soma -= h1[(y - raio - 1) * w + x];
        if (y >= 0 && y < h) v1[y * w + x] = soma / (2 * raio + 1);
      }
    }
    sombra = v1;
  }

  // Composição: sombra, contorno branco e a peça por cima.
  final px = Uint8List(w * h * 4);
  for (var y = 0; y < h; y++) {
    for (var x = 0; x < w; x++) {
      final i = y * w + x;
      var cr = 78.0, cg = 59.0, cb = 184.0, ca = sombra[i] * 0.22;
      void sobre(double r2, double g2, double b2, double a2) {
        final na = a2 + ca * (1 - a2);
        if (na <= 0) return;
        cr = (r2 * a2 + cr * ca * (1 - a2)) / na;
        cg = (g2 * a2 + cg * ca * (1 - a2)) / na;
        cb = (b2 * a2 + cb * ca * (1 - a2)) / na;
        ca = na;
      }

      sobre(255, 255, 255, contorno[i]);
      final xo = x - margem, yo = y - margem;
      if (xo >= 0 && yo >= 0 && xo < r - l && yo < alto) {
        final o = ((yo + t) * p.largura + xo + l) * 4;
        sobre(
          p.rgba[o].toDouble(),
          p.rgba[o + 1].toDouble(),
          p.rgba[o + 2].toDouble(),
          p.rgba[o + 3] / 255,
        );
      }
      px[i * 4] = cr.round();
      px[i * 4 + 1] = cg.round();
      px[i * 4 + 2] = cb.round();
      px[i * 4 + 3] = (ca * 255).round();
    }
  }
  final copia = _Pixels(w, h, px);
  await _gravar(copia, (0, 0, w, h), nome);
}

void main() {
  test('recorta a marca', () async {
    Directory(_destino).createSync(recursive: true);
    await TestWidgetsFlutterBinding.ensureInitialized().runAsync(() async {
      final p = await _ler(_origem);
      expect(p.alfa(0, 0), 0, reason: 'a arte precisa de fundo transparente');

      final tudo = _caixa(p, 0, p.largura);
      final corte = _vao(p, tudo.$1);
      final emblema = _caixa(p, 0, corte);
      final nome = _caixa(p, corte, p.largura);

      await _gravar(p, emblema, 'cabaninha.png');
      await _gravar(p, emblema, 'cabaninha_creme.png', creme: true);
      await _gravar(p, nome, 'nome.png');
      await _gravar(p, nome, 'nome_creme.png', creme: true);
      await _gravarAdesivo(p, tudo, 'logo_adesivo.png');
      await _gravarAdesivo(p, emblema, 'cabaninha_adesivo.png');
    });
  });
}
