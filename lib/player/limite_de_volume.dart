import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// O "Volume máximo" dos ajustes: até onde o volume do aparelho sobe
/// enquanto um vídeo toca.
///
/// Guarda a escolha do pai (lida do banco ao abrir o app, ver
/// `Banco.volumeMaximo`) e liga a trava nativa só durante o vídeo. Quem
/// segura o volume de verdade é o Android (`TravaDeVolume.kt`): a tecla de
/// volume não passa pelo Dart, e quando passasse o volume já teria subido.
///
/// Só durante o vídeo, e não no app inteiro, porque é ali que sai som. Fora
/// dele o adulto sobe o volume se quiser; no próximo vídeo o volume desce de
/// novo para o teto antes do primeiro som. Ao sair do vídeo o volume não
/// volta ao que era antes: devolver o volume alto na home só preparava o
/// susto do vídeo seguinte.
abstract final class LimiteDeVolume {
  static const _canal = MethodChannel('safeyoutube/dispositivo');

  /// As escolhas que o pai tem, de 10 em 10. Não existe 100%: seria o
  /// mesmo que sem limite. Nem 0%: vídeo mudo é outro ajuste.
  static const minimo = 10;
  static const maximo = 90;
  static const passo = 10;

  /// Onde o limite começa quando o pai o liga.
  static const inicial = 50;

  static int? _percentual;

  /// Telas de vídeo abertas agora. Contador e não `bool`: se uma tela de
  /// vídeo um dia substituir outra, a nova abre antes de a velha fechar, e
  /// o "saí" da velha não pode soltar a trava da nova.
  static int _videosAbertos = 0;

  /// Se a trava está ligada no lado nativo — para não mandar "soltar" a
  /// cada vídeo de quem nunca ligou limite nenhum.
  static bool _travado = false;

  /// A escolha atual, em porcentagem. `null` = sem limite.
  static int? get percentual => _percentual;

  /// Muda a escolha. Com um vídeo aberto, vale na hora.
  static Future<void> definir(int? percentual) {
    assert(
      percentual == null || (percentual >= minimo && percentual <= maximo),
      'Volume máximo fora de $minimo–$maximo: $percentual',
    );
    _percentual = percentual;
    return _aplicar();
  }

  /// Antes do primeiro som do vídeo: se o volume estiver acima do teto, ele
  /// desce aqui.
  static Future<void> entrarNoVideo() {
    _videosAbertos++;
    return _aplicar();
  }

  static Future<void> sairDoVideo() {
    if (_videosAbertos > 0) _videosAbertos--;
    return _aplicar();
  }

  /// Se este aparelho deixa o app mexer no volume.
  ///
  /// Só o Android deixa: o iOS não dá a app nenhum jeito de mudar o volume
  /// do aparelho. E mesmo no Android há aparelhos de volume fixo,
  /// que entregam o som a uma TV ou caixa com volume próprio.
  ///
  /// Num widget test o canal sem handler nunca responde: chame sem esperar
  /// no carregamento da tela.
  static Future<bool> disponivel() async {
    if (!_noAndroid) return false;
    try {
      return await _canal.invokeMethod<bool>('volumeLimitavel') ?? false;
    } on PlatformException {
      return false;
    } on MissingPluginException {
      return false;
    }
  }

  static bool get _noAndroid =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  static Future<void> _aplicar() async {
    final percentual = _percentual;
    if (_videosAbertos > 0 && percentual != null) {
      _travado = true;
      await _chamar('travarVolume', percentual);
    } else if (_travado) {
      _travado = false;
      await _chamar('soltarVolume');
    }
  }

  static Future<void> _chamar(String metodo, [Object? argumento]) async {
    if (!_noAndroid) return;
    try {
      await _canal.invokeMethod<void>(metodo, argumento);
    } on PlatformException {
      // Build antigo sem o método, ou o aparelho recusou. O vídeo toca do
      // mesmo jeito — perder o limite não pode custar o vídeo.
    } on MissingPluginException {
      // Idem.
    }
  }
}
