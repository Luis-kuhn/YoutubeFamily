import 'package:flutter/material.dart';

import '../dados/banco.dart';
import '../ui/escala.dart';
import 'cores.dart';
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
    required this.videos,
    required this.onAbrir,
    this.indiceDeCor = 0,
    this.autofocusNoPrimeiro = false,
  });

  final String titulo;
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

  @override
  Widget build(BuildContext context) {
    if (videos.isEmpty) return const SizedBox.shrink();
    final escala = Escala.de(context);

    return FocusTraversalGroup(
      child: Padding(
        padding: EdgeInsets.only(bottom: escala.espaco * 1.4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: EdgeInsets.only(bottom: escala.espaco * 0.6),
              child: Text(
                titulo,
                style: TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: escala.t(19),
                  color: CoresCrianca.ink,
                ),
              ),
            ),
            SizedBox(
              height: escala.alturaPrateleira,
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: EdgeInsets.symmetric(horizontal: escala.espaco * 0.2),
                child: Row(
                  children: [
                    for (var i = 0; i < videos.length; i++) ...[
                      VideoCardCrianca(
                        video: videos[i],
                        corFundo: CoresCrianca.pastel(indiceDeCor + i),
                        autofocus: autofocusNoPrimeiro && i == 0,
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
