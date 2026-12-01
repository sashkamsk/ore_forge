// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $PlayerTableTable extends PlayerTable
    with TableInfo<$PlayerTableTable, PlayerRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PlayerTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _levelMeta = const VerificationMeta('level');
  @override
  late final GeneratedColumn<int> level = GeneratedColumn<int>(
    'level',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _xpMeta = const VerificationMeta('xp');
  @override
  late final GeneratedColumn<int> xp = GeneratedColumn<int>(
    'xp',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _miningSkillMeta = const VerificationMeta(
    'miningSkill',
  );
  @override
  late final GeneratedColumn<int> miningSkill = GeneratedColumn<int>(
    'mining_skill',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _forgingSkillMeta = const VerificationMeta(
    'forgingSkill',
  );
  @override
  late final GeneratedColumn<int> forgingSkill = GeneratedColumn<int>(
    'forging_skill',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _staminaMeta = const VerificationMeta(
    'stamina',
  );
  @override
  late final GeneratedColumn<int> stamina = GeneratedColumn<int>(
    'stamina',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _staminaUpdatedAtMillisMeta =
      const VerificationMeta('staminaUpdatedAtMillis');
  @override
  late final GeneratedColumn<int> staminaUpdatedAtMillis = GeneratedColumn<int>(
    'stamina_updated_at_millis',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _pityCounterMeta = const VerificationMeta(
    'pityCounter',
  );
  @override
  late final GeneratedColumn<int> pityCounter = GeneratedColumn<int>(
    'pity_counter',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _rngSeedMeta = const VerificationMeta(
    'rngSeed',
  );
  @override
  late final GeneratedColumn<int> rngSeed = GeneratedColumn<int>(
    'rng_seed',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _rngCounterMeta = const VerificationMeta(
    'rngCounter',
  );
  @override
  late final GeneratedColumn<int> rngCounter = GeneratedColumn<int>(
    'rng_counter',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    level,
    xp,
    miningSkill,
    forgingSkill,
    stamina,
    staminaUpdatedAtMillis,
    pityCounter,
    rngSeed,
    rngCounter,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'player_table';
  @override
  VerificationContext validateIntegrity(
    Insertable<PlayerRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('level')) {
      context.handle(
        _levelMeta,
        level.isAcceptableOrUnknown(data['level']!, _levelMeta),
      );
    } else if (isInserting) {
      context.missing(_levelMeta);
    }
    if (data.containsKey('xp')) {
      context.handle(_xpMeta, xp.isAcceptableOrUnknown(data['xp']!, _xpMeta));
    } else if (isInserting) {
      context.missing(_xpMeta);
    }
    if (data.containsKey('mining_skill')) {
      context.handle(
        _miningSkillMeta,
        miningSkill.isAcceptableOrUnknown(
          data['mining_skill']!,
          _miningSkillMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_miningSkillMeta);
    }
    if (data.containsKey('forging_skill')) {
      context.handle(
        _forgingSkillMeta,
        forgingSkill.isAcceptableOrUnknown(
          data['forging_skill']!,
          _forgingSkillMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_forgingSkillMeta);
    }
    if (data.containsKey('stamina')) {
      context.handle(
        _staminaMeta,
        stamina.isAcceptableOrUnknown(data['stamina']!, _staminaMeta),
      );
    } else if (isInserting) {
      context.missing(_staminaMeta);
    }
    if (data.containsKey('stamina_updated_at_millis')) {
      context.handle(
        _staminaUpdatedAtMillisMeta,
        staminaUpdatedAtMillis.isAcceptableOrUnknown(
          data['stamina_updated_at_millis']!,
          _staminaUpdatedAtMillisMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_staminaUpdatedAtMillisMeta);
    }
    if (data.containsKey('pity_counter')) {
      context.handle(
        _pityCounterMeta,
        pityCounter.isAcceptableOrUnknown(
          data['pity_counter']!,
          _pityCounterMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_pityCounterMeta);
    }
    if (data.containsKey('rng_seed')) {
      context.handle(
        _rngSeedMeta,
        rngSeed.isAcceptableOrUnknown(data['rng_seed']!, _rngSeedMeta),
      );
    } else if (isInserting) {
      context.missing(_rngSeedMeta);
    }
    if (data.containsKey('rng_counter')) {
      context.handle(
        _rngCounterMeta,
        rngCounter.isAcceptableOrUnknown(data['rng_counter']!, _rngCounterMeta),
      );
    } else if (isInserting) {
      context.missing(_rngCounterMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PlayerRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PlayerRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      level: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}level'],
      )!,
      xp: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}xp'],
      )!,
      miningSkill: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}mining_skill'],
      )!,
      forgingSkill: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}forging_skill'],
      )!,
      stamina: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}stamina'],
      )!,
      staminaUpdatedAtMillis: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}stamina_updated_at_millis'],
      )!,
      pityCounter: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}pity_counter'],
      )!,
      rngSeed: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}rng_seed'],
      )!,
      rngCounter: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}rng_counter'],
      )!,
    );
  }

  @override
  $PlayerTableTable createAlias(String alias) {
    return $PlayerTableTable(attachedDatabase, alias);
  }
}

