import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../auth/atalho_da_trava.dart';
import '../kid/cores.dart';
import '../l10n/idioma.dart';
import 'fofo.dart';
import 'marca.dart';
import 'tela_de_pausa.dart';

/// A camada por cima do app inteiro onde a "Trava rápida" mostra o cadeado
/// fechando e abrindo.
///
/// Mora no `builder` do `MaterialApp`, acima do navegador: o gesto pode vir
/// de qualquer tela, inclusive com o vídeo tocando, e a cena tem de cobrir
/// todas. Sem cena, não desenha nada e não pega toque nenhum.
class CamadaDaTrava extends StatelessWidget {
  const CamadaDaTrava({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.center,
      fit: StackFit.expand,
      children: [
        child,
        // A pausa pedida pelo celular do pai (o controle por perto), abaixo
        // do cadeado: a cena da trava rápida continua visível por cima dela.
        const Material(type: MaterialType.transparency, child: TelaDePausa()),
        // Acima do navegador não há `Material`: sem este, o texto da cena
        // herdaria o estilo de erro do app (monoespaçado e sublinhado).
        Material(
          type: MaterialType.transparency,
          child: ValueListenableBuilder<CenaDaTrava?>(
            valueListenable: AtalhoDaTrava.cena,
            builder: (context, cena, _) => CenaDoCadeado(cena: cena),
          ),
        ),
      ],
    );
  }
}

/// O cadeado grande no meio da tela, na bolha creme de aro violeta — a mesma
/// do botão "Pais", para o adulto ligar uma coisa à outra.
///
///  * [CenaDaTrava.fechando]: entra com a alça aberta, respirando, logo
///    depois do gesto, e sai quando a pergunta do Android abre;
///  * [CenaDaTrava.travou]: entra com a alça aberta, que desce de uma vez; o
///    corpo amassa com o golpe e sai um anel amarelo com estrelinhas;
///  * [CenaDaTrava.destravou]: entra fechado, a alça salta para cima e o anel
///    sai verde-menta.
///
/// O golpe espera a bolha terminar de entrar.
///
/// Sem cena (`null`), sai de cena encolhendo e some.
class CenaDoCadeado extends StatefulWidget {
  const CenaDoCadeado({super.key, required this.cena});

  final CenaDaTrava? cena;

  @override
  State<CenaDoCadeado> createState() => _CenaDoCadeadoState();
}

