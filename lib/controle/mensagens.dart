/// O que o celular do pai e o tablet da criança dizem um ao outro no
/// controle por perto — ver `docs/controle-por-perto.md`.
///
/// **O pai manda um estado, não um comando.** "Fique pausado, com volume
/// máximo de 40%" e nunca "abaixe 10%". Mandar o mesmo estado duas vezes dá
/// no mesmo, e o tablet responde sempre com o estado em que ficou: o pai
/// sabe se chegou e vê também o que a criança ou outro adulto mudou ali.
///
/// Cada mensagem é um objeto JSON numa linha. Depois do pareamento, as
/// mensagens vão assinadas (HMAC-SHA256) com a chave que só os dois
/// aparelhos pareados têm, e com um número de sequência que só cresce: quem
/// estiver na mesma rede não forja nem repete um pedido.
///
/// Este arquivo não sabe de rede, de Flutter nem de banco.
library;

import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';

/// A versão do protocolo. Muda só quando um aparelho antigo deixaria de
/// entender o novo.
const versaoDoProtocolo = 1;

/// Os tipos de mensagem.
abstract final class Tipo {
  /// Celular → tablet: começa o pareamento (só com o tablet esperando um).
  static const parearInicio = 'parear-inicio';

  /// Tablet → celular: a chave pública do tablet.
  static const parearResposta = 'parear-resposta';

  /// Tablet → celular: o adulto confirmou o código no tablet. Assinada com
  /// a chave nova, o que prova ao celular que os dois chegaram à mesma.
  static const parearOk = 'parear-ok';

  /// Celular → tablet: o estado desejado. Sem estado, só pergunta.
  static const estado = 'estado';

  /// Tablet → celular: o estado em que o tablet ficou.
  static const aplicado = 'aplicado';

  /// Tablet → celular: pedido recusado, com o motivo.
  static const recusado = 'recusado';
}

/// O pedido "sincronize agora", que vai DENTRO de um pedido de estado.
///
/// O celular do pai, depois de mandar vídeos novos para o Google Drive, pede
/// ao tablet uma rodada do Drive na hora, sem esperar a de 5 minutos dele.
/// É o único "comando" do protocolo, e é inofensivo do mesmo jeito que o
/// estado: sincronizar duas vezes dá no mesmo. Vai como um campo a mais do
/// pedido de estado, e não como um tipo novo, para um tablet com o app de
/// antes desta versão continuar respondendo (ele só ignora o campo, e a
/// resposta vem sem [resposta]).
abstract final class PedidoDeSincronia {
  /// Celular → tablet, no pedido de estado: `true`.
  static const campo = 'sincronizar';

  /// Tablet → celular, na resposta: `true` se vai sincronizar agora,
  /// `false` se o tablet não está ligado ao Google Drive.
  static const resposta = 'sincronia';
}

/// Por que o tablet recusou um pedido. Cada um tem uma frase na tela do pai.
abstract final class Motivo {
  /// O tablet não conhece este celular (foi desfeito o pareamento lá).
  static const desconhecido = 'desconhecido';

  /// Assinatura errada ou sequência repetida.
  static const assinatura = 'assinatura';

  /// O tablet não está esperando pareamento.
  static const naoPareando = 'nao-pareando';

  /// Mensagem que o tablet não entende (versão nova demais, por exemplo).
  static const invalida = 'invalida';
}

/// O que o pai controla no tablet.
@immutable
class EstadoDoTablet {
  const EstadoDoTablet({required this.pausado, required this.volumeMaximo});

  /// A tela de pausa cobrindo o app.
  final bool pausado;

  /// O teto do volume em porcentagem (10 a 90), o mesmo "Volume máximo" dos
  /// ajustes. `null` = sem limite.
  final int? volumeMaximo;

  EstadoDoTablet copiar({bool? pausado, int? Function()? volumeMaximo}) =>
      EstadoDoTablet(
        pausado: pausado ?? this.pausado,
        volumeMaximo: volumeMaximo != null ? volumeMaximo() : this.volumeMaximo,
      );

  Map<String, Object?> paraJson() => {
    'pausado': pausado,
    'volumeMaximo': volumeMaximo,
  };

  /// `null` se o JSON não for um estado válido: o pedido inteiro é
  /// recusado, e nunca aplicado pela metade.
  static EstadoDoTablet? deJson(Object? json) {
    if (json is! Map) return null;
    final pausado = json['pausado'];
    final volume = json['volumeMaximo'];
    if (pausado is! bool) return null;
    if (volume != null && (volume is! int || volume < 10 || volume > 90)) {
      return null;
    }
    return EstadoDoTablet(pausado: pausado, volumeMaximo: volume as int?);
  }

  @override
  bool operator ==(Object other) =>
      other is EstadoDoTablet &&
      other.pausado == pausado &&
      other.volumeMaximo == volumeMaximo;

  @override
  int get hashCode => Object.hash(pausado, volumeMaximo);

  @override
  String toString() =>
      'EstadoDoTablet(pausado: $pausado, volume: $volumeMaximo)';
}

/// Assinatura e conferência das mensagens depois do pareamento.
abstract final class Assinatura {
  static const campo = 'mac';

  /// A mensagem com o campo [campo] preenchido.
  static Map<String, Object?> assinar(
    Map<String, Object?> mensagem,
    List<int> chave,
  ) => {...mensagem, campo: _mac(mensagem, chave)};

  /// Se a mensagem veio de quem tem a [chave]. Compara em tempo constante.
  static bool confere(Map<String, Object?> mensagem, List<int> chave) {
    final recebido = mensagem[campo];
    if (recebido is! String) return false;
    final esperado = _mac(mensagem, chave);
    if (recebido.length != esperado.length) return false;
    var diferenca = 0;
    for (var i = 0; i < esperado.length; i++) {
      diferenca |= recebido.codeUnitAt(i) ^ esperado.codeUnitAt(i);
    }
    return diferenca == 0;
  }

  static String _mac(Map<String, Object?> mensagem, List<int> chave) {
    final semMac = Map.of(mensagem)..remove(campo);
    return base64Url.encode(
      Hmac(sha256, chave).convert(utf8.encode(canonico(semMac))).bytes,
    );
  }

  /// JSON com as chaves em ordem, em qualquer profundidade: os dois lados
  /// precisam assinar exatamente os mesmos bytes.
  @visibleForTesting
  static String canonico(Object? valor) {
    if (valor is Map) {
      final chaves = valor.keys.map((c) => c as String).toList()..sort();
      return '{${chaves.map((c) => '${jsonEncode(c)}:${canonico(valor[c])}').join(',')}}';
    }
    if (valor is List) return '[${valor.map(canonico).join(',')}]';
    return jsonEncode(valor);
  }
}
