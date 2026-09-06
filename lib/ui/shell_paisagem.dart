import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../kid/cores.dart';
import '../kid/nuvens.dart';
import 'escala.dart';
import 'modo_tv.dart';
import 'rail_lateral.dart';

/// Esqueleto de toda tela do app — §12.
///
/// É o único lugar que mede a tela. Constrói a [Escala] a partir da largura
/// e injeta na árvore; daí para baixo ninguém chama `MediaQuery` para saber
/// tamanho.
///
/// Também é onde mora o cão de guarda de foco (ver [_GuardaDeFoco]).
class ShellPaisagem extends StatelessWidget {
  const ShellPaisagem({
    super.key,
    required this.corpo,
    this.rail = const [],
    this.mostrarNuvens = true,
  });

  /// Callback, não widget pronto, de propósito.
  ///
  /// A [Escala] é criada DENTRO deste shell, então um widget construído pelo
  /// chamador teria o contexto de cima — acima da Escala — e
  /// `Escala.de(context)` estouraria. Recebendo um builder, o contexto que
  /// chega já está abaixo, e o uso errado deixa de ser possível.
  final Widget Function(BuildContext context) corpo;
  final List<ItemDoRail> rail;
  final bool mostrarNuvens;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: ModoTv.ativo,
      builder: (context, ehTv, _) {
        return LayoutBuilder(
          builder: (context, restricoes) {
            final medida = Escala.calcular(
              largura: restricoes.maxWidth,
              ehTv: ehTv,
            );

            return Escala(
              classe: medida.classe,
              fator: medida.fator,
              tamanho: Size(restricoes.maxWidth, restricoes.maxHeight),
              child: _Conteudo(
                corpo: corpo,
                rail: rail,
                mostrarNuvens: mostrarNuvens,
                ehTv: ehTv,
              ),
            );
          },
        );
      },
    );
  }
}

class _Conteudo extends StatelessWidget {
  const _Conteudo({
    required this.corpo,
    required this.rail,
    required this.mostrarNuvens,
    required this.ehTv,
  });

  final Widget Function(BuildContext context) corpo;
  final List<ItemDoRail> rail;
  final bool mostrarNuvens;
  final bool ehTv;

  @override
  Widget build(BuildContext context) {
    final escala = Escala.de(context);

    final arvore = Scaffold(
      backgroundColor: CoresCrianca.cream,
      body: Stack(
        children: [
          // As nuvens sangram até a borda de propósito: o overscan corta
          // decoração sem prejuízo, e o fundo cortado parece intencional.
          if (mostrarNuvens) const Positioned.fill(child: Nuvens()),
          SafeArea(
            child: Row(
              children: [
                if (rail.isNotEmpty) RailLateral(itens: rail),
                Expanded(
                  // O overscan vale só para o CONTEÚDO. É ele que não pode
                  // ser cortado pela moldura da TV.
                  child: Padding(
                    padding: escala.overscan,
                    child: Builder(builder: corpo),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );

    // O MediaQuery entra SEMPRE, mudando só o dado — nunca condicionalmente.
    //
    // Envolver só quando `ehTv` parecia inofensivo e custou caro: o modo TV
    // liga na primeira seta do controle, então esse widget aparecia do nada
    // no meio da árvore. Todo mundo abaixo mudava de profundidade, o Flutter
    // descartava e recriava os `State`, os `FocusNode` viravam outros, e o
    // `autofocus` disparava de novo — o foco voltava para o primeiro item no
    // exato momento em que o usuário acabara de sair dele com a seta.
    //
    // Na prática: apertar ↑ e depois OK ativava o item de baixo. Nenhum
    // teste pegava isso, porque nos testes o modo já começava ligado e a
    // troca nunca acontecia.
    return _GuardaDeFoco(
      child: MediaQuery(
        data: MediaQuery.of(context).copyWith(
          navigationMode: ehTv
              ? NavigationMode.directional
              : NavigationMode.traditional,
        ),
        child: arvore,
      ),
    );
  }
}

/// Rede de segurança contra o foco sumir — §12.
///
/// A WebView do player é uma `View` nativa do Android e o Flutter a envolve
/// num `Focus` focável. Se ela capturar o foco, as teclas do controle passam
/// a ir para dentro dela e o Flutter para de receber eventos: a criança fica
/// presa numa tela que não responde ao controle, sem nada indicando o porquê.
///
/// Este guarda observa as teclas direcionais e, se o foco estiver em lugar
/// nenhum ou dentro de uma platform view, devolve ao último item nosso que
/// esteve focado. É deselegante de propósito — é a rede, não o conserto. O
/// conserto é o `ExcludeFocus` sobre o player.
class _GuardaDeFoco extends StatefulWidget {
  const _GuardaDeFoco({required this.child});
  final Widget child;

  @override
  State<_GuardaDeFoco> createState() => _GuardaDeFocoState();
}

class _GuardaDeFocoState extends State<_GuardaDeFoco> {
  FocusNode? _ultimoNosso;

  bool _ehPlatformView(FocusNode? no) =>
      no?.debugLabel?.startsWith('PlatformView') ?? false;

  @override
  Widget build(BuildContext context) {
    return Focus(
      canRequestFocus: false,
      skipTraversal: true,
      onKeyEvent: (_, evento) {
        if (evento is! KeyDownEvent) return KeyEventResult.ignored;

        final atual = FocusManager.instance.primaryFocus;
        if (atual != null && !_ehPlatformView(atual)) {
          _ultimoNosso = atual;
          return KeyEventResult.ignored;
        }

        final resgate = _ultimoNosso;
        if (resgate != null && resgate.context != null) {
          resgate.requestFocus();
          return KeyEventResult.handled;
        }
        return KeyEventResult.ignored;
      },
      child: widget.child,
    );
  }
}
