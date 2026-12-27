import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'marca.dart';

/// A abertura de marca: o banner violeta — a cabaninha, o nome e o slogan.
///
/// É a mesma composição do banner da marca (`arte/`), montada aqui e não
/// tocada de um vídeo. Antes era um MP4 com o desenho antigo do app (um
/// botão vermelho de play, parecido demais com o do YouTube, e nenhuma
/// menção ao Burrow). Desenhar tem duas vantagens além da marca certa: não
/// depende de abrir um decodificador de vídeo — a parte lenta da subida na
/// Fire Stick, que é 32-bit — e a cena se ajusta a qualquer proporção de
/// tela em vez de ser cortada por um `BoxFit.cover`.
///
/// Vale a mesma regra de antes: **a abertura é enfeite e nunca segura o
/// app**. Ela termina sozinha num tempo fixo, curto, e um toque ou uma
/// tecla do controle pulam direto para o seletor de perfil.
class TelaDeAbertura extends StatefulWidget {
  const TelaDeAbertura({
    super.key,
    required this.aoTerminar,
    this.parado = false,
  });

  final VoidCallback aoTerminar;

  /// Desenha o último quadro e não termina — para as capturas de tela.
  final bool parado;

  @override
  State<TelaDeAbertura> createState() => _TelaDeAberturaState();
}

class _TelaDeAberturaState extends State<TelaDeAbertura>
    with SingleTickerProviderStateMixin {
  static const _duracao = Duration(milliseconds: 2300);

  late final AnimationController _tempo;
  late final Animation<double> _emblema;
  bool _terminou = false;

  @override
  void initState() {
    super.initState();
    _tempo = AnimationController(vsync: this, duration: _duracao);
    // O banner aparece de uma vez, assentando de leve.
    _emblema = CurvedAnimation(
      parent: _tempo,
      curve: const Interval(0.0, 0.3, curve: Curves.easeOutCubic),
    );

    if (widget.parado) {
      _tempo.value = 1;
      return;
    }
    _tempo.forward().whenComplete(_terminar);
  }

  void _terminar() {
    if (_terminou || !mounted) return;
    _terminou = true;
    widget.aoTerminar();
  }

  @override
  void dispose() {
    _tempo.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Focus(
      autofocus: true,
      // Qualquer tecla do controle pula a abertura: na TV ninguém tem como
      // "tocar" a tela.
      onKeyEvent: (_, evento) {
        if (evento is KeyDownEvent && !widget.parado) _terminar();
        return KeyEventResult.ignored;
      },
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: widget.parado ? null : _terminar,
        // `Material` e não só a cor: sem ele, o texto fora de um Scaffold
        // sai com o sublinhado amarelo de "falta tema" do Flutter.
        child: Material(
          color: const Color(0xFF8FD3F0),
          child: LayoutBuilder(builder: (context, r) => _cena(r.biggest)),
        ),
      ),
    );
  }

  Widget _cena(Size tela) {
    // O banner da marca, inteiro, como está na arte: a cabaninha, o nome e o
    // slogan já vêm desenhados nele.
    return Semantics(
      label: '${Marca.nome}. ${Marca.slogan}',
      image: true,
      child: AnimatedBuilder(
        animation: _emblema,
        child: const FundoIlustrado(Cenario.abertura),
        builder: (context, child) => Opacity(
          opacity: _emblema.value.clamp(0.0, 1.0),
          child: Transform.scale(
            scale: 1.04 - 0.04 * _emblema.value,
            child: child,
          ),
        ),
      ),
    );
  }
}
