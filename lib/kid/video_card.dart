import 'package:flutter/material.dart';

import '../dados/banco.dart';
import '../ui/escala.dart';
import '../ui/fofo.dart';
import '../ui/item_focavel.dart';
import '../ui/icones.dart';
import 'cores.dart';

/// Card de vídeo do modo criança — §10 e §11.2.
///
/// Card branco de cantos bem arredondados, miniatura 16:9 recuada dentro
/// dele, duração numa pílula violeta no canto superior esquerdo, play
/// amarelo no inferior direito e, nos vídeos começados, a barra coral do
/// quanto já foi visto. O foco é uma borda coral — sem sombra pesada.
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
    this.altura,
    this.selo,
    this.ondeParouSeg,
  });

  /// Onde o vídeo parou, em segundos — vira a barra coral na base da
  /// miniatura. `null` = vídeo não começado, sem barra.
  final int? ondeParouSeg;

  final Video video;

  /// Etiqueta no canto superior direito da miniatura — hoje só o
  /// "Voltou!" do rodízio, com a ficha de atualizar. `null` = nenhuma.
  final String? selo;
  final VoidCallback onTocar;
  final Color? corFundo;
  final bool autofocus;

  /// Altura fixa, para quem precisa de cards do mesmo tamanho — a grade,
  /// onde linhas de alturas diferentes ficam com o fundo picotado. Fica
  /// aqui dentro, e não num `SizedBox` por fora, de propósito: a largura
  /// anima no [AnimatedContainer], e uma altura imposta de fora muda no
  /// mesmo quadro em que a largura ainda está a meio caminho — a miniatura
  /// 16:9 (que segue a largura) fica alta demais para a caixa e o Column
  /// estoura enquanto a animação corre. Dentro do mesmo container, as duas
  /// andam juntas.
  final double? altura;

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

    // Pixels físicos da miniatura: é nesse tamanho que ela é decodificada.
    // Sem isto o JPEG do YouTube (até 1280×720 no `maxresdefault`) virava
    // bitmap cheio em memória para cada card — e a home constrói todos de
    // uma vez (ver [Prateleira]), num Fire Stick 32-bit com pouca RAM.
    final larguraDecodificada =
        (largura * MediaQuery.devicePixelRatioOf(context) * 1.06).ceil();

    // Cada card na sua própria camada: o realce de foco anima por 150 ms a
    // cada seta do controle, e sem a fronteira isso repintava a prateleira
    // inteira junto.
    return RepaintBoundary(
      child: _focavel(larguraDecodificada, cor, escala, largura),
    );
  }

  Widget _focavel(
    int larguraDecodificada,
    Color cor,
    Escala escala,
    double largura,
  ) {
    return ItemFocavel(
      autofocus: autofocus,
      aoAtivar: onTocar,
      construir: (context, focado, pressionado) {
        final corBorda = focado
            ? CoresCrianca.coral
            : pressionado
            ? CoresCrianca.lavanda
            : const Color(0xFFC9BFF7);
        final corDoLabio = focado
            ? const Color(0xFFE8573F)
            : const Color(0xFFB4A7F4);
        final recuo = escala.t(8);
        final raioDaMiniatura = escala.raio * 0.68;
        final duracao = video.duracaoSeg;
        final parou = ondeParouSeg;
        final progresso = (parou != null && duracao != null && duracao > 0)
            ? (parou / duracao).clamp(0.0, 1.0)
            : null;

        final cartao = AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          curve: Curves.easeOut,
          width: largura,
          height: altura,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(escala.raio),
            border: Border.all(color: corBorda, width: focado ? 4 : 3),
            // A beirada de baixo, na cor da borda: o relevo de "botão".
            boxShadow: [
              BoxShadow(
                color: corDoLabio,
                offset: Offset(0, pressionado ? 1 : 5),
              ),
              BoxShadow(
                color: CoresCrianca.violeta.withValues(alpha: 0.10),
                offset: const Offset(0, 8),
                blurRadius: 10,
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: EdgeInsets.fromLTRB(recuo, recuo, recuo, 0),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(raioDaMiniatura),
                  child: AspectRatio(
                    aspectRatio: 16 / 9,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        Container(color: cor),
                        Image.network(
                          video.thumbUrl,
                          fit: BoxFit.cover,
                          cacheWidth: larguraDecodificada,
                          errorBuilder: (_, _, _) => const SizedBox.shrink(),
                          loadingBuilder: (context, child, progresso) =>
                              progresso == null
                              ? child
                              : const SizedBox.shrink(),
                        ),
                        // No canto, para não cobrir o rosto de ninguém.
                        if (duracao != null)
                          PositionedDirectional(
                            top: escala.t(7),
                            start: escala.t(7),
                            child: _Pilula(
                              cor: CoresCrianca.violeta,
                              child: Text(
                                _duracaoFormatada(duracao),
                                style: TextStyle(
                                  color: CoresCrianca.fundo,
                                  fontSize: escala.t(11),
                                  fontWeight: FontWeight.w800,
                                  fontFeatures: const [
                                    FontFeature.tabularFigures(),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        if (selo != null)
                          PositionedDirectional(
                            top: escala.t(7),
                            end: escala.t(7),
                            child: _Pilula(
                              cor: CoresCrianca.amarelo,
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  IconeBurrow(
                                    Icone.atualizar,
                                    tamanho: escala.t(13),
                                    cor: CoresCrianca.violeta,
                                  ),
                                  SizedBox(width: escala.t(3)),
                                  Text(
                                    selo!,
                                    style: TextStyle(
                                      color: CoresCrianca.violeta,
                                      fontSize: escala.t(10.5),
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        // Só um selo: o card inteiro é o alvo do toque.
                        // Grande e amarelo para dizer "isto toca" a quem
                        // ainda não lê.
                        PositionedDirectional(
                          bottom: escala.t(8),
                          end: escala.t(8),
                          child: Fofo(
                            circulo: true,
                            width: escala.t(38),
                            height: escala.t(38),
                            cor: const Color(0xFFFFC21F),
                            corClara: const Color(0xFFFFE477),
                            labio: const Color(0xFFE5A400),
                            alturaDoLabio: 2.5,
                            child: Padding(
                              padding: EdgeInsets.only(left: escala.t(2)),
                              child: IconeBurrow(
                                Icone.play,
                                tamanho: escala.t(26),
                                cor: CoresCrianca.violeta,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              if (progresso != null)
                Padding(
                  padding: EdgeInsets.fromLTRB(
                    recuo + escala.t(2),
                    escala.t(7),
                    recuo + escala.t(2),
                    0,
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(999),
                    child: SizedBox(
                      width: double.infinity,
                      height: escala.t(5),
                      child: ColoredBox(
                        color: const Color(0xFFDCD5FA),
                        // O tempo do vídeo corre da esquerda para a direita
                        // em qualquer língua, como no player.
                        child: FractionallySizedBox(
                          alignment: Alignment.centerLeft,
                          widthFactor: progresso,
                          child: const ColoredBox(color: CoresCrianca.coral),
                        ),
                      ),
                    ),
                  ),
                ),
              Padding(
                padding: EdgeInsetsDirectional.fromSTEB(
                  recuo + escala.t(2),
                  escala.espaco * 0.45,
                  recuo,
                  escala.espaco * 0.55,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      video.titulo,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: escala.t(14),
                        height: 1.22,
                        color: CoresCrianca.ink,
                      ),
                    ),
                    if (video.canalTitulo != null &&
                        video.canalTitulo!.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(top: 2),
                        child: Text(
                          video.canalTitulo!,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: escala.t(12),
                            fontWeight: FontWeight.w700,
                            color: const Color(0xFF7A6CC4),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        );

        return AnimatedScale(
          duration: const Duration(milliseconds: 150),
          curve: Curves.easeOut,
          scale: focado ? 1.04 : 1.0,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              cartao,
              // A estrelinha de adesivo no canto do card em foco.
              if (focado)
                PositionedDirectional(
                  end: -escala.t(10),
                  top: -escala.t(12),
                  child: EstrelaAdesivo(tamanho: escala.t(32)),
                ),
            ],
          ),
        );
      },
    );
  }
}

/// A pílula dos selos sobre a miniatura.
class _Pilula extends StatelessWidget {
  const _Pilula({required this.cor, required this.child});

  final Color cor;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: cor,
        borderRadius: BorderRadius.circular(999),
      ),
      child: child,
    );
  }
}
