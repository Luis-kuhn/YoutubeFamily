import 'dart:async';
import 'dart:math';

import 'package:flutter/foundation.dart';

import 'guarda.dart';

/// O [EstadoDoControle] na memória, gravado a cada mudança, uma gravação por
/// vez. O tablet e o celular usam a mesma.
class MemoriaDoControle {
  MemoriaDoControle._(this._guarda, EstadoDoControle inicial)
    : estado = ValueNotifier(inicial);

  static Future<MemoriaDoControle> abrir(
    GuardaDoControle guarda, {
    Random? sorte,
  }) async {
    var inicial = await guarda.ler();
    if (inicial == null) {
      inicial = EstadoDoControle(aparelhoId: _novoId(sorte ?? Random.secure()));
      await guarda.gravar(inicial);
    }
    return MemoriaDoControle._(guarda, inicial);
  }

  final GuardaDoControle _guarda;
  final ValueNotifier<EstadoDoControle> estado;
  Future<void> _fila = Future.value();

  EstadoDoControle get atual => estado.value;

  /// Aplica [mudanca] sobre o estado mais recente e grava. Mudanças
  /// seguidas não se atropelam: cada uma vê a anterior já aplicada.
  Future<EstadoDoControle> atualizar(
    EstadoDoControle Function(EstadoDoControle) mudanca,
  ) {
    final feito = Completer<EstadoDoControle>();
    _fila = _fila.then((_) async {
      try {
        final novo = mudanca(estado.value);
        await _guarda.gravar(novo);
        estado.value = novo;
        feito.complete(novo);
      } catch (erro, pilha) {
        feito.completeError(erro, pilha);
      }
    });
    return feito.future;
  }

  static String _novoId(Random sorte) => [
    for (var i = 0; i < 16; i++)
      sorte.nextInt(256).toRadixString(16).padLeft(2, '0'),
  ].join();
}
