import 'package:flutter/material.dart';

/// Paleta do Burrow — a "cabaninha": refúgio aconchegante, para todas as
/// idades.
///
/// Os tokens da marca ficam no topo, com os nomes da direção de arte
/// (`--bg-canvas`, `--brand-primary`…). Os nomes antigos (`pink`, `sky`,
/// `mint`…) continuam existindo porque o app inteiro os usa, mas agora
/// apontam para tons da mesma família: nada de pastel de berçário, tudo
/// puxado para violeta, coral, amarelo-luz e lavanda.
class CoresCrianca {
  const CoresCrianca._();

  // — Tokens da marca —

  /// `--bg-canvas`: creme quente de fundo.
  static const fundo = Color(0xFFFFF9EF);

  /// `--bg-surface`: cards e pílulas inativas.
  static const superficie = Color(0xFFFFFFFF);

  /// `--brand-primary`: violeta-ameixa — títulos, pílula ativa, wordmark.
  static const violeta = Color(0xFF4E3BB8);

  /// As dobras do pano no banner violeta.
  static const violetaClaro = Color(0xFF5A46C7);

  /// O "lábio" embaixo da pílula violeta.
  static const violetaFundo = Color(0xFF3A2B94);

  /// `--brand-secondary`: coral — foco, avatar principal, progresso.
  static const coral = Color(0xFFFF715B);

  /// O "lábio" do botão coral.
  static const coralFundo = Color(0xFFE0533E);

  /// `--accent-warm`: amarelo-luz — interior da cabaninha, play.
  static const amarelo = Color(0xFFFFD13B);

  /// `--accent-soft`: lavanda — dobras, bordas secundárias.
  static const lavanda = Color(0xFFA89CFA);

  /// `--tint-peach` e `--tint-lavender`: só nas manchas de fundo.
  static const tintaPessego = Color(0xFFFFF0EB);
  static const tintaLavanda = Color(0xFFF1EDFD);

  /// Borda das pílulas inativas.
  static const bordaSuave = Color(0xFFE4DDF8);

  /// Texto claro sobre violeta.
  static const cremeLavanda = Color(0xFFF2EEFF);

  /// `--text-main` e `--text-muted`.
  static const ink = Color(0xFF2D2264);
  static const inkSoft = Color(0xFF665C9E);

  // — Nomes antigos, remapeados —

  static const cream = fundo;
  static const pink = Color(0xFFFFD6CE);
  static const pinkDeep = coral;
  static const sky = Color(0xFFD9E2FB);
  static const skyDeep = Color(0xFFAFC0F2);
  static const sun = Color(0xFFFFE89A);
  static const sunDeep = amarelo;
  static const mint = Color(0xFFD5EEE2);
  static const mintDeep = Color(0xFF9FD6BD);
  static const grape = Color(0xFFDCD6FD);
  static const grapeDeep = lavanda;

  /// Contorno de peças claras sobre fundo claro — botão branco num cartão
  /// branco, campo de texto.
  static const contorno = bordaSuave;

  /// O fundo das miniaturas enquanto a imagem não chega: tons calmos da
  /// família, sem arco-íris.
  static const _ciclo = [tintaLavanda, tintaPessego, Color(0xFFEDEAF7)];

  static Color pastel(int indice) => _ciclo[indice % _ciclo.length];

  /// O relevo de baixo — o "lábio" que faz o botão parecer apertável. Sólido
  /// e sem blur, como antes, mas na cor da própria peça e curto: tátil sem
  /// virar brinquedo.
  static List<BoxShadow> sombra({double y = 4, double opacidade = 0.12}) => [
    BoxShadow(
      color: violeta.withValues(alpha: opacidade),
      offset: Offset(0, y),
      blurRadius: 0,
    ),
  ];

  /// O lábio numa cor dada — botão coral tem lábio coral mais fechado.
  static List<BoxShadow> labio(Color cor, {double y = 4}) => [
    BoxShadow(color: cor, offset: Offset(0, y), blurRadius: 0),
  ];

  /// Um tom mais fechado de [cor], para o lábio de botões de cor livre.
  static Color fechado(Color cor) {
    final hsl = HSLColor.fromColor(cor);
    return hsl.withLightness((hsl.lightness - 0.12).clamp(0.0, 1.0)).toColor();
  }

  /// Texto que se lê sobre [cor]: creme no escuro, tinta no claro.
  static Color textoSobre(Color cor) =>
      cor.computeLuminance() < 0.3 ? fundo : ink;

  /// Como [textoSobre], para letra grande e grossa (a inicial do avatar):
  /// aguenta creme até sobre coral e lavanda, como pede a marca, e só passa
  /// para tinta nos claros de verdade (amarelo, pastéis).
  static Color letraSobre(Color cor) =>
      cor.computeLuminance() < 0.45 ? fundo : ink;
}

/// A cor de um perfil, gravada como `#RRGGBB`. Sem cor ou com cor ilegível,
/// o coral da marca.
Color corDoPerfil(String? hex) {
  if (hex == null) return CoresCrianca.coral;
  final limpo = hex.replaceFirst('#', '');
  final valor = int.tryParse(limpo, radix: 16);
  if (valor == null) return CoresCrianca.coral;
  return Color(limpo.length == 6 ? 0xFF000000 | valor : valor);
}
