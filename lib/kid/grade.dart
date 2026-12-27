import 'package:flutter/material.dart';

import '../dados/banco.dart';
import '../ui/escala.dart';
import 'cores.dart';
import 'temas.dart';
import 'video_card.dart';

/// Uma grade de vídeos com título — a forma de mostrar um conjunto que não
/// tem dono.
///
/// A [Prateleira] existe para conjuntos curtos e com identidade: "continuar
/// assistindo", uma categoria. Já o resto do catálogo — todo vídeo aprovado
/// que ninguém pôs numa coleção — cresce sem limite, e numa fileira
/// horizontal isso vira uma fita de dezenas de cards saindo pela direita:
/// o que está no fim só se alcança segurando `→`, e não há como saber
/// quanto ainda falta. Em grade o mesmo conjunto cabe na tela, e o
/// número de colunas sai da largura disponível em vez de ser fixado aqui.
///
/// Usa `Wrap`, não `GridView.builder`, pelo mesmo motivo documentado na
/// [Prateleira]: a travessia direcional só enxerga nós que existem na
/// árvore de foco, e num grid preguiçoso a seta na borda da viewport não
/// acha vizinho e a navegação trava.
///
/// Cada card entra com altura fixa em [Escala.alturaPrateleira] — a mesma
/// que a prateleira já reserva — para as linhas ficarem alinhadas mesmo
/// quando um título ocupa duas linhas e o vizinho só uma.
class GradeDeVideos extends StatelessWidget {
  const GradeDeVideos({
    super.key,
    required this.titulo,
    this.icone,
    required this.videos,
    required this.onAbrir,
    this.indiceDeCor = 0,
    this.autofocusNoPrimeiro = false,
    this.recuo = 0,
  });

  final String titulo;

  /// A ficha à esquerda do título — o desenho da categoria.
  final Widget? icone;
  final List<Video> videos;

  /// Mesma assinatura da [Prateleira]: a reprodução avança sozinha pelos
  /// vizinhos do conjunto de onde o vídeo saiu (§7.2, camada 4), então quem
  /// abre precisa entregar a fila inteira, não só o vídeo tocado.
  final void Function(List<Video> fila, int indice) onAbrir;

  final int indiceDeCor;

  /// No máximo uma seção da rota deve ativar isto.
  final bool autofocusNoPrimeiro;

  /// Margem dos dois lados, a mesma da [Prateleira].
  final double recuo;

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
              padding: EdgeInsetsDirectional.only(
                start: recuo + escala.espaco * 0.2,
                bottom: escala.espaco * 0.6,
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
            Padding(
              padding: EdgeInsets.symmetric(
                horizontal: recuo + escala.espaco * 0.2,
              ),
              child: Wrap(
                spacing: escala.espaco * 0.75,
                runSpacing: escala.espaco * 0.9,
                children: [
                  for (var i = 0; i < videos.length; i++)
                    VideoCardCrianca(
                      video: videos[i],
                      altura: escala.alturaPrateleira,
                      corFundo: CoresCrianca.pastel(indiceDeCor + i),
                      autofocus: autofocusNoPrimeiro && i == 0,
                      onTocar: () => onAbrir(videos, i),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
