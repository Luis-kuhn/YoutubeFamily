import 'package:flutter/material.dart';

/// Coelhinho mascote — §10.
///
/// Mesma ilustração em toda a área da criança, para criar identidade.
/// Formas portadas ponto a ponto do SVG do protótipo Next.js irmão
/// (`components/kid/Mascot.tsx`, viewBox 100×100), redesenhadas como
/// `CustomPainter` — sem depender de um pacote de SVG só para uma peça.
class Mascote extends StatelessWidget {
  const Mascote({super.key, this.tamanho = 64});

  final double tamanho;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: tamanho,
      height: tamanho,
      child: CustomPaint(painter: _PintorDoMascote()),
    );
  }
}

class _PintorDoMascote extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final escala = size.width / 100;
    canvas.save();
    canvas.scale(escala);

    void oval(double cx, double cy, double rx, double ry, Color cor) {
      canvas.drawOval(
        Rect.fromCenter(center: Offset(cx, cy), width: rx * 2, height: ry * 2),
        Paint()..color = cor,
      );
    }

    // Orelhas — exterior rosa claro, interior rosa forte.
    oval(35, 18, 9, 22, const Color(0xFFFFD6E1));
    oval(35, 18, 5, 16, const Color(0xFFFF9FB8));
    oval(63, 14, 9, 22, const Color(0xFFFFD6E1));
    oval(63, 14, 5, 16, const Color(0xFFFF9FB8));

    // Cabeça.
    oval(50, 55, 34, 34, const Color(0xFFFFF3F6));

    // Olhos com brilho.
    oval(38, 52, 4.5, 4.5, const Color(0xFF4A4458));
    oval(62, 52, 4.5, 4.5, const Color(0xFF4A4458));
    oval(39.5, 50.5, 1.3, 1.3, Colors.white);
    oval(63.5, 50.5, 1.3, 1.3, Colors.white);

    // Bochechas e focinho.
    oval(30, 63, 5, 3.4, const Color(0xFFFFC2D1));
    oval(70, 63, 5, 3.4, const Color(0xFFFFC2D1));
    oval(50, 60, 4, 3, const Color(0xFFFF8FAE));

    // Boca — curva simples.
    final boca = Path()
      ..moveTo(46, 66)
      ..quadraticBezierTo(50, 71, 54, 66);
    canvas.drawPath(
      boca,
      Paint()
        ..color = const Color(0xFF4A4458)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.2
        ..strokeCap = StrokeCap.round,
    );

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Balanço contínuo do mascote — animação `bob` da §10: sobe 8px e gira
/// −2°→2°, em ciclo de 2,6s. Autocontido: qualquer tela que precise do
/// mascote animado só envolve com este widget.
class MascoteAnimado extends StatefulWidget {
  const MascoteAnimado({super.key, this.tamanho = 64});

  final double tamanho;

  @override
  State<MascoteAnimado> createState() => _MascoteAnimadoState();
}

class _MascoteAnimadoState extends State<MascoteAnimado>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controlador;

  @override
  void initState() {
    super.initState();
    _controlador = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2600),
    )..repeat();
  }

  @override
  void dispose() {
    _controlador.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // `RepaintBoundary` por fora: a animação não para nunca, e sem a
    // fronteira cada quadro dela repintava até a fronteira mais próxima — a
    // rota inteira, com todos os cards e miniaturas da home, 60x/s. No Fire
    // Stick isso é o que deixava a home engasgando parada.
    return RepaintBoundary(child: _animado());
  }

  Widget _animado() {
    return AnimatedBuilder(
      animation: _controlador,
      builder: (context, child) {
        // ease-in-out em torno do centro do ciclo, como o keyframe CSS
        // 0%/100% parado, 50% no pico.
        final t = (1 - (2 * _controlador.value - 1).abs());
        final curva = Curves.easeInOut.transform(t);
        final subida = -8.0 * curva;
        final anguloGraus = -2 + 4 * curva; // -2deg -> 2deg -> -2deg
        return Transform.translate(
          offset: Offset(0, subida),
          child: Transform.rotate(
            angle: anguloGraus * 3.14159265 / 180,
            child: child,
          ),
        );
      },
      child: Mascote(tamanho: widget.tamanho),
    );
  }
}
