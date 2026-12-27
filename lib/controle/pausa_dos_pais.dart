import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../dados/banco.dart';
import '../player/limite_de_volume.dart';
import 'memoria.dart';
import 'mensagens.dart';
import 'receptor.dart';

/// O que o celular do pai muda no tablet: a tela de pausa e o volume
/// máximo. É o [AplicadorDoEstado] do app de verdade.
///
/// A pausa é uma tela por cima do app inteiro (`TelaDePausa`, na camada da
/// trava), e o vídeo aberto pausa junto (`TelaDeReproducao` ouve [ativa]).
/// Ela fica gravada: fechar o app ou reiniciar o tablet não tira a pausa.
/// Sai pelo celular do pai, ou no próprio tablet com o PIN.
///
/// O volume é o mesmo "Volume máximo" dos ajustes (`LimiteDeVolume`), e não
/// um ajuste novo: o que o pai muda de longe e o que ele muda no tablet são
/// a mesma escolha, e uma não desfaz a outra escondida.
class PausaDosPais implements AplicadorDoEstado {
  PausaDosPais({required this.banco, required this.memoria}) {
    ativa.value = memoria.atual.pausado;
  }

  final Banco banco;
  final MemoriaDoControle memoria;

  /// Se a tela de pausa está na frente. Estático porque a camada da trava e
  /// a tela do vídeo ouvem sem ter onde receber a instância.
  static final ativa = ValueNotifier<bool>(false);

  static const _canal = MethodChannel('safeyoutube/dispositivo');

  @override
  EstadoDoTablet get atual => EstadoDoTablet(
    pausado: ativa.value,
    volumeMaximo: LimiteDeVolume.percentual,
  );

  @override
  Future<EstadoDoTablet> aplicar(EstadoDoTablet desejado) async {
    if (desejado.pausado != ativa.value) await pausar(desejado.pausado);
    final volume = desejado.volumeMaximo;
    if (volume != LimiteDeVolume.percentual) {
      await banco.definirVolumeMaximo(volume);
      await LimiteDeVolume.definir(volume);
      // O pai escolheu um volume para ouvir agora: o tablet vai para ele,
      // e não só deixa de passar dele. Sem limite, o volume fica onde está.
      if (volume != null) await _colocarVolume(volume);
    }
    return atual;
  }

  /// Liga ou tira a pausa. Também é o que o PIN no próprio tablet chama.
  Future<void> pausar(bool pausado) async {
    await memoria.atualizar((e) => e.copiar(pausado: pausado));
    ativa.value = pausado;
  }

  static Future<void> _colocarVolume(int percentual) async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) return;
    try {
      await _canal.invokeMethod<void>('colocarVolume', percentual);
    } on PlatformException {
      // O teto já vale; só o volume de agora não mudou.
    } on MissingPluginException {
      // Idem.
    }
  }
}
