import 'package:flutter/material.dart';

import '../kid/cores.dart';
import 'escala.dart';
import 'icones.dart';
import 'item_focavel.dart';

/// Uma aba: ícone, nome e quantas coisas esperam o pai lá dentro.
class Aba {
  const Aba({required this.icone, required this.rotulo, this.pendentes = 0});

  final Icone icone;
  final String rotulo;

  /// O número na bolinha coral. Zero, sem bolinha.
  final int pendentes;
}

/// A fileira de abas do topo da área dos pais.
///
/// A área dos pais era uma tela só, com onze atalhos no alto e a lista de
/// vídeos inteira embaixo, e um "Ajustes" que misturava PIN, Google Drive,
/// controle do tablet e galeria. Ninguém sabia o que morava em cada lugar.
/// Agora cada assunto tem a sua aba, sempre à vista e sempre com o nome.
///
/// As abas dividem a largura em partes iguais, como um seletor segmentado:
/// no celular deitado cabem as cinco sem rolar, e na TV o controle anda
/// nelas da esquerda para a direita. Trocar de aba é com OK, nunca só com o
/// foco: passar por uma aba a caminho de outra não pode mudar a tela.
class BarraDeAbas extends StatelessWidget {
  const BarraDeAbas({
    super.key,
    required this.abas,
    required this.atual,
    required this.aoEscolher,
    this.compacta = false,
  });

  final List<Aba> abas;
  final int atual;
  final ValueChanged<int> aoEscolher;

  /// A barra de dentro de uma aba (as listas da aba Vídeos): menor e sobre
  /// lavanda, para não se confundir com a de cima.
  final bool compacta;

  @override
  Widget build(BuildContext context) {
    final escala = Escala.de(context);
    final vao = escala.espaco * 0.25;

    return Container(
      padding: EdgeInsets.all(vao),
      decoration: BoxDecoration(
        color: compacta ? CoresCrianca.tintaLavanda : Colors.white,
        borderRadius: BorderRadius.circular(999),
        border: compacta
            ? Border.all(color: CoresCrianca.bordaSuave, width: 1.5)
            : null,
        boxShadow: compacta ? null : CoresCrianca.sombra(y: 4, opacidade: 0.1),
      ),
      child: FocusTraversalGroup(
        child: Row(
          children: [
            for (var i = 0; i < abas.length; i++) ...[
              if (i > 0) SizedBox(width: vao),
              Expanded(
                child: _BotaoDeAba(
                  aba: abas[i],
                  escolhida: i == atual,
                  compacta: compacta,
                  aoAtivar: () => aoEscolher(i),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _BotaoDeAba extends StatelessWidget {
  const _BotaoDeAba({
    required this.aba,
    required this.escolhida,
    required this.aoAtivar,
    this.compacta = false,
  });

  final Aba aba;
  final bool escolhida;
  final VoidCallback aoAtivar;
  final bool compacta;

  @override
  Widget build(BuildContext context) {
    final escala = Escala.de(context);
    final corDoTexto = escolhida ? CoresCrianca.fundo : CoresCrianca.ink;

    return Semantics(
      container: true,
      selected: escolhida,
      child: ItemFocavel(
        debugRotulo: 'aba-${aba.rotulo}',
        aoAtivar: aoAtivar,
        construir: (context, focado, pressionado) => AnimatedContainer(
          duration: const Duration(milliseconds: 140),
          padding: EdgeInsets.symmetric(
            horizontal: escala.espaco * 0.5,
            vertical: escala.espaco * (compacta ? 0.35 : 0.5),
          ),
          decoration: BoxDecoration(
            color: escolhida
                ? CoresCrianca.violeta
                : focado || pressionado
                ? CoresCrianca.tintaLavanda
                : Colors.transparent,
            borderRadius: BorderRadius.circular(999),
            // O anel coral é o mesmo dos botões: na TV é a única pista de
            // onde o controle está.
            border: Border.all(
              color: focado ? CoresCrianca.coral : Colors.transparent,
              width: 3,
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              IconeBurrow(
                aba.icone,
                tamanho: escala.t(compacta ? 17 : 20),
                cor: escolhida ? CoresCrianca.fundo : CoresCrianca.violeta,
              ),
              SizedBox(width: escala.espaco * 0.35),
              // Encolhe em vez de cortar: "Sincronizar" inteiro num
              // celular pequeno vale mais que o tamanho igual ao das outras.
              Flexible(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    aba.rotulo,
                    maxLines: 1,
                    style: TextStyle(
                      fontWeight: FontWeight.w900,
                      fontSize: escala.t(compacta ? 12.5 : 14),
                      color: corDoTexto,
                    ),
                  ),
                ),
              ),
              if (aba.pendentes > 0) ...[
                SizedBox(width: escala.espaco * 0.3),
                _Bolinha(aba.pendentes),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Quantas coisas esperam o pai naquela aba.
class _Bolinha extends StatelessWidget {
  const _Bolinha(this.numero);

  final int numero;

  @override
  Widget build(BuildContext context) {
    final escala = Escala.de(context);
    final lado = escala.t(20);
    return Container(
      constraints: BoxConstraints(minWidth: lado, minHeight: lado),
      padding: EdgeInsets.symmetric(horizontal: escala.espaco * 0.25),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: CoresCrianca.coral,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        numero > 99 ? '99+' : '$numero',
        style: TextStyle(
          fontWeight: FontWeight.w900,
          fontSize: escala.t(11),
          height: 1,
          color: Colors.white,
        ),
      ),
    );
  }
}
