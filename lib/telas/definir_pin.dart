import 'package:flutter/material.dart';

import '../auth/pin.dart';
import '../dados/banco.dart';
import '../l10n/idioma.dart';
import 'teclado_de_pin.dart';

/// Primeiro acesso à área de pais — cria o PIN deste aparelho.
///
/// Dois passos empilhados (digitar, confirmar), reaproveitando o mesmo
/// [TecladoDePin] duas vezes: se os dois PINs não baterem, a segunda tela
/// fecha e o pai tenta de novo do zero — mais simples que tentar comparar
/// dentro de um único teclado com estado próprio.
class DefinirPin {
  const DefinirPin._();

  /// Conduz o fluxo inteiro e devolve quando o PIN foi gravado com sucesso
  /// ou o pai desistiu (voltou).
  static Future<bool> conduzir(BuildContext context, Banco banco) async {
    final navigator = Navigator.of(context);

    final primeiro = await navigator.push<String>(
      MaterialPageRoute(
        builder: (rota) => TecladoDePin(
          titulo: rota.textos.pinCrie,
          aoDefinir: (pin) => Navigator.of(context).pop(pin),
        ),
      ),
    );
    if (primeiro == null) return false;

    if (!context.mounted) return false;
    final confirmado = await navigator.push<bool>(
      MaterialPageRoute(
        builder: (rota) => TecladoDePin(
          titulo: rota.textos.pinConfirme,
          aoDefinir: (pin) => Navigator.of(context).pop(pin == primeiro),
        ),
      ),
    );

    if (confirmado != true) return false;

    final hash = await Pin.criarHash(primeiro);
    await banco.definirPin(hash: hash.hash, salt: hash.salt);
    return true;
  }
}
