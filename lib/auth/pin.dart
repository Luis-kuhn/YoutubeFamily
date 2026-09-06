import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';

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

  /// PBKDF2-HMAC-SHA256, 100.000 iterações, salt de 16 bytes.
  ///
  /// Escolhido em vez de argon2/bcrypt porque `crypto` é puro Dart — sem
  /// FFI, sem bindings nativos por plataforma. Na Fire TV, onde o alvo de
  /// build já é mais estreito, isso remove uma variável inteira de risco.
  static const _iteracoes = 100000;
  static const _tamanhoDoHash = 32;

  static final _aleatorio = Random.secure();

  /// Gera `(hash, salt)`, ambos em base64 — prontos para gravar no banco.
  static ({String hash, String salt}) criarHash(String pin) {
    final salt = _gerarSalt();
    final hash = _derivar(pin, salt);
    return (hash: base64Encode(hash), salt: base64Encode(salt));
  }

  /// Confere um PIN digitado contra o hash e o salt gravados.
  static bool conferir({
    required String pin,
    required String hashArmazenado,
    required String saltArmazenado,
  }) {
    final salt = base64Decode(saltArmazenado);
    final calculado = _derivar(pin, salt);
    final esperado = base64Decode(hashArmazenado);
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
    var bloco = Uint8List.fromList(utf8.encode(pin) + salt);
    var resultado = Hmac(sha256, salt).convert(bloco).bytes;
    for (var i = 1; i < _iteracoes; i++) {
      resultado = Hmac(sha256, salt).convert(resultado).bytes;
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
class LimiteDeTentativas {
  LimiteDeTentativas();

  int _erros = 0;
  DateTime? _bloqueadoAte;

  /// `null` quando pode tentar agora; senão, quanto falta esperar.
  Duration? get espera {
    final ate = _bloqueadoAte;
    if (ate == null) return null;
    final falta = ate.difference(DateTime.now());
    return falta.isNegative ? null : falta;
  }

  void registrarErro() {
    _erros++;
    // 5 erros: 5s. 6: 10s. 7: 20s... dobra a cada erro além do quinto, até
    // um teto de 5 minutos — suficiente para desanimar tentativa por
    // tentativa sem travar o pai de verdade que errou o próprio PIN.
    if (_erros < 5) return;
    final dobras = _erros - 5;
    final segundos = (5 << dobras).clamp(5, 300);
    _bloqueadoAte = DateTime.now().add(Duration(seconds: segundos));
  }

  void registrarAcerto() {
    _erros = 0;
    _bloqueadoAte = null;
  }
}
