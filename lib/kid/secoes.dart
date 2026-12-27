import 'package:flutter/material.dart';

import '../l10n/idioma.dart';
import '../ui/escala.dart';
import '../ui/icones.dart';
import '../ui/item_focavel.dart';
import '../ui/fofo.dart';
import 'cores.dart';

/// As seções da home da criança, como nas telas iniciais de TV.
enum SecaoDaHome {
  videos(Icone.videos),
  jogos(Icone.jogos),
  fotos(Icone.fotos);

  const SecaoDaHome(this.icone);

  final Icone icone;

  String get rotulo => switch (this) {
    SecaoDaHome.videos => Idioma.textos.paisAbaVideos,
    SecaoDaHome.jogos => Idioma.textos.homeJogos,
    SecaoDaHome.fotos => Idioma.textos.homeFotos,
  };
}

/// As seções lado a lado, na barra do topo da home — no lugar da saudação.
///
/// Mora no topo, e não numa barra embaixo, pelo mesmo motivo que tirou o rail
/// lateral: num celular deitado cada faixa fixa come a altura das
/// prateleiras. É também onde a TV põe as dela, e a seta ↑ a partir do
/// conteúdo sempre acha a barra.
///
/// Quem decide quais seções existem é a home: seção sem conteúdo não
/// aparece, e com uma só (só vídeos) o seletor nem é montado.
class SeletorDeSecoes extends StatelessWidget {
  const SeletorDeSecoes({
    super.key,
    required this.secoes,
    required this.atual,
    required this.aoEscolher,
  });

  final List<SecaoDaHome> secoes;
  final SecaoDaHome atual;
  final ValueChanged<SecaoDaHome> aoEscolher;

