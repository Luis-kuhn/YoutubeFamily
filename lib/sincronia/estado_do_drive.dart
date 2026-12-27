/// O que este aparelho lembra da sincronização, entre uma rodada e outra.
///
/// Fica num arquivo JSON e não no banco, como no AppAmamenta: se ficasse
/// numa tabela, gravar o estado no fim da rodada seria uma mudança no banco,
/// e a mudança no banco é o que dispara a rodada seguinte. Também não entra
/// na troca de catálogo nem viaja para o Drive: é deste aparelho.
library;

import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';

@immutable
class EstadoDoDrive {
  const EstadoDoDrive({
    this.email,
    this.arquivoId,
    this.versao,
    this.somaLocal,
    this.emDiaEm,
  });

  /// A conta escolhida ao conectar. Nulo: sincronização desligada.
  final String? email;

  /// O `catalogo.jsonl` do Drive e a versão dele no fim da última rodada.
  final String? arquivoId;
  final int? versao;

  /// A soma do catálogo DESTE aparelho no fim da última rodada. Com ela e a
  /// versão acima, a rodada que não tem nada a fazer custa uma chamada.
  final String? somaLocal;

  /// Quando a última rodada terminou em dia.
  final DateTime? emDiaEm;

  bool get conectado => email != null;

  static const desligado = EstadoDoDrive();

  /// A conta nova começa do zero: o arquivo e as marcas de outra conta não
  /// valem para esta.
  factory EstadoDoDrive.conectado(String email) => EstadoDoDrive(email: email);

  EstadoDoDrive emDia({
    required String? arquivoId,
    required int? versao,
    required String somaLocal,
    required DateTime agora,
  }) => EstadoDoDrive(
    email: email,
    arquivoId: arquivoId,
    versao: versao,
    somaLocal: somaLocal,
    emDiaEm: agora,
  );

  Map<String, Object?> paraJson() => {
    'email': email,
    'arquivoId': arquivoId,
    'versao': versao,
    'somaLocal': somaLocal,
    'emDiaEm': emDiaEm?.toUtc().toIso8601String(),
  };

  /// Arquivo estragado ou de outra versão vira "desligado", nunca erro: o
  /// pior caso é o pai conectar de novo.
  static EstadoDoDrive deJson(Object? json) {
    if (json is! Map) return desligado;
    String? texto(String chave) =>
        json[chave] is String ? json[chave] as String : null;
    final versao = json['versao'];
    return EstadoDoDrive(
      email: texto('email'),
      arquivoId: texto('arquivoId'),
      versao: versao is int ? versao : null,
      somaLocal: texto('somaLocal'),
      emDiaEm: DateTime.tryParse(texto('emDiaEm') ?? ''),
    );
  }

  @override
  bool operator ==(Object other) =>
      other is EstadoDoDrive &&
      other.email == email &&
      other.arquivoId == arquivoId &&
      other.versao == versao &&
      other.somaLocal == somaLocal &&
      other.emDiaEm == emDiaEm;

  @override
  int get hashCode => Object.hash(email, arquivoId, versao, somaLocal, emDiaEm);
}

/// Onde o [EstadoDoDrive] mora. Os testes usam [GuardaNaMemoria].
abstract interface class GuardaDoEstado {
  Future<EstadoDoDrive> ler();
  Future<void> gravar(EstadoDoDrive estado);
}

class GuardaNaMemoria implements GuardaDoEstado {
  GuardaNaMemoria([this.estado = EstadoDoDrive.desligado]);

  EstadoDoDrive estado;

  @override
  Future<EstadoDoDrive> ler() async => estado;

  @override
  Future<void> gravar(EstadoDoDrive estado) async => this.estado = estado;
}

/// `sincronia_drive.json` na pasta de suporte do app.
class GuardaEmArquivo implements GuardaDoEstado {
  Future<File> _arquivo() async {
    final pasta = await getApplicationSupportDirectory();
    return File('${pasta.path}/sincronia_drive.json');
  }

  @override
  Future<EstadoDoDrive> ler() async {
    try {
      final arquivo = await _arquivo();
      if (!await arquivo.exists()) return EstadoDoDrive.desligado;
      return EstadoDoDrive.deJson(jsonDecode(await arquivo.readAsString()));
    } catch (e) {
      debugPrint('estado do Drive ilegível: ${e.runtimeType}');
      return EstadoDoDrive.desligado;
    }
  }

  @override
  Future<void> gravar(EstadoDoDrive estado) async {
    final arquivo = await _arquivo();
    // Escreve ao lado e troca: o app pode morrer no meio da gravação.
    final temporario = File('${arquivo.path}.tmp');
    await temporario.writeAsString(jsonEncode(estado.paraJson()), flush: true);
    await temporario.rename(arquivo.path);
  }
}
