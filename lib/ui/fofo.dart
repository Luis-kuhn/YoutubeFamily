import 'package:flutter/material.dart';

import '../kid/cores.dart';

/// O acabamento "fofo" das telas da criança: peça cheia com degradê de cima
/// para baixo, borda grossa, um aro branco opcional por fora, a beirada de
/// baixo num tom mais fechado (o relevo que faz parecer apertável) e um
/// brilho no alto, como um botão de bala.
///
/// É o mesmo desenho das telas de referência (`arte/`): pílulas de seção,
/// Buscar, bolhas de perfil, selos de seção, o play dos cards.
class Fofo extends StatelessWidget {
  const Fofo({
    super.key,
    required this.cor,
    required this.labio,
    this.child,
    this.corClara,
    this.borda,
    this.larguraDaBorda = 0,
    this.aro,
    this.larguraDoAro = 0,
    this.alturaDoLabio = 4,
    this.raio,
    this.circulo = false,
    this.brilho = true,
    this.padding,
    this.width,
    this.height,
    this.alignment,
  });

  /// O fundo, na parte de baixo do degradê.
  final Color cor;

  /// O fundo no alto do degradê. Nulo, um tom mais claro de [cor].
  final Color? corClara;
  final Color? borda;
  final double larguraDaBorda;

  /// O aro de fora (branco, nas referências).
  final Color? aro;
  final double larguraDoAro;
  final Color labio;
  final double alturaDoLabio;

  /// Nulo e sem [circulo], pílula.
  final double? raio;
  final bool circulo;
  final bool brilho;
  final EdgeInsetsGeometry? padding;
  final double? width;
  final double? height;

  /// Nulo, centraliza quando a peça tem tamanho fixo e se ajusta ao
  /// conteúdo quando não tem.
  final AlignmentGeometry? alignment;
  final Widget? child;

  static Color clarear(Color cor, [double quanto = 0.12]) {
    final hsl = HSLColor.fromColor(cor);
    return hsl
        .withLightness((hsl.lightness + quanto).clamp(0.0, 1.0))
        .toColor();
  }

  @override
  Widget build(BuildContext context) {
    final forma = circulo ? BoxShape.circle : BoxShape.rectangle;
    BorderRadius? cantos(double recuo) => circulo
        ? null
        : BorderRadius.circular(
            ((raio ?? 999) - recuo).clamp(0.0, double.infinity),
          );
    final relevo = [
      BoxShadow(color: labio, offset: Offset(0, alturaDoLabio)),
      // Uma sombra bem leve embaixo de tudo: a peça "pousa" no fundo.
      BoxShadow(
        color: CoresCrianca.violeta.withValues(alpha: 0.10),
        offset: Offset(0, alturaDoLabio + 3),
        blurRadius: 8,
      ),
    ];

    Widget miolo = Container(
      padding: padding,
      alignment:
          alignment ??
          (width != null || height != null ? Alignment.center : null),
      decoration: BoxDecoration(
        shape: forma,
        borderRadius: cantos(larguraDoAro),
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [corClara ?? clarear(cor), cor],
        ),
        border: borda == null || larguraDaBorda == 0
            ? null
            : Border.all(color: borda!, width: larguraDaBorda),
        boxShadow: aro == null ? relevo : null,
      ),
      child: child,
    );

    if (brilho) {
      miolo = Stack(
        alignment: Alignment.center,
        children: [
          miolo,
          Positioned.fill(
            child: IgnorePointer(
              child: LayoutBuilder(
                builder: (context, r) {
                  final w = r.maxWidth, h = r.maxHeight;
                  // Um reflexo oval no alto, como em bala de goma.
                  final topo = circulo ? h * 0.1 : larguraDaBorda + h * 0.08;
                  final lado = circulo ? w * 0.24 : w * 0.08 + h * 0.2;
                  final alto = circulo ? h * 0.2 : h * 0.3;
                  return Stack(
                    children: [
                      Positioned(
                        top: topo,
                        left: lado,
                        right: lado,
                        height: alto,
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.all(
                              Radius.elliptical(w, alto),
                            ),
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                Colors.white.withValues(alpha: 0.38),
                                Colors.white.withValues(alpha: 0.0),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
        ],
      );
    }

    if (aro == null) {
      return SizedBox(width: width, height: height, child: miolo);
    }
    return Container(
      width: width,
      height: height,
      padding: EdgeInsets.all(larguraDoAro),
      decoration: BoxDecoration(
        shape: forma,
        borderRadius: cantos(0),
        color: aro,
        boxShadow: relevo,
      ),
      child: miolo,
    );
  }
}

/// Texto de adesivo: contorno branco grosso e uma sombra violeta leve, como
/// o "Quem vai assistir hoje?" da referência.
class TextoAdesivo extends StatelessWidget {
  const TextoAdesivo(
    this.texto, {
    super.key,
    required this.style,
    this.contorno = 6,
    this.textAlign,
  });

  final String texto;
  final TextStyle style;
  final double contorno;
  final TextAlign? textAlign;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        ExcludeSemantics(
          child: Text(
            texto,
            textAlign: textAlign,
            style: TextStyle(
              fontSize: style.fontSize,
              fontWeight: style.fontWeight,
              fontFamily: style.fontFamily,
              height: style.height,
              letterSpacing: style.letterSpacing,
              foreground: Paint()
                ..style = PaintingStyle.stroke
                ..strokeWidth = contorno * 2
                ..strokeJoin = StrokeJoin.round
                ..color = Colors.white,
              shadows: [
                Shadow(
                  color: CoresCrianca.violeta.withValues(alpha: 0.22),
                  offset: Offset(0, contorno * 0.5),
                  blurRadius: contorno,
                ),
              ],
            ),
          ),
        ),
        Text(texto, textAlign: textAlign, style: style),
      ],
    );
  }
}

/// A estrelinha amarela de adesivo, com contorno branco — o enfeite do
/// perfil e do card em foco.
class EstrelaAdesivo extends StatelessWidget {
  const EstrelaAdesivo({super.key, required this.tamanho});

  final double tamanho;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: SizedBox(
        width: tamanho,
        height: tamanho,
        child: Stack(
          alignment: Alignment.center,
          children: [
            Icon(
              Icons.star_rounded,
              size: tamanho,
              color: Colors.white,
              shadows: [
                Shadow(
                  color: CoresCrianca.violeta.withValues(alpha: 0.25),
                  offset: Offset(0, tamanho * 0.05),
                  blurRadius: tamanho * 0.1,
                ),
              ],
            ),
            ShaderMask(
              shaderCallback: (r) => const LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0xFFFFE477), Color(0xFFFFC21F)],
              ).createShader(r),
              child: Icon(
                Icons.star_rounded,
                size: tamanho * 0.72,
                color: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A folhinha verde de adesivo, que acompanha a estrela no perfil.
class FolhaAdesivo extends StatelessWidget {
  const FolhaAdesivo({super.key, required this.tamanho});

  final double tamanho;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: Container(
        width: tamanho,
        height: tamanho,
        alignment: Alignment.center,
        decoration: const BoxDecoration(
          color: Colors.white,
          shape: BoxShape.circle,
        ),
        child: Transform.rotate(
          angle: -0.5,
          child: Icon(
            Icons.eco_rounded,
            size: tamanho * 0.72,
            color: const Color(0xFF5FBF7A),
          ),
        ),
      ),
    );
  }
}