  @override
  Widget build(BuildContext context) {
    final escala = Escala.de(context);
    return LayoutBuilder(
      builder: (context, restricoes) {
        // Sem espaço para os rótulos (no celular pequeno, com o logo,
        // "Buscar" e o perfil ao lado), ficam só os ícones, que são o que a
        // criança que não lê usa de qualquer jeito. Uma pílula com rótulo
        // mede uns 130 na escala; 140 deixa folga para "Vídeos" e o vão.
        final soIcones = restricoes.maxWidth < secoes.length * escala.t(140);
        return Align(
          alignment: AlignmentDirectional.centerStart,
          child: FocusTraversalGroup(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (var i = 0; i < secoes.length; i++) ...[
                  if (i > 0) SizedBox(width: escala.espaco * 0.5),
                  _Pilula(
                    secao: secoes[i],
                    escolhida: secoes[i] == atual,
                    soIcone: soIcones,
                    aoTocar: () => aoEscolher(secoes[i]),
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}

class _Pilula extends StatelessWidget {
  const _Pilula({
    required this.secao,
    required this.escolhida,
    required this.soIcone,
    required this.aoTocar,
  });

  final SecaoDaHome secao;
  final bool escolhida;
  final bool soIcone;
  final VoidCallback aoTocar;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: escolhida,
      label: soIcone ? secao.rotulo : null,
      child: PilulaDaCrianca(
        debugRotulo: 'secao-${secao.name}',
        estilo: EstiloDePilula.daSecao(secao, escolhida: escolhida),
        icone: secao.icone,
        rotulo: soIcone ? null : secao.rotulo,
        aoAtivar: aoTocar,
      ),
    );
  }
}

/// As cores de uma pílula "fofa" da barra do topo.
class EstiloDePilula {
  const EstiloDePilula({
    required this.fundo,
    required this.fundoClaro,
    required this.texto,
    required this.labio,
    this.borda,
    this.aro,
    this.iconeEmFicha = false,
  });

  final Color fundo;
  final Color fundoClaro;
  final Color texto;
  final Color labio;
  final Color? borda;

  /// O aro branco da pílula escolhida.
  final Color? aro;

  /// O ícone numa fichinha amarela (o play da seção de vídeos escolhida).
  final bool iconeEmFicha;

  /// Cada seção tem a sua cor, escolhida ou não: violeta para vídeos, azul
  /// para jogos, amarelo para fotos — como na referência.
  factory EstiloDePilula.daSecao(SecaoDaHome secao, {required bool escolhida}) {
    final (forte, clara, borda, texto) = switch (secao) {
      SecaoDaHome.videos => (
        CoresCrianca.violeta,
        const Color(0xFF6E5BE0),
        const Color(0xFF9D8FF2),
        CoresCrianca.violeta,
      ),
      SecaoDaHome.jogos => (
        const Color(0xFF2FA6E0),
        const Color(0xFF66C8F2),
        const Color(0xFF3FB2E8),
        const Color(0xFF1F6FB0),
      ),
      SecaoDaHome.fotos => (
        const Color(0xFFF5A623),
        const Color(0xFFFFC95A),
        const Color(0xFFFFB533),
        const Color(0xFFD9840B),
      ),
    };
    if (escolhida) {
      return EstiloDePilula(
        fundo: forte,
        fundoClaro: clara,
        texto: CoresCrianca.fundo,
        labio: Color.lerp(Colors.white, forte, 0.35)!,
        aro: Colors.white,
        iconeEmFicha: secao == SecaoDaHome.videos,
      );
    }
    return EstiloDePilula(
      fundo: Color.lerp(Colors.white, borda, 0.16)!,
      fundoClaro: Colors.white,
      texto: texto,
      borda: borda,
      labio: CoresCrianca.fechado(borda),
    );
  }

  /// "Temas": pêssego e coral, para não se confundir com as seções.
  static const temas = EstiloDePilula(
    fundo: Color(0xFFFFEDE6),
    fundoClaro: Color(0xFFFFFAF7),
    texto: CoresCrianca.coralFundo,
    borda: Color(0xFFFFAE9C),
    labio: Color(0xFFF2876F),
  );

  /// O "Buscar": lavanda, irmão da pílula de vídeos.
  static const buscar = EstiloDePilula(
    fundo: Color(0xFFEAE5FE),
    fundoClaro: Color(0xFFF9F8FF),
    texto: CoresCrianca.violeta,
    borda: Color(0xFFA797F5),
    labio: Color(0xFF8E7EF0),
  );
}

/// A pílula "fofa" da barra do topo da criança: seções e Buscar.
///
/// No foco cresce um pouco e ganha um anel coral por fora — na TV é a
/// única pista de onde se está.
class PilulaDaCrianca extends StatelessWidget {
  const PilulaDaCrianca({
    super.key,
    required this.estilo,
    required this.icone,
    required this.aoAtivar,
    this.rotulo,
    this.focusNode,
    this.debugRotulo,
  });

  final EstiloDePilula estilo;
  final Icone icone;

  /// Nulo, só o ícone (celular estreito).
  final String? rotulo;
  final VoidCallback aoAtivar;
  final FocusNode? focusNode;
  final String? debugRotulo;

  @override
  Widget build(BuildContext context) {
    final escala = Escala.de(context);
    final altura = escala.alvoDaCrianca;
    final tamanhoDoIcone = escala.t(26);

    final Widget glifo = estilo.iconeEmFicha
        ? Fofo(
            raio: tamanhoDoIcone * 0.3,
            width: tamanhoDoIcone * 1.15,
            height: tamanhoDoIcone * 1.0,
            cor: const Color(0xFFFFC21F),
            corClara: const Color(0xFFFFE066),
            labio: const Color(0xFFE5A400),
            alturaDoLabio: 2,
            child: IconeBurrow(
              Icone.play,
              tamanho: tamanhoDoIcone * 0.85,
              cor: CoresCrianca.violeta,
            ),
          )
        : IconeBurrow(icone, tamanho: tamanhoDoIcone, cor: estilo.texto);

    return ItemFocavel(
      debugRotulo: debugRotulo ?? rotulo ?? icone.name,
      focusNode: focusNode,
      aoAtivar: aoAtivar,
      construir: (context, focado, pressionado) => AnimatedScale(
        duration: const Duration(milliseconds: 120),
        scale: focado ? 1.06 : (pressionado ? 0.97 : 1.0),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          padding: const EdgeInsets.all(3),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(999),
            border: Border.all(
              color: focado
                  ? CoresCrianca.coral
                  : CoresCrianca.coral.withValues(alpha: 0),
              width: 3,
            ),
          ),
          child: Fofo(
            height: altura - 12,
            cor: estilo.fundo,
            corClara: estilo.fundoClaro,
            borda: estilo.borda,
            larguraDaBorda: estilo.borda == null ? 0 : 3,
            aro: estilo.aro,
            larguraDoAro: estilo.aro == null ? 0 : 4,
            labio: estilo.labio,
            alturaDoLabio: pressionado ? 1 : 4,
            padding: EdgeInsets.symmetric(
              horizontal: rotulo == null
                  ? escala.espaco * 0.55
                  : escala.espaco * 0.9,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                glifo,
                if (rotulo != null) ...[
                  SizedBox(width: escala.espaco * 0.45),
                  Text(
                    rotulo!,
                    maxLines: 1,
                    style: TextStyle(
                      fontWeight: FontWeight.w900,
                      fontSize: escala.t(17),
                      color: estilo.texto,
                    ),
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
