import 'package:flutter/material.dart';

import '../kid/cores.dart';
import 'escala.dart';
import 'icones.dart';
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
    this.cor = CoresCrianca.violeta,
    this.corDoIcone,
    this.icone,
    this.autofocus = false,
    this.focusNode,
    this.debugRotulo,
    this.compacto = false,
    this.crianca = false,
  });

  final String rotulo;
  final VoidCallback aoAtivar;
  final Color cor;

  /// Nula, a mesma do texto: creme no botão escuro, tinta no claro.
  final Color? corDoIcone;
  final Icone? icone;
  final bool autofocus;
  final FocusNode? focusNode;
  final String? debugRotulo;

  /// Versão menor, para as ações dentro de uma linha de vídeo.
  final bool compacto;

  /// Botão que a criança toca: altura mínima de [Escala.alvoDaCrianca],
  /// ícone e texto maiores.
  final bool crianca;

  @override
  Widget build(BuildContext context) {
    final escala = Escala.de(context);
    final corDoTexto = CoresCrianca.textoSobre(cor);
    final claro = cor.computeLuminance() > 0.8;

    return ItemFocavel(
      aoAtivar: aoAtivar,
      autofocus: autofocus,
      focusNode: focusNode,
      debugRotulo: debugRotulo ?? rotulo,
      construir: (context, focado, pressionado) {
        return AnimatedScale(
          duration: const Duration(milliseconds: 120),
          // Afunda um pouco no toque: a criança precisa ver que acertou.
          scale: focado ? 1.04 : (pressionado ? 0.96 : 1.0),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 120),
            padding: EdgeInsets.symmetric(
              horizontal: escala.espaco * (compacto ? 0.75 : 1.1),
              vertical: escala.espaco * (compacto ? 0.35 : 0.55),
            ),
            decoration: BoxDecoration(
              color: cor,
              borderRadius: BorderRadius.circular(999),
              // Botão claro ganha contorno em repouso: branco sobre os
              // cartões brancos da área de pais sumia, e só a sombra dizia
              // que ali havia um botão.
              border: Border.all(
                color: focado
                    ? CoresCrianca.coral
                    : claro
                    ? CoresCrianca.contorno
                    : Colors.transparent,
                width: focado ? 3 : 2,
              ),
              // O lábio de baixo, num tom mais fechado da própria cor.
              boxShadow: CoresCrianca.labio(
                claro ? CoresCrianca.contorno : CoresCrianca.fechado(cor),
                y: pressionado ? 1 : 4,
              ),
            ),
            // A altura mínima vai na linha, e não no container: assim o
            // ícone e o texto ficam centrados nela, e a largura continua a
            // do conteúdo.
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minHeight: crianca
                    ? escala.alvoDaCrianca - escala.espaco * 1.1 - 6
                    : 0,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (icone != null) ...[
                    IconeBurrow(
                      icone!,
                      cor:
                          corDoIcone ??
                          (claro ? CoresCrianca.violeta : corDoTexto),
                      tamanho: escala.t(
                        crianca
                            ? 28
                            : compacto
                            ? 17
                            : 22,
                      ),
                    ),
                    SizedBox(width: escala.espaco * 0.35),
                  ],
                  Text(
                    rotulo,
                    style: TextStyle(
                      fontSize: escala.t(
                        crianca
                            ? 17
                            : compacto
                            ? 12
                            : 14,
                      ),
                      fontWeight: FontWeight.w800,
                      color: claro ? CoresCrianca.violeta : corDoTexto,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
