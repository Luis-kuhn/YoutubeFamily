import 'package:flutter/material.dart';

import '../dados/banco.dart';
import '../ui/escala.dart';
import '../ui/item_focavel.dart';
import 'cores.dart';

/// Card de vídeo do modo criança — §10 e §11.2.
///
/// Raio 22px, sombra sólida deslocada, selo de duração no canto superior
/// esquerdo, badge de play circular no canto inferior direito.
///
/// Construído sobre [ItemFocavel]: no toque reage a pressionar, no
/// controle remoto reage a foco — ambos levam ao mesmo `onTocar`. Largura
/// vem de [Escala.larguraCard], nunca fixa: é o que faz o mesmo card caber
/// certo no celular deitado e na TV.
class VideoCardCrianca extends StatelessWidget {
  const VideoCardCrianca({
    super.key,
    required this.video,
    required this.onTocar,
    this.corFundo,
    this.autofocus = false,
  });

  final Video video;
  final VoidCallback onTocar;
  final Color? corFundo;
  final bool autofocus;

  String _duracaoFormatada(int segundos) {
    final m = segundos ~/ 60;
    final s = (segundos % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  @override
  Widget build(BuildContext context) {
    final escala = Escala.de(context);
    final cor = corFundo ?? CoresCrianca.sky;
    final largura = escala.larguraCard;

    return ItemFocavel(
      autofocus: autofocus,
      aoAtivar: onTocar,
      construir: (context, focado, pressionado) {
        final elevado = focado || pressionado;
        final corBorda = focado
            ? CoresCrianca.pinkDeep
            : pressionado
            ? CoresCrianca.sunDeep
            : Colors.transparent;

        return AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          curve: Curves.easeOut,
          width: largura,
          transform: Matrix4.identity()
            ..translateByDouble(0.0, elevado ? -5.0 : 0.0, 0.0, 1.0)
            ..rotateZ(pressionado ? -1 * 3.14159265 / 180 : 0)
            ..scaleByDouble(focado ? 1.06 : 1.0, focado ? 1.06 : 1.0, 1.0, 1.0),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(escala.raio),
            border: Border.all(color: corBorda, width: focado ? 4 : 3),
            boxShadow: CoresCrianca.sombra(
              y: focado ? 10 : 6,
              opacidade: focado ? 0.24 : 0.13,
            ),
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              AspectRatio(
                aspectRatio: 16 / 9,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Container(color: cor),
                    Image.network(
                      video.thumbUrl,
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) => const SizedBox.shrink(),
                      loadingBuilder: (context, child, progresso) =>
                          progresso == null ? child : const SizedBox.shrink(),
                    ),
                    if (video.duracaoSeg != null)
                      Positioned(
                        top: 8,
                        left: 8,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: CoresCrianca.ink.withValues(alpha: 0.75),
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            _duracaoFormatada(video.duracaoSeg!),
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: escala.t(10),
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ),
                    Positioned(
                      bottom: 8,
                      right: 8,
                      child: Container(
                        width: escala.t(32),
                        height: escala.t(32),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.9),
                          shape: BoxShape.circle,
                        ),
                        child: Center(
                          child: Text(
                            '▶️',
                            style: TextStyle(fontSize: escala.t(14)),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: EdgeInsets.fromLTRB(
                  escala.espaco * 0.75,
                  escala.espaco * 0.6,
                  escala.espaco * 0.75,
                  escala.espaco * 0.6,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      video.titulo,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: escala.t(13),
                        height: 1.25,
                        color: CoresCrianca.ink,
                      ),
                    ),
                    if (video.canalTitulo != null &&
                        video.canalTitulo!.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(top: 2),
                        child: Text(
                          video.canalTitulo!,
                          style: TextStyle(
                            fontSize: escala.t(11),
                            fontWeight: FontWeight.w700,
                            color: CoresCrianca.inkSoft,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
