import 'package:flutter/material.dart';

import '../kid/cores.dart';
import '../l10n/idioma.dart';
import 'escala.dart';
import 'icones.dart';
import 'item_focavel.dart';

/// As línguas do app em bandeirinhas: a bandeira e o nome na própria língua
/// ("Español", "हिन्दी"), para cada um achar a sua sem ler a língua atual.
///
/// A escolhida fica cheia de violeta, com o visto; as outras, brancas com
/// contorno, como os botões claros da área dos pais. Cada uma é um
/// [ItemFocavel]: na TV o controle anda entre elas com as setas.
class EscolhaDeLingua extends StatelessWidget {
  const EscolhaDeLingua({
    super.key,
    required this.atual,
    required this.aoEscolher,
  });

  final Lingua atual;
  final ValueChanged<Lingua> aoEscolher;

  @override
  Widget build(BuildContext context) {
    final escala = Escala.de(context);
    return Wrap(
      spacing: escala.espaco * 0.5,
      runSpacing: escala.espaco * 0.5,
      children: [
        for (final lingua in Lingua.values)
          _Bandeirinha(
            lingua: lingua,
            escolhida: lingua == atual,
            aoAtivar: () => aoEscolher(lingua),
          ),
      ],
    );
  }
}

class _Bandeirinha extends StatelessWidget {
  const _Bandeirinha({
    required this.lingua,
    required this.escolhida,
    required this.aoAtivar,
  });

  final Lingua lingua;
  final bool escolhida;
  final VoidCallback aoAtivar;

  @override
  Widget build(BuildContext context) {
    final escala = Escala.de(context);
    final corDoTexto = escolhida ? CoresCrianca.fundo : CoresCrianca.violeta;

    return Semantics(
      container: true,
      selected: escolhida,
      child: ItemFocavel(
        debugRotulo: 'lingua-${lingua.codigo}',
        aoAtivar: aoAtivar,
        construir: (context, focado, pressionado) => AnimatedScale(
          duration: const Duration(milliseconds: 120),
          scale: focado ? 1.04 : (pressionado ? 0.96 : 1.0),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 140),
            padding: EdgeInsetsDirectional.fromSTEB(
              escala.espaco * 0.7,
              escala.espaco * 0.4,
              escala.espaco * (escolhida ? 0.6 : 0.9),
              escala.espaco * 0.4,
            ),
            decoration: BoxDecoration(
              color: escolhida ? CoresCrianca.violeta : Colors.white,
              borderRadius: BorderRadius.circular(999),
              // O anel coral é o dos outros botões: na TV é a única pista de
              // onde o controle está.
              border: Border.all(
                color: focado
                    ? CoresCrianca.coral
                    : escolhida
                    ? Colors.transparent
                    : CoresCrianca.contorno,
                width: focado ? 3 : 2,
              ),
              boxShadow: CoresCrianca.labio(
                escolhida
                    ? CoresCrianca.fechado(CoresCrianca.violeta)
                    : CoresCrianca.contorno,
                y: pressionado ? 1 : 4,
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                // A bandeira é um emoji: a fonte de emoji do sistema desenha.
                ExcludeSemantics(
                  child: Text(
                    lingua.bandeira,
                    style: TextStyle(fontSize: escala.t(22), height: 1.1),
                  ),
                ),
                SizedBox(width: escala.espaco * 0.4),
                Text(
                  lingua.nome,
                  // O nome na própria língua, que pode ter escrita própria:
                  // a fonte certa vem pela língua dele, não pela do app.
                  locale: lingua.locale,
                  style: TextStyle(
                    fontSize: escala.t(14),
                    fontWeight: FontWeight.w800,
                    color: corDoTexto,
                  ),
                ),
                if (escolhida) ...[
                  SizedBox(width: escala.espaco * 0.3),
                  IconeBurrow(
                    Icone.confirmar,
                    cor: corDoTexto,
                    tamanho: escala.t(18),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