class _CenaDoCadeadoState extends State<CenaDoCadeado>
    with TickerProviderStateMixin {
  /// Entrada e saída: o fundo escurece e a bolha cresce.
  late final _presenca = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 380),
    reverseDuration: const Duration(milliseconds: 260),
  );

  /// O golpe: a alça mexendo, o corpo amassando, o anel e as estrelas.
  late final _acao = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1150),
  );

  /// O vaivém da espera, enquanto a pergunta do Android está aberta.
  late final _respira = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1300),
  );

  /// A última cena de verdade: continua desenhada durante a saída.
  CenaDaTrava? _mostrada;

  @override
  void initState() {
    super.initState();
    _presenca.addStatusListener((estado) {
      if (estado == AnimationStatus.dismissed && widget.cena == null) {
        setState(() => _mostrada = null);
      }
    });
    _entrar(widget.cena);
  }

  @override
  void didUpdateWidget(CenaDoCadeado anterior) {
    super.didUpdateWidget(anterior);
    if (widget.cena != anterior.cena) _entrar(widget.cena);
  }

  void _entrar(CenaDaTrava? cena) {
    if (cena == null) {
      _respira.stop();
      if (_mostrada != null) _presenca.reverse();
      return;
    }
    final vinhaDeFora =
        _mostrada == null ||
        _presenca.status == AnimationStatus.reverse ||
        _presenca.status == AnimationStatus.dismissed;
    _mostrada = cena;
    _acao.value = 0;
    if (cena == CenaDaTrava.fechando) {
      _respira.repeat(reverse: true);
    } else {
      _respira.stop();
      _respira.value = 0;
    }
    if (!vinhaDeFora) {
      if (cena != CenaDaTrava.fechando) _acao.forward(from: 0);
      return;
    }
    _presenca.forward().whenCompleteOrCancel(() {
      if (mounted && widget.cena == cena && cena != CenaDaTrava.fechando) {
        _acao.forward(from: 0);
      }
    });
  }

  @override
  void dispose() {
    _presenca.dispose();
    _acao.dispose();
    _respira.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cena = _mostrada;
    if (cena == null) return const SizedBox.shrink();
    final calmo = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    final lado = MediaQuery.sizeOf(context).shortestSide;
    final diametro = (lado * 0.38).clamp(120.0, 280.0);

    return GestureDetector(
      // Pega todo toque: a criança não mexe no app por baixo da cena.
      behavior: HitTestBehavior.opaque,
      onTap: () {},
      child: AnimatedBuilder(
        animation: Listenable.merge([_presenca, _acao, _respira]),
        builder: (context, _) =>
            _quadro(context, cena, diametro: diametro, calmo: calmo),
      ),
    );
  }

  Widget _quadro(
    BuildContext context,
    CenaDaTrava cena, {
    required double diametro,
    required bool calmo,
  }) {
    final presenca = _presenca.value;
    final entrada = Curves.easeOutBack.transform(presenca);
    final t = _acao.value;
    final respira = calmo ? 0.0 : Curves.easeInOut.transform(_respira.value);

    // A alça: 1 aberta, 0 fechada.
    final double abertura;
    // O amasso do corpo no golpe, de 0 a 1 e de volta a 0.
    var amasso = 0.0;
    // O pulinho da bolha inteira, em fração do diâmetro (negativo = sobe).
    var pulo = 0.0;
    switch (cena) {
      case CenaDaTrava.fechando:
        // Entreaberta, oscilando: convida a fechar.
        abertura = 0.92 + 0.08 * respira;
      case CenaDaTrava.travou:
        abertura = 1 - Curves.easeInCubic.transform(_intervalo(t, 0.0, 0.2));
        amasso = math.sin(math.pi * _intervalo(t, 0.18, 0.42));
      case CenaDaTrava.destravou:
        abertura = Curves.easeOutBack.transform(_intervalo(t, 0.04, 0.34));
        pulo = -0.06 * math.sin(math.pi * _intervalo(t, 0.02, 0.32));
    }
    final golpe = cena == CenaDaTrava.travou ? 0.18 : 0.06;
    final festa = calmo ? 0.0 : _intervalo(t, golpe, 1);
    final corDaFesta = cena == CenaDaTrava.destravou
        ? CoresCrianca.mintDeep
        : CoresCrianca.amarelo;

    final escalaDaBolha =
        (0.55 + 0.45 * entrada) * (1 + 0.025 * respira) * (1 - 0.04 * amasso);

    final textos = context.textos;
    final (titulo, detalhe) = switch (cena) {
      CenaDaTrava.fechando => (
        textos.travaTravando,
        textos.travaConfirmeNoAndroid,
      ),
      CenaDaTrava.travou => (
        textos.travaTravadoNo(Marca.nome),
        textos.travaParaDestravar,
      ),
      CenaDaTrava.destravou => (
        textos.travaDestravado,
        textos.travaSenhaDeTela,
      ),
    };
    // O texto novo salta quando a alça bate.
    final saltoDoTexto = cena == CenaDaTrava.fechando
        ? 1.0
        : 0.85 + 0.15 * Curves.easeOutBack.transform(_intervalo(t, golpe, 0.5));

    return Stack(
      alignment: Alignment.center,
      children: [
        // O fundo: violeta da marca, mais claro no meio, onde está o cadeado.
        Positioned.fill(
          child: Opacity(
            opacity: presenca.clamp(0.0, 1.0),
            child: const DecoratedBox(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  radius: 0.95,
                  colors: [Color(0xD95A46C7), Color(0xF22A1E73)],
                ),
              ),
            ),
          ),
        ),
        Opacity(
          opacity: presenca.clamp(0.0, 1.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                width: diametro * 2.4,
                height: diametro * 1.7,
                child: Stack(
                  alignment: Alignment.center,
                  clipBehavior: Clip.none,
                  children: [
                    if (festa > 0 && festa < 1) ...[
                      _anel(diametro, festa, corDaFesta),
                      _anel(diametro, _intervalo(festa, 0.18, 1), Colors.white),
                      ..._estrelas(diametro, festa),
                    ],
                    Transform.translate(
                      offset: Offset(0, pulo * diametro),
                      child: Transform.scale(
                        scale: escalaDaBolha,
                        child: Fofo(
                          circulo: true,
                          width: diametro,
                          height: diametro,
                          cor: const Color(0xFFFFF1DC),
                          aro: CoresCrianca.violeta,
                          larguraDoAro: diametro * 0.07,
                          labio: CoresCrianca.violetaFundo,
                          alturaDoLabio: diametro * 0.05,
                          child: CustomPaint(
                            size: Size.square(diametro * 0.6),
                            painter: PinturaDoCadeado(
                              abertura: abertura,
                              amasso: amasso,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Transform.scale(
                scale: saltoDoTexto,
                child: Semantics(
                  liveRegion: true,
                  label: '$titulo $detalhe',
                  child: ExcludeSemantics(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        TextoAdesivo(
                          titulo,
                          textAlign: TextAlign.center,
                          contorno: diametro * 0.035,
                          style: TextStyle(
                            fontWeight: FontWeight.w900,
                            fontSize: diametro * 0.19,
                            color: CoresCrianca.violeta,
                            decoration: TextDecoration.none,
                          ),
                        ),
                        SizedBox(height: diametro * 0.06),
                        Text(
                          detalhe,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: diametro * 0.085,
                            color: CoresCrianca.cremeLavanda,
                            decoration: TextDecoration.none,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  /// O anel que sai da bolha no golpe e se desfaz.
  Widget _anel(double diametro, double t, Color cor) {
    if (t <= 0 || t >= 1) return const SizedBox.shrink();
    final abre = Curves.easeOutCubic.transform(t);
    final lado = diametro * (1.0 + 0.75 * abre);
    return IgnorePointer(
      child: Container(
        width: lado,
        height: lado,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(
            color: cor.withValues(alpha: (1 - t) * 0.95),
            width: diametro * (0.07 - 0.05 * abre),
          ),
        ),
      ),
    );
  }

  /// Oito estrelinhas que saltam da bolha em roda, girando e sumindo.
  List<Widget> _estrelas(double diametro, double t) {
    const quantas = 8;
    final voo = Curves.easeOutCubic.transform(t);
    final some = 1 - Curves.easeIn.transform(_intervalo(t, 0.55, 1));
    return [
      for (var i = 0; i < quantas; i++)
        () {
          final angulo = -math.pi / 2 + i * 2 * math.pi / quantas + 0.3;
          // As pares voam mais longe: a roda não sai certinha demais.
          final distancia = diametro * (0.55 + (i.isEven ? 0.5 : 0.36) * voo);
          final tamanho =
              diametro * (i.isEven ? 0.2 : 0.15) * (0.4 + 0.6 * voo);
          return Transform.translate(
            offset: Offset(
              math.cos(angulo) * distancia,
              math.sin(angulo) * distancia,
            ),
            child: Transform.rotate(
              angle: (i.isEven ? 1 : -1) * voo * 1.4,
              child: Opacity(
                opacity: some.clamp(0.0, 1.0),
                child: EstrelaAdesivo(tamanho: tamanho),
              ),
            ),
          );
        }(),
    ];
  }
}

/// [t] levado ao trecho [inicio]–[fim], de 0 a 1.
double _intervalo(double t, double inicio, double fim) =>
    ((t - inicio) / (fim - inicio)).clamp(0.0, 1.0);

/// O cadeado violeta com o buraco da chave em amarelo — o mesmo do botão
/// "Pais" —, desenhado à mão para a alça poder abrir e fechar.
class PinturaDoCadeado extends CustomPainter {
  const PinturaDoCadeado({required this.abertura, this.amasso = 0});

  /// 0 = alça fechada, dentro do corpo; 1 = alça erguida e girada, com a
  /// perna direita para fora.
  final double abertura;

  /// O corpo achatado pelo golpe da alça, de 0 a 1.
  final double amasso;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.shortestSide;
    canvas.save();
    canvas.translate((size.width - s) / 2, (size.height - s) / 2);

    _alca(canvas, s);
    _corpo(canvas, s);

    canvas.restore();
  }

  void _alca(Canvas canvas, double s) {
    final esquerda = s * 0.31;
    final direita = s * 0.69;
    final ombro = s * 0.34;
    // A perna da direita é curta, como num cadeado de verdade: erguida, ela
    // sai do corpo; a da esquerda continua presa dentro dele.
    final pernaEsquerda = s * 0.74;
    final pernaDireita = s * 0.58;
    final eixo = Offset(esquerda, s * 0.47);

    final caminho = Path()
      ..moveTo(esquerda, pernaEsquerda)
      ..lineTo(esquerda, ombro)
      ..arcToPoint(
        Offset(direita, ombro),
        radius: Radius.circular((direita - esquerda) / 2),
      )
      ..lineTo(direita, pernaDireita);

    canvas.save();
    // Gira em torno da perna presa, e sobe.
    canvas.translate(eixo.dx, eixo.dy);
    canvas.rotate(-0.2 * abertura);
    canvas.translate(-eixo.dx, -eixo.dy - s * 0.15 * abertura);

    final espessura = s * 0.13;
    canvas.drawPath(
      caminho,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = espessura
        ..color = CoresCrianca.violetaFundo,
    );
    canvas.drawPath(
      caminho,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = espessura * 0.52
        ..color = const Color(0xFF8B7BF2),
    );
    canvas.restore();
  }

  void _corpo(Canvas canvas, double s) {
    canvas.save();
    // O amasso achata a partir do chão do cadeado.
    final chao = Offset(s * 0.5, s * 0.96);
    canvas.translate(chao.dx, chao.dy);
    canvas.scale(1 + 0.06 * amasso, 1 - 0.1 * amasso);
    canvas.translate(-chao.dx, -chao.dy);

    final corpo = RRect.fromLTRBR(
      s * 0.12,
      s * 0.44,
      s * 0.88,
      s * 0.91,
      Radius.circular(s * 0.15),
    );
    // A beirada de baixo, mais escura: o relevo de bala do app.
    canvas.drawRRect(
      corpo.shift(Offset(0, s * 0.05)),
      Paint()..color = CoresCrianca.violetaFundo,
    );
    canvas.drawRRect(
      corpo,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF7563E6), CoresCrianca.violeta],
        ).createShader(corpo.outerRect),
    );
    // O brilho no alto, à esquerda.
    canvas.drawRRect(
      RRect.fromLTRBR(
        s * 0.2,
        s * 0.5,
        s * 0.5,
        s * 0.56,
        Radius.circular(s * 0.03),
      ),
      Paint()..color = Colors.white.withValues(alpha: 0.3),
    );

    // O buraco da chave, em amarelo.
    final amarelo = Paint()..color = CoresCrianca.amarelo;
    canvas.drawCircle(Offset(s * 0.5, s * 0.645), s * 0.078, amarelo);
    canvas.drawRRect(
      RRect.fromLTRBR(
        s * 0.462,
        s * 0.65,
        s * 0.538,
        s * 0.79,
        Radius.circular(s * 0.035),
      ),
      amarelo,
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(PinturaDoCadeado antiga) =>
      antiga.abertura != abertura || antiga.amasso != amasso;
}
