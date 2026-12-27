import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import 'idioma.dart';

/// Conta ao lado nativo do Android a língua que o pai escolheu nos Ajustes.
///
/// Os avisos do "Compartilhar" (`ReceberCompartilhamentoActivity`) saem sem
/// o Flutter, com os textos de `res/values*/strings.xml`. Sem escolha, o
/// Android acha sozinho a mesma língua que o app (a do aparelho, ou o
/// inglês de `values/`); com escolha, só sabe dela por aqui.
abstract final class LinguaDoAndroid {
  static const _canal = MethodChannel('safeyoutube/dispositivo');

  /// [escolhida] `null` apaga a escolha: o Android volta à do aparelho.
  ///
  /// Sem esperar a resposta: num widget test o canal nunca responde, e a
  /// língua das telas não depende dele.
  static void contar(Lingua? escolhida) {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) return;
    unawaited(_enviar(escolhida));
  }

  static Future<void> _enviar(Lingua? escolhida) async {
    try {
      await _canal.invokeMethod<void>('definirLingua', escolhida?.codigo);
    } on PlatformException catch (erro) {
      debugPrint('O Android não guardou a língua: $erro');
    } on MissingPluginException {
      // Uma versão do lado nativo sem o método: os avisos seguem o aparelho.
    }
  }
}
