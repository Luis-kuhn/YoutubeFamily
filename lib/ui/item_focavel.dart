import 'package:flutter/material.dart';

/// Qualquer coisa clicável do app — §12.
///
/// **Um único caminho de código para toque e para controle remoto.** Não
/// existe `if (ehTv)` em lugar nenhum: o mesmo widget responde ao dedo e ao
/// botão OK, e o mesmo `aoAtivar` roda nos dois casos.
///
/// A escolha do [FocusableActionDetector] não é estética — três coisas vêm
/// prontas do framework e reimplementá-las à mão é onde projetos de TV em
/// Flutter costumam se enterrar:
///
///  1. **Ativação por OK.** `WidgetsApp` já mapeia `enter`, `select`
///     (que é o `KEYCODE_DPAD_CENTER` do controle da Fire TV), `space` e
///     `gameButtonA` para `ActivateIntent`. Basta escutar o Intent.
///  2. **Navegação por setas.** As setas já viram `DirectionalFocusIntent`,
///     e a política de travessia acha sozinha o vizinho na direção certa.
///  3. **Rolar o focado para dentro da tela.** A política chama
///     `Scrollable.ensureVisible` percorrendo TODOS os `Scrollable`
///     ancestrais — o card focado entra na viewport da prateleira horizontal
///     E da rolagem vertical, na mesma operação.
///
/// `InkWell` foi descartado: exige `Material` acima, e traz ondulação e
/// hover do Material Design que brigam com a estética de sombra sólida sem
/// blur da §10.
class ItemFocavel extends StatefulWidget {
  const ItemFocavel({
    super.key,
    required this.construir,
    required this.aoAtivar,
    this.aoSegurar,
    this.autofocus = false,
    this.focusNode,
    this.debugRotulo,
  });

  /// Nome do item no `debugLabel` do [FocusNode].
  ///
  /// Não é enfeite: o cão de guarda do shell identifica nós de WebView pelo
  /// `debugLabel`, e sem rótulo nos nossos itens é impossível dizer, ao
  /// depurar foco na TV, o que está selecionado — o foco é invisível no log
  /// sem isso.
  final String? debugRotulo;

  /// Recebe os dois estados separados de propósito.
  ///
  /// `focado` só é verdadeiro quando o realce de foco está ligado — ou seja,
  /// quando se navega por controle/teclado. No dedo ele nunca acende, então
  /// o mesmo widget não desenha anel de foco no celular.
  final Widget Function(BuildContext context, bool focado, bool pressionado)
  construir;

  final VoidCallback aoAtivar;

  /// Segurar o dedo, só no toque. Nulo, segurar e soltar vale como tocar.
  /// Não tem par no controle remoto: o que mora aqui é atalho, nunca o único
  /// caminho para alguma coisa.
  final VoidCallback? aoSegurar;

  /// No máximo UM por rota. Dois disputam e o foco inicial vira loteria.
  final bool autofocus;

  final FocusNode? focusNode;

  @override
  State<ItemFocavel> createState() => _ItemFocavelState();
}

class _ItemFocavelState extends State<ItemFocavel> {
  FocusNode? _meuNo;
  bool _focado = false;
  bool _pressionado = false;

  FocusNode get _no =>
      widget.focusNode ??
      (_meuNo ??= FocusNode(debugLabel: widget.debugRotulo));

  @override
  void dispose() {
    // Só descarta o que este widget criou. Um node vindo de fora é de quem
    // o passou.
    _meuNo?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FocusableActionDetector(
      focusNode: _no,
      autofocus: widget.autofocus,
      onShowFocusHighlight: (mostrar) {
        if (mostrar != _focado) setState(() => _focado = mostrar);
      },
      actions: {
        ActivateIntent: CallbackAction<ActivateIntent>(
          onInvoke: (_) {
            widget.aoAtivar();
            return null;
          },
        ),
      },
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: widget.aoAtivar,
        onTapDown: (_) => setState(() => _pressionado = true),
        onTapUp: (_) => setState(() => _pressionado = false),
        onTapCancel: () => setState(() => _pressionado = false),
        onLongPress: widget.aoSegurar,
        child: widget.construir(context, _focado, _pressionado),
      ),
    );
  }
}
