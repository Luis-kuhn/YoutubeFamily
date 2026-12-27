import 'package:flutter/material.dart';

import '../kid/cores.dart';
import '../l10n/idioma.dart';
import 'escala.dart';
import 'item_focavel.dart';

/// Campo de texto que só é focável depois de ser aberto de propósito — §12.
///
/// **O bug que este widget existe para não repetir.** Um `TextField` comum é
/// alvo de foco o tempo todo, e a travessia direcional escolhe por
/// proximidade geométrica. No Fire Stick isso significava: descer uma seta a
/// partir do menu caía dentro do campo, o teclado de tela cheia da Fire OS
/// abria por cima de tudo, e não havia como chegar em mais nada da tela.
/// `FocusTraversalGroup` não resolve — ele ordena o Tab, não impede a seta
/// de sair do grupo.
///
/// A saída não é esconder o campo da travessia com `ExcludeFocus` e torcer:
/// é não ter um campo na árvore enquanto ele não foi aberto. Fechado, o que
/// existe é um botão ([ItemFocavel]) com a cara de um campo; aberto, o
/// `TextField` de verdade, já focado. Nunca os dois — então não há
/// ambiguidade nenhuma para a travessia resolver.
///
/// É também o padrão nativo de TV: no Android TV e na Fire OS, "digitar" é
/// sempre sair da tela para um teclado dedicado e voltar.
class CampoDeTextoTv extends StatefulWidget {
  const CampoDeTextoTv({
    super.key,
    required this.controlador,
    required this.dica,
    this.linhas = 1,
    this.aoMudar,
    this.aoConcluir,
    this.autofocus = false,
    this.focusNode,
    this.debugRotulo,
    this.direcao,
  });

  final TextEditingController controlador;
  final String dica;

  /// Mais de uma linha serve para a colagem em massa de links.
  final int linhas;

  final ValueChanged<String>? aoMudar;
  final VoidCallback? aoConcluir;
  final bool autofocus;

  /// O foco do BOTÃO (estado fechado) — é ele que participa da travessia.
  final FocusNode? focusNode;

  final String? debugRotulo;

  /// Força a direção do texto. Endereços correm da esquerda para a direita
  /// mesmo com o app em árabe; nulo, vale a da língua.
  final TextDirection? direcao;

  @override
  State<CampoDeTextoTv> createState() => _CampoDeTextoTvState();
}

class _CampoDeTextoTvState extends State<CampoDeTextoTv> {
  final _focoDoCampo = FocusNode(debugLabel: 'campo-aberto');
  FocusNode? _meuFocoDoBotao;
  bool _aberto = false;

  FocusNode get _focoDoBotao =>
      widget.focusNode ??
      (_meuFocoDoBotao ??= FocusNode(debugLabel: widget.debugRotulo));

  @override
  void initState() {
    super.initState();
    _focoDoCampo.addListener(_aoMudarFoco);
  }

  @override
  void dispose() {
    _focoDoCampo.removeListener(_aoMudarFoco);
    _focoDoCampo.dispose();
    _meuFocoDoBotao?.dispose();
    super.dispose();
  }

  /// Sair do campo fecha e devolve o foco ao botão.
  ///
  /// Sem devolver, o VOLTAR do controle (que é como se sai do teclado da
  /// Fire OS) deixaria a tela sem foco nenhum — e aí nenhuma seta funciona.
  void _aoMudarFoco() {
    if (!_focoDoCampo.hasFocus && _aberto) {
      setState(() => _aberto = false);
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && _focoDoBotao.context != null) {
          _focoDoBotao.requestFocus();
        }
      });
    }
  }

  void _abrir() {
    setState(() => _aberto = true);
    // O `TextField` só existe depois deste setState reconstruir.
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => _focoDoCampo.requestFocus(),
    );
  }

  void _fechar() {
    _focoDoCampo.unfocus();
    widget.aoConcluir?.call();
  }

  @override
  Widget build(BuildContext context) {
    return _aberto ? _campoDeVerdade(context) : _botaoComCaraDeCampo(context);
  }

  Widget _botaoComCaraDeCampo(BuildContext context) {
    final escala = Escala.de(context);
    final texto = widget.controlador.text.trim();
    final vazio = texto.isEmpty;

    return ItemFocavel(
      aoAtivar: _abrir,
      autofocus: widget.autofocus,
      focusNode: _focoDoBotao,
      debugRotulo: widget.debugRotulo,
      construir: (context, focado, pressionado) {
        return AnimatedContainer(
          duration: const Duration(milliseconds: 120),
          padding: EdgeInsets.symmetric(
            horizontal: escala.espaco,
            vertical: escala.espaco * 0.7,
          ),
          // Creme com contorno, e não branco: o campo quase sempre mora
          // dentro de um cartão branco, e branco sobre branco não parecia
          // um lugar onde se escreve.
          decoration: BoxDecoration(
            color: CoresCrianca.cream,
            borderRadius: BorderRadius.circular(escala.raio * 0.7),
            border: Border.all(
              color: focado ? CoresCrianca.pinkDeep : CoresCrianca.contorno,
              width: 3,
            ),
            boxShadow: focado
                ? CoresCrianca.sombra(y: 6, opacidade: 0.2)
                : const [],
          ),
          child: Row(
            children: [
              Text('⌨️', style: TextStyle(fontSize: escala.t(16))),
              SizedBox(width: escala.espaco * 0.6),
              Expanded(
                child: Text(
                  vazio ? widget.dica : texto,
                  textDirection: widget.direcao,
                  maxLines: widget.linhas > 1 ? 2 : 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: escala.t(14),
                    fontWeight: FontWeight.w700,
                    color: vazio ? const Color(0xFFC9C2D6) : CoresCrianca.ink,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _campoDeVerdade(BuildContext context) {
    final escala = Escala.de(context);

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: escala.espaco,
        vertical: escala.espaco * 0.4,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(escala.raio * 0.7),
        border: Border.all(color: CoresCrianca.pinkDeep, width: 3),
        boxShadow: CoresCrianca.sombra(y: 8, opacidade: 0.24),
      ),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: widget.controlador,
              focusNode: _focoDoCampo,
              textDirection: widget.direcao,
              maxLines: widget.linhas,
              minLines: 1,
              onChanged: widget.aoMudar,
              onSubmitted: (_) => _fechar(),
              textInputAction: widget.linhas > 1
                  ? TextInputAction.newline
                  : TextInputAction.done,
              decoration: InputDecoration(
                border: InputBorder.none,
                isDense: true,
                hintText: widget.dica,
                hintStyle: const TextStyle(
                  color: Color(0xFFC9C2D6),
                  fontWeight: FontWeight.w700,
                ),
              ),
              style: TextStyle(
                fontSize: escala.t(14),
                fontWeight: FontWeight.w700,
                color: CoresCrianca.ink,
              ),
            ),
          ),
          IconButton(
            tooltip: context.textos.comumPronto,
            onPressed: _fechar,
            icon: const Icon(Icons.check, color: CoresCrianca.ink),
          ),
        ],
      ),
    );
  }
}
