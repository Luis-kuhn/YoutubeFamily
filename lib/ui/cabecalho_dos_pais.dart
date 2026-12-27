import 'package:flutter/material.dart';

import '../kid/cores.dart';
import '../l10n/idioma.dart';
import 'botao_focavel.dart';
import 'escala.dart';
import 'icones.dart';
import 'item_focavel.dart';
import 'marca.dart';

/// O topo de toda tela da área de pais: voltar, título e a marca.
///
/// Cada tela repetia a mesma `Row` de "⬅️ Voltar" e título, com pequenas
/// diferenças de tamanho entre uma e outra. Agora é uma peça só, e a marca
/// do Burrow aparece no mesmo canto em todas — é por ela que o pai sabe que
/// ainda está dentro do app, e não num menu do sistema.
///
/// O botão de voltar mantém o rótulo de depuração `voltar`: é por ele que os
/// testes de controle remoto e o cão de guarda de foco o reconhecem.
class CabecalhoDosPais extends StatelessWidget {
  const CabecalhoDosPais({
    super.key,
    required this.titulo,
    this.subtitulo,
    this.rotuloDeVoltar,
    this.autofocusNoVoltar = false,
    this.aoVoltar,
    this.acao,
  });

  final String titulo;
  final String? subtitulo;

  /// Nulo é "Voltar", na língua do app.
  final String? rotuloDeVoltar;

  /// Um autofocus por rota: só ligue quando a tela não tem outro.
  final bool autofocusNoVoltar;

  /// Nulo fecha a tela.
  final VoidCallback? aoVoltar;

  /// No canto da marca, no lugar dela: o "Sincronizar" da área dos pais.
  final Widget? acao;

  @override
  Widget build(BuildContext context) {
    final escala = Escala.de(context);

    return Padding(
      padding: EdgeInsets.only(
        top: escala.espaco * 0.6,
        bottom: escala.espaco * 0.9,
      ),
      child: Row(
        children: [
          BotaoFocavel(
            rotulo: rotuloDeVoltar ?? context.textos.comumVoltar,
            icone: Icone.voltar,
            cor: Colors.white,
            debugRotulo: 'voltar',
            autofocus: autofocusNoVoltar,
            aoAtivar: aoVoltar ?? () => Navigator.of(context).pop(),
          ),
          SizedBox(width: escala.espaco),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  titulo,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontWeight: FontWeight.w900,
                    fontSize: escala.t(22),
                    height: 1.15,
                    color: CoresCrianca.ink,
                  ),
                ),
                if (subtitulo != null)
                  Text(
                    subtitulo!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: escala.t(12),
                      color: CoresCrianca.inkSoft,
                    ),
                  ),
              ],
            ),
          ),
          SizedBox(width: escala.espaco),
          acao ?? LogoBurrow(altura: escala.t(30)),
        ],
      ),
    );
  }
}

/// O cartão branco das telas de pais — o mesmo raio e a mesma sombra
/// sólida em todas.
class CartaoDosPais extends StatelessWidget {
  const CartaoDosPais({
    super.key,
    required this.child,
    this.destaque,
    this.padding,
  });

  final Widget child;

  /// Uma faixa colorida à esquerda, para o que espera uma decisão do pai.
  final Color? destaque;

  final EdgeInsets? padding;

  @override
  Widget build(BuildContext context) {
    final escala = Escala.de(context);
    final raio = BorderRadius.circular(escala.raio * 0.8);

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: raio,
        boxShadow: CoresCrianca.sombra(y: 5, opacidade: 0.12),
      ),
      clipBehavior: Clip.antiAlias,
      child: Container(
        decoration: destaque == null
            ? null
            : BoxDecoration(
                border: BorderDirectional(
                  start: BorderSide(color: destaque!, width: 6),
                ),
              ),
        padding: padding ?? EdgeInsets.all(escala.espaco * 0.9),
        child: child,
      ),
    );
  }
}

/// Título de seção das telas de pais: ícone, nome e, quando faz sentido,
/// uma explicação curta embaixo.
class TituloDeSecao extends StatelessWidget {
  const TituloDeSecao(this.titulo, {super.key, this.icone, this.explicacao});

  final String titulo;

  /// Na ficha, à esquerda do título.
  final Icone? icone;
  final String? explicacao;

