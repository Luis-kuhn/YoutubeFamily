import 'package:flutter/material.dart';

/// Paleta e ciclo de cores do modo criança — §10.
///
/// Mesmos hex do documento e do protótipo Next.js irmão (`lib/kid/cores.ts`).
/// Cores de categoria entram em ciclo por índice, para toda coleção ganhar
/// uma cor sem o pai precisar configurar nada.
class CoresCrianca {
  const CoresCrianca._();

  static const cream = Color(0xFFFFF7EC);
  static const pink = Color(0xFFFFB4C6);
  static const pinkDeep = Color(0xFFFF8FAE);
  static const sky = Color(0xFF9FE0E8);
  static const skyDeep = Color(0xFF6FCBD8);
  static const sun = Color(0xFFFFD866);
  static const sunDeep = Color(0xFFFFC233);
  static const mint = Color(0xFFB7EAC0);
  static const mintDeep = Color(0xFF8EDD9E);
  static const grape = Color(0xFFD9BCEF);
  static const grapeDeep = Color(0xFFC79BE6);
  static const ink = Color(0xFF4A4458);
  static const inkSoft = Color(0xFF7A7288);

  static const _ciclo = [pink, sun, mint, grape, sky];

  static Color pastel(int indice) => _ciclo[indice % _ciclo.length];

  /// Sombra sólida deslocada — o traço que define o visual (§10). Sem blur,
  /// de propósito: é o que dá o efeito "adesivo".
  static List<BoxShadow> sombra({
    double y = 6,
    double opacidade = 0.13,
  }) => [
    BoxShadow(
      color: Color.fromRGBO(160, 140, 180, opacidade),
      offset: Offset(0, y),
      blurRadius: 0,
    ),
  ];
}

/// Emojis padrão para coleções sem ícone escolhido pelo pai.
const emojiColecaoPadrao = '📺';
