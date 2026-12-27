import 'package:flutter/material.dart';

import '../auth/tentativas_da_porta.dart';
import '../kid/cores.dart';
import '../l10n/idioma.dart';
import '../ui/escala.dart';
import '../ui/item_focavel.dart';
import '../ui/shell_paisagem.dart';

/// Teclado numérico do PIN — §5 e §12.
///
/// Grade, não uma fileira: navegável por D-pad (setas percorrem linhas e
/// colunas), o que uma fileira horizontal não permite tão bem.
///
/// Dois modos, um widget: [aoDefinir] presente = criar/trocar PIN (primeiro
/// acesso), [aoConferir] presente = pedir o PIN de um já existente.
class TecladoDePin extends StatefulWidget {
  const TecladoDePin({
    super.key,
    this.aoDefinir,
    this.aoConferir,
    this.tentativas,
    this.titulo,
    this.tamanho = 4,
    this.mensagemDeErro,
    this.aoEsquecer,
  }) : assert(
         (aoDefinir == null) != (aoConferir == null),
         'passe exatamente um dos dois: aoDefinir ou aoConferir',
       ),
       assert(
         (aoConferir == null) == (tentativas == null),
         'conferir sem contar erros deixaria tentar sem limite',
       );

  /// Modo "criar": recebe o PIN já digitado (tamanho [tamanho]).
  final void Function(String pin)? aoDefinir;

  /// Modo "conferir": recebe o que foi digitado e devolve se está certo.
  ///
  /// Devolver `false` mostra o erro e limpa o campo; devolver `true` deixa
  /// a tela quieta — quem chamou já deve ter navegado para longe.
  ///
  /// Serve tanto para conferir o PIN quanto para conferir a resposta do
  /// desafio de "esqueci o PIN" (`RedefinirPin`) — os dois são só "o que
  /// foi digitado está certo ou não".
  final Future<bool> Function(String resposta)? aoConferir;

  /// Onde os erros do modo "conferir" são contados. Obrigatório nele.
  ///
  /// Vem de fora, e não de um contador deste `State`, porque um contador
  /// daqui morria com a tela: fechar e reabrir o teclado zerava o atraso.
  final TentativasDaPorta? tentativas;

  final String? titulo;

  /// Quantos dígitos até finalizar sozinho. PIN usa 4; o desafio de
  /// "esqueci o PIN" usa 2 (a soma sempre cai em dois dígitos).
  final int tamanho;

  final String? mensagemDeErro;

  /// Só aparece no modo "conferir" de um PIN de verdade — o desafio em si
  /// não tem "esqueci a resposta da conta".
  final VoidCallback? aoEsquecer;

  @override
  State<TecladoDePin> createState() => _TecladoDePinState();
}

class _TecladoDePinState extends State<TecladoDePin> {
  String _digitos = '';
  String? _erro;
  bool _conferindo = false;

  bool get _ehConferencia => widget.aoConferir != null;

  void _apertar(String digito) {
    if (_digitos.length >= widget.tamanho || _conferindo) return;
    setState(() {
      _digitos += digito;
      _erro = null;
    });
    if (_digitos.length == widget.tamanho) _finalizar();
  }

  void _apagar() {
    if (_digitos.isEmpty || _conferindo) return;
    setState(() => _digitos = _digitos.substring(0, _digitos.length - 1));
  }

  Future<void> _finalizar() async {
    if (!_ehConferencia) {
      widget.aoDefinir!(_digitos);
      return;
    }

    final tentativas = widget.tentativas!;
    setState(() => _conferindo = true);

    final espera = await tentativas.espera();
    if (!mounted) return;
    if (espera != null) {
      setState(() {
        _conferindo = false;
        _erro = context.textos.pinMuitasTentativas(_segundos(espera));
        _digitos = '';
      });
      return;
    }

    final ok = await widget.aoConferir!(_digitos);

    // Registra antes de olhar `mounted`: se a criança apertou "voltar"
    // enquanto o hash rodava, o erro conta do mesmo jeito — senão sair no
    // meio da conferência seria um jeito de tentar de graça.
    if (ok) {
      await tentativas.acertou();
      return;
    }
    await tentativas.errou();
    if (!mounted) return;

    setState(() {
      _conferindo = false;
      _digitos = '';
      _erro = widget.mensagemDeErro ?? context.textos.pinIncorreto;
    });
  }

  /// Arredonda para cima: com 4,2 s faltando, "Espere 4s" mente por um
  /// segundo, e o adulto que obedece à risca toma outro bloqueio.
  static int _segundos(Duration d) => (d.inMilliseconds / 1000).ceil();

  @override
  Widget build(BuildContext context) {
    return ShellPaisagem(
      mostrarManchas: false,
      corpo: (context) => _conteudo(context),
    );
  }

  Widget _conteudo(BuildContext context) {
    // Em paisagem a altura é o recurso escasso, e na TV o overscan ainda come
    // 10% dela — medido no emulador com o modo TV ligado, "Esqueci o PIN"
    // ficava cortado embaixo. Em vez de um tamanho fixo torcendo para caber,
    // a tecla é dimensionada a partir da altura que existe de verdade.
    return LayoutBuilder(
      builder: (context, restricoes) => Center(
        child: SingleChildScrollView(
          child: _coluna(context, restricoes.maxHeight),
        ),
      ),
    );
  }

