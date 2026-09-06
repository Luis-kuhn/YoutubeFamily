import 'package:flutter/material.dart';

import '../kid/cores.dart';
import 'escala.dart';
import 'item_focavel.dart';

/// Um destino do rail.
class ItemDoRail {
  const ItemDoRail({
    required this.emoji,
    required this.rotulo,
    required this.aoTocar,
    this.ativo = false,
    this.foco,
  });

  final String emoji;
  final String rotulo;
  final VoidCallback aoTocar;
  final bool ativo;

  /// Deixa quem monta o rail pedir o foco para este item.
  ///
  /// Existe porque a tela só descobre se tem conteúdo DEPOIS de consultar o
  /// banco: `autofocus` decide no primeiro quadro, quando ainda não dá para
  /// saber se haverá prateleira para focar.
  final FocusNode? foco;
}

/// Navegação lateral — §11.6 adaptada à paisagem, §12.
///
/// Substitui a nav inferior. Em paisagem a altura é o recurso escasso: uma
/// barra embaixo comeria a faixa onde as prateleiras vivem. À esquerda ela
/// come largura, que sobra.
///
/// Fica num [FocusTraversalGroup] próprio para que o `→` a partir dele entre
/// no conteúdo, e o `→` no fim de uma prateleira não volte para cá.
class RailLateral extends StatefulWidget {
  const RailLateral({super.key, required this.itens});

  final List<ItemDoRail> itens;

  @override
  State<RailLateral> createState() => _RailLateralState();
}

class _RailLateralState extends State<RailLateral> {
  bool _aberto = false;

  @override
  Widget build(BuildContext context) {
    final escala = Escala.de(context);
    final itens = widget.itens;

    return FocusTraversalGroup(
      // Só ícone em repouso, rótulos quando o controle entra aqui.
      //
      // O rail fixo em 184px comia a tela num Fire Stick, por um menu que
      // quase não se usa. Este `Focus` não é focável nem entra na travessia:
      // existe só para saber se ALGUM item descendente está focado.
      child: Focus(
        canRequestFocus: false,
        skipTraversal: true,
        onFocusChange: (temFoco) {
          if (temFoco != _aberto) setState(() => _aberto = temFoco);
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          curve: Curves.easeOut,
          width: _aberto ? escala.larguraRailAberto : escala.larguraRail,
          margin: EdgeInsets.all(escala.espaco * 0.75),
          padding: EdgeInsets.symmetric(vertical: escala.espaco),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(28 * escala.fator),
            boxShadow: const [
              BoxShadow(
                color: Color(0x38786496),
                offset: Offset(0, 10),
                blurRadius: 24,
              ),
            ],
          ),
          // Rola em vez de estourar quando a altura encolhe.
          //
          // O teclado do sistema tira mais de metade da tela em paisagem, e
          // com `Column` fixa o rail estourava por baixo — visto no
          // emulador: "BOTTOM OVERFLOWED BY 170 PIXELS" enquanto se digitava
          // um link. Na TV nada disso acontece, mas o app é o mesmo no
          // celular deitado.
          child: SingleChildScrollView(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (var i = 0; i < itens.length; i++) ...[
                  if (i > 0) SizedBox(height: escala.espaco),
                  _ItemDoRail(item: itens[i], mostrarRotulo: _aberto),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ItemDoRail extends StatelessWidget {
  const _ItemDoRail({required this.item, required this.mostrarRotulo});

  final ItemDoRail item;
  final bool mostrarRotulo;

  @override
  Widget build(BuildContext context) {
    final escala = Escala.de(context);

    return ItemFocavel(
      aoAtivar: item.aoTocar,
      debugRotulo: 'rail-${item.rotulo}',
      focusNode: item.foco,
      construir: (context, focado, pressionado) {
        // Três estados distintos: ativo (a seção em que se está), focado
        // (para onde o controle aponta) e repouso. Na TV o foco precisa ser
        // inequívoco a três metros de distância.
        final cor = focado
            ? CoresCrianca.pinkDeep
            : item.ativo
            ? CoresCrianca.pink
            : Colors.transparent;

        return AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          padding: EdgeInsets.symmetric(
            horizontal: escala.espaco * 0.5,
            vertical: escala.espaco * 0.4,
          ),
          decoration: BoxDecoration(
            color: cor,
            borderRadius: BorderRadius.circular(999),
            border: Border.all(
              color: focado ? CoresCrianca.ink : Colors.transparent,
              width: 3,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(item.emoji, style: TextStyle(fontSize: escala.t(22))),
              if (mostrarRotulo) ...[
                SizedBox(width: escala.espaco * 0.5),
                Flexible(
                  child: Text(
                    item.rotulo,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: escala.t(13),
                      fontWeight: FontWeight.w800,
                      color: item.ativo || focado
                          ? CoresCrianca.ink
                          : CoresCrianca.inkSoft,
                    ),
                  ),
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}
