import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

/// Descobre se o app está rodando numa TV — §12.
///
/// Duas fontes, porque nenhuma sozinha é confiável:
///
///  * **Nativa** (`MethodChannel`): pergunta ao Android se o aparelho tem
///    `FEATURE_LEANBACK` ou está em `UI_MODE_TYPE_TELEVISION`. É a resposta
///    certa, mas só existe no Android.
///  * **Primeira tecla direcional**: se chegar uma seta ou um OK antes de
///    qualquer toque, é controle remoto ou teclado — liga o modo TV mesmo
///    que a checagem nativa tenha dito não. Cobre teclado Bluetooth ligado
///    a um tablet, e qualquer aparelho que a checagem nativa não reconheça.
class ModoTv {
  ModoTv._();

  static const _canal = MethodChannel('safeyoutube/dispositivo');

  /// Notifica quando o modo muda, para a árvore reconstruir.
  static final ValueNotifier<bool> ativo = ValueNotifier<bool>(false);

  static Future<void> detectar() async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) return;
    try {
      final resposta = await _canal.invokeMethod<bool>('ehTv');
      if (resposta ?? false) _ligar();
    } on PlatformException {
      // Canal ausente (build antigo, outra plataforma): fica com o
      // fallback da tecla direcional. Não é motivo para derrubar o app.
    } on MissingPluginException {
      // Idem.
    }
  }

  static void _ligar() {
    if (ativo.value) return;
    ativo.value = true;
  }

  /// Liga o realce de foco desde o primeiro quadro.
  ///
  /// Sem isto o Android começa em `FocusHighlightMode.touch`, e nesse modo
  /// o `onShowFocusHighlight` NUNCA dispara — o app abre na TV com um item
  /// focado e sem nenhum anel desenhado, parecendo que nada está
  /// selecionado, até o usuário apertar uma tecla à toa para "acordar".
  static void realceSempreVisivel() {
    FocusManager.instance.highlightStrategy =
        FocusHighlightStrategy.alwaysTraditional;
  }

  /// Teclas que denunciam um controle remoto.
  ///
  /// `final` e não `const`: `LogicalKeyboardKey` sobrescreve `==`, e Dart
  /// não aceita isso num set constante.
  static final _teclasDeControle = <LogicalKeyboardKey>{
    LogicalKeyboardKey.arrowUp,
    LogicalKeyboardKey.arrowDown,
    LogicalKeyboardKey.arrowLeft,
    LogicalKeyboardKey.arrowRight,
    LogicalKeyboardKey.select,
    LogicalKeyboardKey.gameButtonA,
  };

  /// Envolve a raiz do app: observa a primeira tecla direcional e liga o
  /// modo TV. Nunca consome o evento — só observa.
  static Widget observador({required Widget child}) {
    return Focus(
      canRequestFocus: false,
      skipTraversal: true,
      onKeyEvent: (_, evento) {
        if (evento is KeyDownEvent &&
            _teclasDeControle.contains(evento.logicalKey)) {
          _ligar();
        }
        return KeyEventResult.ignored;
      },
      child: child,
    );
  }
}
