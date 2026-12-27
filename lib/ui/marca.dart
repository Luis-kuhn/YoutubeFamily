import 'package:flutter/material.dart';

import '../kid/cores.dart';
import '../l10n/idioma.dart';

/// A marca do app: a cabaninha de panos e o nome.
///
/// O app nasceu como "SafeYoutube" e foi para a loja como **Burrow**. O
/// símbolo é uma cabaninha de cobertores — pano coral à esquerda, pano
/// violeta (ou creme, no fundo escuro) à direita, a dobra lavanda e a luz
/// amarela acesa lá dentro. O coelho saiu: a marca é para todas as idades.
///
/// Emblema e nome são recortes da arte original (`arte/`), feitos por
/// `tool/marca/arte_test.dart` — nada redesenhado à mão. Tudo que mostra a
/// marca dentro do app passa por aqui, para uma tela não divergir da outra.
class Marca {
  const Marca._();

  static const nome = 'Burrow';
  static String get slogan => Idioma.textos.marcaSlogan;

  /// Largura sobre altura dos recortes em `assets/marca/`.
  static const proporcaoDoEmblema = 535 / 384;
  static const proporcaoDoNome = 1730 / 384;
  static const proporcaoDoLogoAdesivo = 1379 / 384;
  static const proporcaoDaCabaninhaAdesivo = 494 / 384;
}

/// O logo "adesivo" das telas claras: cabaninha e nome com contorno branco
/// e sombra, como na referência. [altura] é a da peça inteira, contorno
/// incluído. Sem [mostrarNome], só a cabaninha.
class LogoAdesivo extends StatelessWidget {
  const LogoAdesivo({super.key, required this.altura, this.mostrarNome = true});

  final double altura;
  final bool mostrarNome;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: Marca.nome,
      image: true,
      child: Image.asset(
        mostrarNome
            ? 'assets/marca/logo_adesivo.png'
            : 'assets/marca/cabaninha_adesivo.png',
        height: altura,
        width:
            altura *
            (mostrarNome
                ? Marca.proporcaoDoLogoAdesivo
                : Marca.proporcaoDaCabaninhaAdesivo),
        fit: BoxFit.contain,
        filterQuality: FilterQuality.medium,
        excludeFromSemantics: true,
      ),
    );
  }
}

/// Os cenários ilustrados das telas da criança (céu, nuvens, morrinhos e os
/// bichinhos nos cantos), recortados das artes de referência por
/// `tool/marca/cenarios_test.dart`.
enum Cenario {
  seletor('assets/cenarios/seletor.jpg'),
  home('assets/cenarios/home.jpg'),
  abertura('assets/cenarios/abertura.jpg');

  const Cenario(this.arquivo);
  final String arquivo;
}

/// O cenário cobrindo a tela, preso embaixo: os morrinhos e os bichinhos
/// ficam sempre visíveis, e o que sobra em telas mais largas que 16:9 é o
/// céu de cima, cortado.
class FundoIlustrado extends StatelessWidget {
  const FundoIlustrado(this.cenario, {super.key});

  final Cenario cenario;

  @override
  Widget build(BuildContext context) =>
      FundoDeImagem(imagem: AssetImage(cenario.arquivo));
}

/// Uma imagem cobrindo a tela, atrás de tudo: o cenário, o tema que a
/// criança escolheu, a foto da galeria.
class FundoDeImagem extends StatelessWidget {
  const FundoDeImagem({
    super.key,
    required this.imagem,
    this.alinhamento = Alignment.bottomCenter,
    this.reserva,
  });

  final ImageProvider imagem;

  /// O que fica sempre à vista quando a tela é mais larga ou mais alta que
  /// a imagem. Embaixo, por padrão: é onde as artes têm o chão.
  final Alignment alinhamento;

  /// O que mostrar se a imagem não abrir. Nulo, o creme do shell.
  final Widget? reserva;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, r) {
        // Decodificar no tamanho da tela: a arte tem 1920 de largura, e no
        // Fire Stick (32-bit, pouca RAM) cada pixel a mais pesa.
        final dpr = MediaQuery.devicePixelRatioOf(context);
        final largura = r.maxWidth.isFinite
            ? (r.maxWidth * dpr).ceil().clamp(1, 1920)
            : 1920;
        return IgnorePointer(
          child: RepaintBoundary(
            child: Image(
              image: ResizeImage.resizeIfNeeded(largura, null, imagem),
              fit: BoxFit.cover,
              alignment: alinhamento,
              width: r.maxWidth,
              height: r.maxHeight,
              gaplessPlayback: true,
              filterQuality: FilterQuality.medium,
              excludeFromSemantics: true,
              errorBuilder: reserva == null ? null : (_, _, _) => reserva!,
            ),
          ),
        );
      },
    );
  }
}

