import 'package:flutter/material.dart';

import '../dados/banco.dart';
import '../l10n/idioma.dart';
import '../ui/escala.dart';
import 'cores.dart';
import 'temas.dart';
import 'video_card.dart';

/// Uma fileira horizontal de vídeos, com título — estilo YouTube TV.
///
/// Usa `SingleChildScrollView + Row`, não `ListView.builder`: a travessia
/// direcional do Flutter só enxerga nós que existem na árvore de foco. Num
/// `ListView` preguiçoso, os cards fora da viewport não são construídos, e
/// a seta `→` no último card visível não acha para onde ir — a navegação
/// trava na borda. O catálogo aprovado de uma família cabe em memória sem
/// custo perceptível; se algum dia uma coleção passar de ~100 itens, vale
/// revisitar com `cacheExtent`.
class Prateleira extends StatelessWidget {
  const Prateleira({
    super.key,
    required this.titulo,
    this.icone,
    required this.videos,
    required this.onAbrir,
    this.indiceDeCor = 0,
    this.autofocusNoPrimeiro = false,
    this.recuo = 0,
    this.voltaram = const {},
    this.ondeParou = const {},
  });

  final String titulo;

  /// A ficha à esquerda do título — o desenho da categoria.
  final Widget? icone;
  final List<Video> videos;

  /// Recebe a fileira inteira e o índice tocado — não só o vídeo — porque a
  /// reprodução avança sozinha pelos vizinhos dessa mesma fileira quando um
  /// vídeo termina (§7.2, camada 4: "a fila do próximo vem do nosso banco").
  final void Function(List<Video> fila, int indice) onAbrir;

  /// Índice usado para o ciclo de cores — cada prateleira começa numa cor
  /// diferente, para o conjunto não parecer uma sequência mecânica.
  final int indiceDeCor;

  /// Só a primeira prateleira da tela deve ativar isto — um autofocus por
  /// rota.
  final bool autofocusNoPrimeiro;

  /// Margem à esquerda do título e do primeiro card. Fica dentro da
  /// rolagem, e não num `Padding` por fora, para os cards passarem por
  /// baixo dela ao rolar e encostarem na borda da tela, como no YouTube.
  final double recuo;

  /// Ids que voltaram do rodízio nesta semana — ganham o "Voltou!".
  final Set<String> voltaram;

  /// Segundos onde cada vídeo parou — só o "Continuar assistindo" passa.
  final Map<String, int> ondeParou;

  @override
  Widget build(BuildContext context) {
    if (videos.isEmpty) return const SizedBox.shrink();
    final escala = Escala.de(context);

    return FocusTraversalGroup(
      child: Padding(
        padding: EdgeInsets.only(bottom: escala.espaco * 0.6),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: EdgeInsetsDirectional.only(
                start: recuo + escala.espaco * 0.2,
                bottom: escala.espaco * 0.2,
              ),
              child: PlaquinhaDoTitulo(
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (icone != null) ...[
                      icone!,
                      SizedBox(width: escala.espaco * 0.5),
                    ],
                    Flexible(
                      child: Text(
                        titulo,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontWeight: FontWeight.w900,
                          fontSize: escala.t(21),
                          color: CoresCrianca.violeta,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            // Folga em cima e embaixo dentro da rolagem: o card focado cresce
            // 6% e sobe 5px, e sem ela a borda de foco e a sombra saíam
            // cortadas pela própria fileira.
            SizedBox(
              height: escala.alturaPrateleira + escala.espaco * 0.9,
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: EdgeInsets.fromLTRB(
                  recuo + escala.espaco * 0.2,
                  escala.espaco * 0.45,
                  recuo + escala.espaco * 0.2,
                  escala.espaco * 0.45,
                ),
                child: Row(
                  children: [
                    for (var i = 0; i < videos.length; i++) ...[
                      VideoCardCrianca(
                        video: videos[i],
                        corFundo: CoresCrianca.pastel(indiceDeCor + i),
                        autofocus: autofocusNoPrimeiro && i == 0,
                        selo: voltaram.contains(videos[i].id)
                            ? context.textos.homeSeloVoltou
                            : null,
                        ondeParouSeg: ondeParou[videos[i].id],
                        onTocar: () => onAbrir(videos, i),
                      ),
                      if (i != videos.length - 1)
                        SizedBox(width: escala.espaco * 0.75),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