  Widget _coluna(BuildContext context, double alturaDisponivel) {
    final escala = Escala.de(context);

    // Tudo que não é a grade: título, pontos, linha de erro, link e respiros.
    final reservado =
        escala.t(30) +
        escala.t(18) +
        escala.t(14) +
        escala.espaco * 1.1 +
        (widget.aoEsquecer != null ? escala.t(20) : 0.0);

    final espacamento = escala.espaco * 0.5;
    final cabe = (alturaDisponivel - reservado - espacamento * 3) / 4;
    final lado = cabe.clamp(escala.t(34), escala.t(58));

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          widget.titulo ?? context.textos.tutorialDigiteOPin,
          style: TextStyle(
            fontWeight: FontWeight.w800,
            fontSize: escala.t(22),
            color: CoresCrianca.ink,
          ),
        ),
        SizedBox(height: escala.espaco * 0.4),
        _pontos(escala),
        SizedBox(height: escala.espaco * 0.4),
        SizedBox(
          height: escala.t(14),
          child: _erro != null
              ? Text(
                  _erro!,
                  style: TextStyle(
                    color: Colors.red.shade400,
                    fontWeight: FontWeight.w700,
                    fontSize: escala.t(13),
                  ),
                )
              : _conferindo
              ? const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : null,
        ),
        SizedBox(height: escala.espaco * 0.3),
        _grade(escala, lado, espacamento),
        if (widget.aoEsquecer != null) ...[
          SizedBox(height: escala.espaco * 0.2),
          _esqueciOPin(escala),
        ],
      ],
    );
  }

  /// Discreto de propósito: uma criança rolando o dedo pela tela não bate
  /// nele por acidente, mas um adulto lendo a tela de "digite o PIN" o
  /// acha — não é escondido, só não compete com a grade.
  Widget _esqueciOPin(Escala escala) {
    return ItemFocavel(
      aoAtivar: widget.aoEsquecer!,
      debugRotulo: 'esqueci-o-pin',
      construir: (context, focado, pressionado) => Text(
        context.textos.pinEsqueci,
        style: TextStyle(
          fontWeight: FontWeight.w700,
          fontSize: escala.t(13),
          color: CoresCrianca.inkSoft,
          decoration: focado ? TextDecoration.underline : TextDecoration.none,
        ),
      ),
    );
  }

  Widget _pontos(Escala escala) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < widget.tamanho; i++)
          Container(
            margin: EdgeInsets.symmetric(horizontal: escala.espaco * 0.3),
            width: escala.t(18),
            height: escala.t(18),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: i < _digitos.length ? CoresCrianca.pinkDeep : Colors.white,
              border: Border.all(color: CoresCrianca.pinkDeep, width: 2),
            ),
          ),
      ],
    );
  }

  Widget _grade(Escala escala, double lado, double espacamento) {
    const teclas = ['1', '2', '3', '4', '5', '6', '7', '8', '9', '', '0', '⌫'];

    // `GridView.count` deriva a altura da célula do `childAspectRatio`
    // aplicado à largura calculada, que não bate exatamente com `lado` —
    // sobrava 1.7px na última linha. `mainAxisExtent` fixo elimina a conta
    // em vez de aproximá-la.
    return FocusTraversalGroup(
      child: SizedBox(
        width: lado * 3 + espacamento * 2,
        height: lado * 4 + espacamento * 3,
        child: GridView.builder(
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3,
            mainAxisSpacing: espacamento,
            crossAxisSpacing: espacamento,
            mainAxisExtent: lado,
          ),
          physics: const NeverScrollableScrollPhysics(),
          itemCount: teclas.length,
          itemBuilder: (context, i) {
            final tecla = teclas[i];
            if (tecla.isEmpty) return const SizedBox.shrink();
            return _Tecla(
              rotulo: tecla,
              lado: lado,
              aoTocar: tecla == '⌫' ? _apagar : () => _apertar(tecla),
            );
          },
        ),
      ),
    );
  }
}

class _Tecla extends StatelessWidget {
  const _Tecla({
    required this.rotulo,
    required this.lado,
    required this.aoTocar,
  });

  final String rotulo;
  final double lado;
  final VoidCallback aoTocar;

  @override
  Widget build(BuildContext context) {
    final escala = Escala.de(context);

    return ItemFocavel(
      aoAtivar: aoTocar,
      construir: (context, focado, pressionado) {
        return AnimatedContainer(
          duration: const Duration(milliseconds: 120),
          width: lado,
          height: lado,
          decoration: BoxDecoration(
            color: Colors.white,
            shape: BoxShape.circle,
            border: Border.all(
              color: focado ? CoresCrianca.pinkDeep : Colors.transparent,
              width: 4,
            ),
            boxShadow: CoresCrianca.sombra(
              y: pressionado ? 2 : 5,
              opacidade: focado ? 0.24 : 0.1,
            ),
          ),
          alignment: Alignment.center,
          child: Text(
            rotulo,
            style: TextStyle(
              fontSize: escala.t(22),
              fontWeight: FontWeight.w800,
              color: CoresCrianca.ink,
            ),
          ),
        );
      },
    );
  }
}