/// O emblema da cabaninha. [escuro] troca o pano violeta por creme, para
/// aparecer sobre o violeta da marca.
class Cabaninha extends StatelessWidget {
  const Cabaninha({super.key, required this.altura, this.escuro = false});

  final double altura;
  final bool escuro;

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      escuro
          ? 'assets/marca/cabaninha_creme.png'
          : 'assets/marca/cabaninha.png',
      height: altura,
      width: altura * Marca.proporcaoDoEmblema,
      fit: BoxFit.contain,
      filterQuality: FilterQuality.medium,
      excludeFromSemantics: true,
    );
  }
}

/// O nome escrito, no desenho da marca (sans arredondada). [tamanho] é a
/// altura da caixa do nome, da base ao topo do "B".
class NomeBurrow extends StatelessWidget {
  const NomeBurrow({super.key, required this.tamanho, this.escuro = false});

  final double tamanho;

  /// Nome em creme, para fundo violeta.
  final bool escuro;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: Marca.nome,
      child: Image.asset(
        escuro ? 'assets/marca/nome_creme.png' : 'assets/marca/nome.png',
        height: tamanho,
        width: tamanho * Marca.proporcaoDoNome,
        fit: BoxFit.contain,
        filterQuality: FilterQuality.medium,
        excludeFromSemantics: true,
      ),
    );
  }
}

/// Emblema e nome lado a lado — o cabeçalho das telas.
///
/// [altura] é a altura do emblema; o nome acompanha na proporção do logo
/// horizontal da arte.
class LogoBurrow extends StatelessWidget {
  const LogoBurrow({
    super.key,
    required this.altura,
    this.mostrarNome = true,
    this.escuro = false,
  });

  final double altura;
  final bool mostrarNome;
  final bool escuro;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: Marca.nome,
      excludeSemantics: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Cabaninha(altura: altura, escuro: escuro),
          if (mostrarNome) ...[
            SizedBox(width: altura * 0.28),
            NomeBurrow(tamanho: altura * 0.6, escuro: escuro),
          ],
        ],
      ),
    );
  }
}

/// O fundo das telas claras: creme, com duas manchas orgânicas bem difusas
/// nos cantos (lavanda em cima à direita, pêssego embaixo à esquerda). Só
/// profundidade — sem cenário, sem bicho, sem confete.
class FundoBurrow extends StatelessWidget {
  const FundoBurrow({super.key});

  @override
  Widget build(BuildContext context) {
    return const IgnorePointer(
      child: RepaintBoundary(
        child: CustomPaint(
          painter: _PintorDeManchas(),
          child: SizedBox.expand(),
        ),
      ),
    );
  }
}

class _PintorDeManchas extends CustomPainter {
  const _PintorDeManchas();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    canvas.drawRect(Offset.zero & size, Paint()..color = CoresCrianca.fundo);

    void mancha(Offset centro, double raio, Color cor) {
      final rect = Rect.fromCircle(center: centro, radius: raio);
      canvas.drawOval(
        rect,
        Paint()
          ..shader = RadialGradient(
            colors: [cor, cor.withValues(alpha: 0)],
            stops: const [0.35, 1],
          ).createShader(rect),
      );
    }

    final r = (w > h ? w : h) * 0.34;
    mancha(Offset(w * 1.02, -h * 0.08), r, CoresCrianca.tintaLavanda);
    mancha(Offset(-w * 0.04, h * 1.06), r * 1.1, CoresCrianca.tintaPessego);
  }

  @override
  bool shouldRepaint(covariant _PintorDeManchas antigo) => false;
}

/// O fundo do banner: violeta inteiro, com duas curvas largas mais claras
/// nos cantos de baixo — as dobras do pano.
class PintorDoBanner extends CustomPainter {
  const PintorDoBanner();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    canvas.drawRect(Offset.zero & size, Paint()..color = CoresCrianca.violeta);
    final dobra = Paint()..color = CoresCrianca.violetaClaro;

    canvas.drawPath(
      Path()
        ..moveTo(0, h * 0.62)
        ..cubicTo(w * 0.16, h * 0.70, w * 0.30, h * 0.88, w * 0.36, h)
        ..lineTo(0, h)
        ..close(),
      dobra,
    );
    canvas.drawPath(
      Path()
        ..moveTo(w, h * 0.55)
        ..cubicTo(w * 0.86, h * 0.66, w * 0.74, h * 0.86, w * 0.70, h)
        ..lineTo(w, h)
        ..close(),
      dobra,
    );
  }

  @override
  bool shouldRepaint(covariant PintorDoBanner antigo) => false;
}
