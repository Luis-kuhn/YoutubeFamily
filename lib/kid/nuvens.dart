import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Nuvens de fundo — §10. Três nuvens brancas a 60% de opacidade, deslizando
/// devagar em velocidades diferentes. Puramente decorativas, sem interação:
/// `IgnorePointer` garante que nunca roubam toque de nada por baixo.
class Nuvens extends StatelessWidget {
  const Nuvens({super.key});

  @override
  Widget build(BuildContext context) {
    // As nuvens animam sem parar atrás de toda tela da criança. A fronteira
    // mantém esse repaint contínuo dentro da camada delas, em vez de arrastar
    // o Scaffold inteiro junto a cada quadro.
    return IgnorePointer(child: RepaintBoundary(child: _camada()));
  }

  Widget _camada() {
    return Stack(
      children: const [
        Positioned(
          top: 60,
          left: -20,
          child: _Nuvem(largura: 70, altura: 28, duracaoMs: 22000, indo: true),
        ),
        Positioned(
          top: 260,
          right: -30,
          child: _Nuvem(largura: 50, altura: 20, duracaoMs: 26000, indo: false),
        ),
        Positioned(
          top: 520,
          left: -24,
          child: _Nuvem(largura: 60, altura: 24, duracaoMs: 22000, indo: true),
        ),
      ],
    );
  }
}

class _Nuvem extends StatefulWidget {
  const _Nuvem({
    required this.largura,
    required this.altura,
    required this.duracaoMs,
    required this.indo,
  });

  final double largura;
  final double altura;
  final int duracaoMs;

  /// `drift` (true) desliza +30px e volta; `driftBack` (false) desliza
  /// −24px e volta — sentidos opostos para o fundo não parecer sincronizado.
  final bool indo;

  @override
  State<_Nuvem> createState() => _NuvemState();
}

class _NuvemState extends State<_Nuvem> with SingleTickerProviderStateMixin {
  late final AnimationController _controlador;

  @override
  void initState() {
    super.initState();
    _controlador = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: widget.duracaoMs),
    )..repeat();
  }

  @override
  void dispose() {
    _controlador.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final amplitude = widget.indo ? 30.0 : -24.0;
    return AnimatedBuilder(
      animation: _controlador,
      builder: (context, child) {
        // sin(t·π) para t em [0,1] reproduz exatamente o keyframe CSS
        // 0% → 0, 50% → pico, 100% → 0.
        final deslocamento = amplitude * math.sin(_controlador.value * math.pi);
        return Transform.translate(
          offset: Offset(deslocamento, 0),
          child: child,
        );
      },
      child: Opacity(
        opacity: 0.6,
        child: SizedBox(
          width: widget.largura,
          height: widget.altura,
          child: CustomPaint(painter: _PintorDeNuvem()),
        ),
      ),
    );
  }
}

/// Três círculos brancos sobrepostos, imitando o formato CSS original
/// (base + duas elevações).
class _PintorDeNuvem extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final tinta = Paint()..color = Colors.white;
    canvas.drawOval(Offset.zero & size, tinta);
    canvas.drawOval(
      Rect.fromLTWH(
        size.width * 0.15,
        -size.height * 0.55,
        size.width * 0.55,
        size.height * 1.55,
      ),
      tinta,
    );
    canvas.drawOval(
      Rect.fromLTWH(
        size.width * 0.48,
        -size.height * 0.35,
        size.width * 0.40,
        size.height * 1.20,
      ),
      tinta,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
