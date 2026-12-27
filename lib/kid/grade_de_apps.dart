import 'package:flutter/material.dart';

import '../apps/apps_da_crianca.dart';
import '../ui/escala.dart';
import '../ui/icones.dart';
import '../ui/item_focavel.dart';
import 'cores.dart';
import 'temas.dart';

/// Os apps de uma seção da home — "Jogos" ou "Fotos" — em grade, com título.
///
/// Mesma forma da [GradeDeVideos] e pelo mesmo motivo: `Wrap`, e não um grid
/// preguiçoso, para a seta do controle achar todo vizinho.
class GradeDeApps extends StatelessWidget {
  const GradeDeApps({
    super.key,
    required this.titulo,
    required this.icone,
    required this.apps,
    required this.aoAbrir,
    this.autofocusNoPrimeiro = false,
    this.recuo = 0,
  });

  final String titulo;
  final Icone icone;
  final List<AppDaCrianca> apps;
  final ValueChanged<AppDaCrianca> aoAbrir;

  /// Ao trocar de seção pelo controle, o foco continua na pílula da seção;
  /// isto é para quando a seção abre sozinha.
  final bool autofocusNoPrimeiro;
  final double recuo;

  @override
  Widget build(BuildContext context) {
    final escala = Escala.de(context);

    return FocusTraversalGroup(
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
                  FichaDeIcone(icone, tamanho: escala.t(30)),
                  SizedBox(width: escala.espaco * 0.5),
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
              spacing: escala.espaco * 0.9,
              runSpacing: escala.espaco * 0.9,
              children: [
                for (var i = 0; i < apps.length; i++)
                  CartaoDeApp(
                    app: apps[i],
                    corFundo: CoresCrianca.pastel(i),
                    autofocus: autofocusNoPrimeiro && i == 0,
                    aoTocar: () => aoAbrir(apps[i]),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Um app: o ícone dele grande, numa ficha pastel, e o nome embaixo.
///
/// O mesmo adesivo do card de vídeo — branco, sombra sólida, cresce e sobe
/// com o foco — para jogos e vídeos parecerem da mesma casa.
class CartaoDeApp extends StatelessWidget {
  const CartaoDeApp({
    super.key,
    required this.app,
    required this.corFundo,
    required this.aoTocar,
    this.autofocus = false,
  });

  final AppDaCrianca app;
  final Color corFundo;
  final VoidCallback aoTocar;
  final bool autofocus;

  @override
  Widget build(BuildContext context) {
    final escala = Escala.de(context);
    final largura = escala.t(150);
    final margem = escala.espaco * 0.5;
    final lado = largura - margem * 2;

    return RepaintBoundary(
      child: Semantics(
        button: true,
        label: app.nome,
        excludeSemantics: true,
        child: ItemFocavel(
          debugRotulo: 'app-${app.pacote}',
          autofocus: autofocus,
          aoAtivar: aoTocar,
          construir: (context, focado, pressionado) {
            final elevado = focado || pressionado;
            return AnimatedContainer(
              duration: const Duration(milliseconds: 150),
              curve: Curves.easeOut,
              width: largura,
              padding: EdgeInsets.all(margem),
              transform: Matrix4.identity()
                ..translateByDouble(0.0, elevado ? -5.0 : 0.0, 0.0, 1.0)
                ..scaleByDouble(
                  focado ? 1.06 : 1.0,
                  focado ? 1.06 : 1.0,
                  1.0,
                  1.0,
                ),
              transformAlignment: Alignment.center,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(escala.raio),
                border: Border.all(
                  color: focado
                      ? CoresCrianca.pinkDeep
                      : pressionado
                      ? CoresCrianca.sunDeep
                      : Colors.transparent,
                  width: focado ? 4 : 3,
                ),
                boxShadow: CoresCrianca.sombra(
                  y: focado ? 10 : 6,
                  opacidade: focado ? 0.24 : 0.13,
                ),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: lado,
                    height: lado,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: corFundo,
                      borderRadius: BorderRadius.circular(escala.raio * 0.8),
                    ),
                    child: _icone(lado),
                  ),
                  SizedBox(height: escala.espaco * 0.45),
                  SizedBox(
                    // Duas linhas sempre reservadas: nome curto e nome longo
                    // lado a lado deixam os cartões da mesma altura.
                    height: escala.t(14) * 1.2 * 2,
                    child: Text(
                      app.nome,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: escala.t(14),
                        height: 1.2,
                        color: CoresCrianca.ink,
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _icone(double lado) {
    final icone = app.icone;
    if (icone != null) {
      final tamanho = lado * 0.66;
      return Image.memory(
        icone,
        width: tamanho,
        height: tamanho,
        // Decodifica no tamanho em que aparece, como as miniaturas dos
        // vídeos: o ícone de um app pode vir bem maior do que precisa.
        cacheWidth: tamanho.ceil() * 3,
        filterQuality: FilterQuality.medium,
        gaplessPlayback: true,
        errorBuilder: (_, _, _) => _desenhado(lado),
      );
    }
    return _desenhado(lado);
  }

  /// Sem ícone do app: o desenho do tipo dele.
  Widget _desenhado(double lado) => IconeBurrow(switch (app.tipo) {
    TipoDeApp.jogo => Icone.jogos,
    TipoDeApp.camera => Icone.camera,
    TipoDeApp.galeria => Icone.fotos,
  }, tamanho: lado * 0.5);
}
