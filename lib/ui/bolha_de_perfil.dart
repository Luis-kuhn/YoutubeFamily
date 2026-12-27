import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../kid/cores.dart';
import 'escala.dart';
import 'fofo.dart';
import 'item_focavel.dart';

/// O botão de perfil da tela "Quem vai assistir hoje?": uma bala redonda e
/// brilhante, com aro grosso, a beirada de baixo mais escura e o nome numa
/// pílula embaixo — o desenho da referência (`arte/`).
///
/// No foco cresce um pouco e ganha um anel amarelo por fora, com folga: a
/// três metros da TV é a única indicação de onde se está, e o amarelo não se
/// confunde com o coral do perfil nem com o violeta dos pais.
class BolhaDePerfil extends StatelessWidget {
  const BolhaDePerfil({
    super.key,
    required this.aoAtivar,
    this.aoSegurar,
    required this.cor,
    required this.aro,
    required this.larguraDoAro,
    required this.labio,
    required this.centro,
    required this.rotulo,
    required this.corDoRotulo,
    required this.corDaPilula,
    this.enfeite = false,
    this.autofocus = false,
    this.debugRotulo,
    this.anelDeSegurar,
  });

  final VoidCallback aoAtivar;

  /// Segurar o dedo na bolha (ver [ItemFocavel.aoSegurar]).
  final VoidCallback? aoSegurar;

  /// O miolo da bala.
  final Color cor;
  final Color aro;
  final double larguraDoAro;
  final Color labio;
  final Widget centro;
  final String rotulo;
  final Color corDoRotulo;

  /// A cor-base da pílula do nome: o fundo sai bem clarinho dela, a borda e
  /// a beirada um pouco mais fortes.
  final Color corDaPilula;

  /// A estrelinha e a folha no canto — nos perfis das crianças.
  final bool enfeite;
  final bool autofocus;
  final String? debugRotulo;

  /// De 0 a 1: o anel que se enche em volta da bala enquanto o dedo segura
  /// (a "Trava rápida" no cadeado dos Pais). Nulo, não há anel.
  final ValueListenable<double>? anelDeSegurar;

  static const _duracao = Duration(milliseconds: 140);

  @override
  Widget build(BuildContext context) {
    final escala = Escala.de(context);
    final diametro = escala.t(124);

    return ItemFocavel(
      debugRotulo: debugRotulo ?? rotulo,
      autofocus: autofocus,
      aoAtivar: aoAtivar,
      aoSegurar: aoSegurar,
      construir: (context, focado, pressionado) {
        final labioAgora = pressionado ? 2.0 : 7.0;
        return AnimatedScale(
          duration: _duracao,
          curve: Curves.easeOut,
          scale: focado ? 1.06 : 1.0,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CustomPaint(
                foregroundPainter: anelDeSegurar == null
                    ? null
                    : _PintorDoAnel(anelDeSegurar!),
                child: AnimatedContainer(
                  duration: _duracao,
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: focado
                          ? CoresCrianca.amarelo
                          : CoresCrianca.amarelo.withValues(alpha: 0),
                      width: 5,
                    ),
                  ),
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      AnimatedSlide(
                        duration: _duracao,
                        offset: Offset(0, pressionado ? 0.03 : 0),
                        child: Fofo(
                          circulo: true,
                          width: diametro,
                          height: diametro + 0,
                          cor: cor,
                          aro: aro,
                          larguraDoAro: larguraDoAro,
                          labio: labio,
                          alturaDoLabio: labioAgora,
                          child: centro,
                        ),
                      ),
                      if (enfeite) ...[
                        PositionedDirectional(
                          end: -diametro * 0.02,
                          top: -diametro * 0.06,
                          child: EstrelaAdesivo(tamanho: diametro * 0.3),
                        ),
                        PositionedDirectional(
                          end: -diametro * 0.1,
                          top: diametro * 0.18,
                          child: FolhaAdesivo(tamanho: diametro * 0.2),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              SizedBox(height: escala.espaco * 0.55),
              Fofo(
                cor: Color.lerp(Colors.white, corDaPilula, 0.10)!,
                corClara: Colors.white,
                borda: Color.lerp(Colors.white, corDaPilula, 0.32),
                larguraDaBorda: 2,
                labio: Color.lerp(Colors.white, corDaPilula, 0.42)!,
                alturaDoLabio: 4,
                padding: EdgeInsets.symmetric(
                  horizontal: escala.espaco * 1.5,
                  vertical: escala.espaco * 0.3,
                ),
                child: ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: diametro * 1.2),
                  child: Text(
                    rotulo,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: escala.t(18),
                      color: corDoRotulo,
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

/// O anel da "Trava rápida": um arco violeta que dá a volta na bala em um
/// segundo de dedo no lugar. Começa calado: um toque rápido, que só abre a
/// porta dos pais, não chega a pintar nada.
class _PintorDoAnel extends CustomPainter {
  _PintorDoAnel(this.progresso) : super(repaint: progresso);

  final ValueListenable<double> progresso;

  /// O quanto do segundo passa sem anel nenhum.
  static const _silencio = 0.15;

  @override
  void paint(Canvas canvas, Size size) {
    final v = progresso.value;
    if (v <= _silencio) return;
    final fracao = ((v - _silencio) / (1 - _silencio)).clamp(0.0, 1.0);
    const grossura = 7.0;
    final centro = size.center(Offset.zero);
    final raio = size.shortestSide / 2 - grossura / 2;
    final circulo = Rect.fromCircle(center: centro, radius: raio);
    canvas.drawCircle(
      centro,
      raio,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = grossura
        ..color = CoresCrianca.lavanda.withValues(alpha: 0.45),
    );
    canvas.drawArc(
      circulo,
      -math.pi / 2,
      2 * math.pi * fracao,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = grossura
        ..strokeCap = StrokeCap.round
        ..color = CoresCrianca.violeta,
    );
  }

  @override
  bool shouldRepaint(_PintorDoAnel antigo) => antigo.progresso != progresso;
}
