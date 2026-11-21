import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart' show compute;

/// PIN local de 4 dígitos — §5.
///
/// Sem conta no aparelho: e-mail e senha só existem na sincronização, para
/// separar catálogos no servidor. O PIN é o único portão local, verificado
/// sem rede.
///
/// **Sinceridade sobre a segurança**: 4 dígitos são 10.000 combinações;
/// quem tiver acesso ao arquivo do banco quebra qualquer hash em segundos.
/// A proteção real é o armazenamento privado do app (sandbox do Android) +
/// o atraso escalonado após tentativas erradas — não o hash em si. O PIN
/// tranca a curiosidade de uma criança, não um ataque dedicado.
class Pin {
  const Pin._();

  /// HMAC-SHA256 encadeado 100.000 vezes, com salt de 16 bytes.
  ///
  /// **Não é PBKDF2**, embora o espírito seja o mesmo: o PBKDF2 soma (XOR)
  /// todas as rodadas, e aqui vale só a última. Para o que o PIN protege
  /// (ver acima) a diferença não importa — e trocar o algoritmo agora
  /// invalidaria todo PIN já gravado.
  ///
  /// Escolhido em vez de argon2/bcrypt porque `crypto` é puro Dart — sem
  /// FFI, sem bindings nativos por plataforma. Na Fire TV, onde o alvo de
  /// build já é mais estreito, isso remove uma variável inteira de risco.
  static const _iteracoes = 100000;
  static const _tamanhoDoHash = 32;

  static final _aleatorio = Random.secure();

  /// Gera `(hash, salt)`, ambos em base64 — prontos para gravar no banco.
  ///
  /// Num isolate à parte, como [conferir].
  static Future<({String hash, String salt})> criarHash(String pin) =>
      compute(_criarHashAgora, pin);

  /// Confere um PIN digitado contra o hash e o salt gravados.
  ///
  /// **Roda num isolate à parte.** São 100.000 rodadas de HMAC: medido
  /// ~250 ms num Mac, e o Fire Stick é 32-bit — feito na thread da
  /// interface, a tela congelava com a rodinha de "conferindo" parada, e o
  /// controle parecia ter perdido o clique.
  static Future<bool> conferir({
    required String pin,
    required String hashArmazenado,
    required String saltArmazenado,
  }) => compute(_conferirAgora, (
    pin: pin,
    hash: hashArmazenado,
    salt: saltArmazenado,
  ));

  static ({String hash, String salt}) _criarHashAgora(String pin) {
    final salt = _gerarSalt();
    final hash = _derivar(pin, salt);
    return (hash: base64Encode(hash), salt: base64Encode(salt));
  }

  static bool _conferirAgora(({String pin, String hash, String salt}) m) {
    final salt = base64Decode(m.salt);
    final calculado = _derivar(m.pin, salt);
    final esperado = base64Decode(m.hash);
    return _iguaisEmTempoConstante(calculado, esperado);
  }

  static Uint8List _gerarSalt() {
    final salt = Uint8List(16);
    for (var i = 0; i < salt.length; i++) {
      salt[i] = _aleatorio.nextInt(256);
    }
    return salt;
  }

  static Uint8List _derivar(String pin, Uint8List salt) {
    // Um `Hmac` só para as 100.000 rodadas: a chave é a mesma em todas, e
    // recriá-lo a cada volta era alocação jogada fora. O resultado é
    // idêntico — os PINs já gravados continuam conferindo.
    final hmac = Hmac(sha256, salt);
    final bloco = Uint8List.fromList(utf8.encode(pin) + salt);
    var resultado = hmac.convert(bloco).bytes;
    for (var i = 1; i < _iteracoes; i++) {
      resultado = hmac.convert(resultado).bytes;
    }
    return Uint8List.fromList(resultado.take(_tamanhoDoHash).toList());
  }

  /// Comparação que não vaza tempo pela posição do primeiro byte diferente.
  ///
  /// `==` de List sai assim que acha uma diferença — um atacante medindo
  /// tempo de resposta poderia inferir o hash byte a byte. Aqui não: sempre
  /// percorre tudo.
  static bool _iguaisEmTempoConstante(List<int> a, List<int> b) {
    if (a.length != b.length) return false;
    var diferenca = 0;
    for (var i = 0; i < a.length; i++) {
      diferenca |= a[i] ^ b[i];
    }
    return diferenca == 0;
  }
}

/// Atraso escalonado após tentativas erradas — a proteção que de fato
/// importa, já que 4 dígitos por si só não protegem nada.
///
/// Só a regra, sem estado: quem guarda a contagem é o banco
/// (`TentativasDoPin`), para ela sobreviver a fechar o teclado e a matar o
/// app.
abstract final class LimiteDeTentativas {
  /// Erros tolerados antes do primeiro bloqueio.
  static const errosLivres = 4;

  static const _teto = Duration(minutes: 5);

  /// Quanto a porta fica fechada depois do erro número [erros].
  /// `null` = não fecha.
  ///
  /// 5 erros: 5s. 6: 10s. 7: 20s... dobra a cada erro além do quinto, até
  /// um teto de 5 minutos — suficiente para desanimar tentativa por
  /// tentativa sem travar o pai de verdade que errou o próprio PIN.
  static Duration? bloqueioDepoisDe(int erros) {
    if (erros <= errosLivres) return null;
    // As dobras param em 6 ANTES do shift. Com a contagem agora persistida
    // ela cresce sem limite, e `5 << 62` estoura para negativo no inteiro
    // de 64 bits (no web o shift é de 32 bits, estoura bem antes) — o
    // `clamp` depois do shift transformaria o teto de 5 minutos em 5
    // segundos justamente para quem mais insistiu.
    final dobras = (erros - errosLivres - 1).clamp(0, 6);
    final atraso = Duration(seconds: 5 << dobras);
    return atraso > _teto ? _teto : atraso;
  }
}