class PlayerRow extends DataClass implements Insertable<PlayerRow> {
  final int id;
  final int level;
  final int xp;
  final int miningSkill;
  final int forgingSkill;
  final int stamina;
  final int staminaUpdatedAtMillis;
  final int pityCounter;
  final int rngSeed;
  final int rngCounter;
  const PlayerRow({
    required this.id,
    required this.level,
    required this.xp,
    required this.miningSkill,
    required this.forgingSkill,
    required this.stamina,
    required this.staminaUpdatedAtMillis,
    required this.pityCounter,
    required this.rngSeed,
    required this.rngCounter,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['level'] = Variable<int>(level);
    map['xp'] = Variable<int>(xp);
    map['mining_skill'] = Variable<int>(miningSkill);
    map['forging_skill'] = Variable<int>(forgingSkill);
    map['stamina'] = Variable<int>(stamina);
    map['stamina_updated_at_millis'] = Variable<int>(staminaUpdatedAtMillis);
    map['pity_counter'] = Variable<int>(pityCounter);
    map['rng_seed'] = Variable<int>(rngSeed);
    map['rng_counter'] = Variable<int>(rngCounter);
    return map;
  }

  PlayerTableCompanion toCompanion(bool nullToAbsent) {
    return PlayerTableCompanion(
      id: Value(id),
      level: Value(level),
      xp: Value(xp),
      miningSkill: Value(miningSkill),
      forgingSkill: Value(forgingSkill),
      stamina: Value(stamina),
      staminaUpdatedAtMillis: Value(staminaUpdatedAtMillis),
      pityCounter: Value(pityCounter),
      rngSeed: Value(rngSeed),
      rngCounter: Value(rngCounter),
    );
  }

  factory PlayerRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PlayerRow(
      id: serializer.fromJson<int>(json['id']),
      level: serializer.fromJson<int>(json['level']),
      xp: serializer.fromJson<int>(json['xp']),
      miningSkill: serializer.fromJson<int>(json['miningSkill']),
      forgingSkill: serializer.fromJson<int>(json['forgingSkill']),
      stamina: serializer.fromJson<int>(json['stamina']),
      staminaUpdatedAtMillis: serializer.fromJson<int>(
        json['staminaUpdatedAtMillis'],
      ),
      pityCounter: serializer.fromJson<int>(json['pityCounter']),
      rngSeed: serializer.fromJson<int>(json['rngSeed']),
      rngCounter: serializer.fromJson<int>(json['rngCounter']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'level': serializer.toJson<int>(level),
      'xp': serializer.toJson<int>(xp),
      'miningSkill': serializer.toJson<int>(miningSkill),
      'forgingSkill': serializer.toJson<int>(forgingSkill),
      'stamina': serializer.toJson<int>(stamina),
      'staminaUpdatedAtMillis': serializer.toJson<int>(staminaUpdatedAtMillis),
      'pityCounter': serializer.toJson<int>(pityCounter),
      'rngSeed': serializer.toJson<int>(rngSeed),
      'rngCounter': serializer.toJson<int>(rngCounter),
    };
  }

  PlayerRow copyWith({
    int? id,
    int? level,
    int? xp,
    int? miningSkill,
    int? forgingSkill,
    int? stamina,
    int? staminaUpdatedAtMillis,
    int? pityCounter,
    int? rngSeed,
    int? rngCounter,
  }) => PlayerRow(
    id: id ?? this.id,
    level: level ?? this.level,
    xp: xp ?? this.xp,
    miningSkill: miningSkill ?? this.miningSkill,
    forgingSkill: forgingSkill ?? this.forgingSkill,
    stamina: stamina ?? this.stamina,
    staminaUpdatedAtMillis:
        staminaUpdatedAtMillis ?? this.staminaUpdatedAtMillis,
    pityCounter: pityCounter ?? this.pityCounter,
    rngSeed: rngSeed ?? this.rngSeed,
    rngCounter: rngCounter ?? this.rngCounter,
  );
  PlayerRow copyWithCompanion(PlayerTableCompanion data) {
    return PlayerRow(
      id: data.id.present ? data.id.value : this.id,
      level: data.level.present ? data.level.value : this.level,
      xp: data.xp.present ? data.xp.value : this.xp,
      miningSkill: data.miningSkill.present
          ? data.miningSkill.value
          : this.miningSkill,
      forgingSkill: data.forgingSkill.present
          ? data.forgingSkill.value
          : this.forgingSkill,
      stamina: data.stamina.present ? data.stamina.value : this.stamina,
      staminaUpdatedAtMillis: data.staminaUpdatedAtMillis.present
          ? data.staminaUpdatedAtMillis.value
          : this.staminaUpdatedAtMillis,
      pityCounter: data.pityCounter.present
          ? data.pityCounter.value
          : this.pityCounter,
      rngSeed: data.rngSeed.present ? data.rngSeed.value : this.rngSeed,
      rngCounter: data.rngCounter.present
          ? data.rngCounter.value
          : this.rngCounter,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PlayerRow(')
          ..write('id: $id, ')
          ..write('level: $level, ')
          ..write('xp: $xp, ')
          ..write('miningSkill: $miningSkill, ')
          ..write('forgingSkill: $forgingSkill, ')
          ..write('stamina: $stamina, ')
          ..write('staminaUpdatedAtMillis: $staminaUpdatedAtMillis, ')
          ..write('pityCounter: $pityCounter, ')
          ..write('rngSeed: $rngSeed, ')
          ..write('rngCounter: $rngCounter')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    level,
    xp,
    miningSkill,
    forgingSkill,
    stamina,
    staminaUpdatedAtMillis,
    pityCounter,
    rngSeed,
    rngCounter,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PlayerRow &&
          other.id == this.id &&
          other.level == this.level &&
          other.xp == this.xp &&
          other.miningSkill == this.miningSkill &&
          other.forgingSkill == this.forgingSkill &&
          other.stamina == this.stamina &&
          other.staminaUpdatedAtMillis == this.staminaUpdatedAtMillis &&
          other.pityCounter == this.pityCounter &&
          other.rngSeed == this.rngSeed &&
          other.rngCounter == this.rngCounter);
}

class PlayerTableCompanion extends UpdateCompanion<PlayerRow> {
  final Value<int> id;
  final Value<int> level;
  final Value<int> xp;
  final Value<int> miningSkill;
  final Value<int> forgingSkill;
  final Value<int> stamina;
  final Value<int> staminaUpdatedAtMillis;
  final Value<int> pityCounter;
  final Value<int> rngSeed;
  final Value<int> rngCounter;
  const PlayerTableCompanion({
    this.id = const Value.absent(),
    this.level = const Value.absent(),
    this.xp = const Value.absent(),
    this.miningSkill = const Value.absent(),
    this.forgingSkill = const Value.absent(),
    this.stamina = const Value.absent(),
    this.staminaUpdatedAtMillis = const Value.absent(),
    this.pityCounter = const Value.absent(),
    this.rngSeed = const Value.absent(),
    this.rngCounter = const Value.absent(),
  });
  PlayerTableCompanion.insert({
    this.id = const Value.absent(),
    required int level,
    required int xp,
    required int miningSkill,
    required int forgingSkill,
    required int stamina,
    required int staminaUpdatedAtMillis,
    required int pityCounter,
    required int rngSeed,
    required int rngCounter,
  }) : level = Value(level),
       xp = Value(xp),
       miningSkill = Value(miningSkill),
       forgingSkill = Value(forgingSkill),
       stamina = Value(stamina),
       staminaUpdatedAtMillis = Value(staminaUpdatedAtMillis),
       pityCounter = Value(pityCounter),
       rngSeed = Value(rngSeed),
       rngCounter = Value(rngCounter);
  static Insertable<PlayerRow> custom({
    Expression<int>? id,
    Expression<int>? level,
    Expression<int>? xp,
    Expression<int>? miningSkill,
    Expression<int>? forgingSkill,
    Expression<int>? stamina,
    Expression<int>? staminaUpdatedAtMillis,
    Expression<int>? pityCounter,
    Expression<int>? rngSeed,
    Expression<int>? rngCounter,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (level != null) 'level': level,
      if (xp != null) 'xp': xp,
      if (miningSkill != null) 'mining_skill': miningSkill,
      if (forgingSkill != null) 'forging_skill': forgingSkill,
      if (stamina != null) 'stamina': stamina,
      if (staminaUpdatedAtMillis != null)
        'stamina_updated_at_millis': staminaUpdatedAtMillis,
      if (pityCounter != null) 'pity_counter': pityCounter,
      if (rngSeed != null) 'rng_seed': rngSeed,
      if (rngCounter != null) 'rng_counter': rngCounter,
    });
  }

  PlayerTableCompanion copyWith({
    Value<int>? id,
    Value<int>? level,
    Value<int>? xp,
    Value<int>? miningSkill,
    Value<int>? forgingSkill,
    Value<int>? stamina,
    Value<int>? staminaUpdatedAtMillis,
    Value<int>? pityCounter,
    Value<int>? rngSeed,
    Value<int>? rngCounter,
  }) {
    return PlayerTableCompanion(
      id: id ?? this.id,
      level: level ?? this.level,
      xp: xp ?? this.xp,
      miningSkill: miningSkill ?? this.miningSkill,
      forgingSkill: forgingSkill ?? this.forgingSkill,
      stamina: stamina ?? this.stamina,
      staminaUpdatedAtMillis:
          staminaUpdatedAtMillis ?? this.staminaUpdatedAtMillis,
      pityCounter: pityCounter ?? this.pityCounter,
      rngSeed: rngSeed ?? this.rngSeed,
      rngCounter: rngCounter ?? this.rngCounter,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (level.present) {
      map['level'] = Variable<int>(level.value);
    }
    if (xp.present) {
      map['xp'] = Variable<int>(xp.value);
    }
    if (miningSkill.present) {
      map['mining_skill'] = Variable<int>(miningSkill.value);
    }
    if (forgingSkill.present) {
      map['forging_skill'] = Variable<int>(forgingSkill.value);
    }
    if (stamina.present) {
      map['stamina'] = Variable<int>(stamina.value);
    }
    if (staminaUpdatedAtMillis.present) {
      map['stamina_updated_at_millis'] = Variable<int>(
        staminaUpdatedAtMillis.value,
      );
    }
    if (pityCounter.present) {
      map['pity_counter'] = Variable<int>(pityCounter.value);
    }
    if (rngSeed.present) {
      map['rng_seed'] = Variable<int>(rngSeed.value);
    }
    if (rngCounter.present) {
      map['rng_counter'] = Variable<int>(rngCounter.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PlayerTableCompanion(')
          ..write('id: $id, ')
          ..write('level: $level, ')
          ..write('xp: $xp, ')
          ..write('miningSkill: $miningSkill, ')
          ..write('forgingSkill: $forgingSkill, ')
          ..write('stamina: $stamina, ')
          ..write('staminaUpdatedAtMillis: $staminaUpdatedAtMillis, ')
          ..write('pityCounter: $pityCounter, ')
          ..write('rngSeed: $rngSeed, ')
          ..write('rngCounter: $rngCounter')
          ..write(')'))
        .toString();
  }
}

class $OreStackTableTable extends OreStackTable
    with TableInfo<$OreStackTableTable, OreStackRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $OreStackTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _oreIdMeta = const VerificationMeta('oreId');
  @override
  late final GeneratedColumn<String> oreId = GeneratedColumn<String>(
    'ore_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _qtyMeta = const VerificationMeta('qty');
  @override
  late final GeneratedColumn<int> qty = GeneratedColumn<int>(
    'qty',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [oreId, qty];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'ore_stack_table';
  @override
  VerificationContext validateIntegrity(
    Insertable<OreStackRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('ore_id')) {
      context.handle(
        _oreIdMeta,
        oreId.isAcceptableOrUnknown(data['ore_id']!, _oreIdMeta),
      );
    } else if (isInserting) {
      context.missing(_oreIdMeta);
    }
    if (data.containsKey('qty')) {
      context.handle(
        _qtyMeta,
        qty.isAcceptableOrUnknown(data['qty']!, _qtyMeta),
      );
    } else if (isInserting) {
      context.missing(_qtyMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {oreId};
  @override
  OreStackRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return OreStackRow(
      oreId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}ore_id'],
      )!,
      qty: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}qty'],
      )!,
    );
  }

  @override
  $OreStackTableTable createAlias(String alias) {
    return $OreStackTableTable(attachedDatabase, alias);
  }
}

class OreStackRow extends DataClass implements Insertable<OreStackRow> {
  final String oreId;
  final int qty;
  const OreStackRow({required this.oreId, required this.qty});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['ore_id'] = Variable<String>(oreId);
    map['qty'] = Variable<int>(qty);
    return map;
  }

  OreStackTableCompanion toCompanion(bool nullToAbsent) {
    return OreStackTableCompanion(oreId: Value(oreId), qty: Value(qty));
  }

  factory OreStackRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return OreStackRow(
      oreId: serializer.fromJson<String>(json['oreId']),
      qty: serializer.fromJson<int>(json['qty']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'oreId': serializer.toJson<String>(oreId),
      'qty': serializer.toJson<int>(qty),
    };
  }

  OreStackRow copyWith({String? oreId, int? qty}) =>
      OreStackRow(oreId: oreId ?? this.oreId, qty: qty ?? this.qty);
  OreStackRow copyWithCompanion(OreStackTableCompanion data) {
    return OreStackRow(
      oreId: data.oreId.present ? data.oreId.value : this.oreId,
      qty: data.qty.present ? data.qty.value : this.qty,
    );
  }

  @override
  String toString() {
    return (StringBuffer('OreStackRow(')
          ..write('oreId: $oreId, ')
          ..write('qty: $qty')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(oreId, qty);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is OreStackRow &&
          other.oreId == this.oreId &&
          other.qty == this.qty);
}

class OreStackTableCompanion extends UpdateCompanion<OreStackRow> {
  final Value<String> oreId;
  final Value<int> qty;
  final Value<int> rowid;
  const OreStackTableCompanion({
    this.oreId = const Value.absent(),
    this.qty = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  OreStackTableCompanion.insert({
    required String oreId,
    required int qty,
    this.rowid = const Value.absent(),
  }) : oreId = Value(oreId),
       qty = Value(qty);
  static Insertable<OreStackRow> custom({
    Expression<String>? oreId,
    Expression<int>? qty,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (oreId != null) 'ore_id': oreId,
      if (qty != null) 'qty': qty,
      if (rowid != null) 'rowid': rowid,
    });
  }

  OreStackTableCompanion copyWith({
    Value<String>? oreId,
    Value<int>? qty,
    Value<int>? rowid,
  }) {
    return OreStackTableCompanion(
      oreId: oreId ?? this.oreId,
      qty: qty ?? this.qty,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (oreId.present) {
      map['ore_id'] = Variable<String>(oreId.value);
    }
    if (qty.present) {
      map['qty'] = Variable<int>(qty.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('OreStackTableCompanion(')
          ..write('oreId: $oreId, ')
          ..write('qty: $qty, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $PlayerTableTable playerTable = $PlayerTableTable(this);
  late final $OreStackTableTable oreStackTable = $OreStackTableTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    playerTable,
    oreStackTable,
  ];
}

typedef $$PlayerTableTableCreateCompanionBuilder =
    PlayerTableCompanion Function({
      Value<int> id,
      required int level,
      required int xp,
      required int miningSkill,
      required int forgingSkill,
      required int stamina,
      required int staminaUpdatedAtMillis,
      required int pityCounter,
      required int rngSeed,
      required int rngCounter,
    });
typedef $$PlayerTableTableUpdateCompanionBuilder =
    PlayerTableCompanion Function({
      Value<int> id,
      Value<int> level,
      Value<int> xp,
      Value<int> miningSkill,
      Value<int> forgingSkill,
      Value<int> stamina,
      Value<int> staminaUpdatedAtMillis,
      Value<int> pityCounter,
      Value<int> rngSeed,
      Value<int> rngCounter,
    });

class $$PlayerTableTableFilterComposer
    extends Composer<_$AppDatabase, $PlayerTableTable> {
  $$PlayerTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get level => $composableBuilder(
    column: $table.level,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get xp => $composableBuilder(
    column: $table.xp,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get miningSkill => $composableBuilder(
    column: $table.miningSkill,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get forgingSkill => $composableBuilder(
    column: $table.forgingSkill,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get stamina => $composableBuilder(
    column: $table.stamina,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get staminaUpdatedAtMillis => $composableBuilder(
    column: $table.staminaUpdatedAtMillis,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get pityCounter => $composableBuilder(
    column: $table.pityCounter,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get rngSeed => $composableBuilder(
    column: $table.rngSeed,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get rngCounter => $composableBuilder(
    column: $table.rngCounter,
    builder: (column) => ColumnFilters(column),
  );
}

class $$PlayerTableTableOrderingComposer
    extends Composer<_$AppDatabase, $PlayerTableTable> {
  $$PlayerTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get level => $composableBuilder(
    column: $table.level,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get xp => $composableBuilder(
    column: $table.xp,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get miningSkill => $composableBuilder(
    column: $table.miningSkill,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get forgingSkill => $composableBuilder(
    column: $table.forgingSkill,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get stamina => $composableBuilder(
    column: $table.stamina,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get staminaUpdatedAtMillis => $composableBuilder(
    column: $table.staminaUpdatedAtMillis,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get pityCounter => $composableBuilder(
    column: $table.pityCounter,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get rngSeed => $composableBuilder(
    column: $table.rngSeed,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get rngCounter => $composableBuilder(
    column: $table.rngCounter,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PlayerTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $PlayerTableTable> {
  $$PlayerTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get level =>
      $composableBuilder(column: $table.level, builder: (column) => column);

  GeneratedColumn<int> get xp =>
      $composableBuilder(column: $table.xp, builder: (column) => column);

  GeneratedColumn<int> get miningSkill => $composableBuilder(
    column: $table.miningSkill,
    builder: (column) => column,
  );

  GeneratedColumn<int> get forgingSkill => $composableBuilder(
    column: $table.forgingSkill,
    builder: (column) => column,
  );

  GeneratedColumn<int> get stamina =>
      $composableBuilder(column: $table.stamina, builder: (column) => column);

  GeneratedColumn<int> get staminaUpdatedAtMillis => $composableBuilder(
    column: $table.staminaUpdatedAtMillis,
    builder: (column) => column,
  );

  GeneratedColumn<int> get pityCounter => $composableBuilder(
    column: $table.pityCounter,
    builder: (column) => column,
  );

  GeneratedColumn<int> get rngSeed =>
      $composableBuilder(column: $table.rngSeed, builder: (column) => column);

  GeneratedColumn<int> get rngCounter => $composableBuilder(
    column: $table.rngCounter,
    builder: (column) => column,
  );
}

class $$PlayerTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PlayerTableTable,
          PlayerRow,
          $$PlayerTableTableFilterComposer,
          $$PlayerTableTableOrderingComposer,
          $$PlayerTableTableAnnotationComposer,
          $$PlayerTableTableCreateCompanionBuilder,
          $$PlayerTableTableUpdateCompanionBuilder,
          (
            PlayerRow,
            BaseReferences<_$AppDatabase, $PlayerTableTable, PlayerRow>,
          ),
          PlayerRow,
          PrefetchHooks Function()
        > {
  $$PlayerTableTableTableManager(_$AppDatabase db, $PlayerTableTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PlayerTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PlayerTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PlayerTableTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> level = const Value.absent(),
                Value<int> xp = const Value.absent(),
                Value<int> miningSkill = const Value.absent(),
                Value<int> forgingSkill = const Value.absent(),
                Value<int> stamina = const Value.absent(),
                Value<int> staminaUpdatedAtMillis = const Value.absent(),
                Value<int> pityCounter = const Value.absent(),
                Value<int> rngSeed = const Value.absent(),
                Value<int> rngCounter = const Value.absent(),
              }) => PlayerTableCompanion(
                id: id,
                level: level,
                xp: xp,
                miningSkill: miningSkill,
                forgingSkill: forgingSkill,
                stamina: stamina,
                staminaUpdatedAtMillis: staminaUpdatedAtMillis,
                pityCounter: pityCounter,
                rngSeed: rngSeed,
                rngCounter: rngCounter,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int level,
                required int xp,
                required int miningSkill,
                required int forgingSkill,
                required int stamina,
                required int staminaUpdatedAtMillis,
                required int pityCounter,
                required int rngSeed,
                required int rngCounter,
              }) => PlayerTableCompanion.insert(
                id: id,
                level: level,
                xp: xp,
                miningSkill: miningSkill,
                forgingSkill: forgingSkill,
                stamina: stamina,
                staminaUpdatedAtMillis: staminaUpdatedAtMillis,
                pityCounter: pityCounter,
                rngSeed: rngSeed,
                rngCounter: rngCounter,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PlayerTableTable, PlayerRow>(table),
                  BaseReferences<_$AppDatabase, $PlayerTableTable, PlayerRow>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$PlayerTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PlayerTableTable,
      PlayerRow,
      $$PlayerTableTableFilterComposer,
      $$PlayerTableTableOrderingComposer,
      $$PlayerTableTableAnnotationComposer,
      $$PlayerTableTableCreateCompanionBuilder,
      $$PlayerTableTableUpdateCompanionBuilder,
      (PlayerRow, BaseReferences<_$AppDatabase, $PlayerTableTable, PlayerRow>),
      PlayerRow,
      PrefetchHooks Function()
    >;
typedef $$OreStackTableTableCreateCompanionBuilder =
    OreStackTableCompanion Function({
      required String oreId,
      required int qty,
      Value<int> rowid,
    });
typedef $$OreStackTableTableUpdateCompanionBuilder =
    OreStackTableCompanion Function({
      Value<String> oreId,
      Value<int> qty,
      Value<int> rowid,
    });

class $$OreStackTableTableFilterComposer
    extends Composer<_$AppDatabase, $OreStackTableTable> {
  $$OreStackTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get oreId => $composableBuilder(
    column: $table.oreId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get qty => $composableBuilder(
    column: $table.qty,
    builder: (column) => ColumnFilters(column),
  );
}

class $$OreStackTableTableOrderingComposer
    extends Composer<_$AppDatabase, $OreStackTableTable> {
  $$OreStackTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get oreId => $composableBuilder(
    column: $table.oreId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get qty => $composableBuilder(
    column: $table.qty,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$OreStackTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $OreStackTableTable> {
  $$OreStackTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get oreId =>
      $composableBuilder(column: $table.oreId, builder: (column) => column);

  GeneratedColumn<int> get qty =>
      $composableBuilder(column: $table.qty, builder: (column) => column);
}

class $$OreStackTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $OreStackTableTable,
          OreStackRow,
          $$OreStackTableTableFilterComposer,
          $$OreStackTableTableOrderingComposer,
          $$OreStackTableTableAnnotationComposer,
          $$OreStackTableTableCreateCompanionBuilder,
          $$OreStackTableTableUpdateCompanionBuilder,
          (
            OreStackRow,
            BaseReferences<_$AppDatabase, $OreStackTableTable, OreStackRow>,
          ),
          OreStackRow,
          PrefetchHooks Function()
        > {
  $$OreStackTableTableTableManager(_$AppDatabase db, $OreStackTableTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$OreStackTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$OreStackTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$OreStackTableTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> oreId = const Value.absent(),
            Value<int> qty = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) => OreStackTableCompanion(oreId: oreId, qty: qty, rowid: rowid),
          createCompanionCallback:
              ({
                required String oreId,
                required int qty,
                Value<int> rowid = const Value.absent(),
              }) => OreStackTableCompanion.insert(
                oreId: oreId,
                qty: qty,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$OreStackTableTable, OreStackRow>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $OreStackTableTable,
                    OreStackRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$OreStackTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $OreStackTableTable,
      OreStackRow,
      $$OreStackTableTableFilterComposer,
      $$OreStackTableTableOrderingComposer,
      $$OreStackTableTableAnnotationComposer,
      $$OreStackTableTableCreateCompanionBuilder,
      $$OreStackTableTableUpdateCompanionBuilder,
      (
        OreStackRow,
        BaseReferences<_$AppDatabase, $OreStackTableTable, OreStackRow>,
      ),
      OreStackRow,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$PlayerTableTableTableManager get playerTable =>
      $$PlayerTableTableTableManager(_db, _db.playerTable);
  $$OreStackTableTableTableManager get oreStackTable =>
      $$OreStackTableTableTableManager(_db, _db.oreStackTable);
}
