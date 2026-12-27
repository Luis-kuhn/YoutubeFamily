/// O que este aparelho lembra do controle por perto: quem ele é, com quem
/// está pareado e se está pausado.
///
/// Num arquivo JSON e fora do banco, como o estado do Drive
/// (`lib/sincronia/estado_do_drive.dart`): é deste aparelho, não entra na
/// troca de catálogo nem na sincronização, e uma chave de pareamento nunca
/// pode ir parar num arquivo de catálogo. O volume máximo não fica aqui: ele
/// já mora no banco (`Banco.volumeMaximo`), e o controle só o muda.
library;

import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';

/// De que lado do controle o outro aparelho está.
enum Papel {
  /// O outro aparelho controla este (este é o tablet da criança).
  controlaEste,

  /// Este aparelho controla o outro (este é o celular do pai).
  controladoPorEste,
}

@immutable
class Pareado {
  const Pareado({
    required this.id,
    required this.nome,
    required this.chave,
    required this.papel,
    required this.pareadoEm,
    this.ultimaSequencia = 0,
  });

  /// O id que o outro aparelho anuncia. Fixo enquanto o app não for
  /// reinstalado lá.
  final String id;
  final String nome;
  final List<int> chave;
  final Papel papel;
  final DateTime pareadoEm;

  /// No tablet: a maior sequência já aceita deste celular. Pedido com
  /// sequência menor ou igual é repetição e é recusado.
  final int ultimaSequencia;

  Pareado comSequencia(int sequencia) => Pareado(
    id: id,
    nome: nome,
    chave: chave,
    papel: papel,
    pareadoEm: pareadoEm,
    ultimaSequencia: sequencia,
  );

  Map<String, Object?> paraJson() => {
    'id': id,
    'nome': nome,
    'chave': base64.encode(chave),
    'papel': papel.name,
    'pareadoEm': pareadoEm.toUtc().toIso8601String(),
    'ultimaSequencia': ultimaSequencia,
  };

  static Pareado? deJson(Object? json) {
    if (json is! Map) return null;
    final id = json['id'];
    final nome = json['nome'];
    final chave = json['chave'];
    final papel = Papel.values.asNameMap()[json['papel']];
    final em = DateTime.tryParse('${json['pareadoEm']}');
    final sequencia = json['ultimaSequencia'];
    if (id is! String || nome is! String || chave is! String) return null;
    if (papel == null || em == null) return null;
    try {
      return Pareado(
        id: id,
        nome: nome,
        chave: base64.decode(chave),
        papel: papel,
        pareadoEm: em,
        ultimaSequencia: sequencia is int ? sequencia : 0,
      );
    } on FormatException {
      return null;
    }
  }
}

@immutable
class EstadoDoControle {
  const EstadoDoControle({
    required this.aparelhoId,
    this.pareados = const [],
    this.pausado = false,
    this.ultimaSequenciaEnviada = 0,
  });

  /// Quem este aparelho é para os outros. Sorteado na primeira vez.
  final String aparelhoId;
  final List<Pareado> pareados;

  /// Se a tela de pausa está cobrindo o app. Guardado para sobreviver ao
  /// app fechado e ao aparelho reiniciado: desligar e ligar o tablet não
  /// pode ser o jeito de sair da pausa.
  final bool pausado;

  /// No celular: a última sequência mandada, para a próxima ser maior
  /// mesmo se o relógio do aparelho voltar atrás.
  final int ultimaSequenciaEnviada;

  Iterable<Pareado> get quemControlaEste =>
      pareados.where((p) => p.papel == Papel.controlaEste);

  Iterable<Pareado> get controladosPorEste =>
      pareados.where((p) => p.papel == Papel.controladoPorEste);

  Pareado? pareado(String id, Papel papel) {
    for (final p in pareados) {
      if (p.id == id && p.papel == papel) return p;
    }
    return null;
  }

  EstadoDoControle copiar({
    List<Pareado>? pareados,
    bool? pausado,
    int? ultimaSequenciaEnviada,
  }) => EstadoDoControle(
    aparelhoId: aparelhoId,
    pareados: pareados ?? this.pareados,
    pausado: pausado ?? this.pausado,
    ultimaSequenciaEnviada:
        ultimaSequenciaEnviada ?? this.ultimaSequenciaEnviada,
  );

  /// Põe ou troca o pareado com o mesmo id e papel: parear de novo o mesmo
  /// aparelho troca a chave, e não deixa dois.
  EstadoDoControle comPareado(Pareado novo) => copiar(
    pareados: [
      for (final p in pareados)
        if (!(p.id == novo.id && p.papel == novo.papel)) p,
      novo,
    ],
  );

  EstadoDoControle semPareado(String id, Papel papel) => copiar(
    pareados: [
      for (final p in pareados)
        if (!(p.id == id && p.papel == papel)) p,
    ],
  );

  Map<String, Object?> paraJson() => {
    'aparelhoId': aparelhoId,
    'pareados': [for (final p in pareados) p.paraJson()],
    'pausado': pausado,
    'ultimaSequenciaEnviada': ultimaSequenciaEnviada,
  };

  /// Arquivo estragado vira `null`, e quem lê começa do zero. O pior caso é
  /// parear de novo.
  static EstadoDoControle? deJson(Object? json) {
    if (json is! Map) return null;
    final id = json['aparelhoId'];
    if (id is! String || id.isEmpty) return null;
    final lista = json['pareados'];
    final sequencia = json['ultimaSequenciaEnviada'];
    return EstadoDoControle(
      aparelhoId: id,
      pareados: [
        if (lista is List)
          for (final item in lista) ?Pareado.deJson(item),
      ],
      pausado: json['pausado'] == true,
      ultimaSequenciaEnviada: sequencia is int ? sequencia : 0,
    );
  }
}

/// Onde o [EstadoDoControle] mora. Os testes usam [GuardaDoControleNaMemoria].
abstract interface class GuardaDoControle {
  /// `null`: nunca gravado (ou arquivo estragado).
  Future<EstadoDoControle?> ler();
  Future<void> gravar(EstadoDoControle estado);
}

class GuardaDoControleNaMemoria implements GuardaDoControle {
  GuardaDoControleNaMemoria([this.estado]);

  EstadoDoControle? estado;

  @override
  Future<EstadoDoControle?> ler() async => estado;

  @override
  Future<void> gravar(EstadoDoControle estado) async => this.estado = estado;
}

/// `controle_por_perto.json` na pasta de suporte do app, que outros apps
/// não leem.
class GuardaDoControleEmArquivo implements GuardaDoControle {
  Future<File> _arquivo() async {
    final pasta = await getApplicationSupportDirectory();
    return File('${pasta.path}/controle_por_perto.json');
  }

  @override
  Future<EstadoDoControle?> ler() async {
    try {
      final arquivo = await _arquivo();
      if (!await arquivo.exists()) return null;
      return EstadoDoControle.deJson(jsonDecode(await arquivo.readAsString()));
    } on FormatException {
      return null;
    } on FileSystemException {
      return null;
    }
  }

  /// Grava num temporário e renomeia: o app morto no meio da gravação não
  /// deixa meio arquivo (e com ele um tablet que esqueceu que estava
  /// pausado).
  @override
  Future<void> gravar(EstadoDoControle estado) async {
    final arquivo = await _arquivo();
    final temporario = File('${arquivo.path}.novo');
    await temporario.writeAsString(jsonEncode(estado.paraJson()), flush: true);
    await temporario.rename(arquivo.path);
  }
}
