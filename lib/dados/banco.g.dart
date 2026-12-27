// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'banco.dart';

// ignore_for_file: type=lint
class $FamiliasTable extends Familias with TableInfo<$FamiliasTable, Familia> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $FamiliasTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _atualizadoEmMeta = const VerificationMeta(
    'atualizadoEm',
  );
  @override
  late final GeneratedColumn<DateTime> atualizadoEm = GeneratedColumn<DateTime>(
    'atualizado_em',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _deletadoEmMeta = const VerificationMeta(
    'deletadoEm',
  );
  @override
  late final GeneratedColumn<DateTime> deletadoEm = GeneratedColumn<DateTime>(
    'deletado_em',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _nomeMeta = const VerificationMeta('nome');
  @override
  late final GeneratedColumn<String> nome = GeneratedColumn<String>(
    'nome',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _criadaEmMeta = const VerificationMeta(
    'criadaEm',
  );
  @override
  late final GeneratedColumn<DateTime> criadaEm = GeneratedColumn<DateTime>(
    'criada_em',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    atualizadoEm,
    deletadoEm,
    nome,
    criadaEm,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'familias';
  @override
  VerificationContext validateIntegrity(
    Insertable<Familia> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('atualizado_em')) {
      context.handle(
        _atualizadoEmMeta,
        atualizadoEm.isAcceptableOrUnknown(
          data['atualizado_em']!,
          _atualizadoEmMeta,
        ),
      );
    }
    if (data.containsKey('deletado_em')) {
      context.handle(
        _deletadoEmMeta,
        deletadoEm.isAcceptableOrUnknown(data['deletado_em']!, _deletadoEmMeta),
      );
    }
    if (data.containsKey('nome')) {
      context.handle(
        _nomeMeta,
        nome.isAcceptableOrUnknown(data['nome']!, _nomeMeta),
      );
    } else if (isInserting) {
      context.missing(_nomeMeta);
    }
    if (data.containsKey('criada_em')) {
      context.handle(
        _criadaEmMeta,
        criadaEm.isAcceptableOrUnknown(data['criada_em']!, _criadaEmMeta),
      );
    } else if (isInserting) {
      context.missing(_criadaEmMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Familia map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Familia(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      atualizadoEm: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}atualizado_em'],
      ),
      deletadoEm: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}deletado_em'],
      ),
      nome: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nome'],
      )!,
      criadaEm: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}criada_em'],
      )!,
    );
  }

  @override
  $FamiliasTable createAlias(String alias) {
    return $FamiliasTable(attachedDatabase, alias);
  }
}

class Familia extends DataClass implements Insertable<Familia> {
  final String id;
  final DateTime? atualizadoEm;
  final DateTime? deletadoEm;
  final String nome;
  final DateTime criadaEm;
  const Familia({
    required this.id,
    this.atualizadoEm,
    this.deletadoEm,
    required this.nome,
    required this.criadaEm,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    if (!nullToAbsent || atualizadoEm != null) {
      map['atualizado_em'] = Variable<DateTime>(atualizadoEm);
    }
    if (!nullToAbsent || deletadoEm != null) {
      map['deletado_em'] = Variable<DateTime>(deletadoEm);
    }
    map['nome'] = Variable<String>(nome);
    map['criada_em'] = Variable<DateTime>(criadaEm);
    return map;
  }

  FamiliasCompanion toCompanion(bool nullToAbsent) {
    return FamiliasCompanion(
      id: Value(id),
      atualizadoEm: atualizadoEm == null && nullToAbsent
          ? const Value.absent()
          : Value(atualizadoEm),
      deletadoEm: deletadoEm == null && nullToAbsent
          ? const Value.absent()
          : Value(deletadoEm),
      nome: Value(nome),
      criadaEm: Value(criadaEm),
    );
  }

  factory Familia.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Familia(
      id: serializer.fromJson<String>(json['id']),
      atualizadoEm: serializer.fromJson<DateTime?>(json['atualizadoEm']),
      deletadoEm: serializer.fromJson<DateTime?>(json['deletadoEm']),
      nome: serializer.fromJson<String>(json['nome']),
      criadaEm: serializer.fromJson<DateTime>(json['criadaEm']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'atualizadoEm': serializer.toJson<DateTime?>(atualizadoEm),
      'deletadoEm': serializer.toJson<DateTime?>(deletadoEm),
      'nome': serializer.toJson<String>(nome),
      'criadaEm': serializer.toJson<DateTime>(criadaEm),
    };
  }

  Familia copyWith({
    String? id,
    Value<DateTime?> atualizadoEm = const Value.absent(),
    Value<DateTime?> deletadoEm = const Value.absent(),
    String? nome,
    DateTime? criadaEm,
  }) => Familia(
    id: id ?? this.id,
    atualizadoEm: atualizadoEm.present ? atualizadoEm.value : this.atualizadoEm,
    deletadoEm: deletadoEm.present ? deletadoEm.value : this.deletadoEm,
    nome: nome ?? this.nome,
    criadaEm: criadaEm ?? this.criadaEm,
  );
  Familia copyWithCompanion(FamiliasCompanion data) {
    return Familia(
      id: data.id.present ? data.id.value : this.id,
      atualizadoEm: data.atualizadoEm.present
          ? data.atualizadoEm.value
          : this.atualizadoEm,
      deletadoEm: data.deletadoEm.present
          ? data.deletadoEm.value
          : this.deletadoEm,
      nome: data.nome.present ? data.nome.value : this.nome,
      criadaEm: data.criadaEm.present ? data.criadaEm.value : this.criadaEm,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Familia(')
          ..write('id: $id, ')
          ..write('atualizadoEm: $atualizadoEm, ')
          ..write('deletadoEm: $deletadoEm, ')
          ..write('nome: $nome, ')
          ..write('criadaEm: $criadaEm')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, atualizadoEm, deletadoEm, nome, criadaEm);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Familia &&
          other.id == this.id &&
          other.atualizadoEm == this.atualizadoEm &&
          other.deletadoEm == this.deletadoEm &&
          other.nome == this.nome &&
          other.criadaEm == this.criadaEm);
}

class FamiliasCompanion extends UpdateCompanion<Familia> {
  final Value<String> id;
  final Value<DateTime?> atualizadoEm;
  final Value<DateTime?> deletadoEm;
  final Value<String> nome;
  final Value<DateTime> criadaEm;
  final Value<int> rowid;
  const FamiliasCompanion({
    this.id = const Value.absent(),
    this.atualizadoEm = const Value.absent(),
    this.deletadoEm = const Value.absent(),
    this.nome = const Value.absent(),
    this.criadaEm = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  FamiliasCompanion.insert({
    required String id,
    this.atualizadoEm = const Value.absent(),
    this.deletadoEm = const Value.absent(),
    required String nome,
    required DateTime criadaEm,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       nome = Value(nome),
       criadaEm = Value(criadaEm);
  static Insertable<Familia> custom({
    Expression<String>? id,
    Expression<DateTime>? atualizadoEm,
    Expression<DateTime>? deletadoEm,
    Expression<String>? nome,
    Expression<DateTime>? criadaEm,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (atualizadoEm != null) 'atualizado_em': atualizadoEm,
      if (deletadoEm != null) 'deletado_em': deletadoEm,
      if (nome != null) 'nome': nome,
      if (criadaEm != null) 'criada_em': criadaEm,
      if (rowid != null) 'rowid': rowid,
    });
  }

  FamiliasCompanion copyWith({
    Value<String>? id,
    Value<DateTime?>? atualizadoEm,
    Value<DateTime?>? deletadoEm,
    Value<String>? nome,
    Value<DateTime>? criadaEm,
    Value<int>? rowid,
  }) {
    return FamiliasCompanion(
      id: id ?? this.id,
      atualizadoEm: atualizadoEm ?? this.atualizadoEm,
      deletadoEm: deletadoEm ?? this.deletadoEm,
      nome: nome ?? this.nome,
      criadaEm: criadaEm ?? this.criadaEm,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (atualizadoEm.present) {
      map['atualizado_em'] = Variable<DateTime>(atualizadoEm.value);
    }
    if (deletadoEm.present) {
      map['deletado_em'] = Variable<DateTime>(deletadoEm.value);
    }
    if (nome.present) {
      map['nome'] = Variable<String>(nome.value);
    }
    if (criadaEm.present) {
      map['criada_em'] = Variable<DateTime>(criadaEm.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('FamiliasCompanion(')
          ..write('id: $id, ')
          ..write('atualizadoEm: $atualizadoEm, ')
          ..write('deletadoEm: $deletadoEm, ')
          ..write('nome: $nome, ')
          ..write('criadaEm: $criadaEm, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ResponsaveisTable extends Responsaveis
    with TableInfo<$ResponsaveisTable, Responsavel> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ResponsaveisTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _atualizadoEmMeta = const VerificationMeta(
    'atualizadoEm',
  );
  @override
  late final GeneratedColumn<DateTime> atualizadoEm = GeneratedColumn<DateTime>(
    'atualizado_em',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _deletadoEmMeta = const VerificationMeta(
    'deletadoEm',
  );
  @override
  late final GeneratedColumn<DateTime> deletadoEm = GeneratedColumn<DateTime>(
    'deletado_em',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _familiaIdMeta = const VerificationMeta(
    'familiaId',
  );
  @override
  late final GeneratedColumn<String> familiaId = GeneratedColumn<String>(
    'familia_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES familias (id)',
    ),
  );
  static const VerificationMeta _emailMeta = const VerificationMeta('email');
  @override
  late final GeneratedColumn<String> email = GeneratedColumn<String>(
    'email',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _senhaHashMeta = const VerificationMeta(
    'senhaHash',
  );
  @override
  late final GeneratedColumn<String> senhaHash = GeneratedColumn<String>(
    'senha_hash',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _pinHashMeta = const VerificationMeta(
    'pinHash',
  );
  @override
  late final GeneratedColumn<String> pinHash = GeneratedColumn<String>(
    'pin_hash',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _criadoEmMeta = const VerificationMeta(
    'criadoEm',
  );
  @override
  late final GeneratedColumn<DateTime> criadoEm = GeneratedColumn<DateTime>(
    'criado_em',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    atualizadoEm,
    deletadoEm,
    familiaId,
    email,
    senhaHash,
    pinHash,
    criadoEm,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'responsaveis';
  @override
  VerificationContext validateIntegrity(
    Insertable<Responsavel> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('atualizado_em')) {
      context.handle(
        _atualizadoEmMeta,
        atualizadoEm.isAcceptableOrUnknown(
          data['atualizado_em']!,
          _atualizadoEmMeta,
        ),
      );
    }
    if (data.containsKey('deletado_em')) {
      context.handle(
        _deletadoEmMeta,
        deletadoEm.isAcceptableOrUnknown(data['deletado_em']!, _deletadoEmMeta),
      );
    }
    if (data.containsKey('familia_id')) {
      context.handle(
        _familiaIdMeta,
        familiaId.isAcceptableOrUnknown(data['familia_id']!, _familiaIdMeta),
      );
    } else if (isInserting) {
      context.missing(_familiaIdMeta);
    }
    if (data.containsKey('email')) {
      context.handle(
        _emailMeta,
        email.isAcceptableOrUnknown(data['email']!, _emailMeta),
      );
    } else if (isInserting) {
      context.missing(_emailMeta);
    }
    if (data.containsKey('senha_hash')) {
      context.handle(
        _senhaHashMeta,
        senhaHash.isAcceptableOrUnknown(data['senha_hash']!, _senhaHashMeta),
      );
    } else if (isInserting) {
      context.missing(_senhaHashMeta);
    }
    if (data.containsKey('pin_hash')) {
      context.handle(
        _pinHashMeta,
        pinHash.isAcceptableOrUnknown(data['pin_hash']!, _pinHashMeta),
      );
    }
    if (data.containsKey('criado_em')) {
      context.handle(
        _criadoEmMeta,
        criadoEm.isAcceptableOrUnknown(data['criado_em']!, _criadoEmMeta),
      );
    } else if (isInserting) {
      context.missing(_criadoEmMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Responsavel map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Responsavel(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      atualizadoEm: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}atualizado_em'],
      ),
      deletadoEm: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}deletado_em'],
      ),
      familiaId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}familia_id'],
      )!,
      email: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}email'],
      )!,
      senhaHash: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}senha_hash'],
      )!,
      pinHash: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}pin_hash'],
      ),
      criadoEm: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}criado_em'],
      )!,
    );
  }

  @override
  $ResponsaveisTable createAlias(String alias) {
    return $ResponsaveisTable(attachedDatabase, alias);
  }
}

class Responsavel extends DataClass implements Insertable<Responsavel> {
  final String id;
  final DateTime? atualizadoEm;
  final DateTime? deletadoEm;
  final String familiaId;
  final String email;

  /// Hash argon2 (ou bcrypt). Nunca a senha.
  ///
  /// A versão anterior do projeto criava a conta por script de seed com a
  /// senha `mudar123` escrita no código e versionada. Isto aqui só recebe
  /// valor pela tela de primeiro acesso.
  final String senhaHash;

  /// PIN de 4 dígitos, conferido LOCALMENTE (§5).
  ///
  /// Reabrir a área de pais no dia a dia não pode depender de rede.
  final String? pinHash;
  final DateTime criadoEm;
  const Responsavel({
    required this.id,
    this.atualizadoEm,
    this.deletadoEm,
    required this.familiaId,
    required this.email,
    required this.senhaHash,
    this.pinHash,
    required this.criadoEm,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    if (!nullToAbsent || atualizadoEm != null) {
      map['atualizado_em'] = Variable<DateTime>(atualizadoEm);
    }
    if (!nullToAbsent || deletadoEm != null) {
      map['deletado_em'] = Variable<DateTime>(deletadoEm);
    }
    map['familia_id'] = Variable<String>(familiaId);
    map['email'] = Variable<String>(email);
    map['senha_hash'] = Variable<String>(senhaHash);
    if (!nullToAbsent || pinHash != null) {
      map['pin_hash'] = Variable<String>(pinHash);
    }
    map['criado_em'] = Variable<DateTime>(criadoEm);
    return map;
  }

  ResponsaveisCompanion toCompanion(bool nullToAbsent) {
    return ResponsaveisCompanion(
      id: Value(id),
      atualizadoEm: atualizadoEm == null && nullToAbsent
          ? const Value.absent()
          : Value(atualizadoEm),
      deletadoEm: deletadoEm == null && nullToAbsent
          ? const Value.absent()
          : Value(deletadoEm),
      familiaId: Value(familiaId),
      email: Value(email),
      senhaHash: Value(senhaHash),
      pinHash: pinHash == null && nullToAbsent
          ? const Value.absent()
          : Value(pinHash),
      criadoEm: Value(criadoEm),
    );
  }

  factory Responsavel.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Responsavel(
      id: serializer.fromJson<String>(json['id']),
      atualizadoEm: serializer.fromJson<DateTime?>(json['atualizadoEm']),
      deletadoEm: serializer.fromJson<DateTime?>(json['deletadoEm']),
      familiaId: serializer.fromJson<String>(json['familiaId']),
      email: serializer.fromJson<String>(json['email']),
      senhaHash: serializer.fromJson<String>(json['senhaHash']),
      pinHash: serializer.fromJson<String?>(json['pinHash']),
      criadoEm: serializer.fromJson<DateTime>(json['criadoEm']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'atualizadoEm': serializer.toJson<DateTime?>(atualizadoEm),
      'deletadoEm': serializer.toJson<DateTime?>(deletadoEm),
      'familiaId': serializer.toJson<String>(familiaId),
      'email': serializer.toJson<String>(email),
      'senhaHash': serializer.toJson<String>(senhaHash),
      'pinHash': serializer.toJson<String?>(pinHash),
      'criadoEm': serializer.toJson<DateTime>(criadoEm),
    };
  }

  Responsavel copyWith({
    String? id,
    Value<DateTime?> atualizadoEm = const Value.absent(),
    Value<DateTime?> deletadoEm = const Value.absent(),
    String? familiaId,
    String? email,
    String? senhaHash,
    Value<String?> pinHash = const Value.absent(),
    DateTime? criadoEm,
  }) => Responsavel(
    id: id ?? this.id,
    atualizadoEm: atualizadoEm.present ? atualizadoEm.value : this.atualizadoEm,
    deletadoEm: deletadoEm.present ? deletadoEm.value : this.deletadoEm,
    familiaId: familiaId ?? this.familiaId,
    email: email ?? this.email,
    senhaHash: senhaHash ?? this.senhaHash,
    pinHash: pinHash.present ? pinHash.value : this.pinHash,
    criadoEm: criadoEm ?? this.criadoEm,
  );
  Responsavel copyWithCompanion(ResponsaveisCompanion data) {
    return Responsavel(
      id: data.id.present ? data.id.value : this.id,
      atualizadoEm: data.atualizadoEm.present
          ? data.atualizadoEm.value
          : this.atualizadoEm,
      deletadoEm: data.deletadoEm.present
          ? data.deletadoEm.value
          : this.deletadoEm,
      familiaId: data.familiaId.present ? data.familiaId.value : this.familiaId,
      email: data.email.present ? data.email.value : this.email,
      senhaHash: data.senhaHash.present ? data.senhaHash.value : this.senhaHash,
      pinHash: data.pinHash.present ? data.pinHash.value : this.pinHash,
      criadoEm: data.criadoEm.present ? data.criadoEm.value : this.criadoEm,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Responsavel(')
          ..write('id: $id, ')
          ..write('atualizadoEm: $atualizadoEm, ')
          ..write('deletadoEm: $deletadoEm, ')
          ..write('familiaId: $familiaId, ')
          ..write('email: $email, ')
          ..write('senhaHash: $senhaHash, ')
          ..write('pinHash: $pinHash, ')
          ..write('criadoEm: $criadoEm')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    atualizadoEm,
    deletadoEm,
    familiaId,
    email,
    senhaHash,
    pinHash,
    criadoEm,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Responsavel &&
          other.id == this.id &&
          other.atualizadoEm == this.atualizadoEm &&
          other.deletadoEm == this.deletadoEm &&
          other.familiaId == this.familiaId &&
          other.email == this.email &&
          other.senhaHash == this.senhaHash &&
          other.pinHash == this.pinHash &&
          other.criadoEm == this.criadoEm);
}

class ResponsaveisCompanion extends UpdateCompanion<Responsavel> {
  final Value<String> id;
  final Value<DateTime?> atualizadoEm;
  final Value<DateTime?> deletadoEm;
  final Value<String> familiaId;
  final Value<String> email;
  final Value<String> senhaHash;
  final Value<String?> pinHash;
  final Value<DateTime> criadoEm;
  final Value<int> rowid;
  const ResponsaveisCompanion({
    this.id = const Value.absent(),
    this.atualizadoEm = const Value.absent(),
    this.deletadoEm = const Value.absent(),
    this.familiaId = const Value.absent(),
    this.email = const Value.absent(),
    this.senhaHash = const Value.absent(),
    this.pinHash = const Value.absent(),
    this.criadoEm = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ResponsaveisCompanion.insert({
    required String id,
    this.atualizadoEm = const Value.absent(),
    this.deletadoEm = const Value.absent(),
    required String familiaId,
    required String email,
    required String senhaHash,
    this.pinHash = const Value.absent(),
    required DateTime criadoEm,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       familiaId = Value(familiaId),
       email = Value(email),
       senhaHash = Value(senhaHash),
       criadoEm = Value(criadoEm);
  static Insertable<Responsavel> custom({
    Expression<String>? id,
    Expression<DateTime>? atualizadoEm,
    Expression<DateTime>? deletadoEm,
    Expression<String>? familiaId,
    Expression<String>? email,
    Expression<String>? senhaHash,
    Expression<String>? pinHash,
    Expression<DateTime>? criadoEm,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (atualizadoEm != null) 'atualizado_em': atualizadoEm,
      if (deletadoEm != null) 'deletado_em': deletadoEm,
      if (familiaId != null) 'familia_id': familiaId,
      if (email != null) 'email': email,
      if (senhaHash != null) 'senha_hash': senhaHash,
      if (pinHash != null) 'pin_hash': pinHash,
      if (criadoEm != null) 'criado_em': criadoEm,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ResponsaveisCompanion copyWith({
    Value<String>? id,
    Value<DateTime?>? atualizadoEm,
    Value<DateTime?>? deletadoEm,
    Value<String>? familiaId,
    Value<String>? email,
    Value<String>? senhaHash,
    Value<String?>? pinHash,
    Value<DateTime>? criadoEm,
    Value<int>? rowid,
  }) {
    return ResponsaveisCompanion(
      id: id ?? this.id,
      atualizadoEm: atualizadoEm ?? this.atualizadoEm,
      deletadoEm: deletadoEm ?? this.deletadoEm,
      familiaId: familiaId ?? this.familiaId,
      email: email ?? this.email,
      senhaHash: senhaHash ?? this.senhaHash,
      pinHash: pinHash ?? this.pinHash,
      criadoEm: criadoEm ?? this.criadoEm,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (atualizadoEm.present) {
      map['atualizado_em'] = Variable<DateTime>(atualizadoEm.value);
    }
    if (deletadoEm.present) {
      map['deletado_em'] = Variable<DateTime>(deletadoEm.value);
    }
    if (familiaId.present) {
      map['familia_id'] = Variable<String>(familiaId.value);
    }
    if (email.present) {
      map['email'] = Variable<String>(email.value);
    }
    if (senhaHash.present) {
      map['senha_hash'] = Variable<String>(senhaHash.value);
    }
    if (pinHash.present) {
      map['pin_hash'] = Variable<String>(pinHash.value);
    }
    if (criadoEm.present) {
      map['criado_em'] = Variable<DateTime>(criadoEm.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ResponsaveisCompanion(')
          ..write('id: $id, ')
          ..write('atualizadoEm: $atualizadoEm, ')
          ..write('deletadoEm: $deletadoEm, ')
          ..write('familiaId: $familiaId, ')
          ..write('email: $email, ')
          ..write('senhaHash: $senhaHash, ')
          ..write('pinHash: $pinHash, ')
          ..write('criadoEm: $criadoEm, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PerfisDeCriancaTable extends PerfisDeCrianca
    with TableInfo<$PerfisDeCriancaTable, PerfilDeCrianca> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PerfisDeCriancaTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _atualizadoEmMeta = const VerificationMeta(
    'atualizadoEm',
  );
  @override
  late final GeneratedColumn<DateTime> atualizadoEm = GeneratedColumn<DateTime>(
    'atualizado_em',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _deletadoEmMeta = const VerificationMeta(
    'deletadoEm',
  );
  @override
  late final GeneratedColumn<DateTime> deletadoEm = GeneratedColumn<DateTime>(
    'deletado_em',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _familiaIdMeta = const VerificationMeta(
    'familiaId',
  );
  @override
  late final GeneratedColumn<String> familiaId = GeneratedColumn<String>(
    'familia_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES familias (id)',
    ),
  );
  static const VerificationMeta _nomeMeta = const VerificationMeta('nome');
  @override
  late final GeneratedColumn<String> nome = GeneratedColumn<String>(
    'nome',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _avatarMeta = const VerificationMeta('avatar');
  @override
  late final GeneratedColumn<String> avatar = GeneratedColumn<String>(
    'avatar',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _corTemaMeta = const VerificationMeta(
    'corTema',
  );
  @override
  late final GeneratedColumn<String> corTema = GeneratedColumn<String>(
    'cor_tema',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _ativoMeta = const VerificationMeta('ativo');
  @override
  late final GeneratedColumn<bool> ativo = GeneratedColumn<bool>(
    'ativo',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("ativo" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    atualizadoEm,
    deletadoEm,
    familiaId,
    nome,
    avatar,
    corTema,
    ativo,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'perfis_de_crianca';
  @override
  VerificationContext validateIntegrity(
    Insertable<PerfilDeCrianca> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('atualizado_em')) {
      context.handle(
        _atualizadoEmMeta,
        atualizadoEm.isAcceptableOrUnknown(
          data['atualizado_em']!,
          _atualizadoEmMeta,
        ),
      );
    }
    if (data.containsKey('deletado_em')) {
      context.handle(
        _deletadoEmMeta,
        deletadoEm.isAcceptableOrUnknown(data['deletado_em']!, _deletadoEmMeta),
      );
    }
    if (data.containsKey('familia_id')) {
      context.handle(
        _familiaIdMeta,
        familiaId.isAcceptableOrUnknown(data['familia_id']!, _familiaIdMeta),
      );
    } else if (isInserting) {
      context.missing(_familiaIdMeta);
    }
    if (data.containsKey('nome')) {
      context.handle(
        _nomeMeta,
        nome.isAcceptableOrUnknown(data['nome']!, _nomeMeta),
      );
    } else if (isInserting) {
      context.missing(_nomeMeta);
    }
    if (data.containsKey('avatar')) {
      context.handle(
        _avatarMeta,
        avatar.isAcceptableOrUnknown(data['avatar']!, _avatarMeta),
      );
    }
    if (data.containsKey('cor_tema')) {
      context.handle(
        _corTemaMeta,
        corTema.isAcceptableOrUnknown(data['cor_tema']!, _corTemaMeta),
      );
    }
    if (data.containsKey('ativo')) {
      context.handle(
        _ativoMeta,
        ativo.isAcceptableOrUnknown(data['ativo']!, _ativoMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PerfilDeCrianca map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PerfilDeCrianca(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      atualizadoEm: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}atualizado_em'],
      ),
      deletadoEm: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}deletado_em'],
      ),
      familiaId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}familia_id'],
      )!,
      nome: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nome'],
      )!,
      avatar: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}avatar'],
      ),
      corTema: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}cor_tema'],
      ),
      ativo: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}ativo'],
      )!,
    );
  }

  @override
  $PerfisDeCriancaTable createAlias(String alias) {
    return $PerfisDeCriancaTable(attachedDatabase, alias);
  }
}

class PerfilDeCrianca extends DataClass implements Insertable<PerfilDeCrianca> {
  final String id;
  final DateTime? atualizadoEm;
  final DateTime? deletadoEm;
  final String familiaId;
  final String nome;
  final String? avatar;
  final String? corTema;
  final bool ativo;
  const PerfilDeCrianca({
    required this.id,
    this.atualizadoEm,
    this.deletadoEm,
    required this.familiaId,
    required this.nome,
    this.avatar,
    this.corTema,
    required this.ativo,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    if (!nullToAbsent || atualizadoEm != null) {
      map['atualizado_em'] = Variable<DateTime>(atualizadoEm);
    }
    if (!nullToAbsent || deletadoEm != null) {
      map['deletado_em'] = Variable<DateTime>(deletadoEm);
    }
    map['familia_id'] = Variable<String>(familiaId);
    map['nome'] = Variable<String>(nome);
    if (!nullToAbsent || avatar != null) {
      map['avatar'] = Variable<String>(avatar);
    }
    if (!nullToAbsent || corTema != null) {
      map['cor_tema'] = Variable<String>(corTema);
    }
    map['ativo'] = Variable<bool>(ativo);
    return map;
  }

  PerfisDeCriancaCompanion toCompanion(bool nullToAbsent) {
    return PerfisDeCriancaCompanion(
      id: Value(id),
      atualizadoEm: atualizadoEm == null && nullToAbsent
          ? const Value.absent()
          : Value(atualizadoEm),
      deletadoEm: deletadoEm == null && nullToAbsent
          ? const Value.absent()
          : Value(deletadoEm),
      familiaId: Value(familiaId),
      nome: Value(nome),
      avatar: avatar == null && nullToAbsent
          ? const Value.absent()
          : Value(avatar),
      corTema: corTema == null && nullToAbsent
          ? const Value.absent()
          : Value(corTema),
      ativo: Value(ativo),
    );
  }

  factory PerfilDeCrianca.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PerfilDeCrianca(
      id: serializer.fromJson<String>(json['id']),
      atualizadoEm: serializer.fromJson<DateTime?>(json['atualizadoEm']),
      deletadoEm: serializer.fromJson<DateTime?>(json['deletadoEm']),
      familiaId: serializer.fromJson<String>(json['familiaId']),
      nome: serializer.fromJson<String>(json['nome']),
      avatar: serializer.fromJson<String?>(json['avatar']),
      corTema: serializer.fromJson<String?>(json['corTema']),
      ativo: serializer.fromJson<bool>(json['ativo']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'atualizadoEm': serializer.toJson<DateTime?>(atualizadoEm),
      'deletadoEm': serializer.toJson<DateTime?>(deletadoEm),
      'familiaId': serializer.toJson<String>(familiaId),
      'nome': serializer.toJson<String>(nome),
      'avatar': serializer.toJson<String?>(avatar),
      'corTema': serializer.toJson<String?>(corTema),
      'ativo': serializer.toJson<bool>(ativo),
    };
  }

  PerfilDeCrianca copyWith({
    String? id,
    Value<DateTime?> atualizadoEm = const Value.absent(),
    Value<DateTime?> deletadoEm = const Value.absent(),
    String? familiaId,
    String? nome,
    Value<String?> avatar = const Value.absent(),
    Value<String?> corTema = const Value.absent(),
    bool? ativo,
  }) => PerfilDeCrianca(
    id: id ?? this.id,
    atualizadoEm: atualizadoEm.present ? atualizadoEm.value : this.atualizadoEm,
    deletadoEm: deletadoEm.present ? deletadoEm.value : this.deletadoEm,
    familiaId: familiaId ?? this.familiaId,
    nome: nome ?? this.nome,
    avatar: avatar.present ? avatar.value : this.avatar,
    corTema: corTema.present ? corTema.value : this.corTema,
    ativo: ativo ?? this.ativo,
  );
  PerfilDeCrianca copyWithCompanion(PerfisDeCriancaCompanion data) {
    return PerfilDeCrianca(
      id: data.id.present ? data.id.value : this.id,
      atualizadoEm: data.atualizadoEm.present
          ? data.atualizadoEm.value
          : this.atualizadoEm,
      deletadoEm: data.deletadoEm.present
          ? data.deletadoEm.value
          : this.deletadoEm,
      familiaId: data.familiaId.present ? data.familiaId.value : this.familiaId,
      nome: data.nome.present ? data.nome.value : this.nome,
      avatar: data.avatar.present ? data.avatar.value : this.avatar,
      corTema: data.corTema.present ? data.corTema.value : this.corTema,
      ativo: data.ativo.present ? data.ativo.value : this.ativo,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PerfilDeCrianca(')
          ..write('id: $id, ')
          ..write('atualizadoEm: $atualizadoEm, ')
          ..write('deletadoEm: $deletadoEm, ')
          ..write('familiaId: $familiaId, ')
          ..write('nome: $nome, ')
          ..write('avatar: $avatar, ')
          ..write('corTema: $corTema, ')
          ..write('ativo: $ativo')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    atualizadoEm,
    deletadoEm,
    familiaId,
    nome,
    avatar,
    corTema,
    ativo,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PerfilDeCrianca &&
          other.id == this.id &&
          other.atualizadoEm == this.atualizadoEm &&
          other.deletadoEm == this.deletadoEm &&
          other.familiaId == this.familiaId &&
          other.nome == this.nome &&
          other.avatar == this.avatar &&
          other.corTema == this.corTema &&
          other.ativo == this.ativo);
}

class PerfisDeCriancaCompanion extends UpdateCompanion<PerfilDeCrianca> {
  final Value<String> id;
  final Value<DateTime?> atualizadoEm;
  final Value<DateTime?> deletadoEm;
  final Value<String> familiaId;
  final Value<String> nome;
  final Value<String?> avatar;
  final Value<String?> corTema;
  final Value<bool> ativo;
  final Value<int> rowid;
  const PerfisDeCriancaCompanion({
    this.id = const Value.absent(),
    this.atualizadoEm = const Value.absent(),
    this.deletadoEm = const Value.absent(),
    this.familiaId = const Value.absent(),
    this.nome = const Value.absent(),
    this.avatar = const Value.absent(),
    this.corTema = const Value.absent(),
    this.ativo = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PerfisDeCriancaCompanion.insert({
    required String id,
    this.atualizadoEm = const Value.absent(),
    this.deletadoEm = const Value.absent(),
    required String familiaId,
    required String nome,
    this.avatar = const Value.absent(),
    this.corTema = const Value.absent(),
    this.ativo = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       familiaId = Value(familiaId),
       nome = Value(nome);
  static Insertable<PerfilDeCrianca> custom({
    Expression<String>? id,
    Expression<DateTime>? atualizadoEm,
    Expression<DateTime>? deletadoEm,
    Expression<String>? familiaId,
    Expression<String>? nome,
    Expression<String>? avatar,
    Expression<String>? corTema,
    Expression<bool>? ativo,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (atualizadoEm != null) 'atualizado_em': atualizadoEm,
      if (deletadoEm != null) 'deletado_em': deletadoEm,
      if (familiaId != null) 'familia_id': familiaId,
      if (nome != null) 'nome': nome,
      if (avatar != null) 'avatar': avatar,
      if (corTema != null) 'cor_tema': corTema,
      if (ativo != null) 'ativo': ativo,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PerfisDeCriancaCompanion copyWith({
    Value<String>? id,
    Value<DateTime?>? atualizadoEm,
    Value<DateTime?>? deletadoEm,
    Value<String>? familiaId,
    Value<String>? nome,
    Value<String?>? avatar,
    Value<String?>? corTema,
    Value<bool>? ativo,
    Value<int>? rowid,
  }) {
    return PerfisDeCriancaCompanion(
      id: id ?? this.id,
      atualizadoEm: atualizadoEm ?? this.atualizadoEm,
      deletadoEm: deletadoEm ?? this.deletadoEm,
      familiaId: familiaId ?? this.familiaId,
      nome: nome ?? this.nome,
      avatar: avatar ?? this.avatar,
      corTema: corTema ?? this.corTema,
      ativo: ativo ?? this.ativo,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (atualizadoEm.present) {
      map['atualizado_em'] = Variable<DateTime>(atualizadoEm.value);
    }
    if (deletadoEm.present) {
      map['deletado_em'] = Variable<DateTime>(deletadoEm.value);
    }
    if (familiaId.present) {
      map['familia_id'] = Variable<String>(familiaId.value);
    }
    if (nome.present) {
      map['nome'] = Variable<String>(nome.value);
    }
    if (avatar.present) {
      map['avatar'] = Variable<String>(avatar.value);
    }
    if (corTema.present) {
      map['cor_tema'] = Variable<String>(corTema.value);
    }
    if (ativo.present) {
      map['ativo'] = Variable<bool>(ativo.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PerfisDeCriancaCompanion(')
          ..write('id: $id, ')
          ..write('atualizadoEm: $atualizadoEm, ')
          ..write('deletadoEm: $deletadoEm, ')
          ..write('familiaId: $familiaId, ')
          ..write('nome: $nome, ')
          ..write('avatar: $avatar, ')
          ..write('corTema: $corTema, ')
          ..write('ativo: $ativo, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $FontesTable extends Fontes with TableInfo<$FontesTable, Fonte> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $FontesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _atualizadoEmMeta = const VerificationMeta(
    'atualizadoEm',
  );
  @override
  late final GeneratedColumn<DateTime> atualizadoEm = GeneratedColumn<DateTime>(
    'atualizado_em',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _deletadoEmMeta = const VerificationMeta(
    'deletadoEm',
  );
  @override
  late final GeneratedColumn<DateTime> deletadoEm = GeneratedColumn<DateTime>(
    'deletado_em',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _familiaIdMeta = const VerificationMeta(
    'familiaId',
  );
  @override
  late final GeneratedColumn<String> familiaId = GeneratedColumn<String>(
    'familia_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES familias (id)',
    ),
  );
  @override
  late final GeneratedColumnWithTypeConverter<TipoDeFonte, String> tipo =
      GeneratedColumn<String>(
        'tipo',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<TipoDeFonte>($FontesTable.$convertertipo);
  static const VerificationMeta _youtubeIdMeta = const VerificationMeta(
    'youtubeId',
  );
  @override
  late final GeneratedColumn<String> youtubeId = GeneratedColumn<String>(
    'youtube_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _urlOriginalMeta = const VerificationMeta(
    'urlOriginal',
  );
  @override
  late final GeneratedColumn<String> urlOriginal = GeneratedColumn<String>(
    'url_original',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _tituloMeta = const VerificationMeta('titulo');
  @override
  late final GeneratedColumn<String> titulo = GeneratedColumn<String>(
    'titulo',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _thumbUrlMeta = const VerificationMeta(
    'thumbUrl',
  );
  @override
  late final GeneratedColumn<String> thumbUrl = GeneratedColumn<String>(
    'thumb_url',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _autoAprovarMeta = const VerificationMeta(
    'autoAprovar',
  );
  @override
  late final GeneratedColumn<bool> autoAprovar = GeneratedColumn<bool>(
    'auto_aprovar',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("auto_aprovar" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _ativoMeta = const VerificationMeta('ativo');
  @override
  late final GeneratedColumn<bool> ativo = GeneratedColumn<bool>(
    'ativo',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("ativo" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _ultimoSyncEmMeta = const VerificationMeta(
    'ultimoSyncEm',
  );
  @override
  late final GeneratedColumn<DateTime> ultimoSyncEm = GeneratedColumn<DateTime>(
    'ultimo_sync_em',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _rssEtagMeta = const VerificationMeta(
    'rssEtag',
  );
  @override
  late final GeneratedColumn<String> rssEtag = GeneratedColumn<String>(
    'rss_etag',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _criadoEmMeta = const VerificationMeta(
    'criadoEm',
  );
  @override
  late final GeneratedColumn<DateTime> criadoEm = GeneratedColumn<DateTime>(
    'criado_em',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    atualizadoEm,
    deletadoEm,
    familiaId,
    tipo,
    youtubeId,
    urlOriginal,
    titulo,
    thumbUrl,
    autoAprovar,
    ativo,
    ultimoSyncEm,
    rssEtag,
    criadoEm,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'fontes';
  @override
  VerificationContext validateIntegrity(
    Insertable<Fonte> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('atualizado_em')) {
      context.handle(
        _atualizadoEmMeta,
        atualizadoEm.isAcceptableOrUnknown(
          data['atualizado_em']!,
          _atualizadoEmMeta,
        ),
      );
    }
    if (data.containsKey('deletado_em')) {
      context.handle(
        _deletadoEmMeta,
        deletadoEm.isAcceptableOrUnknown(data['deletado_em']!, _deletadoEmMeta),
      );
    }
    if (data.containsKey('familia_id')) {
      context.handle(
        _familiaIdMeta,
        familiaId.isAcceptableOrUnknown(data['familia_id']!, _familiaIdMeta),
      );
    } else if (isInserting) {
      context.missing(_familiaIdMeta);
    }
    if (data.containsKey('youtube_id')) {
      context.handle(
        _youtubeIdMeta,
        youtubeId.isAcceptableOrUnknown(data['youtube_id']!, _youtubeIdMeta),
      );
    } else if (isInserting) {
      context.missing(_youtubeIdMeta);
    }
    if (data.containsKey('url_original')) {
      context.handle(
        _urlOriginalMeta,
        urlOriginal.isAcceptableOrUnknown(
          data['url_original']!,
          _urlOriginalMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_urlOriginalMeta);
    }
    if (data.containsKey('titulo')) {
      context.handle(
        _tituloMeta,
        titulo.isAcceptableOrUnknown(data['titulo']!, _tituloMeta),
      );
    }
    if (data.containsKey('thumb_url')) {
      context.handle(
        _thumbUrlMeta,
        thumbUrl.isAcceptableOrUnknown(data['thumb_url']!, _thumbUrlMeta),
      );
    }
    if (data.containsKey('auto_aprovar')) {
      context.handle(
        _autoAprovarMeta,
        autoAprovar.isAcceptableOrUnknown(
          data['auto_aprovar']!,
          _autoAprovarMeta,
        ),
      );
    }
    if (data.containsKey('ativo')) {
      context.handle(
        _ativoMeta,
        ativo.isAcceptableOrUnknown(data['ativo']!, _ativoMeta),
      );
    }
    if (data.containsKey('ultimo_sync_em')) {
      context.handle(
        _ultimoSyncEmMeta,
        ultimoSyncEm.isAcceptableOrUnknown(
          data['ultimo_sync_em']!,
          _ultimoSyncEmMeta,
        ),
      );
    }
    if (data.containsKey('rss_etag')) {
      context.handle(
        _rssEtagMeta,
        rssEtag.isAcceptableOrUnknown(data['rss_etag']!, _rssEtagMeta),
      );
    }
    if (data.containsKey('criado_em')) {
      context.handle(
        _criadoEmMeta,
        criadoEm.isAcceptableOrUnknown(data['criado_em']!, _criadoEmMeta),
      );
    } else if (isInserting) {
      context.missing(_criadoEmMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Fonte map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Fonte(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      atualizadoEm: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}atualizado_em'],
      ),
      deletadoEm: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}deletado_em'],
      ),
      familiaId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}familia_id'],
      )!,
      tipo: $FontesTable.$convertertipo.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}tipo'],
        )!,
      ),
      youtubeId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}youtube_id'],
      )!,
      urlOriginal: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}url_original'],
      )!,
      titulo: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}titulo'],
      ),
      thumbUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}thumb_url'],
      ),
      autoAprovar: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}auto_aprovar'],
      )!,
      ativo: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}ativo'],
      )!,
      ultimoSyncEm: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}ultimo_sync_em'],
      ),
      rssEtag: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}rss_etag'],
      ),
      criadoEm: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}criado_em'],
      )!,
    );
  }

  @override
  $FontesTable createAlias(String alias) {
    return $FontesTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<TipoDeFonte, String, String> $convertertipo =
      const EnumNameConverter<TipoDeFonte>(TipoDeFonte.values);
}

class Fonte extends DataClass implements Insertable<Fonte> {
  final String id;
  final DateTime? atualizadoEm;
  final DateTime? deletadoEm;
  final String familiaId;
  final TipoDeFonte tipo;

  /// Para canal é o `UC…` canônico, nunca o handle.
  ///
  /// O RSS exige o id canônico, e resolvê-lo a partir de `/@nome` só é
  /// confiável por `rel="canonical"`. A regex alternativa que lê
  /// `"channelId":"UC…"` do HTML devolve um canal IRMÃO: medido,
  /// @GalinhaPintadinha resolveu para "Galinha Pintadinha Mini" e @MundoBita
  /// para "Mundo Bita en Español". Como o resultado fica gravado para sempre,
  /// o erro é silencioso e permanente.
  final String youtubeId;
  final String urlOriginal;
  final String? titulo;
  final String? thumbUrl;

  /// "Canal de confiança": o pai já disse sim a tudo que vier daqui.
  ///
  /// Ligado, upload novo pula "Novos dos canais" e vai direto para o
  /// pré-voo — que continua sendo o portão técnico. O vídeo nasce
  /// PENDENTE com [VideosDaFamilia.liberadoSozinho], nunca APROVADO: um
  /// aprovado com aptidão não verificada sumiria de todas as listas.
  final bool autoAprovar;
  final bool ativo;
  final DateTime? ultimoSyncEm;

  /// ETag do feed, para mandar `If-None-Match` e receber `304` (§6.2).
  final String? rssEtag;
  final DateTime criadoEm;
  const Fonte({
    required this.id,
    this.atualizadoEm,
    this.deletadoEm,
    required this.familiaId,
    required this.tipo,
    required this.youtubeId,
    required this.urlOriginal,
    this.titulo,
    this.thumbUrl,
    required this.autoAprovar,
    required this.ativo,
    this.ultimoSyncEm,
    this.rssEtag,
    required this.criadoEm,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    if (!nullToAbsent || atualizadoEm != null) {
      map['atualizado_em'] = Variable<DateTime>(atualizadoEm);
    }
    if (!nullToAbsent || deletadoEm != null) {
      map['deletado_em'] = Variable<DateTime>(deletadoEm);
    }
    map['familia_id'] = Variable<String>(familiaId);
    {
      map['tipo'] = Variable<String>($FontesTable.$convertertipo.toSql(tipo));
    }
    map['youtube_id'] = Variable<String>(youtubeId);
    map['url_original'] = Variable<String>(urlOriginal);
    if (!nullToAbsent || titulo != null) {
      map['titulo'] = Variable<String>(titulo);
    }
    if (!nullToAbsent || thumbUrl != null) {
      map['thumb_url'] = Variable<String>(thumbUrl);
    }
    map['auto_aprovar'] = Variable<bool>(autoAprovar);
    map['ativo'] = Variable<bool>(ativo);
    if (!nullToAbsent || ultimoSyncEm != null) {
      map['ultimo_sync_em'] = Variable<DateTime>(ultimoSyncEm);
    }
    if (!nullToAbsent || rssEtag != null) {
      map['rss_etag'] = Variable<String>(rssEtag);
    }
    map['criado_em'] = Variable<DateTime>(criadoEm);
    return map;
  }

  FontesCompanion toCompanion(bool nullToAbsent) {
    return FontesCompanion(
      id: Value(id),
      atualizadoEm: atualizadoEm == null && nullToAbsent
          ? const Value.absent()
          : Value(atualizadoEm),
      deletadoEm: deletadoEm == null && nullToAbsent
          ? const Value.absent()
          : Value(deletadoEm),
      familiaId: Value(familiaId),
      tipo: Value(tipo),
      youtubeId: Value(youtubeId),
      urlOriginal: Value(urlOriginal),
      titulo: titulo == null && nullToAbsent
          ? const Value.absent()
          : Value(titulo),
      thumbUrl: thumbUrl == null && nullToAbsent
          ? const Value.absent()
          : Value(thumbUrl),
      autoAprovar: Value(autoAprovar),
      ativo: Value(ativo),
      ultimoSyncEm: ultimoSyncEm == null && nullToAbsent
          ? const Value.absent()
          : Value(ultimoSyncEm),
      rssEtag: rssEtag == null && nullToAbsent
          ? const Value.absent()
          : Value(rssEtag),
      criadoEm: Value(criadoEm),
    );
  }

  factory Fonte.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Fonte(
      id: serializer.fromJson<String>(json['id']),
      atualizadoEm: serializer.fromJson<DateTime?>(json['atualizadoEm']),
      deletadoEm: serializer.fromJson<DateTime?>(json['deletadoEm']),
      familiaId: serializer.fromJson<String>(json['familiaId']),
      tipo: $FontesTable.$convertertipo.fromJson(
        serializer.fromJson<String>(json['tipo']),
      ),
      youtubeId: serializer.fromJson<String>(json['youtubeId']),
      urlOriginal: serializer.fromJson<String>(json['urlOriginal']),
      titulo: serializer.fromJson<String?>(json['titulo']),
      thumbUrl: serializer.fromJson<String?>(json['thumbUrl']),
      autoAprovar: serializer.fromJson<bool>(json['autoAprovar']),
      ativo: serializer.fromJson<bool>(json['ativo']),
      ultimoSyncEm: serializer.fromJson<DateTime?>(json['ultimoSyncEm']),
      rssEtag: serializer.fromJson<String?>(json['rssEtag']),
      criadoEm: serializer.fromJson<DateTime>(json['criadoEm']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'atualizadoEm': serializer.toJson<DateTime?>(atualizadoEm),
      'deletadoEm': serializer.toJson<DateTime?>(deletadoEm),
      'familiaId': serializer.toJson<String>(familiaId),
      'tipo': serializer.toJson<String>(
        $FontesTable.$convertertipo.toJson(tipo),
      ),
      'youtubeId': serializer.toJson<String>(youtubeId),
      'urlOriginal': serializer.toJson<String>(urlOriginal),
      'titulo': serializer.toJson<String?>(titulo),
      'thumbUrl': serializer.toJson<String?>(thumbUrl),
      'autoAprovar': serializer.toJson<bool>(autoAprovar),
      'ativo': serializer.toJson<bool>(ativo),
      'ultimoSyncEm': serializer.toJson<DateTime?>(ultimoSyncEm),
      'rssEtag': serializer.toJson<String?>(rssEtag),
      'criadoEm': serializer.toJson<DateTime>(criadoEm),
    };
  }

  Fonte copyWith({
    String? id,
    Value<DateTime?> atualizadoEm = const Value.absent(),
    Value<DateTime?> deletadoEm = const Value.absent(),
    String? familiaId,
    TipoDeFonte? tipo,
    String? youtubeId,
    String? urlOriginal,
    Value<String?> titulo = const Value.absent(),
    Value<String?> thumbUrl = const Value.absent(),
    bool? autoAprovar,
    bool? ativo,
    Value<DateTime?> ultimoSyncEm = const Value.absent(),
    Value<String?> rssEtag = const Value.absent(),
    DateTime? criadoEm,
  }) => Fonte(
    id: id ?? this.id,
    atualizadoEm: atualizadoEm.present ? atualizadoEm.value : this.atualizadoEm,
    deletadoEm: deletadoEm.present ? deletadoEm.value : this.deletadoEm,
    familiaId: familiaId ?? this.familiaId,
    tipo: tipo ?? this.tipo,
    youtubeId: youtubeId ?? this.youtubeId,
    urlOriginal: urlOriginal ?? this.urlOriginal,
    titulo: titulo.present ? titulo.value : this.titulo,
    thumbUrl: thumbUrl.present ? thumbUrl.value : this.thumbUrl,
    autoAprovar: autoAprovar ?? this.autoAprovar,
    ativo: ativo ?? this.ativo,
    ultimoSyncEm: ultimoSyncEm.present ? ultimoSyncEm.value : this.ultimoSyncEm,
    rssEtag: rssEtag.present ? rssEtag.value : this.rssEtag,
    criadoEm: criadoEm ?? this.criadoEm,
  );
  Fonte copyWithCompanion(FontesCompanion data) {
    return Fonte(
      id: data.id.present ? data.id.value : this.id,
      atualizadoEm: data.atualizadoEm.present
          ? data.atualizadoEm.value
          : this.atualizadoEm,
      deletadoEm: data.deletadoEm.present
          ? data.deletadoEm.value
          : this.deletadoEm,
      familiaId: data.familiaId.present ? data.familiaId.value : this.familiaId,
      tipo: data.tipo.present ? data.tipo.value : this.tipo,
      youtubeId: data.youtubeId.present ? data.youtubeId.value : this.youtubeId,
      urlOriginal: data.urlOriginal.present
          ? data.urlOriginal.value
          : this.urlOriginal,
      titulo: data.titulo.present ? data.titulo.value : this.titulo,
      thumbUrl: data.thumbUrl.present ? data.thumbUrl.value : this.thumbUrl,
      autoAprovar: data.autoAprovar.present
          ? data.autoAprovar.value
          : this.autoAprovar,
      ativo: data.ativo.present ? data.ativo.value : this.ativo,
      ultimoSyncEm: data.ultimoSyncEm.present
          ? data.ultimoSyncEm.value
          : this.ultimoSyncEm,
      rssEtag: data.rssEtag.present ? data.rssEtag.value : this.rssEtag,
      criadoEm: data.criadoEm.present ? data.criadoEm.value : this.criadoEm,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Fonte(')
          ..write('id: $id, ')
          ..write('atualizadoEm: $atualizadoEm, ')
          ..write('deletadoEm: $deletadoEm, ')
          ..write('familiaId: $familiaId, ')
          ..write('tipo: $tipo, ')
          ..write('youtubeId: $youtubeId, ')
          ..write('urlOriginal: $urlOriginal, ')
          ..write('titulo: $titulo, ')
          ..write('thumbUrl: $thumbUrl, ')
          ..write('autoAprovar: $autoAprovar, ')
          ..write('ativo: $ativo, ')
          ..write('ultimoSyncEm: $ultimoSyncEm, ')
          ..write('rssEtag: $rssEtag, ')
          ..write('criadoEm: $criadoEm')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    atualizadoEm,
    deletadoEm,
    familiaId,
    tipo,
    youtubeId,
    urlOriginal,
    titulo,
    thumbUrl,
    autoAprovar,
    ativo,
    ultimoSyncEm,
    rssEtag,
    criadoEm,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Fonte &&
          other.id == this.id &&
          other.atualizadoEm == this.atualizadoEm &&
          other.deletadoEm == this.deletadoEm &&
          other.familiaId == this.familiaId &&
          other.tipo == this.tipo &&
          other.youtubeId == this.youtubeId &&
          other.urlOriginal == this.urlOriginal &&
          other.titulo == this.titulo &&
          other.thumbUrl == this.thumbUrl &&
          other.autoAprovar == this.autoAprovar &&
          other.ativo == this.ativo &&
          other.ultimoSyncEm == this.ultimoSyncEm &&
          other.rssEtag == this.rssEtag &&
          other.criadoEm == this.criadoEm);
}

class FontesCompanion extends UpdateCompanion<Fonte> {
  final Value<String> id;
  final Value<DateTime?> atualizadoEm;
  final Value<DateTime?> deletadoEm;
  final Value<String> familiaId;
  final Value<TipoDeFonte> tipo;
  final Value<String> youtubeId;
  final Value<String> urlOriginal;
  final Value<String?> titulo;
  final Value<String?> thumbUrl;
  final Value<bool> autoAprovar;
  final Value<bool> ativo;
  final Value<DateTime?> ultimoSyncEm;
  final Value<String?> rssEtag;
  final Value<DateTime> criadoEm;
  final Value<int> rowid;
  const FontesCompanion({
    this.id = const Value.absent(),
    this.atualizadoEm = const Value.absent(),
    this.deletadoEm = const Value.absent(),
    this.familiaId = const Value.absent(),
    this.tipo = const Value.absent(),
    this.youtubeId = const Value.absent(),
    this.urlOriginal = const Value.absent(),
    this.titulo = const Value.absent(),
    this.thumbUrl = const Value.absent(),
    this.autoAprovar = const Value.absent(),
    this.ativo = const Value.absent(),
    this.ultimoSyncEm = const Value.absent(),
    this.rssEtag = const Value.absent(),
    this.criadoEm = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  FontesCompanion.insert({
    required String id,
    this.atualizadoEm = const Value.absent(),
    this.deletadoEm = const Value.absent(),
    required String familiaId,
    required TipoDeFonte tipo,
    required String youtubeId,
    required String urlOriginal,
    this.titulo = const Value.absent(),
    this.thumbUrl = const Value.absent(),
    this.autoAprovar = const Value.absent(),
    this.ativo = const Value.absent(),
    this.ultimoSyncEm = const Value.absent(),
    this.rssEtag = const Value.absent(),
    required DateTime criadoEm,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       familiaId = Value(familiaId),
       tipo = Value(tipo),
       youtubeId = Value(youtubeId),
       urlOriginal = Value(urlOriginal),
       criadoEm = Value(criadoEm);
  static Insertable<Fonte> custom({
    Expression<String>? id,
    Expression<DateTime>? atualizadoEm,
    Expression<DateTime>? deletadoEm,
    Expression<String>? familiaId,
    Expression<String>? tipo,
    Expression<String>? youtubeId,
    Expression<String>? urlOriginal,
    Expression<String>? titulo,
    Expression<String>? thumbUrl,
    Expression<bool>? autoAprovar,
    Expression<bool>? ativo,
    Expression<DateTime>? ultimoSyncEm,
    Expression<String>? rssEtag,
    Expression<DateTime>? criadoEm,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (atualizadoEm != null) 'atualizado_em': atualizadoEm,
      if (deletadoEm != null) 'deletado_em': deletadoEm,
      if (familiaId != null) 'familia_id': familiaId,
      if (tipo != null) 'tipo': tipo,
      if (youtubeId != null) 'youtube_id': youtubeId,
      if (urlOriginal != null) 'url_original': urlOriginal,
      if (titulo != null) 'titulo': titulo,
      if (thumbUrl != null) 'thumb_url': thumbUrl,
      if (autoAprovar != null) 'auto_aprovar': autoAprovar,
      if (ativo != null) 'ativo': ativo,
      if (ultimoSyncEm != null) 'ultimo_sync_em': ultimoSyncEm,
      if (rssEtag != null) 'rss_etag': rssEtag,
      if (criadoEm != null) 'criado_em': criadoEm,
      if (rowid != null) 'rowid': rowid,
    });
  }

  FontesCompanion copyWith({
    Value<String>? id,
    Value<DateTime?>? atualizadoEm,
    Value<DateTime?>? deletadoEm,
    Value<String>? familiaId,
    Value<TipoDeFonte>? tipo,
    Value<String>? youtubeId,
    Value<String>? urlOriginal,
    Value<String?>? titulo,
    Value<String?>? thumbUrl,
    Value<bool>? autoAprovar,
    Value<bool>? ativo,
    Value<DateTime?>? ultimoSyncEm,
    Value<String?>? rssEtag,
    Value<DateTime>? criadoEm,
    Value<int>? rowid,
  }) {
    return FontesCompanion(
      id: id ?? this.id,
      atualizadoEm: atualizadoEm ?? this.atualizadoEm,
      deletadoEm: deletadoEm ?? this.deletadoEm,
      familiaId: familiaId ?? this.familiaId,
      tipo: tipo ?? this.tipo,
      youtubeId: youtubeId ?? this.youtubeId,
      urlOriginal: urlOriginal ?? this.urlOriginal,
      titulo: titulo ?? this.titulo,
      thumbUrl: thumbUrl ?? this.thumbUrl,
      autoAprovar: autoAprovar ?? this.autoAprovar,
      ativo: ativo ?? this.ativo,
      ultimoSyncEm: ultimoSyncEm ?? this.ultimoSyncEm,
      rssEtag: rssEtag ?? this.rssEtag,
      criadoEm: criadoEm ?? this.criadoEm,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (atualizadoEm.present) {
      map['atualizado_em'] = Variable<DateTime>(atualizadoEm.value);
    }
    if (deletadoEm.present) {
      map['deletado_em'] = Variable<DateTime>(deletadoEm.value);
    }
    if (familiaId.present) {
      map['familia_id'] = Variable<String>(familiaId.value);
    }
    if (tipo.present) {
      map['tipo'] = Variable<String>(
        $FontesTable.$convertertipo.toSql(tipo.value),
      );
    }
    if (youtubeId.present) {
      map['youtube_id'] = Variable<String>(youtubeId.value);
    }
    if (urlOriginal.present) {
      map['url_original'] = Variable<String>(urlOriginal.value);
    }
    if (titulo.present) {
      map['titulo'] = Variable<String>(titulo.value);
    }
    if (thumbUrl.present) {
      map['thumb_url'] = Variable<String>(thumbUrl.value);
    }
    if (autoAprovar.present) {
      map['auto_aprovar'] = Variable<bool>(autoAprovar.value);
    }
    if (ativo.present) {
      map['ativo'] = Variable<bool>(ativo.value);
    }
    if (ultimoSyncEm.present) {
      map['ultimo_sync_em'] = Variable<DateTime>(ultimoSyncEm.value);
    }
    if (rssEtag.present) {
      map['rss_etag'] = Variable<String>(rssEtag.value);
    }
    if (criadoEm.present) {
      map['criado_em'] = Variable<DateTime>(criadoEm.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('FontesCompanion(')
          ..write('id: $id, ')
          ..write('atualizadoEm: $atualizadoEm, ')
          ..write('deletadoEm: $deletadoEm, ')
          ..write('familiaId: $familiaId, ')
          ..write('tipo: $tipo, ')
          ..write('youtubeId: $youtubeId, ')
          ..write('urlOriginal: $urlOriginal, ')
          ..write('titulo: $titulo, ')
          ..write('thumbUrl: $thumbUrl, ')
          ..write('autoAprovar: $autoAprovar, ')
          ..write('ativo: $ativo, ')
          ..write('ultimoSyncEm: $ultimoSyncEm, ')
          ..write('rssEtag: $rssEtag, ')
          ..write('criadoEm: $criadoEm, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $VideosTable extends Videos with TableInfo<$VideosTable, Video> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $VideosTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _atualizadoEmMeta = const VerificationMeta(
    'atualizadoEm',
  );
  @override
  late final GeneratedColumn<DateTime> atualizadoEm = GeneratedColumn<DateTime>(
    'atualizado_em',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _deletadoEmMeta = const VerificationMeta(
    'deletadoEm',
  );
  @override
  late final GeneratedColumn<DateTime> deletadoEm = GeneratedColumn<DateTime>(
    'deletado_em',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _youtubeIdMeta = const VerificationMeta(
    'youtubeId',
  );
  @override
  late final GeneratedColumn<String> youtubeId = GeneratedColumn<String>(
    'youtube_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _tituloMeta = const VerificationMeta('titulo');
  @override
  late final GeneratedColumn<String> titulo = GeneratedColumn<String>(
    'titulo',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _thumbUrlMeta = const VerificationMeta(
    'thumbUrl',
  );
  @override
  late final GeneratedColumn<String> thumbUrl = GeneratedColumn<String>(
    'thumb_url',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _duracaoSegMeta = const VerificationMeta(
    'duracaoSeg',
  );
  @override
  late final GeneratedColumn<int> duracaoSeg = GeneratedColumn<int>(
    'duracao_seg',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _canalIdMeta = const VerificationMeta(
    'canalId',
  );
  @override
  late final GeneratedColumn<String> canalId = GeneratedColumn<String>(
    'canal_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _canalTituloMeta = const VerificationMeta(
    'canalTitulo',
  );
  @override
  late final GeneratedColumn<String> canalTitulo = GeneratedColumn<String>(
    'canal_titulo',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _publicadoEmMeta = const VerificationMeta(
    'publicadoEm',
  );
  @override
  late final GeneratedColumn<DateTime> publicadoEm = GeneratedColumn<DateTime>(
    'publicado_em',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<Aptidao, String> aptidao =
      GeneratedColumn<String>(
        'aptidao',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: Constant(Aptidao.naoVerificado.name),
      ).withConverter<Aptidao>($VideosTable.$converteraptidao);
  static const VerificationMeta _motivoInaptoMeta = const VerificationMeta(
    'motivoInapto',
  );
  @override
  late final GeneratedColumn<String> motivoInapto = GeneratedColumn<String>(
    'motivo_inapto',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _ultimaCheckEmMeta = const VerificationMeta(
    'ultimaCheckEm',
  );
  @override
  late final GeneratedColumn<DateTime> ultimaCheckEm =
      GeneratedColumn<DateTime>(
        'ultima_check_em',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    atualizadoEm,
    deletadoEm,
    youtubeId,
    titulo,
    thumbUrl,
    duracaoSeg,
    canalId,
    canalTitulo,
    publicadoEm,
    aptidao,
    motivoInapto,
    ultimaCheckEm,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'videos';
  @override
  VerificationContext validateIntegrity(
    Insertable<Video> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('atualizado_em')) {
      context.handle(
        _atualizadoEmMeta,
        atualizadoEm.isAcceptableOrUnknown(
          data['atualizado_em']!,
          _atualizadoEmMeta,
        ),
      );
    }
    if (data.containsKey('deletado_em')) {
      context.handle(
        _deletadoEmMeta,
        deletadoEm.isAcceptableOrUnknown(data['deletado_em']!, _deletadoEmMeta),
      );
    }
    if (data.containsKey('youtube_id')) {
      context.handle(
        _youtubeIdMeta,
        youtubeId.isAcceptableOrUnknown(data['youtube_id']!, _youtubeIdMeta),
      );
    } else if (isInserting) {
      context.missing(_youtubeIdMeta);
    }
    if (data.containsKey('titulo')) {
      context.handle(
        _tituloMeta,
        titulo.isAcceptableOrUnknown(data['titulo']!, _tituloMeta),
      );
    } else if (isInserting) {
      context.missing(_tituloMeta);
    }
    if (data.containsKey('thumb_url')) {
      context.handle(
        _thumbUrlMeta,
        thumbUrl.isAcceptableOrUnknown(data['thumb_url']!, _thumbUrlMeta),
      );
    } else if (isInserting) {
      context.missing(_thumbUrlMeta);
    }
    if (data.containsKey('duracao_seg')) {
      context.handle(
        _duracaoSegMeta,
        duracaoSeg.isAcceptableOrUnknown(data['duracao_seg']!, _duracaoSegMeta),
      );
    }
    if (data.containsKey('canal_id')) {
      context.handle(
        _canalIdMeta,
        canalId.isAcceptableOrUnknown(data['canal_id']!, _canalIdMeta),
      );
    }
    if (data.containsKey('canal_titulo')) {
      context.handle(
        _canalTituloMeta,
        canalTitulo.isAcceptableOrUnknown(
          data['canal_titulo']!,
          _canalTituloMeta,
        ),
      );
    }
    if (data.containsKey('publicado_em')) {
      context.handle(
        _publicadoEmMeta,
        publicadoEm.isAcceptableOrUnknown(
          data['publicado_em']!,
          _publicadoEmMeta,
        ),
      );
    }
    if (data.containsKey('motivo_inapto')) {
      context.handle(
        _motivoInaptoMeta,
        motivoInapto.isAcceptableOrUnknown(
          data['motivo_inapto']!,
          _motivoInaptoMeta,
        ),
      );
    }
    if (data.containsKey('ultima_check_em')) {
      context.handle(
        _ultimaCheckEmMeta,
        ultimaCheckEm.isAcceptableOrUnknown(
          data['ultima_check_em']!,
          _ultimaCheckEmMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Video map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Video(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      atualizadoEm: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}atualizado_em'],
      ),
      deletadoEm: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}deletado_em'],
      ),
      youtubeId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}youtube_id'],
      )!,
      titulo: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}titulo'],
      )!,
      thumbUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}thumb_url'],
      )!,
      duracaoSeg: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}duracao_seg'],
      ),
      canalId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}canal_id'],
      ),
      canalTitulo: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}canal_titulo'],
      ),
      publicadoEm: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}publicado_em'],
      ),
      aptidao: $VideosTable.$converteraptidao.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}aptidao'],
        )!,
      ),
      motivoInapto: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}motivo_inapto'],
      ),
      ultimaCheckEm: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}ultima_check_em'],
      ),
    );
  }

  @override
  $VideosTable createAlias(String alias) {
    return $VideosTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<Aptidao, String, String> $converteraptidao =
      const EnumNameConverter<Aptidao>(Aptidao.values);
}

class Video extends DataClass implements Insertable<Video> {
  final String id;
  final DateTime? atualizadoEm;
  final DateTime? deletadoEm;
  final String youtubeId;
  final String titulo;

  /// Aceite `*.ytimg.com` em qualquer allowlist de host.
  ///
  /// O RSS distribui as thumbs entre subdomínios: num feed medido as imagens
  /// vieram de `i1`, `i2`, `i3` e `i4.ytimg.com`, e nenhuma de `i.ytimg.com`.
  final String thumbUrl;

  /// Preenchida pelo PRÉ-VOO, no aparelho do pai.
  ///
  /// Nenhuma fonte pública informa duração, e a suposição inicial era colher
  /// do player na primeira reprodução — o que só acontece no aparelho da
  /// criança, que tem token só-leitura. Mas `getDuration()` já responde com o
  /// vídeo apenas em cue: a duração chega junto da aprovação, num aparelho
  /// que pode escrever. Medido correto em 7 de 7 vídeos.
  final int? duracaoSeg;
  final String? canalId;
  final String? canalTitulo;
  final DateTime? publicadoEm;
  final Aptidao aptidao;
  final String? motivoInapto;
  final DateTime? ultimaCheckEm;
  const Video({
    required this.id,
    this.atualizadoEm,
    this.deletadoEm,
    required this.youtubeId,
    required this.titulo,
    required this.thumbUrl,
    this.duracaoSeg,
    this.canalId,
    this.canalTitulo,
    this.publicadoEm,
    required this.aptidao,
    this.motivoInapto,
    this.ultimaCheckEm,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    if (!nullToAbsent || atualizadoEm != null) {
      map['atualizado_em'] = Variable<DateTime>(atualizadoEm);
    }
    if (!nullToAbsent || deletadoEm != null) {
      map['deletado_em'] = Variable<DateTime>(deletadoEm);
    }
    map['youtube_id'] = Variable<String>(youtubeId);
    map['titulo'] = Variable<String>(titulo);
    map['thumb_url'] = Variable<String>(thumbUrl);
    if (!nullToAbsent || duracaoSeg != null) {
      map['duracao_seg'] = Variable<int>(duracaoSeg);
    }
    if (!nullToAbsent || canalId != null) {
      map['canal_id'] = Variable<String>(canalId);
    }
    if (!nullToAbsent || canalTitulo != null) {
      map['canal_titulo'] = Variable<String>(canalTitulo);
    }
    if (!nullToAbsent || publicadoEm != null) {
      map['publicado_em'] = Variable<DateTime>(publicadoEm);
    }
    {
      map['aptidao'] = Variable<String>(
        $VideosTable.$converteraptidao.toSql(aptidao),
      );
    }
    if (!nullToAbsent || motivoInapto != null) {
      map['motivo_inapto'] = Variable<String>(motivoInapto);
    }
    if (!nullToAbsent || ultimaCheckEm != null) {
      map['ultima_check_em'] = Variable<DateTime>(ultimaCheckEm);
    }
    return map;
  }

  VideosCompanion toCompanion(bool nullToAbsent) {
    return VideosCompanion(
      id: Value(id),
      atualizadoEm: atualizadoEm == null && nullToAbsent
          ? const Value.absent()
          : Value(atualizadoEm),
      deletadoEm: deletadoEm == null && nullToAbsent
          ? const Value.absent()
          : Value(deletadoEm),
      youtubeId: Value(youtubeId),
      titulo: Value(titulo),
      thumbUrl: Value(thumbUrl),
      duracaoSeg: duracaoSeg == null && nullToAbsent
          ? const Value.absent()
          : Value(duracaoSeg),
      canalId: canalId == null && nullToAbsent
          ? const Value.absent()
          : Value(canalId),
      canalTitulo: canalTitulo == null && nullToAbsent
          ? const Value.absent()
          : Value(canalTitulo),
      publicadoEm: publicadoEm == null && nullToAbsent
          ? const Value.absent()
          : Value(publicadoEm),
      aptidao: Value(aptidao),
      motivoInapto: motivoInapto == null && nullToAbsent
          ? const Value.absent()
          : Value(motivoInapto),
      ultimaCheckEm: ultimaCheckEm == null && nullToAbsent
          ? const Value.absent()
          : Value(ultimaCheckEm),
    );
  }

  factory Video.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Video(
      id: serializer.fromJson<String>(json['id']),
      atualizadoEm: serializer.fromJson<DateTime?>(json['atualizadoEm']),
      deletadoEm: serializer.fromJson<DateTime?>(json['deletadoEm']),
      youtubeId: serializer.fromJson<String>(json['youtubeId']),
      titulo: serializer.fromJson<String>(json['titulo']),
      thumbUrl: serializer.fromJson<String>(json['thumbUrl']),
      duracaoSeg: serializer.fromJson<int?>(json['duracaoSeg']),
      canalId: serializer.fromJson<String?>(json['canalId']),
      canalTitulo: serializer.fromJson<String?>(json['canalTitulo']),
      publicadoEm: serializer.fromJson<DateTime?>(json['publicadoEm']),
      aptidao: $VideosTable.$converteraptidao.fromJson(
        serializer.fromJson<String>(json['aptidao']),
      ),
      motivoInapto: serializer.fromJson<String?>(json['motivoInapto']),
      ultimaCheckEm: serializer.fromJson<DateTime?>(json['ultimaCheckEm']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'atualizadoEm': serializer.toJson<DateTime?>(atualizadoEm),
      'deletadoEm': serializer.toJson<DateTime?>(deletadoEm),
      'youtubeId': serializer.toJson<String>(youtubeId),
      'titulo': serializer.toJson<String>(titulo),
      'thumbUrl': serializer.toJson<String>(thumbUrl),
      'duracaoSeg': serializer.toJson<int?>(duracaoSeg),
      'canalId': serializer.toJson<String?>(canalId),
      'canalTitulo': serializer.toJson<String?>(canalTitulo),
      'publicadoEm': serializer.toJson<DateTime?>(publicadoEm),
      'aptidao': serializer.toJson<String>(
        $VideosTable.$converteraptidao.toJson(aptidao),
      ),
      'motivoInapto': serializer.toJson<String?>(motivoInapto),
      'ultimaCheckEm': serializer.toJson<DateTime?>(ultimaCheckEm),
    };
  }

  Video copyWith({
    String? id,
    Value<DateTime?> atualizadoEm = const Value.absent(),
    Value<DateTime?> deletadoEm = const Value.absent(),
    String? youtubeId,
    String? titulo,
    String? thumbUrl,
    Value<int?> duracaoSeg = const Value.absent(),
    Value<String?> canalId = const Value.absent(),
    Value<String?> canalTitulo = const Value.absent(),
    Value<DateTime?> publicadoEm = const Value.absent(),
    Aptidao? aptidao,
    Value<String?> motivoInapto = const Value.absent(),
    Value<DateTime?> ultimaCheckEm = const Value.absent(),
  }) => Video(
    id: id ?? this.id,
    atualizadoEm: atualizadoEm.present ? atualizadoEm.value : this.atualizadoEm,
    deletadoEm: deletadoEm.present ? deletadoEm.value : this.deletadoEm,
    youtubeId: youtubeId ?? this.youtubeId,
    titulo: titulo ?? this.titulo,
    thumbUrl: thumbUrl ?? this.thumbUrl,
    duracaoSeg: duracaoSeg.present ? duracaoSeg.value : this.duracaoSeg,
    canalId: canalId.present ? canalId.value : this.canalId,
    canalTitulo: canalTitulo.present ? canalTitulo.value : this.canalTitulo,
    publicadoEm: publicadoEm.present ? publicadoEm.value : this.publicadoEm,
    aptidao: aptidao ?? this.aptidao,
    motivoInapto: motivoInapto.present ? motivoInapto.value : this.motivoInapto,
    ultimaCheckEm: ultimaCheckEm.present
        ? ultimaCheckEm.value
        : this.ultimaCheckEm,
  );
  Video copyWithCompanion(VideosCompanion data) {
    return Video(
      id: data.id.present ? data.id.value : this.id,
      atualizadoEm: data.atualizadoEm.present
          ? data.atualizadoEm.value
          : this.atualizadoEm,
      deletadoEm: data.deletadoEm.present
          ? data.deletadoEm.value
          : this.deletadoEm,
      youtubeId: data.youtubeId.present ? data.youtubeId.value : this.youtubeId,
      titulo: data.titulo.present ? data.titulo.value : this.titulo,
      thumbUrl: data.thumbUrl.present ? data.thumbUrl.value : this.thumbUrl,
      duracaoSeg: data.duracaoSeg.present
          ? data.duracaoSeg.value
          : this.duracaoSeg,
      canalId: data.canalId.present ? data.canalId.value : this.canalId,
      canalTitulo: data.canalTitulo.present
          ? data.canalTitulo.value
          : this.canalTitulo,
      publicadoEm: data.publicadoEm.present
          ? data.publicadoEm.value
          : this.publicadoEm,
      aptidao: data.aptidao.present ? data.aptidao.value : this.aptidao,
      motivoInapto: data.motivoInapto.present
          ? data.motivoInapto.value
          : this.motivoInapto,
      ultimaCheckEm: data.ultimaCheckEm.present
          ? data.ultimaCheckEm.value
          : this.ultimaCheckEm,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Video(')
          ..write('id: $id, ')
          ..write('atualizadoEm: $atualizadoEm, ')
          ..write('deletadoEm: $deletadoEm, ')
          ..write('youtubeId: $youtubeId, ')
          ..write('titulo: $titulo, ')
          ..write('thumbUrl: $thumbUrl, ')
          ..write('duracaoSeg: $duracaoSeg, ')
          ..write('canalId: $canalId, ')
          ..write('canalTitulo: $canalTitulo, ')
          ..write('publicadoEm: $publicadoEm, ')
          ..write('aptidao: $aptidao, ')
          ..write('motivoInapto: $motivoInapto, ')
          ..write('ultimaCheckEm: $ultimaCheckEm')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    atualizadoEm,
    deletadoEm,
    youtubeId,
    titulo,
    thumbUrl,
    duracaoSeg,
    canalId,
    canalTitulo,
    publicadoEm,
    aptidao,
    motivoInapto,
    ultimaCheckEm,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Video &&
          other.id == this.id &&
          other.atualizadoEm == this.atualizadoEm &&
          other.deletadoEm == this.deletadoEm &&
          other.youtubeId == this.youtubeId &&
          other.titulo == this.titulo &&
          other.thumbUrl == this.thumbUrl &&
          other.duracaoSeg == this.duracaoSeg &&
          other.canalId == this.canalId &&
          other.canalTitulo == this.canalTitulo &&
          other.publicadoEm == this.publicadoEm &&
          other.aptidao == this.aptidao &&
          other.motivoInapto == this.motivoInapto &&
          other.ultimaCheckEm == this.ultimaCheckEm);
}

class VideosCompanion extends UpdateCompanion<Video> {
  final Value<String> id;
  final Value<DateTime?> atualizadoEm;
  final Value<DateTime?> deletadoEm;
  final Value<String> youtubeId;
  final Value<String> titulo;
  final Value<String> thumbUrl;
  final Value<int?> duracaoSeg;
  final Value<String?> canalId;
  final Value<String?> canalTitulo;
  final Value<DateTime?> publicadoEm;
  final Value<Aptidao> aptidao;
  final Value<String?> motivoInapto;
  final Value<DateTime?> ultimaCheckEm;
  final Value<int> rowid;
  const VideosCompanion({
    this.id = const Value.absent(),
    this.atualizadoEm = const Value.absent(),
    this.deletadoEm = const Value.absent(),
    this.youtubeId = const Value.absent(),
    this.titulo = const Value.absent(),
    this.thumbUrl = const Value.absent(),
    this.duracaoSeg = const Value.absent(),
    this.canalId = const Value.absent(),
    this.canalTitulo = const Value.absent(),
    this.publicadoEm = const Value.absent(),
    this.aptidao = const Value.absent(),
    this.motivoInapto = const Value.absent(),
    this.ultimaCheckEm = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  VideosCompanion.insert({
    required String id,
    this.atualizadoEm = const Value.absent(),
    this.deletadoEm = const Value.absent(),
    required String youtubeId,
    required String titulo,
    required String thumbUrl,
    this.duracaoSeg = const Value.absent(),
    this.canalId = const Value.absent(),
    this.canalTitulo = const Value.absent(),
    this.publicadoEm = const Value.absent(),
    this.aptidao = const Value.absent(),
    this.motivoInapto = const Value.absent(),
    this.ultimaCheckEm = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       youtubeId = Value(youtubeId),
       titulo = Value(titulo),
       thumbUrl = Value(thumbUrl);
  static Insertable<Video> custom({
    Expression<String>? id,
    Expression<DateTime>? atualizadoEm,
    Expression<DateTime>? deletadoEm,
    Expression<String>? youtubeId,
    Expression<String>? titulo,
    Expression<String>? thumbUrl,
    Expression<int>? duracaoSeg,
    Expression<String>? canalId,
    Expression<String>? canalTitulo,
    Expression<DateTime>? publicadoEm,
    Expression<String>? aptidao,
    Expression<String>? motivoInapto,
    Expression<DateTime>? ultimaCheckEm,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (atualizadoEm != null) 'atualizado_em': atualizadoEm,
      if (deletadoEm != null) 'deletado_em': deletadoEm,
      if (youtubeId != null) 'youtube_id': youtubeId,
      if (titulo != null) 'titulo': titulo,
      if (thumbUrl != null) 'thumb_url': thumbUrl,
      if (duracaoSeg != null) 'duracao_seg': duracaoSeg,
      if (canalId != null) 'canal_id': canalId,
      if (canalTitulo != null) 'canal_titulo': canalTitulo,
      if (publicadoEm != null) 'publicado_em': publicadoEm,
      if (aptidao != null) 'aptidao': aptidao,
      if (motivoInapto != null) 'motivo_inapto': motivoInapto,
      if (ultimaCheckEm != null) 'ultima_check_em': ultimaCheckEm,
      if (rowid != null) 'rowid': rowid,
    });
  }

  VideosCompanion copyWith({
    Value<String>? id,
    Value<DateTime?>? atualizadoEm,
    Value<DateTime?>? deletadoEm,
    Value<String>? youtubeId,
    Value<String>? titulo,
    Value<String>? thumbUrl,
    Value<int?>? duracaoSeg,
    Value<String?>? canalId,
    Value<String?>? canalTitulo,
    Value<DateTime?>? publicadoEm,
    Value<Aptidao>? aptidao,
    Value<String?>? motivoInapto,
    Value<DateTime?>? ultimaCheckEm,
    Value<int>? rowid,
  }) {
    return VideosCompanion(
      id: id ?? this.id,
      atualizadoEm: atualizadoEm ?? this.atualizadoEm,
      deletadoEm: deletadoEm ?? this.deletadoEm,
      youtubeId: youtubeId ?? this.youtubeId,
      titulo: titulo ?? this.titulo,
      thumbUrl: thumbUrl ?? this.thumbUrl,
      duracaoSeg: duracaoSeg ?? this.duracaoSeg,
      canalId: canalId ?? this.canalId,
      canalTitulo: canalTitulo ?? this.canalTitulo,
      publicadoEm: publicadoEm ?? this.publicadoEm,
      aptidao: aptidao ?? this.aptidao,
      motivoInapto: motivoInapto ?? this.motivoInapto,
      ultimaCheckEm: ultimaCheckEm ?? this.ultimaCheckEm,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (atualizadoEm.present) {
      map['atualizado_em'] = Variable<DateTime>(atualizadoEm.value);
    }
    if (deletadoEm.present) {
      map['deletado_em'] = Variable<DateTime>(deletadoEm.value);
    }
    if (youtubeId.present) {
      map['youtube_id'] = Variable<String>(youtubeId.value);
    }
    if (titulo.present) {
      map['titulo'] = Variable<String>(titulo.value);
    }
    if (thumbUrl.present) {
      map['thumb_url'] = Variable<String>(thumbUrl.value);
    }
    if (duracaoSeg.present) {
      map['duracao_seg'] = Variable<int>(duracaoSeg.value);
    }
    if (canalId.present) {
      map['canal_id'] = Variable<String>(canalId.value);
    }
    if (canalTitulo.present) {
      map['canal_titulo'] = Variable<String>(canalTitulo.value);
    }
    if (publicadoEm.present) {
      map['publicado_em'] = Variable<DateTime>(publicadoEm.value);
    }
    if (aptidao.present) {
      map['aptidao'] = Variable<String>(
        $VideosTable.$converteraptidao.toSql(aptidao.value),
      );
    }
    if (motivoInapto.present) {
      map['motivo_inapto'] = Variable<String>(motivoInapto.value);
    }
    if (ultimaCheckEm.present) {
      map['ultima_check_em'] = Variable<DateTime>(ultimaCheckEm.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('VideosCompanion(')
          ..write('id: $id, ')
          ..write('atualizadoEm: $atualizadoEm, ')
          ..write('deletadoEm: $deletadoEm, ')
          ..write('youtubeId: $youtubeId, ')
          ..write('titulo: $titulo, ')
          ..write('thumbUrl: $thumbUrl, ')
          ..write('duracaoSeg: $duracaoSeg, ')
          ..write('canalId: $canalId, ')
          ..write('canalTitulo: $canalTitulo, ')
          ..write('publicadoEm: $publicadoEm, ')
          ..write('aptidao: $aptidao, ')
          ..write('motivoInapto: $motivoInapto, ')
          ..write('ultimaCheckEm: $ultimaCheckEm, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $VideosDaFamiliaTable extends VideosDaFamilia
    with TableInfo<$VideosDaFamiliaTable, VideoDaFamilia> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $VideosDaFamiliaTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _atualizadoEmMeta = const VerificationMeta(
    'atualizadoEm',
  );
  @override
  late final GeneratedColumn<DateTime> atualizadoEm = GeneratedColumn<DateTime>(
    'atualizado_em',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _deletadoEmMeta = const VerificationMeta(
    'deletadoEm',
  );
  @override
  late final GeneratedColumn<DateTime> deletadoEm = GeneratedColumn<DateTime>(
    'deletado_em',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _familiaIdMeta = const VerificationMeta(
    'familiaId',
  );
  @override
  late final GeneratedColumn<String> familiaId = GeneratedColumn<String>(
    'familia_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES familias (id)',
    ),
  );
  static const VerificationMeta _videoIdMeta = const VerificationMeta(
    'videoId',
  );
  @override
  late final GeneratedColumn<String> videoId = GeneratedColumn<String>(
    'video_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES videos (id)',
    ),
  );
  @override
  late final GeneratedColumnWithTypeConverter<EstadoDoVideo, String> estado =
      GeneratedColumn<String>(
        'estado',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<EstadoDoVideo>($VideosDaFamiliaTable.$converterestado);
  static const VerificationMeta _origemFonteIdMeta = const VerificationMeta(
    'origemFonteId',
  );
  @override
  late final GeneratedColumn<String> origemFonteId = GeneratedColumn<String>(
    'origem_fonte_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES fontes (id)',
    ),
  );
  static const VerificationMeta _liberadoSozinhoMeta = const VerificationMeta(
    'liberadoSozinho',
  );
  @override
  late final GeneratedColumn<bool> liberadoSozinho = GeneratedColumn<bool>(
    'liberado_sozinho',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("liberado_sozinho" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _aprovadoEmMeta = const VerificationMeta(
    'aprovadoEm',
  );
  @override
  late final GeneratedColumn<DateTime> aprovadoEm = GeneratedColumn<DateTime>(
    'aprovado_em',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _criadoEmMeta = const VerificationMeta(
    'criadoEm',
  );
  @override
  late final GeneratedColumn<DateTime> criadoEm = GeneratedColumn<DateTime>(
    'criado_em',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    atualizadoEm,
    deletadoEm,
    familiaId,
    videoId,
    estado,
    origemFonteId,
    liberadoSozinho,
    aprovadoEm,
    criadoEm,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'videos_da_familia';
  @override
  VerificationContext validateIntegrity(
    Insertable<VideoDaFamilia> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('atualizado_em')) {
      context.handle(
        _atualizadoEmMeta,
        atualizadoEm.isAcceptableOrUnknown(
          data['atualizado_em']!,
          _atualizadoEmMeta,
        ),
      );
    }
    if (data.containsKey('deletado_em')) {
      context.handle(
        _deletadoEmMeta,
        deletadoEm.isAcceptableOrUnknown(data['deletado_em']!, _deletadoEmMeta),
      );
    }
    if (data.containsKey('familia_id')) {
      context.handle(
        _familiaIdMeta,
        familiaId.isAcceptableOrUnknown(data['familia_id']!, _familiaIdMeta),
      );
    } else if (isInserting) {
      context.missing(_familiaIdMeta);
    }
    if (data.containsKey('video_id')) {
      context.handle(
        _videoIdMeta,
        videoId.isAcceptableOrUnknown(data['video_id']!, _videoIdMeta),
      );
    } else if (isInserting) {
      context.missing(_videoIdMeta);
    }
    if (data.containsKey('origem_fonte_id')) {
      context.handle(
        _origemFonteIdMeta,
        origemFonteId.isAcceptableOrUnknown(
          data['origem_fonte_id']!,
          _origemFonteIdMeta,
        ),
      );
    }
    if (data.containsKey('liberado_sozinho')) {
      context.handle(
        _liberadoSozinhoMeta,
        liberadoSozinho.isAcceptableOrUnknown(
          data['liberado_sozinho']!,
          _liberadoSozinhoMeta,
        ),
      );
    }
    if (data.containsKey('aprovado_em')) {
      context.handle(
        _aprovadoEmMeta,
        aprovadoEm.isAcceptableOrUnknown(data['aprovado_em']!, _aprovadoEmMeta),
      );
    }
    if (data.containsKey('criado_em')) {
      context.handle(
        _criadoEmMeta,
        criadoEm.isAcceptableOrUnknown(data['criado_em']!, _criadoEmMeta),
      );
    } else if (isInserting) {
      context.missing(_criadoEmMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {familiaId, videoId},
  ];
  @override
  VideoDaFamilia map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return VideoDaFamilia(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      atualizadoEm: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}atualizado_em'],
      ),
      deletadoEm: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}deletado_em'],
      ),
      familiaId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}familia_id'],
      )!,
      videoId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}video_id'],
      )!,
      estado: $VideosDaFamiliaTable.$converterestado.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}estado'],
        )!,
      ),
      origemFonteId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}origem_fonte_id'],
      ),
      liberadoSozinho: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}liberado_sozinho'],
      )!,
      aprovadoEm: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}aprovado_em'],
      ),
      criadoEm: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}criado_em'],
      )!,
    );
  }

  @override
  $VideosDaFamiliaTable createAlias(String alias) {
    return $VideosDaFamiliaTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<EstadoDoVideo, String, String> $converterestado =
      const EnumNameConverter<EstadoDoVideo>(EstadoDoVideo.values);
}

class VideoDaFamilia extends DataClass implements Insertable<VideoDaFamilia> {
  final String id;
  final DateTime? atualizadoEm;
  final DateTime? deletadoEm;
  final String familiaId;
  final String videoId;
  final EstadoDoVideo estado;
  final String? origemFonteId;

  /// Entrou por um canal de confiança ([Fontes.autoAprovar]), sem um "sim"
  /// do pai a este vídeo em particular.
  ///
  /// Fica gravado depois da aprovação de propósito: é o que deixa o pai
  /// rever, em "Liberados", o que chegou às crianças sem ele olhar.
  final bool liberadoSozinho;
  final DateTime? aprovadoEm;
  final DateTime criadoEm;
  const VideoDaFamilia({
    required this.id,
    this.atualizadoEm,
    this.deletadoEm,
    required this.familiaId,
    required this.videoId,
    required this.estado,
    this.origemFonteId,
    required this.liberadoSozinho,
    this.aprovadoEm,
    required this.criadoEm,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    if (!nullToAbsent || atualizadoEm != null) {
      map['atualizado_em'] = Variable<DateTime>(atualizadoEm);
    }
    if (!nullToAbsent || deletadoEm != null) {
      map['deletado_em'] = Variable<DateTime>(deletadoEm);
    }
    map['familia_id'] = Variable<String>(familiaId);
    map['video_id'] = Variable<String>(videoId);
    {
      map['estado'] = Variable<String>(
        $VideosDaFamiliaTable.$converterestado.toSql(estado),
      );
    }
    if (!nullToAbsent || origemFonteId != null) {
      map['origem_fonte_id'] = Variable<String>(origemFonteId);
    }
    map['liberado_sozinho'] = Variable<bool>(liberadoSozinho);
    if (!nullToAbsent || aprovadoEm != null) {
      map['aprovado_em'] = Variable<DateTime>(aprovadoEm);
    }
    map['criado_em'] = Variable<DateTime>(criadoEm);
    return map;
  }

  VideosDaFamiliaCompanion toCompanion(bool nullToAbsent) {
    return VideosDaFamiliaCompanion(
      id: Value(id),
      atualizadoEm: atualizadoEm == null && nullToAbsent
          ? const Value.absent()
          : Value(atualizadoEm),
      deletadoEm: deletadoEm == null && nullToAbsent
          ? const Value.absent()
          : Value(deletadoEm),
      familiaId: Value(familiaId),
      videoId: Value(videoId),
      estado: Value(estado),
      origemFonteId: origemFonteId == null && nullToAbsent
          ? const Value.absent()
          : Value(origemFonteId),
      liberadoSozinho: Value(liberadoSozinho),
      aprovadoEm: aprovadoEm == null && nullToAbsent
          ? const Value.absent()
          : Value(aprovadoEm),
      criadoEm: Value(criadoEm),
    );
  }

  factory VideoDaFamilia.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return VideoDaFamilia(
      id: serializer.fromJson<String>(json['id']),
      atualizadoEm: serializer.fromJson<DateTime?>(json['atualizadoEm']),
      deletadoEm: serializer.fromJson<DateTime?>(json['deletadoEm']),
      familiaId: serializer.fromJson<String>(json['familiaId']),
      videoId: serializer.fromJson<String>(json['videoId']),
      estado: $VideosDaFamiliaTable.$converterestado.fromJson(
        serializer.fromJson<String>(json['estado']),
      ),
      origemFonteId: serializer.fromJson<String?>(json['origemFonteId']),
      liberadoSozinho: serializer.fromJson<bool>(json['liberadoSozinho']),
      aprovadoEm: serializer.fromJson<DateTime?>(json['aprovadoEm']),
      criadoEm: serializer.fromJson<DateTime>(json['criadoEm']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'atualizadoEm': serializer.toJson<DateTime?>(atualizadoEm),
      'deletadoEm': serializer.toJson<DateTime?>(deletadoEm),
      'familiaId': serializer.toJson<String>(familiaId),
      'videoId': serializer.toJson<String>(videoId),
      'estado': serializer.toJson<String>(
        $VideosDaFamiliaTable.$converterestado.toJson(estado),
      ),
      'origemFonteId': serializer.toJson<String?>(origemFonteId),
      'liberadoSozinho': serializer.toJson<bool>(liberadoSozinho),
      'aprovadoEm': serializer.toJson<DateTime?>(aprovadoEm),
      'criadoEm': serializer.toJson<DateTime>(criadoEm),
    };
  }

  VideoDaFamilia copyWith({
    String? id,
    Value<DateTime?> atualizadoEm = const Value.absent(),
    Value<DateTime?> deletadoEm = const Value.absent(),
    String? familiaId,
    String? videoId,
    EstadoDoVideo? estado,
    Value<String?> origemFonteId = const Value.absent(),
    bool? liberadoSozinho,
    Value<DateTime?> aprovadoEm = const Value.absent(),
    DateTime? criadoEm,
  }) => VideoDaFamilia(
    id: id ?? this.id,
    atualizadoEm: atualizadoEm.present ? atualizadoEm.value : this.atualizadoEm,
    deletadoEm: deletadoEm.present ? deletadoEm.value : this.deletadoEm,
    familiaId: familiaId ?? this.familiaId,
    videoId: videoId ?? this.videoId,
    estado: estado ?? this.estado,
    origemFonteId: origemFonteId.present
        ? origemFonteId.value
        : this.origemFonteId,
    liberadoSozinho: liberadoSozinho ?? this.liberadoSozinho,
    aprovadoEm: aprovadoEm.present ? aprovadoEm.value : this.aprovadoEm,
    criadoEm: criadoEm ?? this.criadoEm,
  );
  VideoDaFamilia copyWithCompanion(VideosDaFamiliaCompanion data) {
    return VideoDaFamilia(
      id: data.id.present ? data.id.value : this.id,
      atualizadoEm: data.atualizadoEm.present
          ? data.atualizadoEm.value
          : this.atualizadoEm,
      deletadoEm: data.deletadoEm.present
          ? data.deletadoEm.value
          : this.deletadoEm,
      familiaId: data.familiaId.present ? data.familiaId.value : this.familiaId,
      videoId: data.videoId.present ? data.videoId.value : this.videoId,
      estado: data.estado.present ? data.estado.value : this.estado,
      origemFonteId: data.origemFonteId.present
          ? data.origemFonteId.value
          : this.origemFonteId,
      liberadoSozinho: data.liberadoSozinho.present
          ? data.liberadoSozinho.value
          : this.liberadoSozinho,
      aprovadoEm: data.aprovadoEm.present
          ? data.aprovadoEm.value
          : this.aprovadoEm,
      criadoEm: data.criadoEm.present ? data.criadoEm.value : this.criadoEm,
    );
  }

  @override
  String toString() {
    return (StringBuffer('VideoDaFamilia(')
          ..write('id: $id, ')
          ..write('atualizadoEm: $atualizadoEm, ')
          ..write('deletadoEm: $deletadoEm, ')
          ..write('familiaId: $familiaId, ')
          ..write('videoId: $videoId, ')
          ..write('estado: $estado, ')
          ..write('origemFonteId: $origemFonteId, ')
          ..write('liberadoSozinho: $liberadoSozinho, ')
          ..write('aprovadoEm: $aprovadoEm, ')
          ..write('criadoEm: $criadoEm')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    atualizadoEm,
    deletadoEm,
    familiaId,
    videoId,
    estado,
    origemFonteId,
    liberadoSozinho,
    aprovadoEm,
    criadoEm,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is VideoDaFamilia &&
          other.id == this.id &&
          other.atualizadoEm == this.atualizadoEm &&
          other.deletadoEm == this.deletadoEm &&
          other.familiaId == this.familiaId &&
          other.videoId == this.videoId &&
          other.estado == this.estado &&
          other.origemFonteId == this.origemFonteId &&
          other.liberadoSozinho == this.liberadoSozinho &&
          other.aprovadoEm == this.aprovadoEm &&
          other.criadoEm == this.criadoEm);
}

class VideosDaFamiliaCompanion extends UpdateCompanion<VideoDaFamilia> {
  final Value<String> id;
  final Value<DateTime?> atualizadoEm;
  final Value<DateTime?> deletadoEm;
  final Value<String> familiaId;
  final Value<String> videoId;
  final Value<EstadoDoVideo> estado;
  final Value<String?> origemFonteId;
  final Value<bool> liberadoSozinho;
  final Value<DateTime?> aprovadoEm;
  final Value<DateTime> criadoEm;
  final Value<int> rowid;
  const VideosDaFamiliaCompanion({
    this.id = const Value.absent(),
    this.atualizadoEm = const Value.absent(),
    this.deletadoEm = const Value.absent(),
    this.familiaId = const Value.absent(),
    this.videoId = const Value.absent(),
    this.estado = const Value.absent(),
    this.origemFonteId = const Value.absent(),
    this.liberadoSozinho = const Value.absent(),
    this.aprovadoEm = const Value.absent(),
    this.criadoEm = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  VideosDaFamiliaCompanion.insert({
    required String id,
    this.atualizadoEm = const Value.absent(),
    this.deletadoEm = const Value.absent(),
    required String familiaId,
    required String videoId,
    required EstadoDoVideo estado,
    this.origemFonteId = const Value.absent(),
    this.liberadoSozinho = const Value.absent(),
    this.aprovadoEm = const Value.absent(),
    required DateTime criadoEm,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       familiaId = Value(familiaId),
       videoId = Value(videoId),
       estado = Value(estado),
       criadoEm = Value(criadoEm);
  static Insertable<VideoDaFamilia> custom({
    Expression<String>? id,
    Expression<DateTime>? atualizadoEm,
    Expression<DateTime>? deletadoEm,
    Expression<String>? familiaId,
    Expression<String>? videoId,
    Expression<String>? estado,
    Expression<String>? origemFonteId,
    Expression<bool>? liberadoSozinho,
    Expression<DateTime>? aprovadoEm,
    Expression<DateTime>? criadoEm,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (atualizadoEm != null) 'atualizado_em': atualizadoEm,
      if (deletadoEm != null) 'deletado_em': deletadoEm,
      if (familiaId != null) 'familia_id': familiaId,
      if (videoId != null) 'video_id': videoId,
      if (estado != null) 'estado': estado,
      if (origemFonteId != null) 'origem_fonte_id': origemFonteId,
      if (liberadoSozinho != null) 'liberado_sozinho': liberadoSozinho,
      if (aprovadoEm != null) 'aprovado_em': aprovadoEm,
      if (criadoEm != null) 'criado_em': criadoEm,
      if (rowid != null) 'rowid': rowid,
    });
  }

  VideosDaFamiliaCompanion copyWith({
    Value<String>? id,
    Value<DateTime?>? atualizadoEm,
    Value<DateTime?>? deletadoEm,
    Value<String>? familiaId,
    Value<String>? videoId,
    Value<EstadoDoVideo>? estado,
    Value<String?>? origemFonteId,
    Value<bool>? liberadoSozinho,
    Value<DateTime?>? aprovadoEm,
    Value<DateTime>? criadoEm,
    Value<int>? rowid,
  }) {
    return VideosDaFamiliaCompanion(
      id: id ?? this.id,
      atualizadoEm: atualizadoEm ?? this.atualizadoEm,
      deletadoEm: deletadoEm ?? this.deletadoEm,
      familiaId: familiaId ?? this.familiaId,
      videoId: videoId ?? this.videoId,
      estado: estado ?? this.estado,
      origemFonteId: origemFonteId ?? this.origemFonteId,
      liberadoSozinho: liberadoSozinho ?? this.liberadoSozinho,
      aprovadoEm: aprovadoEm ?? this.aprovadoEm,
      criadoEm: criadoEm ?? this.criadoEm,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (atualizadoEm.present) {
      map['atualizado_em'] = Variable<DateTime>(atualizadoEm.value);
    }
    if (deletadoEm.present) {
      map['deletado_em'] = Variable<DateTime>(deletadoEm.value);
    }
    if (familiaId.present) {
      map['familia_id'] = Variable<String>(familiaId.value);
    }
    if (videoId.present) {
      map['video_id'] = Variable<String>(videoId.value);
    }
    if (estado.present) {
      map['estado'] = Variable<String>(
        $VideosDaFamiliaTable.$converterestado.toSql(estado.value),
      );
    }
    if (origemFonteId.present) {
      map['origem_fonte_id'] = Variable<String>(origemFonteId.value);
    }
    if (liberadoSozinho.present) {
      map['liberado_sozinho'] = Variable<bool>(liberadoSozinho.value);
    }
    if (aprovadoEm.present) {
      map['aprovado_em'] = Variable<DateTime>(aprovadoEm.value);
    }
    if (criadoEm.present) {
      map['criado_em'] = Variable<DateTime>(criadoEm.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('VideosDaFamiliaCompanion(')
          ..write('id: $id, ')
          ..write('atualizadoEm: $atualizadoEm, ')
          ..write('deletadoEm: $deletadoEm, ')
          ..write('familiaId: $familiaId, ')
          ..write('videoId: $videoId, ')
          ..write('estado: $estado, ')
          ..write('origemFonteId: $origemFonteId, ')
          ..write('liberadoSozinho: $liberadoSozinho, ')
          ..write('aprovadoEm: $aprovadoEm, ')
          ..write('criadoEm: $criadoEm, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $VideosDaFonteTable extends VideosDaFonte
    with TableInfo<$VideosDaFonteTable, VideoDaFonte> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $VideosDaFonteTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _atualizadoEmMeta = const VerificationMeta(
    'atualizadoEm',
  );
  @override
  late final GeneratedColumn<DateTime> atualizadoEm = GeneratedColumn<DateTime>(
    'atualizado_em',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _deletadoEmMeta = const VerificationMeta(
    'deletadoEm',
  );
  @override
  late final GeneratedColumn<DateTime> deletadoEm = GeneratedColumn<DateTime>(
    'deletado_em',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _fonteIdMeta = const VerificationMeta(
    'fonteId',
  );
  @override
  late final GeneratedColumn<String> fonteId = GeneratedColumn<String>(
    'fonte_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES fontes (id)',
    ),
  );
  static const VerificationMeta _videoIdMeta = const VerificationMeta(
    'videoId',
  );
  @override
  late final GeneratedColumn<String> videoId = GeneratedColumn<String>(
    'video_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES videos (id)',
    ),
  );
  static const VerificationMeta _posicaoMeta = const VerificationMeta(
    'posicao',
  );
  @override
  late final GeneratedColumn<int> posicao = GeneratedColumn<int>(
    'posicao',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    atualizadoEm,
    deletadoEm,
    fonteId,
    videoId,
    posicao,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'videos_da_fonte';
  @override
  VerificationContext validateIntegrity(
    Insertable<VideoDaFonte> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('atualizado_em')) {
      context.handle(
        _atualizadoEmMeta,
        atualizadoEm.isAcceptableOrUnknown(
          data['atualizado_em']!,
          _atualizadoEmMeta,
        ),
      );
    }
    if (data.containsKey('deletado_em')) {
      context.handle(
        _deletadoEmMeta,
        deletadoEm.isAcceptableOrUnknown(data['deletado_em']!, _deletadoEmMeta),
      );
    }
    if (data.containsKey('fonte_id')) {
      context.handle(
        _fonteIdMeta,
        fonteId.isAcceptableOrUnknown(data['fonte_id']!, _fonteIdMeta),
      );
    } else if (isInserting) {
      context.missing(_fonteIdMeta);
    }
    if (data.containsKey('video_id')) {
      context.handle(
        _videoIdMeta,
        videoId.isAcceptableOrUnknown(data['video_id']!, _videoIdMeta),
      );
    } else if (isInserting) {
      context.missing(_videoIdMeta);
    }
    if (data.containsKey('posicao')) {
      context.handle(
        _posicaoMeta,
        posicao.isAcceptableOrUnknown(data['posicao']!, _posicaoMeta),
      );
    } else if (isInserting) {
      context.missing(_posicaoMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {fonteId, videoId};
  @override
  VideoDaFonte map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return VideoDaFonte(
      atualizadoEm: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}atualizado_em'],
      ),
      deletadoEm: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}deletado_em'],
      ),
      fonteId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}fonte_id'],
      )!,
      videoId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}video_id'],
      )!,
      posicao: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}posicao'],
      )!,
    );
  }

  @override
  $VideosDaFonteTable createAlias(String alias) {
    return $VideosDaFonteTable(attachedDatabase, alias);
  }
}

class VideoDaFonte extends DataClass implements Insertable<VideoDaFonte> {
  final DateTime? atualizadoEm;
  final DateTime? deletadoEm;
  final String fonteId;
  final String videoId;
  final int posicao;
  const VideoDaFonte({
    this.atualizadoEm,
    this.deletadoEm,
    required this.fonteId,
    required this.videoId,
    required this.posicao,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (!nullToAbsent || atualizadoEm != null) {
      map['atualizado_em'] = Variable<DateTime>(atualizadoEm);
    }
    if (!nullToAbsent || deletadoEm != null) {
      map['deletado_em'] = Variable<DateTime>(deletadoEm);
    }
    map['fonte_id'] = Variable<String>(fonteId);
    map['video_id'] = Variable<String>(videoId);
    map['posicao'] = Variable<int>(posicao);
    return map;
  }

  VideosDaFonteCompanion toCompanion(bool nullToAbsent) {
    return VideosDaFonteCompanion(
      atualizadoEm: atualizadoEm == null && nullToAbsent
          ? const Value.absent()
          : Value(atualizadoEm),
      deletadoEm: deletadoEm == null && nullToAbsent
          ? const Value.absent()
          : Value(deletadoEm),
      fonteId: Value(fonteId),
      videoId: Value(videoId),
      posicao: Value(posicao),
    );
  }

  factory VideoDaFonte.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return VideoDaFonte(
      atualizadoEm: serializer.fromJson<DateTime?>(json['atualizadoEm']),
      deletadoEm: serializer.fromJson<DateTime?>(json['deletadoEm']),
      fonteId: serializer.fromJson<String>(json['fonteId']),
      videoId: serializer.fromJson<String>(json['videoId']),
      posicao: serializer.fromJson<int>(json['posicao']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'atualizadoEm': serializer.toJson<DateTime?>(atualizadoEm),
      'deletadoEm': serializer.toJson<DateTime?>(deletadoEm),
      'fonteId': serializer.toJson<String>(fonteId),
      'videoId': serializer.toJson<String>(videoId),
      'posicao': serializer.toJson<int>(posicao),
    };
  }

  VideoDaFonte copyWith({
    Value<DateTime?> atualizadoEm = const Value.absent(),
    Value<DateTime?> deletadoEm = const Value.absent(),
    String? fonteId,
    String? videoId,
    int? posicao,
  }) => VideoDaFonte(
    atualizadoEm: atualizadoEm.present ? atualizadoEm.value : this.atualizadoEm,
    deletadoEm: deletadoEm.present ? deletadoEm.value : this.deletadoEm,
    fonteId: fonteId ?? this.fonteId,
    videoId: videoId ?? this.videoId,
    posicao: posicao ?? this.posicao,
  );
  VideoDaFonte copyWithCompanion(VideosDaFonteCompanion data) {
    return VideoDaFonte(
      atualizadoEm: data.atualizadoEm.present
          ? data.atualizadoEm.value
          : this.atualizadoEm,
      deletadoEm: data.deletadoEm.present
          ? data.deletadoEm.value
          : this.deletadoEm,
      fonteId: data.fonteId.present ? data.fonteId.value : this.fonteId,
      videoId: data.videoId.present ? data.videoId.value : this.videoId,
      posicao: data.posicao.present ? data.posicao.value : this.posicao,
    );
  }

  @override
  String toString() {
    return (StringBuffer('VideoDaFonte(')
          ..write('atualizadoEm: $atualizadoEm, ')
          ..write('deletadoEm: $deletadoEm, ')
          ..write('fonteId: $fonteId, ')
          ..write('videoId: $videoId, ')
          ..write('posicao: $posicao')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(atualizadoEm, deletadoEm, fonteId, videoId, posicao);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is VideoDaFonte &&
          other.atualizadoEm == this.atualizadoEm &&
          other.deletadoEm == this.deletadoEm &&
          other.fonteId == this.fonteId &&
          other.videoId == this.videoId &&
          other.posicao == this.posicao);
}

class VideosDaFonteCompanion extends UpdateCompanion<VideoDaFonte> {
  final Value<DateTime?> atualizadoEm;
  final Value<DateTime?> deletadoEm;
  final Value<String> fonteId;
  final Value<String> videoId;
  final Value<int> posicao;
  final Value<int> rowid;
  const VideosDaFonteCompanion({
    this.atualizadoEm = const Value.absent(),
    this.deletadoEm = const Value.absent(),
    this.fonteId = const Value.absent(),
    this.videoId = const Value.absent(),
    this.posicao = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  VideosDaFonteCompanion.insert({
    this.atualizadoEm = const Value.absent(),
    this.deletadoEm = const Value.absent(),
    required String fonteId,
    required String videoId,
    required int posicao,
    this.rowid = const Value.absent(),
  }) : fonteId = Value(fonteId),
       videoId = Value(videoId),
       posicao = Value(posicao);
  static Insertable<VideoDaFonte> custom({
    Expression<DateTime>? atualizadoEm,
    Expression<DateTime>? deletadoEm,
    Expression<String>? fonteId,
    Expression<String>? videoId,
    Expression<int>? posicao,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (atualizadoEm != null) 'atualizado_em': atualizadoEm,
      if (deletadoEm != null) 'deletado_em': deletadoEm,
      if (fonteId != null) 'fonte_id': fonteId,
      if (videoId != null) 'video_id': videoId,
      if (posicao != null) 'posicao': posicao,
      if (rowid != null) 'rowid': rowid,
    });
  }

  VideosDaFonteCompanion copyWith({
    Value<DateTime?>? atualizadoEm,
    Value<DateTime?>? deletadoEm,
    Value<String>? fonteId,
    Value<String>? videoId,
    Value<int>? posicao,
    Value<int>? rowid,
  }) {
    return VideosDaFonteCompanion(
      atualizadoEm: atualizadoEm ?? this.atualizadoEm,
      deletadoEm: deletadoEm ?? this.deletadoEm,
      fonteId: fonteId ?? this.fonteId,
      videoId: videoId ?? this.videoId,
      posicao: posicao ?? this.posicao,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (atualizadoEm.present) {
      map['atualizado_em'] = Variable<DateTime>(atualizadoEm.value);
    }
    if (deletadoEm.present) {
      map['deletado_em'] = Variable<DateTime>(deletadoEm.value);
    }
    if (fonteId.present) {
      map['fonte_id'] = Variable<String>(fonteId.value);
    }
    if (videoId.present) {
      map['video_id'] = Variable<String>(videoId.value);
    }
    if (posicao.present) {
      map['posicao'] = Variable<int>(posicao.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('VideosDaFonteCompanion(')
          ..write('atualizadoEm: $atualizadoEm, ')
          ..write('deletadoEm: $deletadoEm, ')
          ..write('fonteId: $fonteId, ')
          ..write('videoId: $videoId, ')
          ..write('posicao: $posicao, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ColecoesTable extends Colecoes with TableInfo<$ColecoesTable, Colecao> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ColecoesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _atualizadoEmMeta = const VerificationMeta(
    'atualizadoEm',
  );
  @override
  late final GeneratedColumn<DateTime> atualizadoEm = GeneratedColumn<DateTime>(
    'atualizado_em',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _deletadoEmMeta = const VerificationMeta(
    'deletadoEm',
  );
  @override
  late final GeneratedColumn<DateTime> deletadoEm = GeneratedColumn<DateTime>(
    'deletado_em',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _familiaIdMeta = const VerificationMeta(
    'familiaId',
  );
  @override
  late final GeneratedColumn<String> familiaId = GeneratedColumn<String>(
    'familia_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES familias (id)',
    ),
  );
  static const VerificationMeta _nomeMeta = const VerificationMeta('nome');
  @override
  late final GeneratedColumn<String> nome = GeneratedColumn<String>(
    'nome',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _iconeMeta = const VerificationMeta('icone');
  @override
  late final GeneratedColumn<String> icone = GeneratedColumn<String>(
    'icone',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _ordemMeta = const VerificationMeta('ordem');
  @override
  late final GeneratedColumn<int> ordem = GeneratedColumn<int>(
    'ordem',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _rodizioPorVezMeta = const VerificationMeta(
    'rodizioPorVez',
  );
  @override
  late final GeneratedColumn<int> rodizioPorVez = GeneratedColumn<int>(
    'rodizio_por_vez',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _rodizioDiaMeta = const VerificationMeta(
    'rodizioDia',
  );
  @override
  late final GeneratedColumn<int> rodizioDia = GeneratedColumn<int>(
    'rodizio_dia',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _rodizioDesdeMeta = const VerificationMeta(
    'rodizioDesde',
  );
  @override
  late final GeneratedColumn<DateTime> rodizioDesde = GeneratedColumn<DateTime>(
    'rodizio_desde',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    atualizadoEm,
    deletadoEm,
    familiaId,
    nome,
    icone,
    ordem,
    rodizioPorVez,
    rodizioDia,
    rodizioDesde,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'colecoes';
  @override
  VerificationContext validateIntegrity(
    Insertable<Colecao> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('atualizado_em')) {
      context.handle(
        _atualizadoEmMeta,
        atualizadoEm.isAcceptableOrUnknown(
          data['atualizado_em']!,
          _atualizadoEmMeta,
        ),
      );
    }
    if (data.containsKey('deletado_em')) {
      context.handle(
        _deletadoEmMeta,
        deletadoEm.isAcceptableOrUnknown(data['deletado_em']!, _deletadoEmMeta),
      );
    }
    if (data.containsKey('familia_id')) {
      context.handle(
        _familiaIdMeta,
        familiaId.isAcceptableOrUnknown(data['familia_id']!, _familiaIdMeta),
      );
    } else if (isInserting) {
      context.missing(_familiaIdMeta);
    }
    if (data.containsKey('nome')) {
      context.handle(
        _nomeMeta,
        nome.isAcceptableOrUnknown(data['nome']!, _nomeMeta),
      );
    } else if (isInserting) {
      context.missing(_nomeMeta);
    }
    if (data.containsKey('icone')) {
      context.handle(
        _iconeMeta,
        icone.isAcceptableOrUnknown(data['icone']!, _iconeMeta),
      );
    }
    if (data.containsKey('ordem')) {
      context.handle(
        _ordemMeta,
        ordem.isAcceptableOrUnknown(data['ordem']!, _ordemMeta),
      );
    }
    if (data.containsKey('rodizio_por_vez')) {
      context.handle(
        _rodizioPorVezMeta,
        rodizioPorVez.isAcceptableOrUnknown(
          data['rodizio_por_vez']!,
          _rodizioPorVezMeta,
        ),
      );
    }
    if (data.containsKey('rodizio_dia')) {
      context.handle(
        _rodizioDiaMeta,
        rodizioDia.isAcceptableOrUnknown(data['rodizio_dia']!, _rodizioDiaMeta),
      );
    }
    if (data.containsKey('rodizio_desde')) {
      context.handle(
        _rodizioDesdeMeta,
        rodizioDesde.isAcceptableOrUnknown(
          data['rodizio_desde']!,
          _rodizioDesdeMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Colecao map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Colecao(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      atualizadoEm: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}atualizado_em'],
      ),
      deletadoEm: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}deletado_em'],
      ),
      familiaId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}familia_id'],
      )!,
      nome: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}nome'],
      )!,
      icone: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}icone'],
      ),
      ordem: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}ordem'],
      )!,
      rodizioPorVez: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}rodizio_por_vez'],
      ),
      rodizioDia: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}rodizio_dia'],
      )!,
      rodizioDesde: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}rodizio_desde'],
      ),
    );
  }

  @override
  $ColecoesTable createAlias(String alias) {
    return $ColecoesTable(attachedDatabase, alias);
  }
}

class Colecao extends DataClass implements Insertable<Colecao> {
  final String id;
  final DateTime? atualizadoEm;
  final DateTime? deletadoEm;
  final String familiaId;
  final String nome;
  final String? icone;
  final int ordem;

  /// Rodízio: quantos vídeos ficam à vista por vez. `null` = sem rodízio.
  ///
  /// Só a configuração mora aqui — a prateleira da semana é CALCULADA
  /// (`lib/dados/rodizio.dart`), para todo aparelho chegar ao mesmo
  /// resultado sem sincronizar estado nenhum. É acordo da família, como
  /// [RegrasDeTempo], e viaja na troca de catálogo.
  final int? rodizioPorVez;

  /// Dia da troca, 0 = domingo (mesma convenção de `diasSemana`).
  final int rodizioDia;

  /// Início do ciclo. "Trocar agora" recua uma semana daqui.
  final DateTime? rodizioDesde;
  const Colecao({
    required this.id,
    this.atualizadoEm,
    this.deletadoEm,
    required this.familiaId,
    required this.nome,
    this.icone,
    required this.ordem,
    this.rodizioPorVez,
    required this.rodizioDia,
    this.rodizioDesde,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    if (!nullToAbsent || atualizadoEm != null) {
      map['atualizado_em'] = Variable<DateTime>(atualizadoEm);
    }
    if (!nullToAbsent || deletadoEm != null) {
      map['deletado_em'] = Variable<DateTime>(deletadoEm);
    }
    map['familia_id'] = Variable<String>(familiaId);
    map['nome'] = Variable<String>(nome);
    if (!nullToAbsent || icone != null) {
      map['icone'] = Variable<String>(icone);
    }
    map['ordem'] = Variable<int>(ordem);
    if (!nullToAbsent || rodizioPorVez != null) {
      map['rodizio_por_vez'] = Variable<int>(rodizioPorVez);
    }
    map['rodizio_dia'] = Variable<int>(rodizioDia);
    if (!nullToAbsent || rodizioDesde != null) {
      map['rodizio_desde'] = Variable<DateTime>(rodizioDesde);
    }
    return map;
  }

  ColecoesCompanion toCompanion(bool nullToAbsent) {
    return ColecoesCompanion(
      id: Value(id),
      atualizadoEm: atualizadoEm == null && nullToAbsent
          ? const Value.absent()
          : Value(atualizadoEm),
      deletadoEm: deletadoEm == null && nullToAbsent
          ? const Value.absent()
          : Value(deletadoEm),
      familiaId: Value(familiaId),
      nome: Value(nome),
      icone: icone == null && nullToAbsent
          ? const Value.absent()
          : Value(icone),
      ordem: Value(ordem),
      rodizioPorVez: rodizioPorVez == null && nullToAbsent
          ? const Value.absent()
          : Value(rodizioPorVez),
      rodizioDia: Value(rodizioDia),
      rodizioDesde: rodizioDesde == null && nullToAbsent
          ? const Value.absent()
          : Value(rodizioDesde),
    );
  }

  factory Colecao.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Colecao(
      id: serializer.fromJson<String>(json['id']),
      atualizadoEm: serializer.fromJson<DateTime?>(json['atualizadoEm']),
      deletadoEm: serializer.fromJson<DateTime?>(json['deletadoEm']),
      familiaId: serializer.fromJson<String>(json['familiaId']),
      nome: serializer.fromJson<String>(json['nome']),
      icone: serializer.fromJson<String?>(json['icone']),
      ordem: serializer.fromJson<int>(json['ordem']),
      rodizioPorVez: serializer.fromJson<int?>(json['rodizioPorVez']),
      rodizioDia: serializer.fromJson<int>(json['rodizioDia']),
      rodizioDesde: serializer.fromJson<DateTime?>(json['rodizioDesde']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'atualizadoEm': serializer.toJson<DateTime?>(atualizadoEm),
      'deletadoEm': serializer.toJson<DateTime?>(deletadoEm),
      'familiaId': serializer.toJson<String>(familiaId),
      'nome': serializer.toJson<String>(nome),
      'icone': serializer.toJson<String?>(icone),
      'ordem': serializer.toJson<int>(ordem),
      'rodizioPorVez': serializer.toJson<int?>(rodizioPorVez),
      'rodizioDia': serializer.toJson<int>(rodizioDia),
      'rodizioDesde': serializer.toJson<DateTime?>(rodizioDesde),
    };
  }

  Colecao copyWith({
    String? id,
    Value<DateTime?> atualizadoEm = const Value.absent(),
    Value<DateTime?> deletadoEm = const Value.absent(),
    String? familiaId,
    String? nome,
    Value<String?> icone = const Value.absent(),
    int? ordem,
    Value<int?> rodizioPorVez = const Value.absent(),
    int? rodizioDia,
    Value<DateTime?> rodizioDesde = const Value.absent(),
  }) => Colecao(
    id: id ?? this.id,
    atualizadoEm: atualizadoEm.present ? atualizadoEm.value : this.atualizadoEm,
    deletadoEm: deletadoEm.present ? deletadoEm.value : this.deletadoEm,
    familiaId: familiaId ?? this.familiaId,
    nome: nome ?? this.nome,
    icone: icone.present ? icone.value : this.icone,
    ordem: ordem ?? this.ordem,
    rodizioPorVez: rodizioPorVez.present
        ? rodizioPorVez.value
        : this.rodizioPorVez,
    rodizioDia: rodizioDia ?? this.rodizioDia,
    rodizioDesde: rodizioDesde.present ? rodizioDesde.value : this.rodizioDesde,
  );
  Colecao copyWithCompanion(ColecoesCompanion data) {
    return Colecao(
      id: data.id.present ? data.id.value : this.id,
      atualizadoEm: data.atualizadoEm.present
          ? data.atualizadoEm.value
          : this.atualizadoEm,
      deletadoEm: data.deletadoEm.present
          ? data.deletadoEm.value
          : this.deletadoEm,
      familiaId: data.familiaId.present ? data.familiaId.value : this.familiaId,
      nome: data.nome.present ? data.nome.value : this.nome,
      icone: data.icone.present ? data.icone.value : this.icone,
      ordem: data.ordem.present ? data.ordem.value : this.ordem,
      rodizioPorVez: data.rodizioPorVez.present
          ? data.rodizioPorVez.value
          : this.rodizioPorVez,
      rodizioDia: data.rodizioDia.present
          ? data.rodizioDia.value
          : this.rodizioDia,
      rodizioDesde: data.rodizioDesde.present
          ? data.rodizioDesde.value
          : this.rodizioDesde,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Colecao(')
          ..write('id: $id, ')
          ..write('atualizadoEm: $atualizadoEm, ')
          ..write('deletadoEm: $deletadoEm, ')
          ..write('familiaId: $familiaId, ')
          ..write('nome: $nome, ')
          ..write('icone: $icone, ')
          ..write('ordem: $ordem, ')
          ..write('rodizioPorVez: $rodizioPorVez, ')
          ..write('rodizioDia: $rodizioDia, ')
          ..write('rodizioDesde: $rodizioDesde')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    atualizadoEm,
    deletadoEm,
    familiaId,
    nome,
    icone,
    ordem,
    rodizioPorVez,
    rodizioDia,
    rodizioDesde,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Colecao &&
          other.id == this.id &&
          other.atualizadoEm == this.atualizadoEm &&
          other.deletadoEm == this.deletadoEm &&
          other.familiaId == this.familiaId &&
          other.nome == this.nome &&
          other.icone == this.icone &&
          other.ordem == this.ordem &&
          other.rodizioPorVez == this.rodizioPorVez &&
          other.rodizioDia == this.rodizioDia &&
          other.rodizioDesde == this.rodizioDesde);
}

class ColecoesCompanion extends UpdateCompanion<Colecao> {
  final Value<String> id;
  final Value<DateTime?> atualizadoEm;
  final Value<DateTime?> deletadoEm;
  final Value<String> familiaId;
  final Value<String> nome;
  final Value<String?> icone;
  final Value<int> ordem;
  final Value<int?> rodizioPorVez;
  final Value<int> rodizioDia;
  final Value<DateTime?> rodizioDesde;
  final Value<int> rowid;
  const ColecoesCompanion({
    this.id = const Value.absent(),
    this.atualizadoEm = const Value.absent(),
    this.deletadoEm = const Value.absent(),
    this.familiaId = const Value.absent(),
    this.nome = const Value.absent(),
    this.icone = const Value.absent(),
    this.ordem = const Value.absent(),
    this.rodizioPorVez = const Value.absent(),
    this.rodizioDia = const Value.absent(),
    this.rodizioDesde = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ColecoesCompanion.insert({
    required String id,
    this.atualizadoEm = const Value.absent(),
    this.deletadoEm = const Value.absent(),
    required String familiaId,
    required String nome,
    this.icone = const Value.absent(),
    this.ordem = const Value.absent(),
    this.rodizioPorVez = const Value.absent(),
    this.rodizioDia = const Value.absent(),
    this.rodizioDesde = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       familiaId = Value(familiaId),
       nome = Value(nome);
  static Insertable<Colecao> custom({
    Expression<String>? id,
    Expression<DateTime>? atualizadoEm,
    Expression<DateTime>? deletadoEm,
    Expression<String>? familiaId,
    Expression<String>? nome,
    Expression<String>? icone,
    Expression<int>? ordem,
    Expression<int>? rodizioPorVez,
    Expression<int>? rodizioDia,
    Expression<DateTime>? rodizioDesde,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (atualizadoEm != null) 'atualizado_em': atualizadoEm,
      if (deletadoEm != null) 'deletado_em': deletadoEm,
      if (familiaId != null) 'familia_id': familiaId,
      if (nome != null) 'nome': nome,
      if (icone != null) 'icone': icone,
      if (ordem != null) 'ordem': ordem,
      if (rodizioPorVez != null) 'rodizio_por_vez': rodizioPorVez,
      if (rodizioDia != null) 'rodizio_dia': rodizioDia,
      if (rodizioDesde != null) 'rodizio_desde': rodizioDesde,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ColecoesCompanion copyWith({
    Value<String>? id,
    Value<DateTime?>? atualizadoEm,
    Value<DateTime?>? deletadoEm,
    Value<String>? familiaId,
    Value<String>? nome,
    Value<String?>? icone,
    Value<int>? ordem,
    Value<int?>? rodizioPorVez,
    Value<int>? rodizioDia,
    Value<DateTime?>? rodizioDesde,
    Value<int>? rowid,
  }) {
    return ColecoesCompanion(
      id: id ?? this.id,
      atualizadoEm: atualizadoEm ?? this.atualizadoEm,
      deletadoEm: deletadoEm ?? this.deletadoEm,
      familiaId: familiaId ?? this.familiaId,
      nome: nome ?? this.nome,
      icone: icone ?? this.icone,
      ordem: ordem ?? this.ordem,
      rodizioPorVez: rodizioPorVez ?? this.rodizioPorVez,
      rodizioDia: rodizioDia ?? this.rodizioDia,
      rodizioDesde: rodizioDesde ?? this.rodizioDesde,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (atualizadoEm.present) {
      map['atualizado_em'] = Variable<DateTime>(atualizadoEm.value);
    }
    if (deletadoEm.present) {
      map['deletado_em'] = Variable<DateTime>(deletadoEm.value);
    }
    if (familiaId.present) {
      map['familia_id'] = Variable<String>(familiaId.value);
    }
    if (nome.present) {
      map['nome'] = Variable<String>(nome.value);
    }
    if (icone.present) {
      map['icone'] = Variable<String>(icone.value);
    }
    if (ordem.present) {
      map['ordem'] = Variable<int>(ordem.value);
    }
    if (rodizioPorVez.present) {
      map['rodizio_por_vez'] = Variable<int>(rodizioPorVez.value);
    }
    if (rodizioDia.present) {
      map['rodizio_dia'] = Variable<int>(rodizioDia.value);
    }
    if (rodizioDesde.present) {
      map['rodizio_desde'] = Variable<DateTime>(rodizioDesde.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ColecoesCompanion(')
          ..write('id: $id, ')
          ..write('atualizadoEm: $atualizadoEm, ')
          ..write('deletadoEm: $deletadoEm, ')
          ..write('familiaId: $familiaId, ')
          ..write('nome: $nome, ')
          ..write('icone: $icone, ')
          ..write('ordem: $ordem, ')
          ..write('rodizioPorVez: $rodizioPorVez, ')
          ..write('rodizioDia: $rodizioDia, ')
          ..write('rodizioDesde: $rodizioDesde, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ItensDaColecaoTable extends ItensDaColecao
    with TableInfo<$ItensDaColecaoTable, ItemDaColecao> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ItensDaColecaoTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _atualizadoEmMeta = const VerificationMeta(
    'atualizadoEm',
  );
  @override
  late final GeneratedColumn<DateTime> atualizadoEm = GeneratedColumn<DateTime>(
    'atualizado_em',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _deletadoEmMeta = const VerificationMeta(
    'deletadoEm',
  );
  @override
  late final GeneratedColumn<DateTime> deletadoEm = GeneratedColumn<DateTime>(
    'deletado_em',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _colecaoIdMeta = const VerificationMeta(
    'colecaoId',
  );
  @override
  late final GeneratedColumn<String> colecaoId = GeneratedColumn<String>(
    'colecao_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES colecoes (id)',
    ),
  );
  static const VerificationMeta _videoIdMeta = const VerificationMeta(
    'videoId',
  );
  @override
  late final GeneratedColumn<String> videoId = GeneratedColumn<String>(
    'video_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES videos (id)',
    ),
  );
  static const VerificationMeta _ordemMeta = const VerificationMeta('ordem');
  @override
  late final GeneratedColumn<int> ordem = GeneratedColumn<int>(
    'ordem',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [
    atualizadoEm,
    deletadoEm,
    colecaoId,
    videoId,
    ordem,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'itens_da_colecao';
  @override
  VerificationContext validateIntegrity(
    Insertable<ItemDaColecao> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('atualizado_em')) {
      context.handle(
        _atualizadoEmMeta,
        atualizadoEm.isAcceptableOrUnknown(
          data['atualizado_em']!,
          _atualizadoEmMeta,
        ),
      );
    }
    if (data.containsKey('deletado_em')) {
      context.handle(
        _deletadoEmMeta,
        deletadoEm.isAcceptableOrUnknown(data['deletado_em']!, _deletadoEmMeta),
      );
    }
    if (data.containsKey('colecao_id')) {
      context.handle(
        _colecaoIdMeta,
        colecaoId.isAcceptableOrUnknown(data['colecao_id']!, _colecaoIdMeta),
      );
    } else if (isInserting) {
      context.missing(_colecaoIdMeta);
    }
    if (data.containsKey('video_id')) {
      context.handle(
        _videoIdMeta,
        videoId.isAcceptableOrUnknown(data['video_id']!, _videoIdMeta),
      );
    } else if (isInserting) {
      context.missing(_videoIdMeta);
    }
    if (data.containsKey('ordem')) {
      context.handle(
        _ordemMeta,
        ordem.isAcceptableOrUnknown(data['ordem']!, _ordemMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {colecaoId, videoId};
  @override
  ItemDaColecao map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ItemDaColecao(
      atualizadoEm: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}atualizado_em'],
      ),
      deletadoEm: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}deletado_em'],
      ),
      colecaoId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}colecao_id'],
      )!,
      videoId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}video_id'],
      )!,
      ordem: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}ordem'],
      )!,
    );
  }

  @override
  $ItensDaColecaoTable createAlias(String alias) {
    return $ItensDaColecaoTable(attachedDatabase, alias);
  }
}

class ItemDaColecao extends DataClass implements Insertable<ItemDaColecao> {
  final DateTime? atualizadoEm;
  final DateTime? deletadoEm;
  final String colecaoId;
  final String videoId;
  final int ordem;
  const ItemDaColecao({
    this.atualizadoEm,
    this.deletadoEm,
    required this.colecaoId,
    required this.videoId,
    required this.ordem,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (!nullToAbsent || atualizadoEm != null) {
      map['atualizado_em'] = Variable<DateTime>(atualizadoEm);
    }
    if (!nullToAbsent || deletadoEm != null) {
      map['deletado_em'] = Variable<DateTime>(deletadoEm);
    }
    map['colecao_id'] = Variable<String>(colecaoId);
    map['video_id'] = Variable<String>(videoId);
    map['ordem'] = Variable<int>(ordem);
    return map;
  }

  ItensDaColecaoCompanion toCompanion(bool nullToAbsent) {
    return ItensDaColecaoCompanion(
      atualizadoEm: atualizadoEm == null && nullToAbsent
          ? const Value.absent()
          : Value(atualizadoEm),
      deletadoEm: deletadoEm == null && nullToAbsent
          ? const Value.absent()
          : Value(deletadoEm),
      colecaoId: Value(colecaoId),
      videoId: Value(videoId),
      ordem: Value(ordem),
    );
  }

  factory ItemDaColecao.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ItemDaColecao(
      atualizadoEm: serializer.fromJson<DateTime?>(json['atualizadoEm']),
      deletadoEm: serializer.fromJson<DateTime?>(json['deletadoEm']),
      colecaoId: serializer.fromJson<String>(json['colecaoId']),
      videoId: serializer.fromJson<String>(json['videoId']),
      ordem: serializer.fromJson<int>(json['ordem']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'atualizadoEm': serializer.toJson<DateTime?>(atualizadoEm),
      'deletadoEm': serializer.toJson<DateTime?>(deletadoEm),
      'colecaoId': serializer.toJson<String>(colecaoId),
      'videoId': serializer.toJson<String>(videoId),
      'ordem': serializer.toJson<int>(ordem),
    };
  }

  ItemDaColecao copyWith({
    Value<DateTime?> atualizadoEm = const Value.absent(),
    Value<DateTime?> deletadoEm = const Value.absent(),
    String? colecaoId,
    String? videoId,
    int? ordem,
  }) => ItemDaColecao(
    atualizadoEm: atualizadoEm.present ? atualizadoEm.value : this.atualizadoEm,
    deletadoEm: deletadoEm.present ? deletadoEm.value : this.deletadoEm,
    colecaoId: colecaoId ?? this.colecaoId,
    videoId: videoId ?? this.videoId,
    ordem: ordem ?? this.ordem,
  );
  ItemDaColecao copyWithCompanion(ItensDaColecaoCompanion data) {
    return ItemDaColecao(
      atualizadoEm: data.atualizadoEm.present
          ? data.atualizadoEm.value
          : this.atualizadoEm,
      deletadoEm: data.deletadoEm.present
          ? data.deletadoEm.value
          : this.deletadoEm,
      colecaoId: data.colecaoId.present ? data.colecaoId.value : this.colecaoId,
      videoId: data.videoId.present ? data.videoId.value : this.videoId,
      ordem: data.ordem.present ? data.ordem.value : this.ordem,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ItemDaColecao(')
          ..write('atualizadoEm: $atualizadoEm, ')
          ..write('deletadoEm: $deletadoEm, ')
          ..write('colecaoId: $colecaoId, ')
          ..write('videoId: $videoId, ')
          ..write('ordem: $ordem')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(atualizadoEm, deletadoEm, colecaoId, videoId, ordem);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ItemDaColecao &&
          other.atualizadoEm == this.atualizadoEm &&
          other.deletadoEm == this.deletadoEm &&
          other.colecaoId == this.colecaoId &&
          other.videoId == this.videoId &&
          other.ordem == this.ordem);
}

class ItensDaColecaoCompanion extends UpdateCompanion<ItemDaColecao> {
  final Value<DateTime?> atualizadoEm;
  final Value<DateTime?> deletadoEm;
  final Value<String> colecaoId;
  final Value<String> videoId;
  final Value<int> ordem;
  final Value<int> rowid;
  const ItensDaColecaoCompanion({
    this.atualizadoEm = const Value.absent(),
    this.deletadoEm = const Value.absent(),
    this.colecaoId = const Value.absent(),
    this.videoId = const Value.absent(),
    this.ordem = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ItensDaColecaoCompanion.insert({
    this.atualizadoEm = const Value.absent(),
    this.deletadoEm = const Value.absent(),
    required String colecaoId,
    required String videoId,
    this.ordem = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : colecaoId = Value(colecaoId),
       videoId = Value(videoId);
  static Insertable<ItemDaColecao> custom({
    Expression<DateTime>? atualizadoEm,
    Expression<DateTime>? deletadoEm,
    Expression<String>? colecaoId,
    Expression<String>? videoId,
    Expression<int>? ordem,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (atualizadoEm != null) 'atualizado_em': atualizadoEm,
      if (deletadoEm != null) 'deletado_em': deletadoEm,
      if (colecaoId != null) 'colecao_id': colecaoId,
      if (videoId != null) 'video_id': videoId,
      if (ordem != null) 'ordem': ordem,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ItensDaColecaoCompanion copyWith({
    Value<DateTime?>? atualizadoEm,
    Value<DateTime?>? deletadoEm,
    Value<String>? colecaoId,
    Value<String>? videoId,
    Value<int>? ordem,
    Value<int>? rowid,
  }) {
    return ItensDaColecaoCompanion(
      atualizadoEm: atualizadoEm ?? this.atualizadoEm,
      deletadoEm: deletadoEm ?? this.deletadoEm,
      colecaoId: colecaoId ?? this.colecaoId,
      videoId: videoId ?? this.videoId,
      ordem: ordem ?? this.ordem,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (atualizadoEm.present) {
      map['atualizado_em'] = Variable<DateTime>(atualizadoEm.value);
    }
    if (deletadoEm.present) {
      map['deletado_em'] = Variable<DateTime>(deletadoEm.value);
    }
    if (colecaoId.present) {
      map['colecao_id'] = Variable<String>(colecaoId.value);
    }
    if (videoId.present) {
      map['video_id'] = Variable<String>(videoId.value);
    }
    if (ordem.present) {
      map['ordem'] = Variable<int>(ordem.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ItensDaColecaoCompanion(')
          ..write('atualizadoEm: $atualizadoEm, ')
          ..write('deletadoEm: $deletadoEm, ')
          ..write('colecaoId: $colecaoId, ')
          ..write('videoId: $videoId, ')
          ..write('ordem: $ordem, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AcessosDoPerfilTable extends AcessosDoPerfil
    with TableInfo<$AcessosDoPerfilTable, AcessoDoPerfil> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AcessosDoPerfilTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _atualizadoEmMeta = const VerificationMeta(
    'atualizadoEm',
  );
  @override
  late final GeneratedColumn<DateTime> atualizadoEm = GeneratedColumn<DateTime>(
    'atualizado_em',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _deletadoEmMeta = const VerificationMeta(
    'deletadoEm',
  );
  @override
  late final GeneratedColumn<DateTime> deletadoEm = GeneratedColumn<DateTime>(
    'deletado_em',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _perfilIdMeta = const VerificationMeta(
    'perfilId',
  );
  @override
  late final GeneratedColumn<String> perfilId = GeneratedColumn<String>(
    'perfil_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES perfis_de_crianca (id)',
    ),
  );
  static const VerificationMeta _colecaoIdMeta = const VerificationMeta(
    'colecaoId',
  );
  @override
  late final GeneratedColumn<String> colecaoId = GeneratedColumn<String>(
    'colecao_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES colecoes (id)',
    ),
  );
  @override
  List<GeneratedColumn> get $columns => [
    atualizadoEm,
    deletadoEm,
    perfilId,
    colecaoId,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'acessos_do_perfil';
  @override
  VerificationContext validateIntegrity(
    Insertable<AcessoDoPerfil> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('atualizado_em')) {
      context.handle(
        _atualizadoEmMeta,
        atualizadoEm.isAcceptableOrUnknown(
          data['atualizado_em']!,
          _atualizadoEmMeta,
        ),
      );
    }
    if (data.containsKey('deletado_em')) {
      context.handle(
        _deletadoEmMeta,
        deletadoEm.isAcceptableOrUnknown(data['deletado_em']!, _deletadoEmMeta),
      );
    }
    if (data.containsKey('perfil_id')) {
      context.handle(
        _perfilIdMeta,
        perfilId.isAcceptableOrUnknown(data['perfil_id']!, _perfilIdMeta),
      );
    } else if (isInserting) {
      context.missing(_perfilIdMeta);
    }
    if (data.containsKey('colecao_id')) {
      context.handle(
        _colecaoIdMeta,
        colecaoId.isAcceptableOrUnknown(data['colecao_id']!, _colecaoIdMeta),
      );
    } else if (isInserting) {
      context.missing(_colecaoIdMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {perfilId, colecaoId};
  @override
  AcessoDoPerfil map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AcessoDoPerfil(
      atualizadoEm: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}atualizado_em'],
      ),
      deletadoEm: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}deletado_em'],
      ),
      perfilId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}perfil_id'],
      )!,
      colecaoId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}colecao_id'],
      )!,
    );
  }

  @override
  $AcessosDoPerfilTable createAlias(String alias) {
    return $AcessosDoPerfilTable(attachedDatabase, alias);
  }
}

class AcessoDoPerfil extends DataClass implements Insertable<AcessoDoPerfil> {
  final DateTime? atualizadoEm;
  final DateTime? deletadoEm;
  final String perfilId;
  final String colecaoId;
  const AcessoDoPerfil({
    this.atualizadoEm,
    this.deletadoEm,
    required this.perfilId,
    required this.colecaoId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (!nullToAbsent || atualizadoEm != null) {
      map['atualizado_em'] = Variable<DateTime>(atualizadoEm);
    }
    if (!nullToAbsent || deletadoEm != null) {
      map['deletado_em'] = Variable<DateTime>(deletadoEm);
    }
    map['perfil_id'] = Variable<String>(perfilId);
    map['colecao_id'] = Variable<String>(colecaoId);
    return map;
  }

  AcessosDoPerfilCompanion toCompanion(bool nullToAbsent) {
    return AcessosDoPerfilCompanion(
      atualizadoEm: atualizadoEm == null && nullToAbsent
          ? const Value.absent()
          : Value(atualizadoEm),
      deletadoEm: deletadoEm == null && nullToAbsent
          ? const Value.absent()
          : Value(deletadoEm),
      perfilId: Value(perfilId),
      colecaoId: Value(colecaoId),
    );
  }

  factory AcessoDoPerfil.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AcessoDoPerfil(
      atualizadoEm: serializer.fromJson<DateTime?>(json['atualizadoEm']),
      deletadoEm: serializer.fromJson<DateTime?>(json['deletadoEm']),
      perfilId: serializer.fromJson<String>(json['perfilId']),
      colecaoId: serializer.fromJson<String>(json['colecaoId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'atualizadoEm': serializer.toJson<DateTime?>(atualizadoEm),
      'deletadoEm': serializer.toJson<DateTime?>(deletadoEm),
      'perfilId': serializer.toJson<String>(perfilId),
      'colecaoId': serializer.toJson<String>(colecaoId),
    };
  }

  AcessoDoPerfil copyWith({
    Value<DateTime?> atualizadoEm = const Value.absent(),
    Value<DateTime?> deletadoEm = const Value.absent(),
    String? perfilId,
    String? colecaoId,
  }) => AcessoDoPerfil(
    atualizadoEm: atualizadoEm.present ? atualizadoEm.value : this.atualizadoEm,
    deletadoEm: deletadoEm.present ? deletadoEm.value : this.deletadoEm,
    perfilId: perfilId ?? this.perfilId,
    colecaoId: colecaoId ?? this.colecaoId,
  );
  AcessoDoPerfil copyWithCompanion(AcessosDoPerfilCompanion data) {
    return AcessoDoPerfil(
      atualizadoEm: data.atualizadoEm.present
          ? data.atualizadoEm.value
          : this.atualizadoEm,
      deletadoEm: data.deletadoEm.present
          ? data.deletadoEm.value
          : this.deletadoEm,
      perfilId: data.perfilId.present ? data.perfilId.value : this.perfilId,
      colecaoId: data.colecaoId.present ? data.colecaoId.value : this.colecaoId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AcessoDoPerfil(')
          ..write('atualizadoEm: $atualizadoEm, ')
          ..write('deletadoEm: $deletadoEm, ')
          ..write('perfilId: $perfilId, ')
          ..write('colecaoId: $colecaoId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(atualizadoEm, deletadoEm, perfilId, colecaoId);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AcessoDoPerfil &&
          other.atualizadoEm == this.atualizadoEm &&
          other.deletadoEm == this.deletadoEm &&
          other.perfilId == this.perfilId &&
          other.colecaoId == this.colecaoId);
}

class AcessosDoPerfilCompanion extends UpdateCompanion<AcessoDoPerfil> {
  final Value<DateTime?> atualizadoEm;
  final Value<DateTime?> deletadoEm;
  final Value<String> perfilId;
  final Value<String> colecaoId;
  final Value<int> rowid;
  const AcessosDoPerfilCompanion({
    this.atualizadoEm = const Value.absent(),
    this.deletadoEm = const Value.absent(),
    this.perfilId = const Value.absent(),
    this.colecaoId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AcessosDoPerfilCompanion.insert({
    this.atualizadoEm = const Value.absent(),
    this.deletadoEm = const Value.absent(),
    required String perfilId,
    required String colecaoId,
    this.rowid = const Value.absent(),
  }) : perfilId = Value(perfilId),
       colecaoId = Value(colecaoId);
  static Insertable<AcessoDoPerfil> custom({
    Expression<DateTime>? atualizadoEm,
    Expression<DateTime>? deletadoEm,
    Expression<String>? perfilId,
    Expression<String>? colecaoId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (atualizadoEm != null) 'atualizado_em': atualizadoEm,
      if (deletadoEm != null) 'deletado_em': deletadoEm,
      if (perfilId != null) 'perfil_id': perfilId,
      if (colecaoId != null) 'colecao_id': colecaoId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AcessosDoPerfilCompanion copyWith({
    Value<DateTime?>? atualizadoEm,
    Value<DateTime?>? deletadoEm,
    Value<String>? perfilId,
    Value<String>? colecaoId,
    Value<int>? rowid,
  }) {
    return AcessosDoPerfilCompanion(
      atualizadoEm: atualizadoEm ?? this.atualizadoEm,
      deletadoEm: deletadoEm ?? this.deletadoEm,
      perfilId: perfilId ?? this.perfilId,
      colecaoId: colecaoId ?? this.colecaoId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (atualizadoEm.present) {
      map['atualizado_em'] = Variable<DateTime>(atualizadoEm.value);
    }
    if (deletadoEm.present) {
      map['deletado_em'] = Variable<DateTime>(deletadoEm.value);
    }
    if (perfilId.present) {
      map['perfil_id'] = Variable<String>(perfilId.value);
    }
    if (colecaoId.present) {
      map['colecao_id'] = Variable<String>(colecaoId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AcessosDoPerfilCompanion(')
          ..write('atualizadoEm: $atualizadoEm, ')
          ..write('deletadoEm: $deletadoEm, ')
          ..write('perfilId: $perfilId, ')
          ..write('colecaoId: $colecaoId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $RegrasDeTempoTable extends RegrasDeTempo
    with TableInfo<$RegrasDeTempoTable, RegraDeTempo> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RegrasDeTempoTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _atualizadoEmMeta = const VerificationMeta(
    'atualizadoEm',
  );
  @override
  late final GeneratedColumn<DateTime> atualizadoEm = GeneratedColumn<DateTime>(
    'atualizado_em',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _deletadoEmMeta = const VerificationMeta(
    'deletadoEm',
  );
  @override
  late final GeneratedColumn<DateTime> deletadoEm = GeneratedColumn<DateTime>(
    'deletado_em',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _perfilIdMeta = const VerificationMeta(
    'perfilId',
  );
  @override
  late final GeneratedColumn<String> perfilId = GeneratedColumn<String>(
    'perfil_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'UNIQUE REFERENCES perfis_de_crianca (id)',
    ),
  );
  static const VerificationMeta _minutosPorDiaMeta = const VerificationMeta(
    'minutosPorDia',
  );
  @override
  late final GeneratedColumn<int> minutosPorDia = GeneratedColumn<int>(
    'minutos_por_dia',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _horaInicioMeta = const VerificationMeta(
    'horaInicio',
  );
  @override
  late final GeneratedColumn<int> horaInicio = GeneratedColumn<int>(
    'hora_inicio',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _horaFimMeta = const VerificationMeta(
    'horaFim',
  );
  @override
  late final GeneratedColumn<int> horaFim = GeneratedColumn<int>(
    'hora_fim',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _diasSemanaMeta = const VerificationMeta(
    'diasSemana',
  );
  @override
  late final GeneratedColumn<String> diasSemana = GeneratedColumn<String>(
    'dias_semana',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('0,1,2,3,4,5,6'),
  );
  static const VerificationMeta _videosPorSessaoMeta = const VerificationMeta(
    'videosPorSessao',
  );
  @override
  late final GeneratedColumn<int> videosPorSessao = GeneratedColumn<int>(
    'videos_por_sessao',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    atualizadoEm,
    deletadoEm,
    perfilId,
    minutosPorDia,
    horaInicio,
    horaFim,
    diasSemana,
    videosPorSessao,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'regras_de_tempo';
  @override
  VerificationContext validateIntegrity(
    Insertable<RegraDeTempo> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('atualizado_em')) {
      context.handle(
        _atualizadoEmMeta,
        atualizadoEm.isAcceptableOrUnknown(
          data['atualizado_em']!,
          _atualizadoEmMeta,
        ),
      );
    }
    if (data.containsKey('deletado_em')) {
      context.handle(
        _deletadoEmMeta,
        deletadoEm.isAcceptableOrUnknown(data['deletado_em']!, _deletadoEmMeta),
      );
    }
    if (data.containsKey('perfil_id')) {
      context.handle(
        _perfilIdMeta,
        perfilId.isAcceptableOrUnknown(data['perfil_id']!, _perfilIdMeta),
      );
    } else if (isInserting) {
      context.missing(_perfilIdMeta);
    }
    if (data.containsKey('minutos_por_dia')) {
      context.handle(
        _minutosPorDiaMeta,
        minutosPorDia.isAcceptableOrUnknown(
          data['minutos_por_dia']!,
          _minutosPorDiaMeta,
        ),
      );
    }
    if (data.containsKey('hora_inicio')) {
      context.handle(
        _horaInicioMeta,
        horaInicio.isAcceptableOrUnknown(data['hora_inicio']!, _horaInicioMeta),
      );
    }
    if (data.containsKey('hora_fim')) {
      context.handle(
        _horaFimMeta,
        horaFim.isAcceptableOrUnknown(data['hora_fim']!, _horaFimMeta),
      );
    }
    if (data.containsKey('dias_semana')) {
      context.handle(
        _diasSemanaMeta,
        diasSemana.isAcceptableOrUnknown(data['dias_semana']!, _diasSemanaMeta),
      );
    }
    if (data.containsKey('videos_por_sessao')) {
      context.handle(
        _videosPorSessaoMeta,
        videosPorSessao.isAcceptableOrUnknown(
          data['videos_por_sessao']!,
          _videosPorSessaoMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  RegraDeTempo map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return RegraDeTempo(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      atualizadoEm: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}atualizado_em'],
      ),
      deletadoEm: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}deletado_em'],
      ),
      perfilId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}perfil_id'],
      )!,
      minutosPorDia: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}minutos_por_dia'],
      ),
      horaInicio: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}hora_inicio'],
      ),
      horaFim: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}hora_fim'],
      ),
      diasSemana: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}dias_semana'],
      )!,
      videosPorSessao: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}videos_por_sessao'],
      ),
    );
  }

  @override
  $RegrasDeTempoTable createAlias(String alias) {
    return $RegrasDeTempoTable(attachedDatabase, alias);
  }
}

class RegraDeTempo extends DataClass implements Insertable<RegraDeTempo> {
  final String id;
  final DateTime? atualizadoEm;
  final DateTime? deletadoEm;
  final String perfilId;
  final int? minutosPorDia;
  final int? horaInicio;
  final int? horaFim;

  /// CSV "0,1,2,3,4,5,6", 0 = domingo. SQLite não tem tipo array.
  final String diasSemana;

  /// Quantos vídeos seguidos a fila toca antes de pedir uma pausa. `null` =
  /// a fila não para sozinha.
  ///
  /// Não é limite de tempo e não passa pela `PoliticaDeTempo`: não bloqueia
  /// nada, só encerra a sessão em curso e devolve a criança à home. Existe
  /// porque a fila roda em loop, e um perfil sem limite diário assistia
  /// para sempre sem nunca ver uma pausa.
  final int? videosPorSessao;
  const RegraDeTempo({
    required this.id,
    this.atualizadoEm,
    this.deletadoEm,
    required this.perfilId,
    this.minutosPorDia,
    this.horaInicio,
    this.horaFim,
    required this.diasSemana,
    this.videosPorSessao,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    if (!nullToAbsent || atualizadoEm != null) {
      map['atualizado_em'] = Variable<DateTime>(atualizadoEm);
    }
    if (!nullToAbsent || deletadoEm != null) {
      map['deletado_em'] = Variable<DateTime>(deletadoEm);
    }
    map['perfil_id'] = Variable<String>(perfilId);
    if (!nullToAbsent || minutosPorDia != null) {
      map['minutos_por_dia'] = Variable<int>(minutosPorDia);
    }
    if (!nullToAbsent || horaInicio != null) {
      map['hora_inicio'] = Variable<int>(horaInicio);
    }
    if (!nullToAbsent || horaFim != null) {
      map['hora_fim'] = Variable<int>(horaFim);
    }
    map['dias_semana'] = Variable<String>(diasSemana);
    if (!nullToAbsent || videosPorSessao != null) {
      map['videos_por_sessao'] = Variable<int>(videosPorSessao);
    }
    return map;
  }

  RegrasDeTempoCompanion toCompanion(bool nullToAbsent) {
    return RegrasDeTempoCompanion(
      id: Value(id),
      atualizadoEm: atualizadoEm == null && nullToAbsent
          ? const Value.absent()
          : Value(atualizadoEm),
      deletadoEm: deletadoEm == null && nullToAbsent
          ? const Value.absent()
          : Value(deletadoEm),
      perfilId: Value(perfilId),
      minutosPorDia: minutosPorDia == null && nullToAbsent
          ? const Value.absent()
          : Value(minutosPorDia),
      horaInicio: horaInicio == null && nullToAbsent
          ? const Value.absent()
          : Value(horaInicio),
      horaFim: horaFim == null && nullToAbsent
          ? const Value.absent()
          : Value(horaFim),
      diasSemana: Value(diasSemana),
      videosPorSessao: videosPorSessao == null && nullToAbsent
          ? const Value.absent()
          : Value(videosPorSessao),
    );
  }

  factory RegraDeTempo.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return RegraDeTempo(
      id: serializer.fromJson<String>(json['id']),
      atualizadoEm: serializer.fromJson<DateTime?>(json['atualizadoEm']),
      deletadoEm: serializer.fromJson<DateTime?>(json['deletadoEm']),
      perfilId: serializer.fromJson<String>(json['perfilId']),
      minutosPorDia: serializer.fromJson<int?>(json['minutosPorDia']),
      horaInicio: serializer.fromJson<int?>(json['horaInicio']),
      horaFim: serializer.fromJson<int?>(json['horaFim']),
      diasSemana: serializer.fromJson<String>(json['diasSemana']),
      videosPorSessao: serializer.fromJson<int?>(json['videosPorSessao']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'atualizadoEm': serializer.toJson<DateTime?>(atualizadoEm),
      'deletadoEm': serializer.toJson<DateTime?>(deletadoEm),
      'perfilId': serializer.toJson<String>(perfilId),
      'minutosPorDia': serializer.toJson<int?>(minutosPorDia),
      'horaInicio': serializer.toJson<int?>(horaInicio),
      'horaFim': serializer.toJson<int?>(horaFim),
      'diasSemana': serializer.toJson<String>(diasSemana),
      'videosPorSessao': serializer.toJson<int?>(videosPorSessao),
    };
  }

  RegraDeTempo copyWith({
    String? id,
    Value<DateTime?> atualizadoEm = const Value.absent(),
    Value<DateTime?> deletadoEm = const Value.absent(),
    String? perfilId,
    Value<int?> minutosPorDia = const Value.absent(),
    Value<int?> horaInicio = const Value.absent(),
    Value<int?> horaFim = const Value.absent(),
    String? diasSemana,
    Value<int?> videosPorSessao = const Value.absent(),
  }) => RegraDeTempo(
    id: id ?? this.id,
    atualizadoEm: atualizadoEm.present ? atualizadoEm.value : this.atualizadoEm,
    deletadoEm: deletadoEm.present ? deletadoEm.value : this.deletadoEm,
    perfilId: perfilId ?? this.perfilId,
    minutosPorDia: minutosPorDia.present
        ? minutosPorDia.value
        : this.minutosPorDia,
    horaInicio: horaInicio.present ? horaInicio.value : this.horaInicio,
    horaFim: horaFim.present ? horaFim.value : this.horaFim,
    diasSemana: diasSemana ?? this.diasSemana,
    videosPorSessao: videosPorSessao.present
        ? videosPorSessao.value
        : this.videosPorSessao,
  );
  RegraDeTempo copyWithCompanion(RegrasDeTempoCompanion data) {
    return RegraDeTempo(
      id: data.id.present ? data.id.value : this.id,
      atualizadoEm: data.atualizadoEm.present
          ? data.atualizadoEm.value
          : this.atualizadoEm,
      deletadoEm: data.deletadoEm.present
          ? data.deletadoEm.value
          : this.deletadoEm,
      perfilId: data.perfilId.present ? data.perfilId.value : this.perfilId,
      minutosPorDia: data.minutosPorDia.present
          ? data.minutosPorDia.value
          : this.minutosPorDia,
      horaInicio: data.horaInicio.present
          ? data.horaInicio.value
          : this.horaInicio,
      horaFim: data.horaFim.present ? data.horaFim.value : this.horaFim,
      diasSemana: data.diasSemana.present
          ? data.diasSemana.value
          : this.diasSemana,
      videosPorSessao: data.videosPorSessao.present
          ? data.videosPorSessao.value
          : this.videosPorSessao,
    );
  }

  @override
  String toString() {
    return (StringBuffer('RegraDeTempo(')
          ..write('id: $id, ')
          ..write('atualizadoEm: $atualizadoEm, ')
          ..write('deletadoEm: $deletadoEm, ')
          ..write('perfilId: $perfilId, ')
          ..write('minutosPorDia: $minutosPorDia, ')
          ..write('horaInicio: $horaInicio, ')
          ..write('horaFim: $horaFim, ')
          ..write('diasSemana: $diasSemana, ')
          ..write('videosPorSessao: $videosPorSessao')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    atualizadoEm,
    deletadoEm,
    perfilId,
    minutosPorDia,
    horaInicio,
    horaFim,
    diasSemana,
    videosPorSessao,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is RegraDeTempo &&
          other.id == this.id &&
          other.atualizadoEm == this.atualizadoEm &&
          other.deletadoEm == this.deletadoEm &&
          other.perfilId == this.perfilId &&
          other.minutosPorDia == this.minutosPorDia &&
          other.horaInicio == this.horaInicio &&
          other.horaFim == this.horaFim &&
          other.diasSemana == this.diasSemana &&
          other.videosPorSessao == this.videosPorSessao);
}

class RegrasDeTempoCompanion extends UpdateCompanion<RegraDeTempo> {
  final Value<String> id;
  final Value<DateTime?> atualizadoEm;
  final Value<DateTime?> deletadoEm;
  final Value<String> perfilId;
  final Value<int?> minutosPorDia;
  final Value<int?> horaInicio;
  final Value<int?> horaFim;
  final Value<String> diasSemana;
  final Value<int?> videosPorSessao;
  final Value<int> rowid;
  const RegrasDeTempoCompanion({
    this.id = const Value.absent(),
    this.atualizadoEm = const Value.absent(),
    this.deletadoEm = const Value.absent(),
    this.perfilId = const Value.absent(),
    this.minutosPorDia = const Value.absent(),
    this.horaInicio = const Value.absent(),
    this.horaFim = const Value.absent(),
    this.diasSemana = const Value.absent(),
    this.videosPorSessao = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  RegrasDeTempoCompanion.insert({
    required String id,
    this.atualizadoEm = const Value.absent(),
    this.deletadoEm = const Value.absent(),
    required String perfilId,
    this.minutosPorDia = const Value.absent(),
    this.horaInicio = const Value.absent(),
    this.horaFim = const Value.absent(),
    this.diasSemana = const Value.absent(),
    this.videosPorSessao = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       perfilId = Value(perfilId);
  static Insertable<RegraDeTempo> custom({
    Expression<String>? id,
    Expression<DateTime>? atualizadoEm,
    Expression<DateTime>? deletadoEm,
    Expression<String>? perfilId,
    Expression<int>? minutosPorDia,
    Expression<int>? horaInicio,
    Expression<int>? horaFim,
    Expression<String>? diasSemana,
    Expression<int>? videosPorSessao,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (atualizadoEm != null) 'atualizado_em': atualizadoEm,
      if (deletadoEm != null) 'deletado_em': deletadoEm,
      if (perfilId != null) 'perfil_id': perfilId,
      if (minutosPorDia != null) 'minutos_por_dia': minutosPorDia,
      if (horaInicio != null) 'hora_inicio': horaInicio,
      if (horaFim != null) 'hora_fim': horaFim,
      if (diasSemana != null) 'dias_semana': diasSemana,
      if (videosPorSessao != null) 'videos_por_sessao': videosPorSessao,
      if (rowid != null) 'rowid': rowid,
    });
  }

  RegrasDeTempoCompanion copyWith({
    Value<String>? id,
    Value<DateTime?>? atualizadoEm,
    Value<DateTime?>? deletadoEm,
    Value<String>? perfilId,
    Value<int?>? minutosPorDia,
    Value<int?>? horaInicio,
    Value<int?>? horaFim,
    Value<String>? diasSemana,
    Value<int?>? videosPorSessao,
    Value<int>? rowid,
  }) {
    return RegrasDeTempoCompanion(
      id: id ?? this.id,
      atualizadoEm: atualizadoEm ?? this.atualizadoEm,
      deletadoEm: deletadoEm ?? this.deletadoEm,
      perfilId: perfilId ?? this.perfilId,
      minutosPorDia: minutosPorDia ?? this.minutosPorDia,
      horaInicio: horaInicio ?? this.horaInicio,
      horaFim: horaFim ?? this.horaFim,
      diasSemana: diasSemana ?? this.diasSemana,
      videosPorSessao: videosPorSessao ?? this.videosPorSessao,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (atualizadoEm.present) {
      map['atualizado_em'] = Variable<DateTime>(atualizadoEm.value);
    }
    if (deletadoEm.present) {
      map['deletado_em'] = Variable<DateTime>(deletadoEm.value);
    }
    if (perfilId.present) {
      map['perfil_id'] = Variable<String>(perfilId.value);
    }
    if (minutosPorDia.present) {
      map['minutos_por_dia'] = Variable<int>(minutosPorDia.value);
    }
    if (horaInicio.present) {
      map['hora_inicio'] = Variable<int>(horaInicio.value);
    }
    if (horaFim.present) {
      map['hora_fim'] = Variable<int>(horaFim.value);
    }
    if (diasSemana.present) {
      map['dias_semana'] = Variable<String>(diasSemana.value);
    }
    if (videosPorSessao.present) {
      map['videos_por_sessao'] = Variable<int>(videosPorSessao.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RegrasDeTempoCompanion(')
          ..write('id: $id, ')
          ..write('atualizadoEm: $atualizadoEm, ')
          ..write('deletadoEm: $deletadoEm, ')
          ..write('perfilId: $perfilId, ')
          ..write('minutosPorDia: $minutosPorDia, ')
          ..write('horaInicio: $horaInicio, ')
          ..write('horaFim: $horaFim, ')
          ..write('diasSemana: $diasSemana, ')
          ..write('videosPorSessao: $videosPorSessao, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $EventosDeReproducaoTable extends EventosDeReproducao
    with TableInfo<$EventosDeReproducaoTable, EventoDeReproducao> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $EventosDeReproducaoTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _perfilIdMeta = const VerificationMeta(
    'perfilId',
  );
  @override
  late final GeneratedColumn<String> perfilId = GeneratedColumn<String>(
    'perfil_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES perfis_de_crianca (id)',
    ),
  );
  static const VerificationMeta _videoIdMeta = const VerificationMeta(
    'videoId',
  );
  @override
  late final GeneratedColumn<String> videoId = GeneratedColumn<String>(
    'video_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES videos (id)',
    ),
  );
  static const VerificationMeta _iniciadoEmMeta = const VerificationMeta(
    'iniciadoEm',
  );
  @override
  late final GeneratedColumn<DateTime> iniciadoEm = GeneratedColumn<DateTime>(
    'iniciado_em',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _segundosAssistidosMeta =
      const VerificationMeta('segundosAssistidos');
  @override
  late final GeneratedColumn<int> segundosAssistidos = GeneratedColumn<int>(
    'segundos_assistidos',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _posicaoSegMeta = const VerificationMeta(
    'posicaoSeg',
  );
  @override
  late final GeneratedColumn<int> posicaoSeg = GeneratedColumn<int>(
    'posicao_seg',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _concluidoMeta = const VerificationMeta(
    'concluido',
  );
  @override
  late final GeneratedColumn<bool> concluido = GeneratedColumn<bool>(
    'concluido',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("concluido" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    perfilId,
    videoId,
    iniciadoEm,
    segundosAssistidos,
    posicaoSeg,
    concluido,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'eventos_de_reproducao';
  @override
  VerificationContext validateIntegrity(
    Insertable<EventoDeReproducao> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('perfil_id')) {
      context.handle(
        _perfilIdMeta,
        perfilId.isAcceptableOrUnknown(data['perfil_id']!, _perfilIdMeta),
      );
    } else if (isInserting) {
      context.missing(_perfilIdMeta);
    }
    if (data.containsKey('video_id')) {
      context.handle(
        _videoIdMeta,
        videoId.isAcceptableOrUnknown(data['video_id']!, _videoIdMeta),
      );
    } else if (isInserting) {
      context.missing(_videoIdMeta);
    }
    if (data.containsKey('iniciado_em')) {
      context.handle(
        _iniciadoEmMeta,
        iniciadoEm.isAcceptableOrUnknown(data['iniciado_em']!, _iniciadoEmMeta),
      );
    } else if (isInserting) {
      context.missing(_iniciadoEmMeta);
    }
    if (data.containsKey('segundos_assistidos')) {
      context.handle(
        _segundosAssistidosMeta,
        segundosAssistidos.isAcceptableOrUnknown(
          data['segundos_assistidos']!,
          _segundosAssistidosMeta,
        ),
      );
    }
    if (data.containsKey('posicao_seg')) {
      context.handle(
        _posicaoSegMeta,
        posicaoSeg.isAcceptableOrUnknown(data['posicao_seg']!, _posicaoSegMeta),
      );
    }
    if (data.containsKey('concluido')) {
      context.handle(
        _concluidoMeta,
        concluido.isAcceptableOrUnknown(data['concluido']!, _concluidoMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  EventoDeReproducao map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return EventoDeReproducao(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      perfilId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}perfil_id'],
      )!,
      videoId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}video_id'],
      )!,
      iniciadoEm: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}iniciado_em'],
      )!,
      segundosAssistidos: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}segundos_assistidos'],
      )!,
      posicaoSeg: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}posicao_seg'],
      )!,
      concluido: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}concluido'],
      )!,
    );
  }

  @override
  $EventosDeReproducaoTable createAlias(String alias) {
    return $EventosDeReproducaoTable(attachedDatabase, alias);
  }
}

class EventoDeReproducao extends DataClass
    implements Insertable<EventoDeReproducao> {
  final String id;
  final String perfilId;
  final String videoId;
  final DateTime iniciadoEm;

  /// Tempo REALMENTE gasto, acumulado entre heartbeats. Alimenta o limite
  /// diário (§9).
  ///
  /// Precisa ser acumulado de tempo de parede, não lido de
  /// `getCurrentTime()`: arrastar a barra até o fim consumiria o dia inteiro
  /// de uma vez.
  final int segundosAssistidos;

  /// Onde o vídeo parou. Alimenta o "Continuar assistindo" (§11.2).
  ///
  /// Campo SEPARADO de [segundosAssistidos] de propósito. São grandezas
  /// diferentes: quando a criança volta o vídeo, o tempo gasto cresce e a
  /// posição diminui. Um campo só serviria a um dos dois e quebraria o outro.
  final int posicaoSeg;
  final bool concluido;
  const EventoDeReproducao({
    required this.id,
    required this.perfilId,
    required this.videoId,
    required this.iniciadoEm,
    required this.segundosAssistidos,
    required this.posicaoSeg,
    required this.concluido,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['perfil_id'] = Variable<String>(perfilId);
    map['video_id'] = Variable<String>(videoId);
    map['iniciado_em'] = Variable<DateTime>(iniciadoEm);
    map['segundos_assistidos'] = Variable<int>(segundosAssistidos);
    map['posicao_seg'] = Variable<int>(posicaoSeg);
    map['concluido'] = Variable<bool>(concluido);
    return map;
  }

  EventosDeReproducaoCompanion toCompanion(bool nullToAbsent) {
    return EventosDeReproducaoCompanion(
      id: Value(id),
      perfilId: Value(perfilId),
      videoId: Value(videoId),
      iniciadoEm: Value(iniciadoEm),
      segundosAssistidos: Value(segundosAssistidos),
      posicaoSeg: Value(posicaoSeg),
      concluido: Value(concluido),
    );
  }

  factory EventoDeReproducao.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return EventoDeReproducao(
      id: serializer.fromJson<String>(json['id']),
      perfilId: serializer.fromJson<String>(json['perfilId']),
      videoId: serializer.fromJson<String>(json['videoId']),
      iniciadoEm: serializer.fromJson<DateTime>(json['iniciadoEm']),
      segundosAssistidos: serializer.fromJson<int>(json['segundosAssistidos']),
      posicaoSeg: serializer.fromJson<int>(json['posicaoSeg']),
      concluido: serializer.fromJson<bool>(json['concluido']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'perfilId': serializer.toJson<String>(perfilId),
      'videoId': serializer.toJson<String>(videoId),
      'iniciadoEm': serializer.toJson<DateTime>(iniciadoEm),
      'segundosAssistidos': serializer.toJson<int>(segundosAssistidos),
      'posicaoSeg': serializer.toJson<int>(posicaoSeg),
      'concluido': serializer.toJson<bool>(concluido),
    };
  }

  EventoDeReproducao copyWith({
    String? id,
    String? perfilId,
    String? videoId,
    DateTime? iniciadoEm,
    int? segundosAssistidos,
    int? posicaoSeg,
    bool? concluido,
  }) => EventoDeReproducao(
    id: id ?? this.id,
    perfilId: perfilId ?? this.perfilId,
    videoId: videoId ?? this.videoId,
    iniciadoEm: iniciadoEm ?? this.iniciadoEm,
    segundosAssistidos: segundosAssistidos ?? this.segundosAssistidos,
    posicaoSeg: posicaoSeg ?? this.posicaoSeg,
    concluido: concluido ?? this.concluido,
  );
  EventoDeReproducao copyWithCompanion(EventosDeReproducaoCompanion data) {
    return EventoDeReproducao(
      id: data.id.present ? data.id.value : this.id,
      perfilId: data.perfilId.present ? data.perfilId.value : this.perfilId,
      videoId: data.videoId.present ? data.videoId.value : this.videoId,
      iniciadoEm: data.iniciadoEm.present
          ? data.iniciadoEm.value
          : this.iniciadoEm,
      segundosAssistidos: data.segundosAssistidos.present
          ? data.segundosAssistidos.value
          : this.segundosAssistidos,
      posicaoSeg: data.posicaoSeg.present
          ? data.posicaoSeg.value
          : this.posicaoSeg,
      concluido: data.concluido.present ? data.concluido.value : this.concluido,
    );
  }

  @override
  String toString() {
    return (StringBuffer('EventoDeReproducao(')
          ..write('id: $id, ')
          ..write('perfilId: $perfilId, ')
          ..write('videoId: $videoId, ')
          ..write('iniciadoEm: $iniciadoEm, ')
          ..write('segundosAssistidos: $segundosAssistidos, ')
          ..write('posicaoSeg: $posicaoSeg, ')
          ..write('concluido: $concluido')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    perfilId,
    videoId,
    iniciadoEm,
    segundosAssistidos,
    posicaoSeg,
    concluido,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is EventoDeReproducao &&
          other.id == this.id &&
          other.perfilId == this.perfilId &&
          other.videoId == this.videoId &&
          other.iniciadoEm == this.iniciadoEm &&
          other.segundosAssistidos == this.segundosAssistidos &&
          other.posicaoSeg == this.posicaoSeg &&
          other.concluido == this.concluido);
}

class EventosDeReproducaoCompanion extends UpdateCompanion<EventoDeReproducao> {
  final Value<String> id;
  final Value<String> perfilId;
  final Value<String> videoId;
  final Value<DateTime> iniciadoEm;
  final Value<int> segundosAssistidos;
  final Value<int> posicaoSeg;
  final Value<bool> concluido;
  final Value<int> rowid;
  const EventosDeReproducaoCompanion({
    this.id = const Value.absent(),
    this.perfilId = const Value.absent(),
    this.videoId = const Value.absent(),
    this.iniciadoEm = const Value.absent(),
    this.segundosAssistidos = const Value.absent(),
    this.posicaoSeg = const Value.absent(),
    this.concluido = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  EventosDeReproducaoCompanion.insert({
    required String id,
    required String perfilId,
    required String videoId,
    required DateTime iniciadoEm,
    this.segundosAssistidos = const Value.absent(),
    this.posicaoSeg = const Value.absent(),
    this.concluido = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       perfilId = Value(perfilId),
       videoId = Value(videoId),
       iniciadoEm = Value(iniciadoEm);
  static Insertable<EventoDeReproducao> custom({
    Expression<String>? id,
    Expression<String>? perfilId,
    Expression<String>? videoId,
    Expression<DateTime>? iniciadoEm,
    Expression<int>? segundosAssistidos,
    Expression<int>? posicaoSeg,
    Expression<bool>? concluido,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (perfilId != null) 'perfil_id': perfilId,
      if (videoId != null) 'video_id': videoId,
      if (iniciadoEm != null) 'iniciado_em': iniciadoEm,
      if (segundosAssistidos != null) 'segundos_assistidos': segundosAssistidos,
      if (posicaoSeg != null) 'posicao_seg': posicaoSeg,
      if (concluido != null) 'concluido': concluido,
      if (rowid != null) 'rowid': rowid,
    });
  }

  EventosDeReproducaoCompanion copyWith({
    Value<String>? id,
    Value<String>? perfilId,
    Value<String>? videoId,
    Value<DateTime>? iniciadoEm,
    Value<int>? segundosAssistidos,
    Value<int>? posicaoSeg,
    Value<bool>? concluido,
    Value<int>? rowid,
  }) {
    return EventosDeReproducaoCompanion(
      id: id ?? this.id,
      perfilId: perfilId ?? this.perfilId,
      videoId: videoId ?? this.videoId,
      iniciadoEm: iniciadoEm ?? this.iniciadoEm,
      segundosAssistidos: segundosAssistidos ?? this.segundosAssistidos,
      posicaoSeg: posicaoSeg ?? this.posicaoSeg,
      concluido: concluido ?? this.concluido,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (perfilId.present) {
      map['perfil_id'] = Variable<String>(perfilId.value);
    }
    if (videoId.present) {
      map['video_id'] = Variable<String>(videoId.value);
    }
    if (iniciadoEm.present) {
      map['iniciado_em'] = Variable<DateTime>(iniciadoEm.value);
    }
    if (segundosAssistidos.present) {
      map['segundos_assistidos'] = Variable<int>(segundosAssistidos.value);
    }
    if (posicaoSeg.present) {
      map['posicao_seg'] = Variable<int>(posicaoSeg.value);
    }
    if (concluido.present) {
      map['concluido'] = Variable<bool>(concluido.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('EventosDeReproducaoCompanion(')
          ..write('id: $id, ')
          ..write('perfilId: $perfilId, ')
          ..write('videoId: $videoId, ')
          ..write('iniciadoEm: $iniciadoEm, ')
          ..write('segundosAssistidos: $segundosAssistidos, ')
          ..write('posicaoSeg: $posicaoSeg, ')
          ..write('concluido: $concluido, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ExtrasDeTempoTable extends ExtrasDeTempo
    with TableInfo<$ExtrasDeTempoTable, ExtraDeTempo> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ExtrasDeTempoTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _perfilIdMeta = const VerificationMeta(
    'perfilId',
  );
  @override
  late final GeneratedColumn<String> perfilId = GeneratedColumn<String>(
    'perfil_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES perfis_de_crianca (id)',
    ),
  );
  static const VerificationMeta _diaMeta = const VerificationMeta('dia');
  @override
  late final GeneratedColumn<DateTime> dia = GeneratedColumn<DateTime>(
    'dia',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _minutosMeta = const VerificationMeta(
    'minutos',
  );
  @override
  late final GeneratedColumn<int> minutos = GeneratedColumn<int>(
    'minutos',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _concedidoEmMeta = const VerificationMeta(
    'concedidoEm',
  );
  @override
  late final GeneratedColumn<DateTime> concedidoEm = GeneratedColumn<DateTime>(
    'concedido_em',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    perfilId,
    dia,
    minutos,
    concedidoEm,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'extras_de_tempo';
  @override
  VerificationContext validateIntegrity(
    Insertable<ExtraDeTempo> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('perfil_id')) {
      context.handle(
        _perfilIdMeta,
        perfilId.isAcceptableOrUnknown(data['perfil_id']!, _perfilIdMeta),
      );
    } else if (isInserting) {
      context.missing(_perfilIdMeta);
    }
    if (data.containsKey('dia')) {
      context.handle(
        _diaMeta,
        dia.isAcceptableOrUnknown(data['dia']!, _diaMeta),
      );
    } else if (isInserting) {
      context.missing(_diaMeta);
    }
    if (data.containsKey('minutos')) {
      context.handle(
        _minutosMeta,
        minutos.isAcceptableOrUnknown(data['minutos']!, _minutosMeta),
      );
    } else if (isInserting) {
      context.missing(_minutosMeta);
    }
    if (data.containsKey('concedido_em')) {
      context.handle(
        _concedidoEmMeta,
        concedidoEm.isAcceptableOrUnknown(
          data['concedido_em']!,
          _concedidoEmMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_concedidoEmMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ExtraDeTempo map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ExtraDeTempo(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      perfilId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}perfil_id'],
      )!,
      dia: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}dia'],
      )!,
      minutos: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}minutos'],
      )!,
      concedidoEm: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}concedido_em'],
      )!,
    );
  }

  @override
  $ExtrasDeTempoTable createAlias(String alias) {
    return $ExtrasDeTempoTable(attachedDatabase, alias);
  }
}

class ExtraDeTempo extends DataClass implements Insertable<ExtraDeTempo> {
  final String id;
  final String perfilId;

  /// Meia-noite local do dia a que o crédito pertence.
  ///
  /// Guardado já truncado, e não derivado de [concedidoEm] na consulta:
  /// é o mesmo recorte que a soma do consumo diário usa, e os dois PRECISAM
  /// concordar sobre onde um dia termina.
  final DateTime dia;
  final int minutos;
  final DateTime concedidoEm;
  const ExtraDeTempo({
    required this.id,
    required this.perfilId,
    required this.dia,
    required this.minutos,
    required this.concedidoEm,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['perfil_id'] = Variable<String>(perfilId);
    map['dia'] = Variable<DateTime>(dia);
    map['minutos'] = Variable<int>(minutos);
    map['concedido_em'] = Variable<DateTime>(concedidoEm);
    return map;
  }

  ExtrasDeTempoCompanion toCompanion(bool nullToAbsent) {
    return ExtrasDeTempoCompanion(
      id: Value(id),
      perfilId: Value(perfilId),
      dia: Value(dia),
      minutos: Value(minutos),
      concedidoEm: Value(concedidoEm),
    );
  }

  factory ExtraDeTempo.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ExtraDeTempo(
      id: serializer.fromJson<String>(json['id']),
      perfilId: serializer.fromJson<String>(json['perfilId']),
      dia: serializer.fromJson<DateTime>(json['dia']),
      minutos: serializer.fromJson<int>(json['minutos']),
      concedidoEm: serializer.fromJson<DateTime>(json['concedidoEm']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'perfilId': serializer.toJson<String>(perfilId),
      'dia': serializer.toJson<DateTime>(dia),
      'minutos': serializer.toJson<int>(minutos),
      'concedidoEm': serializer.toJson<DateTime>(concedidoEm),
    };
  }

  ExtraDeTempo copyWith({
    String? id,
    String? perfilId,
    DateTime? dia,
    int? minutos,
    DateTime? concedidoEm,
  }) => ExtraDeTempo(
    id: id ?? this.id,
    perfilId: perfilId ?? this.perfilId,
    dia: dia ?? this.dia,
    minutos: minutos ?? this.minutos,
    concedidoEm: concedidoEm ?? this.concedidoEm,
  );
  ExtraDeTempo copyWithCompanion(ExtrasDeTempoCompanion data) {
    return ExtraDeTempo(
      id: data.id.present ? data.id.value : this.id,
      perfilId: data.perfilId.present ? data.perfilId.value : this.perfilId,
      dia: data.dia.present ? data.dia.value : this.dia,
      minutos: data.minutos.present ? data.minutos.value : this.minutos,
      concedidoEm: data.concedidoEm.present
          ? data.concedidoEm.value
          : this.concedidoEm,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ExtraDeTempo(')
          ..write('id: $id, ')
          ..write('perfilId: $perfilId, ')
          ..write('dia: $dia, ')
          ..write('minutos: $minutos, ')
          ..write('concedidoEm: $concedidoEm')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, perfilId, dia, minutos, concedidoEm);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ExtraDeTempo &&
          other.id == this.id &&
          other.perfilId == this.perfilId &&
          other.dia == this.dia &&
          other.minutos == this.minutos &&
          other.concedidoEm == this.concedidoEm);
}

class ExtrasDeTempoCompanion extends UpdateCompanion<ExtraDeTempo> {
  final Value<String> id;
  final Value<String> perfilId;
  final Value<DateTime> dia;
  final Value<int> minutos;
  final Value<DateTime> concedidoEm;
  final Value<int> rowid;
  const ExtrasDeTempoCompanion({
    this.id = const Value.absent(),
    this.perfilId = const Value.absent(),
    this.dia = const Value.absent(),
    this.minutos = const Value.absent(),
    this.concedidoEm = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ExtrasDeTempoCompanion.insert({
    required String id,
    required String perfilId,
    required DateTime dia,
    required int minutos,
    required DateTime concedidoEm,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       perfilId = Value(perfilId),
       dia = Value(dia),
       minutos = Value(minutos),
       concedidoEm = Value(concedidoEm);
  static Insertable<ExtraDeTempo> custom({
    Expression<String>? id,
    Expression<String>? perfilId,
    Expression<DateTime>? dia,
    Expression<int>? minutos,
    Expression<DateTime>? concedidoEm,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (perfilId != null) 'perfil_id': perfilId,
      if (dia != null) 'dia': dia,
      if (minutos != null) 'minutos': minutos,
      if (concedidoEm != null) 'concedido_em': concedidoEm,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ExtrasDeTempoCompanion copyWith({
    Value<String>? id,
    Value<String>? perfilId,
    Value<DateTime>? dia,
    Value<int>? minutos,
    Value<DateTime>? concedidoEm,
    Value<int>? rowid,
  }) {
    return ExtrasDeTempoCompanion(
      id: id ?? this.id,
      perfilId: perfilId ?? this.perfilId,
      dia: dia ?? this.dia,
      minutos: minutos ?? this.minutos,
      concedidoEm: concedidoEm ?? this.concedidoEm,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (perfilId.present) {
      map['perfil_id'] = Variable<String>(perfilId.value);
    }
    if (dia.present) {
      map['dia'] = Variable<DateTime>(dia.value);
    }
    if (minutos.present) {
      map['minutos'] = Variable<int>(minutos.value);
    }
    if (concedidoEm.present) {
      map['concedido_em'] = Variable<DateTime>(concedidoEm.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ExtrasDeTempoCompanion(')
          ..write('id: $id, ')
          ..write('perfilId: $perfilId, ')
          ..write('dia: $dia, ')
          ..write('minutos: $minutos, ')
          ..write('concedidoEm: $concedidoEm, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $UsosDeAppsTable extends UsosDeApps
    with TableInfo<$UsosDeAppsTable, UsoDeApp> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $UsosDeAppsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _perfilIdMeta = const VerificationMeta(
    'perfilId',
  );
  @override
  late final GeneratedColumn<String> perfilId = GeneratedColumn<String>(
    'perfil_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES perfis_de_crianca (id)',
    ),
  );
  static const VerificationMeta _pacoteMeta = const VerificationMeta('pacote');
  @override
  late final GeneratedColumn<String> pacote = GeneratedColumn<String>(
    'pacote',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _iniciadoEmMeta = const VerificationMeta(
    'iniciadoEm',
  );
  @override
  late final GeneratedColumn<DateTime> iniciadoEm = GeneratedColumn<DateTime>(
    'iniciado_em',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _segundosMeta = const VerificationMeta(
    'segundos',
  );
  @override
  late final GeneratedColumn<int> segundos = GeneratedColumn<int>(
    'segundos',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    perfilId,
    pacote,
    iniciadoEm,
    segundos,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'usos_de_apps';
  @override
  VerificationContext validateIntegrity(
    Insertable<UsoDeApp> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('perfil_id')) {
      context.handle(
        _perfilIdMeta,
        perfilId.isAcceptableOrUnknown(data['perfil_id']!, _perfilIdMeta),
      );
    } else if (isInserting) {
      context.missing(_perfilIdMeta);
    }
    if (data.containsKey('pacote')) {
      context.handle(
        _pacoteMeta,
        pacote.isAcceptableOrUnknown(data['pacote']!, _pacoteMeta),
      );
    }
    if (data.containsKey('iniciado_em')) {
      context.handle(
        _iniciadoEmMeta,
        iniciadoEm.isAcceptableOrUnknown(data['iniciado_em']!, _iniciadoEmMeta),
      );
    } else if (isInserting) {
      context.missing(_iniciadoEmMeta);
    }
    if (data.containsKey('segundos')) {
      context.handle(
        _segundosMeta,
        segundos.isAcceptableOrUnknown(data['segundos']!, _segundosMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  UsoDeApp map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return UsoDeApp(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      perfilId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}perfil_id'],
      )!,
      pacote: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}pacote'],
      ),
      iniciadoEm: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}iniciado_em'],
      )!,
      segundos: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}segundos'],
      )!,
    );
  }

  @override
  $UsosDeAppsTable createAlias(String alias) {
    return $UsosDeAppsTable(attachedDatabase, alias);
  }
}

class UsoDeApp extends DataClass implements Insertable<UsoDeApp> {
  final String id;
  final String perfilId;

  /// O app que o Burrow abriu. Nulo quando a criança saiu por outro caminho
  /// (os apps recentes, a cortina de notificações) e o Burrow não sabe para
  /// onde.
  final String? pacote;
  final DateTime iniciadoEm;

  /// Tempo com a tela ligada e desbloqueada, acumulado como o
  /// `segundosAssistidos` dos vídeos: incrementado em SQL a cada batida.
  final int segundos;
  const UsoDeApp({
    required this.id,
    required this.perfilId,
    this.pacote,
    required this.iniciadoEm,
    required this.segundos,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['perfil_id'] = Variable<String>(perfilId);
    if (!nullToAbsent || pacote != null) {
      map['pacote'] = Variable<String>(pacote);
    }
    map['iniciado_em'] = Variable<DateTime>(iniciadoEm);
    map['segundos'] = Variable<int>(segundos);
    return map;
  }

  UsosDeAppsCompanion toCompanion(bool nullToAbsent) {
    return UsosDeAppsCompanion(
      id: Value(id),
      perfilId: Value(perfilId),
      pacote: pacote == null && nullToAbsent
          ? const Value.absent()
          : Value(pacote),
      iniciadoEm: Value(iniciadoEm),
      segundos: Value(segundos),
    );
  }

  factory UsoDeApp.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return UsoDeApp(
      id: serializer.fromJson<String>(json['id']),
      perfilId: serializer.fromJson<String>(json['perfilId']),
      pacote: serializer.fromJson<String?>(json['pacote']),
      iniciadoEm: serializer.fromJson<DateTime>(json['iniciadoEm']),
      segundos: serializer.fromJson<int>(json['segundos']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'perfilId': serializer.toJson<String>(perfilId),
      'pacote': serializer.toJson<String?>(pacote),
      'iniciadoEm': serializer.toJson<DateTime>(iniciadoEm),
      'segundos': serializer.toJson<int>(segundos),
    };
  }

  UsoDeApp copyWith({
    String? id,
    String? perfilId,
    Value<String?> pacote = const Value.absent(),
    DateTime? iniciadoEm,
    int? segundos,
  }) => UsoDeApp(
    id: id ?? this.id,
    perfilId: perfilId ?? this.perfilId,
    pacote: pacote.present ? pacote.value : this.pacote,
    iniciadoEm: iniciadoEm ?? this.iniciadoEm,
    segundos: segundos ?? this.segundos,
  );
  UsoDeApp copyWithCompanion(UsosDeAppsCompanion data) {
    return UsoDeApp(
      id: data.id.present ? data.id.value : this.id,
      perfilId: data.perfilId.present ? data.perfilId.value : this.perfilId,
      pacote: data.pacote.present ? data.pacote.value : this.pacote,
      iniciadoEm: data.iniciadoEm.present
          ? data.iniciadoEm.value
          : this.iniciadoEm,
      segundos: data.segundos.present ? data.segundos.value : this.segundos,
    );
  }

  @override
  String toString() {
    return (StringBuffer('UsoDeApp(')
          ..write('id: $id, ')
          ..write('perfilId: $perfilId, ')
          ..write('pacote: $pacote, ')
          ..write('iniciadoEm: $iniciadoEm, ')
          ..write('segundos: $segundos')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, perfilId, pacote, iniciadoEm, segundos);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is UsoDeApp &&
          other.id == this.id &&
          other.perfilId == this.perfilId &&
          other.pacote == this.pacote &&
          other.iniciadoEm == this.iniciadoEm &&
          other.segundos == this.segundos);
}

class UsosDeAppsCompanion extends UpdateCompanion<UsoDeApp> {
  final Value<String> id;
  final Value<String> perfilId;
  final Value<String?> pacote;
  final Value<DateTime> iniciadoEm;
  final Value<int> segundos;
  final Value<int> rowid;
  const UsosDeAppsCompanion({
    this.id = const Value.absent(),
    this.perfilId = const Value.absent(),
    this.pacote = const Value.absent(),
    this.iniciadoEm = const Value.absent(),
    this.segundos = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  UsosDeAppsCompanion.insert({
    required String id,
    required String perfilId,
    this.pacote = const Value.absent(),
    required DateTime iniciadoEm,
    this.segundos = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       perfilId = Value(perfilId),
       iniciadoEm = Value(iniciadoEm);
  static Insertable<UsoDeApp> custom({
    Expression<String>? id,
    Expression<String>? perfilId,
    Expression<String>? pacote,
    Expression<DateTime>? iniciadoEm,
    Expression<int>? segundos,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (perfilId != null) 'perfil_id': perfilId,
      if (pacote != null) 'pacote': pacote,
      if (iniciadoEm != null) 'iniciado_em': iniciadoEm,
      if (segundos != null) 'segundos': segundos,
      if (rowid != null) 'rowid': rowid,
    });
  }

  UsosDeAppsCompanion copyWith({
    Value<String>? id,
    Value<String>? perfilId,
    Value<String?>? pacote,
    Value<DateTime>? iniciadoEm,
    Value<int>? segundos,
    Value<int>? rowid,
  }) {
    return UsosDeAppsCompanion(
      id: id ?? this.id,
      perfilId: perfilId ?? this.perfilId,
      pacote: pacote ?? this.pacote,
      iniciadoEm: iniciadoEm ?? this.iniciadoEm,
      segundos: segundos ?? this.segundos,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (perfilId.present) {
      map['perfil_id'] = Variable<String>(perfilId.value);
    }
    if (pacote.present) {
      map['pacote'] = Variable<String>(pacote.value);
    }
    if (iniciadoEm.present) {
      map['iniciado_em'] = Variable<DateTime>(iniciadoEm.value);
    }
    if (segundos.present) {
      map['segundos'] = Variable<int>(segundos.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('UsosDeAppsCompanion(')
          ..write('id: $id, ')
          ..write('perfilId: $perfilId, ')
          ..write('pacote: $pacote, ')
          ..write('iniciadoEm: $iniciadoEm, ')
          ..write('segundos: $segundos, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $RegistrosDeSyncTable extends RegistrosDeSync
    with TableInfo<$RegistrosDeSyncTable, RegistroDeSync> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RegistrosDeSyncTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _fonteIdMeta = const VerificationMeta(
    'fonteId',
  );
  @override
  late final GeneratedColumn<String> fonteId = GeneratedColumn<String>(
    'fonte_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES fontes (id)',
    ),
  );
  static const VerificationMeta _iniciadoEmMeta = const VerificationMeta(
    'iniciadoEm',
  );
  @override
  late final GeneratedColumn<DateTime> iniciadoEm = GeneratedColumn<DateTime>(
    'iniciado_em',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _terminadoEmMeta = const VerificationMeta(
    'terminadoEm',
  );
  @override
  late final GeneratedColumn<DateTime> terminadoEm = GeneratedColumn<DateTime>(
    'terminado_em',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _novosMeta = const VerificationMeta('novos');
  @override
  late final GeneratedColumn<int> novos = GeneratedColumn<int>(
    'novos',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _recusadosMeta = const VerificationMeta(
    'recusados',
  );
  @override
  late final GeneratedColumn<int> recusados = GeneratedColumn<int>(
    'recusados',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _erroMeta = const VerificationMeta('erro');
  @override
  late final GeneratedColumn<String> erro = GeneratedColumn<String>(
    'erro',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    fonteId,
    iniciadoEm,
    terminadoEm,
    novos,
    recusados,
    erro,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'registros_de_sync';
  @override
  VerificationContext validateIntegrity(
    Insertable<RegistroDeSync> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('fonte_id')) {
      context.handle(
        _fonteIdMeta,
        fonteId.isAcceptableOrUnknown(data['fonte_id']!, _fonteIdMeta),
      );
    } else if (isInserting) {
      context.missing(_fonteIdMeta);
    }
    if (data.containsKey('iniciado_em')) {
      context.handle(
        _iniciadoEmMeta,
        iniciadoEm.isAcceptableOrUnknown(data['iniciado_em']!, _iniciadoEmMeta),
      );
    } else if (isInserting) {
      context.missing(_iniciadoEmMeta);
    }
    if (data.containsKey('terminado_em')) {
      context.handle(
        _terminadoEmMeta,
        terminadoEm.isAcceptableOrUnknown(
          data['terminado_em']!,
          _terminadoEmMeta,
        ),
      );
    }
    if (data.containsKey('novos')) {
      context.handle(
        _novosMeta,
        novos.isAcceptableOrUnknown(data['novos']!, _novosMeta),
      );
    }
    if (data.containsKey('recusados')) {
      context.handle(
        _recusadosMeta,
        recusados.isAcceptableOrUnknown(data['recusados']!, _recusadosMeta),
      );
    }
    if (data.containsKey('erro')) {
      context.handle(
        _erroMeta,
        erro.isAcceptableOrUnknown(data['erro']!, _erroMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  RegistroDeSync map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return RegistroDeSync(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      fonteId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}fonte_id'],
      )!,
      iniciadoEm: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}iniciado_em'],
      )!,
      terminadoEm: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}terminado_em'],
      ),
      novos: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}novos'],
      )!,
      recusados: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}recusados'],
      )!,
      erro: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}erro'],
      ),
    );
  }

  @override
  $RegistrosDeSyncTable createAlias(String alias) {
    return $RegistrosDeSyncTable(attachedDatabase, alias);
  }
}

class RegistroDeSync extends DataClass implements Insertable<RegistroDeSync> {
  final String id;
  final String fonteId;
  final DateTime iniciadoEm;
  final DateTime? terminadoEm;
  final int novos;
  final int recusados;
  final String? erro;
  const RegistroDeSync({
    required this.id,
    required this.fonteId,
    required this.iniciadoEm,
    this.terminadoEm,
    required this.novos,
    required this.recusados,
    this.erro,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['fonte_id'] = Variable<String>(fonteId);
    map['iniciado_em'] = Variable<DateTime>(iniciadoEm);
    if (!nullToAbsent || terminadoEm != null) {
      map['terminado_em'] = Variable<DateTime>(terminadoEm);
    }
    map['novos'] = Variable<int>(novos);
    map['recusados'] = Variable<int>(recusados);
    if (!nullToAbsent || erro != null) {
      map['erro'] = Variable<String>(erro);
    }
    return map;
  }

  RegistrosDeSyncCompanion toCompanion(bool nullToAbsent) {
    return RegistrosDeSyncCompanion(
      id: Value(id),
      fonteId: Value(fonteId),
      iniciadoEm: Value(iniciadoEm),
      terminadoEm: terminadoEm == null && nullToAbsent
          ? const Value.absent()
          : Value(terminadoEm),
      novos: Value(novos),
      recusados: Value(recusados),
      erro: erro == null && nullToAbsent ? const Value.absent() : Value(erro),
    );
  }

  factory RegistroDeSync.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return RegistroDeSync(
      id: serializer.fromJson<String>(json['id']),
      fonteId: serializer.fromJson<String>(json['fonteId']),
      iniciadoEm: serializer.fromJson<DateTime>(json['iniciadoEm']),
      terminadoEm: serializer.fromJson<DateTime?>(json['terminadoEm']),
      novos: serializer.fromJson<int>(json['novos']),
      recusados: serializer.fromJson<int>(json['recusados']),
      erro: serializer.fromJson<String?>(json['erro']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'fonteId': serializer.toJson<String>(fonteId),
      'iniciadoEm': serializer.toJson<DateTime>(iniciadoEm),
      'terminadoEm': serializer.toJson<DateTime?>(terminadoEm),
      'novos': serializer.toJson<int>(novos),
      'recusados': serializer.toJson<int>(recusados),
      'erro': serializer.toJson<String?>(erro),
    };
  }

  RegistroDeSync copyWith({
    String? id,
    String? fonteId,
    DateTime? iniciadoEm,
    Value<DateTime?> terminadoEm = const Value.absent(),
    int? novos,
    int? recusados,
    Value<String?> erro = const Value.absent(),
  }) => RegistroDeSync(
    id: id ?? this.id,
    fonteId: fonteId ?? this.fonteId,
    iniciadoEm: iniciadoEm ?? this.iniciadoEm,
    terminadoEm: terminadoEm.present ? terminadoEm.value : this.terminadoEm,
    novos: novos ?? this.novos,
    recusados: recusados ?? this.recusados,
    erro: erro.present ? erro.value : this.erro,
  );
  RegistroDeSync copyWithCompanion(RegistrosDeSyncCompanion data) {
    return RegistroDeSync(
      id: data.id.present ? data.id.value : this.id,
      fonteId: data.fonteId.present ? data.fonteId.value : this.fonteId,
      iniciadoEm: data.iniciadoEm.present
          ? data.iniciadoEm.value
          : this.iniciadoEm,
      terminadoEm: data.terminadoEm.present
          ? data.terminadoEm.value
          : this.terminadoEm,
      novos: data.novos.present ? data.novos.value : this.novos,
      recusados: data.recusados.present ? data.recusados.value : this.recusados,
      erro: data.erro.present ? data.erro.value : this.erro,
    );
  }

  @override
  String toString() {
    return (StringBuffer('RegistroDeSync(')
          ..write('id: $id, ')
          ..write('fonteId: $fonteId, ')
          ..write('iniciadoEm: $iniciadoEm, ')
          ..write('terminadoEm: $terminadoEm, ')
          ..write('novos: $novos, ')
          ..write('recusados: $recusados, ')
          ..write('erro: $erro')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, fonteId, iniciadoEm, terminadoEm, novos, recusados, erro);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is RegistroDeSync &&
          other.id == this.id &&
          other.fonteId == this.fonteId &&
          other.iniciadoEm == this.iniciadoEm &&
          other.terminadoEm == this.terminadoEm &&
          other.novos == this.novos &&
          other.recusados == this.recusados &&
          other.erro == this.erro);
}

class RegistrosDeSyncCompanion extends UpdateCompanion<RegistroDeSync> {
  final Value<String> id;
  final Value<String> fonteId;
  final Value<DateTime> iniciadoEm;
  final Value<DateTime?> terminadoEm;
  final Value<int> novos;
  final Value<int> recusados;
  final Value<String?> erro;
  final Value<int> rowid;
  const RegistrosDeSyncCompanion({
    this.id = const Value.absent(),
    this.fonteId = const Value.absent(),
    this.iniciadoEm = const Value.absent(),
    this.terminadoEm = const Value.absent(),
    this.novos = const Value.absent(),
    this.recusados = const Value.absent(),
    this.erro = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  RegistrosDeSyncCompanion.insert({
    required String id,
    required String fonteId,
    required DateTime iniciadoEm,
    this.terminadoEm = const Value.absent(),
    this.novos = const Value.absent(),
    this.recusados = const Value.absent(),
    this.erro = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       fonteId = Value(fonteId),
       iniciadoEm = Value(iniciadoEm);
  static Insertable<RegistroDeSync> custom({
    Expression<String>? id,
    Expression<String>? fonteId,
    Expression<DateTime>? iniciadoEm,
    Expression<DateTime>? terminadoEm,
    Expression<int>? novos,
    Expression<int>? recusados,
    Expression<String>? erro,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (fonteId != null) 'fonte_id': fonteId,
      if (iniciadoEm != null) 'iniciado_em': iniciadoEm,
      if (terminadoEm != null) 'terminado_em': terminadoEm,
      if (novos != null) 'novos': novos,
      if (recusados != null) 'recusados': recusados,
      if (erro != null) 'erro': erro,
      if (rowid != null) 'rowid': rowid,
    });
  }

  RegistrosDeSyncCompanion copyWith({
    Value<String>? id,
    Value<String>? fonteId,
    Value<DateTime>? iniciadoEm,
    Value<DateTime?>? terminadoEm,
    Value<int>? novos,
    Value<int>? recusados,
    Value<String?>? erro,
    Value<int>? rowid,
  }) {
    return RegistrosDeSyncCompanion(
      id: id ?? this.id,
      fonteId: fonteId ?? this.fonteId,
      iniciadoEm: iniciadoEm ?? this.iniciadoEm,
      terminadoEm: terminadoEm ?? this.terminadoEm,
      novos: novos ?? this.novos,
      recusados: recusados ?? this.recusados,
      erro: erro ?? this.erro,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (fonteId.present) {
      map['fonte_id'] = Variable<String>(fonteId.value);
    }
    if (iniciadoEm.present) {
      map['iniciado_em'] = Variable<DateTime>(iniciadoEm.value);
    }
    if (terminadoEm.present) {
      map['terminado_em'] = Variable<DateTime>(terminadoEm.value);
    }
    if (novos.present) {
      map['novos'] = Variable<int>(novos.value);
    }
    if (recusados.present) {
      map['recusados'] = Variable<int>(recusados.value);
    }
    if (erro.present) {
      map['erro'] = Variable<String>(erro.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RegistrosDeSyncCompanion(')
          ..write('id: $id, ')
          ..write('fonteId: $fonteId, ')
          ..write('iniciadoEm: $iniciadoEm, ')
          ..write('terminadoEm: $terminadoEm, ')
          ..write('novos: $novos, ')
          ..write('recusados: $recusados, ')
          ..write('erro: $erro, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ConfiguracaoLocalTable extends ConfiguracaoLocal
    with TableInfo<$ConfiguracaoLocalTable, ConfiguracaoLocalData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ConfiguracaoLocalTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _pinHashMeta = const VerificationMeta(
    'pinHash',
  );
  @override
  late final GeneratedColumn<String> pinHash = GeneratedColumn<String>(
    'pin_hash',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _pinSaltMeta = const VerificationMeta(
    'pinSalt',
  );
  @override
  late final GeneratedColumn<String> pinSalt = GeneratedColumn<String>(
    'pin_salt',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _criadoEmMeta = const VerificationMeta(
    'criadoEm',
  );
  @override
  late final GeneratedColumn<DateTime> criadoEm = GeneratedColumn<DateTime>(
    'criado_em',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, pinHash, pinSalt, criadoEm];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'configuracao_local';
  @override
  VerificationContext validateIntegrity(
    Insertable<ConfiguracaoLocalData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('pin_hash')) {
      context.handle(
        _pinHashMeta,
        pinHash.isAcceptableOrUnknown(data['pin_hash']!, _pinHashMeta),
      );
    } else if (isInserting) {
      context.missing(_pinHashMeta);
    }
    if (data.containsKey('pin_salt')) {
      context.handle(
        _pinSaltMeta,
        pinSalt.isAcceptableOrUnknown(data['pin_salt']!, _pinSaltMeta),
      );
    } else if (isInserting) {
      context.missing(_pinSaltMeta);
    }
    if (data.containsKey('criado_em')) {
      context.handle(
        _criadoEmMeta,
        criadoEm.isAcceptableOrUnknown(data['criado_em']!, _criadoEmMeta),
      );
    } else if (isInserting) {
      context.missing(_criadoEmMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ConfiguracaoLocalData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ConfiguracaoLocalData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      pinHash: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}pin_hash'],
      )!,
      pinSalt: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}pin_salt'],
      )!,
      criadoEm: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}criado_em'],
      )!,
    );
  }

  @override
  $ConfiguracaoLocalTable createAlias(String alias) {
    return $ConfiguracaoLocalTable(attachedDatabase, alias);
  }
}

class ConfiguracaoLocalData extends DataClass
    implements Insertable<ConfiguracaoLocalData> {
  final String id;
  final String pinHash;
  final String pinSalt;
  final DateTime criadoEm;
  const ConfiguracaoLocalData({
    required this.id,
    required this.pinHash,
    required this.pinSalt,
    required this.criadoEm,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['pin_hash'] = Variable<String>(pinHash);
    map['pin_salt'] = Variable<String>(pinSalt);
    map['criado_em'] = Variable<DateTime>(criadoEm);
    return map;
  }

  ConfiguracaoLocalCompanion toCompanion(bool nullToAbsent) {
    return ConfiguracaoLocalCompanion(
      id: Value(id),
      pinHash: Value(pinHash),
      pinSalt: Value(pinSalt),
      criadoEm: Value(criadoEm),
    );
  }

  factory ConfiguracaoLocalData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ConfiguracaoLocalData(
      id: serializer.fromJson<String>(json['id']),
      pinHash: serializer.fromJson<String>(json['pinHash']),
      pinSalt: serializer.fromJson<String>(json['pinSalt']),
      criadoEm: serializer.fromJson<DateTime>(json['criadoEm']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'pinHash': serializer.toJson<String>(pinHash),
      'pinSalt': serializer.toJson<String>(pinSalt),
      'criadoEm': serializer.toJson<DateTime>(criadoEm),
    };
  }

  ConfiguracaoLocalData copyWith({
    String? id,
    String? pinHash,
    String? pinSalt,
    DateTime? criadoEm,
  }) => ConfiguracaoLocalData(
    id: id ?? this.id,
    pinHash: pinHash ?? this.pinHash,
    pinSalt: pinSalt ?? this.pinSalt,
    criadoEm: criadoEm ?? this.criadoEm,
  );
  ConfiguracaoLocalData copyWithCompanion(ConfiguracaoLocalCompanion data) {
    return ConfiguracaoLocalData(
      id: data.id.present ? data.id.value : this.id,
      pinHash: data.pinHash.present ? data.pinHash.value : this.pinHash,
      pinSalt: data.pinSalt.present ? data.pinSalt.value : this.pinSalt,
      criadoEm: data.criadoEm.present ? data.criadoEm.value : this.criadoEm,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ConfiguracaoLocalData(')
          ..write('id: $id, ')
          ..write('pinHash: $pinHash, ')
          ..write('pinSalt: $pinSalt, ')
          ..write('criadoEm: $criadoEm')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, pinHash, pinSalt, criadoEm);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ConfiguracaoLocalData &&
          other.id == this.id &&
          other.pinHash == this.pinHash &&
          other.pinSalt == this.pinSalt &&
          other.criadoEm == this.criadoEm);
}

class ConfiguracaoLocalCompanion
    extends UpdateCompanion<ConfiguracaoLocalData> {
  final Value<String> id;
  final Value<String> pinHash;
  final Value<String> pinSalt;
  final Value<DateTime> criadoEm;
  final Value<int> rowid;
  const ConfiguracaoLocalCompanion({
    this.id = const Value.absent(),
    this.pinHash = const Value.absent(),
    this.pinSalt = const Value.absent(),
    this.criadoEm = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ConfiguracaoLocalCompanion.insert({
    required String id,
    required String pinHash,
    required String pinSalt,
    required DateTime criadoEm,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       pinHash = Value(pinHash),
       pinSalt = Value(pinSalt),
       criadoEm = Value(criadoEm);
  static Insertable<ConfiguracaoLocalData> custom({
    Expression<String>? id,
    Expression<String>? pinHash,
    Expression<String>? pinSalt,
    Expression<DateTime>? criadoEm,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (pinHash != null) 'pin_hash': pinHash,
      if (pinSalt != null) 'pin_salt': pinSalt,
      if (criadoEm != null) 'criado_em': criadoEm,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ConfiguracaoLocalCompanion copyWith({
    Value<String>? id,
    Value<String>? pinHash,
    Value<String>? pinSalt,
    Value<DateTime>? criadoEm,
    Value<int>? rowid,
  }) {
    return ConfiguracaoLocalCompanion(
      id: id ?? this.id,
      pinHash: pinHash ?? this.pinHash,
      pinSalt: pinSalt ?? this.pinSalt,
      criadoEm: criadoEm ?? this.criadoEm,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (pinHash.present) {
      map['pin_hash'] = Variable<String>(pinHash.value);
    }
    if (pinSalt.present) {
      map['pin_salt'] = Variable<String>(pinSalt.value);
    }
    if (criadoEm.present) {
      map['criado_em'] = Variable<DateTime>(criadoEm.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ConfiguracaoLocalCompanion(')
          ..write('id: $id, ')
          ..write('pinHash: $pinHash, ')
          ..write('pinSalt: $pinSalt, ')
          ..write('criadoEm: $criadoEm, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $TentativasDoPinTable extends TentativasDoPin
    with TableInfo<$TentativasDoPinTable, ContagemDeErros> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TentativasDoPinTable(this.attachedDatabase, [this._alias]);
  @override
  late final GeneratedColumnWithTypeConverter<PortaDoPin, String> porta =
      GeneratedColumn<String>(
        'porta',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<PortaDoPin>($TentativasDoPinTable.$converterporta);
  static const VerificationMeta _errosMeta = const VerificationMeta('erros');
  @override
  late final GeneratedColumn<int> erros = GeneratedColumn<int>(
    'erros',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _bloqueadoAteMeta = const VerificationMeta(
    'bloqueadoAte',
  );
  @override
  late final GeneratedColumn<DateTime> bloqueadoAte = GeneratedColumn<DateTime>(
    'bloqueado_ate',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [porta, erros, bloqueadoAte];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'tentativas_do_pin';
  @override
  VerificationContext validateIntegrity(
    Insertable<ContagemDeErros> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('erros')) {
      context.handle(
        _errosMeta,
        erros.isAcceptableOrUnknown(data['erros']!, _errosMeta),
      );
    }
    if (data.containsKey('bloqueado_ate')) {
      context.handle(
        _bloqueadoAteMeta,
        bloqueadoAte.isAcceptableOrUnknown(
          data['bloqueado_ate']!,
          _bloqueadoAteMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {porta};
  @override
  ContagemDeErros map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ContagemDeErros(
      porta: $TentativasDoPinTable.$converterporta.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}porta'],
        )!,
      ),
      erros: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}erros'],
      )!,
      bloqueadoAte: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}bloqueado_ate'],
      ),
    );
  }

  @override
  $TentativasDoPinTable createAlias(String alias) {
    return $TentativasDoPinTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<PortaDoPin, String, String> $converterporta =
      const EnumNameConverter<PortaDoPin>(PortaDoPin.values);
}

class ContagemDeErros extends DataClass implements Insertable<ContagemDeErros> {
  final PortaDoPin porta;
  final int erros;

  /// Até quando a porta recusa tentativas. `null` = pode tentar agora.
  final DateTime? bloqueadoAte;
  const ContagemDeErros({
    required this.porta,
    required this.erros,
    this.bloqueadoAte,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    {
      map['porta'] = Variable<String>(
        $TentativasDoPinTable.$converterporta.toSql(porta),
      );
    }
    map['erros'] = Variable<int>(erros);
    if (!nullToAbsent || bloqueadoAte != null) {
      map['bloqueado_ate'] = Variable<DateTime>(bloqueadoAte);
    }
    return map;
  }

  TentativasDoPinCompanion toCompanion(bool nullToAbsent) {
    return TentativasDoPinCompanion(
      porta: Value(porta),
      erros: Value(erros),
      bloqueadoAte: bloqueadoAte == null && nullToAbsent
          ? const Value.absent()
          : Value(bloqueadoAte),
    );
  }

  factory ContagemDeErros.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ContagemDeErros(
      porta: $TentativasDoPinTable.$converterporta.fromJson(
        serializer.fromJson<String>(json['porta']),
      ),
      erros: serializer.fromJson<int>(json['erros']),
      bloqueadoAte: serializer.fromJson<DateTime?>(json['bloqueadoAte']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'porta': serializer.toJson<String>(
        $TentativasDoPinTable.$converterporta.toJson(porta),
      ),
      'erros': serializer.toJson<int>(erros),
      'bloqueadoAte': serializer.toJson<DateTime?>(bloqueadoAte),
    };
  }

  ContagemDeErros copyWith({
    PortaDoPin? porta,
    int? erros,
    Value<DateTime?> bloqueadoAte = const Value.absent(),
  }) => ContagemDeErros(
    porta: porta ?? this.porta,
    erros: erros ?? this.erros,
    bloqueadoAte: bloqueadoAte.present ? bloqueadoAte.value : this.bloqueadoAte,
  );
  ContagemDeErros copyWithCompanion(TentativasDoPinCompanion data) {
    return ContagemDeErros(
      porta: data.porta.present ? data.porta.value : this.porta,
      erros: data.erros.present ? data.erros.value : this.erros,
      bloqueadoAte: data.bloqueadoAte.present
          ? data.bloqueadoAte.value
          : this.bloqueadoAte,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ContagemDeErros(')
          ..write('porta: $porta, ')
          ..write('erros: $erros, ')
          ..write('bloqueadoAte: $bloqueadoAte')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(porta, erros, bloqueadoAte);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ContagemDeErros &&
          other.porta == this.porta &&
          other.erros == this.erros &&
          other.bloqueadoAte == this.bloqueadoAte);
}

class TentativasDoPinCompanion extends UpdateCompanion<ContagemDeErros> {
  final Value<PortaDoPin> porta;
  final Value<int> erros;
  final Value<DateTime?> bloqueadoAte;
  final Value<int> rowid;
  const TentativasDoPinCompanion({
    this.porta = const Value.absent(),
    this.erros = const Value.absent(),
    this.bloqueadoAte = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  TentativasDoPinCompanion.insert({
    required PortaDoPin porta,
    this.erros = const Value.absent(),
    this.bloqueadoAte = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : porta = Value(porta);
  static Insertable<ContagemDeErros> custom({
    Expression<String>? porta,
    Expression<int>? erros,
    Expression<DateTime>? bloqueadoAte,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (porta != null) 'porta': porta,
      if (erros != null) 'erros': erros,
      if (bloqueadoAte != null) 'bloqueado_ate': bloqueadoAte,
      if (rowid != null) 'rowid': rowid,
    });
  }

  TentativasDoPinCompanion copyWith({
    Value<PortaDoPin>? porta,
    Value<int>? erros,
    Value<DateTime?>? bloqueadoAte,
    Value<int>? rowid,
  }) {
    return TentativasDoPinCompanion(
      porta: porta ?? this.porta,
      erros: erros ?? this.erros,
      bloqueadoAte: bloqueadoAte ?? this.bloqueadoAte,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (porta.present) {
      map['porta'] = Variable<String>(
        $TentativasDoPinTable.$converterporta.toSql(porta.value),
      );
    }
    if (erros.present) {
      map['erros'] = Variable<int>(erros.value);
    }
    if (bloqueadoAte.present) {
      map['bloqueado_ate'] = Variable<DateTime>(bloqueadoAte.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TentativasDoPinCompanion(')
          ..write('porta: $porta, ')
          ..write('erros: $erros, ')
          ..write('bloqueadoAte: $bloqueadoAte, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AjustesDoAparelhoTable extends AjustesDoAparelho
    with TableInfo<$AjustesDoAparelhoTable, AjustesDoAparelhoData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AjustesDoAparelhoTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _esconderBarrasMeta = const VerificationMeta(
    'esconderBarras',
  );
  @override
  late final GeneratedColumn<bool> esconderBarras = GeneratedColumn<bool>(
    'esconder_barras',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("esconder_barras" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _volumeMaximoMeta = const VerificationMeta(
    'volumeMaximo',
  );
  @override
  late final GeneratedColumn<int> volumeMaximo = GeneratedColumn<int>(
    'volume_maximo',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _travarNoAppMeta = const VerificationMeta(
    'travarNoApp',
  );
  @override
  late final GeneratedColumn<bool> travarNoApp = GeneratedColumn<bool>(
    'travar_no_app',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("travar_no_app" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _atalhoDaTravaMeta = const VerificationMeta(
    'atalhoDaTrava',
  );
  @override
  late final GeneratedColumn<bool> atalhoDaTrava = GeneratedColumn<bool>(
    'atalho_da_trava',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("atalho_da_trava" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _galeriaLiberadaMeta = const VerificationMeta(
    'galeriaLiberada',
  );
  @override
  late final GeneratedColumn<bool> galeriaLiberada = GeneratedColumn<bool>(
    'galeria_liberada',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("galeria_liberada" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _linguaMeta = const VerificationMeta('lingua');
  @override
  late final GeneratedColumn<String> lingua = GeneratedColumn<String>(
    'lingua',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    esconderBarras,
    volumeMaximo,
    travarNoApp,
    atalhoDaTrava,
    galeriaLiberada,
    lingua,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'ajustes_do_aparelho';
  @override
  VerificationContext validateIntegrity(
    Insertable<AjustesDoAparelhoData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('esconder_barras')) {
      context.handle(
        _esconderBarrasMeta,
        esconderBarras.isAcceptableOrUnknown(
          data['esconder_barras']!,
          _esconderBarrasMeta,
        ),
      );
    }
    if (data.containsKey('volume_maximo')) {
      context.handle(
        _volumeMaximoMeta,
        volumeMaximo.isAcceptableOrUnknown(
          data['volume_maximo']!,
          _volumeMaximoMeta,
        ),
      );
    }
    if (data.containsKey('travar_no_app')) {
      context.handle(
        _travarNoAppMeta,
        travarNoApp.isAcceptableOrUnknown(
          data['travar_no_app']!,
          _travarNoAppMeta,
        ),
      );
    }
    if (data.containsKey('atalho_da_trava')) {
      context.handle(
        _atalhoDaTravaMeta,
        atalhoDaTrava.isAcceptableOrUnknown(
          data['atalho_da_trava']!,
          _atalhoDaTravaMeta,
        ),
      );
    }
    if (data.containsKey('galeria_liberada')) {
      context.handle(
        _galeriaLiberadaMeta,
        galeriaLiberada.isAcceptableOrUnknown(
          data['galeria_liberada']!,
          _galeriaLiberadaMeta,
        ),
      );
    }
    if (data.containsKey('lingua')) {
      context.handle(
        _linguaMeta,
        lingua.isAcceptableOrUnknown(data['lingua']!, _linguaMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  AjustesDoAparelhoData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AjustesDoAparelhoData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      esconderBarras: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}esconder_barras'],
      )!,
      volumeMaximo: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}volume_maximo'],
      ),
      travarNoApp: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}travar_no_app'],
      )!,
      atalhoDaTrava: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}atalho_da_trava'],
      )!,
      galeriaLiberada: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}galeria_liberada'],
      )!,
      lingua: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}lingua'],
      ),
    );
  }

  @override
  $AjustesDoAparelhoTable createAlias(String alias) {
    return $AjustesDoAparelhoTable(attachedDatabase, alias);
  }
}

class AjustesDoAparelhoData extends DataClass
    implements Insertable<AjustesDoAparelhoData> {
  final String id;

  /// Barras de status e de navegação do Android escondidas no app inteiro.
  /// Vem ligado: a barra no meio da abertura e da home é o que motivou o
  /// ajuste. Um deslize na borda ainda traz a barra de volta por um instante.
  final bool esconderBarras;

  /// Até onde o volume de mídia pode subir enquanto um vídeo toca, em
  /// porcentagem do máximo do aparelho (10 a 90). `null` = sem limite.
  ///
  /// É do aparelho, não do perfil nem da família: 20% no alto-falante do
  /// celular e 20% na caixa de som da sala são volumes bem diferentes.
  final int? volumeMaximo;

  /// Se o app se fixa na tela ao abrir, para a criança não sair dele
  /// sozinha (ver `TravaNoApp`). Vem desligado: fixar mostra uma pergunta
  /// do Android a cada abertura, e quem nunca pediu a trava não deve
  /// esbarrar nela.
  final bool travarNoApp;

  /// Se segurar o cadeado dos Pais por um segundo trava e destrava o app
  /// na hora (ver `AtalhoDaTrava`). Vem ligado desde 19/12, a pedido do
  /// usuário: a criança não acha o gesto (um segundo inteiro no cadeado dos
  /// Pais), e destravar pede o PIN.
  ///
  /// O padrão só vale para quem instala agora: aparelhos de antes já têm
  /// `false` gravado na linha (ver `Banco.atalhoDaTrava`).
  final bool atalhoDaTrava;

  /// Se a criança pode pegar uma foto da galeria para o fundo da tela dela,
  /// na tela de temas, sem o PIN. Vem desligado: a galeria pode ter
  /// qualquer foto da família, e quem libera é o pai. Desligado, a foto
  /// continua possível, mas pede o PIN.
  ///
  /// Do aparelho, e não do perfil: a galeria é a deste aparelho.
  final bool galeriaLiberada;

  /// A língua do app neste aparelho, pelo `Lingua.codigo` ("pt", "es"...).
  /// `null` = o pai nunca escolheu, e vale a língua do aparelho.
  ///
  /// Do aparelho, e não da família: o tablet da criança pode falar inglês e
  /// o celular do pai, português.
  final String? lingua;
  const AjustesDoAparelhoData({
    required this.id,
    required this.esconderBarras,
    this.volumeMaximo,
    required this.travarNoApp,
    required this.atalhoDaTrava,
    required this.galeriaLiberada,
    this.lingua,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['esconder_barras'] = Variable<bool>(esconderBarras);
    if (!nullToAbsent || volumeMaximo != null) {
      map['volume_maximo'] = Variable<int>(volumeMaximo);
    }
    map['travar_no_app'] = Variable<bool>(travarNoApp);
    map['atalho_da_trava'] = Variable<bool>(atalhoDaTrava);
    map['galeria_liberada'] = Variable<bool>(galeriaLiberada);
    if (!nullToAbsent || lingua != null) {
      map['lingua'] = Variable<String>(lingua);
    }
    return map;
  }

  AjustesDoAparelhoCompanion toCompanion(bool nullToAbsent) {
    return AjustesDoAparelhoCompanion(
      id: Value(id),
      esconderBarras: Value(esconderBarras),
      volumeMaximo: volumeMaximo == null && nullToAbsent
          ? const Value.absent()
          : Value(volumeMaximo),
      travarNoApp: Value(travarNoApp),
      atalhoDaTrava: Value(atalhoDaTrava),
      galeriaLiberada: Value(galeriaLiberada),
      lingua: lingua == null && nullToAbsent
          ? const Value.absent()
          : Value(lingua),
    );
  }

  factory AjustesDoAparelhoData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AjustesDoAparelhoData(
      id: serializer.fromJson<String>(json['id']),
      esconderBarras: serializer.fromJson<bool>(json['esconderBarras']),
      volumeMaximo: serializer.fromJson<int?>(json['volumeMaximo']),
      travarNoApp: serializer.fromJson<bool>(json['travarNoApp']),
      atalhoDaTrava: serializer.fromJson<bool>(json['atalhoDaTrava']),
      galeriaLiberada: serializer.fromJson<bool>(json['galeriaLiberada']),
      lingua: serializer.fromJson<String?>(json['lingua']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'esconderBarras': serializer.toJson<bool>(esconderBarras),
      'volumeMaximo': serializer.toJson<int?>(volumeMaximo),
      'travarNoApp': serializer.toJson<bool>(travarNoApp),
      'atalhoDaTrava': serializer.toJson<bool>(atalhoDaTrava),
      'galeriaLiberada': serializer.toJson<bool>(galeriaLiberada),
      'lingua': serializer.toJson<String?>(lingua),
    };
  }

  AjustesDoAparelhoData copyWith({
    String? id,
    bool? esconderBarras,
    Value<int?> volumeMaximo = const Value.absent(),
    bool? travarNoApp,
    bool? atalhoDaTrava,
    bool? galeriaLiberada,
    Value<String?> lingua = const Value.absent(),
  }) => AjustesDoAparelhoData(
    id: id ?? this.id,
    esconderBarras: esconderBarras ?? this.esconderBarras,
    volumeMaximo: volumeMaximo.present ? volumeMaximo.value : this.volumeMaximo,
    travarNoApp: travarNoApp ?? this.travarNoApp,
    atalhoDaTrava: atalhoDaTrava ?? this.atalhoDaTrava,
    galeriaLiberada: galeriaLiberada ?? this.galeriaLiberada,
    lingua: lingua.present ? lingua.value : this.lingua,
  );
  AjustesDoAparelhoData copyWithCompanion(AjustesDoAparelhoCompanion data) {
    return AjustesDoAparelhoData(
      id: data.id.present ? data.id.value : this.id,
      esconderBarras: data.esconderBarras.present
          ? data.esconderBarras.value
          : this.esconderBarras,
      volumeMaximo: data.volumeMaximo.present
          ? data.volumeMaximo.value
          : this.volumeMaximo,
      travarNoApp: data.travarNoApp.present
          ? data.travarNoApp.value
          : this.travarNoApp,
      atalhoDaTrava: data.atalhoDaTrava.present
          ? data.atalhoDaTrava.value
          : this.atalhoDaTrava,
      galeriaLiberada: data.galeriaLiberada.present
          ? data.galeriaLiberada.value
          : this.galeriaLiberada,
      lingua: data.lingua.present ? data.lingua.value : this.lingua,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AjustesDoAparelhoData(')
          ..write('id: $id, ')
          ..write('esconderBarras: $esconderBarras, ')
          ..write('volumeMaximo: $volumeMaximo, ')
          ..write('travarNoApp: $travarNoApp, ')
          ..write('atalhoDaTrava: $atalhoDaTrava, ')
          ..write('galeriaLiberada: $galeriaLiberada, ')
          ..write('lingua: $lingua')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    esconderBarras,
    volumeMaximo,
    travarNoApp,
    atalhoDaTrava,
    galeriaLiberada,
    lingua,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AjustesDoAparelhoData &&
          other.id == this.id &&
          other.esconderBarras == this.esconderBarras &&
          other.volumeMaximo == this.volumeMaximo &&
          other.travarNoApp == this.travarNoApp &&
          other.atalhoDaTrava == this.atalhoDaTrava &&
          other.galeriaLiberada == this.galeriaLiberada &&
          other.lingua == this.lingua);
}

class AjustesDoAparelhoCompanion
    extends UpdateCompanion<AjustesDoAparelhoData> {
  final Value<String> id;
  final Value<bool> esconderBarras;
  final Value<int?> volumeMaximo;
  final Value<bool> travarNoApp;
  final Value<bool> atalhoDaTrava;
  final Value<bool> galeriaLiberada;
  final Value<String?> lingua;
  final Value<int> rowid;
  const AjustesDoAparelhoCompanion({
    this.id = const Value.absent(),
    this.esconderBarras = const Value.absent(),
    this.volumeMaximo = const Value.absent(),
    this.travarNoApp = const Value.absent(),
    this.atalhoDaTrava = const Value.absent(),
    this.galeriaLiberada = const Value.absent(),
    this.lingua = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AjustesDoAparelhoCompanion.insert({
    required String id,
    this.esconderBarras = const Value.absent(),
    this.volumeMaximo = const Value.absent(),
    this.travarNoApp = const Value.absent(),
    this.atalhoDaTrava = const Value.absent(),
    this.galeriaLiberada = const Value.absent(),
    this.lingua = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id);
  static Insertable<AjustesDoAparelhoData> custom({
    Expression<String>? id,
    Expression<bool>? esconderBarras,
    Expression<int>? volumeMaximo,
    Expression<bool>? travarNoApp,
    Expression<bool>? atalhoDaTrava,
    Expression<bool>? galeriaLiberada,
    Expression<String>? lingua,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (esconderBarras != null) 'esconder_barras': esconderBarras,
      if (volumeMaximo != null) 'volume_maximo': volumeMaximo,
      if (travarNoApp != null) 'travar_no_app': travarNoApp,
      if (atalhoDaTrava != null) 'atalho_da_trava': atalhoDaTrava,
      if (galeriaLiberada != null) 'galeria_liberada': galeriaLiberada,
      if (lingua != null) 'lingua': lingua,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AjustesDoAparelhoCompanion copyWith({
    Value<String>? id,
    Value<bool>? esconderBarras,
    Value<int?>? volumeMaximo,
    Value<bool>? travarNoApp,
    Value<bool>? atalhoDaTrava,
    Value<bool>? galeriaLiberada,
    Value<String?>? lingua,
    Value<int>? rowid,
  }) {
    return AjustesDoAparelhoCompanion(
      id: id ?? this.id,
      esconderBarras: esconderBarras ?? this.esconderBarras,
      volumeMaximo: volumeMaximo ?? this.volumeMaximo,
      travarNoApp: travarNoApp ?? this.travarNoApp,
      atalhoDaTrava: atalhoDaTrava ?? this.atalhoDaTrava,
      galeriaLiberada: galeriaLiberada ?? this.galeriaLiberada,
      lingua: lingua ?? this.lingua,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (esconderBarras.present) {
      map['esconder_barras'] = Variable<bool>(esconderBarras.value);
    }
    if (volumeMaximo.present) {
      map['volume_maximo'] = Variable<int>(volumeMaximo.value);
    }
    if (travarNoApp.present) {
      map['travar_no_app'] = Variable<bool>(travarNoApp.value);
    }
    if (atalhoDaTrava.present) {
      map['atalho_da_trava'] = Variable<bool>(atalhoDaTrava.value);
    }
    if (galeriaLiberada.present) {
      map['galeria_liberada'] = Variable<bool>(galeriaLiberada.value);
    }
    if (lingua.present) {
      map['lingua'] = Variable<String>(lingua.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AjustesDoAparelhoCompanion(')
          ..write('id: $id, ')
          ..write('esconderBarras: $esconderBarras, ')
          ..write('volumeMaximo: $volumeMaximo, ')
          ..write('travarNoApp: $travarNoApp, ')
          ..write('atalhoDaTrava: $atalhoDaTrava, ')
          ..write('galeriaLiberada: $galeriaLiberada, ')
          ..write('lingua: $lingua, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AppsLiberadosTable extends AppsLiberados
    with TableInfo<$AppsLiberadosTable, AppLiberado> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AppsLiberadosTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _perfilIdMeta = const VerificationMeta(
    'perfilId',
  );
  @override
  late final GeneratedColumn<String> perfilId = GeneratedColumn<String>(
    'perfil_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES perfis_de_crianca (id)',
    ),
  );
  static const VerificationMeta _pacoteMeta = const VerificationMeta('pacote');
  @override
  late final GeneratedColumn<String> pacote = GeneratedColumn<String>(
    'pacote',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _liberadoEmMeta = const VerificationMeta(
    'liberadoEm',
  );
  @override
  late final GeneratedColumn<DateTime> liberadoEm = GeneratedColumn<DateTime>(
    'liberado_em',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [perfilId, pacote, liberadoEm];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'apps_liberados';
  @override
  VerificationContext validateIntegrity(
    Insertable<AppLiberado> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('perfil_id')) {
      context.handle(
        _perfilIdMeta,
        perfilId.isAcceptableOrUnknown(data['perfil_id']!, _perfilIdMeta),
      );
    } else if (isInserting) {
      context.missing(_perfilIdMeta);
    }
    if (data.containsKey('pacote')) {
      context.handle(
        _pacoteMeta,
        pacote.isAcceptableOrUnknown(data['pacote']!, _pacoteMeta),
      );
    } else if (isInserting) {
      context.missing(_pacoteMeta);
    }
    if (data.containsKey('liberado_em')) {
      context.handle(
        _liberadoEmMeta,
        liberadoEm.isAcceptableOrUnknown(data['liberado_em']!, _liberadoEmMeta),
      );
    } else if (isInserting) {
      context.missing(_liberadoEmMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {perfilId, pacote};
  @override
  AppLiberado map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AppLiberado(
      perfilId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}perfil_id'],
      )!,
      pacote: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}pacote'],
      )!,
      liberadoEm: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}liberado_em'],
      )!,
    );
  }

  @override
  $AppsLiberadosTable createAlias(String alias) {
    return $AppsLiberadosTable(attachedDatabase, alias);
  }
}

class AppLiberado extends DataClass implements Insertable<AppLiberado> {
  final String perfilId;
  final String pacote;
  final DateTime liberadoEm;
  const AppLiberado({
    required this.perfilId,
    required this.pacote,
    required this.liberadoEm,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['perfil_id'] = Variable<String>(perfilId);
    map['pacote'] = Variable<String>(pacote);
    map['liberado_em'] = Variable<DateTime>(liberadoEm);
    return map;
  }

  AppsLiberadosCompanion toCompanion(bool nullToAbsent) {
    return AppsLiberadosCompanion(
      perfilId: Value(perfilId),
      pacote: Value(pacote),
      liberadoEm: Value(liberadoEm),
    );
  }

  factory AppLiberado.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AppLiberado(
      perfilId: serializer.fromJson<String>(json['perfilId']),
      pacote: serializer.fromJson<String>(json['pacote']),
      liberadoEm: serializer.fromJson<DateTime>(json['liberadoEm']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'perfilId': serializer.toJson<String>(perfilId),
      'pacote': serializer.toJson<String>(pacote),
      'liberadoEm': serializer.toJson<DateTime>(liberadoEm),
    };
  }

  AppLiberado copyWith({
    String? perfilId,
    String? pacote,
    DateTime? liberadoEm,
  }) => AppLiberado(
    perfilId: perfilId ?? this.perfilId,
    pacote: pacote ?? this.pacote,
    liberadoEm: liberadoEm ?? this.liberadoEm,
  );
  AppLiberado copyWithCompanion(AppsLiberadosCompanion data) {
    return AppLiberado(
      perfilId: data.perfilId.present ? data.perfilId.value : this.perfilId,
      pacote: data.pacote.present ? data.pacote.value : this.pacote,
      liberadoEm: data.liberadoEm.present
          ? data.liberadoEm.value
          : this.liberadoEm,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AppLiberado(')
          ..write('perfilId: $perfilId, ')
          ..write('pacote: $pacote, ')
          ..write('liberadoEm: $liberadoEm')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(perfilId, pacote, liberadoEm);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AppLiberado &&
          other.perfilId == this.perfilId &&
          other.pacote == this.pacote &&
          other.liberadoEm == this.liberadoEm);
}

class AppsLiberadosCompanion extends UpdateCompanion<AppLiberado> {
  final Value<String> perfilId;
  final Value<String> pacote;
  final Value<DateTime> liberadoEm;
  final Value<int> rowid;
  const AppsLiberadosCompanion({
    this.perfilId = const Value.absent(),
    this.pacote = const Value.absent(),
    this.liberadoEm = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AppsLiberadosCompanion.insert({
    required String perfilId,
    required String pacote,
    required DateTime liberadoEm,
    this.rowid = const Value.absent(),
  }) : perfilId = Value(perfilId),
       pacote = Value(pacote),
       liberadoEm = Value(liberadoEm);
  static Insertable<AppLiberado> custom({
    Expression<String>? perfilId,
    Expression<String>? pacote,
    Expression<DateTime>? liberadoEm,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (perfilId != null) 'perfil_id': perfilId,
      if (pacote != null) 'pacote': pacote,
      if (liberadoEm != null) 'liberado_em': liberadoEm,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AppsLiberadosCompanion copyWith({
    Value<String>? perfilId,
    Value<String>? pacote,
    Value<DateTime>? liberadoEm,
    Value<int>? rowid,
  }) {
    return AppsLiberadosCompanion(
      perfilId: perfilId ?? this.perfilId,
      pacote: pacote ?? this.pacote,
      liberadoEm: liberadoEm ?? this.liberadoEm,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (perfilId.present) {
      map['perfil_id'] = Variable<String>(perfilId.value);
    }
    if (pacote.present) {
      map['pacote'] = Variable<String>(pacote.value);
    }
    if (liberadoEm.present) {
      map['liberado_em'] = Variable<DateTime>(liberadoEm.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AppsLiberadosCompanion(')
          ..write('perfilId: $perfilId, ')
          ..write('pacote: $pacote, ')
          ..write('liberadoEm: $liberadoEm, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $FundosDosPerfisTable extends FundosDosPerfis
    with TableInfo<$FundosDosPerfisTable, FundoDoPerfil> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $FundosDosPerfisTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _atualizadoEmMeta = const VerificationMeta(
    'atualizadoEm',
  );
  @override
  late final GeneratedColumn<DateTime> atualizadoEm = GeneratedColumn<DateTime>(
    'atualizado_em',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _deletadoEmMeta = const VerificationMeta(
    'deletadoEm',
  );
  @override
  late final GeneratedColumn<DateTime> deletadoEm = GeneratedColumn<DateTime>(
    'deletado_em',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _perfilIdMeta = const VerificationMeta(
    'perfilId',
  );
  @override
  late final GeneratedColumn<String> perfilId = GeneratedColumn<String>(
    'perfil_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES perfis_de_crianca (id)',
    ),
  );
  static const VerificationMeta _temaMeta = const VerificationMeta('tema');
  @override
  late final GeneratedColumn<String> tema = GeneratedColumn<String>(
    'tema',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _fotoMeta = const VerificationMeta('foto');
  @override
  late final GeneratedColumn<String> foto = GeneratedColumn<String>(
    'foto',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _usaFotoMeta = const VerificationMeta(
    'usaFoto',
  );
  @override
  late final GeneratedColumn<bool> usaFoto = GeneratedColumn<bool>(
    'usa_foto',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("usa_foto" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _escolhidoEmMeta = const VerificationMeta(
    'escolhidoEm',
  );
  @override
  late final GeneratedColumn<DateTime> escolhidoEm = GeneratedColumn<DateTime>(
    'escolhido_em',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    atualizadoEm,
    deletadoEm,
    perfilId,
    tema,
    foto,
    usaFoto,
    escolhidoEm,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'fundos_dos_perfis';
  @override
  VerificationContext validateIntegrity(
    Insertable<FundoDoPerfil> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('atualizado_em')) {
      context.handle(
        _atualizadoEmMeta,
        atualizadoEm.isAcceptableOrUnknown(
          data['atualizado_em']!,
          _atualizadoEmMeta,
        ),
      );
    }
    if (data.containsKey('deletado_em')) {
      context.handle(
        _deletadoEmMeta,
        deletadoEm.isAcceptableOrUnknown(data['deletado_em']!, _deletadoEmMeta),
      );
    }
    if (data.containsKey('perfil_id')) {
      context.handle(
        _perfilIdMeta,
        perfilId.isAcceptableOrUnknown(data['perfil_id']!, _perfilIdMeta),
      );
    } else if (isInserting) {
      context.missing(_perfilIdMeta);
    }
    if (data.containsKey('tema')) {
      context.handle(
        _temaMeta,
        tema.isAcceptableOrUnknown(data['tema']!, _temaMeta),
      );
    }
    if (data.containsKey('foto')) {
      context.handle(
        _fotoMeta,
        foto.isAcceptableOrUnknown(data['foto']!, _fotoMeta),
      );
    }
    if (data.containsKey('usa_foto')) {
      context.handle(
        _usaFotoMeta,
        usaFoto.isAcceptableOrUnknown(data['usa_foto']!, _usaFotoMeta),
      );
    }
    if (data.containsKey('escolhido_em')) {
      context.handle(
        _escolhidoEmMeta,
        escolhidoEm.isAcceptableOrUnknown(
          data['escolhido_em']!,
          _escolhidoEmMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_escolhidoEmMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {perfilId};
  @override
  FundoDoPerfil map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return FundoDoPerfil(
      atualizadoEm: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}atualizado_em'],
      ),
      deletadoEm: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}deletado_em'],
      ),
      perfilId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}perfil_id'],
      )!,
      tema: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tema'],
      ),
      foto: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}foto'],
      ),
      usaFoto: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}usa_foto'],
      )!,
      escolhidoEm: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}escolhido_em'],
      )!,
    );
  }

  @override
  $FundosDosPerfisTable createAlias(String alias) {
    return $FundosDosPerfisTable(attachedDatabase, alias);
  }
}

class FundoDoPerfil extends DataClass implements Insertable<FundoDoPerfil> {
  final DateTime? atualizadoEm;
  final DateTime? deletadoEm;
  final String perfilId;

  /// O id do tema escolhido. Nulo, o cenário de sempre.
  final String? tema;

  /// O nome do arquivo da foto da galeria, na pasta dos fundos
  /// (`FotosDeFundo`). Nulo, nenhuma foto guardada.
  ///
  /// Só o nome, nunca o caminho inteiro: no iOS a pasta do app muda de
  /// lugar a cada atualização, e um caminho gravado apontaria para o nada.
  ///
  /// Fica guardada mesmo quando a criança volta para um tema: a foto passa
  /// pelo PIN dos pais, e sem isto trocar de ideia uma vez custaria chamar
  /// um adulto de novo.
  final String? foto;

  /// A foto é o fundo em uso. Desligado, vale o [tema].
  final bool usaFoto;
  final DateTime escolhidoEm;
  const FundoDoPerfil({
    this.atualizadoEm,
    this.deletadoEm,
    required this.perfilId,
    this.tema,
    this.foto,
    required this.usaFoto,
    required this.escolhidoEm,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (!nullToAbsent || atualizadoEm != null) {
      map['atualizado_em'] = Variable<DateTime>(atualizadoEm);
    }
    if (!nullToAbsent || deletadoEm != null) {
      map['deletado_em'] = Variable<DateTime>(deletadoEm);
    }
    map['perfil_id'] = Variable<String>(perfilId);
    if (!nullToAbsent || tema != null) {
      map['tema'] = Variable<String>(tema);
    }
    if (!nullToAbsent || foto != null) {
      map['foto'] = Variable<String>(foto);
    }
    map['usa_foto'] = Variable<bool>(usaFoto);
    map['escolhido_em'] = Variable<DateTime>(escolhidoEm);
    return map;
  }

  FundosDosPerfisCompanion toCompanion(bool nullToAbsent) {
    return FundosDosPerfisCompanion(
      atualizadoEm: atualizadoEm == null && nullToAbsent
          ? const Value.absent()
          : Value(atualizadoEm),
      deletadoEm: deletadoEm == null && nullToAbsent
          ? const Value.absent()
          : Value(deletadoEm),
      perfilId: Value(perfilId),
      tema: tema == null && nullToAbsent ? const Value.absent() : Value(tema),
      foto: foto == null && nullToAbsent ? const Value.absent() : Value(foto),
      usaFoto: Value(usaFoto),
      escolhidoEm: Value(escolhidoEm),
    );
  }

  factory FundoDoPerfil.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return FundoDoPerfil(
      atualizadoEm: serializer.fromJson<DateTime?>(json['atualizadoEm']),
      deletadoEm: serializer.fromJson<DateTime?>(json['deletadoEm']),
      perfilId: serializer.fromJson<String>(json['perfilId']),
      tema: serializer.fromJson<String?>(json['tema']),
      foto: serializer.fromJson<String?>(json['foto']),
      usaFoto: serializer.fromJson<bool>(json['usaFoto']),
      escolhidoEm: serializer.fromJson<DateTime>(json['escolhidoEm']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'atualizadoEm': serializer.toJson<DateTime?>(atualizadoEm),
      'deletadoEm': serializer.toJson<DateTime?>(deletadoEm),
      'perfilId': serializer.toJson<String>(perfilId),
      'tema': serializer.toJson<String?>(tema),
      'foto': serializer.toJson<String?>(foto),
      'usaFoto': serializer.toJson<bool>(usaFoto),
      'escolhidoEm': serializer.toJson<DateTime>(escolhidoEm),
    };
  }

  FundoDoPerfil copyWith({
    Value<DateTime?> atualizadoEm = const Value.absent(),
    Value<DateTime?> deletadoEm = const Value.absent(),
    String? perfilId,
    Value<String?> tema = const Value.absent(),
    Value<String?> foto = const Value.absent(),
    bool? usaFoto,
    DateTime? escolhidoEm,
  }) => FundoDoPerfil(
    atualizadoEm: atualizadoEm.present ? atualizadoEm.value : this.atualizadoEm,
    deletadoEm: deletadoEm.present ? deletadoEm.value : this.deletadoEm,
    perfilId: perfilId ?? this.perfilId,
    tema: tema.present ? tema.value : this.tema,
    foto: foto.present ? foto.value : this.foto,
    usaFoto: usaFoto ?? this.usaFoto,
    escolhidoEm: escolhidoEm ?? this.escolhidoEm,
  );
  FundoDoPerfil copyWithCompanion(FundosDosPerfisCompanion data) {
    return FundoDoPerfil(
      atualizadoEm: data.atualizadoEm.present
          ? data.atualizadoEm.value
          : this.atualizadoEm,
      deletadoEm: data.deletadoEm.present
          ? data.deletadoEm.value
          : this.deletadoEm,
      perfilId: data.perfilId.present ? data.perfilId.value : this.perfilId,
      tema: data.tema.present ? data.tema.value : this.tema,
      foto: data.foto.present ? data.foto.value : this.foto,
      usaFoto: data.usaFoto.present ? data.usaFoto.value : this.usaFoto,
      escolhidoEm: data.escolhidoEm.present
          ? data.escolhidoEm.value
          : this.escolhidoEm,
    );
  }

  @override
  String toString() {
    return (StringBuffer('FundoDoPerfil(')
          ..write('atualizadoEm: $atualizadoEm, ')
          ..write('deletadoEm: $deletadoEm, ')
          ..write('perfilId: $perfilId, ')
          ..write('tema: $tema, ')
          ..write('foto: $foto, ')
          ..write('usaFoto: $usaFoto, ')
          ..write('escolhidoEm: $escolhidoEm')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    atualizadoEm,
    deletadoEm,
    perfilId,
    tema,
    foto,
    usaFoto,
    escolhidoEm,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is FundoDoPerfil &&
          other.atualizadoEm == this.atualizadoEm &&
          other.deletadoEm == this.deletadoEm &&
          other.perfilId == this.perfilId &&
          other.tema == this.tema &&
          other.foto == this.foto &&
          other.usaFoto == this.usaFoto &&
          other.escolhidoEm == this.escolhidoEm);
}

class FundosDosPerfisCompanion extends UpdateCompanion<FundoDoPerfil> {
  final Value<DateTime?> atualizadoEm;
  final Value<DateTime?> deletadoEm;
  final Value<String> perfilId;
  final Value<String?> tema;
  final Value<String?> foto;
  final Value<bool> usaFoto;
  final Value<DateTime> escolhidoEm;
  final Value<int> rowid;
  const FundosDosPerfisCompanion({
    this.atualizadoEm = const Value.absent(),
    this.deletadoEm = const Value.absent(),
    this.perfilId = const Value.absent(),
    this.tema = const Value.absent(),
    this.foto = const Value.absent(),
    this.usaFoto = const Value.absent(),
    this.escolhidoEm = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  FundosDosPerfisCompanion.insert({
    this.atualizadoEm = const Value.absent(),
    this.deletadoEm = const Value.absent(),
    required String perfilId,
    this.tema = const Value.absent(),
    this.foto = const Value.absent(),
    this.usaFoto = const Value.absent(),
    required DateTime escolhidoEm,
    this.rowid = const Value.absent(),
  }) : perfilId = Value(perfilId),
       escolhidoEm = Value(escolhidoEm);
  static Insertable<FundoDoPerfil> custom({
    Expression<DateTime>? atualizadoEm,
    Expression<DateTime>? deletadoEm,
    Expression<String>? perfilId,
    Expression<String>? tema,
    Expression<String>? foto,
    Expression<bool>? usaFoto,
    Expression<DateTime>? escolhidoEm,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (atualizadoEm != null) 'atualizado_em': atualizadoEm,
      if (deletadoEm != null) 'deletado_em': deletadoEm,
      if (perfilId != null) 'perfil_id': perfilId,
      if (tema != null) 'tema': tema,
      if (foto != null) 'foto': foto,
      if (usaFoto != null) 'usa_foto': usaFoto,
      if (escolhidoEm != null) 'escolhido_em': escolhidoEm,
      if (rowid != null) 'rowid': rowid,
    });
  }

  FundosDosPerfisCompanion copyWith({
    Value<DateTime?>? atualizadoEm,
    Value<DateTime?>? deletadoEm,
    Value<String>? perfilId,
    Value<String?>? tema,
    Value<String?>? foto,
    Value<bool>? usaFoto,
    Value<DateTime>? escolhidoEm,
    Value<int>? rowid,
  }) {
    return FundosDosPerfisCompanion(
      atualizadoEm: atualizadoEm ?? this.atualizadoEm,
      deletadoEm: deletadoEm ?? this.deletadoEm,
      perfilId: perfilId ?? this.perfilId,
      tema: tema ?? this.tema,
      foto: foto ?? this.foto,
      usaFoto: usaFoto ?? this.usaFoto,
      escolhidoEm: escolhidoEm ?? this.escolhidoEm,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (atualizadoEm.present) {
      map['atualizado_em'] = Variable<DateTime>(atualizadoEm.value);
    }
    if (deletadoEm.present) {
      map['deletado_em'] = Variable<DateTime>(deletadoEm.value);
    }
    if (perfilId.present) {
      map['perfil_id'] = Variable<String>(perfilId.value);
    }
    if (tema.present) {
      map['tema'] = Variable<String>(tema.value);
    }
    if (foto.present) {
      map['foto'] = Variable<String>(foto.value);
    }
    if (usaFoto.present) {
      map['usa_foto'] = Variable<bool>(usaFoto.value);
    }
    if (escolhidoEm.present) {
      map['escolhido_em'] = Variable<DateTime>(escolhidoEm.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('FundosDosPerfisCompanion(')
          ..write('atualizadoEm: $atualizadoEm, ')
          ..write('deletadoEm: $deletadoEm, ')
          ..write('perfilId: $perfilId, ')
          ..write('tema: $tema, ')
          ..write('foto: $foto, ')
          ..write('usaFoto: $usaFoto, ')
          ..write('escolhidoEm: $escolhidoEm, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$Banco extends GeneratedDatabase {
  _$Banco(QueryExecutor e) : super(e);
  $BancoManager get managers => $BancoManager(this);
  late final $FamiliasTable familias = $FamiliasTable(this);
  late final $ResponsaveisTable responsaveis = $ResponsaveisTable(this);
  late final $PerfisDeCriancaTable perfisDeCrianca = $PerfisDeCriancaTable(
    this,
  );
  late final $FontesTable fontes = $FontesTable(this);
  late final $VideosTable videos = $VideosTable(this);
  late final $VideosDaFamiliaTable videosDaFamilia = $VideosDaFamiliaTable(
    this,
  );
  late final $VideosDaFonteTable videosDaFonte = $VideosDaFonteTable(this);
  late final $ColecoesTable colecoes = $ColecoesTable(this);
  late final $ItensDaColecaoTable itensDaColecao = $ItensDaColecaoTable(this);
  late final $AcessosDoPerfilTable acessosDoPerfil = $AcessosDoPerfilTable(
    this,
  );
  late final $RegrasDeTempoTable regrasDeTempo = $RegrasDeTempoTable(this);
  late final $EventosDeReproducaoTable eventosDeReproducao =
      $EventosDeReproducaoTable(this);
  late final $ExtrasDeTempoTable extrasDeTempo = $ExtrasDeTempoTable(this);
  late final $UsosDeAppsTable usosDeApps = $UsosDeAppsTable(this);
  late final $RegistrosDeSyncTable registrosDeSync = $RegistrosDeSyncTable(
    this,
  );
  late final $ConfiguracaoLocalTable configuracaoLocal =
      $ConfiguracaoLocalTable(this);
  late final $TentativasDoPinTable tentativasDoPin = $TentativasDoPinTable(
    this,
  );
  late final $AjustesDoAparelhoTable ajustesDoAparelho =
      $AjustesDoAparelhoTable(this);
  late final $AppsLiberadosTable appsLiberados = $AppsLiberadosTable(this);
  late final $FundosDosPerfisTable fundosDosPerfis = $FundosDosPerfisTable(
    this,
  );
  late final Index idxEventosPerfilInicio = Index(
    'idx_eventos_perfil_inicio',
    'CREATE INDEX idx_eventos_perfil_inicio ON eventos_de_reproducao (perfil_id, iniciado_em)',
  );
  late final Index idxUsosDeAppsPerfilInicio = Index(
    'idx_usos_de_apps_perfil_inicio',
    'CREATE INDEX idx_usos_de_apps_perfil_inicio ON usos_de_apps (perfil_id, iniciado_em)',
  );
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    familias,
    responsaveis,
    perfisDeCrianca,
    fontes,
    videos,
    videosDaFamilia,
    videosDaFonte,
    colecoes,
    itensDaColecao,
    acessosDoPerfil,
    regrasDeTempo,
    eventosDeReproducao,
    extrasDeTempo,
    usosDeApps,
    registrosDeSync,
    configuracaoLocal,
    tentativasDoPin,
    ajustesDoAparelho,
    appsLiberados,
    fundosDosPerfis,
    idxEventosPerfilInicio,
    idxUsosDeAppsPerfilInicio,
  ];
}

typedef $$FamiliasTableCreateCompanionBuilder = FamiliasCompanion Function({
  required String id,
  Value<DateTime?> atualizadoEm,
  Value<DateTime?> deletadoEm,
  required String nome,
  required DateTime criadaEm,
  Value<int> rowid,
});
typedef $$FamiliasTableUpdateCompanionBuilder = FamiliasCompanion Function({
  Value<String> id,
  Value<DateTime?> atualizadoEm,
  Value<DateTime?> deletadoEm,
  Value<String> nome,
  Value<DateTime> criadaEm,
  Value<int> rowid,
});

final class $$FamiliasTableReferences
    extends BaseReferences<_$Banco, $FamiliasTable, Familia> {
  $$FamiliasTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$ResponsaveisTable, List<Responsavel>>
  _responsaveisRefsTable(_$Banco db) => MultiTypedResultKey.fromTable(
    db.responsaveis,
    aliasName: 'familias__id__responsaveis__familia_id',
  );

  $$ResponsaveisTableProcessedTableManager get responsaveisRefs {
    final manager = $$ResponsaveisTableTableManager(
      $_db,
      $_db.responsaveis,
    ).filter((f) => f.familiaId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_responsaveisRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$PerfisDeCriancaTable, List<PerfilDeCrianca>>
  _perfisDeCriancaRefsTable(_$Banco db) => MultiTypedResultKey.fromTable(
    db.perfisDeCrianca,
    aliasName: 'familias__id__perfis_de_crianca__familia_id',
  );

  $$PerfisDeCriancaTableProcessedTableManager get perfisDeCriancaRefs {
    final manager = $$PerfisDeCriancaTableTableManager(
      $_db,
      $_db.perfisDeCrianca,
    ).filter((f) => f.familiaId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _perfisDeCriancaRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$FontesTable, List<Fonte>> _fontesRefsTable(
    _$Banco db,
  ) => MultiTypedResultKey.fromTable(
    db.fontes,
    aliasName: 'familias__id__fontes__familia_id',
  );

  $$FontesTableProcessedTableManager get fontesRefs {
    final manager = $$FontesTableTableManager(
      $_db,
      $_db.fontes,
    ).filter((f) => f.familiaId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_fontesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$VideosDaFamiliaTable, List<VideoDaFamilia>>
  _videosDaFamiliaRefsTable(_$Banco db) => MultiTypedResultKey.fromTable(
    db.videosDaFamilia,
    aliasName: 'familias__id__videos_da_familia__familia_id',
  );

  $$VideosDaFamiliaTableProcessedTableManager get videosDaFamiliaRefs {
    final manager = $$VideosDaFamiliaTableTableManager(
      $_db,
      $_db.videosDaFamilia,
    ).filter((f) => f.familiaId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _videosDaFamiliaRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$ColecoesTable, List<Colecao>> _colecoesRefsTable(
    _$Banco db,
  ) => MultiTypedResultKey.fromTable(
    db.colecoes,
    aliasName: 'familias__id__colecoes__familia_id',
  );

  $$ColecoesTableProcessedTableManager get colecoesRefs {
    final manager = $$ColecoesTableTableManager(
      $_db,
      $_db.colecoes,
    ).filter((f) => f.familiaId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_colecoesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$FamiliasTableFilterComposer extends Composer<_$Banco, $FamiliasTable> {
  $$FamiliasTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get atualizadoEm => $composableBuilder(
    column: $table.atualizadoEm,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get deletadoEm => $composableBuilder(
    column: $table.deletadoEm,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nome => $composableBuilder(
    column: $table.nome,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get criadaEm => $composableBuilder(
    column: $table.criadaEm,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> responsaveisRefs(
    Expression<bool> Function($$ResponsaveisTableFilterComposer f) f,
  ) {
    final $$ResponsaveisTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.responsaveis,
      getReferencedColumn: (t) => t.familiaId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ResponsaveisTableFilterComposer(
            $db: $db,
            $table: $db.responsaveis,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> perfisDeCriancaRefs(
    Expression<bool> Function($$PerfisDeCriancaTableFilterComposer f) f,
  ) {
    final $$PerfisDeCriancaTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.perfisDeCrianca,
      getReferencedColumn: (t) => t.familiaId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PerfisDeCriancaTableFilterComposer(
            $db: $db,
            $table: $db.perfisDeCrianca,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> fontesRefs(
    Expression<bool> Function($$FontesTableFilterComposer f) f,
  ) {
    final $$FontesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.fontes,
      getReferencedColumn: (t) => t.familiaId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FontesTableFilterComposer(
            $db: $db,
            $table: $db.fontes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> videosDaFamiliaRefs(
    Expression<bool> Function($$VideosDaFamiliaTableFilterComposer f) f,
  ) {
    final $$VideosDaFamiliaTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.videosDaFamilia,
      getReferencedColumn: (t) => t.familiaId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$VideosDaFamiliaTableFilterComposer(
            $db: $db,
            $table: $db.videosDaFamilia,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> colecoesRefs(
    Expression<bool> Function($$ColecoesTableFilterComposer f) f,
  ) {
    final $$ColecoesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.colecoes,
      getReferencedColumn: (t) => t.familiaId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ColecoesTableFilterComposer(
            $db: $db,
            $table: $db.colecoes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$FamiliasTableOrderingComposer
    extends Composer<_$Banco, $FamiliasTable> {
  $$FamiliasTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get atualizadoEm => $composableBuilder(
    column: $table.atualizadoEm,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get deletadoEm => $composableBuilder(
    column: $table.deletadoEm,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nome => $composableBuilder(
    column: $table.nome,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get criadaEm => $composableBuilder(
    column: $table.criadaEm,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$FamiliasTableAnnotationComposer
    extends Composer<_$Banco, $FamiliasTable> {
  $$FamiliasTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get atualizadoEm => $composableBuilder(
    column: $table.atualizadoEm,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get deletadoEm => $composableBuilder(
    column: $table.deletadoEm,
    builder: (column) => column,
  );

  GeneratedColumn<String> get nome =>
      $composableBuilder(column: $table.nome, builder: (column) => column);

  GeneratedColumn<DateTime> get criadaEm =>
      $composableBuilder(column: $table.criadaEm, builder: (column) => column);

  Expression<T> responsaveisRefs<T extends Object>(
    Expression<T> Function($$ResponsaveisTableAnnotationComposer a) f,
  ) {
    final $$ResponsaveisTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.responsaveis,
      getReferencedColumn: (t) => t.familiaId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ResponsaveisTableAnnotationComposer(
            $db: $db,
            $table: $db.responsaveis,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> perfisDeCriancaRefs<T extends Object>(
    Expression<T> Function($$PerfisDeCriancaTableAnnotationComposer a) f,
  ) {
    final $$PerfisDeCriancaTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.perfisDeCrianca,
      getReferencedColumn: (t) => t.familiaId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PerfisDeCriancaTableAnnotationComposer(
            $db: $db,
            $table: $db.perfisDeCrianca,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> fontesRefs<T extends Object>(
    Expression<T> Function($$FontesTableAnnotationComposer a) f,
  ) {
    final $$FontesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.fontes,
      getReferencedColumn: (t) => t.familiaId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FontesTableAnnotationComposer(
            $db: $db,
            $table: $db.fontes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> videosDaFamiliaRefs<T extends Object>(
    Expression<T> Function($$VideosDaFamiliaTableAnnotationComposer a) f,
  ) {
    final $$VideosDaFamiliaTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.videosDaFamilia,
      getReferencedColumn: (t) => t.familiaId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$VideosDaFamiliaTableAnnotationComposer(
            $db: $db,
            $table: $db.videosDaFamilia,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> colecoesRefs<T extends Object>(
    Expression<T> Function($$ColecoesTableAnnotationComposer a) f,
  ) {
    final $$ColecoesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.colecoes,
      getReferencedColumn: (t) => t.familiaId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ColecoesTableAnnotationComposer(
            $db: $db,
            $table: $db.colecoes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$FamiliasTableTableManager
    extends
        RootTableManager<
          _$Banco,
          $FamiliasTable,
          Familia,
          $$FamiliasTableFilterComposer,
          $$FamiliasTableOrderingComposer,
          $$FamiliasTableAnnotationComposer,
          $$FamiliasTableCreateCompanionBuilder,
          $$FamiliasTableUpdateCompanionBuilder,
          (Familia, $$FamiliasTableReferences),
          Familia,
          PrefetchHooks Function({
            bool responsaveisRefs,
            bool perfisDeCriancaRefs,
            bool fontesRefs,
            bool videosDaFamiliaRefs,
            bool colecoesRefs,
          })
        > {
  $$FamiliasTableTableManager(_$Banco db, $FamiliasTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$FamiliasTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$FamiliasTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$FamiliasTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<DateTime?> atualizadoEm = const Value.absent(),
                Value<DateTime?> deletadoEm = const Value.absent(),
                Value<String> nome = const Value.absent(),
                Value<DateTime> criadaEm = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => FamiliasCompanion(
                id: id,
                atualizadoEm: atualizadoEm,
                deletadoEm: deletadoEm,
                nome: nome,
                criadaEm: criadaEm,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                Value<DateTime?> atualizadoEm = const Value.absent(),
                Value<DateTime?> deletadoEm = const Value.absent(),
                required String nome,
                required DateTime criadaEm,
                Value<int> rowid = const Value.absent(),
              }) => FamiliasCompanion.insert(
                id: id,
                atualizadoEm: atualizadoEm,
                deletadoEm: deletadoEm,
                nome: nome,
                criadaEm: criadaEm,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$FamiliasTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                responsaveisRefs = false,
                perfisDeCriancaRefs = false,
                fontesRefs = false,
                videosDaFamiliaRefs = false,
                colecoesRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (responsaveisRefs) db.responsaveis,
                    if (perfisDeCriancaRefs) db.perfisDeCrianca,
                    if (fontesRefs) db.fontes,
                    if (videosDaFamiliaRefs) db.videosDaFamilia,
                    if (colecoesRefs) db.colecoes,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (responsaveisRefs)
                        await $_getPrefetchedData<
                          Familia,
                          $FamiliasTable,
                          Responsavel
                        >(
                          currentTable: table,
                          referencedTable: $$FamiliasTableReferences
                              ._responsaveisRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$FamiliasTableReferences(
                                db,
                                table,
                                p0,
                              ).responsaveisRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.familiaId == item.id,
                              ),
                          typedResults: items,
                        ),
                      if (perfisDeCriancaRefs)
                        await $_getPrefetchedData<
                          Familia,
                          $FamiliasTable,
                          PerfilDeCrianca
                        >(
                          currentTable: table,
                          referencedTable: $$FamiliasTableReferences
                              ._perfisDeCriancaRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$FamiliasTableReferences(
                                db,
                                table,
                                p0,
                              ).perfisDeCriancaRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.familiaId == item.id,
                              ),
                          typedResults: items,
                        ),
                      if (fontesRefs)
                        await $_getPrefetchedData<
                          Familia,
                          $FamiliasTable,
                          Fonte
                        >(
                          currentTable: table,
                          referencedTable: $$FamiliasTableReferences
                              ._fontesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$FamiliasTableReferences(
                                db,
                                table,
                                p0,
                              ).fontesRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.familiaId == item.id,
                              ),
                          typedResults: items,
                        ),
                      if (videosDaFamiliaRefs)
                        await $_getPrefetchedData<
                          Familia,
                          $FamiliasTable,
                          VideoDaFamilia
                        >(
                          currentTable: table,
                          referencedTable: $$FamiliasTableReferences
                              ._videosDaFamiliaRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$FamiliasTableReferences(
                                db,
                                table,
                                p0,
                              ).videosDaFamiliaRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.familiaId == item.id,
                              ),
                          typedResults: items,
                        ),
                      if (colecoesRefs)
                        await $_getPrefetchedData<
                          Familia,
                          $FamiliasTable,
                          Colecao
                        >(
                          currentTable: table,
                          referencedTable: $$FamiliasTableReferences
                              ._colecoesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$FamiliasTableReferences(
                                db,
                                table,
                                p0,
                              ).colecoesRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.familiaId == item.id,
                              ),
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$FamiliasTableProcessedTableManager =
    ProcessedTableManager<
      _$Banco,
      $FamiliasTable,
      Familia,
      $$FamiliasTableFilterComposer,
      $$FamiliasTableOrderingComposer,
      $$FamiliasTableAnnotationComposer,
      $$FamiliasTableCreateCompanionBuilder,
      $$FamiliasTableUpdateCompanionBuilder,
      (Familia, $$FamiliasTableReferences),
      Familia,
      PrefetchHooks Function({
        bool responsaveisRefs,
        bool perfisDeCriancaRefs,
        bool fontesRefs,
        bool videosDaFamiliaRefs,
        bool colecoesRefs,
      })
    >;
typedef $$ResponsaveisTableCreateCompanionBuilder =
    ResponsaveisCompanion Function({
      required String id,
      Value<DateTime?> atualizadoEm,
      Value<DateTime?> deletadoEm,
      required String familiaId,
      required String email,
      required String senhaHash,
      Value<String?> pinHash,
      required DateTime criadoEm,
      Value<int> rowid,
    });
typedef $$ResponsaveisTableUpdateCompanionBuilder =
    ResponsaveisCompanion Function({
      Value<String> id,
      Value<DateTime?> atualizadoEm,
      Value<DateTime?> deletadoEm,
      Value<String> familiaId,
      Value<String> email,
      Value<String> senhaHash,
      Value<String?> pinHash,
      Value<DateTime> criadoEm,
      Value<int> rowid,
    });

final class $$ResponsaveisTableReferences
    extends BaseReferences<_$Banco, $ResponsaveisTable, Responsavel> {
  $$ResponsaveisTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $FamiliasTable _familiaIdTable(_$Banco db) =>
      db.familias.createAlias('responsaveis__familia_id__familias__id');

  $$FamiliasTableProcessedTableManager get familiaId {
    final $_column = $_itemColumn<String>('familia_id')!;

    final manager = $$FamiliasTableTableManager(
      $_db,
      $_db.familias,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_familiaIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$ResponsaveisTableFilterComposer
    extends Composer<_$Banco, $ResponsaveisTable> {
  $$ResponsaveisTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get atualizadoEm => $composableBuilder(
    column: $table.atualizadoEm,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get deletadoEm => $composableBuilder(
    column: $table.deletadoEm,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get email => $composableBuilder(
    column: $table.email,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get senhaHash => $composableBuilder(
    column: $table.senhaHash,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get pinHash => $composableBuilder(
    column: $table.pinHash,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get criadoEm => $composableBuilder(
    column: $table.criadoEm,
    builder: (column) => ColumnFilters(column),
  );

  $$FamiliasTableFilterComposer get familiaId {
    final $$FamiliasTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.familiaId,
      referencedTable: $db.familias,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FamiliasTableFilterComposer(
            $db: $db,
            $table: $db.familias,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ResponsaveisTableOrderingComposer
    extends Composer<_$Banco, $ResponsaveisTable> {
  $$ResponsaveisTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get atualizadoEm => $composableBuilder(
    column: $table.atualizadoEm,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get deletadoEm => $composableBuilder(
    column: $table.deletadoEm,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get email => $composableBuilder(
    column: $table.email,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get senhaHash => $composableBuilder(
    column: $table.senhaHash,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get pinHash => $composableBuilder(
    column: $table.pinHash,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get criadoEm => $composableBuilder(
    column: $table.criadoEm,
    builder: (column) => ColumnOrderings(column),
  );

  $$FamiliasTableOrderingComposer get familiaId {
    final $$FamiliasTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.familiaId,
      referencedTable: $db.familias,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FamiliasTableOrderingComposer(
            $db: $db,
            $table: $db.familias,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ResponsaveisTableAnnotationComposer
    extends Composer<_$Banco, $ResponsaveisTable> {
  $$ResponsaveisTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get atualizadoEm => $composableBuilder(
    column: $table.atualizadoEm,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get deletadoEm => $composableBuilder(
    column: $table.deletadoEm,
    builder: (column) => column,
  );

  GeneratedColumn<String> get email =>
      $composableBuilder(column: $table.email, builder: (column) => column);

  GeneratedColumn<String> get senhaHash =>
      $composableBuilder(column: $table.senhaHash, builder: (column) => column);

  GeneratedColumn<String> get pinHash =>
      $composableBuilder(column: $table.pinHash, builder: (column) => column);

  GeneratedColumn<DateTime> get criadoEm =>
      $composableBuilder(column: $table.criadoEm, builder: (column) => column);

  $$FamiliasTableAnnotationComposer get familiaId {
    final $$FamiliasTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.familiaId,
      referencedTable: $db.familias,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FamiliasTableAnnotationComposer(
            $db: $db,
            $table: $db.familias,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ResponsaveisTableTableManager
    extends
        RootTableManager<
          _$Banco,
          $ResponsaveisTable,
          Responsavel,
          $$ResponsaveisTableFilterComposer,
          $$ResponsaveisTableOrderingComposer,
          $$ResponsaveisTableAnnotationComposer,
          $$ResponsaveisTableCreateCompanionBuilder,
          $$ResponsaveisTableUpdateCompanionBuilder,
          (Responsavel, $$ResponsaveisTableReferences),
          Responsavel,
          PrefetchHooks Function({bool familiaId})
        > {
  $$ResponsaveisTableTableManager(_$Banco db, $ResponsaveisTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ResponsaveisTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ResponsaveisTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ResponsaveisTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<DateTime?> atualizadoEm = const Value.absent(),
                Value<DateTime?> deletadoEm = const Value.absent(),
                Value<String> familiaId = const Value.absent(),
                Value<String> email = const Value.absent(),
                Value<String> senhaHash = const Value.absent(),
                Value<String?> pinHash = const Value.absent(),
                Value<DateTime> criadoEm = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ResponsaveisCompanion(
                id: id,
                atualizadoEm: atualizadoEm,
                deletadoEm: deletadoEm,
                familiaId: familiaId,
                email: email,
                senhaHash: senhaHash,
                pinHash: pinHash,
                criadoEm: criadoEm,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                Value<DateTime?> atualizadoEm = const Value.absent(),
                Value<DateTime?> deletadoEm = const Value.absent(),
                required String familiaId,
                required String email,
                required String senhaHash,
                Value<String?> pinHash = const Value.absent(),
                required DateTime criadoEm,
                Value<int> rowid = const Value.absent(),
              }) => ResponsaveisCompanion.insert(
                id: id,
                atualizadoEm: atualizadoEm,
                deletadoEm: deletadoEm,
                familiaId: familiaId,
                email: email,
                senhaHash: senhaHash,
                pinHash: pinHash,
                criadoEm: criadoEm,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$ResponsaveisTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({familiaId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (familiaId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.familiaId,
                        referencedTable: $$ResponsaveisTableReferences
                            ._familiaIdTable(db),
                        referencedColumn: $$ResponsaveisTableReferences
                            ._familiaIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$ResponsaveisTableProcessedTableManager =
    ProcessedTableManager<
      _$Banco,
      $ResponsaveisTable,
      Responsavel,
      $$ResponsaveisTableFilterComposer,
      $$ResponsaveisTableOrderingComposer,
      $$ResponsaveisTableAnnotationComposer,
      $$ResponsaveisTableCreateCompanionBuilder,
      $$ResponsaveisTableUpdateCompanionBuilder,
      (Responsavel, $$ResponsaveisTableReferences),
      Responsavel,
      PrefetchHooks Function({bool familiaId})
    >;
typedef $$PerfisDeCriancaTableCreateCompanionBuilder =
    PerfisDeCriancaCompanion Function({
      required String id,
      Value<DateTime?> atualizadoEm,
      Value<DateTime?> deletadoEm,
      required String familiaId,
      required String nome,
      Value<String?> avatar,
      Value<String?> corTema,
      Value<bool> ativo,
      Value<int> rowid,
    });
typedef $$PerfisDeCriancaTableUpdateCompanionBuilder =
    PerfisDeCriancaCompanion Function({
      Value<String> id,
      Value<DateTime?> atualizadoEm,
      Value<DateTime?> deletadoEm,
      Value<String> familiaId,
      Value<String> nome,
      Value<String?> avatar,
      Value<String?> corTema,
      Value<bool> ativo,
      Value<int> rowid,
    });

final class $$PerfisDeCriancaTableReferences
    extends BaseReferences<_$Banco, $PerfisDeCriancaTable, PerfilDeCrianca> {
  $$PerfisDeCriancaTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $FamiliasTable _familiaIdTable(_$Banco db) =>
      db.familias.createAlias('perfis_de_crianca__familia_id__familias__id');

  $$FamiliasTableProcessedTableManager get familiaId {
    final $_column = $_itemColumn<String>('familia_id')!;

    final manager = $$FamiliasTableTableManager(
      $_db,
      $_db.familias,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_familiaIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$AcessosDoPerfilTable, List<AcessoDoPerfil>>
  _acessosDoPerfilRefsTable(_$Banco db) => MultiTypedResultKey.fromTable(
    db.acessosDoPerfil,
    aliasName: 'perfis_de_crianca__id__acessos_do_perfil__perfil_id',
  );

  $$AcessosDoPerfilTableProcessedTableManager get acessosDoPerfilRefs {
    final manager = $$AcessosDoPerfilTableTableManager(
      $_db,
      $_db.acessosDoPerfil,
    ).filter((f) => f.perfilId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _acessosDoPerfilRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$RegrasDeTempoTable, List<RegraDeTempo>>
  _regrasDeTempoRefsTable(_$Banco db) => MultiTypedResultKey.fromTable(
    db.regrasDeTempo,
    aliasName: 'perfis_de_crianca__id__regras_de_tempo__perfil_id',
  );

  $$RegrasDeTempoTableProcessedTableManager get regrasDeTempoRefs {
    final manager = $$RegrasDeTempoTableTableManager(
      $_db,
      $_db.regrasDeTempo,
    ).filter((f) => f.perfilId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_regrasDeTempoRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<
    $EventosDeReproducaoTable,
    List<EventoDeReproducao>
  >
  _eventosDeReproducaoRefsTable(_$Banco db) => MultiTypedResultKey.fromTable(
    db.eventosDeReproducao,
    aliasName: 'perfis_de_crianca__id__eventos_de_reproducao__perfil_id',
  );

  $$EventosDeReproducaoTableProcessedTableManager get eventosDeReproducaoRefs {
    final manager = $$EventosDeReproducaoTableTableManager(
      $_db,
      $_db.eventosDeReproducao,
    ).filter((f) => f.perfilId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _eventosDeReproducaoRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$ExtrasDeTempoTable, List<ExtraDeTempo>>
  _extrasDeTempoRefsTable(_$Banco db) => MultiTypedResultKey.fromTable(
    db.extrasDeTempo,
    aliasName: 'perfis_de_crianca__id__extras_de_tempo__perfil_id',
  );

  $$ExtrasDeTempoTableProcessedTableManager get extrasDeTempoRefs {
    final manager = $$ExtrasDeTempoTableTableManager(
      $_db,
      $_db.extrasDeTempo,
    ).filter((f) => f.perfilId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_extrasDeTempoRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$UsosDeAppsTable, List<UsoDeApp>>
  _usosDeAppsRefsTable(_$Banco db) => MultiTypedResultKey.fromTable(
    db.usosDeApps,
    aliasName: 'perfis_de_crianca__id__usos_de_apps__perfil_id',
  );

  $$UsosDeAppsTableProcessedTableManager get usosDeAppsRefs {
    final manager = $$UsosDeAppsTableTableManager(
      $_db,
      $_db.usosDeApps,
    ).filter((f) => f.perfilId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_usosDeAppsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$AppsLiberadosTable, List<AppLiberado>>
  _appsLiberadosRefsTable(_$Banco db) => MultiTypedResultKey.fromTable(
    db.appsLiberados,
    aliasName: 'perfis_de_crianca__id__apps_liberados__perfil_id',
  );

  $$AppsLiberadosTableProcessedTableManager get appsLiberadosRefs {
    final manager = $$AppsLiberadosTableTableManager(
      $_db,
      $_db.appsLiberados,
    ).filter((f) => f.perfilId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_appsLiberadosRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$FundosDosPerfisTable, List<FundoDoPerfil>>
  _fundosDosPerfisRefsTable(_$Banco db) => MultiTypedResultKey.fromTable(
    db.fundosDosPerfis,
    aliasName: 'perfis_de_crianca__id__fundos_dos_perfis__perfil_id',
  );

  $$FundosDosPerfisTableProcessedTableManager get fundosDosPerfisRefs {
    final manager = $$FundosDosPerfisTableTableManager(
      $_db,
      $_db.fundosDosPerfis,
    ).filter((f) => f.perfilId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _fundosDosPerfisRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$PerfisDeCriancaTableFilterComposer
    extends Composer<_$Banco, $PerfisDeCriancaTable> {
  $$PerfisDeCriancaTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get atualizadoEm => $composableBuilder(
    column: $table.atualizadoEm,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get deletadoEm => $composableBuilder(
    column: $table.deletadoEm,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nome => $composableBuilder(
    column: $table.nome,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get avatar => $composableBuilder(
    column: $table.avatar,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get corTema => $composableBuilder(
    column: $table.corTema,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get ativo => $composableBuilder(
    column: $table.ativo,
    builder: (column) => ColumnFilters(column),
  );

  $$FamiliasTableFilterComposer get familiaId {
    final $$FamiliasTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.familiaId,
      referencedTable: $db.familias,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FamiliasTableFilterComposer(
            $db: $db,
            $table: $db.familias,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> acessosDoPerfilRefs(
    Expression<bool> Function($$AcessosDoPerfilTableFilterComposer f) f,
  ) {
    final $$AcessosDoPerfilTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.acessosDoPerfil,
      getReferencedColumn: (t) => t.perfilId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AcessosDoPerfilTableFilterComposer(
            $db: $db,
            $table: $db.acessosDoPerfil,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> regrasDeTempoRefs(
    Expression<bool> Function($$RegrasDeTempoTableFilterComposer f) f,
  ) {
    final $$RegrasDeTempoTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.regrasDeTempo,
      getReferencedColumn: (t) => t.perfilId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RegrasDeTempoTableFilterComposer(
            $db: $db,
            $table: $db.regrasDeTempo,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> eventosDeReproducaoRefs(
    Expression<bool> Function($$EventosDeReproducaoTableFilterComposer f) f,
  ) {
    final $$EventosDeReproducaoTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.eventosDeReproducao,
      getReferencedColumn: (t) => t.perfilId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$EventosDeReproducaoTableFilterComposer(
            $db: $db,
            $table: $db.eventosDeReproducao,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> extrasDeTempoRefs(
    Expression<bool> Function($$ExtrasDeTempoTableFilterComposer f) f,
  ) {
    final $$ExtrasDeTempoTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.extrasDeTempo,
      getReferencedColumn: (t) => t.perfilId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ExtrasDeTempoTableFilterComposer(
            $db: $db,
            $table: $db.extrasDeTempo,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> usosDeAppsRefs(
    Expression<bool> Function($$UsosDeAppsTableFilterComposer f) f,
  ) {
    final $$UsosDeAppsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.usosDeApps,
      getReferencedColumn: (t) => t.perfilId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$UsosDeAppsTableFilterComposer(
            $db: $db,
            $table: $db.usosDeApps,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> appsLiberadosRefs(
    Expression<bool> Function($$AppsLiberadosTableFilterComposer f) f,
  ) {
    final $$AppsLiberadosTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.appsLiberados,
      getReferencedColumn: (t) => t.perfilId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AppsLiberadosTableFilterComposer(
            $db: $db,
            $table: $db.appsLiberados,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> fundosDosPerfisRefs(
    Expression<bool> Function($$FundosDosPerfisTableFilterComposer f) f,
  ) {
    final $$FundosDosPerfisTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.fundosDosPerfis,
      getReferencedColumn: (t) => t.perfilId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FundosDosPerfisTableFilterComposer(
            $db: $db,
            $table: $db.fundosDosPerfis,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$PerfisDeCriancaTableOrderingComposer
    extends Composer<_$Banco, $PerfisDeCriancaTable> {
  $$PerfisDeCriancaTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get atualizadoEm => $composableBuilder(
    column: $table.atualizadoEm,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get deletadoEm => $composableBuilder(
    column: $table.deletadoEm,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nome => $composableBuilder(
    column: $table.nome,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get avatar => $composableBuilder(
    column: $table.avatar,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get corTema => $composableBuilder(
    column: $table.corTema,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get ativo => $composableBuilder(
    column: $table.ativo,
    builder: (column) => ColumnOrderings(column),
  );

  $$FamiliasTableOrderingComposer get familiaId {
    final $$FamiliasTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.familiaId,
      referencedTable: $db.familias,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FamiliasTableOrderingComposer(
            $db: $db,
            $table: $db.familias,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PerfisDeCriancaTableAnnotationComposer
    extends Composer<_$Banco, $PerfisDeCriancaTable> {
  $$PerfisDeCriancaTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get atualizadoEm => $composableBuilder(
    column: $table.atualizadoEm,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get deletadoEm => $composableBuilder(
    column: $table.deletadoEm,
    builder: (column) => column,
  );

  GeneratedColumn<String> get nome =>
      $composableBuilder(column: $table.nome, builder: (column) => column);

  GeneratedColumn<String> get avatar =>
      $composableBuilder(column: $table.avatar, builder: (column) => column);

  GeneratedColumn<String> get corTema =>
      $composableBuilder(column: $table.corTema, builder: (column) => column);

  GeneratedColumn<bool> get ativo =>
      $composableBuilder(column: $table.ativo, builder: (column) => column);

  $$FamiliasTableAnnotationComposer get familiaId {
    final $$FamiliasTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.familiaId,
      referencedTable: $db.familias,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FamiliasTableAnnotationComposer(
            $db: $db,
            $table: $db.familias,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> acessosDoPerfilRefs<T extends Object>(
    Expression<T> Function($$AcessosDoPerfilTableAnnotationComposer a) f,
  ) {
    final $$AcessosDoPerfilTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.acessosDoPerfil,
      getReferencedColumn: (t) => t.perfilId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AcessosDoPerfilTableAnnotationComposer(
            $db: $db,
            $table: $db.acessosDoPerfil,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> regrasDeTempoRefs<T extends Object>(
    Expression<T> Function($$RegrasDeTempoTableAnnotationComposer a) f,
  ) {
    final $$RegrasDeTempoTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.regrasDeTempo,
      getReferencedColumn: (t) => t.perfilId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RegrasDeTempoTableAnnotationComposer(
            $db: $db,
            $table: $db.regrasDeTempo,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> eventosDeReproducaoRefs<T extends Object>(
    Expression<T> Function($$EventosDeReproducaoTableAnnotationComposer a) f,
  ) {
    final $$EventosDeReproducaoTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.eventosDeReproducao,
          getReferencedColumn: (t) => t.perfilId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$EventosDeReproducaoTableAnnotationComposer(
                $db: $db,
                $table: $db.eventosDeReproducao,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<T> extrasDeTempoRefs<T extends Object>(
    Expression<T> Function($$ExtrasDeTempoTableAnnotationComposer a) f,
  ) {
    final $$ExtrasDeTempoTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.extrasDeTempo,
      getReferencedColumn: (t) => t.perfilId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ExtrasDeTempoTableAnnotationComposer(
            $db: $db,
            $table: $db.extrasDeTempo,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> usosDeAppsRefs<T extends Object>(
    Expression<T> Function($$UsosDeAppsTableAnnotationComposer a) f,
  ) {
    final $$UsosDeAppsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.usosDeApps,
      getReferencedColumn: (t) => t.perfilId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$UsosDeAppsTableAnnotationComposer(
            $db: $db,
            $table: $db.usosDeApps,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> appsLiberadosRefs<T extends Object>(
    Expression<T> Function($$AppsLiberadosTableAnnotationComposer a) f,
  ) {
    final $$AppsLiberadosTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.appsLiberados,
      getReferencedColumn: (t) => t.perfilId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AppsLiberadosTableAnnotationComposer(
            $db: $db,
            $table: $db.appsLiberados,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> fundosDosPerfisRefs<T extends Object>(
    Expression<T> Function($$FundosDosPerfisTableAnnotationComposer a) f,
  ) {
    final $$FundosDosPerfisTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.fundosDosPerfis,
      getReferencedColumn: (t) => t.perfilId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FundosDosPerfisTableAnnotationComposer(
            $db: $db,
            $table: $db.fundosDosPerfis,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$PerfisDeCriancaTableTableManager
    extends
        RootTableManager<
          _$Banco,
          $PerfisDeCriancaTable,
          PerfilDeCrianca,
          $$PerfisDeCriancaTableFilterComposer,
          $$PerfisDeCriancaTableOrderingComposer,
          $$PerfisDeCriancaTableAnnotationComposer,
          $$PerfisDeCriancaTableCreateCompanionBuilder,
          $$PerfisDeCriancaTableUpdateCompanionBuilder,
          (PerfilDeCrianca, $$PerfisDeCriancaTableReferences),
          PerfilDeCrianca,
          PrefetchHooks Function({
            bool familiaId,
            bool acessosDoPerfilRefs,
            bool regrasDeTempoRefs,
            bool eventosDeReproducaoRefs,
            bool extrasDeTempoRefs,
            bool usosDeAppsRefs,
            bool appsLiberadosRefs,
            bool fundosDosPerfisRefs,
          })
        > {
  $$PerfisDeCriancaTableTableManager(_$Banco db, $PerfisDeCriancaTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PerfisDeCriancaTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PerfisDeCriancaTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PerfisDeCriancaTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<DateTime?> atualizadoEm = const Value.absent(),
                Value<DateTime?> deletadoEm = const Value.absent(),
                Value<String> familiaId = const Value.absent(),
                Value<String> nome = const Value.absent(),
                Value<String?> avatar = const Value.absent(),
                Value<String?> corTema = const Value.absent(),
                Value<bool> ativo = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PerfisDeCriancaCompanion(
                id: id,
                atualizadoEm: atualizadoEm,
                deletadoEm: deletadoEm,
                familiaId: familiaId,
                nome: nome,
                avatar: avatar,
                corTema: corTema,
                ativo: ativo,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                Value<DateTime?> atualizadoEm = const Value.absent(),
                Value<DateTime?> deletadoEm = const Value.absent(),
                required String familiaId,
                required String nome,
                Value<String?> avatar = const Value.absent(),
                Value<String?> corTema = const Value.absent(),
                Value<bool> ativo = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PerfisDeCriancaCompanion.insert(
                id: id,
                atualizadoEm: atualizadoEm,
                deletadoEm: deletadoEm,
                familiaId: familiaId,
                nome: nome,
                avatar: avatar,
                corTema: corTema,
                ativo: ativo,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$PerfisDeCriancaTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                familiaId = false,
                acessosDoPerfilRefs = false,
                regrasDeTempoRefs = false,
                eventosDeReproducaoRefs = false,
                extrasDeTempoRefs = false,
                usosDeAppsRefs = false,
                appsLiberadosRefs = false,
                fundosDosPerfisRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (acessosDoPerfilRefs) db.acessosDoPerfil,
                    if (regrasDeTempoRefs) db.regrasDeTempo,
                    if (eventosDeReproducaoRefs) db.eventosDeReproducao,
                    if (extrasDeTempoRefs) db.extrasDeTempo,
                    if (usosDeAppsRefs) db.usosDeApps,
                    if (appsLiberadosRefs) db.appsLiberados,
                    if (fundosDosPerfisRefs) db.fundosDosPerfis,
                  ],
                  addJoins:
                      <
                        T extends TableManagerState<
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic
                        >
                      >(state) {
                        if (familiaId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.familiaId,
                            referencedTable: $$PerfisDeCriancaTableReferences
                                ._familiaIdTable(db),
                            referencedColumn: $$PerfisDeCriancaTableReferences
                                ._familiaIdTable(db)
                                .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (acessosDoPerfilRefs)
                        await $_getPrefetchedData<
                          PerfilDeCrianca,
                          $PerfisDeCriancaTable,
                          AcessoDoPerfil
                        >(
                          currentTable: table,
                          referencedTable: $$PerfisDeCriancaTableReferences
                              ._acessosDoPerfilRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$PerfisDeCriancaTableReferences(
                                db,
                                table,
                                p0,
                              ).acessosDoPerfilRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.perfilId == item.id,
                              ),
                          typedResults: items,
                        ),
                      if (regrasDeTempoRefs)
                        await $_getPrefetchedData<
                          PerfilDeCrianca,
                          $PerfisDeCriancaTable,
                          RegraDeTempo
                        >(
                          currentTable: table,
                          referencedTable: $$PerfisDeCriancaTableReferences
                              ._regrasDeTempoRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$PerfisDeCriancaTableReferences(
                                db,
                                table,
                                p0,
                              ).regrasDeTempoRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.perfilId == item.id,
                              ),
                          typedResults: items,
                        ),
                      if (eventosDeReproducaoRefs)
                        await $_getPrefetchedData<
                          PerfilDeCrianca,
                          $PerfisDeCriancaTable,
                          EventoDeReproducao
                        >(
                          currentTable: table,
                          referencedTable: $$PerfisDeCriancaTableReferences
                              ._eventosDeReproducaoRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$PerfisDeCriancaTableReferences(
                                db,
                                table,
                                p0,
                              ).eventosDeReproducaoRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.perfilId == item.id,
                              ),
                          typedResults: items,
                        ),
                      if (extrasDeTempoRefs)
                        await $_getPrefetchedData<
                          PerfilDeCrianca,
                          $PerfisDeCriancaTable,
                          ExtraDeTempo
                        >(
                          currentTable: table,
                          referencedTable: $$PerfisDeCriancaTableReferences
                              ._extrasDeTempoRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$PerfisDeCriancaTableReferences(
                                db,
                                table,
                                p0,
                              ).extrasDeTempoRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.perfilId == item.id,
                              ),
                          typedResults: items,
                        ),
                      if (usosDeAppsRefs)
                        await $_getPrefetchedData<
                          PerfilDeCrianca,
                          $PerfisDeCriancaTable,
                          UsoDeApp
                        >(
                          currentTable: table,
                          referencedTable: $$PerfisDeCriancaTableReferences
                              ._usosDeAppsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$PerfisDeCriancaTableReferences(
                                db,
                                table,
                                p0,
                              ).usosDeAppsRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.perfilId == item.id,
                              ),
                          typedResults: items,
                        ),
                      if (appsLiberadosRefs)
                        await $_getPrefetchedData<
                          PerfilDeCrianca,
                          $PerfisDeCriancaTable,
                          AppLiberado
                        >(
                          currentTable: table,
                          referencedTable: $$PerfisDeCriancaTableReferences
                              ._appsLiberadosRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$PerfisDeCriancaTableReferences(
                                db,
                                table,
                                p0,
                              ).appsLiberadosRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.perfilId == item.id,
                              ),
                          typedResults: items,
                        ),
                      if (fundosDosPerfisRefs)
                        await $_getPrefetchedData<
                          PerfilDeCrianca,
                          $PerfisDeCriancaTable,
                          FundoDoPerfil
                        >(
                          currentTable: table,
                          referencedTable: $$PerfisDeCriancaTableReferences
                              ._fundosDosPerfisRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$PerfisDeCriancaTableReferences(
                                db,
                                table,
                                p0,
                              ).fundosDosPerfisRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.perfilId == item.id,
                              ),
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$PerfisDeCriancaTableProcessedTableManager =
    ProcessedTableManager<
      _$Banco,
      $PerfisDeCriancaTable,
      PerfilDeCrianca,
      $$PerfisDeCriancaTableFilterComposer,
      $$PerfisDeCriancaTableOrderingComposer,
      $$PerfisDeCriancaTableAnnotationComposer,
      $$PerfisDeCriancaTableCreateCompanionBuilder,
      $$PerfisDeCriancaTableUpdateCompanionBuilder,
      (PerfilDeCrianca, $$PerfisDeCriancaTableReferences),
      PerfilDeCrianca,
      PrefetchHooks Function({
        bool familiaId,
        bool acessosDoPerfilRefs,
        bool regrasDeTempoRefs,
        bool eventosDeReproducaoRefs,
        bool extrasDeTempoRefs,
        bool usosDeAppsRefs,
        bool appsLiberadosRefs,
        bool fundosDosPerfisRefs,
      })
    >;
typedef $$FontesTableCreateCompanionBuilder = FontesCompanion Function({
  required String id,
  Value<DateTime?> atualizadoEm,
  Value<DateTime?> deletadoEm,
  required String familiaId,
  required TipoDeFonte tipo,
  required String youtubeId,
  required String urlOriginal,
  Value<String?> titulo,
  Value<String?> thumbUrl,
  Value<bool> autoAprovar,
  Value<bool> ativo,
  Value<DateTime?> ultimoSyncEm,
  Value<String?> rssEtag,
  required DateTime criadoEm,
  Value<int> rowid,
});
typedef $$FontesTableUpdateCompanionBuilder = FontesCompanion Function({
  Value<String> id,
  Value<DateTime?> atualizadoEm,
  Value<DateTime?> deletadoEm,
  Value<String> familiaId,
  Value<TipoDeFonte> tipo,
  Value<String> youtubeId,
  Value<String> urlOriginal,
  Value<String?> titulo,
  Value<String?> thumbUrl,
  Value<bool> autoAprovar,
  Value<bool> ativo,
  Value<DateTime?> ultimoSyncEm,
  Value<String?> rssEtag,
  Value<DateTime> criadoEm,
  Value<int> rowid,
});

final class $$FontesTableReferences
    extends BaseReferences<_$Banco, $FontesTable, Fonte> {
  $$FontesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $FamiliasTable _familiaIdTable(_$Banco db) =>
      db.familias.createAlias('fontes__familia_id__familias__id');

  $$FamiliasTableProcessedTableManager get familiaId {
    final $_column = $_itemColumn<String>('familia_id')!;

    final manager = $$FamiliasTableTableManager(
      $_db,
      $_db.familias,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_familiaIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$VideosDaFamiliaTable, List<VideoDaFamilia>>
  _videosDaFamiliaRefsTable(_$Banco db) => MultiTypedResultKey.fromTable(
    db.videosDaFamilia,
    aliasName: 'fontes__id__videos_da_familia__origem_fonte_id',
  );

  $$VideosDaFamiliaTableProcessedTableManager get videosDaFamiliaRefs {
    final manager = $$VideosDaFamiliaTableTableManager(
      $_db,
      $_db.videosDaFamilia,
    ).filter((f) => f.origemFonteId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _videosDaFamiliaRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$VideosDaFonteTable, List<VideoDaFonte>>
  _videosDaFonteRefsTable(_$Banco db) => MultiTypedResultKey.fromTable(
    db.videosDaFonte,
    aliasName: 'fontes__id__videos_da_fonte__fonte_id',
  );

  $$VideosDaFonteTableProcessedTableManager get videosDaFonteRefs {
    final manager = $$VideosDaFonteTableTableManager(
      $_db,
      $_db.videosDaFonte,
    ).filter((f) => f.fonteId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_videosDaFonteRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$RegistrosDeSyncTable, List<RegistroDeSync>>
  _registrosDeSyncRefsTable(_$Banco db) => MultiTypedResultKey.fromTable(
    db.registrosDeSync,
    aliasName: 'fontes__id__registros_de_sync__fonte_id',
  );

  $$RegistrosDeSyncTableProcessedTableManager get registrosDeSyncRefs {
    final manager = $$RegistrosDeSyncTableTableManager(
      $_db,
      $_db.registrosDeSync,
    ).filter((f) => f.fonteId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _registrosDeSyncRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$FontesTableFilterComposer extends Composer<_$Banco, $FontesTable> {
  $$FontesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get atualizadoEm => $composableBuilder(
    column: $table.atualizadoEm,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get deletadoEm => $composableBuilder(
    column: $table.deletadoEm,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<TipoDeFonte, TipoDeFonte, String> get tipo =>
      $composableBuilder(
        column: $table.tipo,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<String> get youtubeId => $composableBuilder(
    column: $table.youtubeId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get urlOriginal => $composableBuilder(
    column: $table.urlOriginal,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get titulo => $composableBuilder(
    column: $table.titulo,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get thumbUrl => $composableBuilder(
    column: $table.thumbUrl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get autoAprovar => $composableBuilder(
    column: $table.autoAprovar,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get ativo => $composableBuilder(
    column: $table.ativo,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get ultimoSyncEm => $composableBuilder(
    column: $table.ultimoSyncEm,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get rssEtag => $composableBuilder(
    column: $table.rssEtag,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get criadoEm => $composableBuilder(
    column: $table.criadoEm,
    builder: (column) => ColumnFilters(column),
  );

  $$FamiliasTableFilterComposer get familiaId {
    final $$FamiliasTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.familiaId,
      referencedTable: $db.familias,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FamiliasTableFilterComposer(
            $db: $db,
            $table: $db.familias,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> videosDaFamiliaRefs(
    Expression<bool> Function($$VideosDaFamiliaTableFilterComposer f) f,
  ) {
    final $$VideosDaFamiliaTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.videosDaFamilia,
      getReferencedColumn: (t) => t.origemFonteId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$VideosDaFamiliaTableFilterComposer(
            $db: $db,
            $table: $db.videosDaFamilia,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> videosDaFonteRefs(
    Expression<bool> Function($$VideosDaFonteTableFilterComposer f) f,
  ) {
    final $$VideosDaFonteTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.videosDaFonte,
      getReferencedColumn: (t) => t.fonteId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$VideosDaFonteTableFilterComposer(
            $db: $db,
            $table: $db.videosDaFonte,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> registrosDeSyncRefs(
    Expression<bool> Function($$RegistrosDeSyncTableFilterComposer f) f,
  ) {
    final $$RegistrosDeSyncTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.registrosDeSync,
      getReferencedColumn: (t) => t.fonteId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RegistrosDeSyncTableFilterComposer(
            $db: $db,
            $table: $db.registrosDeSync,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$FontesTableOrderingComposer extends Composer<_$Banco, $FontesTable> {
  $$FontesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get atualizadoEm => $composableBuilder(
    column: $table.atualizadoEm,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get deletadoEm => $composableBuilder(
    column: $table.deletadoEm,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get tipo => $composableBuilder(
    column: $table.tipo,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get youtubeId => $composableBuilder(
    column: $table.youtubeId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get urlOriginal => $composableBuilder(
    column: $table.urlOriginal,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get titulo => $composableBuilder(
    column: $table.titulo,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get thumbUrl => $composableBuilder(
    column: $table.thumbUrl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get autoAprovar => $composableBuilder(
    column: $table.autoAprovar,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get ativo => $composableBuilder(
    column: $table.ativo,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get ultimoSyncEm => $composableBuilder(
    column: $table.ultimoSyncEm,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get rssEtag => $composableBuilder(
    column: $table.rssEtag,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get criadoEm => $composableBuilder(
    column: $table.criadoEm,
    builder: (column) => ColumnOrderings(column),
  );

  $$FamiliasTableOrderingComposer get familiaId {
    final $$FamiliasTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.familiaId,
      referencedTable: $db.familias,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FamiliasTableOrderingComposer(
            $db: $db,
            $table: $db.familias,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$FontesTableAnnotationComposer extends Composer<_$Banco, $FontesTable> {
  $$FontesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get atualizadoEm => $composableBuilder(
    column: $table.atualizadoEm,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get deletadoEm => $composableBuilder(
    column: $table.deletadoEm,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<TipoDeFonte, String> get tipo =>
      $composableBuilder(column: $table.tipo, builder: (column) => column);

  GeneratedColumn<String> get youtubeId =>
      $composableBuilder(column: $table.youtubeId, builder: (column) => column);

  GeneratedColumn<String> get urlOriginal => $composableBuilder(
    column: $table.urlOriginal,
    builder: (column) => column,
  );

  GeneratedColumn<String> get titulo =>
      $composableBuilder(column: $table.titulo, builder: (column) => column);

  GeneratedColumn<String> get thumbUrl =>
      $composableBuilder(column: $table.thumbUrl, builder: (column) => column);

  GeneratedColumn<bool> get autoAprovar => $composableBuilder(
    column: $table.autoAprovar,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get ativo =>
      $composableBuilder(column: $table.ativo, builder: (column) => column);

  GeneratedColumn<DateTime> get ultimoSyncEm => $composableBuilder(
    column: $table.ultimoSyncEm,
    builder: (column) => column,
  );

  GeneratedColumn<String> get rssEtag =>
      $composableBuilder(column: $table.rssEtag, builder: (column) => column);

  GeneratedColumn<DateTime> get criadoEm =>
      $composableBuilder(column: $table.criadoEm, builder: (column) => column);

  $$FamiliasTableAnnotationComposer get familiaId {
    final $$FamiliasTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.familiaId,
      referencedTable: $db.familias,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FamiliasTableAnnotationComposer(
            $db: $db,
            $table: $db.familias,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> videosDaFamiliaRefs<T extends Object>(
    Expression<T> Function($$VideosDaFamiliaTableAnnotationComposer a) f,
  ) {
    final $$VideosDaFamiliaTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.videosDaFamilia,
      getReferencedColumn: (t) => t.origemFonteId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$VideosDaFamiliaTableAnnotationComposer(
            $db: $db,
            $table: $db.videosDaFamilia,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> videosDaFonteRefs<T extends Object>(
    Expression<T> Function($$VideosDaFonteTableAnnotationComposer a) f,
  ) {
    final $$VideosDaFonteTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.videosDaFonte,
      getReferencedColumn: (t) => t.fonteId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$VideosDaFonteTableAnnotationComposer(
            $db: $db,
            $table: $db.videosDaFonte,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> registrosDeSyncRefs<T extends Object>(
    Expression<T> Function($$RegistrosDeSyncTableAnnotationComposer a) f,
  ) {
    final $$RegistrosDeSyncTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.registrosDeSync,
      getReferencedColumn: (t) => t.fonteId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RegistrosDeSyncTableAnnotationComposer(
            $db: $db,
            $table: $db.registrosDeSync,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$FontesTableTableManager
    extends
        RootTableManager<
          _$Banco,
          $FontesTable,
          Fonte,
          $$FontesTableFilterComposer,
          $$FontesTableOrderingComposer,
          $$FontesTableAnnotationComposer,
          $$FontesTableCreateCompanionBuilder,
          $$FontesTableUpdateCompanionBuilder,
          (Fonte, $$FontesTableReferences),
          Fonte,
          PrefetchHooks Function({
            bool familiaId,
            bool videosDaFamiliaRefs,
            bool videosDaFonteRefs,
            bool registrosDeSyncRefs,
          })
        > {
  $$FontesTableTableManager(_$Banco db, $FontesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$FontesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$FontesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$FontesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<DateTime?> atualizadoEm = const Value.absent(),
                Value<DateTime?> deletadoEm = const Value.absent(),
                Value<String> familiaId = const Value.absent(),
                Value<TipoDeFonte> tipo = const Value.absent(),
                Value<String> youtubeId = const Value.absent(),
                Value<String> urlOriginal = const Value.absent(),
                Value<String?> titulo = const Value.absent(),
                Value<String?> thumbUrl = const Value.absent(),
                Value<bool> autoAprovar = const Value.absent(),
                Value<bool> ativo = const Value.absent(),
                Value<DateTime?> ultimoSyncEm = const Value.absent(),
                Value<String?> rssEtag = const Value.absent(),
                Value<DateTime> criadoEm = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => FontesCompanion(
                id: id,
                atualizadoEm: atualizadoEm,
                deletadoEm: deletadoEm,
                familiaId: familiaId,
                tipo: tipo,
                youtubeId: youtubeId,
                urlOriginal: urlOriginal,
                titulo: titulo,
                thumbUrl: thumbUrl,
                autoAprovar: autoAprovar,
                ativo: ativo,
                ultimoSyncEm: ultimoSyncEm,
                rssEtag: rssEtag,
                criadoEm: criadoEm,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                Value<DateTime?> atualizadoEm = const Value.absent(),
                Value<DateTime?> deletadoEm = const Value.absent(),
                required String familiaId,
                required TipoDeFonte tipo,
                required String youtubeId,
                required String urlOriginal,
                Value<String?> titulo = const Value.absent(),
                Value<String?> thumbUrl = const Value.absent(),
                Value<bool> autoAprovar = const Value.absent(),
                Value<bool> ativo = const Value.absent(),
                Value<DateTime?> ultimoSyncEm = const Value.absent(),
                Value<String?> rssEtag = const Value.absent(),
                required DateTime criadoEm,
                Value<int> rowid = const Value.absent(),
              }) => FontesCompanion.insert(
                id: id,
                atualizadoEm: atualizadoEm,
                deletadoEm: deletadoEm,
                familiaId: familiaId,
                tipo: tipo,
                youtubeId: youtubeId,
                urlOriginal: urlOriginal,
                titulo: titulo,
                thumbUrl: thumbUrl,
                autoAprovar: autoAprovar,
                ativo: ativo,
                ultimoSyncEm: ultimoSyncEm,
                rssEtag: rssEtag,
                criadoEm: criadoEm,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) =>
                    (e.readTable(table), $$FontesTableReferences(db, table, e)),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                familiaId = false,
                videosDaFamiliaRefs = false,
                videosDaFonteRefs = false,
                registrosDeSyncRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (videosDaFamiliaRefs) db.videosDaFamilia,
                    if (videosDaFonteRefs) db.videosDaFonte,
                    if (registrosDeSyncRefs) db.registrosDeSync,
                  ],
                  addJoins:
                      <
                        T extends TableManagerState<
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic
                        >
                      >(state) {
                        if (familiaId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.familiaId,
                            referencedTable: $$FontesTableReferences
                                ._familiaIdTable(db),
                            referencedColumn: $$FontesTableReferences
                                ._familiaIdTable(db)
                                .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (videosDaFamiliaRefs)
                        await $_getPrefetchedData<
                          Fonte,
                          $FontesTable,
                          VideoDaFamilia
                        >(
                          currentTable: table,
                          referencedTable: $$FontesTableReferences
                              ._videosDaFamiliaRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$FontesTableReferences(
                                db,
                                table,
                                p0,
                              ).videosDaFamiliaRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.origemFonteId == item.id,
                              ),
                          typedResults: items,
                        ),
                      if (videosDaFonteRefs)
                        await $_getPrefetchedData<
                          Fonte,
                          $FontesTable,
                          VideoDaFonte
                        >(
                          currentTable: table,
                          referencedTable: $$FontesTableReferences
                              ._videosDaFonteRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$FontesTableReferences(
                                db,
                                table,
                                p0,
                              ).videosDaFonteRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.fonteId == item.id,
                              ),
                          typedResults: items,
                        ),
                      if (registrosDeSyncRefs)
                        await $_getPrefetchedData<
                          Fonte,
                          $FontesTable,
                          RegistroDeSync
                        >(
                          currentTable: table,
                          referencedTable: $$FontesTableReferences
                              ._registrosDeSyncRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$FontesTableReferences(
                                db,
                                table,
                                p0,
                              ).registrosDeSyncRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.fonteId == item.id,
                              ),
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$FontesTableProcessedTableManager =
    ProcessedTableManager<
      _$Banco,
      $FontesTable,
      Fonte,
      $$FontesTableFilterComposer,
      $$FontesTableOrderingComposer,
      $$FontesTableAnnotationComposer,
      $$FontesTableCreateCompanionBuilder,
      $$FontesTableUpdateCompanionBuilder,
      (Fonte, $$FontesTableReferences),
      Fonte,
      PrefetchHooks Function({
        bool familiaId,
        bool videosDaFamiliaRefs,
        bool videosDaFonteRefs,
        bool registrosDeSyncRefs,
      })
    >;
typedef $$VideosTableCreateCompanionBuilder = VideosCompanion Function({
  required String id,
  Value<DateTime?> atualizadoEm,
  Value<DateTime?> deletadoEm,
  required String youtubeId,
  required String titulo,
  required String thumbUrl,
  Value<int?> duracaoSeg,
  Value<String?> canalId,
  Value<String?> canalTitulo,
  Value<DateTime?> publicadoEm,
  Value<Aptidao> aptidao,
  Value<String?> motivoInapto,
  Value<DateTime?> ultimaCheckEm,
  Value<int> rowid,
});
typedef $$VideosTableUpdateCompanionBuilder = VideosCompanion Function({
  Value<String> id,
  Value<DateTime?> atualizadoEm,
  Value<DateTime?> deletadoEm,
  Value<String> youtubeId,
  Value<String> titulo,
  Value<String> thumbUrl,
  Value<int?> duracaoSeg,
  Value<String?> canalId,
  Value<String?> canalTitulo,
  Value<DateTime?> publicadoEm,
  Value<Aptidao> aptidao,
  Value<String?> motivoInapto,
  Value<DateTime?> ultimaCheckEm,
  Value<int> rowid,
});

final class $$VideosTableReferences
    extends BaseReferences<_$Banco, $VideosTable, Video> {
  $$VideosTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$VideosDaFamiliaTable, List<VideoDaFamilia>>
  _videosDaFamiliaRefsTable(_$Banco db) => MultiTypedResultKey.fromTable(
    db.videosDaFamilia,
    aliasName: 'videos__id__videos_da_familia__video_id',
  );

  $$VideosDaFamiliaTableProcessedTableManager get videosDaFamiliaRefs {
    final manager = $$VideosDaFamiliaTableTableManager(
      $_db,
      $_db.videosDaFamilia,
    ).filter((f) => f.videoId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _videosDaFamiliaRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$VideosDaFonteTable, List<VideoDaFonte>>
  _videosDaFonteRefsTable(_$Banco db) => MultiTypedResultKey.fromTable(
    db.videosDaFonte,
    aliasName: 'videos__id__videos_da_fonte__video_id',
  );

  $$VideosDaFonteTableProcessedTableManager get videosDaFonteRefs {
    final manager = $$VideosDaFonteTableTableManager(
      $_db,
      $_db.videosDaFonte,
    ).filter((f) => f.videoId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_videosDaFonteRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$ItensDaColecaoTable, List<ItemDaColecao>>
  _itensDaColecaoRefsTable(_$Banco db) => MultiTypedResultKey.fromTable(
    db.itensDaColecao,
    aliasName: 'videos__id__itens_da_colecao__video_id',
  );

  $$ItensDaColecaoTableProcessedTableManager get itensDaColecaoRefs {
    final manager = $$ItensDaColecaoTableTableManager(
      $_db,
      $_db.itensDaColecao,
    ).filter((f) => f.videoId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_itensDaColecaoRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<
    $EventosDeReproducaoTable,
    List<EventoDeReproducao>
  >
  _eventosDeReproducaoRefsTable(_$Banco db) => MultiTypedResultKey.fromTable(
    db.eventosDeReproducao,
    aliasName: 'videos__id__eventos_de_reproducao__video_id',
  );

  $$EventosDeReproducaoTableProcessedTableManager get eventosDeReproducaoRefs {
    final manager = $$EventosDeReproducaoTableTableManager(
      $_db,
      $_db.eventosDeReproducao,
    ).filter((f) => f.videoId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _eventosDeReproducaoRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$VideosTableFilterComposer extends Composer<_$Banco, $VideosTable> {
  $$VideosTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get atualizadoEm => $composableBuilder(
    column: $table.atualizadoEm,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get deletadoEm => $composableBuilder(
    column: $table.deletadoEm,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get youtubeId => $composableBuilder(
    column: $table.youtubeId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get titulo => $composableBuilder(
    column: $table.titulo,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get thumbUrl => $composableBuilder(
    column: $table.thumbUrl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get duracaoSeg => $composableBuilder(
    column: $table.duracaoSeg,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get canalId => $composableBuilder(
    column: $table.canalId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get canalTitulo => $composableBuilder(
    column: $table.canalTitulo,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get publicadoEm => $composableBuilder(
    column: $table.publicadoEm,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<Aptidao, Aptidao, String> get aptidao =>
      $composableBuilder(
        column: $table.aptidao,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<String> get motivoInapto => $composableBuilder(
    column: $table.motivoInapto,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get ultimaCheckEm => $composableBuilder(
    column: $table.ultimaCheckEm,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> videosDaFamiliaRefs(
    Expression<bool> Function($$VideosDaFamiliaTableFilterComposer f) f,
  ) {
    final $$VideosDaFamiliaTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.videosDaFamilia,
      getReferencedColumn: (t) => t.videoId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$VideosDaFamiliaTableFilterComposer(
            $db: $db,
            $table: $db.videosDaFamilia,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> videosDaFonteRefs(
    Expression<bool> Function($$VideosDaFonteTableFilterComposer f) f,
  ) {
    final $$VideosDaFonteTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.videosDaFonte,
      getReferencedColumn: (t) => t.videoId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$VideosDaFonteTableFilterComposer(
            $db: $db,
            $table: $db.videosDaFonte,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> itensDaColecaoRefs(
    Expression<bool> Function($$ItensDaColecaoTableFilterComposer f) f,
  ) {
    final $$ItensDaColecaoTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.itensDaColecao,
      getReferencedColumn: (t) => t.videoId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ItensDaColecaoTableFilterComposer(
            $db: $db,
            $table: $db.itensDaColecao,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> eventosDeReproducaoRefs(
    Expression<bool> Function($$EventosDeReproducaoTableFilterComposer f) f,
  ) {
    final $$EventosDeReproducaoTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.eventosDeReproducao,
      getReferencedColumn: (t) => t.videoId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$EventosDeReproducaoTableFilterComposer(
            $db: $db,
            $table: $db.eventosDeReproducao,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$VideosTableOrderingComposer extends Composer<_$Banco, $VideosTable> {
  $$VideosTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get atualizadoEm => $composableBuilder(
    column: $table.atualizadoEm,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get deletadoEm => $composableBuilder(
    column: $table.deletadoEm,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get youtubeId => $composableBuilder(
    column: $table.youtubeId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get titulo => $composableBuilder(
    column: $table.titulo,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get thumbUrl => $composableBuilder(
    column: $table.thumbUrl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get duracaoSeg => $composableBuilder(
    column: $table.duracaoSeg,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get canalId => $composableBuilder(
    column: $table.canalId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get canalTitulo => $composableBuilder(
    column: $table.canalTitulo,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get publicadoEm => $composableBuilder(
    column: $table.publicadoEm,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get aptidao => $composableBuilder(
    column: $table.aptidao,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get motivoInapto => $composableBuilder(
    column: $table.motivoInapto,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get ultimaCheckEm => $composableBuilder(
    column: $table.ultimaCheckEm,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$VideosTableAnnotationComposer extends Composer<_$Banco, $VideosTable> {
  $$VideosTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get atualizadoEm => $composableBuilder(
    column: $table.atualizadoEm,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get deletadoEm => $composableBuilder(
    column: $table.deletadoEm,
    builder: (column) => column,
  );

  GeneratedColumn<String> get youtubeId =>
      $composableBuilder(column: $table.youtubeId, builder: (column) => column);

  GeneratedColumn<String> get titulo =>
      $composableBuilder(column: $table.titulo, builder: (column) => column);

  GeneratedColumn<String> get thumbUrl =>
      $composableBuilder(column: $table.thumbUrl, builder: (column) => column);

  GeneratedColumn<int> get duracaoSeg => $composableBuilder(
    column: $table.duracaoSeg,
    builder: (column) => column,
  );

  GeneratedColumn<String> get canalId =>
      $composableBuilder(column: $table.canalId, builder: (column) => column);

  GeneratedColumn<String> get canalTitulo => $composableBuilder(
    column: $table.canalTitulo,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get publicadoEm => $composableBuilder(
    column: $table.publicadoEm,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<Aptidao, String> get aptidao =>
      $composableBuilder(column: $table.aptidao, builder: (column) => column);

  GeneratedColumn<String> get motivoInapto => $composableBuilder(
    column: $table.motivoInapto,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get ultimaCheckEm => $composableBuilder(
    column: $table.ultimaCheckEm,
    builder: (column) => column,
  );

  Expression<T> videosDaFamiliaRefs<T extends Object>(
    Expression<T> Function($$VideosDaFamiliaTableAnnotationComposer a) f,
  ) {
    final $$VideosDaFamiliaTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.videosDaFamilia,
      getReferencedColumn: (t) => t.videoId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$VideosDaFamiliaTableAnnotationComposer(
            $db: $db,
            $table: $db.videosDaFamilia,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> videosDaFonteRefs<T extends Object>(
    Expression<T> Function($$VideosDaFonteTableAnnotationComposer a) f,
  ) {
    final $$VideosDaFonteTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.videosDaFonte,
      getReferencedColumn: (t) => t.videoId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$VideosDaFonteTableAnnotationComposer(
            $db: $db,
            $table: $db.videosDaFonte,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> itensDaColecaoRefs<T extends Object>(
    Expression<T> Function($$ItensDaColecaoTableAnnotationComposer a) f,
  ) {
    final $$ItensDaColecaoTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.itensDaColecao,
      getReferencedColumn: (t) => t.videoId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ItensDaColecaoTableAnnotationComposer(
            $db: $db,
            $table: $db.itensDaColecao,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> eventosDeReproducaoRefs<T extends Object>(
    Expression<T> Function($$EventosDeReproducaoTableAnnotationComposer a) f,
  ) {
    final $$EventosDeReproducaoTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.eventosDeReproducao,
          getReferencedColumn: (t) => t.videoId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$EventosDeReproducaoTableAnnotationComposer(
                $db: $db,
                $table: $db.eventosDeReproducao,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }
}

class $$VideosTableTableManager
    extends
        RootTableManager<
          _$Banco,
          $VideosTable,
          Video,
          $$VideosTableFilterComposer,
          $$VideosTableOrderingComposer,
          $$VideosTableAnnotationComposer,
          $$VideosTableCreateCompanionBuilder,
          $$VideosTableUpdateCompanionBuilder,
          (Video, $$VideosTableReferences),
          Video,
          PrefetchHooks Function({
            bool videosDaFamiliaRefs,
            bool videosDaFonteRefs,
            bool itensDaColecaoRefs,
            bool eventosDeReproducaoRefs,
          })
        > {
  $$VideosTableTableManager(_$Banco db, $VideosTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$VideosTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$VideosTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$VideosTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<DateTime?> atualizadoEm = const Value.absent(),
                Value<DateTime?> deletadoEm = const Value.absent(),
                Value<String> youtubeId = const Value.absent(),
                Value<String> titulo = const Value.absent(),
                Value<String> thumbUrl = const Value.absent(),
                Value<int?> duracaoSeg = const Value.absent(),
                Value<String?> canalId = const Value.absent(),
                Value<String?> canalTitulo = const Value.absent(),
                Value<DateTime?> publicadoEm = const Value.absent(),
                Value<Aptidao> aptidao = const Value.absent(),
                Value<String?> motivoInapto = const Value.absent(),
                Value<DateTime?> ultimaCheckEm = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => VideosCompanion(
                id: id,
                atualizadoEm: atualizadoEm,
                deletadoEm: deletadoEm,
                youtubeId: youtubeId,
                titulo: titulo,
                thumbUrl: thumbUrl,
                duracaoSeg: duracaoSeg,
                canalId: canalId,
                canalTitulo: canalTitulo,
                publicadoEm: publicadoEm,
                aptidao: aptidao,
                motivoInapto: motivoInapto,
                ultimaCheckEm: ultimaCheckEm,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                Value<DateTime?> atualizadoEm = const Value.absent(),
                Value<DateTime?> deletadoEm = const Value.absent(),
                required String youtubeId,
                required String titulo,
                required String thumbUrl,
                Value<int?> duracaoSeg = const Value.absent(),
                Value<String?> canalId = const Value.absent(),
                Value<String?> canalTitulo = const Value.absent(),
                Value<DateTime?> publicadoEm = const Value.absent(),
                Value<Aptidao> aptidao = const Value.absent(),
                Value<String?> motivoInapto = const Value.absent(),
                Value<DateTime?> ultimaCheckEm = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => VideosCompanion.insert(
                id: id,
                atualizadoEm: atualizadoEm,
                deletadoEm: deletadoEm,
                youtubeId: youtubeId,
                titulo: titulo,
                thumbUrl: thumbUrl,
                duracaoSeg: duracaoSeg,
                canalId: canalId,
                canalTitulo: canalTitulo,
                publicadoEm: publicadoEm,
                aptidao: aptidao,
                motivoInapto: motivoInapto,
                ultimaCheckEm: ultimaCheckEm,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) =>
                    (e.readTable(table), $$VideosTableReferences(db, table, e)),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                videosDaFamiliaRefs = false,
                videosDaFonteRefs = false,
                itensDaColecaoRefs = false,
                eventosDeReproducaoRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (videosDaFamiliaRefs) db.videosDaFamilia,
                    if (videosDaFonteRefs) db.videosDaFonte,
                    if (itensDaColecaoRefs) db.itensDaColecao,
                    if (eventosDeReproducaoRefs) db.eventosDeReproducao,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (videosDaFamiliaRefs)
                        await $_getPrefetchedData<
                          Video,
                          $VideosTable,
                          VideoDaFamilia
                        >(
                          currentTable: table,
                          referencedTable: $$VideosTableReferences
                              ._videosDaFamiliaRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$VideosTableReferences(
                                db,
                                table,
                                p0,
                              ).videosDaFamiliaRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.videoId == item.id,
                              ),
                          typedResults: items,
                        ),
                      if (videosDaFonteRefs)
                        await $_getPrefetchedData<
                          Video,
                          $VideosTable,
                          VideoDaFonte
                        >(
                          currentTable: table,
                          referencedTable: $$VideosTableReferences
                              ._videosDaFonteRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$VideosTableReferences(
                                db,
                                table,
                                p0,
                              ).videosDaFonteRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.videoId == item.id,
                              ),
                          typedResults: items,
                        ),
                      if (itensDaColecaoRefs)
                        await $_getPrefetchedData<
                          Video,
                          $VideosTable,
                          ItemDaColecao
                        >(
                          currentTable: table,
                          referencedTable: $$VideosTableReferences
                              ._itensDaColecaoRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$VideosTableReferences(
                                db,
                                table,
                                p0,
                              ).itensDaColecaoRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.videoId == item.id,
                              ),
                          typedResults: items,
                        ),
                      if (eventosDeReproducaoRefs)
                        await $_getPrefetchedData<
                          Video,
                          $VideosTable,
                          EventoDeReproducao
                        >(
                          currentTable: table,
                          referencedTable: $$VideosTableReferences
                              ._eventosDeReproducaoRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$VideosTableReferences(
                                db,
                                table,
                                p0,
                              ).eventosDeReproducaoRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.videoId == item.id,
                              ),
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$VideosTableProcessedTableManager =
    ProcessedTableManager<
      _$Banco,
      $VideosTable,
      Video,
      $$VideosTableFilterComposer,
      $$VideosTableOrderingComposer,
      $$VideosTableAnnotationComposer,
      $$VideosTableCreateCompanionBuilder,
      $$VideosTableUpdateCompanionBuilder,
      (Video, $$VideosTableReferences),
      Video,
      PrefetchHooks Function({
        bool videosDaFamiliaRefs,
        bool videosDaFonteRefs,
        bool itensDaColecaoRefs,
        bool eventosDeReproducaoRefs,
      })
    >;
typedef $$VideosDaFamiliaTableCreateCompanionBuilder =
    VideosDaFamiliaCompanion Function({
      required String id,
      Value<DateTime?> atualizadoEm,
      Value<DateTime?> deletadoEm,
      required String familiaId,
      required String videoId,
      required EstadoDoVideo estado,
      Value<String?> origemFonteId,
      Value<bool> liberadoSozinho,
      Value<DateTime?> aprovadoEm,
      required DateTime criadoEm,
      Value<int> rowid,
    });
typedef $$VideosDaFamiliaTableUpdateCompanionBuilder =
    VideosDaFamiliaCompanion Function({
      Value<String> id,
      Value<DateTime?> atualizadoEm,
      Value<DateTime?> deletadoEm,
      Value<String> familiaId,
      Value<String> videoId,
      Value<EstadoDoVideo> estado,
      Value<String?> origemFonteId,
      Value<bool> liberadoSozinho,
      Value<DateTime?> aprovadoEm,
      Value<DateTime> criadoEm,
      Value<int> rowid,
    });

final class $$VideosDaFamiliaTableReferences
    extends BaseReferences<_$Banco, $VideosDaFamiliaTable, VideoDaFamilia> {
  $$VideosDaFamiliaTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $FamiliasTable _familiaIdTable(_$Banco db) =>
      db.familias.createAlias('videos_da_familia__familia_id__familias__id');

  $$FamiliasTableProcessedTableManager get familiaId {
    final $_column = $_itemColumn<String>('familia_id')!;

    final manager = $$FamiliasTableTableManager(
      $_db,
      $_db.familias,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_familiaIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $VideosTable _videoIdTable(_$Banco db) =>
      db.videos.createAlias('videos_da_familia__video_id__videos__id');

  $$VideosTableProcessedTableManager get videoId {
    final $_column = $_itemColumn<String>('video_id')!;

    final manager = $$VideosTableTableManager(
      $_db,
      $_db.videos,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_videoIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $FontesTable _origemFonteIdTable(_$Banco db) =>
      db.fontes.createAlias('videos_da_familia__origem_fonte_id__fontes__id');

  $$FontesTableProcessedTableManager? get origemFonteId {
    final $_column = $_itemColumn<String>('origem_fonte_id');
    if ($_column == null) return null;
    final manager = $$FontesTableTableManager(
      $_db,
      $_db.fontes,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_origemFonteIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$VideosDaFamiliaTableFilterComposer
    extends Composer<_$Banco, $VideosDaFamiliaTable> {
  $$VideosDaFamiliaTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get atualizadoEm => $composableBuilder(
    column: $table.atualizadoEm,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get deletadoEm => $composableBuilder(
    column: $table.deletadoEm,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<EstadoDoVideo, EstadoDoVideo, String>
  get estado => $composableBuilder(
    column: $table.estado,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<bool> get liberadoSozinho => $composableBuilder(
    column: $table.liberadoSozinho,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get aprovadoEm => $composableBuilder(
    column: $table.aprovadoEm,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get criadoEm => $composableBuilder(
    column: $table.criadoEm,
    builder: (column) => ColumnFilters(column),
  );

  $$FamiliasTableFilterComposer get familiaId {
    final $$FamiliasTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.familiaId,
      referencedTable: $db.familias,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FamiliasTableFilterComposer(
            $db: $db,
            $table: $db.familias,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$VideosTableFilterComposer get videoId {
    final $$VideosTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.videoId,
      referencedTable: $db.videos,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$VideosTableFilterComposer(
            $db: $db,
            $table: $db.videos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$FontesTableFilterComposer get origemFonteId {
    final $$FontesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.origemFonteId,
      referencedTable: $db.fontes,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FontesTableFilterComposer(
            $db: $db,
            $table: $db.fontes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$VideosDaFamiliaTableOrderingComposer
    extends Composer<_$Banco, $VideosDaFamiliaTable> {
  $$VideosDaFamiliaTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get atualizadoEm => $composableBuilder(
    column: $table.atualizadoEm,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get deletadoEm => $composableBuilder(
    column: $table.deletadoEm,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get estado => $composableBuilder(
    column: $table.estado,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get liberadoSozinho => $composableBuilder(
    column: $table.liberadoSozinho,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get aprovadoEm => $composableBuilder(
    column: $table.aprovadoEm,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get criadoEm => $composableBuilder(
    column: $table.criadoEm,
    builder: (column) => ColumnOrderings(column),
  );

  $$FamiliasTableOrderingComposer get familiaId {
    final $$FamiliasTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.familiaId,
      referencedTable: $db.familias,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FamiliasTableOrderingComposer(
            $db: $db,
            $table: $db.familias,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$VideosTableOrderingComposer get videoId {
    final $$VideosTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.videoId,
      referencedTable: $db.videos,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$VideosTableOrderingComposer(
            $db: $db,
            $table: $db.videos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$FontesTableOrderingComposer get origemFonteId {
    final $$FontesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.origemFonteId,
      referencedTable: $db.fontes,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FontesTableOrderingComposer(
            $db: $db,
            $table: $db.fontes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$VideosDaFamiliaTableAnnotationComposer
    extends Composer<_$Banco, $VideosDaFamiliaTable> {
  $$VideosDaFamiliaTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get atualizadoEm => $composableBuilder(
    column: $table.atualizadoEm,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get deletadoEm => $composableBuilder(
    column: $table.deletadoEm,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<EstadoDoVideo, String> get estado =>
      $composableBuilder(column: $table.estado, builder: (column) => column);

  GeneratedColumn<bool> get liberadoSozinho => $composableBuilder(
    column: $table.liberadoSozinho,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get aprovadoEm => $composableBuilder(
    column: $table.aprovadoEm,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get criadoEm =>
      $composableBuilder(column: $table.criadoEm, builder: (column) => column);

  $$FamiliasTableAnnotationComposer get familiaId {
    final $$FamiliasTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.familiaId,
      referencedTable: $db.familias,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FamiliasTableAnnotationComposer(
            $db: $db,
            $table: $db.familias,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$VideosTableAnnotationComposer get videoId {
    final $$VideosTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.videoId,
      referencedTable: $db.videos,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$VideosTableAnnotationComposer(
            $db: $db,
            $table: $db.videos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$FontesTableAnnotationComposer get origemFonteId {
    final $$FontesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.origemFonteId,
      referencedTable: $db.fontes,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FontesTableAnnotationComposer(
            $db: $db,
            $table: $db.fontes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$VideosDaFamiliaTableTableManager
    extends
        RootTableManager<
          _$Banco,
          $VideosDaFamiliaTable,
          VideoDaFamilia,
          $$VideosDaFamiliaTableFilterComposer,
          $$VideosDaFamiliaTableOrderingComposer,
          $$VideosDaFamiliaTableAnnotationComposer,
          $$VideosDaFamiliaTableCreateCompanionBuilder,
          $$VideosDaFamiliaTableUpdateCompanionBuilder,
          (VideoDaFamilia, $$VideosDaFamiliaTableReferences),
          VideoDaFamilia,
          PrefetchHooks Function({
            bool familiaId,
            bool videoId,
            bool origemFonteId,
          })
        > {
  $$VideosDaFamiliaTableTableManager(_$Banco db, $VideosDaFamiliaTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$VideosDaFamiliaTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$VideosDaFamiliaTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$VideosDaFamiliaTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<DateTime?> atualizadoEm = const Value.absent(),
                Value<DateTime?> deletadoEm = const Value.absent(),
                Value<String> familiaId = const Value.absent(),
                Value<String> videoId = const Value.absent(),
                Value<EstadoDoVideo> estado = const Value.absent(),
                Value<String?> origemFonteId = const Value.absent(),
                Value<bool> liberadoSozinho = const Value.absent(),
                Value<DateTime?> aprovadoEm = const Value.absent(),
                Value<DateTime> criadoEm = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => VideosDaFamiliaCompanion(
                id: id,
                atualizadoEm: atualizadoEm,
                deletadoEm: deletadoEm,
                familiaId: familiaId,
                videoId: videoId,
                estado: estado,
                origemFonteId: origemFonteId,
                liberadoSozinho: liberadoSozinho,
                aprovadoEm: aprovadoEm,
                criadoEm: criadoEm,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                Value<DateTime?> atualizadoEm = const Value.absent(),
                Value<DateTime?> deletadoEm = const Value.absent(),
                required String familiaId,
                required String videoId,
                required EstadoDoVideo estado,
                Value<String?> origemFonteId = const Value.absent(),
                Value<bool> liberadoSozinho = const Value.absent(),
                Value<DateTime?> aprovadoEm = const Value.absent(),
                required DateTime criadoEm,
                Value<int> rowid = const Value.absent(),
              }) => VideosDaFamiliaCompanion.insert(
                id: id,
                atualizadoEm: atualizadoEm,
                deletadoEm: deletadoEm,
                familiaId: familiaId,
                videoId: videoId,
                estado: estado,
                origemFonteId: origemFonteId,
                liberadoSozinho: liberadoSozinho,
                aprovadoEm: aprovadoEm,
                criadoEm: criadoEm,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$VideosDaFamiliaTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({familiaId = false, videoId = false, origemFonteId = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [],
                  addJoins:
                      <
                        T extends TableManagerState<
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic
                        >
                      >(state) {
                        if (familiaId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.familiaId,
                            referencedTable: $$VideosDaFamiliaTableReferences
                                ._familiaIdTable(db),
                            referencedColumn: $$VideosDaFamiliaTableReferences
                                ._familiaIdTable(db)
                                .id,
                          ) as T;
                        }
                        if (videoId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.videoId,
                            referencedTable: $$VideosDaFamiliaTableReferences
                                ._videoIdTable(db),
                            referencedColumn: $$VideosDaFamiliaTableReferences
                                ._videoIdTable(db)
                                .id,
                          ) as T;
                        }
                        if (origemFonteId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.origemFonteId,
                            referencedTable: $$VideosDaFamiliaTableReferences
                                ._origemFonteIdTable(db),
                            referencedColumn: $$VideosDaFamiliaTableReferences
                                ._origemFonteIdTable(db)
                                .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [];
                  },
                );
              },
        ),
      );
}

typedef $$VideosDaFamiliaTableProcessedTableManager =
    ProcessedTableManager<
      _$Banco,
      $VideosDaFamiliaTable,
      VideoDaFamilia,
      $$VideosDaFamiliaTableFilterComposer,
      $$VideosDaFamiliaTableOrderingComposer,
      $$VideosDaFamiliaTableAnnotationComposer,
      $$VideosDaFamiliaTableCreateCompanionBuilder,
      $$VideosDaFamiliaTableUpdateCompanionBuilder,
      (VideoDaFamilia, $$VideosDaFamiliaTableReferences),
      VideoDaFamilia,
      PrefetchHooks Function({bool familiaId, bool videoId, bool origemFonteId})
    >;
typedef $$VideosDaFonteTableCreateCompanionBuilder =
    VideosDaFonteCompanion Function({
      Value<DateTime?> atualizadoEm,
      Value<DateTime?> deletadoEm,
      required String fonteId,
      required String videoId,
      required int posicao,
      Value<int> rowid,
    });
typedef $$VideosDaFonteTableUpdateCompanionBuilder =
    VideosDaFonteCompanion Function({
      Value<DateTime?> atualizadoEm,
      Value<DateTime?> deletadoEm,
      Value<String> fonteId,
      Value<String> videoId,
      Value<int> posicao,
      Value<int> rowid,
    });

final class $$VideosDaFonteTableReferences
    extends BaseReferences<_$Banco, $VideosDaFonteTable, VideoDaFonte> {
  $$VideosDaFonteTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $FontesTable _fonteIdTable(_$Banco db) =>
      db.fontes.createAlias('videos_da_fonte__fonte_id__fontes__id');

  $$FontesTableProcessedTableManager get fonteId {
    final $_column = $_itemColumn<String>('fonte_id')!;

    final manager = $$FontesTableTableManager(
      $_db,
      $_db.fontes,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_fonteIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $VideosTable _videoIdTable(_$Banco db) =>
      db.videos.createAlias('videos_da_fonte__video_id__videos__id');

  $$VideosTableProcessedTableManager get videoId {
    final $_column = $_itemColumn<String>('video_id')!;

    final manager = $$VideosTableTableManager(
      $_db,
      $_db.videos,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_videoIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$VideosDaFonteTableFilterComposer
    extends Composer<_$Banco, $VideosDaFonteTable> {
  $$VideosDaFonteTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<DateTime> get atualizadoEm => $composableBuilder(
    column: $table.atualizadoEm,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get deletadoEm => $composableBuilder(
    column: $table.deletadoEm,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get posicao => $composableBuilder(
    column: $table.posicao,
    builder: (column) => ColumnFilters(column),
  );

  $$FontesTableFilterComposer get fonteId {
    final $$FontesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.fonteId,
      referencedTable: $db.fontes,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FontesTableFilterComposer(
            $db: $db,
            $table: $db.fontes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$VideosTableFilterComposer get videoId {
    final $$VideosTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.videoId,
      referencedTable: $db.videos,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$VideosTableFilterComposer(
            $db: $db,
            $table: $db.videos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$VideosDaFonteTableOrderingComposer
    extends Composer<_$Banco, $VideosDaFonteTable> {
  $$VideosDaFonteTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<DateTime> get atualizadoEm => $composableBuilder(
    column: $table.atualizadoEm,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get deletadoEm => $composableBuilder(
    column: $table.deletadoEm,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get posicao => $composableBuilder(
    column: $table.posicao,
    builder: (column) => ColumnOrderings(column),
  );

  $$FontesTableOrderingComposer get fonteId {
    final $$FontesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.fonteId,
      referencedTable: $db.fontes,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FontesTableOrderingComposer(
            $db: $db,
            $table: $db.fontes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$VideosTableOrderingComposer get videoId {
    final $$VideosTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.videoId,
      referencedTable: $db.videos,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$VideosTableOrderingComposer(
            $db: $db,
            $table: $db.videos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$VideosDaFonteTableAnnotationComposer
    extends Composer<_$Banco, $VideosDaFonteTable> {
  $$VideosDaFonteTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<DateTime> get atualizadoEm => $composableBuilder(
    column: $table.atualizadoEm,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get deletadoEm => $composableBuilder(
    column: $table.deletadoEm,
    builder: (column) => column,
  );

  GeneratedColumn<int> get posicao =>
      $composableBuilder(column: $table.posicao, builder: (column) => column);

  $$FontesTableAnnotationComposer get fonteId {
    final $$FontesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.fonteId,
      referencedTable: $db.fontes,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FontesTableAnnotationComposer(
            $db: $db,
            $table: $db.fontes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$VideosTableAnnotationComposer get videoId {
    final $$VideosTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.videoId,
      referencedTable: $db.videos,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$VideosTableAnnotationComposer(
            $db: $db,
            $table: $db.videos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$VideosDaFonteTableTableManager
    extends
        RootTableManager<
          _$Banco,
          $VideosDaFonteTable,
          VideoDaFonte,
          $$VideosDaFonteTableFilterComposer,
          $$VideosDaFonteTableOrderingComposer,
          $$VideosDaFonteTableAnnotationComposer,
          $$VideosDaFonteTableCreateCompanionBuilder,
          $$VideosDaFonteTableUpdateCompanionBuilder,
          (VideoDaFonte, $$VideosDaFonteTableReferences),
          VideoDaFonte,
          PrefetchHooks Function({bool fonteId, bool videoId})
        > {
  $$VideosDaFonteTableTableManager(_$Banco db, $VideosDaFonteTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$VideosDaFonteTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$VideosDaFonteTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$VideosDaFonteTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<DateTime?> atualizadoEm = const Value.absent(),
                Value<DateTime?> deletadoEm = const Value.absent(),
                Value<String> fonteId = const Value.absent(),
                Value<String> videoId = const Value.absent(),
                Value<int> posicao = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => VideosDaFonteCompanion(
                atualizadoEm: atualizadoEm,
                deletadoEm: deletadoEm,
                fonteId: fonteId,
                videoId: videoId,
                posicao: posicao,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                Value<DateTime?> atualizadoEm = const Value.absent(),
                Value<DateTime?> deletadoEm = const Value.absent(),
                required String fonteId,
                required String videoId,
                required int posicao,
                Value<int> rowid = const Value.absent(),
              }) => VideosDaFonteCompanion.insert(
                atualizadoEm: atualizadoEm,
                deletadoEm: deletadoEm,
                fonteId: fonteId,
                videoId: videoId,
                posicao: posicao,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$VideosDaFonteTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({fonteId = false, videoId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (fonteId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.fonteId,
                        referencedTable: $$VideosDaFonteTableReferences
                            ._fonteIdTable(db),
                        referencedColumn: $$VideosDaFonteTableReferences
                            ._fonteIdTable(db)
                            .id,
                      ) as T;
                    }
                    if (videoId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.videoId,
                        referencedTable: $$VideosDaFonteTableReferences
                            ._videoIdTable(db),
                        referencedColumn: $$VideosDaFonteTableReferences
                            ._videoIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$VideosDaFonteTableProcessedTableManager =
    ProcessedTableManager<
      _$Banco,
      $VideosDaFonteTable,
      VideoDaFonte,
      $$VideosDaFonteTableFilterComposer,
      $$VideosDaFonteTableOrderingComposer,
      $$VideosDaFonteTableAnnotationComposer,
      $$VideosDaFonteTableCreateCompanionBuilder,
      $$VideosDaFonteTableUpdateCompanionBuilder,
      (VideoDaFonte, $$VideosDaFonteTableReferences),
      VideoDaFonte,
      PrefetchHooks Function({bool fonteId, bool videoId})
    >;
typedef $$ColecoesTableCreateCompanionBuilder = ColecoesCompanion Function({
  required String id,
  Value<DateTime?> atualizadoEm,
  Value<DateTime?> deletadoEm,
  required String familiaId,
  required String nome,
  Value<String?> icone,
  Value<int> ordem,
  Value<int?> rodizioPorVez,
  Value<int> rodizioDia,
  Value<DateTime?> rodizioDesde,
  Value<int> rowid,
});
typedef $$ColecoesTableUpdateCompanionBuilder = ColecoesCompanion Function({
  Value<String> id,
  Value<DateTime?> atualizadoEm,
  Value<DateTime?> deletadoEm,
  Value<String> familiaId,
  Value<String> nome,
  Value<String?> icone,
  Value<int> ordem,
  Value<int?> rodizioPorVez,
  Value<int> rodizioDia,
  Value<DateTime?> rodizioDesde,
  Value<int> rowid,
});

final class $$ColecoesTableReferences
    extends BaseReferences<_$Banco, $ColecoesTable, Colecao> {
  $$ColecoesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $FamiliasTable _familiaIdTable(_$Banco db) =>
      db.familias.createAlias('colecoes__familia_id__familias__id');

  $$FamiliasTableProcessedTableManager get familiaId {
    final $_column = $_itemColumn<String>('familia_id')!;

    final manager = $$FamiliasTableTableManager(
      $_db,
      $_db.familias,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_familiaIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$ItensDaColecaoTable, List<ItemDaColecao>>
  _itensDaColecaoRefsTable(_$Banco db) => MultiTypedResultKey.fromTable(
    db.itensDaColecao,
    aliasName: 'colecoes__id__itens_da_colecao__colecao_id',
  );

  $$ItensDaColecaoTableProcessedTableManager get itensDaColecaoRefs {
    final manager = $$ItensDaColecaoTableTableManager(
      $_db,
      $_db.itensDaColecao,
    ).filter((f) => f.colecaoId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_itensDaColecaoRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$AcessosDoPerfilTable, List<AcessoDoPerfil>>
  _acessosDoPerfilRefsTable(_$Banco db) => MultiTypedResultKey.fromTable(
    db.acessosDoPerfil,
    aliasName: 'colecoes__id__acessos_do_perfil__colecao_id',
  );

  $$AcessosDoPerfilTableProcessedTableManager get acessosDoPerfilRefs {
    final manager = $$AcessosDoPerfilTableTableManager(
      $_db,
      $_db.acessosDoPerfil,
    ).filter((f) => f.colecaoId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _acessosDoPerfilRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$ColecoesTableFilterComposer extends Composer<_$Banco, $ColecoesTable> {
  $$ColecoesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get atualizadoEm => $composableBuilder(
    column: $table.atualizadoEm,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get deletadoEm => $composableBuilder(
    column: $table.deletadoEm,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nome => $composableBuilder(
    column: $table.nome,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get icone => $composableBuilder(
    column: $table.icone,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get ordem => $composableBuilder(
    column: $table.ordem,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get rodizioPorVez => $composableBuilder(
    column: $table.rodizioPorVez,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get rodizioDia => $composableBuilder(
    column: $table.rodizioDia,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get rodizioDesde => $composableBuilder(
    column: $table.rodizioDesde,
    builder: (column) => ColumnFilters(column),
  );

  $$FamiliasTableFilterComposer get familiaId {
    final $$FamiliasTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.familiaId,
      referencedTable: $db.familias,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FamiliasTableFilterComposer(
            $db: $db,
            $table: $db.familias,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> itensDaColecaoRefs(
    Expression<bool> Function($$ItensDaColecaoTableFilterComposer f) f,
  ) {
    final $$ItensDaColecaoTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.itensDaColecao,
      getReferencedColumn: (t) => t.colecaoId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ItensDaColecaoTableFilterComposer(
            $db: $db,
            $table: $db.itensDaColecao,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> acessosDoPerfilRefs(
    Expression<bool> Function($$AcessosDoPerfilTableFilterComposer f) f,
  ) {
    final $$AcessosDoPerfilTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.acessosDoPerfil,
      getReferencedColumn: (t) => t.colecaoId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AcessosDoPerfilTableFilterComposer(
            $db: $db,
            $table: $db.acessosDoPerfil,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ColecoesTableOrderingComposer
    extends Composer<_$Banco, $ColecoesTable> {
  $$ColecoesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get atualizadoEm => $composableBuilder(
    column: $table.atualizadoEm,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get deletadoEm => $composableBuilder(
    column: $table.deletadoEm,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nome => $composableBuilder(
    column: $table.nome,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get icone => $composableBuilder(
    column: $table.icone,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get ordem => $composableBuilder(
    column: $table.ordem,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get rodizioPorVez => $composableBuilder(
    column: $table.rodizioPorVez,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get rodizioDia => $composableBuilder(
    column: $table.rodizioDia,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get rodizioDesde => $composableBuilder(
    column: $table.rodizioDesde,
    builder: (column) => ColumnOrderings(column),
  );

  $$FamiliasTableOrderingComposer get familiaId {
    final $$FamiliasTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.familiaId,
      referencedTable: $db.familias,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FamiliasTableOrderingComposer(
            $db: $db,
            $table: $db.familias,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ColecoesTableAnnotationComposer
    extends Composer<_$Banco, $ColecoesTable> {
  $$ColecoesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get atualizadoEm => $composableBuilder(
    column: $table.atualizadoEm,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get deletadoEm => $composableBuilder(
    column: $table.deletadoEm,
    builder: (column) => column,
  );

  GeneratedColumn<String> get nome =>
      $composableBuilder(column: $table.nome, builder: (column) => column);

  GeneratedColumn<String> get icone =>
      $composableBuilder(column: $table.icone, builder: (column) => column);

  GeneratedColumn<int> get ordem =>
      $composableBuilder(column: $table.ordem, builder: (column) => column);

  GeneratedColumn<int> get rodizioPorVez => $composableBuilder(
    column: $table.rodizioPorVez,
    builder: (column) => column,
  );

  GeneratedColumn<int> get rodizioDia => $composableBuilder(
    column: $table.rodizioDia,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get rodizioDesde => $composableBuilder(
    column: $table.rodizioDesde,
    builder: (column) => column,
  );

  $$FamiliasTableAnnotationComposer get familiaId {
    final $$FamiliasTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.familiaId,
      referencedTable: $db.familias,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FamiliasTableAnnotationComposer(
            $db: $db,
            $table: $db.familias,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> itensDaColecaoRefs<T extends Object>(
    Expression<T> Function($$ItensDaColecaoTableAnnotationComposer a) f,
  ) {
    final $$ItensDaColecaoTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.itensDaColecao,
      getReferencedColumn: (t) => t.colecaoId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ItensDaColecaoTableAnnotationComposer(
            $db: $db,
            $table: $db.itensDaColecao,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> acessosDoPerfilRefs<T extends Object>(
    Expression<T> Function($$AcessosDoPerfilTableAnnotationComposer a) f,
  ) {
    final $$AcessosDoPerfilTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.acessosDoPerfil,
      getReferencedColumn: (t) => t.colecaoId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AcessosDoPerfilTableAnnotationComposer(
            $db: $db,
            $table: $db.acessosDoPerfil,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ColecoesTableTableManager
    extends
        RootTableManager<
          _$Banco,
          $ColecoesTable,
          Colecao,
          $$ColecoesTableFilterComposer,
          $$ColecoesTableOrderingComposer,
          $$ColecoesTableAnnotationComposer,
          $$ColecoesTableCreateCompanionBuilder,
          $$ColecoesTableUpdateCompanionBuilder,
          (Colecao, $$ColecoesTableReferences),
          Colecao,
          PrefetchHooks Function({
            bool familiaId,
            bool itensDaColecaoRefs,
            bool acessosDoPerfilRefs,
          })
        > {
  $$ColecoesTableTableManager(_$Banco db, $ColecoesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ColecoesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ColecoesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ColecoesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<DateTime?> atualizadoEm = const Value.absent(),
                Value<DateTime?> deletadoEm = const Value.absent(),
                Value<String> familiaId = const Value.absent(),
                Value<String> nome = const Value.absent(),
                Value<String?> icone = const Value.absent(),
                Value<int> ordem = const Value.absent(),
                Value<int?> rodizioPorVez = const Value.absent(),
                Value<int> rodizioDia = const Value.absent(),
                Value<DateTime?> rodizioDesde = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ColecoesCompanion(
                id: id,
                atualizadoEm: atualizadoEm,
                deletadoEm: deletadoEm,
                familiaId: familiaId,
                nome: nome,
                icone: icone,
                ordem: ordem,
                rodizioPorVez: rodizioPorVez,
                rodizioDia: rodizioDia,
                rodizioDesde: rodizioDesde,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                Value<DateTime?> atualizadoEm = const Value.absent(),
                Value<DateTime?> deletadoEm = const Value.absent(),
                required String familiaId,
                required String nome,
                Value<String?> icone = const Value.absent(),
                Value<int> ordem = const Value.absent(),
                Value<int?> rodizioPorVez = const Value.absent(),
                Value<int> rodizioDia = const Value.absent(),
                Value<DateTime?> rodizioDesde = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ColecoesCompanion.insert(
                id: id,
                atualizadoEm: atualizadoEm,
                deletadoEm: deletadoEm,
                familiaId: familiaId,
                nome: nome,
                icone: icone,
                ordem: ordem,
                rodizioPorVez: rodizioPorVez,
                rodizioDia: rodizioDia,
                rodizioDesde: rodizioDesde,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$ColecoesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                familiaId = false,
                itensDaColecaoRefs = false,
                acessosDoPerfilRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (itensDaColecaoRefs) db.itensDaColecao,
                    if (acessosDoPerfilRefs) db.acessosDoPerfil,
                  ],
                  addJoins:
                      <
                        T extends TableManagerState<
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic
                        >
                      >(state) {
                        if (familiaId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.familiaId,
                            referencedTable: $$ColecoesTableReferences
                                ._familiaIdTable(db),
                            referencedColumn: $$ColecoesTableReferences
                                ._familiaIdTable(db)
                                .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (itensDaColecaoRefs)
                        await $_getPrefetchedData<
                          Colecao,
                          $ColecoesTable,
                          ItemDaColecao
                        >(
                          currentTable: table,
                          referencedTable: $$ColecoesTableReferences
                              ._itensDaColecaoRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ColecoesTableReferences(
                                db,
                                table,
                                p0,
                              ).itensDaColecaoRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.colecaoId == item.id,
                              ),
                          typedResults: items,
                        ),
                      if (acessosDoPerfilRefs)
                        await $_getPrefetchedData<
                          Colecao,
                          $ColecoesTable,
                          AcessoDoPerfil
                        >(
                          currentTable: table,
                          referencedTable: $$ColecoesTableReferences
                              ._acessosDoPerfilRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ColecoesTableReferences(
                                db,
                                table,
                                p0,
                              ).acessosDoPerfilRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.colecaoId == item.id,
                              ),
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$ColecoesTableProcessedTableManager =
    ProcessedTableManager<
      _$Banco,
      $ColecoesTable,
      Colecao,
      $$ColecoesTableFilterComposer,
      $$ColecoesTableOrderingComposer,
      $$ColecoesTableAnnotationComposer,
      $$ColecoesTableCreateCompanionBuilder,
      $$ColecoesTableUpdateCompanionBuilder,
      (Colecao, $$ColecoesTableReferences),
      Colecao,
      PrefetchHooks Function({
        bool familiaId,
        bool itensDaColecaoRefs,
        bool acessosDoPerfilRefs,
      })
    >;
typedef $$ItensDaColecaoTableCreateCompanionBuilder =
    ItensDaColecaoCompanion Function({
      Value<DateTime?> atualizadoEm,
      Value<DateTime?> deletadoEm,
      required String colecaoId,
      required String videoId,
      Value<int> ordem,
      Value<int> rowid,
    });
typedef $$ItensDaColecaoTableUpdateCompanionBuilder =
    ItensDaColecaoCompanion Function({
      Value<DateTime?> atualizadoEm,
      Value<DateTime?> deletadoEm,
      Value<String> colecaoId,
      Value<String> videoId,
      Value<int> ordem,
      Value<int> rowid,
    });

final class $$ItensDaColecaoTableReferences
    extends BaseReferences<_$Banco, $ItensDaColecaoTable, ItemDaColecao> {
  $$ItensDaColecaoTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $ColecoesTable _colecaoIdTable(_$Banco db) =>
      db.colecoes.createAlias('itens_da_colecao__colecao_id__colecoes__id');

  $$ColecoesTableProcessedTableManager get colecaoId {
    final $_column = $_itemColumn<String>('colecao_id')!;

    final manager = $$ColecoesTableTableManager(
      $_db,
      $_db.colecoes,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_colecaoIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $VideosTable _videoIdTable(_$Banco db) =>
      db.videos.createAlias('itens_da_colecao__video_id__videos__id');

  $$VideosTableProcessedTableManager get videoId {
    final $_column = $_itemColumn<String>('video_id')!;

    final manager = $$VideosTableTableManager(
      $_db,
      $_db.videos,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_videoIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$ItensDaColecaoTableFilterComposer
    extends Composer<_$Banco, $ItensDaColecaoTable> {
  $$ItensDaColecaoTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<DateTime> get atualizadoEm => $composableBuilder(
    column: $table.atualizadoEm,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get deletadoEm => $composableBuilder(
    column: $table.deletadoEm,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get ordem => $composableBuilder(
    column: $table.ordem,
    builder: (column) => ColumnFilters(column),
  );

  $$ColecoesTableFilterComposer get colecaoId {
    final $$ColecoesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.colecaoId,
      referencedTable: $db.colecoes,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ColecoesTableFilterComposer(
            $db: $db,
            $table: $db.colecoes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$VideosTableFilterComposer get videoId {
    final $$VideosTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.videoId,
      referencedTable: $db.videos,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$VideosTableFilterComposer(
            $db: $db,
            $table: $db.videos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ItensDaColecaoTableOrderingComposer
    extends Composer<_$Banco, $ItensDaColecaoTable> {
  $$ItensDaColecaoTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<DateTime> get atualizadoEm => $composableBuilder(
    column: $table.atualizadoEm,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get deletadoEm => $composableBuilder(
    column: $table.deletadoEm,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get ordem => $composableBuilder(
    column: $table.ordem,
    builder: (column) => ColumnOrderings(column),
  );

  $$ColecoesTableOrderingComposer get colecaoId {
    final $$ColecoesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.colecaoId,
      referencedTable: $db.colecoes,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ColecoesTableOrderingComposer(
            $db: $db,
            $table: $db.colecoes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$VideosTableOrderingComposer get videoId {
    final $$VideosTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.videoId,
      referencedTable: $db.videos,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$VideosTableOrderingComposer(
            $db: $db,
            $table: $db.videos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ItensDaColecaoTableAnnotationComposer
    extends Composer<_$Banco, $ItensDaColecaoTable> {
  $$ItensDaColecaoTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<DateTime> get atualizadoEm => $composableBuilder(
    column: $table.atualizadoEm,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get deletadoEm => $composableBuilder(
    column: $table.deletadoEm,
    builder: (column) => column,
  );

  GeneratedColumn<int> get ordem =>
      $composableBuilder(column: $table.ordem, builder: (column) => column);

  $$ColecoesTableAnnotationComposer get colecaoId {
    final $$ColecoesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.colecaoId,
      referencedTable: $db.colecoes,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ColecoesTableAnnotationComposer(
            $db: $db,
            $table: $db.colecoes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$VideosTableAnnotationComposer get videoId {
    final $$VideosTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.videoId,
      referencedTable: $db.videos,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$VideosTableAnnotationComposer(
            $db: $db,
            $table: $db.videos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ItensDaColecaoTableTableManager
    extends
        RootTableManager<
          _$Banco,
          $ItensDaColecaoTable,
          ItemDaColecao,
          $$ItensDaColecaoTableFilterComposer,
          $$ItensDaColecaoTableOrderingComposer,
          $$ItensDaColecaoTableAnnotationComposer,
          $$ItensDaColecaoTableCreateCompanionBuilder,
          $$ItensDaColecaoTableUpdateCompanionBuilder,
          (ItemDaColecao, $$ItensDaColecaoTableReferences),
          ItemDaColecao,
          PrefetchHooks Function({bool colecaoId, bool videoId})
        > {
  $$ItensDaColecaoTableTableManager(_$Banco db, $ItensDaColecaoTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ItensDaColecaoTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ItensDaColecaoTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ItensDaColecaoTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<DateTime?> atualizadoEm = const Value.absent(),
                Value<DateTime?> deletadoEm = const Value.absent(),
                Value<String> colecaoId = const Value.absent(),
                Value<String> videoId = const Value.absent(),
                Value<int> ordem = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ItensDaColecaoCompanion(
                atualizadoEm: atualizadoEm,
                deletadoEm: deletadoEm,
                colecaoId: colecaoId,
                videoId: videoId,
                ordem: ordem,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                Value<DateTime?> atualizadoEm = const Value.absent(),
                Value<DateTime?> deletadoEm = const Value.absent(),
                required String colecaoId,
                required String videoId,
                Value<int> ordem = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ItensDaColecaoCompanion.insert(
                atualizadoEm: atualizadoEm,
                deletadoEm: deletadoEm,
                colecaoId: colecaoId,
                videoId: videoId,
                ordem: ordem,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$ItensDaColecaoTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({colecaoId = false, videoId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (colecaoId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.colecaoId,
                        referencedTable: $$ItensDaColecaoTableReferences
                            ._colecaoIdTable(db),
                        referencedColumn: $$ItensDaColecaoTableReferences
                            ._colecaoIdTable(db)
                            .id,
                      ) as T;
                    }
                    if (videoId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.videoId,
                        referencedTable: $$ItensDaColecaoTableReferences
                            ._videoIdTable(db),
                        referencedColumn: $$ItensDaColecaoTableReferences
                            ._videoIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$ItensDaColecaoTableProcessedTableManager =
    ProcessedTableManager<
      _$Banco,
      $ItensDaColecaoTable,
      ItemDaColecao,
      $$ItensDaColecaoTableFilterComposer,
      $$ItensDaColecaoTableOrderingComposer,
      $$ItensDaColecaoTableAnnotationComposer,
      $$ItensDaColecaoTableCreateCompanionBuilder,
      $$ItensDaColecaoTableUpdateCompanionBuilder,
      (ItemDaColecao, $$ItensDaColecaoTableReferences),
      ItemDaColecao,
      PrefetchHooks Function({bool colecaoId, bool videoId})
    >;
typedef $$AcessosDoPerfilTableCreateCompanionBuilder =
    AcessosDoPerfilCompanion Function({
      Value<DateTime?> atualizadoEm,
      Value<DateTime?> deletadoEm,
      required String perfilId,
      required String colecaoId,
      Value<int> rowid,
    });
typedef $$AcessosDoPerfilTableUpdateCompanionBuilder =
    AcessosDoPerfilCompanion Function({
      Value<DateTime?> atualizadoEm,
      Value<DateTime?> deletadoEm,
      Value<String> perfilId,
      Value<String> colecaoId,
      Value<int> rowid,
    });

final class $$AcessosDoPerfilTableReferences
    extends BaseReferences<_$Banco, $AcessosDoPerfilTable, AcessoDoPerfil> {
  $$AcessosDoPerfilTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $PerfisDeCriancaTable _perfilIdTable(_$Banco db) => db.perfisDeCrianca
      .createAlias('acessos_do_perfil__perfil_id__perfis_de_crianca__id');

  $$PerfisDeCriancaTableProcessedTableManager get perfilId {
    final $_column = $_itemColumn<String>('perfil_id')!;

    final manager = $$PerfisDeCriancaTableTableManager(
      $_db,
      $_db.perfisDeCrianca,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_perfilIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $ColecoesTable _colecaoIdTable(_$Banco db) =>
      db.colecoes.createAlias('acessos_do_perfil__colecao_id__colecoes__id');

  $$ColecoesTableProcessedTableManager get colecaoId {
    final $_column = $_itemColumn<String>('colecao_id')!;

    final manager = $$ColecoesTableTableManager(
      $_db,
      $_db.colecoes,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_colecaoIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$AcessosDoPerfilTableFilterComposer
    extends Composer<_$Banco, $AcessosDoPerfilTable> {
  $$AcessosDoPerfilTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<DateTime> get atualizadoEm => $composableBuilder(
    column: $table.atualizadoEm,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get deletadoEm => $composableBuilder(
    column: $table.deletadoEm,
    builder: (column) => ColumnFilters(column),
  );

  $$PerfisDeCriancaTableFilterComposer get perfilId {
    final $$PerfisDeCriancaTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.perfilId,
      referencedTable: $db.perfisDeCrianca,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PerfisDeCriancaTableFilterComposer(
            $db: $db,
            $table: $db.perfisDeCrianca,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ColecoesTableFilterComposer get colecaoId {
    final $$ColecoesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.colecaoId,
      referencedTable: $db.colecoes,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ColecoesTableFilterComposer(
            $db: $db,
            $table: $db.colecoes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$AcessosDoPerfilTableOrderingComposer
    extends Composer<_$Banco, $AcessosDoPerfilTable> {
  $$AcessosDoPerfilTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<DateTime> get atualizadoEm => $composableBuilder(
    column: $table.atualizadoEm,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get deletadoEm => $composableBuilder(
    column: $table.deletadoEm,
    builder: (column) => ColumnOrderings(column),
  );

  $$PerfisDeCriancaTableOrderingComposer get perfilId {
    final $$PerfisDeCriancaTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.perfilId,
      referencedTable: $db.perfisDeCrianca,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PerfisDeCriancaTableOrderingComposer(
            $db: $db,
            $table: $db.perfisDeCrianca,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ColecoesTableOrderingComposer get colecaoId {
    final $$ColecoesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.colecaoId,
      referencedTable: $db.colecoes,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ColecoesTableOrderingComposer(
            $db: $db,
            $table: $db.colecoes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$AcessosDoPerfilTableAnnotationComposer
    extends Composer<_$Banco, $AcessosDoPerfilTable> {
  $$AcessosDoPerfilTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<DateTime> get atualizadoEm => $composableBuilder(
    column: $table.atualizadoEm,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get deletadoEm => $composableBuilder(
    column: $table.deletadoEm,
    builder: (column) => column,
  );

  $$PerfisDeCriancaTableAnnotationComposer get perfilId {
    final $$PerfisDeCriancaTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.perfilId,
      referencedTable: $db.perfisDeCrianca,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PerfisDeCriancaTableAnnotationComposer(
            $db: $db,
            $table: $db.perfisDeCrianca,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ColecoesTableAnnotationComposer get colecaoId {
    final $$ColecoesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.colecaoId,
      referencedTable: $db.colecoes,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ColecoesTableAnnotationComposer(
            $db: $db,
            $table: $db.colecoes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$AcessosDoPerfilTableTableManager
    extends
        RootTableManager<
          _$Banco,
          $AcessosDoPerfilTable,
          AcessoDoPerfil,
          $$AcessosDoPerfilTableFilterComposer,
          $$AcessosDoPerfilTableOrderingComposer,
          $$AcessosDoPerfilTableAnnotationComposer,
          $$AcessosDoPerfilTableCreateCompanionBuilder,
          $$AcessosDoPerfilTableUpdateCompanionBuilder,
          (AcessoDoPerfil, $$AcessosDoPerfilTableReferences),
          AcessoDoPerfil,
          PrefetchHooks Function({bool perfilId, bool colecaoId})
        > {
  $$AcessosDoPerfilTableTableManager(_$Banco db, $AcessosDoPerfilTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AcessosDoPerfilTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AcessosDoPerfilTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AcessosDoPerfilTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<DateTime?> atualizadoEm = const Value.absent(),
                Value<DateTime?> deletadoEm = const Value.absent(),
                Value<String> perfilId = const Value.absent(),
                Value<String> colecaoId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AcessosDoPerfilCompanion(
                atualizadoEm: atualizadoEm,
                deletadoEm: deletadoEm,
                perfilId: perfilId,
                colecaoId: colecaoId,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                Value<DateTime?> atualizadoEm = const Value.absent(),
                Value<DateTime?> deletadoEm = const Value.absent(),
                required String perfilId,
                required String colecaoId,
                Value<int> rowid = const Value.absent(),
              }) => AcessosDoPerfilCompanion.insert(
                atualizadoEm: atualizadoEm,
                deletadoEm: deletadoEm,
                perfilId: perfilId,
                colecaoId: colecaoId,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$AcessosDoPerfilTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({perfilId = false, colecaoId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (perfilId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.perfilId,
                        referencedTable: $$AcessosDoPerfilTableReferences
                            ._perfilIdTable(db),
                        referencedColumn: $$AcessosDoPerfilTableReferences
                            ._perfilIdTable(db)
                            .id,
                      ) as T;
                    }
                    if (colecaoId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.colecaoId,
                        referencedTable: $$AcessosDoPerfilTableReferences
                            ._colecaoIdTable(db),
                        referencedColumn: $$AcessosDoPerfilTableReferences
                            ._colecaoIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$AcessosDoPerfilTableProcessedTableManager =
    ProcessedTableManager<
      _$Banco,
      $AcessosDoPerfilTable,
      AcessoDoPerfil,
      $$AcessosDoPerfilTableFilterComposer,
      $$AcessosDoPerfilTableOrderingComposer,
      $$AcessosDoPerfilTableAnnotationComposer,
      $$AcessosDoPerfilTableCreateCompanionBuilder,
      $$AcessosDoPerfilTableUpdateCompanionBuilder,
      (AcessoDoPerfil, $$AcessosDoPerfilTableReferences),
      AcessoDoPerfil,
      PrefetchHooks Function({bool perfilId, bool colecaoId})
    >;
typedef $$RegrasDeTempoTableCreateCompanionBuilder =
    RegrasDeTempoCompanion Function({
      required String id,
      Value<DateTime?> atualizadoEm,
      Value<DateTime?> deletadoEm,
      required String perfilId,
      Value<int?> minutosPorDia,
      Value<int?> horaInicio,
      Value<int?> horaFim,
      Value<String> diasSemana,
      Value<int?> videosPorSessao,
      Value<int> rowid,
    });
typedef $$RegrasDeTempoTableUpdateCompanionBuilder =
    RegrasDeTempoCompanion Function({
      Value<String> id,
      Value<DateTime?> atualizadoEm,
      Value<DateTime?> deletadoEm,
      Value<String> perfilId,
      Value<int?> minutosPorDia,
      Value<int?> horaInicio,
      Value<int?> horaFim,
      Value<String> diasSemana,
      Value<int?> videosPorSessao,
      Value<int> rowid,
    });

final class $$RegrasDeTempoTableReferences
    extends BaseReferences<_$Banco, $RegrasDeTempoTable, RegraDeTempo> {
  $$RegrasDeTempoTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $PerfisDeCriancaTable _perfilIdTable(_$Banco db) => db.perfisDeCrianca
      .createAlias('regras_de_tempo__perfil_id__perfis_de_crianca__id');

  $$PerfisDeCriancaTableProcessedTableManager get perfilId {
    final $_column = $_itemColumn<String>('perfil_id')!;

    final manager = $$PerfisDeCriancaTableTableManager(
      $_db,
      $_db.perfisDeCrianca,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_perfilIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$RegrasDeTempoTableFilterComposer
    extends Composer<_$Banco, $RegrasDeTempoTable> {
  $$RegrasDeTempoTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get atualizadoEm => $composableBuilder(
    column: $table.atualizadoEm,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get deletadoEm => $composableBuilder(
    column: $table.deletadoEm,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get minutosPorDia => $composableBuilder(
    column: $table.minutosPorDia,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get horaInicio => $composableBuilder(
    column: $table.horaInicio,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get horaFim => $composableBuilder(
    column: $table.horaFim,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get diasSemana => $composableBuilder(
    column: $table.diasSemana,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get videosPorSessao => $composableBuilder(
    column: $table.videosPorSessao,
    builder: (column) => ColumnFilters(column),
  );

  $$PerfisDeCriancaTableFilterComposer get perfilId {
    final $$PerfisDeCriancaTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.perfilId,
      referencedTable: $db.perfisDeCrianca,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PerfisDeCriancaTableFilterComposer(
            $db: $db,
            $table: $db.perfisDeCrianca,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$RegrasDeTempoTableOrderingComposer
    extends Composer<_$Banco, $RegrasDeTempoTable> {
  $$RegrasDeTempoTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get atualizadoEm => $composableBuilder(
    column: $table.atualizadoEm,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get deletadoEm => $composableBuilder(
    column: $table.deletadoEm,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get minutosPorDia => $composableBuilder(
    column: $table.minutosPorDia,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get horaInicio => $composableBuilder(
    column: $table.horaInicio,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get horaFim => $composableBuilder(
    column: $table.horaFim,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get diasSemana => $composableBuilder(
    column: $table.diasSemana,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get videosPorSessao => $composableBuilder(
    column: $table.videosPorSessao,
    builder: (column) => ColumnOrderings(column),
  );

  $$PerfisDeCriancaTableOrderingComposer get perfilId {
    final $$PerfisDeCriancaTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.perfilId,
      referencedTable: $db.perfisDeCrianca,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PerfisDeCriancaTableOrderingComposer(
            $db: $db,
            $table: $db.perfisDeCrianca,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$RegrasDeTempoTableAnnotationComposer
    extends Composer<_$Banco, $RegrasDeTempoTable> {
  $$RegrasDeTempoTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get atualizadoEm => $composableBuilder(
    column: $table.atualizadoEm,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get deletadoEm => $composableBuilder(
    column: $table.deletadoEm,
    builder: (column) => column,
  );

  GeneratedColumn<int> get minutosPorDia => $composableBuilder(
    column: $table.minutosPorDia,
    builder: (column) => column,
  );

  GeneratedColumn<int> get horaInicio => $composableBuilder(
    column: $table.horaInicio,
    builder: (column) => column,
  );

  GeneratedColumn<int> get horaFim =>
      $composableBuilder(column: $table.horaFim, builder: (column) => column);

  GeneratedColumn<String> get diasSemana => $composableBuilder(
    column: $table.diasSemana,
    builder: (column) => column,
  );

  GeneratedColumn<int> get videosPorSessao => $composableBuilder(
    column: $table.videosPorSessao,
    builder: (column) => column,
  );

  $$PerfisDeCriancaTableAnnotationComposer get perfilId {
    final $$PerfisDeCriancaTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.perfilId,
      referencedTable: $db.perfisDeCrianca,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PerfisDeCriancaTableAnnotationComposer(
            $db: $db,
            $table: $db.perfisDeCrianca,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$RegrasDeTempoTableTableManager
    extends
        RootTableManager<
          _$Banco,
          $RegrasDeTempoTable,
          RegraDeTempo,
          $$RegrasDeTempoTableFilterComposer,
          $$RegrasDeTempoTableOrderingComposer,
          $$RegrasDeTempoTableAnnotationComposer,
          $$RegrasDeTempoTableCreateCompanionBuilder,
          $$RegrasDeTempoTableUpdateCompanionBuilder,
          (RegraDeTempo, $$RegrasDeTempoTableReferences),
          RegraDeTempo,
          PrefetchHooks Function({bool perfilId})
        > {
  $$RegrasDeTempoTableTableManager(_$Banco db, $RegrasDeTempoTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$RegrasDeTempoTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$RegrasDeTempoTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$RegrasDeTempoTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<DateTime?> atualizadoEm = const Value.absent(),
                Value<DateTime?> deletadoEm = const Value.absent(),
                Value<String> perfilId = const Value.absent(),
                Value<int?> minutosPorDia = const Value.absent(),
                Value<int?> horaInicio = const Value.absent(),
                Value<int?> horaFim = const Value.absent(),
                Value<String> diasSemana = const Value.absent(),
                Value<int?> videosPorSessao = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => RegrasDeTempoCompanion(
                id: id,
                atualizadoEm: atualizadoEm,
                deletadoEm: deletadoEm,
                perfilId: perfilId,
                minutosPorDia: minutosPorDia,
                horaInicio: horaInicio,
                horaFim: horaFim,
                diasSemana: diasSemana,
                videosPorSessao: videosPorSessao,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                Value<DateTime?> atualizadoEm = const Value.absent(),
                Value<DateTime?> deletadoEm = const Value.absent(),
                required String perfilId,
                Value<int?> minutosPorDia = const Value.absent(),
                Value<int?> horaInicio = const Value.absent(),
                Value<int?> horaFim = const Value.absent(),
                Value<String> diasSemana = const Value.absent(),
                Value<int?> videosPorSessao = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => RegrasDeTempoCompanion.insert(
                id: id,
                atualizadoEm: atualizadoEm,
                deletadoEm: deletadoEm,
                perfilId: perfilId,
                minutosPorDia: minutosPorDia,
                horaInicio: horaInicio,
                horaFim: horaFim,
                diasSemana: diasSemana,
                videosPorSessao: videosPorSessao,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$RegrasDeTempoTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({perfilId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (perfilId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.perfilId,
                        referencedTable: $$RegrasDeTempoTableReferences
                            ._perfilIdTable(db),
                        referencedColumn: $$RegrasDeTempoTableReferences
                            ._perfilIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$RegrasDeTempoTableProcessedTableManager =
    ProcessedTableManager<
      _$Banco,
      $RegrasDeTempoTable,
      RegraDeTempo,
      $$RegrasDeTempoTableFilterComposer,
      $$RegrasDeTempoTableOrderingComposer,
      $$RegrasDeTempoTableAnnotationComposer,
      $$RegrasDeTempoTableCreateCompanionBuilder,
      $$RegrasDeTempoTableUpdateCompanionBuilder,
      (RegraDeTempo, $$RegrasDeTempoTableReferences),
      RegraDeTempo,
      PrefetchHooks Function({bool perfilId})
    >;
typedef $$EventosDeReproducaoTableCreateCompanionBuilder =
    EventosDeReproducaoCompanion Function({
      required String id,
      required String perfilId,
      required String videoId,
      required DateTime iniciadoEm,
      Value<int> segundosAssistidos,
      Value<int> posicaoSeg,
      Value<bool> concluido,
      Value<int> rowid,
    });
typedef $$EventosDeReproducaoTableUpdateCompanionBuilder =
    EventosDeReproducaoCompanion Function({
      Value<String> id,
      Value<String> perfilId,
      Value<String> videoId,
      Value<DateTime> iniciadoEm,
      Value<int> segundosAssistidos,
      Value<int> posicaoSeg,
      Value<bool> concluido,
      Value<int> rowid,
    });

final class $$EventosDeReproducaoTableReferences
    extends
        BaseReferences<_$Banco, $EventosDeReproducaoTable, EventoDeReproducao> {
  $$EventosDeReproducaoTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $PerfisDeCriancaTable _perfilIdTable(_$Banco db) => db.perfisDeCrianca
      .createAlias('eventos_de_reproducao__perfil_id__perfis_de_crianca__id');

  $$PerfisDeCriancaTableProcessedTableManager get perfilId {
    final $_column = $_itemColumn<String>('perfil_id')!;

    final manager = $$PerfisDeCriancaTableTableManager(
      $_db,
      $_db.perfisDeCrianca,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_perfilIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $VideosTable _videoIdTable(_$Banco db) =>
      db.videos.createAlias('eventos_de_reproducao__video_id__videos__id');

  $$VideosTableProcessedTableManager get videoId {
    final $_column = $_itemColumn<String>('video_id')!;

    final manager = $$VideosTableTableManager(
      $_db,
      $_db.videos,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_videoIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$EventosDeReproducaoTableFilterComposer
    extends Composer<_$Banco, $EventosDeReproducaoTable> {
  $$EventosDeReproducaoTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get iniciadoEm => $composableBuilder(
    column: $table.iniciadoEm,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get segundosAssistidos => $composableBuilder(
    column: $table.segundosAssistidos,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get posicaoSeg => $composableBuilder(
    column: $table.posicaoSeg,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get concluido => $composableBuilder(
    column: $table.concluido,
    builder: (column) => ColumnFilters(column),
  );

  $$PerfisDeCriancaTableFilterComposer get perfilId {
    final $$PerfisDeCriancaTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.perfilId,
      referencedTable: $db.perfisDeCrianca,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PerfisDeCriancaTableFilterComposer(
            $db: $db,
            $table: $db.perfisDeCrianca,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$VideosTableFilterComposer get videoId {
    final $$VideosTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.videoId,
      referencedTable: $db.videos,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$VideosTableFilterComposer(
            $db: $db,
            $table: $db.videos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$EventosDeReproducaoTableOrderingComposer
    extends Composer<_$Banco, $EventosDeReproducaoTable> {
  $$EventosDeReproducaoTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get iniciadoEm => $composableBuilder(
    column: $table.iniciadoEm,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get segundosAssistidos => $composableBuilder(
    column: $table.segundosAssistidos,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get posicaoSeg => $composableBuilder(
    column: $table.posicaoSeg,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get concluido => $composableBuilder(
    column: $table.concluido,
    builder: (column) => ColumnOrderings(column),
  );

  $$PerfisDeCriancaTableOrderingComposer get perfilId {
    final $$PerfisDeCriancaTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.perfilId,
      referencedTable: $db.perfisDeCrianca,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PerfisDeCriancaTableOrderingComposer(
            $db: $db,
            $table: $db.perfisDeCrianca,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$VideosTableOrderingComposer get videoId {
    final $$VideosTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.videoId,
      referencedTable: $db.videos,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$VideosTableOrderingComposer(
            $db: $db,
            $table: $db.videos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$EventosDeReproducaoTableAnnotationComposer
    extends Composer<_$Banco, $EventosDeReproducaoTable> {
  $$EventosDeReproducaoTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get iniciadoEm => $composableBuilder(
    column: $table.iniciadoEm,
    builder: (column) => column,
  );

  GeneratedColumn<int> get segundosAssistidos => $composableBuilder(
    column: $table.segundosAssistidos,
    builder: (column) => column,
  );

  GeneratedColumn<int> get posicaoSeg => $composableBuilder(
    column: $table.posicaoSeg,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get concluido =>
      $composableBuilder(column: $table.concluido, builder: (column) => column);

  $$PerfisDeCriancaTableAnnotationComposer get perfilId {
    final $$PerfisDeCriancaTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.perfilId,
      referencedTable: $db.perfisDeCrianca,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PerfisDeCriancaTableAnnotationComposer(
            $db: $db,
            $table: $db.perfisDeCrianca,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$VideosTableAnnotationComposer get videoId {
    final $$VideosTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.videoId,
      referencedTable: $db.videos,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$VideosTableAnnotationComposer(
            $db: $db,
            $table: $db.videos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$EventosDeReproducaoTableTableManager
    extends
        RootTableManager<
          _$Banco,
          $EventosDeReproducaoTable,
          EventoDeReproducao,
          $$EventosDeReproducaoTableFilterComposer,
          $$EventosDeReproducaoTableOrderingComposer,
          $$EventosDeReproducaoTableAnnotationComposer,
          $$EventosDeReproducaoTableCreateCompanionBuilder,
          $$EventosDeReproducaoTableUpdateCompanionBuilder,
          (EventoDeReproducao, $$EventosDeReproducaoTableReferences),
          EventoDeReproducao,
          PrefetchHooks Function({bool perfilId, bool videoId})
        > {
  $$EventosDeReproducaoTableTableManager(
    _$Banco db,
    $EventosDeReproducaoTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$EventosDeReproducaoTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$EventosDeReproducaoTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$EventosDeReproducaoTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> perfilId = const Value.absent(),
                Value<String> videoId = const Value.absent(),
                Value<DateTime> iniciadoEm = const Value.absent(),
                Value<int> segundosAssistidos = const Value.absent(),
                Value<int> posicaoSeg = const Value.absent(),
                Value<bool> concluido = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => EventosDeReproducaoCompanion(
                id: id,
                perfilId: perfilId,
                videoId: videoId,
                iniciadoEm: iniciadoEm,
                segundosAssistidos: segundosAssistidos,
                posicaoSeg: posicaoSeg,
                concluido: concluido,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String perfilId,
                required String videoId,
                required DateTime iniciadoEm,
                Value<int> segundosAssistidos = const Value.absent(),
                Value<int> posicaoSeg = const Value.absent(),
                Value<bool> concluido = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => EventosDeReproducaoCompanion.insert(
                id: id,
                perfilId: perfilId,
                videoId: videoId,
                iniciadoEm: iniciadoEm,
                segundosAssistidos: segundosAssistidos,
                posicaoSeg: posicaoSeg,
                concluido: concluido,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$EventosDeReproducaoTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({perfilId = false, videoId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (perfilId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.perfilId,
                        referencedTable: $$EventosDeReproducaoTableReferences
                            ._perfilIdTable(db),
                        referencedColumn: $$EventosDeReproducaoTableReferences
                            ._perfilIdTable(db)
                            .id,
                      ) as T;
                    }
                    if (videoId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.videoId,
                        referencedTable: $$EventosDeReproducaoTableReferences
                            ._videoIdTable(db),
                        referencedColumn: $$EventosDeReproducaoTableReferences
                            ._videoIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$EventosDeReproducaoTableProcessedTableManager =
    ProcessedTableManager<
      _$Banco,
      $EventosDeReproducaoTable,
      EventoDeReproducao,
      $$EventosDeReproducaoTableFilterComposer,
      $$EventosDeReproducaoTableOrderingComposer,
      $$EventosDeReproducaoTableAnnotationComposer,
      $$EventosDeReproducaoTableCreateCompanionBuilder,
      $$EventosDeReproducaoTableUpdateCompanionBuilder,
      (EventoDeReproducao, $$EventosDeReproducaoTableReferences),
      EventoDeReproducao,
      PrefetchHooks Function({bool perfilId, bool videoId})
    >;
typedef $$ExtrasDeTempoTableCreateCompanionBuilder =
    ExtrasDeTempoCompanion Function({
      required String id,
      required String perfilId,
      required DateTime dia,
      required int minutos,
      required DateTime concedidoEm,
      Value<int> rowid,
    });
typedef $$ExtrasDeTempoTableUpdateCompanionBuilder =
    ExtrasDeTempoCompanion Function({
      Value<String> id,
      Value<String> perfilId,
      Value<DateTime> dia,
      Value<int> minutos,
      Value<DateTime> concedidoEm,
      Value<int> rowid,
    });

final class $$ExtrasDeTempoTableReferences
    extends BaseReferences<_$Banco, $ExtrasDeTempoTable, ExtraDeTempo> {
  $$ExtrasDeTempoTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $PerfisDeCriancaTable _perfilIdTable(_$Banco db) => db.perfisDeCrianca
      .createAlias('extras_de_tempo__perfil_id__perfis_de_crianca__id');

  $$PerfisDeCriancaTableProcessedTableManager get perfilId {
    final $_column = $_itemColumn<String>('perfil_id')!;

    final manager = $$PerfisDeCriancaTableTableManager(
      $_db,
      $_db.perfisDeCrianca,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_perfilIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$ExtrasDeTempoTableFilterComposer
    extends Composer<_$Banco, $ExtrasDeTempoTable> {
  $$ExtrasDeTempoTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get dia => $composableBuilder(
    column: $table.dia,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get minutos => $composableBuilder(
    column: $table.minutos,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get concedidoEm => $composableBuilder(
    column: $table.concedidoEm,
    builder: (column) => ColumnFilters(column),
  );

  $$PerfisDeCriancaTableFilterComposer get perfilId {
    final $$PerfisDeCriancaTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.perfilId,
      referencedTable: $db.perfisDeCrianca,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PerfisDeCriancaTableFilterComposer(
            $db: $db,
            $table: $db.perfisDeCrianca,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ExtrasDeTempoTableOrderingComposer
    extends Composer<_$Banco, $ExtrasDeTempoTable> {
  $$ExtrasDeTempoTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get dia => $composableBuilder(
    column: $table.dia,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get minutos => $composableBuilder(
    column: $table.minutos,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get concedidoEm => $composableBuilder(
    column: $table.concedidoEm,
    builder: (column) => ColumnOrderings(column),
  );

  $$PerfisDeCriancaTableOrderingComposer get perfilId {
    final $$PerfisDeCriancaTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.perfilId,
      referencedTable: $db.perfisDeCrianca,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PerfisDeCriancaTableOrderingComposer(
            $db: $db,
            $table: $db.perfisDeCrianca,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ExtrasDeTempoTableAnnotationComposer
    extends Composer<_$Banco, $ExtrasDeTempoTable> {
  $$ExtrasDeTempoTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get dia =>
      $composableBuilder(column: $table.dia, builder: (column) => column);

  GeneratedColumn<int> get minutos =>
      $composableBuilder(column: $table.minutos, builder: (column) => column);

  GeneratedColumn<DateTime> get concedidoEm => $composableBuilder(
    column: $table.concedidoEm,
    builder: (column) => column,
  );

  $$PerfisDeCriancaTableAnnotationComposer get perfilId {
    final $$PerfisDeCriancaTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.perfilId,
      referencedTable: $db.perfisDeCrianca,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PerfisDeCriancaTableAnnotationComposer(
            $db: $db,
            $table: $db.perfisDeCrianca,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ExtrasDeTempoTableTableManager
    extends
        RootTableManager<
          _$Banco,
          $ExtrasDeTempoTable,
          ExtraDeTempo,
          $$ExtrasDeTempoTableFilterComposer,
          $$ExtrasDeTempoTableOrderingComposer,
          $$ExtrasDeTempoTableAnnotationComposer,
          $$ExtrasDeTempoTableCreateCompanionBuilder,
          $$ExtrasDeTempoTableUpdateCompanionBuilder,
          (ExtraDeTempo, $$ExtrasDeTempoTableReferences),
          ExtraDeTempo,
          PrefetchHooks Function({bool perfilId})
        > {
  $$ExtrasDeTempoTableTableManager(_$Banco db, $ExtrasDeTempoTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ExtrasDeTempoTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ExtrasDeTempoTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ExtrasDeTempoTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> perfilId = const Value.absent(),
                Value<DateTime> dia = const Value.absent(),
                Value<int> minutos = const Value.absent(),
                Value<DateTime> concedidoEm = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ExtrasDeTempoCompanion(
                id: id,
                perfilId: perfilId,
                dia: dia,
                minutos: minutos,
                concedidoEm: concedidoEm,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String perfilId,
                required DateTime dia,
                required int minutos,
                required DateTime concedidoEm,
                Value<int> rowid = const Value.absent(),
              }) => ExtrasDeTempoCompanion.insert(
                id: id,
                perfilId: perfilId,
                dia: dia,
                minutos: minutos,
                concedidoEm: concedidoEm,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$ExtrasDeTempoTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({perfilId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (perfilId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.perfilId,
                        referencedTable: $$ExtrasDeTempoTableReferences
                            ._perfilIdTable(db),
                        referencedColumn: $$ExtrasDeTempoTableReferences
                            ._perfilIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$ExtrasDeTempoTableProcessedTableManager =
    ProcessedTableManager<
      _$Banco,
      $ExtrasDeTempoTable,
      ExtraDeTempo,
      $$ExtrasDeTempoTableFilterComposer,
      $$ExtrasDeTempoTableOrderingComposer,
      $$ExtrasDeTempoTableAnnotationComposer,
      $$ExtrasDeTempoTableCreateCompanionBuilder,
      $$ExtrasDeTempoTableUpdateCompanionBuilder,
      (ExtraDeTempo, $$ExtrasDeTempoTableReferences),
      ExtraDeTempo,
      PrefetchHooks Function({bool perfilId})
    >;
typedef $$UsosDeAppsTableCreateCompanionBuilder = UsosDeAppsCompanion Function({
  required String id,
  required String perfilId,
  Value<String?> pacote,
  required DateTime iniciadoEm,
  Value<int> segundos,
  Value<int> rowid,
});
typedef $$UsosDeAppsTableUpdateCompanionBuilder = UsosDeAppsCompanion Function({
  Value<String> id,
  Value<String> perfilId,
  Value<String?> pacote,
  Value<DateTime> iniciadoEm,
  Value<int> segundos,
  Value<int> rowid,
});

final class $$UsosDeAppsTableReferences
    extends BaseReferences<_$Banco, $UsosDeAppsTable, UsoDeApp> {
  $$UsosDeAppsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $PerfisDeCriancaTable _perfilIdTable(_$Banco db) => db.perfisDeCrianca
      .createAlias('usos_de_apps__perfil_id__perfis_de_crianca__id');

  $$PerfisDeCriancaTableProcessedTableManager get perfilId {
    final $_column = $_itemColumn<String>('perfil_id')!;

    final manager = $$PerfisDeCriancaTableTableManager(
      $_db,
      $_db.perfisDeCrianca,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_perfilIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$UsosDeAppsTableFilterComposer
    extends Composer<_$Banco, $UsosDeAppsTable> {
  $$UsosDeAppsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get pacote => $composableBuilder(
    column: $table.pacote,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get iniciadoEm => $composableBuilder(
    column: $table.iniciadoEm,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get segundos => $composableBuilder(
    column: $table.segundos,
    builder: (column) => ColumnFilters(column),
  );

  $$PerfisDeCriancaTableFilterComposer get perfilId {
    final $$PerfisDeCriancaTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.perfilId,
      referencedTable: $db.perfisDeCrianca,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PerfisDeCriancaTableFilterComposer(
            $db: $db,
            $table: $db.perfisDeCrianca,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$UsosDeAppsTableOrderingComposer
    extends Composer<_$Banco, $UsosDeAppsTable> {
  $$UsosDeAppsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get pacote => $composableBuilder(
    column: $table.pacote,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get iniciadoEm => $composableBuilder(
    column: $table.iniciadoEm,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get segundos => $composableBuilder(
    column: $table.segundos,
    builder: (column) => ColumnOrderings(column),
  );

  $$PerfisDeCriancaTableOrderingComposer get perfilId {
    final $$PerfisDeCriancaTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.perfilId,
      referencedTable: $db.perfisDeCrianca,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PerfisDeCriancaTableOrderingComposer(
            $db: $db,
            $table: $db.perfisDeCrianca,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$UsosDeAppsTableAnnotationComposer
    extends Composer<_$Banco, $UsosDeAppsTable> {
  $$UsosDeAppsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get pacote =>
      $composableBuilder(column: $table.pacote, builder: (column) => column);

  GeneratedColumn<DateTime> get iniciadoEm => $composableBuilder(
    column: $table.iniciadoEm,
    builder: (column) => column,
  );

  GeneratedColumn<int> get segundos =>
      $composableBuilder(column: $table.segundos, builder: (column) => column);

  $$PerfisDeCriancaTableAnnotationComposer get perfilId {
    final $$PerfisDeCriancaTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.perfilId,
      referencedTable: $db.perfisDeCrianca,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PerfisDeCriancaTableAnnotationComposer(
            $db: $db,
            $table: $db.perfisDeCrianca,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$UsosDeAppsTableTableManager
    extends
        RootTableManager<
          _$Banco,
          $UsosDeAppsTable,
          UsoDeApp,
          $$UsosDeAppsTableFilterComposer,
          $$UsosDeAppsTableOrderingComposer,
          $$UsosDeAppsTableAnnotationComposer,
          $$UsosDeAppsTableCreateCompanionBuilder,
          $$UsosDeAppsTableUpdateCompanionBuilder,
          (UsoDeApp, $$UsosDeAppsTableReferences),
          UsoDeApp,
          PrefetchHooks Function({bool perfilId})
        > {
  $$UsosDeAppsTableTableManager(_$Banco db, $UsosDeAppsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$UsosDeAppsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$UsosDeAppsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$UsosDeAppsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> perfilId = const Value.absent(),
                Value<String?> pacote = const Value.absent(),
                Value<DateTime> iniciadoEm = const Value.absent(),
                Value<int> segundos = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => UsosDeAppsCompanion(
                id: id,
                perfilId: perfilId,
                pacote: pacote,
                iniciadoEm: iniciadoEm,
                segundos: segundos,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String perfilId,
                Value<String?> pacote = const Value.absent(),
                required DateTime iniciadoEm,
                Value<int> segundos = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => UsosDeAppsCompanion.insert(
                id: id,
                perfilId: perfilId,
                pacote: pacote,
                iniciadoEm: iniciadoEm,
                segundos: segundos,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$UsosDeAppsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({perfilId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (perfilId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.perfilId,
                        referencedTable: $$UsosDeAppsTableReferences
                            ._perfilIdTable(db),
                        referencedColumn: $$UsosDeAppsTableReferences
                            ._perfilIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$UsosDeAppsTableProcessedTableManager =
    ProcessedTableManager<
      _$Banco,
      $UsosDeAppsTable,
      UsoDeApp,
      $$UsosDeAppsTableFilterComposer,
      $$UsosDeAppsTableOrderingComposer,
      $$UsosDeAppsTableAnnotationComposer,
      $$UsosDeAppsTableCreateCompanionBuilder,
      $$UsosDeAppsTableUpdateCompanionBuilder,
      (UsoDeApp, $$UsosDeAppsTableReferences),
      UsoDeApp,
      PrefetchHooks Function({bool perfilId})
    >;
typedef $$RegistrosDeSyncTableCreateCompanionBuilder =
    RegistrosDeSyncCompanion Function({
      required String id,
      required String fonteId,
      required DateTime iniciadoEm,
      Value<DateTime?> terminadoEm,
      Value<int> novos,
      Value<int> recusados,
      Value<String?> erro,
      Value<int> rowid,
    });
typedef $$RegistrosDeSyncTableUpdateCompanionBuilder =
    RegistrosDeSyncCompanion Function({
      Value<String> id,
      Value<String> fonteId,
      Value<DateTime> iniciadoEm,
      Value<DateTime?> terminadoEm,
      Value<int> novos,
      Value<int> recusados,
      Value<String?> erro,
      Value<int> rowid,
    });

final class $$RegistrosDeSyncTableReferences
    extends BaseReferences<_$Banco, $RegistrosDeSyncTable, RegistroDeSync> {
  $$RegistrosDeSyncTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $FontesTable _fonteIdTable(_$Banco db) =>
      db.fontes.createAlias('registros_de_sync__fonte_id__fontes__id');

  $$FontesTableProcessedTableManager get fonteId {
    final $_column = $_itemColumn<String>('fonte_id')!;

    final manager = $$FontesTableTableManager(
      $_db,
      $_db.fontes,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_fonteIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$RegistrosDeSyncTableFilterComposer
    extends Composer<_$Banco, $RegistrosDeSyncTable> {
  $$RegistrosDeSyncTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get iniciadoEm => $composableBuilder(
    column: $table.iniciadoEm,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get terminadoEm => $composableBuilder(
    column: $table.terminadoEm,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get novos => $composableBuilder(
    column: $table.novos,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get recusados => $composableBuilder(
    column: $table.recusados,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get erro => $composableBuilder(
    column: $table.erro,
    builder: (column) => ColumnFilters(column),
  );

  $$FontesTableFilterComposer get fonteId {
    final $$FontesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.fonteId,
      referencedTable: $db.fontes,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FontesTableFilterComposer(
            $db: $db,
            $table: $db.fontes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$RegistrosDeSyncTableOrderingComposer
    extends Composer<_$Banco, $RegistrosDeSyncTable> {
  $$RegistrosDeSyncTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get iniciadoEm => $composableBuilder(
    column: $table.iniciadoEm,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get terminadoEm => $composableBuilder(
    column: $table.terminadoEm,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get novos => $composableBuilder(
    column: $table.novos,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get recusados => $composableBuilder(
    column: $table.recusados,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get erro => $composableBuilder(
    column: $table.erro,
    builder: (column) => ColumnOrderings(column),
  );

  $$FontesTableOrderingComposer get fonteId {
    final $$FontesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.fonteId,
      referencedTable: $db.fontes,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FontesTableOrderingComposer(
            $db: $db,
            $table: $db.fontes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$RegistrosDeSyncTableAnnotationComposer
    extends Composer<_$Banco, $RegistrosDeSyncTable> {
  $$RegistrosDeSyncTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get iniciadoEm => $composableBuilder(
    column: $table.iniciadoEm,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get terminadoEm => $composableBuilder(
    column: $table.terminadoEm,
    builder: (column) => column,
  );

  GeneratedColumn<int> get novos =>
      $composableBuilder(column: $table.novos, builder: (column) => column);

  GeneratedColumn<int> get recusados =>
      $composableBuilder(column: $table.recusados, builder: (column) => column);

  GeneratedColumn<String> get erro =>
      $composableBuilder(column: $table.erro, builder: (column) => column);

  $$FontesTableAnnotationComposer get fonteId {
    final $$FontesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.fonteId,
      referencedTable: $db.fontes,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FontesTableAnnotationComposer(
            $db: $db,
            $table: $db.fontes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$RegistrosDeSyncTableTableManager
    extends
        RootTableManager<
          _$Banco,
          $RegistrosDeSyncTable,
          RegistroDeSync,
          $$RegistrosDeSyncTableFilterComposer,
          $$RegistrosDeSyncTableOrderingComposer,
          $$RegistrosDeSyncTableAnnotationComposer,
          $$RegistrosDeSyncTableCreateCompanionBuilder,
          $$RegistrosDeSyncTableUpdateCompanionBuilder,
          (RegistroDeSync, $$RegistrosDeSyncTableReferences),
          RegistroDeSync,
          PrefetchHooks Function({bool fonteId})
        > {
  $$RegistrosDeSyncTableTableManager(_$Banco db, $RegistrosDeSyncTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$RegistrosDeSyncTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$RegistrosDeSyncTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$RegistrosDeSyncTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> fonteId = const Value.absent(),
                Value<DateTime> iniciadoEm = const Value.absent(),
                Value<DateTime?> terminadoEm = const Value.absent(),
                Value<int> novos = const Value.absent(),
                Value<int> recusados = const Value.absent(),
                Value<String?> erro = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => RegistrosDeSyncCompanion(
                id: id,
                fonteId: fonteId,
                iniciadoEm: iniciadoEm,
                terminadoEm: terminadoEm,
                novos: novos,
                recusados: recusados,
                erro: erro,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String fonteId,
                required DateTime iniciadoEm,
                Value<DateTime?> terminadoEm = const Value.absent(),
                Value<int> novos = const Value.absent(),
                Value<int> recusados = const Value.absent(),
                Value<String?> erro = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => RegistrosDeSyncCompanion.insert(
                id: id,
                fonteId: fonteId,
                iniciadoEm: iniciadoEm,
                terminadoEm: terminadoEm,
                novos: novos,
                recusados: recusados,
                erro: erro,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$RegistrosDeSyncTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({fonteId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (fonteId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.fonteId,
                        referencedTable: $$RegistrosDeSyncTableReferences
                            ._fonteIdTable(db),
                        referencedColumn: $$RegistrosDeSyncTableReferences
                            ._fonteIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$RegistrosDeSyncTableProcessedTableManager =
    ProcessedTableManager<
      _$Banco,
      $RegistrosDeSyncTable,
      RegistroDeSync,
      $$RegistrosDeSyncTableFilterComposer,
      $$RegistrosDeSyncTableOrderingComposer,
      $$RegistrosDeSyncTableAnnotationComposer,
      $$RegistrosDeSyncTableCreateCompanionBuilder,
      $$RegistrosDeSyncTableUpdateCompanionBuilder,
      (RegistroDeSync, $$RegistrosDeSyncTableReferences),
      RegistroDeSync,
      PrefetchHooks Function({bool fonteId})
    >;
typedef $$ConfiguracaoLocalTableCreateCompanionBuilder =
    ConfiguracaoLocalCompanion Function({
      required String id,
      required String pinHash,
      required String pinSalt,
      required DateTime criadoEm,
      Value<int> rowid,
    });
typedef $$ConfiguracaoLocalTableUpdateCompanionBuilder =
    ConfiguracaoLocalCompanion Function({
      Value<String> id,
      Value<String> pinHash,
      Value<String> pinSalt,
      Value<DateTime> criadoEm,
      Value<int> rowid,
    });

class $$ConfiguracaoLocalTableFilterComposer
    extends Composer<_$Banco, $ConfiguracaoLocalTable> {
  $$ConfiguracaoLocalTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get pinHash => $composableBuilder(
    column: $table.pinHash,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get pinSalt => $composableBuilder(
    column: $table.pinSalt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get criadoEm => $composableBuilder(
    column: $table.criadoEm,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ConfiguracaoLocalTableOrderingComposer
    extends Composer<_$Banco, $ConfiguracaoLocalTable> {
  $$ConfiguracaoLocalTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get pinHash => $composableBuilder(
    column: $table.pinHash,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get pinSalt => $composableBuilder(
    column: $table.pinSalt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get criadoEm => $composableBuilder(
    column: $table.criadoEm,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ConfiguracaoLocalTableAnnotationComposer
    extends Composer<_$Banco, $ConfiguracaoLocalTable> {
  $$ConfiguracaoLocalTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get pinHash =>
      $composableBuilder(column: $table.pinHash, builder: (column) => column);

  GeneratedColumn<String> get pinSalt =>
      $composableBuilder(column: $table.pinSalt, builder: (column) => column);

  GeneratedColumn<DateTime> get criadoEm =>
      $composableBuilder(column: $table.criadoEm, builder: (column) => column);
}

class $$ConfiguracaoLocalTableTableManager
    extends
        RootTableManager<
          _$Banco,
          $ConfiguracaoLocalTable,
          ConfiguracaoLocalData,
          $$ConfiguracaoLocalTableFilterComposer,
          $$ConfiguracaoLocalTableOrderingComposer,
          $$ConfiguracaoLocalTableAnnotationComposer,
          $$ConfiguracaoLocalTableCreateCompanionBuilder,
          $$ConfiguracaoLocalTableUpdateCompanionBuilder,
          (
            ConfiguracaoLocalData,
            BaseReferences<
              _$Banco,
              $ConfiguracaoLocalTable,
              ConfiguracaoLocalData
            >,
          ),
          ConfiguracaoLocalData,
          PrefetchHooks Function()
        > {
  $$ConfiguracaoLocalTableTableManager(
    _$Banco db,
    $ConfiguracaoLocalTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ConfiguracaoLocalTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ConfiguracaoLocalTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ConfiguracaoLocalTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> pinHash = const Value.absent(),
                Value<String> pinSalt = const Value.absent(),
                Value<DateTime> criadoEm = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ConfiguracaoLocalCompanion(
                id: id,
                pinHash: pinHash,
                pinSalt: pinSalt,
                criadoEm: criadoEm,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String pinHash,
                required String pinSalt,
                required DateTime criadoEm,
                Value<int> rowid = const Value.absent(),
              }) => ConfiguracaoLocalCompanion.insert(
                id: id,
                pinHash: pinHash,
                pinSalt: pinSalt,
                criadoEm: criadoEm,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ConfiguracaoLocalTableProcessedTableManager =
    ProcessedTableManager<
      _$Banco,
      $ConfiguracaoLocalTable,
      ConfiguracaoLocalData,
      $$ConfiguracaoLocalTableFilterComposer,
      $$ConfiguracaoLocalTableOrderingComposer,
      $$ConfiguracaoLocalTableAnnotationComposer,
      $$ConfiguracaoLocalTableCreateCompanionBuilder,
      $$ConfiguracaoLocalTableUpdateCompanionBuilder,
      (
        ConfiguracaoLocalData,
        BaseReferences<_$Banco, $ConfiguracaoLocalTable, ConfiguracaoLocalData>,
      ),
      ConfiguracaoLocalData,
      PrefetchHooks Function()
    >;
typedef $$TentativasDoPinTableCreateCompanionBuilder =
    TentativasDoPinCompanion Function({
      required PortaDoPin porta,
      Value<int> erros,
      Value<DateTime?> bloqueadoAte,
      Value<int> rowid,
    });
typedef $$TentativasDoPinTableUpdateCompanionBuilder =
    TentativasDoPinCompanion Function({
      Value<PortaDoPin> porta,
      Value<int> erros,
      Value<DateTime?> bloqueadoAte,
      Value<int> rowid,
    });

class $$TentativasDoPinTableFilterComposer
    extends Composer<_$Banco, $TentativasDoPinTable> {
  $$TentativasDoPinTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnWithTypeConverterFilters<PortaDoPin, PortaDoPin, String> get porta =>
      $composableBuilder(
        column: $table.porta,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<int> get erros => $composableBuilder(
    column: $table.erros,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get bloqueadoAte => $composableBuilder(
    column: $table.bloqueadoAte,
    builder: (column) => ColumnFilters(column),
  );
}

class $$TentativasDoPinTableOrderingComposer
    extends Composer<_$Banco, $TentativasDoPinTable> {
  $$TentativasDoPinTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get porta => $composableBuilder(
    column: $table.porta,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get erros => $composableBuilder(
    column: $table.erros,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get bloqueadoAte => $composableBuilder(
    column: $table.bloqueadoAte,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$TentativasDoPinTableAnnotationComposer
    extends Composer<_$Banco, $TentativasDoPinTable> {
  $$TentativasDoPinTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumnWithTypeConverter<PortaDoPin, String> get porta =>
      $composableBuilder(column: $table.porta, builder: (column) => column);

  GeneratedColumn<int> get erros =>
      $composableBuilder(column: $table.erros, builder: (column) => column);

  GeneratedColumn<DateTime> get bloqueadoAte => $composableBuilder(
    column: $table.bloqueadoAte,
    builder: (column) => column,
  );
}

class $$TentativasDoPinTableTableManager
    extends
        RootTableManager<
          _$Banco,
          $TentativasDoPinTable,
          ContagemDeErros,
          $$TentativasDoPinTableFilterComposer,
          $$TentativasDoPinTableOrderingComposer,
          $$TentativasDoPinTableAnnotationComposer,
          $$TentativasDoPinTableCreateCompanionBuilder,
          $$TentativasDoPinTableUpdateCompanionBuilder,
          (
            ContagemDeErros,
            BaseReferences<_$Banco, $TentativasDoPinTable, ContagemDeErros>,
          ),
          ContagemDeErros,
          PrefetchHooks Function()
        > {
  $$TentativasDoPinTableTableManager(_$Banco db, $TentativasDoPinTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TentativasDoPinTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TentativasDoPinTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TentativasDoPinTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<PortaDoPin> porta = const Value.absent(),
                Value<int> erros = const Value.absent(),
                Value<DateTime?> bloqueadoAte = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TentativasDoPinCompanion(
                porta: porta,
                erros: erros,
                bloqueadoAte: bloqueadoAte,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required PortaDoPin porta,
                Value<int> erros = const Value.absent(),
                Value<DateTime?> bloqueadoAte = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TentativasDoPinCompanion.insert(
                porta: porta,
                erros: erros,
                bloqueadoAte: bloqueadoAte,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$TentativasDoPinTableProcessedTableManager =
    ProcessedTableManager<
      _$Banco,
      $TentativasDoPinTable,
      ContagemDeErros,
      $$TentativasDoPinTableFilterComposer,
      $$TentativasDoPinTableOrderingComposer,
      $$TentativasDoPinTableAnnotationComposer,
      $$TentativasDoPinTableCreateCompanionBuilder,
      $$TentativasDoPinTableUpdateCompanionBuilder,
      (
        ContagemDeErros,
        BaseReferences<_$Banco, $TentativasDoPinTable, ContagemDeErros>,
      ),
      ContagemDeErros,
      PrefetchHooks Function()
    >;
typedef $$AjustesDoAparelhoTableCreateCompanionBuilder =
    AjustesDoAparelhoCompanion Function({
      required String id,
      Value<bool> esconderBarras,
      Value<int?> volumeMaximo,
      Value<bool> travarNoApp,
      Value<bool> atalhoDaTrava,
      Value<bool> galeriaLiberada,
      Value<String?> lingua,
      Value<int> rowid,
    });
typedef $$AjustesDoAparelhoTableUpdateCompanionBuilder =
    AjustesDoAparelhoCompanion Function({
      Value<String> id,
      Value<bool> esconderBarras,
      Value<int?> volumeMaximo,
      Value<bool> travarNoApp,
      Value<bool> atalhoDaTrava,
      Value<bool> galeriaLiberada,
      Value<String?> lingua,
      Value<int> rowid,
    });

class $$AjustesDoAparelhoTableFilterComposer
    extends Composer<_$Banco, $AjustesDoAparelhoTable> {
  $$AjustesDoAparelhoTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get esconderBarras => $composableBuilder(
    column: $table.esconderBarras,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get volumeMaximo => $composableBuilder(
    column: $table.volumeMaximo,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get travarNoApp => $composableBuilder(
    column: $table.travarNoApp,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get atalhoDaTrava => $composableBuilder(
    column: $table.atalhoDaTrava,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get galeriaLiberada => $composableBuilder(
    column: $table.galeriaLiberada,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get lingua => $composableBuilder(
    column: $table.lingua,
    builder: (column) => ColumnFilters(column),
  );
}

class $$AjustesDoAparelhoTableOrderingComposer
    extends Composer<_$Banco, $AjustesDoAparelhoTable> {
  $$AjustesDoAparelhoTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get esconderBarras => $composableBuilder(
    column: $table.esconderBarras,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get volumeMaximo => $composableBuilder(
    column: $table.volumeMaximo,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get travarNoApp => $composableBuilder(
    column: $table.travarNoApp,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get atalhoDaTrava => $composableBuilder(
    column: $table.atalhoDaTrava,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get galeriaLiberada => $composableBuilder(
    column: $table.galeriaLiberada,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lingua => $composableBuilder(
    column: $table.lingua,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AjustesDoAparelhoTableAnnotationComposer
    extends Composer<_$Banco, $AjustesDoAparelhoTable> {
  $$AjustesDoAparelhoTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<bool> get esconderBarras => $composableBuilder(
    column: $table.esconderBarras,
    builder: (column) => column,
  );

  GeneratedColumn<int> get volumeMaximo => $composableBuilder(
    column: $table.volumeMaximo,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get travarNoApp => $composableBuilder(
    column: $table.travarNoApp,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get atalhoDaTrava => $composableBuilder(
    column: $table.atalhoDaTrava,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get galeriaLiberada => $composableBuilder(
    column: $table.galeriaLiberada,
    builder: (column) => column,
  );

  GeneratedColumn<String> get lingua =>
      $composableBuilder(column: $table.lingua, builder: (column) => column);
}

class $$AjustesDoAparelhoTableTableManager
    extends
        RootTableManager<
          _$Banco,
          $AjustesDoAparelhoTable,
          AjustesDoAparelhoData,
          $$AjustesDoAparelhoTableFilterComposer,
          $$AjustesDoAparelhoTableOrderingComposer,
          $$AjustesDoAparelhoTableAnnotationComposer,
          $$AjustesDoAparelhoTableCreateCompanionBuilder,
          $$AjustesDoAparelhoTableUpdateCompanionBuilder,
          (
            AjustesDoAparelhoData,
            BaseReferences<
              _$Banco,
              $AjustesDoAparelhoTable,
              AjustesDoAparelhoData
            >,
          ),
          AjustesDoAparelhoData,
          PrefetchHooks Function()
        > {
  $$AjustesDoAparelhoTableTableManager(
    _$Banco db,
    $AjustesDoAparelhoTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AjustesDoAparelhoTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AjustesDoAparelhoTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AjustesDoAparelhoTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<bool> esconderBarras = const Value.absent(),
                Value<int?> volumeMaximo = const Value.absent(),
                Value<bool> travarNoApp = const Value.absent(),
                Value<bool> atalhoDaTrava = const Value.absent(),
                Value<bool> galeriaLiberada = const Value.absent(),
                Value<String?> lingua = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AjustesDoAparelhoCompanion(
                id: id,
                esconderBarras: esconderBarras,
                volumeMaximo: volumeMaximo,
                travarNoApp: travarNoApp,
                atalhoDaTrava: atalhoDaTrava,
                galeriaLiberada: galeriaLiberada,
                lingua: lingua,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                Value<bool> esconderBarras = const Value.absent(),
                Value<int?> volumeMaximo = const Value.absent(),
                Value<bool> travarNoApp = const Value.absent(),
                Value<bool> atalhoDaTrava = const Value.absent(),
                Value<bool> galeriaLiberada = const Value.absent(),
                Value<String?> lingua = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AjustesDoAparelhoCompanion.insert(
                id: id,
                esconderBarras: esconderBarras,
                volumeMaximo: volumeMaximo,
                travarNoApp: travarNoApp,
                atalhoDaTrava: atalhoDaTrava,
                galeriaLiberada: galeriaLiberada,
                lingua: lingua,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$AjustesDoAparelhoTableProcessedTableManager =
    ProcessedTableManager<
      _$Banco,
      $AjustesDoAparelhoTable,
      AjustesDoAparelhoData,
      $$AjustesDoAparelhoTableFilterComposer,
      $$AjustesDoAparelhoTableOrderingComposer,
      $$AjustesDoAparelhoTableAnnotationComposer,
      $$AjustesDoAparelhoTableCreateCompanionBuilder,
      $$AjustesDoAparelhoTableUpdateCompanionBuilder,
      (
        AjustesDoAparelhoData,
        BaseReferences<_$Banco, $AjustesDoAparelhoTable, AjustesDoAparelhoData>,
      ),
      AjustesDoAparelhoData,
      PrefetchHooks Function()
    >;
typedef $$AppsLiberadosTableCreateCompanionBuilder =
    AppsLiberadosCompanion Function({
      required String perfilId,
      required String pacote,
      required DateTime liberadoEm,
      Value<int> rowid,
    });
typedef $$AppsLiberadosTableUpdateCompanionBuilder =
    AppsLiberadosCompanion Function({
      Value<String> perfilId,
      Value<String> pacote,
      Value<DateTime> liberadoEm,
      Value<int> rowid,
    });

final class $$AppsLiberadosTableReferences
    extends BaseReferences<_$Banco, $AppsLiberadosTable, AppLiberado> {
  $$AppsLiberadosTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $PerfisDeCriancaTable _perfilIdTable(_$Banco db) => db.perfisDeCrianca
      .createAlias('apps_liberados__perfil_id__perfis_de_crianca__id');

  $$PerfisDeCriancaTableProcessedTableManager get perfilId {
    final $_column = $_itemColumn<String>('perfil_id')!;

    final manager = $$PerfisDeCriancaTableTableManager(
      $_db,
      $_db.perfisDeCrianca,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_perfilIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$AppsLiberadosTableFilterComposer
    extends Composer<_$Banco, $AppsLiberadosTable> {
  $$AppsLiberadosTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get pacote => $composableBuilder(
    column: $table.pacote,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get liberadoEm => $composableBuilder(
    column: $table.liberadoEm,
    builder: (column) => ColumnFilters(column),
  );

  $$PerfisDeCriancaTableFilterComposer get perfilId {
    final $$PerfisDeCriancaTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.perfilId,
      referencedTable: $db.perfisDeCrianca,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PerfisDeCriancaTableFilterComposer(
            $db: $db,
            $table: $db.perfisDeCrianca,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$AppsLiberadosTableOrderingComposer
    extends Composer<_$Banco, $AppsLiberadosTable> {
  $$AppsLiberadosTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get pacote => $composableBuilder(
    column: $table.pacote,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get liberadoEm => $composableBuilder(
    column: $table.liberadoEm,
    builder: (column) => ColumnOrderings(column),
  );

  $$PerfisDeCriancaTableOrderingComposer get perfilId {
    final $$PerfisDeCriancaTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.perfilId,
      referencedTable: $db.perfisDeCrianca,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PerfisDeCriancaTableOrderingComposer(
            $db: $db,
            $table: $db.perfisDeCrianca,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$AppsLiberadosTableAnnotationComposer
    extends Composer<_$Banco, $AppsLiberadosTable> {
  $$AppsLiberadosTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get pacote =>
      $composableBuilder(column: $table.pacote, builder: (column) => column);

  GeneratedColumn<DateTime> get liberadoEm => $composableBuilder(
    column: $table.liberadoEm,
    builder: (column) => column,
  );

  $$PerfisDeCriancaTableAnnotationComposer get perfilId {
    final $$PerfisDeCriancaTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.perfilId,
      referencedTable: $db.perfisDeCrianca,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PerfisDeCriancaTableAnnotationComposer(
            $db: $db,
            $table: $db.perfisDeCrianca,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$AppsLiberadosTableTableManager
    extends
        RootTableManager<
          _$Banco,
          $AppsLiberadosTable,
          AppLiberado,
          $$AppsLiberadosTableFilterComposer,
          $$AppsLiberadosTableOrderingComposer,
          $$AppsLiberadosTableAnnotationComposer,
          $$AppsLiberadosTableCreateCompanionBuilder,
          $$AppsLiberadosTableUpdateCompanionBuilder,
          (AppLiberado, $$AppsLiberadosTableReferences),
          AppLiberado,
          PrefetchHooks Function({bool perfilId})
        > {
  $$AppsLiberadosTableTableManager(_$Banco db, $AppsLiberadosTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AppsLiberadosTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AppsLiberadosTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AppsLiberadosTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> perfilId = const Value.absent(),
                Value<String> pacote = const Value.absent(),
                Value<DateTime> liberadoEm = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AppsLiberadosCompanion(
                perfilId: perfilId,
                pacote: pacote,
                liberadoEm: liberadoEm,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String perfilId,
                required String pacote,
                required DateTime liberadoEm,
                Value<int> rowid = const Value.absent(),
              }) => AppsLiberadosCompanion.insert(
                perfilId: perfilId,
                pacote: pacote,
                liberadoEm: liberadoEm,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$AppsLiberadosTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({perfilId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (perfilId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.perfilId,
                        referencedTable: $$AppsLiberadosTableReferences
                            ._perfilIdTable(db),
                        referencedColumn: $$AppsLiberadosTableReferences
                            ._perfilIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$AppsLiberadosTableProcessedTableManager =
    ProcessedTableManager<
      _$Banco,
      $AppsLiberadosTable,
      AppLiberado,
      $$AppsLiberadosTableFilterComposer,
      $$AppsLiberadosTableOrderingComposer,
      $$AppsLiberadosTableAnnotationComposer,
      $$AppsLiberadosTableCreateCompanionBuilder,
      $$AppsLiberadosTableUpdateCompanionBuilder,
      (AppLiberado, $$AppsLiberadosTableReferences),
      AppLiberado,
      PrefetchHooks Function({bool perfilId})
    >;
typedef $$FundosDosPerfisTableCreateCompanionBuilder =
    FundosDosPerfisCompanion Function({
      Value<DateTime?> atualizadoEm,
      Value<DateTime?> deletadoEm,
      required String perfilId,
      Value<String?> tema,
      Value<String?> foto,
      Value<bool> usaFoto,
      required DateTime escolhidoEm,
      Value<int> rowid,
    });
typedef $$FundosDosPerfisTableUpdateCompanionBuilder =
    FundosDosPerfisCompanion Function({
      Value<DateTime?> atualizadoEm,
      Value<DateTime?> deletadoEm,
      Value<String> perfilId,
      Value<String?> tema,
      Value<String?> foto,
      Value<bool> usaFoto,
      Value<DateTime> escolhidoEm,
      Value<int> rowid,
    });

final class $$FundosDosPerfisTableReferences
    extends BaseReferences<_$Banco, $FundosDosPerfisTable, FundoDoPerfil> {
  $$FundosDosPerfisTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $PerfisDeCriancaTable _perfilIdTable(_$Banco db) => db.perfisDeCrianca
      .createAlias('fundos_dos_perfis__perfil_id__perfis_de_crianca__id');

  $$PerfisDeCriancaTableProcessedTableManager get perfilId {
    final $_column = $_itemColumn<String>('perfil_id')!;

    final manager = $$PerfisDeCriancaTableTableManager(
      $_db,
      $_db.perfisDeCrianca,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_perfilIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$FundosDosPerfisTableFilterComposer
    extends Composer<_$Banco, $FundosDosPerfisTable> {
  $$FundosDosPerfisTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<DateTime> get atualizadoEm => $composableBuilder(
    column: $table.atualizadoEm,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get deletadoEm => $composableBuilder(
    column: $table.deletadoEm,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get tema => $composableBuilder(
    column: $table.tema,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get foto => $composableBuilder(
    column: $table.foto,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get usaFoto => $composableBuilder(
    column: $table.usaFoto,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get escolhidoEm => $composableBuilder(
    column: $table.escolhidoEm,
    builder: (column) => ColumnFilters(column),
  );

  $$PerfisDeCriancaTableFilterComposer get perfilId {
    final $$PerfisDeCriancaTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.perfilId,
      referencedTable: $db.perfisDeCrianca,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PerfisDeCriancaTableFilterComposer(
            $db: $db,
            $table: $db.perfisDeCrianca,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$FundosDosPerfisTableOrderingComposer
    extends Composer<_$Banco, $FundosDosPerfisTable> {
  $$FundosDosPerfisTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<DateTime> get atualizadoEm => $composableBuilder(
    column: $table.atualizadoEm,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get deletadoEm => $composableBuilder(
    column: $table.deletadoEm,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get tema => $composableBuilder(
    column: $table.tema,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get foto => $composableBuilder(
    column: $table.foto,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get usaFoto => $composableBuilder(
    column: $table.usaFoto,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get escolhidoEm => $composableBuilder(
    column: $table.escolhidoEm,
    builder: (column) => ColumnOrderings(column),
  );

  $$PerfisDeCriancaTableOrderingComposer get perfilId {
    final $$PerfisDeCriancaTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.perfilId,
      referencedTable: $db.perfisDeCrianca,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PerfisDeCriancaTableOrderingComposer(
            $db: $db,
            $table: $db.perfisDeCrianca,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$FundosDosPerfisTableAnnotationComposer
    extends Composer<_$Banco, $FundosDosPerfisTable> {
  $$FundosDosPerfisTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<DateTime> get atualizadoEm => $composableBuilder(
    column: $table.atualizadoEm,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get deletadoEm => $composableBuilder(
    column: $table.deletadoEm,
    builder: (column) => column,
  );

  GeneratedColumn<String> get tema =>
      $composableBuilder(column: $table.tema, builder: (column) => column);

  GeneratedColumn<String> get foto =>
      $composableBuilder(column: $table.foto, builder: (column) => column);

  GeneratedColumn<bool> get usaFoto =>
      $composableBuilder(column: $table.usaFoto, builder: (column) => column);

  GeneratedColumn<DateTime> get escolhidoEm => $composableBuilder(
    column: $table.escolhidoEm,
    builder: (column) => column,
  );

  $$PerfisDeCriancaTableAnnotationComposer get perfilId {
    final $$PerfisDeCriancaTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.perfilId,
      referencedTable: $db.perfisDeCrianca,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PerfisDeCriancaTableAnnotationComposer(
            $db: $db,
            $table: $db.perfisDeCrianca,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$FundosDosPerfisTableTableManager
    extends
        RootTableManager<
          _$Banco,
          $FundosDosPerfisTable,
          FundoDoPerfil,
          $$FundosDosPerfisTableFilterComposer,
          $$FundosDosPerfisTableOrderingComposer,
          $$FundosDosPerfisTableAnnotationComposer,
          $$FundosDosPerfisTableCreateCompanionBuilder,
          $$FundosDosPerfisTableUpdateCompanionBuilder,
          (FundoDoPerfil, $$FundosDosPerfisTableReferences),
          FundoDoPerfil,
          PrefetchHooks Function({bool perfilId})
        > {
  $$FundosDosPerfisTableTableManager(_$Banco db, $FundosDosPerfisTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$FundosDosPerfisTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$FundosDosPerfisTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$FundosDosPerfisTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<DateTime?> atualizadoEm = const Value.absent(),
                Value<DateTime?> deletadoEm = const Value.absent(),
                Value<String> perfilId = const Value.absent(),
                Value<String?> tema = const Value.absent(),
                Value<String?> foto = const Value.absent(),
                Value<bool> usaFoto = const Value.absent(),
                Value<DateTime> escolhidoEm = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => FundosDosPerfisCompanion(
                atualizadoEm: atualizadoEm,
                deletadoEm: deletadoEm,
                perfilId: perfilId,
                tema: tema,
                foto: foto,
                usaFoto: usaFoto,
                escolhidoEm: escolhidoEm,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                Value<DateTime?> atualizadoEm = const Value.absent(),
                Value<DateTime?> deletadoEm = const Value.absent(),
                required String perfilId,
                Value<String?> tema = const Value.absent(),
                Value<String?> foto = const Value.absent(),
                Value<bool> usaFoto = const Value.absent(),
                required DateTime escolhidoEm,
                Value<int> rowid = const Value.absent(),
              }) => FundosDosPerfisCompanion.insert(
                atualizadoEm: atualizadoEm,
                deletadoEm: deletadoEm,
                perfilId: perfilId,
                tema: tema,
                foto: foto,
                usaFoto: usaFoto,
                escolhidoEm: escolhidoEm,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$FundosDosPerfisTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({perfilId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (perfilId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.perfilId,
                        referencedTable: $$FundosDosPerfisTableReferences
                            ._perfilIdTable(db),
                        referencedColumn: $$FundosDosPerfisTableReferences
                            ._perfilIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$FundosDosPerfisTableProcessedTableManager =
    ProcessedTableManager<
      _$Banco,
      $FundosDosPerfisTable,
      FundoDoPerfil,
      $$FundosDosPerfisTableFilterComposer,
      $$FundosDosPerfisTableOrderingComposer,
      $$FundosDosPerfisTableAnnotationComposer,
      $$FundosDosPerfisTableCreateCompanionBuilder,
      $$FundosDosPerfisTableUpdateCompanionBuilder,
      (FundoDoPerfil, $$FundosDosPerfisTableReferences),
      FundoDoPerfil,
      PrefetchHooks Function({bool perfilId})
    >;

class $BancoManager {
  final _$Banco _db;
  $BancoManager(this._db);
  $$FamiliasTableTableManager get familias =>
      $$FamiliasTableTableManager(_db, _db.familias);
  $$ResponsaveisTableTableManager get responsaveis =>
      $$ResponsaveisTableTableManager(_db, _db.responsaveis);
  $$PerfisDeCriancaTableTableManager get perfisDeCrianca =>
      $$PerfisDeCriancaTableTableManager(_db, _db.perfisDeCrianca);
  $$FontesTableTableManager get fontes =>
      $$FontesTableTableManager(_db, _db.fontes);
  $$VideosTableTableManager get videos =>
      $$VideosTableTableManager(_db, _db.videos);
  $$VideosDaFamiliaTableTableManager get videosDaFamilia =>
      $$VideosDaFamiliaTableTableManager(_db, _db.videosDaFamilia);
  $$VideosDaFonteTableTableManager get videosDaFonte =>
      $$VideosDaFonteTableTableManager(_db, _db.videosDaFonte);
  $$ColecoesTableTableManager get colecoes =>
      $$ColecoesTableTableManager(_db, _db.colecoes);
  $$ItensDaColecaoTableTableManager get itensDaColecao =>
      $$ItensDaColecaoTableTableManager(_db, _db.itensDaColecao);
  $$AcessosDoPerfilTableTableManager get acessosDoPerfil =>
      $$AcessosDoPerfilTableTableManager(_db, _db.acessosDoPerfil);
  $$RegrasDeTempoTableTableManager get regrasDeTempo =>
      $$RegrasDeTempoTableTableManager(_db, _db.regrasDeTempo);
  $$EventosDeReproducaoTableTableManager get eventosDeReproducao =>
      $$EventosDeReproducaoTableTableManager(_db, _db.eventosDeReproducao);
  $$ExtrasDeTempoTableTableManager get extrasDeTempo =>
      $$ExtrasDeTempoTableTableManager(_db, _db.extrasDeTempo);
  $$UsosDeAppsTableTableManager get usosDeApps =>
      $$UsosDeAppsTableTableManager(_db, _db.usosDeApps);
  $$RegistrosDeSyncTableTableManager get registrosDeSync =>
      $$RegistrosDeSyncTableTableManager(_db, _db.registrosDeSync);
  $$ConfiguracaoLocalTableTableManager get configuracaoLocal =>
      $$ConfiguracaoLocalTableTableManager(_db, _db.configuracaoLocal);
  $$TentativasDoPinTableTableManager get tentativasDoPin =>
      $$TentativasDoPinTableTableManager(_db, _db.tentativasDoPin);
  $$AjustesDoAparelhoTableTableManager get ajustesDoAparelho =>
      $$AjustesDoAparelhoTableTableManager(_db, _db.ajustesDoAparelho);
  $$AppsLiberadosTableTableManager get appsLiberados =>
      $$AppsLiberadosTableTableManager(_db, _db.appsLiberados);
  $$FundosDosPerfisTableTableManager get fundosDosPerfis =>
      $$FundosDosPerfisTableTableManager(_db, _db.fundosDosPerfis);
}
