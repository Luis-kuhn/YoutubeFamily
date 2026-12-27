import 'dart:math' as math;

import 'package:flutter/widgets.dart';

/// Classe de tela — a ÚNICA distinção estrutural do app.
///
/// Como tudo roda em paisagem, celular deitado, tablet e TV diferem em
/// tamanho, não em forma. Por isso existe um layout só, parametrizado por
/// [Escala.fator], e não dois layouts para manter em paralelo.
///
/// A classe muda a *estrutura* em pouquíssimos lugares — basicamente
/// overscan, se o nome da marca cabe ao lado do coelho na home, e a decisão
/// de trocar campo de texto por uma rota dedicada (o teclado de tela cheia
/// da Fire OS cobre tudo).
enum ClasseDeTela {
  /// Celular deitado. Sem overscan, barras mais enxutas.
  compacta,

  /// Tablet em paisagem. Sem overscan.
  media,

  /// TV. Margem de overscan, foco sempre visível.
  tv,
}

/// Tamanhos derivados da largura da tela — §10 e §12.
///
/// Um único [LayoutBuilder], no shell, constrói isto e injeta na árvore.
/// Nenhuma tela chama `MediaQuery` para medir: todas leem daqui. É o que
/// impede a volta dos números mágicos espalhados (o `crossAxisCount: 2` e o
/// `width: 160` que existiam antes).
class Escala extends InheritedWidget {
  const Escala({
    super.key,
    required this.classe,
    required this.fator,
    required this.tamanho,
    required super.child,
  });

  final ClasseDeTela classe;

  /// Tamanho real da área disponível. O overscan é uma fração DESTE valor —
  /// fixar pixels aqui daria margem errada em toda TV fora de 1280×720.
  final Size tamanho;

  /// Multiplicador de tudo que é tamanho. Deriva da largura, com teto e piso
  /// para o texto não virar nem formiga no celular nem outdoor no tablet.
  final double fator;

  bool get ehTv => classe == ClasseDeTela.tv;

  /// Largura do card de vídeo. Manda no tamanho da prateleira inteira.
  double get larguraCard => 200 * fator;

  /// Altura da prateleira: card 16:9 + espaço do título e do canal.
  double get alturaPrateleira => larguraCard * 9 / 16 + 100 * fator;

  /// Lado mínimo de tudo que a criança toca.
  ///
  /// Criança abaixo dos 7 anos erra alvo pequeno muito mais que adulto
  /// (Hourcade, UMD; Anthony et al., UF) — os 48 dp de adulto do Material
  /// não bastam. 56 dp é o piso no celular, e cresce com a tela.
  double get alvoDaCrianca => math.max(56, 60 * fator);

  double get espaco => 16 * fator;
  double get raio => 22 * fator;

  /// Margem de segurança para o corte da TV — §12.
  ///
  /// TVs recortam a borda da imagem (overscan). 5% é a recomendação do
  /// Android TV. Fora da TV é zero: não há corte nenhum a compensar.
  EdgeInsets get overscan => ehTv
      ? EdgeInsets.symmetric(
          horizontal: tamanho.width * 0.05,
          vertical: tamanho.height * 0.05,
        )
      : EdgeInsets.zero;

  /// Tipografia: sempre `escala.t(tamanhoBase)`, nunca um número solto.
  double t(double base) => base * fator;

  static Escala de(BuildContext context) {
    final encontrada = context.dependOnInheritedWidgetOfExactType<Escala>();
    assert(
      encontrada != null,
      'Escala não encontrada: falta um ShellPaisagem acima.',
    );
    return encontrada!;
  }

  /// Deriva a escala de uma largura. Função pura, testável sem widget.
  static ({ClasseDeTela classe, double fator}) calcular({
    required double largura,
    required bool ehTv,
  }) {
    final classe = ehTv
        ? ClasseDeTela.tv
        : largura < 760
        ? ClasseDeTela.compacta
        : ClasseDeTela.media;

    // Referência 1000dp ≈ tablet em paisagem. O clamp evita que um celular
    // pequeno encolha o texto a ponto de não se ler, e que uma TV de 1920dp
    // lógicos infle tudo a ponto de caber três cards na tela.
    final fator = (largura / 1000).clamp(0.85, 1.35).toDouble();

    return (classe: classe, fator: fator);
  }

  @override
  bool updateShouldNotify(Escala anterior) =>
      classe != anterior.classe ||
      fator != anterior.fator ||
      tamanho != anterior.tamanho;
}
