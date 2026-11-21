import 'package:flutter/services.dart';

/// Quem decide se as barras do Android (status em cima, navegação embaixo)
/// aparecem.
///
/// Antes só o player escondia as barras, e ao sair ele mostrava todas de
/// volta — então na abertura, na home e na área de pais elas ficavam ali
/// ocupando espaço. Agora o player e o resto do app passam por aqui, e a
/// escolha do pai (ver `Banco.esconderBarrasDoSistema`) vale para o app
/// inteiro.
///
/// `immersiveSticky`: um deslize na borda traz as barras por um instante e
/// elas somem sozinhas de novo — o Android não deixa um app tirá-las de vez.
abstract final class BarrasDoSistema {
  /// Começa escondido, igual ao padrão gravado no banco, para que a
  /// abertura já nasça em tela cheia antes do banco terminar de abrir.
  static bool _esconder = true;

  static bool get escondidas => _esconder;

  /// Aplica a escolha atual. É o estado "de repouso" do app.
  static Future<void> aplicar() => _esconder ? _telaCheia() : _mostrarTudo();

  /// Muda a escolha e aplica na hora.
  static Future<void> definir({required bool esconder}) {
    _esconder = esconder;
    return aplicar();
  }

  /// Durante o vídeo as barras somem sempre, qualquer que seja a escolha.
  static Future<void> entrarNoVideo() => _telaCheia();

  /// Ao sair do vídeo, volta para a escolha do pai — e não para "tudo
  /// visível", que era o que deixava a barra presa na home.
  static Future<void> sairDoVideo() => aplicar();

  static Future<void> _telaCheia() =>
      SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);

  static Future<void> _mostrarTudo() => SystemChrome.setEnabledSystemUIMode(
    SystemUiMode.manual,
    overlays: SystemUiOverlay.values,
  );
}
