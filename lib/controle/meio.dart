/// Por onde o controle por perto chega: a interface que a rede local
/// (`rede_local.dart`) e o Nearby implementam.
///
/// O protocolo (`receptor.dart`, `controle_do_pai.dart`) só conhece isto:
/// anunciar, buscar, conectar, mandar e receber objetos JSON. Trocar ou
/// somar um meio não mexe no protocolo nem no pareamento.
library;

import 'package:flutter/foundation.dart';

/// Como o tablet se apresenta a quem está buscando.
@immutable
class Apresentacao {
  const Apresentacao({
    required this.id,
    required this.nome,
    required this.pareando,
  });

  final String id;
  final String nome;

  /// Se o tablet está esperando um pareamento agora. O celular só oferece
  /// para parear os que estão.
  final bool pareando;
}

/// Um tablet que respondeu à busca, por um meio.
@immutable
class Encontrado {
  const Encontrado({
    required this.apresentacao,
    required this.meio,
    required this.endereco,
  });

  final Apresentacao apresentacao;

  /// Quem achou: é por ele que se conecta.
  final MeioDoControle meio;

  /// Opaco para o protocolo: cada meio sabe o que guarda aqui.
  final Object endereco;

  String get id => apresentacao.id;
}

/// Uma conversa aberta entre os dois aparelhos.
abstract interface class Conexao {
  /// As mensagens que chegam. Termina quando a conexão cai ou fecha.
  Stream<Map<String, Object?>> get mensagens;

  void enviar(Map<String, Object?> mensagem);

  Future<void> fechar();
}

/// O tablet anunciando: responde às buscas e recebe conexões.
abstract interface class Anuncio {
  Stream<Conexao> get conexoes;

  /// Troca o que o tablet diz de si (por exemplo, ao começar a esperar um
  /// pareamento) sem derrubar o anúncio.
  set apresentacao(Apresentacao nova);

  Future<void> parar();
}

abstract interface class MeioDoControle {
  /// Para a tela e o diagnóstico: "rede local", "por perto".
  String get nome;

  /// Se este aparelho pode usar o meio agora (o Nearby, por exemplo, não
  /// existe na Fire TV nem antes do Android 13).
  Future<bool> disponivel();

  Future<Anuncio> anunciar(Apresentacao eu);

  /// Os tablets que responderem durante [duracao]. Um mesmo tablet pode
  /// aparecer mais de uma vez; quem ouve descarta repetidos.
  Stream<Encontrado> buscar({Duration duracao});

  Future<Conexao> conectar(Encontrado tablet);
}
