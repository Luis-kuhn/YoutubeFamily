import 'package:flutter/material.dart';

import '../kid/cores.dart';
import 'escala.dart';
import 'item_focavel.dart';

/// Botão de pílula operável por controle — §12.
///
/// Existe porque a área de pais usava `GestureDetector` cru e `FilledButton`:
/// o primeiro **não é focável**, então num Fire Stick o controle nunca
/// chegava em "Aprovar"/"Bloquear" e era literalmente impossível liberar um
/// vídeo. Medido no aparelho, não deduzido.
///
/// O anel de foco é grosso de propósito: na TV ele é a única indicação de
/// onde se está, a três metros de distância.
class BotaoFocavel extends StatelessWidget {
  const BotaoFocavel({
    super.key,
    required this.rotulo,
    required this.aoAtivar,
    this.cor = CoresCrianca.pinkDeep,
    this.icone,
    this.autofocus = false,
    this.focusNode,
    this.debugRotulo,
    this.compacto = false,
  });

  final String rotulo;
  final VoidCallback aoAtivar;
  final Color cor;
  final String? icone;
  final bool autofocus;
  final FocusNode? focusNode;
  final String? debugRotulo;

  /// Versão menor, para as ações dentro de uma linha de vídeo.
  final bool compacto;

  @override
  Widget build(BuildContext context) {
    final escala = Escala.de(context);

    return ItemFocavel(
      aoAtivar: aoAtivar,
      autofocus: autofocus,
      focusNode: focusNode,
      debugRotulo: debugRotulo ?? rotulo,
      construir: (context, focado, pressionado) {
        return AnimatedScale(
          duration: const Duration(milliseconds: 120),
          scale: focado ? 1.06 : 1.0,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 120),
            padding: EdgeInsets.symmetric(
              horizontal: escala.espaco * (compacto ? 0.75 : 1.1),
              vertical: escala.espaco * (compacto ? 0.35 : 0.55),
            ),
            decoration: BoxDecoration(
              color: cor,
              borderRadius: BorderRadius.circular(999),
              border: Border.all(
                color: focado ? CoresCrianca.ink : Colors.transparent,
                width: 3,
              ),
              boxShadow: CoresCrianca.sombra(
                y: pressionado ? 2 : 5,
                opacidade: focado ? 0.26 : 0.12,
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (icone != null) ...[
                  Text(
                    icone!,
                    style: TextStyle(fontSize: escala.t(compacto ? 13 : 16)),
                  ),
                  SizedBox(width: escala.espaco * 0.35),
                ],
                Text(
                  rotulo,
                  style: TextStyle(
                    fontSize: escala.t(compacto ? 12 : 14),
                    fontWeight: FontWeight.w800,
                    color: CoresCrianca.ink,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
