/// O pareamento do controle por perto: como o celular do pai e o tablet
/// chegam a uma chave que só os dois têm, sem servidor.
///
/// Os dois trocam chaves públicas X25519 pela rede e calculam o mesmo
/// segredo. Quem estiver na mesma rede vê as chaves públicas, mas não chega
/// ao segredo. O que sobra é alguém NO MEIO trocando as chaves dos dois;
/// contra isso, cada aparelho mostra um código de 6 dígitos tirado do
/// segredo, e o adulto confere se os dois códigos batem antes de confirmar
/// no tablet. Com alguém no meio, cada lado teria um segredo diferente e os
/// códigos não bateriam. É o mesmo esquema da "comparação numérica" do
/// pareamento Bluetooth.
library;

import 'dart:convert';

import 'package:crypto/crypto.dart' as crypto;
import 'package:cryptography/cryptography.dart';

/// Um lado do pareamento, do início até a chave.
class LadoDoPareamento {
  LadoDoPareamento._(this._par, this.publica);

  final SimpleKeyPair _par;

  /// A chave pública deste lado, para mandar ao outro.
  final List<int> publica;

  static final _x25519 = X25519();

  static Future<LadoDoPareamento> comecar() async {
    final par = await _x25519.newKeyPair();
    final publica = await par.extractPublicKey();
    return LadoDoPareamento._(par, publica.bytes);
  }

  /// O resultado com a chave pública do outro lado. Chave de tamanho
  /// errado vira [FormatException]: o pareamento para ali.
  Future<ResultadoDoPareamento> concluir(List<int> publicaDoOutro) async {
    if (publicaDoOutro.length != 32) {
      throw const FormatException('Chave pública com tamanho errado');
    }
    final segredo = await _x25519.sharedSecretKey(
      keyPair: _par,
      remotePublicKey: SimplePublicKey(
        publicaDoOutro,
        type: KeyPairType.x25519,
      ),
    );
    return ResultadoDoPareamento.doSegredo(await segredo.extractBytes());
  }
}

/// O que os dois lados têm igual no fim: a chave das mensagens e o código
/// que o adulto confere.
class ResultadoDoPareamento {
  ResultadoDoPareamento._(this.chave, this.codigo);

  /// Chave e código saem do segredo por caminhos separados: mostrar o
  /// código na tela não revela nada da chave.
  factory ResultadoDoPareamento.doSegredo(List<int> segredo) {
    final chave = crypto.Hmac(
      crypto.sha256,
      segredo,
    ).convert(utf8.encode('burrow-controle-chave-v1')).bytes;
    final bytesDoCodigo = crypto.Hmac(
      crypto.sha256,
      segredo,
    ).convert(utf8.encode('burrow-controle-codigo-v1')).bytes;
    final numero =
        ((bytesDoCodigo[0] << 24) |
            (bytesDoCodigo[1] << 16) |
            (bytesDoCodigo[2] << 8) |
            bytesDoCodigo[3]) %
        1000000;
    return ResultadoDoPareamento._(chave, numero.toString().padLeft(6, '0'));
  }

  final List<int> chave;

  /// Seis dígitos, com zeros à esquerda.
  final String codigo;

  /// "123 456": separado no meio, para o adulto conferir de olho.
  String get codigoParaMostrar =>
      '${codigo.substring(0, 3)} ${codigo.substring(3)}';
}