  @override
  Widget build(BuildContext context) {
    final escala = Escala.de(context);

    return Padding(
      padding: EdgeInsets.only(
        top: escala.espaco * 0.6,
        bottom: escala.espaco * 0.5,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              if (icone != null) ...[
                FichaDeIcone(icone!, tamanho: escala.t(30), sombra: false),
                SizedBox(width: escala.espaco * 0.5),
              ],
              Flexible(
                child: Text(
                  titulo,
                  style: TextStyle(
                    fontWeight: FontWeight.w900,
                    fontSize: escala.t(17),
                    color: CoresCrianca.ink,
                  ),
                ),
              ),
            ],
          ),
          if (explicacao != null)
            Padding(
              padding: EdgeInsets.only(top: escala.espaco * 0.15),
              child: Text(
                explicacao!,
                style: TextStyle(
                  fontSize: escala.t(12.5),
                  fontWeight: FontWeight.w600,
                  height: 1.3,
                  color: CoresCrianca.inkSoft,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Um cartão de ajuste: ficha com ícone, título (com um selo de situação,
/// se houver), uma frase dizendo o que ele faz e o botão à direita.
///
/// Era o `_cartao` da antiga tela de Ajustes. Virou peça comum quando os
/// ajustes se espalharam pelas abas da área dos pais: a língua e o PIN em
/// "Ajustes", o Drive e o arquivo de texto em "Sincronizar", a galeria em
/// "Crianças". Todos com a mesma cara.
class CartaoDeAjuste extends StatelessWidget {
  const CartaoDeAjuste({
    super.key,
    required this.icone,
    required this.titulo,
    required this.texto,
    this.botoes = const [],
    this.extra,
    this.selo,
    this.corDoSelo = CoresCrianca.contorno,
  });

  final Icone icone;
  final String titulo;
  final String texto;

  /// À direita, um embaixo do outro. Vazio, o cartão só informa.
  final List<Widget> botoes;

  /// Embaixo do texto: um aviso, uma lista, botões secundários.
  final Widget? extra;

  /// A pílula de situação ao lado do título ("Ligado", "Bloqueada").
  final String? selo;
  final Color corDoSelo;

  @override
  Widget build(BuildContext context) {
    final escala = Escala.de(context);
    final tituloTexto = Text(
      titulo,
      style: TextStyle(
        fontWeight: FontWeight.w900,
        fontSize: escala.t(16),
        color: CoresCrianca.ink,
      ),
    );
    return Padding(
      padding: EdgeInsets.only(bottom: escala.espaco * 0.8),
      child: CartaoDosPais(
        child: Row(
          children: [
            FichaDeIcone(icone, tamanho: escala.t(46)),
            SizedBox(width: escala.espaco * 0.8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (selo == null)
                    tituloTexto
                  else
                    Wrap(
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: escala.espaco * 0.5,
                      runSpacing: escala.espaco * 0.2,
                      children: [
                        tituloTexto,
                        SeloDeSituacao(selo!, cor: corDoSelo),
                      ],
                    ),
                  SizedBox(height: escala.espaco * 0.15),
                  Text(
                    texto,
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: escala.t(12.5),
                      height: 1.3,
                      color: CoresCrianca.inkSoft,
                    ),
                  ),
                  if (extra != null) ...[
                    SizedBox(height: escala.espaco * 0.5),
                    extra!,
                  ],
                ],
              ),
            ),
            if (botoes.isNotEmpty) ...[
              SizedBox(width: escala.espaco),
              Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  for (var i = 0; i < botoes.length; i++) ...[
                    if (i > 0) SizedBox(height: escala.espaco * 0.5),
                    botoes[i],
                  ],
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// A pílula de situação: verde para ligado, amarelo para "precisa de você",
/// cinza para desligado.
class SeloDeSituacao extends StatelessWidget {
  const SeloDeSituacao(this.texto, {super.key, required this.cor});

  final String texto;
  final Color cor;

  @override
  Widget build(BuildContext context) {
    final escala = Escala.de(context);
    final cinza = cor == CoresCrianca.contorno;
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: escala.espaco * 0.6,
        vertical: escala.espaco * 0.1,
      ),
      decoration: BoxDecoration(
        color: cor,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        texto,
        style: TextStyle(
          fontWeight: FontWeight.w800,
          fontSize: escala.t(11),
          color: cinza ? CoresCrianca.inkSoft : CoresCrianca.ink,
        ),
      ),
    );
  }
}

/// Um atalho para outra tela: ficha colorida, nome e uma linha dizendo o
/// que tem lá dentro. O cartão inteiro é o alvo do toque.
class AtalhoDosPais extends StatelessWidget {
  const AtalhoDosPais({
    super.key,
    required this.icone,
    required this.rotulo,
    required this.detalhe,
    required this.cor,
    required this.aoTocar,
  });

  final Icone icone;
  final String rotulo;
  final String detalhe;
  final Color cor;
  final VoidCallback aoTocar;

  @override
  Widget build(BuildContext context) {
    final escala = Escala.de(context);
    final lado = escala.t(44);

    return ItemFocavel(
      debugRotulo: 'atalho-$rotulo',
      aoAtivar: aoTocar,
      construir: (context, focado, pressionado) => AnimatedScale(
        duration: const Duration(milliseconds: 120),
        scale: focado ? 1.04 : (pressionado ? 0.98 : 1.0),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 120),
          padding: EdgeInsets.all(escala.espaco * 0.55),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(escala.raio * 0.8),
            border: Border.all(
              color: focado ? CoresCrianca.ink : Colors.transparent,
              width: 3,
            ),
            boxShadow: CoresCrianca.sombra(
              y: pressionado ? 2 : 5,
              opacidade: focado ? 0.26 : 0.12,
            ),
          ),
          child: Row(
            children: [
              FichaDeIcone(icone, tamanho: lado, cor: cor, sombra: false),
              SizedBox(width: escala.espaco * 0.6),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      rotulo,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontWeight: FontWeight.w900,
                        fontSize: escala.t(14.5),
                        color: CoresCrianca.ink,
                      ),
                    ),
                    Text(
                      detalhe,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: escala.t(11.5),
                        color: CoresCrianca.inkSoft,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Atalhos em grade, todos do mesmo tamanho: duas colunas no celular
/// deitado, [colunas] no resto. Na TV o controle anda nela como numa grade
/// de verdade.
class GradeDeAtalhos extends StatelessWidget {
  const GradeDeAtalhos({super.key, required this.atalhos, this.colunas = 3});

  final List<Widget> atalhos;
  final int colunas;

  @override
  Widget build(BuildContext context) {
    final escala = Escala.de(context);
    return Padding(
      padding: EdgeInsets.only(bottom: escala.espaco * 0.8),
      child: FocusTraversalGroup(
        child: LayoutBuilder(
          builder: (context, r) {
            final n = r.maxWidth < 520 ? 2 : colunas;
            final vao = escala.espaco * 0.7;
            final largura = (r.maxWidth - vao * (n - 1)) / n;
            return Wrap(
              spacing: vao,
              runSpacing: vao,
              children: [
                for (final a in atalhos) SizedBox(width: largura, child: a),
              ],
            );
          },
        ),
      ),
    );
  }
}
