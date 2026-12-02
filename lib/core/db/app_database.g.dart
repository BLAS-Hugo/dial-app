// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $RoastersTable extends Roasters with TableInfo<$RoastersTable, Roaster> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RoastersTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    clientDefault: newId,
  );
  static const VerificationMeta _ownerIdMeta = const VerificationMeta(
    'ownerId',
  );
  @override
  late final GeneratedColumn<String> ownerId = GeneratedColumn<String>(
    'owner_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    clientDefault: DateTime.now,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    clientDefault: DateTime.now,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<DateTime> deletedAt = GeneratedColumn<DateTime>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(minTextLength: 1),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _countryMeta = const VerificationMeta(
    'country',
  );
  @override
  late final GeneratedColumn<String> country = GeneratedColumn<String>(
    'country',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _cityMeta = const VerificationMeta('city');
  @override
  late final GeneratedColumn<String> city = GeneratedColumn<String>(
    'city',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    ownerId,
    createdAt,
    updatedAt,
    deletedAt,
    name,
    country,
    city,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'roasters';
  @override
  VerificationContext validateIntegrity(
    Insertable<Roaster> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('owner_id')) {
      context.handle(
        _ownerIdMeta,
        ownerId.isAcceptableOrUnknown(data['owner_id']!, _ownerIdMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('country')) {
      context.handle(
        _countryMeta,
        country.isAcceptableOrUnknown(data['country']!, _countryMeta),
      );
    }
    if (data.containsKey('city')) {
      context.handle(
        _cityMeta,
        city.isAcceptableOrUnknown(data['city']!, _cityMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Roaster map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Roaster(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      ownerId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}owner_id'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}deleted_at'],
      ),
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      country: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}country'],
      ),
      city: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}city'],
      ),
    );
  }

  @override
  $RoastersTable createAlias(String alias) {
    return $RoastersTable(attachedDatabase, alias);
  }
}

class Roaster extends DataClass implements Insertable<Roaster> {
  final String id;

  /// Null until accounts exist (phase D).
  final String? ownerId;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? deletedAt;
  final String name;

  /// ISO 3166-1 alpha-2, from `countries.json`.
  final String? country;
  final String? city;
  const Roaster({
    required this.id,
    this.ownerId,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
    required this.name,
    this.country,
    this.city,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    if (!nullToAbsent || ownerId != null) {
      map['owner_id'] = Variable<String>(ownerId);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<DateTime>(deletedAt);
    }
    map['name'] = Variable<String>(name);
    if (!nullToAbsent || country != null) {
      map['country'] = Variable<String>(country);
    }
    if (!nullToAbsent || city != null) {
      map['city'] = Variable<String>(city);
    }
    return map;
  }

  RoastersCompanion toCompanion(bool nullToAbsent) {
    return RoastersCompanion(
      id: Value(id),
      ownerId: ownerId == null && nullToAbsent
          ? const Value.absent()
          : Value(ownerId),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
      name: Value(name),
      country: country == null && nullToAbsent
          ? const Value.absent()
          : Value(country),
      city: city == null && nullToAbsent ? const Value.absent() : Value(city),
    );
  }

  factory Roaster.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Roaster(
      id: serializer.fromJson<String>(json['id']),
      ownerId: serializer.fromJson<String?>(json['ownerId']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
      name: serializer.fromJson<String>(json['name']),
      country: serializer.fromJson<String?>(json['country']),
      city: serializer.fromJson<String?>(json['city']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'ownerId': serializer.toJson<String?>(ownerId),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
      'name': serializer.toJson<String>(name),
      'country': serializer.toJson<String?>(country),
      'city': serializer.toJson<String?>(city),
    };
  }

  Roaster copyWith({
    String? id,
    Value<String?> ownerId = const Value.absent(),
    DateTime? createdAt,
    DateTime? updatedAt,
    Value<DateTime?> deletedAt = const Value.absent(),
    String? name,
    Value<String?> country = const Value.absent(),
    Value<String?> city = const Value.absent(),
  }) => Roaster(
    id: id ?? this.id,
    ownerId: ownerId.present ? ownerId.value : this.ownerId,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
    name: name ?? this.name,
    country: country.present ? country.value : this.country,
    city: city.present ? city.value : this.city,
  );
  Roaster copyWithCompanion(RoastersCompanion data) {
    return Roaster(
      id: data.id.present ? data.id.value : this.id,
      ownerId: data.ownerId.present ? data.ownerId.value : this.ownerId,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
      name: data.name.present ? data.name.value : this.name,
      country: data.country.present ? data.country.value : this.country,
      city: data.city.present ? data.city.value : this.city,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Roaster(')
          ..write('id: $id, ')
          ..write('ownerId: $ownerId, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('name: $name, ')
          ..write('country: $country, ')
          ..write('city: $city')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    ownerId,
    createdAt,
    updatedAt,
    deletedAt,
    name,
    country,
    city,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Roaster &&
          other.id == this.id &&
          other.ownerId == this.ownerId &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt &&
          other.name == this.name &&
          other.country == this.country &&
          other.city == this.city);
}

class RoastersCompanion extends UpdateCompanion<Roaster> {
  final Value<String> id;
  final Value<String?> ownerId;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<DateTime?> deletedAt;
  final Value<String> name;
  final Value<String?> country;
  final Value<String?> city;
  final Value<int> rowid;
  const RoastersCompanion({
    this.id = const Value.absent(),
    this.ownerId = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.name = const Value.absent(),
    this.country = const Value.absent(),
    this.city = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  RoastersCompanion.insert({
    this.id = const Value.absent(),
    this.ownerId = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    required String name,
    this.country = const Value.absent(),
    this.city = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : name = Value(name);
  static Insertable<Roaster> custom({
    Expression<String>? id,
    Expression<String>? ownerId,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<DateTime>? deletedAt,
    Expression<String>? name,
    Expression<String>? country,
    Expression<String>? city,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (ownerId != null) 'owner_id': ownerId,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (name != null) 'name': name,
      if (country != null) 'country': country,
      if (city != null) 'city': city,
      if (rowid != null) 'rowid': rowid,
    });
  }

  RoastersCompanion copyWith({
    Value<String>? id,
    Value<String?>? ownerId,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<DateTime?>? deletedAt,
    Value<String>? name,
    Value<String?>? country,
    Value<String?>? city,
    Value<int>? rowid,
  }) {
    return RoastersCompanion(
      id: id ?? this.id,
      ownerId: ownerId ?? this.ownerId,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      name: name ?? this.name,
      country: country ?? this.country,
      city: city ?? this.city,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (ownerId.present) {
      map['owner_id'] = Variable<String>(ownerId.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<DateTime>(deletedAt.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (country.present) {
      map['country'] = Variable<String>(country.value);
    }
    if (city.present) {
      map['city'] = Variable<String>(city.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RoastersCompanion(')
          ..write('id: $id, ')
          ..write('ownerId: $ownerId, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('name: $name, ')
          ..write('country: $country, ')
          ..write('city: $city, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $BeansTable extends Beans with TableInfo<$BeansTable, Bean> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $BeansTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    clientDefault: newId,
  );
  static const VerificationMeta _ownerIdMeta = const VerificationMeta(
    'ownerId',
  );
  @override
  late final GeneratedColumn<String> ownerId = GeneratedColumn<String>(
    'owner_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    clientDefault: DateTime.now,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    clientDefault: DateTime.now,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<DateTime> deletedAt = GeneratedColumn<DateTime>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _roasterIdMeta = const VerificationMeta(
    'roasterId',
  );
  @override
  late final GeneratedColumn<String> roasterId = GeneratedColumn<String>(
    'roaster_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES roasters (id)',
    ),
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(minTextLength: 1),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _regionMeta = const VerificationMeta('region');
  @override
  late final GeneratedColumn<String> region = GeneratedColumn<String>(
    'region',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _farmMeta = const VerificationMeta('farm');
  @override
  late final GeneratedColumn<String> farm = GeneratedColumn<String>(
    'farm',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _processMeta = const VerificationMeta(
    'process',
  );
  @override
  late final GeneratedColumn<String> process = GeneratedColumn<String>(
    'process',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<RoastIntent?, String>
  roastIntent = GeneratedColumn<String>(
    'roast_intent',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  ).withConverter<RoastIntent?>($BeansTable.$converterroastIntentn);
  static const VerificationMeta _roastStepMeta = const VerificationMeta(
    'roastStep',
  );
  @override
  late final GeneratedColumn<int> roastStep = GeneratedColumn<int>(
    'roast_step',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _agtronMeta = const VerificationMeta('agtron');
  @override
  late final GeneratedColumn<int> agtron = GeneratedColumn<int>(
    'agtron',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _decafMeta = const VerificationMeta('decaf');
  @override
  late final GeneratedColumn<bool> decaf = GeneratedColumn<bool>(
    'decaf',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("decaf" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _decafMethodMeta = const VerificationMeta(
    'decafMethod',
  );
  @override
  late final GeneratedColumn<String> decafMethod = GeneratedColumn<String>(
    'decaf_method',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _stapleMeta = const VerificationMeta('staple');
  @override
  late final GeneratedColumn<bool> staple = GeneratedColumn<bool>(
    'staple',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("staple" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _lowStockDosesMeta = const VerificationMeta(
    'lowStockDoses',
  );
  @override
  late final GeneratedColumn<int> lowStockDoses = GeneratedColumn<int>(
    'low_stock_doses',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(2),
  );
  static const VerificationMeta _extraJsonMeta = const VerificationMeta(
    'extraJson',
  );
  @override
  late final GeneratedColumn<String> extraJson = GeneratedColumn<String>(
    'extra_json',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    ownerId,
    createdAt,
    updatedAt,
    deletedAt,
    roasterId,
    name,
    region,
    farm,
    process,
    roastIntent,
    roastStep,
    agtron,
    decaf,
    decafMethod,
    staple,
    lowStockDoses,
    extraJson,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'beans';
  @override
  VerificationContext validateIntegrity(
    Insertable<Bean> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('owner_id')) {
      context.handle(
        _ownerIdMeta,
        ownerId.isAcceptableOrUnknown(data['owner_id']!, _ownerIdMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    if (data.containsKey('roaster_id')) {
      context.handle(
        _roasterIdMeta,
        roasterId.isAcceptableOrUnknown(data['roaster_id']!, _roasterIdMeta),
      );
    } else if (isInserting) {
      context.missing(_roasterIdMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('region')) {
      context.handle(
        _regionMeta,
        region.isAcceptableOrUnknown(data['region']!, _regionMeta),
      );
    }
    if (data.containsKey('farm')) {
      context.handle(
        _farmMeta,
        farm.isAcceptableOrUnknown(data['farm']!, _farmMeta),
      );
    }
    if (data.containsKey('process')) {
      context.handle(
        _processMeta,
        process.isAcceptableOrUnknown(data['process']!, _processMeta),
      );
    }
    if (data.containsKey('roast_step')) {
      context.handle(
        _roastStepMeta,
        roastStep.isAcceptableOrUnknown(data['roast_step']!, _roastStepMeta),
      );
    }
    if (data.containsKey('agtron')) {
      context.handle(
        _agtronMeta,
        agtron.isAcceptableOrUnknown(data['agtron']!, _agtronMeta),
      );
    }
    if (data.containsKey('decaf')) {
      context.handle(
        _decafMeta,
        decaf.isAcceptableOrUnknown(data['decaf']!, _decafMeta),
      );
    }
    if (data.containsKey('decaf_method')) {
      context.handle(
        _decafMethodMeta,
        decafMethod.isAcceptableOrUnknown(
          data['decaf_method']!,
          _decafMethodMeta,
        ),
      );
    }
    if (data.containsKey('staple')) {
      context.handle(
        _stapleMeta,
        staple.isAcceptableOrUnknown(data['staple']!, _stapleMeta),
      );
    }
    if (data.containsKey('low_stock_doses')) {
      context.handle(
        _lowStockDosesMeta,
        lowStockDoses.isAcceptableOrUnknown(
          data['low_stock_doses']!,
          _lowStockDosesMeta,
        ),
      );
    }
    if (data.containsKey('extra_json')) {
      context.handle(
        _extraJsonMeta,
        extraJson.isAcceptableOrUnknown(data['extra_json']!, _extraJsonMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Bean map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Bean(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      ownerId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}owner_id'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}deleted_at'],
      ),
      roasterId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}roaster_id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      region: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}region'],
      ),
      farm: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}farm'],
      ),
      process: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}process'],
      ),
      roastIntent: $BeansTable.$converterroastIntentn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}roast_intent'],
        ),
      ),
      roastStep: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}roast_step'],
      ),
      agtron: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}agtron'],
      ),
      decaf: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}decaf'],
      )!,
      decafMethod: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}decaf_method'],
      ),
      staple: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}staple'],
      )!,
      lowStockDoses: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}low_stock_doses'],
      )!,
      extraJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}extra_json'],
      ),
    );
  }

  @override
  $BeansTable createAlias(String alias) {
    return $BeansTable(attachedDatabase, alias);
  }

  static TypeConverter<RoastIntent, String> $converterroastIntent =
      const CodeConverter(RoastIntent.values);
  static TypeConverter<RoastIntent?, String?> $converterroastIntentn =
      NullAwareTypeConverter.wrap($converterroastIntent);
}

class Bean extends DataClass implements Insertable<Bean> {
  final String id;

  /// Null until accounts exist (phase D).
  final String? ownerId;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? deletedAt;
  final String roasterId;
  final String name;

  /// Learned picklists: free text the first time, suggested afterwards.
  final String? region;
  final String? farm;

  /// Process code from `processing_and_roast.json`, e.g. `anaerobic_natural`.
  final String? process;
  final RoastIntent? roastIntent;

  /// 1 (very light) to 6 (dark), see `processing_and_roast.json`.
  final int? roastStep;
  final int? agtron;
  final bool decaf;
  final String? decafMethod;

  /// A regular you rebuy; offers "rebuy" when its last bag runs out.
  final bool staple;
  final int lowStockDoses;

  /// Altitude, producer, harvest and other optional details.
  final String? extraJson;
  const Bean({
    required this.id,
    this.ownerId,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
    required this.roasterId,
    required this.name,
    this.region,
    this.farm,
    this.process,
    this.roastIntent,
    this.roastStep,
    this.agtron,
    required this.decaf,
    this.decafMethod,
    required this.staple,
    required this.lowStockDoses,
    this.extraJson,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    if (!nullToAbsent || ownerId != null) {
      map['owner_id'] = Variable<String>(ownerId);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<DateTime>(deletedAt);
    }
    map['roaster_id'] = Variable<String>(roasterId);
    map['name'] = Variable<String>(name);
    if (!nullToAbsent || region != null) {
      map['region'] = Variable<String>(region);
    }
    if (!nullToAbsent || farm != null) {
      map['farm'] = Variable<String>(farm);
    }
    if (!nullToAbsent || process != null) {
      map['process'] = Variable<String>(process);
    }
    if (!nullToAbsent || roastIntent != null) {
      map['roast_intent'] = Variable<String>(
        $BeansTable.$converterroastIntentn.toSql(roastIntent),
      );
    }
    if (!nullToAbsent || roastStep != null) {
      map['roast_step'] = Variable<int>(roastStep);
    }
    if (!nullToAbsent || agtron != null) {
      map['agtron'] = Variable<int>(agtron);
    }
    map['decaf'] = Variable<bool>(decaf);
    if (!nullToAbsent || decafMethod != null) {
      map['decaf_method'] = Variable<String>(decafMethod);
    }
    map['staple'] = Variable<bool>(staple);
    map['low_stock_doses'] = Variable<int>(lowStockDoses);
    if (!nullToAbsent || extraJson != null) {
      map['extra_json'] = Variable<String>(extraJson);
    }
    return map;
  }

  BeansCompanion toCompanion(bool nullToAbsent) {
    return BeansCompanion(
      id: Value(id),
      ownerId: ownerId == null && nullToAbsent
          ? const Value.absent()
          : Value(ownerId),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
      roasterId: Value(roasterId),
      name: Value(name),
      region: region == null && nullToAbsent
          ? const Value.absent()
          : Value(region),
      farm: farm == null && nullToAbsent ? const Value.absent() : Value(farm),
      process: process == null && nullToAbsent
          ? const Value.absent()
          : Value(process),
      roastIntent: roastIntent == null && nullToAbsent
          ? const Value.absent()
          : Value(roastIntent),
      roastStep: roastStep == null && nullToAbsent
          ? const Value.absent()
          : Value(roastStep),
      agtron: agtron == null && nullToAbsent
          ? const Value.absent()
          : Value(agtron),
      decaf: Value(decaf),
      decafMethod: decafMethod == null && nullToAbsent
          ? const Value.absent()
          : Value(decafMethod),
      staple: Value(staple),
      lowStockDoses: Value(lowStockDoses),
      extraJson: extraJson == null && nullToAbsent
          ? const Value.absent()
          : Value(extraJson),
    );
  }

  factory Bean.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Bean(
      id: serializer.fromJson<String>(json['id']),
      ownerId: serializer.fromJson<String?>(json['ownerId']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
      roasterId: serializer.fromJson<String>(json['roasterId']),
      name: serializer.fromJson<String>(json['name']),
      region: serializer.fromJson<String?>(json['region']),
      farm: serializer.fromJson<String?>(json['farm']),
      process: serializer.fromJson<String?>(json['process']),
      roastIntent: serializer.fromJson<RoastIntent?>(json['roastIntent']),
      roastStep: serializer.fromJson<int?>(json['roastStep']),
      agtron: serializer.fromJson<int?>(json['agtron']),
      decaf: serializer.fromJson<bool>(json['decaf']),
      decafMethod: serializer.fromJson<String?>(json['decafMethod']),
      staple: serializer.fromJson<bool>(json['staple']),
      lowStockDoses: serializer.fromJson<int>(json['lowStockDoses']),
      extraJson: serializer.fromJson<String?>(json['extraJson']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'ownerId': serializer.toJson<String?>(ownerId),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
      'roasterId': serializer.toJson<String>(roasterId),
      'name': serializer.toJson<String>(name),
      'region': serializer.toJson<String?>(region),
      'farm': serializer.toJson<String?>(farm),
      'process': serializer.toJson<String?>(process),
      'roastIntent': serializer.toJson<RoastIntent?>(roastIntent),
      'roastStep': serializer.toJson<int?>(roastStep),
      'agtron': serializer.toJson<int?>(agtron),
      'decaf': serializer.toJson<bool>(decaf),
      'decafMethod': serializer.toJson<String?>(decafMethod),
      'staple': serializer.toJson<bool>(staple),
      'lowStockDoses': serializer.toJson<int>(lowStockDoses),
      'extraJson': serializer.toJson<String?>(extraJson),
    };
  }

  Bean copyWith({
    String? id,
    Value<String?> ownerId = const Value.absent(),
    DateTime? createdAt,
    DateTime? updatedAt,
    Value<DateTime?> deletedAt = const Value.absent(),
    String? roasterId,
    String? name,
    Value<String?> region = const Value.absent(),
    Value<String?> farm = const Value.absent(),
    Value<String?> process = const Value.absent(),
    Value<RoastIntent?> roastIntent = const Value.absent(),
    Value<int?> roastStep = const Value.absent(),
    Value<int?> agtron = const Value.absent(),
    bool? decaf,
    Value<String?> decafMethod = const Value.absent(),
    bool? staple,
    int? lowStockDoses,
    Value<String?> extraJson = const Value.absent(),
  }) => Bean(
    id: id ?? this.id,
    ownerId: ownerId.present ? ownerId.value : this.ownerId,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
    roasterId: roasterId ?? this.roasterId,
    name: name ?? this.name,
    region: region.present ? region.value : this.region,
    farm: farm.present ? farm.value : this.farm,
    process: process.present ? process.value : this.process,
    roastIntent: roastIntent.present ? roastIntent.value : this.roastIntent,
    roastStep: roastStep.present ? roastStep.value : this.roastStep,
    agtron: agtron.present ? agtron.value : this.agtron,
    decaf: decaf ?? this.decaf,
    decafMethod: decafMethod.present ? decafMethod.value : this.decafMethod,
    staple: staple ?? this.staple,
    lowStockDoses: lowStockDoses ?? this.lowStockDoses,
    extraJson: extraJson.present ? extraJson.value : this.extraJson,
  );
  Bean copyWithCompanion(BeansCompanion data) {
    return Bean(
      id: data.id.present ? data.id.value : this.id,
      ownerId: data.ownerId.present ? data.ownerId.value : this.ownerId,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
      roasterId: data.roasterId.present ? data.roasterId.value : this.roasterId,
      name: data.name.present ? data.name.value : this.name,
      region: data.region.present ? data.region.value : this.region,
      farm: data.farm.present ? data.farm.value : this.farm,
      process: data.process.present ? data.process.value : this.process,
      roastIntent: data.roastIntent.present
          ? data.roastIntent.value
          : this.roastIntent,
      roastStep: data.roastStep.present ? data.roastStep.value : this.roastStep,
      agtron: data.agtron.present ? data.agtron.value : this.agtron,
      decaf: data.decaf.present ? data.decaf.value : this.decaf,
      decafMethod: data.decafMethod.present
          ? data.decafMethod.value
          : this.decafMethod,
      staple: data.staple.present ? data.staple.value : this.staple,
      lowStockDoses: data.lowStockDoses.present
          ? data.lowStockDoses.value
          : this.lowStockDoses,
      extraJson: data.extraJson.present ? data.extraJson.value : this.extraJson,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Bean(')
          ..write('id: $id, ')
          ..write('ownerId: $ownerId, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('roasterId: $roasterId, ')
          ..write('name: $name, ')
          ..write('region: $region, ')
          ..write('farm: $farm, ')
          ..write('process: $process, ')
          ..write('roastIntent: $roastIntent, ')
          ..write('roastStep: $roastStep, ')
          ..write('agtron: $agtron, ')
          ..write('decaf: $decaf, ')
          ..write('decafMethod: $decafMethod, ')
          ..write('staple: $staple, ')
          ..write('lowStockDoses: $lowStockDoses, ')
          ..write('extraJson: $extraJson')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    ownerId,
    createdAt,
    updatedAt,
    deletedAt,
    roasterId,
    name,
    region,
    farm,
    process,
    roastIntent,
    roastStep,
    agtron,
    decaf,
    decafMethod,
    staple,
    lowStockDoses,
    extraJson,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Bean &&
          other.id == this.id &&
          other.ownerId == this.ownerId &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt &&
          other.roasterId == this.roasterId &&
          other.name == this.name &&
          other.region == this.region &&
          other.farm == this.farm &&
          other.process == this.process &&
          other.roastIntent == this.roastIntent &&
          other.roastStep == this.roastStep &&
          other.agtron == this.agtron &&
          other.decaf == this.decaf &&
          other.decafMethod == this.decafMethod &&
          other.staple == this.staple &&
          other.lowStockDoses == this.lowStockDoses &&
          other.extraJson == this.extraJson);
}

class BeansCompanion extends UpdateCompanion<Bean> {
  final Value<String> id;
  final Value<String?> ownerId;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<DateTime?> deletedAt;
  final Value<String> roasterId;
  final Value<String> name;
  final Value<String?> region;
  final Value<String?> farm;
  final Value<String?> process;
  final Value<RoastIntent?> roastIntent;
  final Value<int?> roastStep;
  final Value<int?> agtron;
  final Value<bool> decaf;
  final Value<String?> decafMethod;
  final Value<bool> staple;
  final Value<int> lowStockDoses;
  final Value<String?> extraJson;
  final Value<int> rowid;
  const BeansCompanion({
    this.id = const Value.absent(),
    this.ownerId = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.roasterId = const Value.absent(),
    this.name = const Value.absent(),
    this.region = const Value.absent(),
    this.farm = const Value.absent(),
    this.process = const Value.absent(),
    this.roastIntent = const Value.absent(),
    this.roastStep = const Value.absent(),
    this.agtron = const Value.absent(),
    this.decaf = const Value.absent(),
    this.decafMethod = const Value.absent(),
    this.staple = const Value.absent(),
    this.lowStockDoses = const Value.absent(),
    this.extraJson = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  BeansCompanion.insert({
    this.id = const Value.absent(),
    this.ownerId = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    required String roasterId,
    required String name,
    this.region = const Value.absent(),
    this.farm = const Value.absent(),
    this.process = const Value.absent(),
    this.roastIntent = const Value.absent(),
    this.roastStep = const Value.absent(),
    this.agtron = const Value.absent(),
    this.decaf = const Value.absent(),
    this.decafMethod = const Value.absent(),
    this.staple = const Value.absent(),
    this.lowStockDoses = const Value.absent(),
    this.extraJson = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : roasterId = Value(roasterId),
       name = Value(name);
  static Insertable<Bean> custom({
    Expression<String>? id,
    Expression<String>? ownerId,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<DateTime>? deletedAt,
    Expression<String>? roasterId,
    Expression<String>? name,
    Expression<String>? region,
    Expression<String>? farm,
    Expression<String>? process,
    Expression<String>? roastIntent,
    Expression<int>? roastStep,
    Expression<int>? agtron,
    Expression<bool>? decaf,
    Expression<String>? decafMethod,
    Expression<bool>? staple,
    Expression<int>? lowStockDoses,
    Expression<String>? extraJson,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (ownerId != null) 'owner_id': ownerId,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (roasterId != null) 'roaster_id': roasterId,
      if (name != null) 'name': name,
      if (region != null) 'region': region,
      if (farm != null) 'farm': farm,
      if (process != null) 'process': process,
      if (roastIntent != null) 'roast_intent': roastIntent,
      if (roastStep != null) 'roast_step': roastStep,
      if (agtron != null) 'agtron': agtron,
      if (decaf != null) 'decaf': decaf,
      if (decafMethod != null) 'decaf_method': decafMethod,
      if (staple != null) 'staple': staple,
      if (lowStockDoses != null) 'low_stock_doses': lowStockDoses,
      if (extraJson != null) 'extra_json': extraJson,
      if (rowid != null) 'rowid': rowid,
    });
  }

  BeansCompanion copyWith({
    Value<String>? id,
    Value<String?>? ownerId,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<DateTime?>? deletedAt,
    Value<String>? roasterId,
    Value<String>? name,
    Value<String?>? region,
    Value<String?>? farm,
    Value<String?>? process,
    Value<RoastIntent?>? roastIntent,
    Value<int?>? roastStep,
    Value<int?>? agtron,
    Value<bool>? decaf,
    Value<String?>? decafMethod,
    Value<bool>? staple,
    Value<int>? lowStockDoses,
    Value<String?>? extraJson,
    Value<int>? rowid,
  }) {
    return BeansCompanion(
      id: id ?? this.id,
      ownerId: ownerId ?? this.ownerId,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      roasterId: roasterId ?? this.roasterId,
      name: name ?? this.name,
      region: region ?? this.region,
      farm: farm ?? this.farm,
      process: process ?? this.process,
      roastIntent: roastIntent ?? this.roastIntent,
      roastStep: roastStep ?? this.roastStep,
      agtron: agtron ?? this.agtron,
      decaf: decaf ?? this.decaf,
      decafMethod: decafMethod ?? this.decafMethod,
      staple: staple ?? this.staple,
      lowStockDoses: lowStockDoses ?? this.lowStockDoses,
      extraJson: extraJson ?? this.extraJson,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (ownerId.present) {
      map['owner_id'] = Variable<String>(ownerId.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<DateTime>(deletedAt.value);
    }
    if (roasterId.present) {
      map['roaster_id'] = Variable<String>(roasterId.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (region.present) {
      map['region'] = Variable<String>(region.value);
    }
    if (farm.present) {
      map['farm'] = Variable<String>(farm.value);
    }
    if (process.present) {
      map['process'] = Variable<String>(process.value);
    }
    if (roastIntent.present) {
      map['roast_intent'] = Variable<String>(
        $BeansTable.$converterroastIntentn.toSql(roastIntent.value),
      );
    }
    if (roastStep.present) {
      map['roast_step'] = Variable<int>(roastStep.value);
    }
    if (agtron.present) {
      map['agtron'] = Variable<int>(agtron.value);
    }
    if (decaf.present) {
      map['decaf'] = Variable<bool>(decaf.value);
    }
    if (decafMethod.present) {
      map['decaf_method'] = Variable<String>(decafMethod.value);
    }
    if (staple.present) {
      map['staple'] = Variable<bool>(staple.value);
    }
    if (lowStockDoses.present) {
      map['low_stock_doses'] = Variable<int>(lowStockDoses.value);
    }
    if (extraJson.present) {
      map['extra_json'] = Variable<String>(extraJson.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('BeansCompanion(')
          ..write('id: $id, ')
          ..write('ownerId: $ownerId, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('roasterId: $roasterId, ')
          ..write('name: $name, ')
          ..write('region: $region, ')
          ..write('farm: $farm, ')
          ..write('process: $process, ')
          ..write('roastIntent: $roastIntent, ')
          ..write('roastStep: $roastStep, ')
          ..write('agtron: $agtron, ')
          ..write('decaf: $decaf, ')
          ..write('decafMethod: $decafMethod, ')
          ..write('staple: $staple, ')
          ..write('lowStockDoses: $lowStockDoses, ')
          ..write('extraJson: $extraJson, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $BeanCountriesTable extends BeanCountries
    with TableInfo<$BeanCountriesTable, BeanCountry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $BeanCountriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _beanIdMeta = const VerificationMeta('beanId');
  @override
  late final GeneratedColumn<String> beanId = GeneratedColumn<String>(
    'bean_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES beans (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _codeMeta = const VerificationMeta('code');
  @override
  late final GeneratedColumn<String> code = GeneratedColumn<String>(
    'code',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [beanId, code];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'bean_countries';
  @override
  VerificationContext validateIntegrity(
    Insertable<BeanCountry> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('bean_id')) {
      context.handle(
        _beanIdMeta,
        beanId.isAcceptableOrUnknown(data['bean_id']!, _beanIdMeta),
      );
    } else if (isInserting) {
      context.missing(_beanIdMeta);
    }
    if (data.containsKey('code')) {
      context.handle(
        _codeMeta,
        code.isAcceptableOrUnknown(data['code']!, _codeMeta),
      );
    } else if (isInserting) {
      context.missing(_codeMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {beanId, code};
  @override
  BeanCountry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return BeanCountry(
      beanId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}bean_id'],
      )!,
      code: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}code'],
      )!,
    );
  }

  @override
  $BeanCountriesTable createAlias(String alias) {
    return $BeanCountriesTable(attachedDatabase, alias);
  }
}

class BeanCountry extends DataClass implements Insertable<BeanCountry> {
  final String beanId;
  final String code;
  const BeanCountry({required this.beanId, required this.code});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['bean_id'] = Variable<String>(beanId);
    map['code'] = Variable<String>(code);
    return map;
  }

  BeanCountriesCompanion toCompanion(bool nullToAbsent) {
    return BeanCountriesCompanion(beanId: Value(beanId), code: Value(code));
  }

  factory BeanCountry.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return BeanCountry(
      beanId: serializer.fromJson<String>(json['beanId']),
      code: serializer.fromJson<String>(json['code']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'beanId': serializer.toJson<String>(beanId),
      'code': serializer.toJson<String>(code),
    };
  }

  BeanCountry copyWith({String? beanId, String? code}) =>
      BeanCountry(beanId: beanId ?? this.beanId, code: code ?? this.code);
  BeanCountry copyWithCompanion(BeanCountriesCompanion data) {
    return BeanCountry(
      beanId: data.beanId.present ? data.beanId.value : this.beanId,
      code: data.code.present ? data.code.value : this.code,
    );
  }

  @override
  String toString() {
    return (StringBuffer('BeanCountry(')
          ..write('beanId: $beanId, ')
          ..write('code: $code')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(beanId, code);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is BeanCountry &&
          other.beanId == this.beanId &&
          other.code == this.code);
}

class BeanCountriesCompanion extends UpdateCompanion<BeanCountry> {
  final Value<String> beanId;
  final Value<String> code;
  final Value<int> rowid;
  const BeanCountriesCompanion({
    this.beanId = const Value.absent(),
    this.code = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  BeanCountriesCompanion.insert({
    required String beanId,
    required String code,
    this.rowid = const Value.absent(),
  }) : beanId = Value(beanId),
       code = Value(code);
  static Insertable<BeanCountry> custom({
    Expression<String>? beanId,
    Expression<String>? code,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (beanId != null) 'bean_id': beanId,
      if (code != null) 'code': code,
      if (rowid != null) 'rowid': rowid,
    });
  }

  BeanCountriesCompanion copyWith({
    Value<String>? beanId,
    Value<String>? code,
    Value<int>? rowid,
  }) {
    return BeanCountriesCompanion(
      beanId: beanId ?? this.beanId,
      code: code ?? this.code,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (beanId.present) {
      map['bean_id'] = Variable<String>(beanId.value);
    }
    if (code.present) {
      map['code'] = Variable<String>(code.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('BeanCountriesCompanion(')
          ..write('beanId: $beanId, ')
          ..write('code: $code, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $BeanVarietiesTable extends BeanVarieties
    with TableInfo<$BeanVarietiesTable, BeanVariety> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $BeanVarietiesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _beanIdMeta = const VerificationMeta('beanId');
  @override
  late final GeneratedColumn<String> beanId = GeneratedColumn<String>(
    'bean_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES beans (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _codeMeta = const VerificationMeta('code');
  @override
  late final GeneratedColumn<String> code = GeneratedColumn<String>(
    'code',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [beanId, code];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'bean_varieties';
  @override
  VerificationContext validateIntegrity(
    Insertable<BeanVariety> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('bean_id')) {
      context.handle(
        _beanIdMeta,
        beanId.isAcceptableOrUnknown(data['bean_id']!, _beanIdMeta),
      );
    } else if (isInserting) {
      context.missing(_beanIdMeta);
    }
    if (data.containsKey('code')) {
      context.handle(
        _codeMeta,
        code.isAcceptableOrUnknown(data['code']!, _codeMeta),
      );
    } else if (isInserting) {
      context.missing(_codeMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {beanId, code};
  @override
  BeanVariety map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return BeanVariety(
      beanId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}bean_id'],
      )!,
      code: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}code'],
      )!,
    );
  }

  @override
  $BeanVarietiesTable createAlias(String alias) {
    return $BeanVarietiesTable(attachedDatabase, alias);
  }
}

class BeanVariety extends DataClass implements Insertable<BeanVariety> {
  final String beanId;
  final String code;
  const BeanVariety({required this.beanId, required this.code});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['bean_id'] = Variable<String>(beanId);
    map['code'] = Variable<String>(code);
    return map;
  }

  BeanVarietiesCompanion toCompanion(bool nullToAbsent) {
    return BeanVarietiesCompanion(beanId: Value(beanId), code: Value(code));
  }

  factory BeanVariety.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return BeanVariety(
      beanId: serializer.fromJson<String>(json['beanId']),
      code: serializer.fromJson<String>(json['code']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'beanId': serializer.toJson<String>(beanId),
      'code': serializer.toJson<String>(code),
    };
  }

  BeanVariety copyWith({String? beanId, String? code}) =>
      BeanVariety(beanId: beanId ?? this.beanId, code: code ?? this.code);
  BeanVariety copyWithCompanion(BeanVarietiesCompanion data) {
    return BeanVariety(
      beanId: data.beanId.present ? data.beanId.value : this.beanId,
      code: data.code.present ? data.code.value : this.code,
    );
  }

  @override
  String toString() {
    return (StringBuffer('BeanVariety(')
          ..write('beanId: $beanId, ')
          ..write('code: $code')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(beanId, code);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is BeanVariety &&
          other.beanId == this.beanId &&
          other.code == this.code);
}

class BeanVarietiesCompanion extends UpdateCompanion<BeanVariety> {
  final Value<String> beanId;
  final Value<String> code;
  final Value<int> rowid;
  const BeanVarietiesCompanion({
    this.beanId = const Value.absent(),
    this.code = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  BeanVarietiesCompanion.insert({
    required String beanId,
    required String code,
    this.rowid = const Value.absent(),
  }) : beanId = Value(beanId),
       code = Value(code);
  static Insertable<BeanVariety> custom({
    Expression<String>? beanId,
    Expression<String>? code,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (beanId != null) 'bean_id': beanId,
      if (code != null) 'code': code,
      if (rowid != null) 'rowid': rowid,
    });
  }

  BeanVarietiesCompanion copyWith({
    Value<String>? beanId,
    Value<String>? code,
    Value<int>? rowid,
  }) {
    return BeanVarietiesCompanion(
      beanId: beanId ?? this.beanId,
      code: code ?? this.code,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (beanId.present) {
      map['bean_id'] = Variable<String>(beanId.value);
    }
    if (code.present) {
      map['code'] = Variable<String>(code.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('BeanVarietiesCompanion(')
          ..write('beanId: $beanId, ')
          ..write('code: $code, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $BeanRoasterNotesTable extends BeanRoasterNotes
    with TableInfo<$BeanRoasterNotesTable, BeanRoasterNote> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $BeanRoasterNotesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _beanIdMeta = const VerificationMeta('beanId');
  @override
  late final GeneratedColumn<String> beanId = GeneratedColumn<String>(
    'bean_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES beans (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _flavourMeta = const VerificationMeta(
    'flavour',
  );
  @override
  late final GeneratedColumn<String> flavour = GeneratedColumn<String>(
    'flavour',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [beanId, flavour];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'bean_roaster_notes';
  @override
  VerificationContext validateIntegrity(
    Insertable<BeanRoasterNote> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('bean_id')) {
      context.handle(
        _beanIdMeta,
        beanId.isAcceptableOrUnknown(data['bean_id']!, _beanIdMeta),
      );
    } else if (isInserting) {
      context.missing(_beanIdMeta);
    }
    if (data.containsKey('flavour')) {
      context.handle(
        _flavourMeta,
        flavour.isAcceptableOrUnknown(data['flavour']!, _flavourMeta),
      );
    } else if (isInserting) {
      context.missing(_flavourMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {beanId, flavour};
  @override
  BeanRoasterNote map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return BeanRoasterNote(
      beanId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}bean_id'],
      )!,
      flavour: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}flavour'],
      )!,
    );
  }

  @override
  $BeanRoasterNotesTable createAlias(String alias) {
    return $BeanRoasterNotesTable(attachedDatabase, alias);
  }
}

class BeanRoasterNote extends DataClass implements Insertable<BeanRoasterNote> {
  final String beanId;
  final String flavour;
  const BeanRoasterNote({required this.beanId, required this.flavour});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['bean_id'] = Variable<String>(beanId);
    map['flavour'] = Variable<String>(flavour);
    return map;
  }

  BeanRoasterNotesCompanion toCompanion(bool nullToAbsent) {
    return BeanRoasterNotesCompanion(
      beanId: Value(beanId),
      flavour: Value(flavour),
    );
  }

  factory BeanRoasterNote.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return BeanRoasterNote(
      beanId: serializer.fromJson<String>(json['beanId']),
      flavour: serializer.fromJson<String>(json['flavour']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'beanId': serializer.toJson<String>(beanId),
      'flavour': serializer.toJson<String>(flavour),
    };
  }

  BeanRoasterNote copyWith({String? beanId, String? flavour}) =>
      BeanRoasterNote(
        beanId: beanId ?? this.beanId,
        flavour: flavour ?? this.flavour,
      );
  BeanRoasterNote copyWithCompanion(BeanRoasterNotesCompanion data) {
    return BeanRoasterNote(
      beanId: data.beanId.present ? data.beanId.value : this.beanId,
      flavour: data.flavour.present ? data.flavour.value : this.flavour,
    );
  }

  @override
  String toString() {
    return (StringBuffer('BeanRoasterNote(')
          ..write('beanId: $beanId, ')
          ..write('flavour: $flavour')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(beanId, flavour);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is BeanRoasterNote &&
          other.beanId == this.beanId &&
          other.flavour == this.flavour);
}

class BeanRoasterNotesCompanion extends UpdateCompanion<BeanRoasterNote> {
  final Value<String> beanId;
  final Value<String> flavour;
  final Value<int> rowid;
  const BeanRoasterNotesCompanion({
    this.beanId = const Value.absent(),
    this.flavour = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  BeanRoasterNotesCompanion.insert({
    required String beanId,
    required String flavour,
    this.rowid = const Value.absent(),
  }) : beanId = Value(beanId),
       flavour = Value(flavour);
  static Insertable<BeanRoasterNote> custom({
    Expression<String>? beanId,
    Expression<String>? flavour,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (beanId != null) 'bean_id': beanId,
      if (flavour != null) 'flavour': flavour,
      if (rowid != null) 'rowid': rowid,
    });
  }

  BeanRoasterNotesCompanion copyWith({
    Value<String>? beanId,
    Value<String>? flavour,
    Value<int>? rowid,
  }) {
    return BeanRoasterNotesCompanion(
      beanId: beanId ?? this.beanId,
      flavour: flavour ?? this.flavour,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (beanId.present) {
      map['bean_id'] = Variable<String>(beanId.value);
    }
    if (flavour.present) {
      map['flavour'] = Variable<String>(flavour.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('BeanRoasterNotesCompanion(')
          ..write('beanId: $beanId, ')
          ..write('flavour: $flavour, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $BagsTable extends Bags with TableInfo<$BagsTable, Bag> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $BagsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    clientDefault: newId,
  );
  static const VerificationMeta _ownerIdMeta = const VerificationMeta(
    'ownerId',
  );
  @override
  late final GeneratedColumn<String> ownerId = GeneratedColumn<String>(
    'owner_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    clientDefault: DateTime.now,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    clientDefault: DateTime.now,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<DateTime> deletedAt = GeneratedColumn<DateTime>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _beanIdMeta = const VerificationMeta('beanId');
  @override
  late final GeneratedColumn<String> beanId = GeneratedColumn<String>(
    'bean_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES beans (id)',
    ),
  );
  static const VerificationMeta _parentBagIdMeta = const VerificationMeta(
    'parentBagId',
  );
  @override
  late final GeneratedColumn<String> parentBagId = GeneratedColumn<String>(
    'parent_bag_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES bags (id)',
    ),
  );
  static const VerificationMeta _roastDateMeta = const VerificationMeta(
    'roastDate',
  );
  @override
  late final GeneratedColumn<DateTime> roastDate = GeneratedColumn<DateTime>(
    'roast_date',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _initialWeightGMeta = const VerificationMeta(
    'initialWeightG',
  );
  @override
  late final GeneratedColumn<int> initialWeightG = GeneratedColumn<int>(
    'initial_weight_g',
    aliasedName,
    false,
    check: () => ComparableExpr(initialWeightG).isBiggerThanValue(0),
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<BagStatus, String> status =
      GeneratedColumn<String>(
        'status',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant('sealed'),
      ).withConverter<BagStatus>($BagsTable.$converterstatus);
  static const VerificationMeta _openedAtMeta = const VerificationMeta(
    'openedAt',
  );
  @override
  late final GeneratedColumn<DateTime> openedAt = GeneratedColumn<DateTime>(
    'opened_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _finishedAtMeta = const VerificationMeta(
    'finishedAt',
  );
  @override
  late final GeneratedColumn<DateTime> finishedAt = GeneratedColumn<DateTime>(
    'finished_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    ownerId,
    createdAt,
    updatedAt,
    deletedAt,
    beanId,
    parentBagId,
    roastDate,
    initialWeightG,
    status,
    openedAt,
    finishedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'bags';
  @override
  VerificationContext validateIntegrity(
    Insertable<Bag> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('owner_id')) {
      context.handle(
        _ownerIdMeta,
        ownerId.isAcceptableOrUnknown(data['owner_id']!, _ownerIdMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    if (data.containsKey('bean_id')) {
      context.handle(
        _beanIdMeta,
        beanId.isAcceptableOrUnknown(data['bean_id']!, _beanIdMeta),
      );
    } else if (isInserting) {
      context.missing(_beanIdMeta);
    }
    if (data.containsKey('parent_bag_id')) {
      context.handle(
        _parentBagIdMeta,
        parentBagId.isAcceptableOrUnknown(
          data['parent_bag_id']!,
          _parentBagIdMeta,
        ),
      );
    }
    if (data.containsKey('roast_date')) {
      context.handle(
        _roastDateMeta,
        roastDate.isAcceptableOrUnknown(data['roast_date']!, _roastDateMeta),
      );
    } else if (isInserting) {
      context.missing(_roastDateMeta);
    }
    if (data.containsKey('initial_weight_g')) {
      context.handle(
        _initialWeightGMeta,
        initialWeightG.isAcceptableOrUnknown(
          data['initial_weight_g']!,
          _initialWeightGMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_initialWeightGMeta);
    }
    if (data.containsKey('opened_at')) {
      context.handle(
        _openedAtMeta,
        openedAt.isAcceptableOrUnknown(data['opened_at']!, _openedAtMeta),
      );
    }
    if (data.containsKey('finished_at')) {
      context.handle(
        _finishedAtMeta,
        finishedAt.isAcceptableOrUnknown(data['finished_at']!, _finishedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Bag map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Bag(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      ownerId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}owner_id'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}deleted_at'],
      ),
      beanId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}bean_id'],
      )!,
      parentBagId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}parent_bag_id'],
      ),
      roastDate: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}roast_date'],
      )!,
      initialWeightG: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}initial_weight_g'],
      )!,
      status: $BagsTable.$converterstatus.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}status'],
        )!,
      ),
      openedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}opened_at'],
      ),
      finishedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}finished_at'],
      ),
    );
  }

  @override
  $BagsTable createAlias(String alias) {
    return $BagsTable(attachedDatabase, alias);
  }

  static TypeConverter<BagStatus, String> $converterstatus =
      const CodeConverter(BagStatus.values);
}

class Bag extends DataClass implements Insertable<Bag> {
  final String id;

  /// Null until accounts exist (phase D).
  final String? ownerId;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? deletedAt;
  final String beanId;

  /// Set when a bag is split (e.g. half frozen).
  final String? parentBagId;
  final DateTime roastDate;
  final int initialWeightG;
  final BagStatus status;
  final DateTime? openedAt;
  final DateTime? finishedAt;
  const Bag({
    required this.id,
    this.ownerId,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
    required this.beanId,
    this.parentBagId,
    required this.roastDate,
    required this.initialWeightG,
    required this.status,
    this.openedAt,
    this.finishedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    if (!nullToAbsent || ownerId != null) {
      map['owner_id'] = Variable<String>(ownerId);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<DateTime>(deletedAt);
    }
    map['bean_id'] = Variable<String>(beanId);
    if (!nullToAbsent || parentBagId != null) {
      map['parent_bag_id'] = Variable<String>(parentBagId);
    }
    map['roast_date'] = Variable<DateTime>(roastDate);
    map['initial_weight_g'] = Variable<int>(initialWeightG);
    {
      map['status'] = Variable<String>(
        $BagsTable.$converterstatus.toSql(status),
      );
    }
    if (!nullToAbsent || openedAt != null) {
      map['opened_at'] = Variable<DateTime>(openedAt);
    }
    if (!nullToAbsent || finishedAt != null) {
      map['finished_at'] = Variable<DateTime>(finishedAt);
    }
    return map;
  }

  BagsCompanion toCompanion(bool nullToAbsent) {
    return BagsCompanion(
      id: Value(id),
      ownerId: ownerId == null && nullToAbsent
          ? const Value.absent()
          : Value(ownerId),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
      beanId: Value(beanId),
      parentBagId: parentBagId == null && nullToAbsent
          ? const Value.absent()
          : Value(parentBagId),
      roastDate: Value(roastDate),
      initialWeightG: Value(initialWeightG),
      status: Value(status),
      openedAt: openedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(openedAt),
      finishedAt: finishedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(finishedAt),
    );
  }

  factory Bag.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Bag(
      id: serializer.fromJson<String>(json['id']),
      ownerId: serializer.fromJson<String?>(json['ownerId']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
      beanId: serializer.fromJson<String>(json['beanId']),
      parentBagId: serializer.fromJson<String?>(json['parentBagId']),
      roastDate: serializer.fromJson<DateTime>(json['roastDate']),
      initialWeightG: serializer.fromJson<int>(json['initialWeightG']),
      status: serializer.fromJson<BagStatus>(json['status']),
      openedAt: serializer.fromJson<DateTime?>(json['openedAt']),
      finishedAt: serializer.fromJson<DateTime?>(json['finishedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'ownerId': serializer.toJson<String?>(ownerId),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
      'beanId': serializer.toJson<String>(beanId),
      'parentBagId': serializer.toJson<String?>(parentBagId),
      'roastDate': serializer.toJson<DateTime>(roastDate),
      'initialWeightG': serializer.toJson<int>(initialWeightG),
      'status': serializer.toJson<BagStatus>(status),
      'openedAt': serializer.toJson<DateTime?>(openedAt),
      'finishedAt': serializer.toJson<DateTime?>(finishedAt),
    };
  }

  Bag copyWith({
    String? id,
    Value<String?> ownerId = const Value.absent(),
    DateTime? createdAt,
    DateTime? updatedAt,
    Value<DateTime?> deletedAt = const Value.absent(),
    String? beanId,
    Value<String?> parentBagId = const Value.absent(),
    DateTime? roastDate,
    int? initialWeightG,
    BagStatus? status,
    Value<DateTime?> openedAt = const Value.absent(),
    Value<DateTime?> finishedAt = const Value.absent(),
  }) => Bag(
    id: id ?? this.id,
    ownerId: ownerId.present ? ownerId.value : this.ownerId,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
    beanId: beanId ?? this.beanId,
    parentBagId: parentBagId.present ? parentBagId.value : this.parentBagId,
    roastDate: roastDate ?? this.roastDate,
    initialWeightG: initialWeightG ?? this.initialWeightG,
    status: status ?? this.status,
    openedAt: openedAt.present ? openedAt.value : this.openedAt,
    finishedAt: finishedAt.present ? finishedAt.value : this.finishedAt,
  );
  Bag copyWithCompanion(BagsCompanion data) {
    return Bag(
      id: data.id.present ? data.id.value : this.id,
      ownerId: data.ownerId.present ? data.ownerId.value : this.ownerId,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
      beanId: data.beanId.present ? data.beanId.value : this.beanId,
      parentBagId: data.parentBagId.present
          ? data.parentBagId.value
          : this.parentBagId,
      roastDate: data.roastDate.present ? data.roastDate.value : this.roastDate,
      initialWeightG: data.initialWeightG.present
          ? data.initialWeightG.value
          : this.initialWeightG,
      status: data.status.present ? data.status.value : this.status,
      openedAt: data.openedAt.present ? data.openedAt.value : this.openedAt,
      finishedAt: data.finishedAt.present
          ? data.finishedAt.value
          : this.finishedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Bag(')
          ..write('id: $id, ')
          ..write('ownerId: $ownerId, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('beanId: $beanId, ')
          ..write('parentBagId: $parentBagId, ')
          ..write('roastDate: $roastDate, ')
          ..write('initialWeightG: $initialWeightG, ')
          ..write('status: $status, ')
          ..write('openedAt: $openedAt, ')
          ..write('finishedAt: $finishedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    ownerId,
    createdAt,
    updatedAt,
    deletedAt,
    beanId,
    parentBagId,
    roastDate,
    initialWeightG,
    status,
    openedAt,
    finishedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Bag &&
          other.id == this.id &&
          other.ownerId == this.ownerId &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt &&
          other.beanId == this.beanId &&
          other.parentBagId == this.parentBagId &&
          other.roastDate == this.roastDate &&
          other.initialWeightG == this.initialWeightG &&
          other.status == this.status &&
          other.openedAt == this.openedAt &&
          other.finishedAt == this.finishedAt);
}

class BagsCompanion extends UpdateCompanion<Bag> {
  final Value<String> id;
  final Value<String?> ownerId;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<DateTime?> deletedAt;
  final Value<String> beanId;
  final Value<String?> parentBagId;
  final Value<DateTime> roastDate;
  final Value<int> initialWeightG;
  final Value<BagStatus> status;
  final Value<DateTime?> openedAt;
  final Value<DateTime?> finishedAt;
  final Value<int> rowid;
  const BagsCompanion({
    this.id = const Value.absent(),
    this.ownerId = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.beanId = const Value.absent(),
    this.parentBagId = const Value.absent(),
    this.roastDate = const Value.absent(),
    this.initialWeightG = const Value.absent(),
    this.status = const Value.absent(),
    this.openedAt = const Value.absent(),
    this.finishedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  BagsCompanion.insert({
    this.id = const Value.absent(),
    this.ownerId = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    required String beanId,
    this.parentBagId = const Value.absent(),
    required DateTime roastDate,
    required int initialWeightG,
    this.status = const Value.absent(),
    this.openedAt = const Value.absent(),
    this.finishedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : beanId = Value(beanId),
       roastDate = Value(roastDate),
       initialWeightG = Value(initialWeightG);
  static Insertable<Bag> custom({
    Expression<String>? id,
    Expression<String>? ownerId,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<DateTime>? deletedAt,
    Expression<String>? beanId,
    Expression<String>? parentBagId,
    Expression<DateTime>? roastDate,
    Expression<int>? initialWeightG,
    Expression<String>? status,
    Expression<DateTime>? openedAt,
    Expression<DateTime>? finishedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (ownerId != null) 'owner_id': ownerId,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (beanId != null) 'bean_id': beanId,
      if (parentBagId != null) 'parent_bag_id': parentBagId,
      if (roastDate != null) 'roast_date': roastDate,
      if (initialWeightG != null) 'initial_weight_g': initialWeightG,
      if (status != null) 'status': status,
      if (openedAt != null) 'opened_at': openedAt,
      if (finishedAt != null) 'finished_at': finishedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  BagsCompanion copyWith({
    Value<String>? id,
    Value<String?>? ownerId,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<DateTime?>? deletedAt,
    Value<String>? beanId,
    Value<String?>? parentBagId,
    Value<DateTime>? roastDate,
    Value<int>? initialWeightG,
    Value<BagStatus>? status,
    Value<DateTime?>? openedAt,
    Value<DateTime?>? finishedAt,
    Value<int>? rowid,
  }) {
    return BagsCompanion(
      id: id ?? this.id,
      ownerId: ownerId ?? this.ownerId,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      beanId: beanId ?? this.beanId,
      parentBagId: parentBagId ?? this.parentBagId,
      roastDate: roastDate ?? this.roastDate,
      initialWeightG: initialWeightG ?? this.initialWeightG,
      status: status ?? this.status,
      openedAt: openedAt ?? this.openedAt,
      finishedAt: finishedAt ?? this.finishedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (ownerId.present) {
      map['owner_id'] = Variable<String>(ownerId.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<DateTime>(deletedAt.value);
    }
    if (beanId.present) {
      map['bean_id'] = Variable<String>(beanId.value);
    }
    if (parentBagId.present) {
      map['parent_bag_id'] = Variable<String>(parentBagId.value);
    }
    if (roastDate.present) {
      map['roast_date'] = Variable<DateTime>(roastDate.value);
    }
    if (initialWeightG.present) {
      map['initial_weight_g'] = Variable<int>(initialWeightG.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(
        $BagsTable.$converterstatus.toSql(status.value),
      );
    }
    if (openedAt.present) {
      map['opened_at'] = Variable<DateTime>(openedAt.value);
    }
    if (finishedAt.present) {
      map['finished_at'] = Variable<DateTime>(finishedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('BagsCompanion(')
          ..write('id: $id, ')
          ..write('ownerId: $ownerId, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('beanId: $beanId, ')
          ..write('parentBagId: $parentBagId, ')
          ..write('roastDate: $roastDate, ')
          ..write('initialWeightG: $initialWeightG, ')
          ..write('status: $status, ')
          ..write('openedAt: $openedAt, ')
          ..write('finishedAt: $finishedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $FreezePeriodsTable extends FreezePeriods
    with TableInfo<$FreezePeriodsTable, FreezePeriod> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $FreezePeriodsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    clientDefault: newId,
  );
  static const VerificationMeta _ownerIdMeta = const VerificationMeta(
    'ownerId',
  );
  @override
  late final GeneratedColumn<String> ownerId = GeneratedColumn<String>(
    'owner_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    clientDefault: DateTime.now,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    clientDefault: DateTime.now,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<DateTime> deletedAt = GeneratedColumn<DateTime>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _bagIdMeta = const VerificationMeta('bagId');
  @override
  late final GeneratedColumn<String> bagId = GeneratedColumn<String>(
    'bag_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES bags (id)',
    ),
  );
  static const VerificationMeta _frozenAtMeta = const VerificationMeta(
    'frozenAt',
  );
  @override
  late final GeneratedColumn<DateTime> frozenAt = GeneratedColumn<DateTime>(
    'frozen_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _thawedAtMeta = const VerificationMeta(
    'thawedAt',
  );
  @override
  late final GeneratedColumn<DateTime> thawedAt = GeneratedColumn<DateTime>(
    'thawed_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    ownerId,
    createdAt,
    updatedAt,
    deletedAt,
    bagId,
    frozenAt,
    thawedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'freeze_periods';
  @override
  VerificationContext validateIntegrity(
    Insertable<FreezePeriod> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('owner_id')) {
      context.handle(
        _ownerIdMeta,
        ownerId.isAcceptableOrUnknown(data['owner_id']!, _ownerIdMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    if (data.containsKey('bag_id')) {
      context.handle(
        _bagIdMeta,
        bagId.isAcceptableOrUnknown(data['bag_id']!, _bagIdMeta),
      );
    } else if (isInserting) {
      context.missing(_bagIdMeta);
    }
    if (data.containsKey('frozen_at')) {
      context.handle(
        _frozenAtMeta,
        frozenAt.isAcceptableOrUnknown(data['frozen_at']!, _frozenAtMeta),
      );
    } else if (isInserting) {
      context.missing(_frozenAtMeta);
    }
    if (data.containsKey('thawed_at')) {
      context.handle(
        _thawedAtMeta,
        thawedAt.isAcceptableOrUnknown(data['thawed_at']!, _thawedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  FreezePeriod map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return FreezePeriod(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      ownerId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}owner_id'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}deleted_at'],
      ),
      bagId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}bag_id'],
      )!,
      frozenAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}frozen_at'],
      )!,
      thawedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}thawed_at'],
      ),
    );
  }

  @override
  $FreezePeriodsTable createAlias(String alias) {
    return $FreezePeriodsTable(attachedDatabase, alias);
  }
}

class FreezePeriod extends DataClass implements Insertable<FreezePeriod> {
  final String id;

  /// Null until accounts exist (phase D).
  final String? ownerId;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? deletedAt;
  final String bagId;
  final DateTime frozenAt;
  final DateTime? thawedAt;
  const FreezePeriod({
    required this.id,
    this.ownerId,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
    required this.bagId,
    required this.frozenAt,
    this.thawedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    if (!nullToAbsent || ownerId != null) {
      map['owner_id'] = Variable<String>(ownerId);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<DateTime>(deletedAt);
    }
    map['bag_id'] = Variable<String>(bagId);
    map['frozen_at'] = Variable<DateTime>(frozenAt);
    if (!nullToAbsent || thawedAt != null) {
      map['thawed_at'] = Variable<DateTime>(thawedAt);
    }
    return map;
  }

  FreezePeriodsCompanion toCompanion(bool nullToAbsent) {
    return FreezePeriodsCompanion(
      id: Value(id),
      ownerId: ownerId == null && nullToAbsent
          ? const Value.absent()
          : Value(ownerId),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
      bagId: Value(bagId),
      frozenAt: Value(frozenAt),
      thawedAt: thawedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(thawedAt),
    );
  }

  factory FreezePeriod.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return FreezePeriod(
      id: serializer.fromJson<String>(json['id']),
      ownerId: serializer.fromJson<String?>(json['ownerId']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
      bagId: serializer.fromJson<String>(json['bagId']),
      frozenAt: serializer.fromJson<DateTime>(json['frozenAt']),
      thawedAt: serializer.fromJson<DateTime?>(json['thawedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'ownerId': serializer.toJson<String?>(ownerId),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
      'bagId': serializer.toJson<String>(bagId),
      'frozenAt': serializer.toJson<DateTime>(frozenAt),
      'thawedAt': serializer.toJson<DateTime?>(thawedAt),
    };
  }

  FreezePeriod copyWith({
    String? id,
    Value<String?> ownerId = const Value.absent(),
    DateTime? createdAt,
    DateTime? updatedAt,
    Value<DateTime?> deletedAt = const Value.absent(),
    String? bagId,
    DateTime? frozenAt,
    Value<DateTime?> thawedAt = const Value.absent(),
  }) => FreezePeriod(
    id: id ?? this.id,
    ownerId: ownerId.present ? ownerId.value : this.ownerId,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
    bagId: bagId ?? this.bagId,
    frozenAt: frozenAt ?? this.frozenAt,
    thawedAt: thawedAt.present ? thawedAt.value : this.thawedAt,
  );
  FreezePeriod copyWithCompanion(FreezePeriodsCompanion data) {
    return FreezePeriod(
      id: data.id.present ? data.id.value : this.id,
      ownerId: data.ownerId.present ? data.ownerId.value : this.ownerId,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
      bagId: data.bagId.present ? data.bagId.value : this.bagId,
      frozenAt: data.frozenAt.present ? data.frozenAt.value : this.frozenAt,
      thawedAt: data.thawedAt.present ? data.thawedAt.value : this.thawedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('FreezePeriod(')
          ..write('id: $id, ')
          ..write('ownerId: $ownerId, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('bagId: $bagId, ')
          ..write('frozenAt: $frozenAt, ')
          ..write('thawedAt: $thawedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    ownerId,
    createdAt,
    updatedAt,
    deletedAt,
    bagId,
    frozenAt,
    thawedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is FreezePeriod &&
          other.id == this.id &&
          other.ownerId == this.ownerId &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt &&
          other.bagId == this.bagId &&
          other.frozenAt == this.frozenAt &&
          other.thawedAt == this.thawedAt);
}

class FreezePeriodsCompanion extends UpdateCompanion<FreezePeriod> {
  final Value<String> id;
  final Value<String?> ownerId;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<DateTime?> deletedAt;
  final Value<String> bagId;
  final Value<DateTime> frozenAt;
  final Value<DateTime?> thawedAt;
  final Value<int> rowid;
  const FreezePeriodsCompanion({
    this.id = const Value.absent(),
    this.ownerId = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.bagId = const Value.absent(),
    this.frozenAt = const Value.absent(),
    this.thawedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  FreezePeriodsCompanion.insert({
    this.id = const Value.absent(),
    this.ownerId = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    required String bagId,
    required DateTime frozenAt,
    this.thawedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : bagId = Value(bagId),
       frozenAt = Value(frozenAt);
  static Insertable<FreezePeriod> custom({
    Expression<String>? id,
    Expression<String>? ownerId,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<DateTime>? deletedAt,
    Expression<String>? bagId,
    Expression<DateTime>? frozenAt,
    Expression<DateTime>? thawedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (ownerId != null) 'owner_id': ownerId,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (bagId != null) 'bag_id': bagId,
      if (frozenAt != null) 'frozen_at': frozenAt,
      if (thawedAt != null) 'thawed_at': thawedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  FreezePeriodsCompanion copyWith({
    Value<String>? id,
    Value<String?>? ownerId,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<DateTime?>? deletedAt,
    Value<String>? bagId,
    Value<DateTime>? frozenAt,
    Value<DateTime?>? thawedAt,
    Value<int>? rowid,
  }) {
    return FreezePeriodsCompanion(
      id: id ?? this.id,
      ownerId: ownerId ?? this.ownerId,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      bagId: bagId ?? this.bagId,
      frozenAt: frozenAt ?? this.frozenAt,
      thawedAt: thawedAt ?? this.thawedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (ownerId.present) {
      map['owner_id'] = Variable<String>(ownerId.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<DateTime>(deletedAt.value);
    }
    if (bagId.present) {
      map['bag_id'] = Variable<String>(bagId.value);
    }
    if (frozenAt.present) {
      map['frozen_at'] = Variable<DateTime>(frozenAt.value);
    }
    if (thawedAt.present) {
      map['thawed_at'] = Variable<DateTime>(thawedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('FreezePeriodsCompanion(')
          ..write('id: $id, ')
          ..write('ownerId: $ownerId, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('bagId: $bagId, ')
          ..write('frozenAt: $frozenAt, ')
          ..write('thawedAt: $thawedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $VenuesTable extends Venues with TableInfo<$VenuesTable, Venue> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $VenuesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    clientDefault: newId,
  );
  static const VerificationMeta _ownerIdMeta = const VerificationMeta(
    'ownerId',
  );
  @override
  late final GeneratedColumn<String> ownerId = GeneratedColumn<String>(
    'owner_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    clientDefault: DateTime.now,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    clientDefault: DateTime.now,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<DateTime> deletedAt = GeneratedColumn<DateTime>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(minTextLength: 1),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _cityMeta = const VerificationMeta('city');
  @override
  late final GeneratedColumn<String> city = GeneratedColumn<String>(
    'city',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    ownerId,
    createdAt,
    updatedAt,
    deletedAt,
    name,
    city,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'venues';
  @override
  VerificationContext validateIntegrity(
    Insertable<Venue> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('owner_id')) {
      context.handle(
        _ownerIdMeta,
        ownerId.isAcceptableOrUnknown(data['owner_id']!, _ownerIdMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('city')) {
      context.handle(
        _cityMeta,
        city.isAcceptableOrUnknown(data['city']!, _cityMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Venue map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Venue(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      ownerId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}owner_id'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}deleted_at'],
      ),
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      city: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}city'],
      ),
    );
  }

  @override
  $VenuesTable createAlias(String alias) {
    return $VenuesTable(attachedDatabase, alias);
  }
}

class Venue extends DataClass implements Insertable<Venue> {
  final String id;

  /// Null until accounts exist (phase D).
  final String? ownerId;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? deletedAt;
  final String name;
  final String? city;
  const Venue({
    required this.id,
    this.ownerId,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
    required this.name,
    this.city,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    if (!nullToAbsent || ownerId != null) {
      map['owner_id'] = Variable<String>(ownerId);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<DateTime>(deletedAt);
    }
    map['name'] = Variable<String>(name);
    if (!nullToAbsent || city != null) {
      map['city'] = Variable<String>(city);
    }
    return map;
  }

  VenuesCompanion toCompanion(bool nullToAbsent) {
    return VenuesCompanion(
      id: Value(id),
      ownerId: ownerId == null && nullToAbsent
          ? const Value.absent()
          : Value(ownerId),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
      name: Value(name),
      city: city == null && nullToAbsent ? const Value.absent() : Value(city),
    );
  }

  factory Venue.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Venue(
      id: serializer.fromJson<String>(json['id']),
      ownerId: serializer.fromJson<String?>(json['ownerId']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
      name: serializer.fromJson<String>(json['name']),
      city: serializer.fromJson<String?>(json['city']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'ownerId': serializer.toJson<String?>(ownerId),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
      'name': serializer.toJson<String>(name),
      'city': serializer.toJson<String?>(city),
    };
  }

  Venue copyWith({
    String? id,
    Value<String?> ownerId = const Value.absent(),
    DateTime? createdAt,
    DateTime? updatedAt,
    Value<DateTime?> deletedAt = const Value.absent(),
    String? name,
    Value<String?> city = const Value.absent(),
  }) => Venue(
    id: id ?? this.id,
    ownerId: ownerId.present ? ownerId.value : this.ownerId,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
    name: name ?? this.name,
    city: city.present ? city.value : this.city,
  );
  Venue copyWithCompanion(VenuesCompanion data) {
    return Venue(
      id: data.id.present ? data.id.value : this.id,
      ownerId: data.ownerId.present ? data.ownerId.value : this.ownerId,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
      name: data.name.present ? data.name.value : this.name,
      city: data.city.present ? data.city.value : this.city,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Venue(')
          ..write('id: $id, ')
          ..write('ownerId: $ownerId, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('name: $name, ')
          ..write('city: $city')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, ownerId, createdAt, updatedAt, deletedAt, name, city);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Venue &&
          other.id == this.id &&
          other.ownerId == this.ownerId &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt &&
          other.name == this.name &&
          other.city == this.city);
}

class VenuesCompanion extends UpdateCompanion<Venue> {
  final Value<String> id;
  final Value<String?> ownerId;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<DateTime?> deletedAt;
  final Value<String> name;
  final Value<String?> city;
  final Value<int> rowid;
  const VenuesCompanion({
    this.id = const Value.absent(),
    this.ownerId = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.name = const Value.absent(),
    this.city = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  VenuesCompanion.insert({
    this.id = const Value.absent(),
    this.ownerId = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    required String name,
    this.city = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : name = Value(name);
  static Insertable<Venue> custom({
    Expression<String>? id,
    Expression<String>? ownerId,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<DateTime>? deletedAt,
    Expression<String>? name,
    Expression<String>? city,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (ownerId != null) 'owner_id': ownerId,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (name != null) 'name': name,
      if (city != null) 'city': city,
      if (rowid != null) 'rowid': rowid,
    });
  }

  VenuesCompanion copyWith({
    Value<String>? id,
    Value<String?>? ownerId,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<DateTime?>? deletedAt,
    Value<String>? name,
    Value<String?>? city,
    Value<int>? rowid,
  }) {
    return VenuesCompanion(
      id: id ?? this.id,
      ownerId: ownerId ?? this.ownerId,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      name: name ?? this.name,
      city: city ?? this.city,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (ownerId.present) {
      map['owner_id'] = Variable<String>(ownerId.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<DateTime>(deletedAt.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (city.present) {
      map['city'] = Variable<String>(city.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('VenuesCompanion(')
          ..write('id: $id, ')
          ..write('ownerId: $ownerId, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('name: $name, ')
          ..write('city: $city, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $MethodDefinitionsTable extends MethodDefinitions
    with TableInfo<$MethodDefinitionsTable, MethodDefinition> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MethodDefinitionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    clientDefault: newId,
  );
  static const VerificationMeta _ownerIdMeta = const VerificationMeta(
    'ownerId',
  );
  @override
  late final GeneratedColumn<String> ownerId = GeneratedColumn<String>(
    'owner_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    clientDefault: DateTime.now,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    clientDefault: DateTime.now,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<DateTime> deletedAt = GeneratedColumn<DateTime>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _codeMeta = const VerificationMeta('code');
  @override
  late final GeneratedColumn<String> code = GeneratedColumn<String>(
    'code',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  @override
  late final GeneratedColumnWithTypeConverter<MethodKind, String> kind =
      GeneratedColumn<String>(
        'kind',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<MethodKind>($MethodDefinitionsTable.$converterkind);
  static const VerificationMeta _customNameMeta = const VerificationMeta(
    'customName',
  );
  @override
  late final GeneratedColumn<String> customName = GeneratedColumn<String>(
    'custom_name',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _variablesJsonMeta = const VerificationMeta(
    'variablesJson',
  );
  @override
  late final GeneratedColumn<String> variablesJson = GeneratedColumn<String>(
    'variables_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _builtInMeta = const VerificationMeta(
    'builtIn',
  );
  @override
  late final GeneratedColumn<bool> builtIn = GeneratedColumn<bool>(
    'built_in',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("built_in" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _versionMeta = const VerificationMeta(
    'version',
  );
  @override
  late final GeneratedColumn<int> version = GeneratedColumn<int>(
    'version',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    ownerId,
    createdAt,
    updatedAt,
    deletedAt,
    code,
    kind,
    customName,
    variablesJson,
    builtIn,
    version,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'method_definitions';
  @override
  VerificationContext validateIntegrity(
    Insertable<MethodDefinition> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('owner_id')) {
      context.handle(
        _ownerIdMeta,
        ownerId.isAcceptableOrUnknown(data['owner_id']!, _ownerIdMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    if (data.containsKey('code')) {
      context.handle(
        _codeMeta,
        code.isAcceptableOrUnknown(data['code']!, _codeMeta),
      );
    }
    if (data.containsKey('custom_name')) {
      context.handle(
        _customNameMeta,
        customName.isAcceptableOrUnknown(data['custom_name']!, _customNameMeta),
      );
    }
    if (data.containsKey('variables_json')) {
      context.handle(
        _variablesJsonMeta,
        variablesJson.isAcceptableOrUnknown(
          data['variables_json']!,
          _variablesJsonMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_variablesJsonMeta);
    }
    if (data.containsKey('built_in')) {
      context.handle(
        _builtInMeta,
        builtIn.isAcceptableOrUnknown(data['built_in']!, _builtInMeta),
      );
    }
    if (data.containsKey('version')) {
      context.handle(
        _versionMeta,
        version.isAcceptableOrUnknown(data['version']!, _versionMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  MethodDefinition map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return MethodDefinition(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      ownerId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}owner_id'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}deleted_at'],
      ),
      code: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}code'],
      ),
      kind: $MethodDefinitionsTable.$converterkind.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}kind'],
        )!,
      ),
      customName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}custom_name'],
      ),
      variablesJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}variables_json'],
      )!,
      builtIn: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}built_in'],
      )!,
      version: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}version'],
      )!,
    );
  }

  @override
  $MethodDefinitionsTable createAlias(String alias) {
    return $MethodDefinitionsTable(attachedDatabase, alias);
  }

  static TypeConverter<MethodKind, String> $converterkind = const CodeConverter(
    MethodKind.values,
  );
}

class MethodDefinition extends DataClass
    implements Insertable<MethodDefinition> {
  final String id;

  /// Null until accounts exist (phase D).
  final String? ownerId;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? deletedAt;

  /// Seed code (`v60`, `switch`...) for built-ins, null for custom methods.
  final String? code;
  final MethodKind kind;
  final String? customName;

  /// `List<VariableDef>` as JSON, same format as `methods.json`.
  final String variablesJson;
  final bool builtIn;

  /// Seed version the built-in was last upserted from.
  final int version;
  const MethodDefinition({
    required this.id,
    this.ownerId,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
    this.code,
    required this.kind,
    this.customName,
    required this.variablesJson,
    required this.builtIn,
    required this.version,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    if (!nullToAbsent || ownerId != null) {
      map['owner_id'] = Variable<String>(ownerId);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<DateTime>(deletedAt);
    }
    if (!nullToAbsent || code != null) {
      map['code'] = Variable<String>(code);
    }
    {
      map['kind'] = Variable<String>(
        $MethodDefinitionsTable.$converterkind.toSql(kind),
      );
    }
    if (!nullToAbsent || customName != null) {
      map['custom_name'] = Variable<String>(customName);
    }
    map['variables_json'] = Variable<String>(variablesJson);
    map['built_in'] = Variable<bool>(builtIn);
    map['version'] = Variable<int>(version);
    return map;
  }

  MethodDefinitionsCompanion toCompanion(bool nullToAbsent) {
    return MethodDefinitionsCompanion(
      id: Value(id),
      ownerId: ownerId == null && nullToAbsent
          ? const Value.absent()
          : Value(ownerId),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
      code: code == null && nullToAbsent ? const Value.absent() : Value(code),
      kind: Value(kind),
      customName: customName == null && nullToAbsent
          ? const Value.absent()
          : Value(customName),
      variablesJson: Value(variablesJson),
      builtIn: Value(builtIn),
      version: Value(version),
    );
  }

  factory MethodDefinition.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return MethodDefinition(
      id: serializer.fromJson<String>(json['id']),
      ownerId: serializer.fromJson<String?>(json['ownerId']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
      code: serializer.fromJson<String?>(json['code']),
      kind: serializer.fromJson<MethodKind>(json['kind']),
      customName: serializer.fromJson<String?>(json['customName']),
      variablesJson: serializer.fromJson<String>(json['variablesJson']),
      builtIn: serializer.fromJson<bool>(json['builtIn']),
      version: serializer.fromJson<int>(json['version']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'ownerId': serializer.toJson<String?>(ownerId),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
      'code': serializer.toJson<String?>(code),
      'kind': serializer.toJson<MethodKind>(kind),
      'customName': serializer.toJson<String?>(customName),
      'variablesJson': serializer.toJson<String>(variablesJson),
      'builtIn': serializer.toJson<bool>(builtIn),
      'version': serializer.toJson<int>(version),
    };
  }

  MethodDefinition copyWith({
    String? id,
    Value<String?> ownerId = const Value.absent(),
    DateTime? createdAt,
    DateTime? updatedAt,
    Value<DateTime?> deletedAt = const Value.absent(),
    Value<String?> code = const Value.absent(),
    MethodKind? kind,
    Value<String?> customName = const Value.absent(),
    String? variablesJson,
    bool? builtIn,
    int? version,
  }) => MethodDefinition(
    id: id ?? this.id,
    ownerId: ownerId.present ? ownerId.value : this.ownerId,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
    code: code.present ? code.value : this.code,
    kind: kind ?? this.kind,
    customName: customName.present ? customName.value : this.customName,
    variablesJson: variablesJson ?? this.variablesJson,
    builtIn: builtIn ?? this.builtIn,
    version: version ?? this.version,
  );
  MethodDefinition copyWithCompanion(MethodDefinitionsCompanion data) {
    return MethodDefinition(
      id: data.id.present ? data.id.value : this.id,
      ownerId: data.ownerId.present ? data.ownerId.value : this.ownerId,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
      code: data.code.present ? data.code.value : this.code,
      kind: data.kind.present ? data.kind.value : this.kind,
      customName: data.customName.present
          ? data.customName.value
          : this.customName,
      variablesJson: data.variablesJson.present
          ? data.variablesJson.value
          : this.variablesJson,
      builtIn: data.builtIn.present ? data.builtIn.value : this.builtIn,
      version: data.version.present ? data.version.value : this.version,
    );
  }

  @override
  String toString() {
    return (StringBuffer('MethodDefinition(')
          ..write('id: $id, ')
          ..write('ownerId: $ownerId, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('code: $code, ')
          ..write('kind: $kind, ')
          ..write('customName: $customName, ')
          ..write('variablesJson: $variablesJson, ')
          ..write('builtIn: $builtIn, ')
          ..write('version: $version')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    ownerId,
    createdAt,
    updatedAt,
    deletedAt,
    code,
    kind,
    customName,
    variablesJson,
    builtIn,
    version,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is MethodDefinition &&
          other.id == this.id &&
          other.ownerId == this.ownerId &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt &&
          other.code == this.code &&
          other.kind == this.kind &&
          other.customName == this.customName &&
          other.variablesJson == this.variablesJson &&
          other.builtIn == this.builtIn &&
          other.version == this.version);
}

class MethodDefinitionsCompanion extends UpdateCompanion<MethodDefinition> {
  final Value<String> id;
  final Value<String?> ownerId;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<DateTime?> deletedAt;
  final Value<String?> code;
  final Value<MethodKind> kind;
  final Value<String?> customName;
  final Value<String> variablesJson;
  final Value<bool> builtIn;
  final Value<int> version;
  final Value<int> rowid;
  const MethodDefinitionsCompanion({
    this.id = const Value.absent(),
    this.ownerId = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.code = const Value.absent(),
    this.kind = const Value.absent(),
    this.customName = const Value.absent(),
    this.variablesJson = const Value.absent(),
    this.builtIn = const Value.absent(),
    this.version = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  MethodDefinitionsCompanion.insert({
    this.id = const Value.absent(),
    this.ownerId = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.code = const Value.absent(),
    required MethodKind kind,
    this.customName = const Value.absent(),
    required String variablesJson,
    this.builtIn = const Value.absent(),
    this.version = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : kind = Value(kind),
       variablesJson = Value(variablesJson);
  static Insertable<MethodDefinition> custom({
    Expression<String>? id,
    Expression<String>? ownerId,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<DateTime>? deletedAt,
    Expression<String>? code,
    Expression<String>? kind,
    Expression<String>? customName,
    Expression<String>? variablesJson,
    Expression<bool>? builtIn,
    Expression<int>? version,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (ownerId != null) 'owner_id': ownerId,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (code != null) 'code': code,
      if (kind != null) 'kind': kind,
      if (customName != null) 'custom_name': customName,
      if (variablesJson != null) 'variables_json': variablesJson,
      if (builtIn != null) 'built_in': builtIn,
      if (version != null) 'version': version,
      if (rowid != null) 'rowid': rowid,
    });
  }

  MethodDefinitionsCompanion copyWith({
    Value<String>? id,
    Value<String?>? ownerId,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<DateTime?>? deletedAt,
    Value<String?>? code,
    Value<MethodKind>? kind,
    Value<String?>? customName,
    Value<String>? variablesJson,
    Value<bool>? builtIn,
    Value<int>? version,
    Value<int>? rowid,
  }) {
    return MethodDefinitionsCompanion(
      id: id ?? this.id,
      ownerId: ownerId ?? this.ownerId,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      code: code ?? this.code,
      kind: kind ?? this.kind,
      customName: customName ?? this.customName,
      variablesJson: variablesJson ?? this.variablesJson,
      builtIn: builtIn ?? this.builtIn,
      version: version ?? this.version,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (ownerId.present) {
      map['owner_id'] = Variable<String>(ownerId.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<DateTime>(deletedAt.value);
    }
    if (code.present) {
      map['code'] = Variable<String>(code.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(
        $MethodDefinitionsTable.$converterkind.toSql(kind.value),
      );
    }
    if (customName.present) {
      map['custom_name'] = Variable<String>(customName.value);
    }
    if (variablesJson.present) {
      map['variables_json'] = Variable<String>(variablesJson.value);
    }
    if (builtIn.present) {
      map['built_in'] = Variable<bool>(builtIn.value);
    }
    if (version.present) {
      map['version'] = Variable<int>(version.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MethodDefinitionsCompanion(')
          ..write('id: $id, ')
          ..write('ownerId: $ownerId, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('code: $code, ')
          ..write('kind: $kind, ')
          ..write('customName: $customName, ')
          ..write('variablesJson: $variablesJson, ')
          ..write('builtIn: $builtIn, ')
          ..write('version: $version, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $GearTable extends Gear with TableInfo<$GearTable, GearItem> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $GearTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    clientDefault: newId,
  );
  static const VerificationMeta _ownerIdMeta = const VerificationMeta(
    'ownerId',
  );
  @override
  late final GeneratedColumn<String> ownerId = GeneratedColumn<String>(
    'owner_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    clientDefault: DateTime.now,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    clientDefault: DateTime.now,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<DateTime> deletedAt = GeneratedColumn<DateTime>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<GearType, String> type =
      GeneratedColumn<String>(
        'type',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<GearType>($GearTable.$convertertype);
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(minTextLength: 1),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _presetCodeMeta = const VerificationMeta(
    'presetCode',
  );
  @override
  late final GeneratedColumn<String> presetCode = GeneratedColumn<String>(
    'preset_code',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _capabilitiesJsonMeta = const VerificationMeta(
    'capabilitiesJson',
  );
  @override
  late final GeneratedColumn<String> capabilitiesJson = GeneratedColumn<String>(
    'capabilities_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('{}'),
  );
  static const VerificationMeta _clicksPerRotationMeta = const VerificationMeta(
    'clicksPerRotation',
  );
  @override
  late final GeneratedColumn<int> clicksPerRotation = GeneratedColumn<int>(
    'clicks_per_rotation',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _maxSettingMeta = const VerificationMeta(
    'maxSetting',
  );
  @override
  late final GeneratedColumn<int> maxSetting = GeneratedColumn<int>(
    'max_setting',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    ownerId,
    createdAt,
    updatedAt,
    deletedAt,
    type,
    name,
    presetCode,
    capabilitiesJson,
    clicksPerRotation,
    maxSetting,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'gear';
  @override
  VerificationContext validateIntegrity(
    Insertable<GearItem> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('owner_id')) {
      context.handle(
        _ownerIdMeta,
        ownerId.isAcceptableOrUnknown(data['owner_id']!, _ownerIdMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('preset_code')) {
      context.handle(
        _presetCodeMeta,
        presetCode.isAcceptableOrUnknown(data['preset_code']!, _presetCodeMeta),
      );
    }
    if (data.containsKey('capabilities_json')) {
      context.handle(
        _capabilitiesJsonMeta,
        capabilitiesJson.isAcceptableOrUnknown(
          data['capabilities_json']!,
          _capabilitiesJsonMeta,
        ),
      );
    }
    if (data.containsKey('clicks_per_rotation')) {
      context.handle(
        _clicksPerRotationMeta,
        clicksPerRotation.isAcceptableOrUnknown(
          data['clicks_per_rotation']!,
          _clicksPerRotationMeta,
        ),
      );
    }
    if (data.containsKey('max_setting')) {
      context.handle(
        _maxSettingMeta,
        maxSetting.isAcceptableOrUnknown(data['max_setting']!, _maxSettingMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  GearItem map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return GearItem(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      ownerId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}owner_id'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}deleted_at'],
      ),
      type: $GearTable.$convertertype.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}type'],
        )!,
      ),
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      presetCode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}preset_code'],
      ),
      capabilitiesJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}capabilities_json'],
      )!,
      clicksPerRotation: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}clicks_per_rotation'],
      ),
      maxSetting: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}max_setting'],
      ),
    );
  }

  @override
  $GearTable createAlias(String alias) {
    return $GearTable(attachedDatabase, alias);
  }

  static TypeConverter<GearType, String> $convertertype = const CodeConverter(
    GearType.values,
  );
}

class GearItem extends DataClass implements Insertable<GearItem> {
  final String id;

  /// Null until accounts exist (phase D).
  final String? ownerId;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? deletedAt;
  final GearType type;
  final String name;

  /// Preset code from `gear.json` when added from a preset.
  final String? presetCode;

  /// `tempControl: none|levels|precise`, `levels`, `builtInGrinder`...
  final String capabilitiesJson;

  /// Grinder only.
  final int? clicksPerRotation;
  final int? maxSetting;
  const GearItem({
    required this.id,
    this.ownerId,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
    required this.type,
    required this.name,
    this.presetCode,
    required this.capabilitiesJson,
    this.clicksPerRotation,
    this.maxSetting,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    if (!nullToAbsent || ownerId != null) {
      map['owner_id'] = Variable<String>(ownerId);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<DateTime>(deletedAt);
    }
    {
      map['type'] = Variable<String>($GearTable.$convertertype.toSql(type));
    }
    map['name'] = Variable<String>(name);
    if (!nullToAbsent || presetCode != null) {
      map['preset_code'] = Variable<String>(presetCode);
    }
    map['capabilities_json'] = Variable<String>(capabilitiesJson);
    if (!nullToAbsent || clicksPerRotation != null) {
      map['clicks_per_rotation'] = Variable<int>(clicksPerRotation);
    }
    if (!nullToAbsent || maxSetting != null) {
      map['max_setting'] = Variable<int>(maxSetting);
    }
    return map;
  }

  GearCompanion toCompanion(bool nullToAbsent) {
    return GearCompanion(
      id: Value(id),
      ownerId: ownerId == null && nullToAbsent
          ? const Value.absent()
          : Value(ownerId),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
      type: Value(type),
      name: Value(name),
      presetCode: presetCode == null && nullToAbsent
          ? const Value.absent()
          : Value(presetCode),
      capabilitiesJson: Value(capabilitiesJson),
      clicksPerRotation: clicksPerRotation == null && nullToAbsent
          ? const Value.absent()
          : Value(clicksPerRotation),
      maxSetting: maxSetting == null && nullToAbsent
          ? const Value.absent()
          : Value(maxSetting),
    );
  }

  factory GearItem.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return GearItem(
      id: serializer.fromJson<String>(json['id']),
      ownerId: serializer.fromJson<String?>(json['ownerId']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
      type: serializer.fromJson<GearType>(json['type']),
      name: serializer.fromJson<String>(json['name']),
      presetCode: serializer.fromJson<String?>(json['presetCode']),
      capabilitiesJson: serializer.fromJson<String>(json['capabilitiesJson']),
      clicksPerRotation: serializer.fromJson<int?>(json['clicksPerRotation']),
      maxSetting: serializer.fromJson<int?>(json['maxSetting']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'ownerId': serializer.toJson<String?>(ownerId),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
      'type': serializer.toJson<GearType>(type),
      'name': serializer.toJson<String>(name),
      'presetCode': serializer.toJson<String?>(presetCode),
      'capabilitiesJson': serializer.toJson<String>(capabilitiesJson),
      'clicksPerRotation': serializer.toJson<int?>(clicksPerRotation),
      'maxSetting': serializer.toJson<int?>(maxSetting),
    };
  }

  GearItem copyWith({
    String? id,
    Value<String?> ownerId = const Value.absent(),
    DateTime? createdAt,
    DateTime? updatedAt,
    Value<DateTime?> deletedAt = const Value.absent(),
    GearType? type,
    String? name,
    Value<String?> presetCode = const Value.absent(),
    String? capabilitiesJson,
    Value<int?> clicksPerRotation = const Value.absent(),
    Value<int?> maxSetting = const Value.absent(),
  }) => GearItem(
    id: id ?? this.id,
    ownerId: ownerId.present ? ownerId.value : this.ownerId,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
    type: type ?? this.type,
    name: name ?? this.name,
    presetCode: presetCode.present ? presetCode.value : this.presetCode,
    capabilitiesJson: capabilitiesJson ?? this.capabilitiesJson,
    clicksPerRotation: clicksPerRotation.present
        ? clicksPerRotation.value
        : this.clicksPerRotation,
    maxSetting: maxSetting.present ? maxSetting.value : this.maxSetting,
  );
  GearItem copyWithCompanion(GearCompanion data) {
    return GearItem(
      id: data.id.present ? data.id.value : this.id,
      ownerId: data.ownerId.present ? data.ownerId.value : this.ownerId,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
      type: data.type.present ? data.type.value : this.type,
      name: data.name.present ? data.name.value : this.name,
      presetCode: data.presetCode.present
          ? data.presetCode.value
          : this.presetCode,
      capabilitiesJson: data.capabilitiesJson.present
          ? data.capabilitiesJson.value
          : this.capabilitiesJson,
      clicksPerRotation: data.clicksPerRotation.present
          ? data.clicksPerRotation.value
          : this.clicksPerRotation,
      maxSetting: data.maxSetting.present
          ? data.maxSetting.value
          : this.maxSetting,
    );
  }

  @override
  String toString() {
    return (StringBuffer('GearItem(')
          ..write('id: $id, ')
          ..write('ownerId: $ownerId, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('type: $type, ')
          ..write('name: $name, ')
          ..write('presetCode: $presetCode, ')
          ..write('capabilitiesJson: $capabilitiesJson, ')
          ..write('clicksPerRotation: $clicksPerRotation, ')
          ..write('maxSetting: $maxSetting')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    ownerId,
    createdAt,
    updatedAt,
    deletedAt,
    type,
    name,
    presetCode,
    capabilitiesJson,
    clicksPerRotation,
    maxSetting,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is GearItem &&
          other.id == this.id &&
          other.ownerId == this.ownerId &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt &&
          other.type == this.type &&
          other.name == this.name &&
          other.presetCode == this.presetCode &&
          other.capabilitiesJson == this.capabilitiesJson &&
          other.clicksPerRotation == this.clicksPerRotation &&
          other.maxSetting == this.maxSetting);
}

class GearCompanion extends UpdateCompanion<GearItem> {
  final Value<String> id;
  final Value<String?> ownerId;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<DateTime?> deletedAt;
  final Value<GearType> type;
  final Value<String> name;
  final Value<String?> presetCode;
  final Value<String> capabilitiesJson;
  final Value<int?> clicksPerRotation;
  final Value<int?> maxSetting;
  final Value<int> rowid;
  const GearCompanion({
    this.id = const Value.absent(),
    this.ownerId = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.type = const Value.absent(),
    this.name = const Value.absent(),
    this.presetCode = const Value.absent(),
    this.capabilitiesJson = const Value.absent(),
    this.clicksPerRotation = const Value.absent(),
    this.maxSetting = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  GearCompanion.insert({
    this.id = const Value.absent(),
    this.ownerId = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    required GearType type,
    required String name,
    this.presetCode = const Value.absent(),
    this.capabilitiesJson = const Value.absent(),
    this.clicksPerRotation = const Value.absent(),
    this.maxSetting = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : type = Value(type),
       name = Value(name);
  static Insertable<GearItem> custom({
    Expression<String>? id,
    Expression<String>? ownerId,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<DateTime>? deletedAt,
    Expression<String>? type,
    Expression<String>? name,
    Expression<String>? presetCode,
    Expression<String>? capabilitiesJson,
    Expression<int>? clicksPerRotation,
    Expression<int>? maxSetting,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (ownerId != null) 'owner_id': ownerId,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (type != null) 'type': type,
      if (name != null) 'name': name,
      if (presetCode != null) 'preset_code': presetCode,
      if (capabilitiesJson != null) 'capabilities_json': capabilitiesJson,
      if (clicksPerRotation != null) 'clicks_per_rotation': clicksPerRotation,
      if (maxSetting != null) 'max_setting': maxSetting,
      if (rowid != null) 'rowid': rowid,
    });
  }

  GearCompanion copyWith({
    Value<String>? id,
    Value<String?>? ownerId,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<DateTime?>? deletedAt,
    Value<GearType>? type,
    Value<String>? name,
    Value<String?>? presetCode,
    Value<String>? capabilitiesJson,
    Value<int?>? clicksPerRotation,
    Value<int?>? maxSetting,
    Value<int>? rowid,
  }) {
    return GearCompanion(
      id: id ?? this.id,
      ownerId: ownerId ?? this.ownerId,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      type: type ?? this.type,
      name: name ?? this.name,
      presetCode: presetCode ?? this.presetCode,
      capabilitiesJson: capabilitiesJson ?? this.capabilitiesJson,
      clicksPerRotation: clicksPerRotation ?? this.clicksPerRotation,
      maxSetting: maxSetting ?? this.maxSetting,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (ownerId.present) {
      map['owner_id'] = Variable<String>(ownerId.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<DateTime>(deletedAt.value);
    }
    if (type.present) {
      map['type'] = Variable<String>(
        $GearTable.$convertertype.toSql(type.value),
      );
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (presetCode.present) {
      map['preset_code'] = Variable<String>(presetCode.value);
    }
    if (capabilitiesJson.present) {
      map['capabilities_json'] = Variable<String>(capabilitiesJson.value);
    }
    if (clicksPerRotation.present) {
      map['clicks_per_rotation'] = Variable<int>(clicksPerRotation.value);
    }
    if (maxSetting.present) {
      map['max_setting'] = Variable<int>(maxSetting.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('GearCompanion(')
          ..write('id: $id, ')
          ..write('ownerId: $ownerId, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('type: $type, ')
          ..write('name: $name, ')
          ..write('presetCode: $presetCode, ')
          ..write('capabilitiesJson: $capabilitiesJson, ')
          ..write('clicksPerRotation: $clicksPerRotation, ')
          ..write('maxSetting: $maxSetting, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CupsTable extends Cups with TableInfo<$CupsTable, Cup> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CupsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    clientDefault: newId,
  );
  static const VerificationMeta _ownerIdMeta = const VerificationMeta(
    'ownerId',
  );
  @override
  late final GeneratedColumn<String> ownerId = GeneratedColumn<String>(
    'owner_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    clientDefault: DateTime.now,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    clientDefault: DateTime.now,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<DateTime> deletedAt = GeneratedColumn<DateTime>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<CupKind, String> kind =
      GeneratedColumn<String>(
        'kind',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<CupKind>($CupsTable.$converterkind);
  static const VerificationMeta _bagIdMeta = const VerificationMeta('bagId');
  @override
  late final GeneratedColumn<String> bagId = GeneratedColumn<String>(
    'bag_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES bags (id)',
    ),
  );
  static const VerificationMeta _beanIdMeta = const VerificationMeta('beanId');
  @override
  late final GeneratedColumn<String> beanId = GeneratedColumn<String>(
    'bean_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES beans (id)',
    ),
  );
  static const VerificationMeta _venueIdMeta = const VerificationMeta(
    'venueId',
  );
  @override
  late final GeneratedColumn<String> venueId = GeneratedColumn<String>(
    'venue_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES venues (id)',
    ),
  );
  static const VerificationMeta _methodIdMeta = const VerificationMeta(
    'methodId',
  );
  @override
  late final GeneratedColumn<String> methodId = GeneratedColumn<String>(
    'method_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES method_definitions (id)',
    ),
  );
  static const VerificationMeta _brewedAtMeta = const VerificationMeta(
    'brewedAt',
  );
  @override
  late final GeneratedColumn<DateTime> brewedAt = GeneratedColumn<DateTime>(
    'brewed_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<StartKind?, String> startKind =
      GeneratedColumn<String>(
        'start_kind',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      ).withConverter<StartKind?>($CupsTable.$converterstartKindn);
  static const VerificationMeta _startRefIdMeta = const VerificationMeta(
    'startRefId',
  );
  @override
  late final GeneratedColumn<String> startRefId = GeneratedColumn<String>(
    'start_ref_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _doseGMeta = const VerificationMeta('doseG');
  @override
  late final GeneratedColumn<double> doseG = GeneratedColumn<double>(
    'dose_g',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _waterOrYieldGMeta = const VerificationMeta(
    'waterOrYieldG',
  );
  @override
  late final GeneratedColumn<double> waterOrYieldG = GeneratedColumn<double>(
    'water_or_yield_g',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _targetOutGMeta = const VerificationMeta(
    'targetOutG',
  );
  @override
  late final GeneratedColumn<double> targetOutG = GeneratedColumn<double>(
    'target_out_g',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _targetTimeSMeta = const VerificationMeta(
    'targetTimeS',
  );
  @override
  late final GeneratedColumn<int> targetTimeS = GeneratedColumn<int>(
    'target_time_s',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _grinderIdMeta = const VerificationMeta(
    'grinderId',
  );
  @override
  late final GeneratedColumn<String> grinderId = GeneratedColumn<String>(
    'grinder_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES gear (id)',
    ),
  );
  static const VerificationMeta _grindSettingMeta = const VerificationMeta(
    'grindSetting',
  );
  @override
  late final GeneratedColumn<int> grindSetting = GeneratedColumn<int>(
    'grind_setting',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _tempCMeta = const VerificationMeta('tempC');
  @override
  late final GeneratedColumn<double> tempC = GeneratedColumn<double>(
    'temp_c',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _tempLevelMeta = const VerificationMeta(
    'tempLevel',
  );
  @override
  late final GeneratedColumn<String> tempLevel = GeneratedColumn<String>(
    'temp_level',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _totalTimeSMeta = const VerificationMeta(
    'totalTimeS',
  );
  @override
  late final GeneratedColumn<int> totalTimeS = GeneratedColumn<int>(
    'total_time_s',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _paperIdMeta = const VerificationMeta(
    'paperId',
  );
  @override
  late final GeneratedColumn<String> paperId = GeneratedColumn<String>(
    'paper_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES gear (id)',
    ),
  );
  static const VerificationMeta _waterIdMeta = const VerificationMeta(
    'waterId',
  );
  @override
  late final GeneratedColumn<String> waterId = GeneratedColumn<String>(
    'water_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES gear (id)',
    ),
  );
  static const VerificationMeta _valuesJsonMeta = const VerificationMeta(
    'valuesJson',
  );
  @override
  late final GeneratedColumn<String> valuesJson = GeneratedColumn<String>(
    'values_json',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _drinkTypeMeta = const VerificationMeta(
    'drinkType',
  );
  @override
  late final GeneratedColumn<String> drinkType = GeneratedColumn<String>(
    'drink_type',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _milkTypeMeta = const VerificationMeta(
    'milkType',
  );
  @override
  late final GeneratedColumn<String> milkType = GeneratedColumn<String>(
    'milk_type',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _milkGMeta = const VerificationMeta('milkG');
  @override
  late final GeneratedColumn<double> milkG = GeneratedColumn<double>(
    'milk_g',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _gradeMeta = const VerificationMeta('grade');
  @override
  late final GeneratedColumn<double> grade = GeneratedColumn<double>(
    'grade',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sweetnessMeta = const VerificationMeta(
    'sweetness',
  );
  @override
  late final GeneratedColumn<double> sweetness = GeneratedColumn<double>(
    'sweetness',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _acidityMeta = const VerificationMeta(
    'acidity',
  );
  @override
  late final GeneratedColumn<double> acidity = GeneratedColumn<double>(
    'acidity',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _bitternessMeta = const VerificationMeta(
    'bitterness',
  );
  @override
  late final GeneratedColumn<double> bitterness = GeneratedColumn<double>(
    'bitterness',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _bodyMeta = const VerificationMeta('body');
  @override
  late final GeneratedColumn<double> body = GeneratedColumn<double>(
    'body',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _clarityMeta = const VerificationMeta(
    'clarity',
  );
  @override
  late final GeneratedColumn<double> clarity = GeneratedColumn<double>(
    'clarity',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _finishMeta = const VerificationMeta('finish');
  @override
  late final GeneratedColumn<double> finish = GeneratedColumn<double>(
    'finish',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _balanceMeta = const VerificationMeta(
    'balance',
  );
  @override
  late final GeneratedColumn<double> balance = GeneratedColumn<double>(
    'balance',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _astringencyMeta = const VerificationMeta(
    'astringency',
  );
  @override
  late final GeneratedColumn<double> astringency = GeneratedColumn<double>(
    'astringency',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _flagsMeta = const VerificationMeta('flags');
  @override
  late final GeneratedColumn<int> flags = GeneratedColumn<int>(
    'flags',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
    'notes',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _excludedMeta = const VerificationMeta(
    'excluded',
  );
  @override
  late final GeneratedColumn<bool> excluded = GeneratedColumn<bool>(
    'excluded',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("excluded" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    ownerId,
    createdAt,
    updatedAt,
    deletedAt,
    kind,
    bagId,
    beanId,
    venueId,
    methodId,
    brewedAt,
    startKind,
    startRefId,
    doseG,
    waterOrYieldG,
    targetOutG,
    targetTimeS,
    grinderId,
    grindSetting,
    tempC,
    tempLevel,
    totalTimeS,
    paperId,
    waterId,
    valuesJson,
    drinkType,
    milkType,
    milkG,
    grade,
    sweetness,
    acidity,
    bitterness,
    body,
    clarity,
    finish,
    balance,
    astringency,
    flags,
    notes,
    excluded,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'cups';
  @override
  VerificationContext validateIntegrity(
    Insertable<Cup> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('owner_id')) {
      context.handle(
        _ownerIdMeta,
        ownerId.isAcceptableOrUnknown(data['owner_id']!, _ownerIdMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    if (data.containsKey('bag_id')) {
      context.handle(
        _bagIdMeta,
        bagId.isAcceptableOrUnknown(data['bag_id']!, _bagIdMeta),
      );
    }
    if (data.containsKey('bean_id')) {
      context.handle(
        _beanIdMeta,
        beanId.isAcceptableOrUnknown(data['bean_id']!, _beanIdMeta),
      );
    }
    if (data.containsKey('venue_id')) {
      context.handle(
        _venueIdMeta,
        venueId.isAcceptableOrUnknown(data['venue_id']!, _venueIdMeta),
      );
    }
    if (data.containsKey('method_id')) {
      context.handle(
        _methodIdMeta,
        methodId.isAcceptableOrUnknown(data['method_id']!, _methodIdMeta),
      );
    }
    if (data.containsKey('brewed_at')) {
      context.handle(
        _brewedAtMeta,
        brewedAt.isAcceptableOrUnknown(data['brewed_at']!, _brewedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_brewedAtMeta);
    }
    if (data.containsKey('start_ref_id')) {
      context.handle(
        _startRefIdMeta,
        startRefId.isAcceptableOrUnknown(
          data['start_ref_id']!,
          _startRefIdMeta,
        ),
      );
    }
    if (data.containsKey('dose_g')) {
      context.handle(
        _doseGMeta,
        doseG.isAcceptableOrUnknown(data['dose_g']!, _doseGMeta),
      );
    }
    if (data.containsKey('water_or_yield_g')) {
      context.handle(
        _waterOrYieldGMeta,
        waterOrYieldG.isAcceptableOrUnknown(
          data['water_or_yield_g']!,
          _waterOrYieldGMeta,
        ),
      );
    }
    if (data.containsKey('target_out_g')) {
      context.handle(
        _targetOutGMeta,
        targetOutG.isAcceptableOrUnknown(
          data['target_out_g']!,
          _targetOutGMeta,
        ),
      );
    }
    if (data.containsKey('target_time_s')) {
      context.handle(
        _targetTimeSMeta,
        targetTimeS.isAcceptableOrUnknown(
          data['target_time_s']!,
          _targetTimeSMeta,
        ),
      );
    }
    if (data.containsKey('grinder_id')) {
      context.handle(
        _grinderIdMeta,
        grinderId.isAcceptableOrUnknown(data['grinder_id']!, _grinderIdMeta),
      );
    }
    if (data.containsKey('grind_setting')) {
      context.handle(
        _grindSettingMeta,
        grindSetting.isAcceptableOrUnknown(
          data['grind_setting']!,
          _grindSettingMeta,
        ),
      );
    }
    if (data.containsKey('temp_c')) {
      context.handle(
        _tempCMeta,
        tempC.isAcceptableOrUnknown(data['temp_c']!, _tempCMeta),
      );
    }
    if (data.containsKey('temp_level')) {
      context.handle(
        _tempLevelMeta,
        tempLevel.isAcceptableOrUnknown(data['temp_level']!, _tempLevelMeta),
      );
    }
    if (data.containsKey('total_time_s')) {
      context.handle(
        _totalTimeSMeta,
        totalTimeS.isAcceptableOrUnknown(
          data['total_time_s']!,
          _totalTimeSMeta,
        ),
      );
    }
    if (data.containsKey('paper_id')) {
      context.handle(
        _paperIdMeta,
        paperId.isAcceptableOrUnknown(data['paper_id']!, _paperIdMeta),
      );
    }
    if (data.containsKey('water_id')) {
      context.handle(
        _waterIdMeta,
        waterId.isAcceptableOrUnknown(data['water_id']!, _waterIdMeta),
      );
    }
    if (data.containsKey('values_json')) {
      context.handle(
        _valuesJsonMeta,
        valuesJson.isAcceptableOrUnknown(data['values_json']!, _valuesJsonMeta),
      );
    }
    if (data.containsKey('drink_type')) {
      context.handle(
        _drinkTypeMeta,
        drinkType.isAcceptableOrUnknown(data['drink_type']!, _drinkTypeMeta),
      );
    }
    if (data.containsKey('milk_type')) {
      context.handle(
        _milkTypeMeta,
        milkType.isAcceptableOrUnknown(data['milk_type']!, _milkTypeMeta),
      );
    }
    if (data.containsKey('milk_g')) {
      context.handle(
        _milkGMeta,
        milkG.isAcceptableOrUnknown(data['milk_g']!, _milkGMeta),
      );
    }
    if (data.containsKey('grade')) {
      context.handle(
        _gradeMeta,
        grade.isAcceptableOrUnknown(data['grade']!, _gradeMeta),
      );
    }
    if (data.containsKey('sweetness')) {
      context.handle(
        _sweetnessMeta,
        sweetness.isAcceptableOrUnknown(data['sweetness']!, _sweetnessMeta),
      );
    }
    if (data.containsKey('acidity')) {
      context.handle(
        _acidityMeta,
        acidity.isAcceptableOrUnknown(data['acidity']!, _acidityMeta),
      );
    }
    if (data.containsKey('bitterness')) {
      context.handle(
        _bitternessMeta,
        bitterness.isAcceptableOrUnknown(data['bitterness']!, _bitternessMeta),
      );
    }
    if (data.containsKey('body')) {
      context.handle(
        _bodyMeta,
        body.isAcceptableOrUnknown(data['body']!, _bodyMeta),
      );
    }
    if (data.containsKey('clarity')) {
      context.handle(
        _clarityMeta,
        clarity.isAcceptableOrUnknown(data['clarity']!, _clarityMeta),
      );
    }
    if (data.containsKey('finish')) {
      context.handle(
        _finishMeta,
        finish.isAcceptableOrUnknown(data['finish']!, _finishMeta),
      );
    }
    if (data.containsKey('balance')) {
      context.handle(
        _balanceMeta,
        balance.isAcceptableOrUnknown(data['balance']!, _balanceMeta),
      );
    }
    if (data.containsKey('astringency')) {
      context.handle(
        _astringencyMeta,
        astringency.isAcceptableOrUnknown(
          data['astringency']!,
          _astringencyMeta,
        ),
      );
    }
    if (data.containsKey('flags')) {
      context.handle(
        _flagsMeta,
        flags.isAcceptableOrUnknown(data['flags']!, _flagsMeta),
      );
    }
    if (data.containsKey('notes')) {
      context.handle(
        _notesMeta,
        notes.isAcceptableOrUnknown(data['notes']!, _notesMeta),
      );
    }
    if (data.containsKey('excluded')) {
      context.handle(
        _excludedMeta,
        excluded.isAcceptableOrUnknown(data['excluded']!, _excludedMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Cup map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Cup(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      ownerId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}owner_id'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}deleted_at'],
      ),
      kind: $CupsTable.$converterkind.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}kind'],
        )!,
      ),
      bagId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}bag_id'],
      ),
      beanId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}bean_id'],
      ),
      venueId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}venue_id'],
      ),
      methodId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}method_id'],
      ),
      brewedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}brewed_at'],
      )!,
      startKind: $CupsTable.$converterstartKindn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}start_kind'],
        ),
      ),
      startRefId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}start_ref_id'],
      ),
      doseG: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}dose_g'],
      ),
      waterOrYieldG: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}water_or_yield_g'],
      ),
      targetOutG: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}target_out_g'],
      ),
      targetTimeS: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}target_time_s'],
      ),
      grinderId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}grinder_id'],
      ),
      grindSetting: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}grind_setting'],
      ),
      tempC: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}temp_c'],
      ),
      tempLevel: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}temp_level'],
      ),
      totalTimeS: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}total_time_s'],
      ),
      paperId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}paper_id'],
      ),
      waterId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}water_id'],
      ),
      valuesJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}values_json'],
      ),
      drinkType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}drink_type'],
      ),
      milkType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}milk_type'],
      ),
      milkG: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}milk_g'],
      ),
      grade: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}grade'],
      ),
      sweetness: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}sweetness'],
      ),
      acidity: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}acidity'],
      ),
      bitterness: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}bitterness'],
      ),
      body: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}body'],
      ),
      clarity: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}clarity'],
      ),
      finish: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}finish'],
      ),
      balance: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}balance'],
      ),
      astringency: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}astringency'],
      ),
      flags: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}flags'],
      )!,
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      ),
      excluded: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}excluded'],
      )!,
    );
  }

  @override
  $CupsTable createAlias(String alias) {
    return $CupsTable(attachedDatabase, alias);
  }

  static TypeConverter<CupKind, String> $converterkind = const CodeConverter(
    CupKind.values,
  );
  static TypeConverter<StartKind, String> $converterstartKind =
      const CodeConverter(StartKind.values);
  static TypeConverter<StartKind?, String?> $converterstartKindn =
      NullAwareTypeConverter.wrap($converterstartKind);
}

class Cup extends DataClass implements Insertable<Cup> {
  final String id;

  /// Null until accounts exist (phase D).
  final String? ownerId;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? deletedAt;
  final CupKind kind;

  /// Home cups.
  final String? bagId;

  /// Café cups, when the bean is known.
  final String? beanId;
  final String? venueId;
  final String? methodId;
  final DateTime brewedAt;
  final StartKind? startKind;
  final String? startRefId;
  final double? doseG;

  /// Filter: the water poured (the recipe). Espresso: the yield actually
  /// pulled; the recipe's is [targetOutG].
  final double? waterOrYieldG;

  /// Espresso: the yield the recipe asked for. Null on filter and on cups
  /// logged before targets existed (schema 2).
  final double? targetOutG;

  /// The time the recipe asked for; [totalTimeS] is what the brew did.
  final int? targetTimeS;
  final String? grinderId;

  /// Total clicks for stepped grinders, or the machine's own setting.
  final int? grindSetting;

  /// Precise kettles and machines only.
  final double? tempC;

  /// Level-based machines only.
  final String? tempLevel;

  /// The time the brew actually took.
  final int? totalTimeS;
  final String? paperId;
  final String? waterId;

  /// Method-specific values, validated against the method definition.
  final String? valuesJson;
  final String? drinkType;
  final String? milkType;
  final double? milkG;
  final double? grade;
  final double? sweetness;
  final double? acidity;
  final double? bitterness;
  final double? body;
  final double? clarity;
  final double? finish;
  final double? balance;
  final double? astringency;

  /// [CupFlag] bitmask.
  final int flags;
  final String? notes;

  /// Left out of suggestions and stats (a botched cup, a guest's cup).
  final bool excluded;
  const Cup({
    required this.id,
    this.ownerId,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
    required this.kind,
    this.bagId,
    this.beanId,
    this.venueId,
    this.methodId,
    required this.brewedAt,
    this.startKind,
    this.startRefId,
    this.doseG,
    this.waterOrYieldG,
    this.targetOutG,
    this.targetTimeS,
    this.grinderId,
    this.grindSetting,
    this.tempC,
    this.tempLevel,
    this.totalTimeS,
    this.paperId,
    this.waterId,
    this.valuesJson,
    this.drinkType,
    this.milkType,
    this.milkG,
    this.grade,
    this.sweetness,
    this.acidity,
    this.bitterness,
    this.body,
    this.clarity,
    this.finish,
    this.balance,
    this.astringency,
    required this.flags,
    this.notes,
    required this.excluded,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    if (!nullToAbsent || ownerId != null) {
      map['owner_id'] = Variable<String>(ownerId);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<DateTime>(deletedAt);
    }
    {
      map['kind'] = Variable<String>($CupsTable.$converterkind.toSql(kind));
    }
    if (!nullToAbsent || bagId != null) {
      map['bag_id'] = Variable<String>(bagId);
    }
    if (!nullToAbsent || beanId != null) {
      map['bean_id'] = Variable<String>(beanId);
    }
    if (!nullToAbsent || venueId != null) {
      map['venue_id'] = Variable<String>(venueId);
    }
    if (!nullToAbsent || methodId != null) {
      map['method_id'] = Variable<String>(methodId);
    }
    map['brewed_at'] = Variable<DateTime>(brewedAt);
    if (!nullToAbsent || startKind != null) {
      map['start_kind'] = Variable<String>(
        $CupsTable.$converterstartKindn.toSql(startKind),
      );
    }
    if (!nullToAbsent || startRefId != null) {
      map['start_ref_id'] = Variable<String>(startRefId);
    }
    if (!nullToAbsent || doseG != null) {
      map['dose_g'] = Variable<double>(doseG);
    }
    if (!nullToAbsent || waterOrYieldG != null) {
      map['water_or_yield_g'] = Variable<double>(waterOrYieldG);
    }
    if (!nullToAbsent || targetOutG != null) {
      map['target_out_g'] = Variable<double>(targetOutG);
    }
    if (!nullToAbsent || targetTimeS != null) {
      map['target_time_s'] = Variable<int>(targetTimeS);
    }
    if (!nullToAbsent || grinderId != null) {
      map['grinder_id'] = Variable<String>(grinderId);
    }
    if (!nullToAbsent || grindSetting != null) {
      map['grind_setting'] = Variable<int>(grindSetting);
    }
    if (!nullToAbsent || tempC != null) {
      map['temp_c'] = Variable<double>(tempC);
    }
    if (!nullToAbsent || tempLevel != null) {
      map['temp_level'] = Variable<String>(tempLevel);
    }
    if (!nullToAbsent || totalTimeS != null) {
      map['total_time_s'] = Variable<int>(totalTimeS);
    }
    if (!nullToAbsent || paperId != null) {
      map['paper_id'] = Variable<String>(paperId);
    }
    if (!nullToAbsent || waterId != null) {
      map['water_id'] = Variable<String>(waterId);
    }
    if (!nullToAbsent || valuesJson != null) {
      map['values_json'] = Variable<String>(valuesJson);
    }
    if (!nullToAbsent || drinkType != null) {
      map['drink_type'] = Variable<String>(drinkType);
    }
    if (!nullToAbsent || milkType != null) {
      map['milk_type'] = Variable<String>(milkType);
    }
    if (!nullToAbsent || milkG != null) {
      map['milk_g'] = Variable<double>(milkG);
    }
    if (!nullToAbsent || grade != null) {
      map['grade'] = Variable<double>(grade);
    }
    if (!nullToAbsent || sweetness != null) {
      map['sweetness'] = Variable<double>(sweetness);
    }
    if (!nullToAbsent || acidity != null) {
      map['acidity'] = Variable<double>(acidity);
    }
    if (!nullToAbsent || bitterness != null) {
      map['bitterness'] = Variable<double>(bitterness);
    }
    if (!nullToAbsent || body != null) {
      map['body'] = Variable<double>(body);
    }
    if (!nullToAbsent || clarity != null) {
      map['clarity'] = Variable<double>(clarity);
    }
    if (!nullToAbsent || finish != null) {
      map['finish'] = Variable<double>(finish);
    }
    if (!nullToAbsent || balance != null) {
      map['balance'] = Variable<double>(balance);
    }
    if (!nullToAbsent || astringency != null) {
      map['astringency'] = Variable<double>(astringency);
    }
    map['flags'] = Variable<int>(flags);
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    map['excluded'] = Variable<bool>(excluded);
    return map;
  }

  CupsCompanion toCompanion(bool nullToAbsent) {
    return CupsCompanion(
      id: Value(id),
      ownerId: ownerId == null && nullToAbsent
          ? const Value.absent()
          : Value(ownerId),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
      kind: Value(kind),
      bagId: bagId == null && nullToAbsent
          ? const Value.absent()
          : Value(bagId),
      beanId: beanId == null && nullToAbsent
          ? const Value.absent()
          : Value(beanId),
      venueId: venueId == null && nullToAbsent
          ? const Value.absent()
          : Value(venueId),
      methodId: methodId == null && nullToAbsent
          ? const Value.absent()
          : Value(methodId),
      brewedAt: Value(brewedAt),
      startKind: startKind == null && nullToAbsent
          ? const Value.absent()
          : Value(startKind),
      startRefId: startRefId == null && nullToAbsent
          ? const Value.absent()
          : Value(startRefId),
      doseG: doseG == null && nullToAbsent
          ? const Value.absent()
          : Value(doseG),
      waterOrYieldG: waterOrYieldG == null && nullToAbsent
          ? const Value.absent()
          : Value(waterOrYieldG),
      targetOutG: targetOutG == null && nullToAbsent
          ? const Value.absent()
          : Value(targetOutG),
      targetTimeS: targetTimeS == null && nullToAbsent
          ? const Value.absent()
          : Value(targetTimeS),
      grinderId: grinderId == null && nullToAbsent
          ? const Value.absent()
          : Value(grinderId),
      grindSetting: grindSetting == null && nullToAbsent
          ? const Value.absent()
          : Value(grindSetting),
      tempC: tempC == null && nullToAbsent
          ? const Value.absent()
          : Value(tempC),
      tempLevel: tempLevel == null && nullToAbsent
          ? const Value.absent()
          : Value(tempLevel),
      totalTimeS: totalTimeS == null && nullToAbsent
          ? const Value.absent()
          : Value(totalTimeS),
      paperId: paperId == null && nullToAbsent
          ? const Value.absent()
          : Value(paperId),
      waterId: waterId == null && nullToAbsent
          ? const Value.absent()
          : Value(waterId),
      valuesJson: valuesJson == null && nullToAbsent
          ? const Value.absent()
          : Value(valuesJson),
      drinkType: drinkType == null && nullToAbsent
          ? const Value.absent()
          : Value(drinkType),
      milkType: milkType == null && nullToAbsent
          ? const Value.absent()
          : Value(milkType),
      milkG: milkG == null && nullToAbsent
          ? const Value.absent()
          : Value(milkG),
      grade: grade == null && nullToAbsent
          ? const Value.absent()
          : Value(grade),
      sweetness: sweetness == null && nullToAbsent
          ? const Value.absent()
          : Value(sweetness),
      acidity: acidity == null && nullToAbsent
          ? const Value.absent()
          : Value(acidity),
      bitterness: bitterness == null && nullToAbsent
          ? const Value.absent()
          : Value(bitterness),
      body: body == null && nullToAbsent ? const Value.absent() : Value(body),
      clarity: clarity == null && nullToAbsent
          ? const Value.absent()
          : Value(clarity),
      finish: finish == null && nullToAbsent
          ? const Value.absent()
          : Value(finish),
      balance: balance == null && nullToAbsent
          ? const Value.absent()
          : Value(balance),
      astringency: astringency == null && nullToAbsent
          ? const Value.absent()
          : Value(astringency),
      flags: Value(flags),
      notes: notes == null && nullToAbsent
          ? const Value.absent()
          : Value(notes),
      excluded: Value(excluded),
    );
  }

  factory Cup.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Cup(
      id: serializer.fromJson<String>(json['id']),
      ownerId: serializer.fromJson<String?>(json['ownerId']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
      kind: serializer.fromJson<CupKind>(json['kind']),
      bagId: serializer.fromJson<String?>(json['bagId']),
      beanId: serializer.fromJson<String?>(json['beanId']),
      venueId: serializer.fromJson<String?>(json['venueId']),
      methodId: serializer.fromJson<String?>(json['methodId']),
      brewedAt: serializer.fromJson<DateTime>(json['brewedAt']),
      startKind: serializer.fromJson<StartKind?>(json['startKind']),
      startRefId: serializer.fromJson<String?>(json['startRefId']),
      doseG: serializer.fromJson<double?>(json['doseG']),
      waterOrYieldG: serializer.fromJson<double?>(json['waterOrYieldG']),
      targetOutG: serializer.fromJson<double?>(json['targetOutG']),
      targetTimeS: serializer.fromJson<int?>(json['targetTimeS']),
      grinderId: serializer.fromJson<String?>(json['grinderId']),
      grindSetting: serializer.fromJson<int?>(json['grindSetting']),
      tempC: serializer.fromJson<double?>(json['tempC']),
      tempLevel: serializer.fromJson<String?>(json['tempLevel']),
      totalTimeS: serializer.fromJson<int?>(json['totalTimeS']),
      paperId: serializer.fromJson<String?>(json['paperId']),
      waterId: serializer.fromJson<String?>(json['waterId']),
      valuesJson: serializer.fromJson<String?>(json['valuesJson']),
      drinkType: serializer.fromJson<String?>(json['drinkType']),
      milkType: serializer.fromJson<String?>(json['milkType']),
      milkG: serializer.fromJson<double?>(json['milkG']),
      grade: serializer.fromJson<double?>(json['grade']),
      sweetness: serializer.fromJson<double?>(json['sweetness']),
      acidity: serializer.fromJson<double?>(json['acidity']),
      bitterness: serializer.fromJson<double?>(json['bitterness']),
      body: serializer.fromJson<double?>(json['body']),
      clarity: serializer.fromJson<double?>(json['clarity']),
      finish: serializer.fromJson<double?>(json['finish']),
      balance: serializer.fromJson<double?>(json['balance']),
      astringency: serializer.fromJson<double?>(json['astringency']),
      flags: serializer.fromJson<int>(json['flags']),
      notes: serializer.fromJson<String?>(json['notes']),
      excluded: serializer.fromJson<bool>(json['excluded']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'ownerId': serializer.toJson<String?>(ownerId),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
      'kind': serializer.toJson<CupKind>(kind),
      'bagId': serializer.toJson<String?>(bagId),
      'beanId': serializer.toJson<String?>(beanId),
      'venueId': serializer.toJson<String?>(venueId),
      'methodId': serializer.toJson<String?>(methodId),
      'brewedAt': serializer.toJson<DateTime>(brewedAt),
      'startKind': serializer.toJson<StartKind?>(startKind),
      'startRefId': serializer.toJson<String?>(startRefId),
      'doseG': serializer.toJson<double?>(doseG),
      'waterOrYieldG': serializer.toJson<double?>(waterOrYieldG),
      'targetOutG': serializer.toJson<double?>(targetOutG),
      'targetTimeS': serializer.toJson<int?>(targetTimeS),
      'grinderId': serializer.toJson<String?>(grinderId),
      'grindSetting': serializer.toJson<int?>(grindSetting),
      'tempC': serializer.toJson<double?>(tempC),
      'tempLevel': serializer.toJson<String?>(tempLevel),
      'totalTimeS': serializer.toJson<int?>(totalTimeS),
      'paperId': serializer.toJson<String?>(paperId),
      'waterId': serializer.toJson<String?>(waterId),
      'valuesJson': serializer.toJson<String?>(valuesJson),
      'drinkType': serializer.toJson<String?>(drinkType),
      'milkType': serializer.toJson<String?>(milkType),
      'milkG': serializer.toJson<double?>(milkG),
      'grade': serializer.toJson<double?>(grade),
      'sweetness': serializer.toJson<double?>(sweetness),
      'acidity': serializer.toJson<double?>(acidity),
      'bitterness': serializer.toJson<double?>(bitterness),
      'body': serializer.toJson<double?>(body),
      'clarity': serializer.toJson<double?>(clarity),
      'finish': serializer.toJson<double?>(finish),
      'balance': serializer.toJson<double?>(balance),
      'astringency': serializer.toJson<double?>(astringency),
      'flags': serializer.toJson<int>(flags),
      'notes': serializer.toJson<String?>(notes),
      'excluded': serializer.toJson<bool>(excluded),
    };
  }

  Cup copyWith({
    String? id,
    Value<String?> ownerId = const Value.absent(),
    DateTime? createdAt,
    DateTime? updatedAt,
    Value<DateTime?> deletedAt = const Value.absent(),
    CupKind? kind,
    Value<String?> bagId = const Value.absent(),
    Value<String?> beanId = const Value.absent(),
    Value<String?> venueId = const Value.absent(),
    Value<String?> methodId = const Value.absent(),
    DateTime? brewedAt,
    Value<StartKind?> startKind = const Value.absent(),
    Value<String?> startRefId = const Value.absent(),
    Value<double?> doseG = const Value.absent(),
    Value<double?> waterOrYieldG = const Value.absent(),
    Value<double?> targetOutG = const Value.absent(),
    Value<int?> targetTimeS = const Value.absent(),
    Value<String?> grinderId = const Value.absent(),
    Value<int?> grindSetting = const Value.absent(),
    Value<double?> tempC = const Value.absent(),
    Value<String?> tempLevel = const Value.absent(),
    Value<int?> totalTimeS = const Value.absent(),
    Value<String?> paperId = const Value.absent(),
    Value<String?> waterId = const Value.absent(),
    Value<String?> valuesJson = const Value.absent(),
    Value<String?> drinkType = const Value.absent(),
    Value<String?> milkType = const Value.absent(),
    Value<double?> milkG = const Value.absent(),
    Value<double?> grade = const Value.absent(),
    Value<double?> sweetness = const Value.absent(),
    Value<double?> acidity = const Value.absent(),
    Value<double?> bitterness = const Value.absent(),
    Value<double?> body = const Value.absent(),
    Value<double?> clarity = const Value.absent(),
    Value<double?> finish = const Value.absent(),
    Value<double?> balance = const Value.absent(),
    Value<double?> astringency = const Value.absent(),
    int? flags,
    Value<String?> notes = const Value.absent(),
    bool? excluded,
  }) => Cup(
    id: id ?? this.id,
    ownerId: ownerId.present ? ownerId.value : this.ownerId,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
    kind: kind ?? this.kind,
    bagId: bagId.present ? bagId.value : this.bagId,
    beanId: beanId.present ? beanId.value : this.beanId,
    venueId: venueId.present ? venueId.value : this.venueId,
    methodId: methodId.present ? methodId.value : this.methodId,
    brewedAt: brewedAt ?? this.brewedAt,
    startKind: startKind.present ? startKind.value : this.startKind,
    startRefId: startRefId.present ? startRefId.value : this.startRefId,
    doseG: doseG.present ? doseG.value : this.doseG,
    waterOrYieldG: waterOrYieldG.present
        ? waterOrYieldG.value
        : this.waterOrYieldG,
    targetOutG: targetOutG.present ? targetOutG.value : this.targetOutG,
    targetTimeS: targetTimeS.present ? targetTimeS.value : this.targetTimeS,
    grinderId: grinderId.present ? grinderId.value : this.grinderId,
    grindSetting: grindSetting.present ? grindSetting.value : this.grindSetting,
    tempC: tempC.present ? tempC.value : this.tempC,
    tempLevel: tempLevel.present ? tempLevel.value : this.tempLevel,
    totalTimeS: totalTimeS.present ? totalTimeS.value : this.totalTimeS,
    paperId: paperId.present ? paperId.value : this.paperId,
    waterId: waterId.present ? waterId.value : this.waterId,
    valuesJson: valuesJson.present ? valuesJson.value : this.valuesJson,
    drinkType: drinkType.present ? drinkType.value : this.drinkType,
    milkType: milkType.present ? milkType.value : this.milkType,
    milkG: milkG.present ? milkG.value : this.milkG,
    grade: grade.present ? grade.value : this.grade,
    sweetness: sweetness.present ? sweetness.value : this.sweetness,
    acidity: acidity.present ? acidity.value : this.acidity,
    bitterness: bitterness.present ? bitterness.value : this.bitterness,
    body: body.present ? body.value : this.body,
    clarity: clarity.present ? clarity.value : this.clarity,
    finish: finish.present ? finish.value : this.finish,
    balance: balance.present ? balance.value : this.balance,
    astringency: astringency.present ? astringency.value : this.astringency,
    flags: flags ?? this.flags,
    notes: notes.present ? notes.value : this.notes,
    excluded: excluded ?? this.excluded,
  );
  Cup copyWithCompanion(CupsCompanion data) {
    return Cup(
      id: data.id.present ? data.id.value : this.id,
      ownerId: data.ownerId.present ? data.ownerId.value : this.ownerId,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
      kind: data.kind.present ? data.kind.value : this.kind,
      bagId: data.bagId.present ? data.bagId.value : this.bagId,
      beanId: data.beanId.present ? data.beanId.value : this.beanId,
      venueId: data.venueId.present ? data.venueId.value : this.venueId,
      methodId: data.methodId.present ? data.methodId.value : this.methodId,
      brewedAt: data.brewedAt.present ? data.brewedAt.value : this.brewedAt,
      startKind: data.startKind.present ? data.startKind.value : this.startKind,
      startRefId: data.startRefId.present
          ? data.startRefId.value
          : this.startRefId,
      doseG: data.doseG.present ? data.doseG.value : this.doseG,
      waterOrYieldG: data.waterOrYieldG.present
          ? data.waterOrYieldG.value
          : this.waterOrYieldG,
      targetOutG: data.targetOutG.present
          ? data.targetOutG.value
          : this.targetOutG,
      targetTimeS: data.targetTimeS.present
          ? data.targetTimeS.value
          : this.targetTimeS,
      grinderId: data.grinderId.present ? data.grinderId.value : this.grinderId,
      grindSetting: data.grindSetting.present
          ? data.grindSetting.value
          : this.grindSetting,
      tempC: data.tempC.present ? data.tempC.value : this.tempC,
      tempLevel: data.tempLevel.present ? data.tempLevel.value : this.tempLevel,
      totalTimeS: data.totalTimeS.present
          ? data.totalTimeS.value
          : this.totalTimeS,
      paperId: data.paperId.present ? data.paperId.value : this.paperId,
      waterId: data.waterId.present ? data.waterId.value : this.waterId,
      valuesJson: data.valuesJson.present
          ? data.valuesJson.value
          : this.valuesJson,
      drinkType: data.drinkType.present ? data.drinkType.value : this.drinkType,
      milkType: data.milkType.present ? data.milkType.value : this.milkType,
      milkG: data.milkG.present ? data.milkG.value : this.milkG,
      grade: data.grade.present ? data.grade.value : this.grade,
      sweetness: data.sweetness.present ? data.sweetness.value : this.sweetness,
      acidity: data.acidity.present ? data.acidity.value : this.acidity,
      bitterness: data.bitterness.present
          ? data.bitterness.value
          : this.bitterness,
      body: data.body.present ? data.body.value : this.body,
      clarity: data.clarity.present ? data.clarity.value : this.clarity,
      finish: data.finish.present ? data.finish.value : this.finish,
      balance: data.balance.present ? data.balance.value : this.balance,
      astringency: data.astringency.present
          ? data.astringency.value
          : this.astringency,
      flags: data.flags.present ? data.flags.value : this.flags,
      notes: data.notes.present ? data.notes.value : this.notes,
      excluded: data.excluded.present ? data.excluded.value : this.excluded,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Cup(')
          ..write('id: $id, ')
          ..write('ownerId: $ownerId, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('kind: $kind, ')
          ..write('bagId: $bagId, ')
          ..write('beanId: $beanId, ')
          ..write('venueId: $venueId, ')
          ..write('methodId: $methodId, ')
          ..write('brewedAt: $brewedAt, ')
          ..write('startKind: $startKind, ')
          ..write('startRefId: $startRefId, ')
          ..write('doseG: $doseG, ')
          ..write('waterOrYieldG: $waterOrYieldG, ')
          ..write('targetOutG: $targetOutG, ')
          ..write('targetTimeS: $targetTimeS, ')
          ..write('grinderId: $grinderId, ')
          ..write('grindSetting: $grindSetting, ')
          ..write('tempC: $tempC, ')
          ..write('tempLevel: $tempLevel, ')
          ..write('totalTimeS: $totalTimeS, ')
          ..write('paperId: $paperId, ')
          ..write('waterId: $waterId, ')
          ..write('valuesJson: $valuesJson, ')
          ..write('drinkType: $drinkType, ')
          ..write('milkType: $milkType, ')
          ..write('milkG: $milkG, ')
          ..write('grade: $grade, ')
          ..write('sweetness: $sweetness, ')
          ..write('acidity: $acidity, ')
          ..write('bitterness: $bitterness, ')
          ..write('body: $body, ')
          ..write('clarity: $clarity, ')
          ..write('finish: $finish, ')
          ..write('balance: $balance, ')
          ..write('astringency: $astringency, ')
          ..write('flags: $flags, ')
          ..write('notes: $notes, ')
          ..write('excluded: $excluded')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hashAll([
    id,
    ownerId,
    createdAt,
    updatedAt,
    deletedAt,
    kind,
    bagId,
    beanId,
    venueId,
    methodId,
    brewedAt,
    startKind,
    startRefId,
    doseG,
    waterOrYieldG,
    targetOutG,
    targetTimeS,
    grinderId,
    grindSetting,
    tempC,
    tempLevel,
    totalTimeS,
    paperId,
    waterId,
    valuesJson,
    drinkType,
    milkType,
    milkG,
    grade,
    sweetness,
    acidity,
    bitterness,
    body,
    clarity,
    finish,
    balance,
    astringency,
    flags,
    notes,
    excluded,
  ]);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Cup &&
          other.id == this.id &&
          other.ownerId == this.ownerId &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt &&
          other.kind == this.kind &&
          other.bagId == this.bagId &&
          other.beanId == this.beanId &&
          other.venueId == this.venueId &&
          other.methodId == this.methodId &&
          other.brewedAt == this.brewedAt &&
          other.startKind == this.startKind &&
          other.startRefId == this.startRefId &&
          other.doseG == this.doseG &&
          other.waterOrYieldG == this.waterOrYieldG &&
          other.targetOutG == this.targetOutG &&
          other.targetTimeS == this.targetTimeS &&
          other.grinderId == this.grinderId &&
          other.grindSetting == this.grindSetting &&
          other.tempC == this.tempC &&
          other.tempLevel == this.tempLevel &&
          other.totalTimeS == this.totalTimeS &&
          other.paperId == this.paperId &&
          other.waterId == this.waterId &&
          other.valuesJson == this.valuesJson &&
          other.drinkType == this.drinkType &&
          other.milkType == this.milkType &&
          other.milkG == this.milkG &&
          other.grade == this.grade &&
          other.sweetness == this.sweetness &&
          other.acidity == this.acidity &&
          other.bitterness == this.bitterness &&
          other.body == this.body &&
          other.clarity == this.clarity &&
          other.finish == this.finish &&
          other.balance == this.balance &&
          other.astringency == this.astringency &&
          other.flags == this.flags &&
          other.notes == this.notes &&
          other.excluded == this.excluded);
}

class CupsCompanion extends UpdateCompanion<Cup> {
  final Value<String> id;
  final Value<String?> ownerId;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<DateTime?> deletedAt;
  final Value<CupKind> kind;
  final Value<String?> bagId;
  final Value<String?> beanId;
  final Value<String?> venueId;
  final Value<String?> methodId;
  final Value<DateTime> brewedAt;
  final Value<StartKind?> startKind;
  final Value<String?> startRefId;
  final Value<double?> doseG;
  final Value<double?> waterOrYieldG;
  final Value<double?> targetOutG;
  final Value<int?> targetTimeS;
  final Value<String?> grinderId;
  final Value<int?> grindSetting;
  final Value<double?> tempC;
  final Value<String?> tempLevel;
  final Value<int?> totalTimeS;
  final Value<String?> paperId;
  final Value<String?> waterId;
  final Value<String?> valuesJson;
  final Value<String?> drinkType;
  final Value<String?> milkType;
  final Value<double?> milkG;
  final Value<double?> grade;
  final Value<double?> sweetness;
  final Value<double?> acidity;
  final Value<double?> bitterness;
  final Value<double?> body;
  final Value<double?> clarity;
  final Value<double?> finish;
  final Value<double?> balance;
  final Value<double?> astringency;
  final Value<int> flags;
  final Value<String?> notes;
  final Value<bool> excluded;
  final Value<int> rowid;
  const CupsCompanion({
    this.id = const Value.absent(),
    this.ownerId = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.kind = const Value.absent(),
    this.bagId = const Value.absent(),
    this.beanId = const Value.absent(),
    this.venueId = const Value.absent(),
    this.methodId = const Value.absent(),
    this.brewedAt = const Value.absent(),
    this.startKind = const Value.absent(),
    this.startRefId = const Value.absent(),
    this.doseG = const Value.absent(),
    this.waterOrYieldG = const Value.absent(),
    this.targetOutG = const Value.absent(),
    this.targetTimeS = const Value.absent(),
    this.grinderId = const Value.absent(),
    this.grindSetting = const Value.absent(),
    this.tempC = const Value.absent(),
    this.tempLevel = const Value.absent(),
    this.totalTimeS = const Value.absent(),
    this.paperId = const Value.absent(),
    this.waterId = const Value.absent(),
    this.valuesJson = const Value.absent(),
    this.drinkType = const Value.absent(),
    this.milkType = const Value.absent(),
    this.milkG = const Value.absent(),
    this.grade = const Value.absent(),
    this.sweetness = const Value.absent(),
    this.acidity = const Value.absent(),
    this.bitterness = const Value.absent(),
    this.body = const Value.absent(),
    this.clarity = const Value.absent(),
    this.finish = const Value.absent(),
    this.balance = const Value.absent(),
    this.astringency = const Value.absent(),
    this.flags = const Value.absent(),
    this.notes = const Value.absent(),
    this.excluded = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CupsCompanion.insert({
    this.id = const Value.absent(),
    this.ownerId = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    required CupKind kind,
    this.bagId = const Value.absent(),
    this.beanId = const Value.absent(),
    this.venueId = const Value.absent(),
    this.methodId = const Value.absent(),
    required DateTime brewedAt,
    this.startKind = const Value.absent(),
    this.startRefId = const Value.absent(),
    this.doseG = const Value.absent(),
    this.waterOrYieldG = const Value.absent(),
    this.targetOutG = const Value.absent(),
    this.targetTimeS = const Value.absent(),
    this.grinderId = const Value.absent(),
    this.grindSetting = const Value.absent(),
    this.tempC = const Value.absent(),
    this.tempLevel = const Value.absent(),
    this.totalTimeS = const Value.absent(),
    this.paperId = const Value.absent(),
    this.waterId = const Value.absent(),
    this.valuesJson = const Value.absent(),
    this.drinkType = const Value.absent(),
    this.milkType = const Value.absent(),
    this.milkG = const Value.absent(),
    this.grade = const Value.absent(),
    this.sweetness = const Value.absent(),
    this.acidity = const Value.absent(),
    this.bitterness = const Value.absent(),
    this.body = const Value.absent(),
    this.clarity = const Value.absent(),
    this.finish = const Value.absent(),
    this.balance = const Value.absent(),
    this.astringency = const Value.absent(),
    this.flags = const Value.absent(),
    this.notes = const Value.absent(),
    this.excluded = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : kind = Value(kind),
       brewedAt = Value(brewedAt);
  static Insertable<Cup> custom({
    Expression<String>? id,
    Expression<String>? ownerId,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<DateTime>? deletedAt,
    Expression<String>? kind,
    Expression<String>? bagId,
    Expression<String>? beanId,
    Expression<String>? venueId,
    Expression<String>? methodId,
    Expression<DateTime>? brewedAt,
    Expression<String>? startKind,
    Expression<String>? startRefId,
    Expression<double>? doseG,
    Expression<double>? waterOrYieldG,
    Expression<double>? targetOutG,
    Expression<int>? targetTimeS,
    Expression<String>? grinderId,
    Expression<int>? grindSetting,
    Expression<double>? tempC,
    Expression<String>? tempLevel,
    Expression<int>? totalTimeS,
    Expression<String>? paperId,
    Expression<String>? waterId,
    Expression<String>? valuesJson,
    Expression<String>? drinkType,
    Expression<String>? milkType,
    Expression<double>? milkG,
    Expression<double>? grade,
    Expression<double>? sweetness,
    Expression<double>? acidity,
    Expression<double>? bitterness,
    Expression<double>? body,
    Expression<double>? clarity,
    Expression<double>? finish,
    Expression<double>? balance,
    Expression<double>? astringency,
    Expression<int>? flags,
    Expression<String>? notes,
    Expression<bool>? excluded,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (ownerId != null) 'owner_id': ownerId,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (kind != null) 'kind': kind,
      if (bagId != null) 'bag_id': bagId,
      if (beanId != null) 'bean_id': beanId,
      if (venueId != null) 'venue_id': venueId,
      if (methodId != null) 'method_id': methodId,
      if (brewedAt != null) 'brewed_at': brewedAt,
      if (startKind != null) 'start_kind': startKind,
      if (startRefId != null) 'start_ref_id': startRefId,
      if (doseG != null) 'dose_g': doseG,
      if (waterOrYieldG != null) 'water_or_yield_g': waterOrYieldG,
      if (targetOutG != null) 'target_out_g': targetOutG,
      if (targetTimeS != null) 'target_time_s': targetTimeS,
      if (grinderId != null) 'grinder_id': grinderId,
      if (grindSetting != null) 'grind_setting': grindSetting,
      if (tempC != null) 'temp_c': tempC,
      if (tempLevel != null) 'temp_level': tempLevel,
      if (totalTimeS != null) 'total_time_s': totalTimeS,
      if (paperId != null) 'paper_id': paperId,
      if (waterId != null) 'water_id': waterId,
      if (valuesJson != null) 'values_json': valuesJson,
      if (drinkType != null) 'drink_type': drinkType,
      if (milkType != null) 'milk_type': milkType,
      if (milkG != null) 'milk_g': milkG,
      if (grade != null) 'grade': grade,
      if (sweetness != null) 'sweetness': sweetness,
      if (acidity != null) 'acidity': acidity,
      if (bitterness != null) 'bitterness': bitterness,
      if (body != null) 'body': body,
      if (clarity != null) 'clarity': clarity,
      if (finish != null) 'finish': finish,
      if (balance != null) 'balance': balance,
      if (astringency != null) 'astringency': astringency,
      if (flags != null) 'flags': flags,
      if (notes != null) 'notes': notes,
      if (excluded != null) 'excluded': excluded,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CupsCompanion copyWith({
    Value<String>? id,
    Value<String?>? ownerId,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<DateTime?>? deletedAt,
    Value<CupKind>? kind,
    Value<String?>? bagId,
    Value<String?>? beanId,
    Value<String?>? venueId,
    Value<String?>? methodId,
    Value<DateTime>? brewedAt,
    Value<StartKind?>? startKind,
    Value<String?>? startRefId,
    Value<double?>? doseG,
    Value<double?>? waterOrYieldG,
    Value<double?>? targetOutG,
    Value<int?>? targetTimeS,
    Value<String?>? grinderId,
    Value<int?>? grindSetting,
    Value<double?>? tempC,
    Value<String?>? tempLevel,
    Value<int?>? totalTimeS,
    Value<String?>? paperId,
    Value<String?>? waterId,
    Value<String?>? valuesJson,
    Value<String?>? drinkType,
    Value<String?>? milkType,
    Value<double?>? milkG,
    Value<double?>? grade,
    Value<double?>? sweetness,
    Value<double?>? acidity,
    Value<double?>? bitterness,
    Value<double?>? body,
    Value<double?>? clarity,
    Value<double?>? finish,
    Value<double?>? balance,
    Value<double?>? astringency,
    Value<int>? flags,
    Value<String?>? notes,
    Value<bool>? excluded,
    Value<int>? rowid,
  }) {
    return CupsCompanion(
      id: id ?? this.id,
      ownerId: ownerId ?? this.ownerId,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      kind: kind ?? this.kind,
      bagId: bagId ?? this.bagId,
      beanId: beanId ?? this.beanId,
      venueId: venueId ?? this.venueId,
      methodId: methodId ?? this.methodId,
      brewedAt: brewedAt ?? this.brewedAt,
      startKind: startKind ?? this.startKind,
      startRefId: startRefId ?? this.startRefId,
      doseG: doseG ?? this.doseG,
      waterOrYieldG: waterOrYieldG ?? this.waterOrYieldG,
      targetOutG: targetOutG ?? this.targetOutG,
      targetTimeS: targetTimeS ?? this.targetTimeS,
      grinderId: grinderId ?? this.grinderId,
      grindSetting: grindSetting ?? this.grindSetting,
      tempC: tempC ?? this.tempC,
      tempLevel: tempLevel ?? this.tempLevel,
      totalTimeS: totalTimeS ?? this.totalTimeS,
      paperId: paperId ?? this.paperId,
      waterId: waterId ?? this.waterId,
      valuesJson: valuesJson ?? this.valuesJson,
      drinkType: drinkType ?? this.drinkType,
      milkType: milkType ?? this.milkType,
      milkG: milkG ?? this.milkG,
      grade: grade ?? this.grade,
      sweetness: sweetness ?? this.sweetness,
      acidity: acidity ?? this.acidity,
      bitterness: bitterness ?? this.bitterness,
      body: body ?? this.body,
      clarity: clarity ?? this.clarity,
      finish: finish ?? this.finish,
      balance: balance ?? this.balance,
      astringency: astringency ?? this.astringency,
      flags: flags ?? this.flags,
      notes: notes ?? this.notes,
      excluded: excluded ?? this.excluded,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (ownerId.present) {
      map['owner_id'] = Variable<String>(ownerId.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<DateTime>(deletedAt.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(
        $CupsTable.$converterkind.toSql(kind.value),
      );
    }
    if (bagId.present) {
      map['bag_id'] = Variable<String>(bagId.value);
    }
    if (beanId.present) {
      map['bean_id'] = Variable<String>(beanId.value);
    }
    if (venueId.present) {
      map['venue_id'] = Variable<String>(venueId.value);
    }
    if (methodId.present) {
      map['method_id'] = Variable<String>(methodId.value);
    }
    if (brewedAt.present) {
      map['brewed_at'] = Variable<DateTime>(brewedAt.value);
    }
    if (startKind.present) {
      map['start_kind'] = Variable<String>(
        $CupsTable.$converterstartKindn.toSql(startKind.value),
      );
    }
    if (startRefId.present) {
      map['start_ref_id'] = Variable<String>(startRefId.value);
    }
    if (doseG.present) {
      map['dose_g'] = Variable<double>(doseG.value);
    }
    if (waterOrYieldG.present) {
      map['water_or_yield_g'] = Variable<double>(waterOrYieldG.value);
    }
    if (targetOutG.present) {
      map['target_out_g'] = Variable<double>(targetOutG.value);
    }
    if (targetTimeS.present) {
      map['target_time_s'] = Variable<int>(targetTimeS.value);
    }
    if (grinderId.present) {
      map['grinder_id'] = Variable<String>(grinderId.value);
    }
    if (grindSetting.present) {
      map['grind_setting'] = Variable<int>(grindSetting.value);
    }
    if (tempC.present) {
      map['temp_c'] = Variable<double>(tempC.value);
    }
    if (tempLevel.present) {
      map['temp_level'] = Variable<String>(tempLevel.value);
    }
    if (totalTimeS.present) {
      map['total_time_s'] = Variable<int>(totalTimeS.value);
    }
    if (paperId.present) {
      map['paper_id'] = Variable<String>(paperId.value);
    }
    if (waterId.present) {
      map['water_id'] = Variable<String>(waterId.value);
    }
    if (valuesJson.present) {
      map['values_json'] = Variable<String>(valuesJson.value);
    }
    if (drinkType.present) {
      map['drink_type'] = Variable<String>(drinkType.value);
    }
    if (milkType.present) {
      map['milk_type'] = Variable<String>(milkType.value);
    }
    if (milkG.present) {
      map['milk_g'] = Variable<double>(milkG.value);
    }
    if (grade.present) {
      map['grade'] = Variable<double>(grade.value);
    }
    if (sweetness.present) {
      map['sweetness'] = Variable<double>(sweetness.value);
    }
    if (acidity.present) {
      map['acidity'] = Variable<double>(acidity.value);
    }
    if (bitterness.present) {
      map['bitterness'] = Variable<double>(bitterness.value);
    }
    if (body.present) {
      map['body'] = Variable<double>(body.value);
    }
    if (clarity.present) {
      map['clarity'] = Variable<double>(clarity.value);
    }
    if (finish.present) {
      map['finish'] = Variable<double>(finish.value);
    }
    if (balance.present) {
      map['balance'] = Variable<double>(balance.value);
    }
    if (astringency.present) {
      map['astringency'] = Variable<double>(astringency.value);
    }
    if (flags.present) {
      map['flags'] = Variable<int>(flags.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (excluded.present) {
      map['excluded'] = Variable<bool>(excluded.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CupsCompanion(')
          ..write('id: $id, ')
          ..write('ownerId: $ownerId, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('kind: $kind, ')
          ..write('bagId: $bagId, ')
          ..write('beanId: $beanId, ')
          ..write('venueId: $venueId, ')
          ..write('methodId: $methodId, ')
          ..write('brewedAt: $brewedAt, ')
          ..write('startKind: $startKind, ')
          ..write('startRefId: $startRefId, ')
          ..write('doseG: $doseG, ')
          ..write('waterOrYieldG: $waterOrYieldG, ')
          ..write('targetOutG: $targetOutG, ')
          ..write('targetTimeS: $targetTimeS, ')
          ..write('grinderId: $grinderId, ')
          ..write('grindSetting: $grindSetting, ')
          ..write('tempC: $tempC, ')
          ..write('tempLevel: $tempLevel, ')
          ..write('totalTimeS: $totalTimeS, ')
          ..write('paperId: $paperId, ')
          ..write('waterId: $waterId, ')
          ..write('valuesJson: $valuesJson, ')
          ..write('drinkType: $drinkType, ')
          ..write('milkType: $milkType, ')
          ..write('milkG: $milkG, ')
          ..write('grade: $grade, ')
          ..write('sweetness: $sweetness, ')
          ..write('acidity: $acidity, ')
          ..write('bitterness: $bitterness, ')
          ..write('body: $body, ')
          ..write('clarity: $clarity, ')
          ..write('finish: $finish, ')
          ..write('balance: $balance, ')
          ..write('astringency: $astringency, ')
          ..write('flags: $flags, ')
          ..write('notes: $notes, ')
          ..write('excluded: $excluded, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $StockMovementsTable extends StockMovements
    with TableInfo<$StockMovementsTable, StockMovement> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $StockMovementsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    clientDefault: newId,
  );
  static const VerificationMeta _ownerIdMeta = const VerificationMeta(
    'ownerId',
  );
  @override
  late final GeneratedColumn<String> ownerId = GeneratedColumn<String>(
    'owner_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    clientDefault: DateTime.now,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    clientDefault: DateTime.now,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<DateTime> deletedAt = GeneratedColumn<DateTime>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _bagIdMeta = const VerificationMeta('bagId');
  @override
  late final GeneratedColumn<String> bagId = GeneratedColumn<String>(
    'bag_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES bags (id)',
    ),
  );
  static const VerificationMeta _deltaGMeta = const VerificationMeta('deltaG');
  @override
  late final GeneratedColumn<double> deltaG = GeneratedColumn<double>(
    'delta_g',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<StockReason, String> reason =
      GeneratedColumn<String>(
        'reason',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<StockReason>($StockMovementsTable.$converterreason);
  static const VerificationMeta _cupIdMeta = const VerificationMeta('cupId');
  @override
  late final GeneratedColumn<String> cupId = GeneratedColumn<String>(
    'cup_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES cups (id)',
    ),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    ownerId,
    createdAt,
    updatedAt,
    deletedAt,
    bagId,
    deltaG,
    reason,
    cupId,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'stock_movements';
  @override
  VerificationContext validateIntegrity(
    Insertable<StockMovement> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('owner_id')) {
      context.handle(
        _ownerIdMeta,
        ownerId.isAcceptableOrUnknown(data['owner_id']!, _ownerIdMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    if (data.containsKey('bag_id')) {
      context.handle(
        _bagIdMeta,
        bagId.isAcceptableOrUnknown(data['bag_id']!, _bagIdMeta),
      );
    } else if (isInserting) {
      context.missing(_bagIdMeta);
    }
    if (data.containsKey('delta_g')) {
      context.handle(
        _deltaGMeta,
        deltaG.isAcceptableOrUnknown(data['delta_g']!, _deltaGMeta),
      );
    } else if (isInserting) {
      context.missing(_deltaGMeta);
    }
    if (data.containsKey('cup_id')) {
      context.handle(
        _cupIdMeta,
        cupId.isAcceptableOrUnknown(data['cup_id']!, _cupIdMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  StockMovement map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return StockMovement(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      ownerId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}owner_id'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}deleted_at'],
      ),
      bagId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}bag_id'],
      )!,
      deltaG: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}delta_g'],
      )!,
      reason: $StockMovementsTable.$converterreason.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}reason'],
        )!,
      ),
      cupId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}cup_id'],
      ),
    );
  }

  @override
  $StockMovementsTable createAlias(String alias) {
    return $StockMovementsTable(attachedDatabase, alias);
  }

  static TypeConverter<StockReason, String> $converterreason =
      const CodeConverter(StockReason.values);
}

class StockMovement extends DataClass implements Insertable<StockMovement> {
  final String id;

  /// Null until accounts exist (phase D).
  final String? ownerId;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? deletedAt;
  final String bagId;
  final double deltaG;
  final StockReason reason;
  final String? cupId;
  const StockMovement({
    required this.id,
    this.ownerId,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
    required this.bagId,
    required this.deltaG,
    required this.reason,
    this.cupId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    if (!nullToAbsent || ownerId != null) {
      map['owner_id'] = Variable<String>(ownerId);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<DateTime>(deletedAt);
    }
    map['bag_id'] = Variable<String>(bagId);
    map['delta_g'] = Variable<double>(deltaG);
    {
      map['reason'] = Variable<String>(
        $StockMovementsTable.$converterreason.toSql(reason),
      );
    }
    if (!nullToAbsent || cupId != null) {
      map['cup_id'] = Variable<String>(cupId);
    }
    return map;
  }

  StockMovementsCompanion toCompanion(bool nullToAbsent) {
    return StockMovementsCompanion(
      id: Value(id),
      ownerId: ownerId == null && nullToAbsent
          ? const Value.absent()
          : Value(ownerId),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
      bagId: Value(bagId),
      deltaG: Value(deltaG),
      reason: Value(reason),
      cupId: cupId == null && nullToAbsent
          ? const Value.absent()
          : Value(cupId),
    );
  }

  factory StockMovement.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return StockMovement(
      id: serializer.fromJson<String>(json['id']),
      ownerId: serializer.fromJson<String?>(json['ownerId']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
      bagId: serializer.fromJson<String>(json['bagId']),
      deltaG: serializer.fromJson<double>(json['deltaG']),
      reason: serializer.fromJson<StockReason>(json['reason']),
      cupId: serializer.fromJson<String?>(json['cupId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'ownerId': serializer.toJson<String?>(ownerId),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
      'bagId': serializer.toJson<String>(bagId),
      'deltaG': serializer.toJson<double>(deltaG),
      'reason': serializer.toJson<StockReason>(reason),
      'cupId': serializer.toJson<String?>(cupId),
    };
  }

  StockMovement copyWith({
    String? id,
    Value<String?> ownerId = const Value.absent(),
    DateTime? createdAt,
    DateTime? updatedAt,
    Value<DateTime?> deletedAt = const Value.absent(),
    String? bagId,
    double? deltaG,
    StockReason? reason,
    Value<String?> cupId = const Value.absent(),
  }) => StockMovement(
    id: id ?? this.id,
    ownerId: ownerId.present ? ownerId.value : this.ownerId,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
    bagId: bagId ?? this.bagId,
    deltaG: deltaG ?? this.deltaG,
    reason: reason ?? this.reason,
    cupId: cupId.present ? cupId.value : this.cupId,
  );
  StockMovement copyWithCompanion(StockMovementsCompanion data) {
    return StockMovement(
      id: data.id.present ? data.id.value : this.id,
      ownerId: data.ownerId.present ? data.ownerId.value : this.ownerId,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
      bagId: data.bagId.present ? data.bagId.value : this.bagId,
      deltaG: data.deltaG.present ? data.deltaG.value : this.deltaG,
      reason: data.reason.present ? data.reason.value : this.reason,
      cupId: data.cupId.present ? data.cupId.value : this.cupId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('StockMovement(')
          ..write('id: $id, ')
          ..write('ownerId: $ownerId, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('bagId: $bagId, ')
          ..write('deltaG: $deltaG, ')
          ..write('reason: $reason, ')
          ..write('cupId: $cupId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    ownerId,
    createdAt,
    updatedAt,
    deletedAt,
    bagId,
    deltaG,
    reason,
    cupId,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is StockMovement &&
          other.id == this.id &&
          other.ownerId == this.ownerId &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt &&
          other.bagId == this.bagId &&
          other.deltaG == this.deltaG &&
          other.reason == this.reason &&
          other.cupId == this.cupId);
}

class StockMovementsCompanion extends UpdateCompanion<StockMovement> {
  final Value<String> id;
  final Value<String?> ownerId;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<DateTime?> deletedAt;
  final Value<String> bagId;
  final Value<double> deltaG;
  final Value<StockReason> reason;
  final Value<String?> cupId;
  final Value<int> rowid;
  const StockMovementsCompanion({
    this.id = const Value.absent(),
    this.ownerId = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.bagId = const Value.absent(),
    this.deltaG = const Value.absent(),
    this.reason = const Value.absent(),
    this.cupId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  StockMovementsCompanion.insert({
    this.id = const Value.absent(),
    this.ownerId = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    required String bagId,
    required double deltaG,
    required StockReason reason,
    this.cupId = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : bagId = Value(bagId),
       deltaG = Value(deltaG),
       reason = Value(reason);
  static Insertable<StockMovement> custom({
    Expression<String>? id,
    Expression<String>? ownerId,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<DateTime>? deletedAt,
    Expression<String>? bagId,
    Expression<double>? deltaG,
    Expression<String>? reason,
    Expression<String>? cupId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (ownerId != null) 'owner_id': ownerId,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (bagId != null) 'bag_id': bagId,
      if (deltaG != null) 'delta_g': deltaG,
      if (reason != null) 'reason': reason,
      if (cupId != null) 'cup_id': cupId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  StockMovementsCompanion copyWith({
    Value<String>? id,
    Value<String?>? ownerId,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<DateTime?>? deletedAt,
    Value<String>? bagId,
    Value<double>? deltaG,
    Value<StockReason>? reason,
    Value<String?>? cupId,
    Value<int>? rowid,
  }) {
    return StockMovementsCompanion(
      id: id ?? this.id,
      ownerId: ownerId ?? this.ownerId,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      bagId: bagId ?? this.bagId,
      deltaG: deltaG ?? this.deltaG,
      reason: reason ?? this.reason,
      cupId: cupId ?? this.cupId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (ownerId.present) {
      map['owner_id'] = Variable<String>(ownerId.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<DateTime>(deletedAt.value);
    }
    if (bagId.present) {
      map['bag_id'] = Variable<String>(bagId.value);
    }
    if (deltaG.present) {
      map['delta_g'] = Variable<double>(deltaG.value);
    }
    if (reason.present) {
      map['reason'] = Variable<String>(
        $StockMovementsTable.$converterreason.toSql(reason.value),
      );
    }
    if (cupId.present) {
      map['cup_id'] = Variable<String>(cupId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('StockMovementsCompanion(')
          ..write('id: $id, ')
          ..write('ownerId: $ownerId, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('bagId: $bagId, ')
          ..write('deltaG: $deltaG, ')
          ..write('reason: $reason, ')
          ..write('cupId: $cupId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $RecipesTable extends Recipes with TableInfo<$RecipesTable, Recipe> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RecipesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    clientDefault: newId,
  );
  static const VerificationMeta _ownerIdMeta = const VerificationMeta(
    'ownerId',
  );
  @override
  late final GeneratedColumn<String> ownerId = GeneratedColumn<String>(
    'owner_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    clientDefault: DateTime.now,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    clientDefault: DateTime.now,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<DateTime> deletedAt = GeneratedColumn<DateTime>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _codeMeta = const VerificationMeta('code');
  @override
  late final GeneratedColumn<String> code = GeneratedColumn<String>(
    'code',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _methodIdMeta = const VerificationMeta(
    'methodId',
  );
  @override
  late final GeneratedColumn<String> methodId = GeneratedColumn<String>(
    'method_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES method_definitions (id)',
    ),
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(minTextLength: 1),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _ratioMeta = const VerificationMeta('ratio');
  @override
  late final GeneratedColumn<double> ratio = GeneratedColumn<double>(
    'ratio',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _doseGMeta = const VerificationMeta('doseG');
  @override
  late final GeneratedColumn<double> doseG = GeneratedColumn<double>(
    'dose_g',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _targetTimeMinSMeta = const VerificationMeta(
    'targetTimeMinS',
  );
  @override
  late final GeneratedColumn<int> targetTimeMinS = GeneratedColumn<int>(
    'target_time_min_s',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _targetTimeMaxSMeta = const VerificationMeta(
    'targetTimeMaxS',
  );
  @override
  late final GeneratedColumn<int> targetTimeMaxS = GeneratedColumn<int>(
    'target_time_max_s',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _agitationMeta = const VerificationMeta(
    'agitation',
  );
  @override
  late final GeneratedColumn<String> agitation = GeneratedColumn<String>(
    'agitation',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _phasesJsonMeta = const VerificationMeta(
    'phasesJson',
  );
  @override
  late final GeneratedColumn<String> phasesJson = GeneratedColumn<String>(
    'phases_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('[]'),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    ownerId,
    createdAt,
    updatedAt,
    deletedAt,
    code,
    methodId,
    name,
    ratio,
    doseG,
    targetTimeMinS,
    targetTimeMaxS,
    agitation,
    phasesJson,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'recipes';
  @override
  VerificationContext validateIntegrity(
    Insertable<Recipe> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('owner_id')) {
      context.handle(
        _ownerIdMeta,
        ownerId.isAcceptableOrUnknown(data['owner_id']!, _ownerIdMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    if (data.containsKey('code')) {
      context.handle(
        _codeMeta,
        code.isAcceptableOrUnknown(data['code']!, _codeMeta),
      );
    }
    if (data.containsKey('method_id')) {
      context.handle(
        _methodIdMeta,
        methodId.isAcceptableOrUnknown(data['method_id']!, _methodIdMeta),
      );
    } else if (isInserting) {
      context.missing(_methodIdMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('ratio')) {
      context.handle(
        _ratioMeta,
        ratio.isAcceptableOrUnknown(data['ratio']!, _ratioMeta),
      );
    } else if (isInserting) {
      context.missing(_ratioMeta);
    }
    if (data.containsKey('dose_g')) {
      context.handle(
        _doseGMeta,
        doseG.isAcceptableOrUnknown(data['dose_g']!, _doseGMeta),
      );
    }
    if (data.containsKey('target_time_min_s')) {
      context.handle(
        _targetTimeMinSMeta,
        targetTimeMinS.isAcceptableOrUnknown(
          data['target_time_min_s']!,
          _targetTimeMinSMeta,
        ),
      );
    }
    if (data.containsKey('target_time_max_s')) {
      context.handle(
        _targetTimeMaxSMeta,
        targetTimeMaxS.isAcceptableOrUnknown(
          data['target_time_max_s']!,
          _targetTimeMaxSMeta,
        ),
      );
    }
    if (data.containsKey('agitation')) {
      context.handle(
        _agitationMeta,
        agitation.isAcceptableOrUnknown(data['agitation']!, _agitationMeta),
      );
    }
    if (data.containsKey('phases_json')) {
      context.handle(
        _phasesJsonMeta,
        phasesJson.isAcceptableOrUnknown(data['phases_json']!, _phasesJsonMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Recipe map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Recipe(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      ownerId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}owner_id'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}deleted_at'],
      ),
      code: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}code'],
      ),
      methodId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}method_id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      ratio: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}ratio'],
      )!,
      doseG: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}dose_g'],
      ),
      targetTimeMinS: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}target_time_min_s'],
      ),
      targetTimeMaxS: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}target_time_max_s'],
      ),
      agitation: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}agitation'],
      ),
      phasesJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}phases_json'],
      )!,
    );
  }

  @override
  $RecipesTable createAlias(String alias) {
    return $RecipesTable(attachedDatabase, alias);
  }
}

class Recipe extends DataClass implements Insertable<Recipe> {
  final String id;

  /// Null until accounts exist (phase D).
  final String? ownerId;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? deletedAt;

  /// Seed code for templates, null for your own recipes.
  final String? code;
  final String methodId;
  final String name;

  /// 16.7 means 1:16.7.
  final double ratio;

  /// Fixed dose, mostly for espresso recipes; filter recipes scale.
  final double? doseG;

  /// Target total brew time (filter) or shot time window (espresso).
  /// Filter templates give one time, so min equals max.
  final int? targetTimeMinS;
  final int? targetTimeMaxS;

  /// `none`, `swirl`, `stir`... from the `agitation` variable options.
  final String? agitation;

  /// Relative phases, same format as `recipes.json`.
  final String phasesJson;
  const Recipe({
    required this.id,
    this.ownerId,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
    this.code,
    required this.methodId,
    required this.name,
    required this.ratio,
    this.doseG,
    this.targetTimeMinS,
    this.targetTimeMaxS,
    this.agitation,
    required this.phasesJson,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    if (!nullToAbsent || ownerId != null) {
      map['owner_id'] = Variable<String>(ownerId);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<DateTime>(deletedAt);
    }
    if (!nullToAbsent || code != null) {
      map['code'] = Variable<String>(code);
    }
    map['method_id'] = Variable<String>(methodId);
    map['name'] = Variable<String>(name);
    map['ratio'] = Variable<double>(ratio);
    if (!nullToAbsent || doseG != null) {
      map['dose_g'] = Variable<double>(doseG);
    }
    if (!nullToAbsent || targetTimeMinS != null) {
      map['target_time_min_s'] = Variable<int>(targetTimeMinS);
    }
    if (!nullToAbsent || targetTimeMaxS != null) {
      map['target_time_max_s'] = Variable<int>(targetTimeMaxS);
    }
    if (!nullToAbsent || agitation != null) {
      map['agitation'] = Variable<String>(agitation);
    }
    map['phases_json'] = Variable<String>(phasesJson);
    return map;
  }

  RecipesCompanion toCompanion(bool nullToAbsent) {
    return RecipesCompanion(
      id: Value(id),
      ownerId: ownerId == null && nullToAbsent
          ? const Value.absent()
          : Value(ownerId),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
      code: code == null && nullToAbsent ? const Value.absent() : Value(code),
      methodId: Value(methodId),
      name: Value(name),
      ratio: Value(ratio),
      doseG: doseG == null && nullToAbsent
          ? const Value.absent()
          : Value(doseG),
      targetTimeMinS: targetTimeMinS == null && nullToAbsent
          ? const Value.absent()
          : Value(targetTimeMinS),
      targetTimeMaxS: targetTimeMaxS == null && nullToAbsent
          ? const Value.absent()
          : Value(targetTimeMaxS),
      agitation: agitation == null && nullToAbsent
          ? const Value.absent()
          : Value(agitation),
      phasesJson: Value(phasesJson),
    );
  }

  factory Recipe.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Recipe(
      id: serializer.fromJson<String>(json['id']),
      ownerId: serializer.fromJson<String?>(json['ownerId']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
      code: serializer.fromJson<String?>(json['code']),
      methodId: serializer.fromJson<String>(json['methodId']),
      name: serializer.fromJson<String>(json['name']),
      ratio: serializer.fromJson<double>(json['ratio']),
      doseG: serializer.fromJson<double?>(json['doseG']),
      targetTimeMinS: serializer.fromJson<int?>(json['targetTimeMinS']),
      targetTimeMaxS: serializer.fromJson<int?>(json['targetTimeMaxS']),
      agitation: serializer.fromJson<String?>(json['agitation']),
      phasesJson: serializer.fromJson<String>(json['phasesJson']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'ownerId': serializer.toJson<String?>(ownerId),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
      'code': serializer.toJson<String?>(code),
      'methodId': serializer.toJson<String>(methodId),
      'name': serializer.toJson<String>(name),
      'ratio': serializer.toJson<double>(ratio),
      'doseG': serializer.toJson<double?>(doseG),
      'targetTimeMinS': serializer.toJson<int?>(targetTimeMinS),
      'targetTimeMaxS': serializer.toJson<int?>(targetTimeMaxS),
      'agitation': serializer.toJson<String?>(agitation),
      'phasesJson': serializer.toJson<String>(phasesJson),
    };
  }

  Recipe copyWith({
    String? id,
    Value<String?> ownerId = const Value.absent(),
    DateTime? createdAt,
    DateTime? updatedAt,
    Value<DateTime?> deletedAt = const Value.absent(),
    Value<String?> code = const Value.absent(),
    String? methodId,
    String? name,
    double? ratio,
    Value<double?> doseG = const Value.absent(),
    Value<int?> targetTimeMinS = const Value.absent(),
    Value<int?> targetTimeMaxS = const Value.absent(),
    Value<String?> agitation = const Value.absent(),
    String? phasesJson,
  }) => Recipe(
    id: id ?? this.id,
    ownerId: ownerId.present ? ownerId.value : this.ownerId,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
    code: code.present ? code.value : this.code,
    methodId: methodId ?? this.methodId,
    name: name ?? this.name,
    ratio: ratio ?? this.ratio,
    doseG: doseG.present ? doseG.value : this.doseG,
    targetTimeMinS: targetTimeMinS.present
        ? targetTimeMinS.value
        : this.targetTimeMinS,
    targetTimeMaxS: targetTimeMaxS.present
        ? targetTimeMaxS.value
        : this.targetTimeMaxS,
    agitation: agitation.present ? agitation.value : this.agitation,
    phasesJson: phasesJson ?? this.phasesJson,
  );
  Recipe copyWithCompanion(RecipesCompanion data) {
    return Recipe(
      id: data.id.present ? data.id.value : this.id,
      ownerId: data.ownerId.present ? data.ownerId.value : this.ownerId,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
      code: data.code.present ? data.code.value : this.code,
      methodId: data.methodId.present ? data.methodId.value : this.methodId,
      name: data.name.present ? data.name.value : this.name,
      ratio: data.ratio.present ? data.ratio.value : this.ratio,
      doseG: data.doseG.present ? data.doseG.value : this.doseG,
      targetTimeMinS: data.targetTimeMinS.present
          ? data.targetTimeMinS.value
          : this.targetTimeMinS,
      targetTimeMaxS: data.targetTimeMaxS.present
          ? data.targetTimeMaxS.value
          : this.targetTimeMaxS,
      agitation: data.agitation.present ? data.agitation.value : this.agitation,
      phasesJson: data.phasesJson.present
          ? data.phasesJson.value
          : this.phasesJson,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Recipe(')
          ..write('id: $id, ')
          ..write('ownerId: $ownerId, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('code: $code, ')
          ..write('methodId: $methodId, ')
          ..write('name: $name, ')
          ..write('ratio: $ratio, ')
          ..write('doseG: $doseG, ')
          ..write('targetTimeMinS: $targetTimeMinS, ')
          ..write('targetTimeMaxS: $targetTimeMaxS, ')
          ..write('agitation: $agitation, ')
          ..write('phasesJson: $phasesJson')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    ownerId,
    createdAt,
    updatedAt,
    deletedAt,
    code,
    methodId,
    name,
    ratio,
    doseG,
    targetTimeMinS,
    targetTimeMaxS,
    agitation,
    phasesJson,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Recipe &&
          other.id == this.id &&
          other.ownerId == this.ownerId &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt &&
          other.code == this.code &&
          other.methodId == this.methodId &&
          other.name == this.name &&
          other.ratio == this.ratio &&
          other.doseG == this.doseG &&
          other.targetTimeMinS == this.targetTimeMinS &&
          other.targetTimeMaxS == this.targetTimeMaxS &&
          other.agitation == this.agitation &&
          other.phasesJson == this.phasesJson);
}

class RecipesCompanion extends UpdateCompanion<Recipe> {
  final Value<String> id;
  final Value<String?> ownerId;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<DateTime?> deletedAt;
  final Value<String?> code;
  final Value<String> methodId;
  final Value<String> name;
  final Value<double> ratio;
  final Value<double?> doseG;
  final Value<int?> targetTimeMinS;
  final Value<int?> targetTimeMaxS;
  final Value<String?> agitation;
  final Value<String> phasesJson;
  final Value<int> rowid;
  const RecipesCompanion({
    this.id = const Value.absent(),
    this.ownerId = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.code = const Value.absent(),
    this.methodId = const Value.absent(),
    this.name = const Value.absent(),
    this.ratio = const Value.absent(),
    this.doseG = const Value.absent(),
    this.targetTimeMinS = const Value.absent(),
    this.targetTimeMaxS = const Value.absent(),
    this.agitation = const Value.absent(),
    this.phasesJson = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  RecipesCompanion.insert({
    this.id = const Value.absent(),
    this.ownerId = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.code = const Value.absent(),
    required String methodId,
    required String name,
    required double ratio,
    this.doseG = const Value.absent(),
    this.targetTimeMinS = const Value.absent(),
    this.targetTimeMaxS = const Value.absent(),
    this.agitation = const Value.absent(),
    this.phasesJson = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : methodId = Value(methodId),
       name = Value(name),
       ratio = Value(ratio);
  static Insertable<Recipe> custom({
    Expression<String>? id,
    Expression<String>? ownerId,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<DateTime>? deletedAt,
    Expression<String>? code,
    Expression<String>? methodId,
    Expression<String>? name,
    Expression<double>? ratio,
    Expression<double>? doseG,
    Expression<int>? targetTimeMinS,
    Expression<int>? targetTimeMaxS,
    Expression<String>? agitation,
    Expression<String>? phasesJson,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (ownerId != null) 'owner_id': ownerId,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (code != null) 'code': code,
      if (methodId != null) 'method_id': methodId,
      if (name != null) 'name': name,
      if (ratio != null) 'ratio': ratio,
      if (doseG != null) 'dose_g': doseG,
      if (targetTimeMinS != null) 'target_time_min_s': targetTimeMinS,
      if (targetTimeMaxS != null) 'target_time_max_s': targetTimeMaxS,
      if (agitation != null) 'agitation': agitation,
      if (phasesJson != null) 'phases_json': phasesJson,
      if (rowid != null) 'rowid': rowid,
    });
  }

  RecipesCompanion copyWith({
    Value<String>? id,
    Value<String?>? ownerId,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<DateTime?>? deletedAt,
    Value<String?>? code,
    Value<String>? methodId,
    Value<String>? name,
    Value<double>? ratio,
    Value<double?>? doseG,
    Value<int?>? targetTimeMinS,
    Value<int?>? targetTimeMaxS,
    Value<String?>? agitation,
    Value<String>? phasesJson,
    Value<int>? rowid,
  }) {
    return RecipesCompanion(
      id: id ?? this.id,
      ownerId: ownerId ?? this.ownerId,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      code: code ?? this.code,
      methodId: methodId ?? this.methodId,
      name: name ?? this.name,
      ratio: ratio ?? this.ratio,
      doseG: doseG ?? this.doseG,
      targetTimeMinS: targetTimeMinS ?? this.targetTimeMinS,
      targetTimeMaxS: targetTimeMaxS ?? this.targetTimeMaxS,
      agitation: agitation ?? this.agitation,
      phasesJson: phasesJson ?? this.phasesJson,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (ownerId.present) {
      map['owner_id'] = Variable<String>(ownerId.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<DateTime>(deletedAt.value);
    }
    if (code.present) {
      map['code'] = Variable<String>(code.value);
    }
    if (methodId.present) {
      map['method_id'] = Variable<String>(methodId.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (ratio.present) {
      map['ratio'] = Variable<double>(ratio.value);
    }
    if (doseG.present) {
      map['dose_g'] = Variable<double>(doseG.value);
    }
    if (targetTimeMinS.present) {
      map['target_time_min_s'] = Variable<int>(targetTimeMinS.value);
    }
    if (targetTimeMaxS.present) {
      map['target_time_max_s'] = Variable<int>(targetTimeMaxS.value);
    }
    if (agitation.present) {
      map['agitation'] = Variable<String>(agitation.value);
    }
    if (phasesJson.present) {
      map['phases_json'] = Variable<String>(phasesJson.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RecipesCompanion(')
          ..write('id: $id, ')
          ..write('ownerId: $ownerId, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('code: $code, ')
          ..write('methodId: $methodId, ')
          ..write('name: $name, ')
          ..write('ratio: $ratio, ')
          ..write('doseG: $doseG, ')
          ..write('targetTimeMinS: $targetTimeMinS, ')
          ..write('targetTimeMaxS: $targetTimeMaxS, ')
          ..write('agitation: $agitation, ')
          ..write('phasesJson: $phasesJson, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CupFlavoursTable extends CupFlavours
    with TableInfo<$CupFlavoursTable, CupFlavour> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CupFlavoursTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _cupIdMeta = const VerificationMeta('cupId');
  @override
  late final GeneratedColumn<String> cupId = GeneratedColumn<String>(
    'cup_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES cups (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _flavourMeta = const VerificationMeta(
    'flavour',
  );
  @override
  late final GeneratedColumn<String> flavour = GeneratedColumn<String>(
    'flavour',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [cupId, flavour];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'cup_flavours';
  @override
  VerificationContext validateIntegrity(
    Insertable<CupFlavour> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('cup_id')) {
      context.handle(
        _cupIdMeta,
        cupId.isAcceptableOrUnknown(data['cup_id']!, _cupIdMeta),
      );
    } else if (isInserting) {
      context.missing(_cupIdMeta);
    }
    if (data.containsKey('flavour')) {
      context.handle(
        _flavourMeta,
        flavour.isAcceptableOrUnknown(data['flavour']!, _flavourMeta),
      );
    } else if (isInserting) {
      context.missing(_flavourMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {cupId, flavour};
  @override
  CupFlavour map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CupFlavour(
      cupId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}cup_id'],
      )!,
      flavour: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}flavour'],
      )!,
    );
  }

  @override
  $CupFlavoursTable createAlias(String alias) {
    return $CupFlavoursTable(attachedDatabase, alias);
  }
}

class CupFlavour extends DataClass implements Insertable<CupFlavour> {
  final String cupId;
  final String flavour;
  const CupFlavour({required this.cupId, required this.flavour});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['cup_id'] = Variable<String>(cupId);
    map['flavour'] = Variable<String>(flavour);
    return map;
  }

  CupFlavoursCompanion toCompanion(bool nullToAbsent) {
    return CupFlavoursCompanion(cupId: Value(cupId), flavour: Value(flavour));
  }

  factory CupFlavour.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CupFlavour(
      cupId: serializer.fromJson<String>(json['cupId']),
      flavour: serializer.fromJson<String>(json['flavour']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'cupId': serializer.toJson<String>(cupId),
      'flavour': serializer.toJson<String>(flavour),
    };
  }

  CupFlavour copyWith({String? cupId, String? flavour}) =>
      CupFlavour(cupId: cupId ?? this.cupId, flavour: flavour ?? this.flavour);
  CupFlavour copyWithCompanion(CupFlavoursCompanion data) {
    return CupFlavour(
      cupId: data.cupId.present ? data.cupId.value : this.cupId,
      flavour: data.flavour.present ? data.flavour.value : this.flavour,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CupFlavour(')
          ..write('cupId: $cupId, ')
          ..write('flavour: $flavour')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(cupId, flavour);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CupFlavour &&
          other.cupId == this.cupId &&
          other.flavour == this.flavour);
}

class CupFlavoursCompanion extends UpdateCompanion<CupFlavour> {
  final Value<String> cupId;
  final Value<String> flavour;
  final Value<int> rowid;
  const CupFlavoursCompanion({
    this.cupId = const Value.absent(),
    this.flavour = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CupFlavoursCompanion.insert({
    required String cupId,
    required String flavour,
    this.rowid = const Value.absent(),
  }) : cupId = Value(cupId),
       flavour = Value(flavour);
  static Insertable<CupFlavour> custom({
    Expression<String>? cupId,
    Expression<String>? flavour,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (cupId != null) 'cup_id': cupId,
      if (flavour != null) 'flavour': flavour,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CupFlavoursCompanion copyWith({
    Value<String>? cupId,
    Value<String>? flavour,
    Value<int>? rowid,
  }) {
    return CupFlavoursCompanion(
      cupId: cupId ?? this.cupId,
      flavour: flavour ?? this.flavour,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (cupId.present) {
      map['cup_id'] = Variable<String>(cupId.value);
    }
    if (flavour.present) {
      map['flavour'] = Variable<String>(flavour.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CupFlavoursCompanion(')
          ..write('cupId: $cupId, ')
          ..write('flavour: $flavour, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SuggestionsTable extends Suggestions
    with TableInfo<$SuggestionsTable, Suggestion> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SuggestionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    clientDefault: newId,
  );
  static const VerificationMeta _ownerIdMeta = const VerificationMeta(
    'ownerId',
  );
  @override
  late final GeneratedColumn<String> ownerId = GeneratedColumn<String>(
    'owner_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    clientDefault: DateTime.now,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    clientDefault: DateTime.now,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<DateTime> deletedAt = GeneratedColumn<DateTime>(
    'deleted_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _bagIdMeta = const VerificationMeta('bagId');
  @override
  late final GeneratedColumn<String> bagId = GeneratedColumn<String>(
    'bag_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES bags (id)',
    ),
  );
  static const VerificationMeta _methodIdMeta = const VerificationMeta(
    'methodId',
  );
  @override
  late final GeneratedColumn<String> methodId = GeneratedColumn<String>(
    'method_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES method_definitions (id)',
    ),
  );
  static const VerificationMeta _ruleIdMeta = const VerificationMeta('ruleId');
  @override
  late final GeneratedColumn<String> ruleId = GeneratedColumn<String>(
    'rule_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _payloadJsonMeta = const VerificationMeta(
    'payloadJson',
  );
  @override
  late final GeneratedColumn<String> payloadJson = GeneratedColumn<String>(
    'payload_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _followedByCupIdMeta = const VerificationMeta(
    'followedByCupId',
  );
  @override
  late final GeneratedColumn<String> followedByCupId = GeneratedColumn<String>(
    'followed_by_cup_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES cups (id)',
    ),
  );
  @override
  late final GeneratedColumnWithTypeConverter<SuggestionOutcome?, String>
  outcome = GeneratedColumn<String>(
    'outcome',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  ).withConverter<SuggestionOutcome?>($SuggestionsTable.$converteroutcomen);
  @override
  List<GeneratedColumn> get $columns => [
    id,
    ownerId,
    createdAt,
    updatedAt,
    deletedAt,
    bagId,
    methodId,
    ruleId,
    payloadJson,
    followedByCupId,
    outcome,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'suggestions';
  @override
  VerificationContext validateIntegrity(
    Insertable<Suggestion> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('owner_id')) {
      context.handle(
        _ownerIdMeta,
        ownerId.isAcceptableOrUnknown(data['owner_id']!, _ownerIdMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    if (data.containsKey('bag_id')) {
      context.handle(
        _bagIdMeta,
        bagId.isAcceptableOrUnknown(data['bag_id']!, _bagIdMeta),
      );
    } else if (isInserting) {
      context.missing(_bagIdMeta);
    }
    if (data.containsKey('method_id')) {
      context.handle(
        _methodIdMeta,
        methodId.isAcceptableOrUnknown(data['method_id']!, _methodIdMeta),
      );
    } else if (isInserting) {
      context.missing(_methodIdMeta);
    }
    if (data.containsKey('rule_id')) {
      context.handle(
        _ruleIdMeta,
        ruleId.isAcceptableOrUnknown(data['rule_id']!, _ruleIdMeta),
      );
    } else if (isInserting) {
      context.missing(_ruleIdMeta);
    }
    if (data.containsKey('payload_json')) {
      context.handle(
        _payloadJsonMeta,
        payloadJson.isAcceptableOrUnknown(
          data['payload_json']!,
          _payloadJsonMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_payloadJsonMeta);
    }
    if (data.containsKey('followed_by_cup_id')) {
      context.handle(
        _followedByCupIdMeta,
        followedByCupId.isAcceptableOrUnknown(
          data['followed_by_cup_id']!,
          _followedByCupIdMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Suggestion map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Suggestion(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      ownerId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}owner_id'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}deleted_at'],
      ),
      bagId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}bag_id'],
      )!,
      methodId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}method_id'],
      )!,
      ruleId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}rule_id'],
      )!,
      payloadJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}payload_json'],
      )!,
      followedByCupId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}followed_by_cup_id'],
      ),
      outcome: $SuggestionsTable.$converteroutcomen.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}outcome'],
        ),
      ),
    );
  }

  @override
  $SuggestionsTable createAlias(String alias) {
    return $SuggestionsTable(attachedDatabase, alias);
  }

  static TypeConverter<SuggestionOutcome, String> $converteroutcome =
      const CodeConverter(SuggestionOutcome.values);
  static TypeConverter<SuggestionOutcome?, String?> $converteroutcomen =
      NullAwareTypeConverter.wrap($converteroutcome);
}

class Suggestion extends DataClass implements Insertable<Suggestion> {
  final String id;

  /// Null until accounts exist (phase D).
  final String? ownerId;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? deletedAt;
  final String bagId;
  final String methodId;
  final String ruleId;

  /// e.g. `{"variable": "grindSetting", "delta": -4}`.
  final String payloadJson;
  final String? followedByCupId;
  final SuggestionOutcome? outcome;
  const Suggestion({
    required this.id,
    this.ownerId,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
    required this.bagId,
    required this.methodId,
    required this.ruleId,
    required this.payloadJson,
    this.followedByCupId,
    this.outcome,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    if (!nullToAbsent || ownerId != null) {
      map['owner_id'] = Variable<String>(ownerId);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    if (!nullToAbsent || deletedAt != null) {
      map['deleted_at'] = Variable<DateTime>(deletedAt);
    }
    map['bag_id'] = Variable<String>(bagId);
    map['method_id'] = Variable<String>(methodId);
    map['rule_id'] = Variable<String>(ruleId);
    map['payload_json'] = Variable<String>(payloadJson);
    if (!nullToAbsent || followedByCupId != null) {
      map['followed_by_cup_id'] = Variable<String>(followedByCupId);
    }
    if (!nullToAbsent || outcome != null) {
      map['outcome'] = Variable<String>(
        $SuggestionsTable.$converteroutcomen.toSql(outcome),
      );
    }
    return map;
  }

  SuggestionsCompanion toCompanion(bool nullToAbsent) {
    return SuggestionsCompanion(
      id: Value(id),
      ownerId: ownerId == null && nullToAbsent
          ? const Value.absent()
          : Value(ownerId),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      deletedAt: deletedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(deletedAt),
      bagId: Value(bagId),
      methodId: Value(methodId),
      ruleId: Value(ruleId),
      payloadJson: Value(payloadJson),
      followedByCupId: followedByCupId == null && nullToAbsent
          ? const Value.absent()
          : Value(followedByCupId),
      outcome: outcome == null && nullToAbsent
          ? const Value.absent()
          : Value(outcome),
    );
  }

  factory Suggestion.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Suggestion(
      id: serializer.fromJson<String>(json['id']),
      ownerId: serializer.fromJson<String?>(json['ownerId']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      deletedAt: serializer.fromJson<DateTime?>(json['deletedAt']),
      bagId: serializer.fromJson<String>(json['bagId']),
      methodId: serializer.fromJson<String>(json['methodId']),
      ruleId: serializer.fromJson<String>(json['ruleId']),
      payloadJson: serializer.fromJson<String>(json['payloadJson']),
      followedByCupId: serializer.fromJson<String?>(json['followedByCupId']),
      outcome: serializer.fromJson<SuggestionOutcome?>(json['outcome']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'ownerId': serializer.toJson<String?>(ownerId),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'deletedAt': serializer.toJson<DateTime?>(deletedAt),
      'bagId': serializer.toJson<String>(bagId),
      'methodId': serializer.toJson<String>(methodId),
      'ruleId': serializer.toJson<String>(ruleId),
      'payloadJson': serializer.toJson<String>(payloadJson),
      'followedByCupId': serializer.toJson<String?>(followedByCupId),
      'outcome': serializer.toJson<SuggestionOutcome?>(outcome),
    };
  }

  Suggestion copyWith({
    String? id,
    Value<String?> ownerId = const Value.absent(),
    DateTime? createdAt,
    DateTime? updatedAt,
    Value<DateTime?> deletedAt = const Value.absent(),
    String? bagId,
    String? methodId,
    String? ruleId,
    String? payloadJson,
    Value<String?> followedByCupId = const Value.absent(),
    Value<SuggestionOutcome?> outcome = const Value.absent(),
  }) => Suggestion(
    id: id ?? this.id,
    ownerId: ownerId.present ? ownerId.value : this.ownerId,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    deletedAt: deletedAt.present ? deletedAt.value : this.deletedAt,
    bagId: bagId ?? this.bagId,
    methodId: methodId ?? this.methodId,
    ruleId: ruleId ?? this.ruleId,
    payloadJson: payloadJson ?? this.payloadJson,
    followedByCupId: followedByCupId.present
        ? followedByCupId.value
        : this.followedByCupId,
    outcome: outcome.present ? outcome.value : this.outcome,
  );
  Suggestion copyWithCompanion(SuggestionsCompanion data) {
    return Suggestion(
      id: data.id.present ? data.id.value : this.id,
      ownerId: data.ownerId.present ? data.ownerId.value : this.ownerId,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
      bagId: data.bagId.present ? data.bagId.value : this.bagId,
      methodId: data.methodId.present ? data.methodId.value : this.methodId,
      ruleId: data.ruleId.present ? data.ruleId.value : this.ruleId,
      payloadJson: data.payloadJson.present
          ? data.payloadJson.value
          : this.payloadJson,
      followedByCupId: data.followedByCupId.present
          ? data.followedByCupId.value
          : this.followedByCupId,
      outcome: data.outcome.present ? data.outcome.value : this.outcome,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Suggestion(')
          ..write('id: $id, ')
          ..write('ownerId: $ownerId, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('bagId: $bagId, ')
          ..write('methodId: $methodId, ')
          ..write('ruleId: $ruleId, ')
          ..write('payloadJson: $payloadJson, ')
          ..write('followedByCupId: $followedByCupId, ')
          ..write('outcome: $outcome')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    ownerId,
    createdAt,
    updatedAt,
    deletedAt,
    bagId,
    methodId,
    ruleId,
    payloadJson,
    followedByCupId,
    outcome,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Suggestion &&
          other.id == this.id &&
          other.ownerId == this.ownerId &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.deletedAt == this.deletedAt &&
          other.bagId == this.bagId &&
          other.methodId == this.methodId &&
          other.ruleId == this.ruleId &&
          other.payloadJson == this.payloadJson &&
          other.followedByCupId == this.followedByCupId &&
          other.outcome == this.outcome);
}

class SuggestionsCompanion extends UpdateCompanion<Suggestion> {
  final Value<String> id;
  final Value<String?> ownerId;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<DateTime?> deletedAt;
  final Value<String> bagId;
  final Value<String> methodId;
  final Value<String> ruleId;
  final Value<String> payloadJson;
  final Value<String?> followedByCupId;
  final Value<SuggestionOutcome?> outcome;
  final Value<int> rowid;
  const SuggestionsCompanion({
    this.id = const Value.absent(),
    this.ownerId = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.bagId = const Value.absent(),
    this.methodId = const Value.absent(),
    this.ruleId = const Value.absent(),
    this.payloadJson = const Value.absent(),
    this.followedByCupId = const Value.absent(),
    this.outcome = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SuggestionsCompanion.insert({
    this.id = const Value.absent(),
    this.ownerId = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.deletedAt = const Value.absent(),
    required String bagId,
    required String methodId,
    required String ruleId,
    required String payloadJson,
    this.followedByCupId = const Value.absent(),
    this.outcome = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : bagId = Value(bagId),
       methodId = Value(methodId),
       ruleId = Value(ruleId),
       payloadJson = Value(payloadJson);
  static Insertable<Suggestion> custom({
    Expression<String>? id,
    Expression<String>? ownerId,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<DateTime>? deletedAt,
    Expression<String>? bagId,
    Expression<String>? methodId,
    Expression<String>? ruleId,
    Expression<String>? payloadJson,
    Expression<String>? followedByCupId,
    Expression<String>? outcome,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (ownerId != null) 'owner_id': ownerId,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (bagId != null) 'bag_id': bagId,
      if (methodId != null) 'method_id': methodId,
      if (ruleId != null) 'rule_id': ruleId,
      if (payloadJson != null) 'payload_json': payloadJson,
      if (followedByCupId != null) 'followed_by_cup_id': followedByCupId,
      if (outcome != null) 'outcome': outcome,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SuggestionsCompanion copyWith({
    Value<String>? id,
    Value<String?>? ownerId,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<DateTime?>? deletedAt,
    Value<String>? bagId,
    Value<String>? methodId,
    Value<String>? ruleId,
    Value<String>? payloadJson,
    Value<String?>? followedByCupId,
    Value<SuggestionOutcome?>? outcome,
    Value<int>? rowid,
  }) {
    return SuggestionsCompanion(
      id: id ?? this.id,
      ownerId: ownerId ?? this.ownerId,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      bagId: bagId ?? this.bagId,
      methodId: methodId ?? this.methodId,
      ruleId: ruleId ?? this.ruleId,
      payloadJson: payloadJson ?? this.payloadJson,
      followedByCupId: followedByCupId ?? this.followedByCupId,
      outcome: outcome ?? this.outcome,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (ownerId.present) {
      map['owner_id'] = Variable<String>(ownerId.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<DateTime>(deletedAt.value);
    }
    if (bagId.present) {
      map['bag_id'] = Variable<String>(bagId.value);
    }
    if (methodId.present) {
      map['method_id'] = Variable<String>(methodId.value);
    }
    if (ruleId.present) {
      map['rule_id'] = Variable<String>(ruleId.value);
    }
    if (payloadJson.present) {
      map['payload_json'] = Variable<String>(payloadJson.value);
    }
    if (followedByCupId.present) {
      map['followed_by_cup_id'] = Variable<String>(followedByCupId.value);
    }
    if (outcome.present) {
      map['outcome'] = Variable<String>(
        $SuggestionsTable.$converteroutcomen.toSql(outcome.value),
      );
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SuggestionsCompanion(')
          ..write('id: $id, ')
          ..write('ownerId: $ownerId, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('bagId: $bagId, ')
          ..write('methodId: $methodId, ')
          ..write('ruleId: $ruleId, ')
          ..write('payloadJson: $payloadJson, ')
          ..write('followedByCupId: $followedByCupId, ')
          ..write('outcome: $outcome, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SettingsTable extends Settings with TableInfo<$SettingsTable, Setting> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SettingsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _keyMeta = const VerificationMeta('key');
  @override
  late final GeneratedColumn<String> key = GeneratedColumn<String>(
    'key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _valueMeta = const VerificationMeta('value');
  @override
  late final GeneratedColumn<String> value = GeneratedColumn<String>(
    'value',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    clientDefault: DateTime.now,
  );
  @override
  List<GeneratedColumn> get $columns => [key, value, updatedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'settings';
  @override
  VerificationContext validateIntegrity(
    Insertable<Setting> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('key')) {
      context.handle(
        _keyMeta,
        key.isAcceptableOrUnknown(data['key']!, _keyMeta),
      );
    } else if (isInserting) {
      context.missing(_keyMeta);
    }
    if (data.containsKey('value')) {
      context.handle(
        _valueMeta,
        value.isAcceptableOrUnknown(data['value']!, _valueMeta),
      );
    } else if (isInserting) {
      context.missing(_valueMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {key};
  @override
  Setting map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Setting(
      key: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}key'],
      )!,
      value: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}value'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $SettingsTable createAlias(String alias) {
    return $SettingsTable(attachedDatabase, alias);
  }
}

class Setting extends DataClass implements Insertable<Setting> {
  final String key;
  final String value;
  final DateTime updatedAt;
  const Setting({
    required this.key,
    required this.value,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['key'] = Variable<String>(key);
    map['value'] = Variable<String>(value);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  SettingsCompanion toCompanion(bool nullToAbsent) {
    return SettingsCompanion(
      key: Value(key),
      value: Value(value),
      updatedAt: Value(updatedAt),
    );
  }

  factory Setting.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Setting(
      key: serializer.fromJson<String>(json['key']),
      value: serializer.fromJson<String>(json['value']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'key': serializer.toJson<String>(key),
      'value': serializer.toJson<String>(value),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  Setting copyWith({String? key, String? value, DateTime? updatedAt}) =>
      Setting(
        key: key ?? this.key,
        value: value ?? this.value,
        updatedAt: updatedAt ?? this.updatedAt,
      );
  Setting copyWithCompanion(SettingsCompanion data) {
    return Setting(
      key: data.key.present ? data.key.value : this.key,
      value: data.value.present ? data.value.value : this.value,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Setting(')
          ..write('key: $key, ')
          ..write('value: $value, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(key, value, updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Setting &&
          other.key == this.key &&
          other.value == this.value &&
          other.updatedAt == this.updatedAt);
}

class SettingsCompanion extends UpdateCompanion<Setting> {
  final Value<String> key;
  final Value<String> value;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const SettingsCompanion({
    this.key = const Value.absent(),
    this.value = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SettingsCompanion.insert({
    required String key,
    required String value,
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : key = Value(key),
       value = Value(value);
  static Insertable<Setting> custom({
    Expression<String>? key,
    Expression<String>? value,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (key != null) 'key': key,
      if (value != null) 'value': value,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SettingsCompanion copyWith({
    Value<String>? key,
    Value<String>? value,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return SettingsCompanion(
      key: key ?? this.key,
      value: value ?? this.value,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (key.present) {
      map['key'] = Variable<String>(key.value);
    }
    if (value.present) {
      map['value'] = Variable<String>(value.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SettingsCompanion(')
          ..write('key: $key, ')
          ..write('value: $value, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $RoastersTable roasters = $RoastersTable(this);
  late final $BeansTable beans = $BeansTable(this);
  late final $BeanCountriesTable beanCountries = $BeanCountriesTable(this);
  late final $BeanVarietiesTable beanVarieties = $BeanVarietiesTable(this);
  late final $BeanRoasterNotesTable beanRoasterNotes = $BeanRoasterNotesTable(
    this,
  );
  late final $BagsTable bags = $BagsTable(this);
  late final $FreezePeriodsTable freezePeriods = $FreezePeriodsTable(this);
  late final $VenuesTable venues = $VenuesTable(this);
  late final $MethodDefinitionsTable methodDefinitions =
      $MethodDefinitionsTable(this);
  late final $GearTable gear = $GearTable(this);
  late final $CupsTable cups = $CupsTable(this);
  late final $StockMovementsTable stockMovements = $StockMovementsTable(this);
  late final $RecipesTable recipes = $RecipesTable(this);
  late final $CupFlavoursTable cupFlavours = $CupFlavoursTable(this);
  late final $SuggestionsTable suggestions = $SuggestionsTable(this);
  late final $SettingsTable settings = $SettingsTable(this);
  late final Index beansRoaster = Index(
    'beans_roaster',
    'CREATE INDEX beans_roaster ON beans (roaster_id)',
  );
  late final Index bagsBean = Index(
    'bags_bean',
    'CREATE INDEX bags_bean ON bags (bean_id)',
  );
  late final Index freezePeriodsBag = Index(
    'freeze_periods_bag',
    'CREATE INDEX freeze_periods_bag ON freeze_periods (bag_id)',
  );
  late final Index stockMovementsBag = Index(
    'stock_movements_bag',
    'CREATE INDEX stock_movements_bag ON stock_movements (bag_id)',
  );
  late final Index stockMovementsCup = Index(
    'stock_movements_cup',
    'CREATE INDEX stock_movements_cup ON stock_movements (cup_id)',
  );
  late final Index recipesMethod = Index(
    'recipes_method',
    'CREATE INDEX recipes_method ON recipes (method_id)',
  );
  late final Index cupsBagBrewed = Index(
    'cups_bag_brewed',
    'CREATE INDEX cups_bag_brewed ON cups (bag_id, brewed_at)',
  );
  late final Index cupsBrewed = Index(
    'cups_brewed',
    'CREATE INDEX cups_brewed ON cups (brewed_at)',
  );
  late final Index suggestionsBagMethod = Index(
    'suggestions_bag_method',
    'CREATE INDEX suggestions_bag_method ON suggestions (bag_id, method_id)',
  );
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    roasters,
    beans,
    beanCountries,
    beanVarieties,
    beanRoasterNotes,
    bags,
    freezePeriods,
    venues,
    methodDefinitions,
    gear,
    cups,
    stockMovements,
    recipes,
    cupFlavours,
    suggestions,
    settings,
    beansRoaster,
    bagsBean,
    freezePeriodsBag,
    stockMovementsBag,
    stockMovementsCup,
    recipesMethod,
    cupsBagBrewed,
    cupsBrewed,
    suggestionsBagMethod,
  ];
  @override
  StreamQueryUpdateRules get streamUpdateRules => const StreamQueryUpdateRules([
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'beans',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('bean_countries', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'beans',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('bean_varieties', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'beans',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('bean_roaster_notes', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'cups',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('cup_flavours', kind: UpdateKind.delete)],
    ),
  ]);
  @override
  DriftDatabaseOptions get options =>
      const DriftDatabaseOptions(storeDateTimeAsText: true);
}

typedef $$RoastersTableCreateCompanionBuilder = RoastersCompanion Function({
  Value<String> id,
  Value<String?> ownerId,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  Value<DateTime?> deletedAt,
  required String name,
  Value<String?> country,
  Value<String?> city,
  Value<int> rowid,
});
typedef $$RoastersTableUpdateCompanionBuilder = RoastersCompanion Function({
  Value<String> id,
  Value<String?> ownerId,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  Value<DateTime?> deletedAt,
  Value<String> name,
  Value<String?> country,
  Value<String?> city,
  Value<int> rowid,
});

final class $$RoastersTableReferences
    extends BaseReferences<_$AppDatabase, $RoastersTable, Roaster> {
  $$RoastersTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$BeansTable, List<Bean>> _beansRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.beans,
    aliasName: 'roasters__id__beans__roaster_id',
  );

  $$BeansTableProcessedTableManager get beansRefs {
    final manager = $$BeansTableTableManager(
      $_db,
      $_db.beans,
    ).filter((f) => f.roasterId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_beansRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$RoastersTableFilterComposer
    extends Composer<_$AppDatabase, $RoastersTable> {
  $$RoastersTableFilterComposer({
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

  ColumnFilters<String> get ownerId => $composableBuilder(
    column: $table.ownerId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get country => $composableBuilder(
    column: $table.country,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get city => $composableBuilder(
    column: $table.city,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> beansRefs(
    Expression<bool> Function($$BeansTableFilterComposer f) f,
  ) {
    final $$BeansTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.beans,
      getReferencedColumn: (t) => t.roasterId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BeansTableFilterComposer(
            $db: $db,
            $table: $db.beans,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$RoastersTableOrderingComposer
    extends Composer<_$AppDatabase, $RoastersTable> {
  $$RoastersTableOrderingComposer({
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

  ColumnOrderings<String> get ownerId => $composableBuilder(
    column: $table.ownerId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get country => $composableBuilder(
    column: $table.country,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get city => $composableBuilder(
    column: $table.city,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$RoastersTableAnnotationComposer
    extends Composer<_$AppDatabase, $RoastersTable> {
  $$RoastersTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get ownerId =>
      $composableBuilder(column: $table.ownerId, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get country =>
      $composableBuilder(column: $table.country, builder: (column) => column);

  GeneratedColumn<String> get city =>
      $composableBuilder(column: $table.city, builder: (column) => column);

  Expression<T> beansRefs<T extends Object>(
    Expression<T> Function($$BeansTableAnnotationComposer a) f,
  ) {
    final $$BeansTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.beans,
      getReferencedColumn: (t) => t.roasterId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BeansTableAnnotationComposer(
            $db: $db,
            $table: $db.beans,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$RoastersTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $RoastersTable,
          Roaster,
          $$RoastersTableFilterComposer,
          $$RoastersTableOrderingComposer,
          $$RoastersTableAnnotationComposer,
          $$RoastersTableCreateCompanionBuilder,
          $$RoastersTableUpdateCompanionBuilder,
          (Roaster, $$RoastersTableReferences),
          Roaster,
          PrefetchHooks Function({bool beansRefs})
        > {
  $$RoastersTableTableManager(_$AppDatabase db, $RoastersTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$RoastersTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$RoastersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$RoastersTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String?> ownerId = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String?> country = const Value.absent(),
                Value<String?> city = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => RoastersCompanion(
                id: id,
                ownerId: ownerId,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                name: name,
                country: country,
                city: city,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String?> ownerId = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                required String name,
                Value<String?> country = const Value.absent(),
                Value<String?> city = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => RoastersCompanion.insert(
                id: id,
                ownerId: ownerId,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                name: name,
                country: country,
                city: city,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$RoastersTable, Roaster>(table),
                  $$RoastersTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({beansRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [if (beansRefs) db.beans],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (beansRefs)
                    await $_getPrefetchedDataByColumns<
                      Roaster,
                      $RoastersTable,
                      Bean,
                      $BeansTable
                    >(
                      currentTable: table,
                      referencedTable: $$RoastersTableReferences
                          ._beansRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$RoastersTableReferences(db, table, p0).beansRefs,
                      currentColumn: 'id',
                      referencedColumn: 'roaster_id',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$RoastersTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $RoastersTable,
      Roaster,
      $$RoastersTableFilterComposer,
      $$RoastersTableOrderingComposer,
      $$RoastersTableAnnotationComposer,
      $$RoastersTableCreateCompanionBuilder,
      $$RoastersTableUpdateCompanionBuilder,
      (Roaster, $$RoastersTableReferences),
      Roaster,
      PrefetchHooks Function({bool beansRefs})
    >;
typedef $$BeansTableCreateCompanionBuilder = BeansCompanion Function({
  Value<String> id,
  Value<String?> ownerId,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  Value<DateTime?> deletedAt,
  required String roasterId,
  required String name,
  Value<String?> region,
  Value<String?> farm,
  Value<String?> process,
  Value<RoastIntent?> roastIntent,
  Value<int?> roastStep,
  Value<int?> agtron,
  Value<bool> decaf,
  Value<String?> decafMethod,
  Value<bool> staple,
  Value<int> lowStockDoses,
  Value<String?> extraJson,
  Value<int> rowid,
});
typedef $$BeansTableUpdateCompanionBuilder = BeansCompanion Function({
  Value<String> id,
  Value<String?> ownerId,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  Value<DateTime?> deletedAt,
  Value<String> roasterId,
  Value<String> name,
  Value<String?> region,
  Value<String?> farm,
  Value<String?> process,
  Value<RoastIntent?> roastIntent,
  Value<int?> roastStep,
  Value<int?> agtron,
  Value<bool> decaf,
  Value<String?> decafMethod,
  Value<bool> staple,
  Value<int> lowStockDoses,
  Value<String?> extraJson,
  Value<int> rowid,
});

final class $$BeansTableReferences
    extends BaseReferences<_$AppDatabase, $BeansTable, Bean> {
  $$BeansTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $RoastersTable _roasterIdTable(_$AppDatabase db) =>
      db.roasters.createAlias('beans__roaster_id__roasters__id');

  $$RoastersTableProcessedTableManager get roasterId {
    final $_column = $_itemColumn<String>('roaster_id')!;

    final manager = $$RoastersTableTableManager(
      $_db,
      $_db.roasters,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_roasterIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$BeanCountriesTable, List<BeanCountry>>
  _beanCountriesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.beanCountries,
    aliasName: 'beans__id__bean_countries__bean_id',
  );

  $$BeanCountriesTableProcessedTableManager get beanCountriesRefs {
    final manager = $$BeanCountriesTableTableManager(
      $_db,
      $_db.beanCountries,
    ).filter((f) => f.beanId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_beanCountriesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$BeanVarietiesTable, List<BeanVariety>>
  _beanVarietiesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.beanVarieties,
    aliasName: 'beans__id__bean_varieties__bean_id',
  );

  $$BeanVarietiesTableProcessedTableManager get beanVarietiesRefs {
    final manager = $$BeanVarietiesTableTableManager(
      $_db,
      $_db.beanVarieties,
    ).filter((f) => f.beanId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_beanVarietiesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$BeanRoasterNotesTable, List<BeanRoasterNote>>
  _beanRoasterNotesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.beanRoasterNotes,
    aliasName: 'beans__id__bean_roaster_notes__bean_id',
  );

  $$BeanRoasterNotesTableProcessedTableManager get beanRoasterNotesRefs {
    final manager = $$BeanRoasterNotesTableTableManager(
      $_db,
      $_db.beanRoasterNotes,
    ).filter((f) => f.beanId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _beanRoasterNotesRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$BagsTable, List<Bag>> _bagsRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.bags,
    aliasName: 'beans__id__bags__bean_id',
  );

  $$BagsTableProcessedTableManager get bagsRefs {
    final manager = $$BagsTableTableManager(
      $_db,
      $_db.bags,
    ).filter((f) => f.beanId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_bagsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$CupsTable, List<Cup>> _cupsRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.cups,
    aliasName: 'beans__id__cups__bean_id',
  );

  $$CupsTableProcessedTableManager get cupsRefs {
    final manager = $$CupsTableTableManager(
      $_db,
      $_db.cups,
    ).filter((f) => f.beanId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_cupsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$BeansTableFilterComposer extends Composer<_$AppDatabase, $BeansTable> {
  $$BeansTableFilterComposer({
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

  ColumnFilters<String> get ownerId => $composableBuilder(
    column: $table.ownerId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get region => $composableBuilder(
    column: $table.region,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get farm => $composableBuilder(
    column: $table.farm,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get process => $composableBuilder(
    column: $table.process,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<RoastIntent?, RoastIntent, String>
  get roastIntent => $composableBuilder(
    column: $table.roastIntent,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<int> get roastStep => $composableBuilder(
    column: $table.roastStep,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get agtron => $composableBuilder(
    column: $table.agtron,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get decaf => $composableBuilder(
    column: $table.decaf,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get decafMethod => $composableBuilder(
    column: $table.decafMethod,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get staple => $composableBuilder(
    column: $table.staple,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get lowStockDoses => $composableBuilder(
    column: $table.lowStockDoses,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get extraJson => $composableBuilder(
    column: $table.extraJson,
    builder: (column) => ColumnFilters(column),
  );

  $$RoastersTableFilterComposer get roasterId {
    final $$RoastersTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.roasterId,
      referencedTable: $db.roasters,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RoastersTableFilterComposer(
            $db: $db,
            $table: $db.roasters,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> beanCountriesRefs(
    Expression<bool> Function($$BeanCountriesTableFilterComposer f) f,
  ) {
    final $$BeanCountriesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.beanCountries,
      getReferencedColumn: (t) => t.beanId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BeanCountriesTableFilterComposer(
            $db: $db,
            $table: $db.beanCountries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> beanVarietiesRefs(
    Expression<bool> Function($$BeanVarietiesTableFilterComposer f) f,
  ) {
    final $$BeanVarietiesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.beanVarieties,
      getReferencedColumn: (t) => t.beanId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BeanVarietiesTableFilterComposer(
            $db: $db,
            $table: $db.beanVarieties,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> beanRoasterNotesRefs(
    Expression<bool> Function($$BeanRoasterNotesTableFilterComposer f) f,
  ) {
    final $$BeanRoasterNotesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.beanRoasterNotes,
      getReferencedColumn: (t) => t.beanId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BeanRoasterNotesTableFilterComposer(
            $db: $db,
            $table: $db.beanRoasterNotes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> bagsRefs(
    Expression<bool> Function($$BagsTableFilterComposer f) f,
  ) {
    final $$BagsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.bags,
      getReferencedColumn: (t) => t.beanId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BagsTableFilterComposer(
            $db: $db,
            $table: $db.bags,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> cupsRefs(
    Expression<bool> Function($$CupsTableFilterComposer f) f,
  ) {
    final $$CupsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.cups,
      getReferencedColumn: (t) => t.beanId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CupsTableFilterComposer(
            $db: $db,
            $table: $db.cups,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$BeansTableOrderingComposer
    extends Composer<_$AppDatabase, $BeansTable> {
  $$BeansTableOrderingComposer({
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

  ColumnOrderings<String> get ownerId => $composableBuilder(
    column: $table.ownerId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get region => $composableBuilder(
    column: $table.region,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get farm => $composableBuilder(
    column: $table.farm,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get process => $composableBuilder(
    column: $table.process,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get roastIntent => $composableBuilder(
    column: $table.roastIntent,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get roastStep => $composableBuilder(
    column: $table.roastStep,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get agtron => $composableBuilder(
    column: $table.agtron,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get decaf => $composableBuilder(
    column: $table.decaf,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get decafMethod => $composableBuilder(
    column: $table.decafMethod,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get staple => $composableBuilder(
    column: $table.staple,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get lowStockDoses => $composableBuilder(
    column: $table.lowStockDoses,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get extraJson => $composableBuilder(
    column: $table.extraJson,
    builder: (column) => ColumnOrderings(column),
  );

  $$RoastersTableOrderingComposer get roasterId {
    final $$RoastersTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.roasterId,
      referencedTable: $db.roasters,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RoastersTableOrderingComposer(
            $db: $db,
            $table: $db.roasters,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$BeansTableAnnotationComposer
    extends Composer<_$AppDatabase, $BeansTable> {
  $$BeansTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get ownerId =>
      $composableBuilder(column: $table.ownerId, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get region =>
      $composableBuilder(column: $table.region, builder: (column) => column);

  GeneratedColumn<String> get farm =>
      $composableBuilder(column: $table.farm, builder: (column) => column);

  GeneratedColumn<String> get process =>
      $composableBuilder(column: $table.process, builder: (column) => column);

  GeneratedColumnWithTypeConverter<RoastIntent?, String> get roastIntent =>
      $composableBuilder(
        column: $table.roastIntent,
        builder: (column) => column,
      );

  GeneratedColumn<int> get roastStep =>
      $composableBuilder(column: $table.roastStep, builder: (column) => column);

  GeneratedColumn<int> get agtron =>
      $composableBuilder(column: $table.agtron, builder: (column) => column);

  GeneratedColumn<bool> get decaf =>
      $composableBuilder(column: $table.decaf, builder: (column) => column);

  GeneratedColumn<String> get decafMethod => $composableBuilder(
    column: $table.decafMethod,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get staple =>
      $composableBuilder(column: $table.staple, builder: (column) => column);

  GeneratedColumn<int> get lowStockDoses => $composableBuilder(
    column: $table.lowStockDoses,
    builder: (column) => column,
  );

  GeneratedColumn<String> get extraJson =>
      $composableBuilder(column: $table.extraJson, builder: (column) => column);

  $$RoastersTableAnnotationComposer get roasterId {
    final $$RoastersTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.roasterId,
      referencedTable: $db.roasters,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RoastersTableAnnotationComposer(
            $db: $db,
            $table: $db.roasters,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> beanCountriesRefs<T extends Object>(
    Expression<T> Function($$BeanCountriesTableAnnotationComposer a) f,
  ) {
    final $$BeanCountriesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.beanCountries,
      getReferencedColumn: (t) => t.beanId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BeanCountriesTableAnnotationComposer(
            $db: $db,
            $table: $db.beanCountries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> beanVarietiesRefs<T extends Object>(
    Expression<T> Function($$BeanVarietiesTableAnnotationComposer a) f,
  ) {
    final $$BeanVarietiesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.beanVarieties,
      getReferencedColumn: (t) => t.beanId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BeanVarietiesTableAnnotationComposer(
            $db: $db,
            $table: $db.beanVarieties,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> beanRoasterNotesRefs<T extends Object>(
    Expression<T> Function($$BeanRoasterNotesTableAnnotationComposer a) f,
  ) {
    final $$BeanRoasterNotesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.beanRoasterNotes,
      getReferencedColumn: (t) => t.beanId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BeanRoasterNotesTableAnnotationComposer(
            $db: $db,
            $table: $db.beanRoasterNotes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> bagsRefs<T extends Object>(
    Expression<T> Function($$BagsTableAnnotationComposer a) f,
  ) {
    final $$BagsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.bags,
      getReferencedColumn: (t) => t.beanId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BagsTableAnnotationComposer(
            $db: $db,
            $table: $db.bags,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> cupsRefs<T extends Object>(
    Expression<T> Function($$CupsTableAnnotationComposer a) f,
  ) {
    final $$CupsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.cups,
      getReferencedColumn: (t) => t.beanId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CupsTableAnnotationComposer(
            $db: $db,
            $table: $db.cups,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$BeansTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $BeansTable,
          Bean,
          $$BeansTableFilterComposer,
          $$BeansTableOrderingComposer,
          $$BeansTableAnnotationComposer,
          $$BeansTableCreateCompanionBuilder,
          $$BeansTableUpdateCompanionBuilder,
          (Bean, $$BeansTableReferences),
          Bean,
          PrefetchHooks Function({
            bool roasterId,
            bool beanCountriesRefs,
            bool beanVarietiesRefs,
            bool beanRoasterNotesRefs,
            bool bagsRefs,
            bool cupsRefs,
          })
        > {
  $$BeansTableTableManager(_$AppDatabase db, $BeansTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$BeansTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$BeansTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$BeansTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String?> ownerId = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<String> roasterId = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String?> region = const Value.absent(),
                Value<String?> farm = const Value.absent(),
                Value<String?> process = const Value.absent(),
                Value<RoastIntent?> roastIntent = const Value.absent(),
                Value<int?> roastStep = const Value.absent(),
                Value<int?> agtron = const Value.absent(),
                Value<bool> decaf = const Value.absent(),
                Value<String?> decafMethod = const Value.absent(),
                Value<bool> staple = const Value.absent(),
                Value<int> lowStockDoses = const Value.absent(),
                Value<String?> extraJson = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => BeansCompanion(
                id: id,
                ownerId: ownerId,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                roasterId: roasterId,
                name: name,
                region: region,
                farm: farm,
                process: process,
                roastIntent: roastIntent,
                roastStep: roastStep,
                agtron: agtron,
                decaf: decaf,
                decafMethod: decafMethod,
                staple: staple,
                lowStockDoses: lowStockDoses,
                extraJson: extraJson,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String?> ownerId = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                required String roasterId,
                required String name,
                Value<String?> region = const Value.absent(),
                Value<String?> farm = const Value.absent(),
                Value<String?> process = const Value.absent(),
                Value<RoastIntent?> roastIntent = const Value.absent(),
                Value<int?> roastStep = const Value.absent(),
                Value<int?> agtron = const Value.absent(),
                Value<bool> decaf = const Value.absent(),
                Value<String?> decafMethod = const Value.absent(),
                Value<bool> staple = const Value.absent(),
                Value<int> lowStockDoses = const Value.absent(),
                Value<String?> extraJson = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => BeansCompanion.insert(
                id: id,
                ownerId: ownerId,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                roasterId: roasterId,
                name: name,
                region: region,
                farm: farm,
                process: process,
                roastIntent: roastIntent,
                roastStep: roastStep,
                agtron: agtron,
                decaf: decaf,
                decafMethod: decafMethod,
                staple: staple,
                lowStockDoses: lowStockDoses,
                extraJson: extraJson,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$BeansTable, Bean>(table),
                  $$BeansTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                roasterId = false,
                beanCountriesRefs = false,
                beanVarietiesRefs = false,
                beanRoasterNotesRefs = false,
                bagsRefs = false,
                cupsRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (beanCountriesRefs) db.beanCountries,
                    if (beanVarietiesRefs) db.beanVarieties,
                    if (beanRoasterNotesRefs) db.beanRoasterNotes,
                    if (bagsRefs) db.bags,
                    if (cupsRefs) db.cups,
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
                        if (roasterId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.roasterId,
                            referencedTable: $$BeansTableReferences
                                ._roasterIdTable(db),
                            referencedColumn: $$BeansTableReferences
                                ._roasterIdTable(db)
                                .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (beanCountriesRefs)
                        await $_getPrefetchedDataByColumns<
                          Bean,
                          $BeansTable,
                          BeanCountry,
                          $BeanCountriesTable
                        >(
                          currentTable: table,
                          referencedTable: $$BeansTableReferences
                              ._beanCountriesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$BeansTableReferences(
                                db,
                                table,
                                p0,
                              ).beanCountriesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'bean_id',
                          typedResults: items,
                        ),
                      if (beanVarietiesRefs)
                        await $_getPrefetchedDataByColumns<
                          Bean,
                          $BeansTable,
                          BeanVariety,
                          $BeanVarietiesTable
                        >(
                          currentTable: table,
                          referencedTable: $$BeansTableReferences
                              ._beanVarietiesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$BeansTableReferences(
                                db,
                                table,
                                p0,
                              ).beanVarietiesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'bean_id',
                          typedResults: items,
                        ),
                      if (beanRoasterNotesRefs)
                        await $_getPrefetchedDataByColumns<
                          Bean,
                          $BeansTable,
                          BeanRoasterNote,
                          $BeanRoasterNotesTable
                        >(
                          currentTable: table,
                          referencedTable: $$BeansTableReferences
                              ._beanRoasterNotesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$BeansTableReferences(
                                db,
                                table,
                                p0,
                              ).beanRoasterNotesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'bean_id',
                          typedResults: items,
                        ),
                      if (bagsRefs)
                        await $_getPrefetchedDataByColumns<
                          Bean,
                          $BeansTable,
                          Bag,
                          $BagsTable
                        >(
                          currentTable: table,
                          referencedTable: $$BeansTableReferences
                              ._bagsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$BeansTableReferences(db, table, p0).bagsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'bean_id',
                          typedResults: items,
                        ),
                      if (cupsRefs)
                        await $_getPrefetchedDataByColumns<
                          Bean,
                          $BeansTable,
                          Cup,
                          $CupsTable
                        >(
                          currentTable: table,
                          referencedTable: $$BeansTableReferences
                              ._cupsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$BeansTableReferences(db, table, p0).cupsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'bean_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$BeansTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $BeansTable,
      Bean,
      $$BeansTableFilterComposer,
      $$BeansTableOrderingComposer,
      $$BeansTableAnnotationComposer,
      $$BeansTableCreateCompanionBuilder,
      $$BeansTableUpdateCompanionBuilder,
      (Bean, $$BeansTableReferences),
      Bean,
      PrefetchHooks Function({
        bool roasterId,
        bool beanCountriesRefs,
        bool beanVarietiesRefs,
        bool beanRoasterNotesRefs,
        bool bagsRefs,
        bool cupsRefs,
      })
    >;
typedef $$BeanCountriesTableCreateCompanionBuilder =
    BeanCountriesCompanion Function({
      required String beanId,
      required String code,
      Value<int> rowid,
    });
typedef $$BeanCountriesTableUpdateCompanionBuilder =
    BeanCountriesCompanion Function({
      Value<String> beanId,
      Value<String> code,
      Value<int> rowid,
    });

final class $$BeanCountriesTableReferences
    extends BaseReferences<_$AppDatabase, $BeanCountriesTable, BeanCountry> {
  $$BeanCountriesTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $BeansTable _beanIdTable(_$AppDatabase db) =>
      db.beans.createAlias('bean_countries__bean_id__beans__id');

  $$BeansTableProcessedTableManager get beanId {
    final $_column = $_itemColumn<String>('bean_id')!;

    final manager = $$BeansTableTableManager(
      $_db,
      $_db.beans,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_beanIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$BeanCountriesTableFilterComposer
    extends Composer<_$AppDatabase, $BeanCountriesTable> {
  $$BeanCountriesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get code => $composableBuilder(
    column: $table.code,
    builder: (column) => ColumnFilters(column),
  );

  $$BeansTableFilterComposer get beanId {
    final $$BeansTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.beanId,
      referencedTable: $db.beans,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BeansTableFilterComposer(
            $db: $db,
            $table: $db.beans,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$BeanCountriesTableOrderingComposer
    extends Composer<_$AppDatabase, $BeanCountriesTable> {
  $$BeanCountriesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get code => $composableBuilder(
    column: $table.code,
    builder: (column) => ColumnOrderings(column),
  );

  $$BeansTableOrderingComposer get beanId {
    final $$BeansTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.beanId,
      referencedTable: $db.beans,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BeansTableOrderingComposer(
            $db: $db,
            $table: $db.beans,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$BeanCountriesTableAnnotationComposer
    extends Composer<_$AppDatabase, $BeanCountriesTable> {
  $$BeanCountriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get code =>
      $composableBuilder(column: $table.code, builder: (column) => column);

  $$BeansTableAnnotationComposer get beanId {
    final $$BeansTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.beanId,
      referencedTable: $db.beans,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BeansTableAnnotationComposer(
            $db: $db,
            $table: $db.beans,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$BeanCountriesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $BeanCountriesTable,
          BeanCountry,
          $$BeanCountriesTableFilterComposer,
          $$BeanCountriesTableOrderingComposer,
          $$BeanCountriesTableAnnotationComposer,
          $$BeanCountriesTableCreateCompanionBuilder,
          $$BeanCountriesTableUpdateCompanionBuilder,
          (BeanCountry, $$BeanCountriesTableReferences),
          BeanCountry,
          PrefetchHooks Function({bool beanId})
        > {
  $$BeanCountriesTableTableManager(_$AppDatabase db, $BeanCountriesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$BeanCountriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$BeanCountriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$BeanCountriesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> beanId = const Value.absent(),
                Value<String> code = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => BeanCountriesCompanion(
                beanId: beanId,
                code: code,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String beanId,
                required String code,
                Value<int> rowid = const Value.absent(),
              }) => BeanCountriesCompanion.insert(
                beanId: beanId,
                code: code,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$BeanCountriesTable, BeanCountry>(table),
                  $$BeanCountriesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({beanId = false}) {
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
                    if (beanId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.beanId,
                        referencedTable: $$BeanCountriesTableReferences
                            ._beanIdTable(db),
                        referencedColumn: $$BeanCountriesTableReferences
                            ._beanIdTable(db)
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

typedef $$BeanCountriesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $BeanCountriesTable,
      BeanCountry,
      $$BeanCountriesTableFilterComposer,
      $$BeanCountriesTableOrderingComposer,
      $$BeanCountriesTableAnnotationComposer,
      $$BeanCountriesTableCreateCompanionBuilder,
      $$BeanCountriesTableUpdateCompanionBuilder,
      (BeanCountry, $$BeanCountriesTableReferences),
      BeanCountry,
      PrefetchHooks Function({bool beanId})
    >;
typedef $$BeanVarietiesTableCreateCompanionBuilder =
    BeanVarietiesCompanion Function({
      required String beanId,
      required String code,
      Value<int> rowid,
    });
typedef $$BeanVarietiesTableUpdateCompanionBuilder =
    BeanVarietiesCompanion Function({
      Value<String> beanId,
      Value<String> code,
      Value<int> rowid,
    });

final class $$BeanVarietiesTableReferences
    extends BaseReferences<_$AppDatabase, $BeanVarietiesTable, BeanVariety> {
  $$BeanVarietiesTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $BeansTable _beanIdTable(_$AppDatabase db) =>
      db.beans.createAlias('bean_varieties__bean_id__beans__id');

  $$BeansTableProcessedTableManager get beanId {
    final $_column = $_itemColumn<String>('bean_id')!;

    final manager = $$BeansTableTableManager(
      $_db,
      $_db.beans,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_beanIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$BeanVarietiesTableFilterComposer
    extends Composer<_$AppDatabase, $BeanVarietiesTable> {
  $$BeanVarietiesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get code => $composableBuilder(
    column: $table.code,
    builder: (column) => ColumnFilters(column),
  );

  $$BeansTableFilterComposer get beanId {
    final $$BeansTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.beanId,
      referencedTable: $db.beans,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BeansTableFilterComposer(
            $db: $db,
            $table: $db.beans,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$BeanVarietiesTableOrderingComposer
    extends Composer<_$AppDatabase, $BeanVarietiesTable> {
  $$BeanVarietiesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get code => $composableBuilder(
    column: $table.code,
    builder: (column) => ColumnOrderings(column),
  );

  $$BeansTableOrderingComposer get beanId {
    final $$BeansTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.beanId,
      referencedTable: $db.beans,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BeansTableOrderingComposer(
            $db: $db,
            $table: $db.beans,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$BeanVarietiesTableAnnotationComposer
    extends Composer<_$AppDatabase, $BeanVarietiesTable> {
  $$BeanVarietiesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get code =>
      $composableBuilder(column: $table.code, builder: (column) => column);

  $$BeansTableAnnotationComposer get beanId {
    final $$BeansTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.beanId,
      referencedTable: $db.beans,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BeansTableAnnotationComposer(
            $db: $db,
            $table: $db.beans,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$BeanVarietiesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $BeanVarietiesTable,
          BeanVariety,
          $$BeanVarietiesTableFilterComposer,
          $$BeanVarietiesTableOrderingComposer,
          $$BeanVarietiesTableAnnotationComposer,
          $$BeanVarietiesTableCreateCompanionBuilder,
          $$BeanVarietiesTableUpdateCompanionBuilder,
          (BeanVariety, $$BeanVarietiesTableReferences),
          BeanVariety,
          PrefetchHooks Function({bool beanId})
        > {
  $$BeanVarietiesTableTableManager(_$AppDatabase db, $BeanVarietiesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$BeanVarietiesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$BeanVarietiesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$BeanVarietiesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> beanId = const Value.absent(),
                Value<String> code = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => BeanVarietiesCompanion(
                beanId: beanId,
                code: code,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String beanId,
                required String code,
                Value<int> rowid = const Value.absent(),
              }) => BeanVarietiesCompanion.insert(
                beanId: beanId,
                code: code,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$BeanVarietiesTable, BeanVariety>(table),
                  $$BeanVarietiesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({beanId = false}) {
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
                    if (beanId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.beanId,
                        referencedTable: $$BeanVarietiesTableReferences
                            ._beanIdTable(db),
                        referencedColumn: $$BeanVarietiesTableReferences
                            ._beanIdTable(db)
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

typedef $$BeanVarietiesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $BeanVarietiesTable,
      BeanVariety,
      $$BeanVarietiesTableFilterComposer,
      $$BeanVarietiesTableOrderingComposer,
      $$BeanVarietiesTableAnnotationComposer,
      $$BeanVarietiesTableCreateCompanionBuilder,
      $$BeanVarietiesTableUpdateCompanionBuilder,
      (BeanVariety, $$BeanVarietiesTableReferences),
      BeanVariety,
      PrefetchHooks Function({bool beanId})
    >;
typedef $$BeanRoasterNotesTableCreateCompanionBuilder =
    BeanRoasterNotesCompanion Function({
      required String beanId,
      required String flavour,
      Value<int> rowid,
    });
typedef $$BeanRoasterNotesTableUpdateCompanionBuilder =
    BeanRoasterNotesCompanion Function({
      Value<String> beanId,
      Value<String> flavour,
      Value<int> rowid,
    });

final class $$BeanRoasterNotesTableReferences
    extends
        BaseReferences<_$AppDatabase, $BeanRoasterNotesTable, BeanRoasterNote> {
  $$BeanRoasterNotesTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $BeansTable _beanIdTable(_$AppDatabase db) =>
      db.beans.createAlias('bean_roaster_notes__bean_id__beans__id');

  $$BeansTableProcessedTableManager get beanId {
    final $_column = $_itemColumn<String>('bean_id')!;

    final manager = $$BeansTableTableManager(
      $_db,
      $_db.beans,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_beanIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$BeanRoasterNotesTableFilterComposer
    extends Composer<_$AppDatabase, $BeanRoasterNotesTable> {
  $$BeanRoasterNotesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get flavour => $composableBuilder(
    column: $table.flavour,
    builder: (column) => ColumnFilters(column),
  );

  $$BeansTableFilterComposer get beanId {
    final $$BeansTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.beanId,
      referencedTable: $db.beans,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BeansTableFilterComposer(
            $db: $db,
            $table: $db.beans,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$BeanRoasterNotesTableOrderingComposer
    extends Composer<_$AppDatabase, $BeanRoasterNotesTable> {
  $$BeanRoasterNotesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get flavour => $composableBuilder(
    column: $table.flavour,
    builder: (column) => ColumnOrderings(column),
  );

  $$BeansTableOrderingComposer get beanId {
    final $$BeansTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.beanId,
      referencedTable: $db.beans,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BeansTableOrderingComposer(
            $db: $db,
            $table: $db.beans,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$BeanRoasterNotesTableAnnotationComposer
    extends Composer<_$AppDatabase, $BeanRoasterNotesTable> {
  $$BeanRoasterNotesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get flavour =>
      $composableBuilder(column: $table.flavour, builder: (column) => column);

  $$BeansTableAnnotationComposer get beanId {
    final $$BeansTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.beanId,
      referencedTable: $db.beans,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BeansTableAnnotationComposer(
            $db: $db,
            $table: $db.beans,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$BeanRoasterNotesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $BeanRoasterNotesTable,
          BeanRoasterNote,
          $$BeanRoasterNotesTableFilterComposer,
          $$BeanRoasterNotesTableOrderingComposer,
          $$BeanRoasterNotesTableAnnotationComposer,
          $$BeanRoasterNotesTableCreateCompanionBuilder,
          $$BeanRoasterNotesTableUpdateCompanionBuilder,
          (BeanRoasterNote, $$BeanRoasterNotesTableReferences),
          BeanRoasterNote,
          PrefetchHooks Function({bool beanId})
        > {
  $$BeanRoasterNotesTableTableManager(
    _$AppDatabase db,
    $BeanRoasterNotesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$BeanRoasterNotesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$BeanRoasterNotesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$BeanRoasterNotesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> beanId = const Value.absent(),
                Value<String> flavour = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => BeanRoasterNotesCompanion(
                beanId: beanId,
                flavour: flavour,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String beanId,
                required String flavour,
                Value<int> rowid = const Value.absent(),
              }) => BeanRoasterNotesCompanion.insert(
                beanId: beanId,
                flavour: flavour,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$BeanRoasterNotesTable, BeanRoasterNote>(table),
                  $$BeanRoasterNotesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({beanId = false}) {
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
                    if (beanId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.beanId,
                        referencedTable: $$BeanRoasterNotesTableReferences
                            ._beanIdTable(db),
                        referencedColumn: $$BeanRoasterNotesTableReferences
                            ._beanIdTable(db)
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

typedef $$BeanRoasterNotesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $BeanRoasterNotesTable,
      BeanRoasterNote,
      $$BeanRoasterNotesTableFilterComposer,
      $$BeanRoasterNotesTableOrderingComposer,
      $$BeanRoasterNotesTableAnnotationComposer,
      $$BeanRoasterNotesTableCreateCompanionBuilder,
      $$BeanRoasterNotesTableUpdateCompanionBuilder,
      (BeanRoasterNote, $$BeanRoasterNotesTableReferences),
      BeanRoasterNote,
      PrefetchHooks Function({bool beanId})
    >;
typedef $$BagsTableCreateCompanionBuilder = BagsCompanion Function({
  Value<String> id,
  Value<String?> ownerId,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  Value<DateTime?> deletedAt,
  required String beanId,
  Value<String?> parentBagId,
  required DateTime roastDate,
  required int initialWeightG,
  Value<BagStatus> status,
  Value<DateTime?> openedAt,
  Value<DateTime?> finishedAt,
  Value<int> rowid,
});
typedef $$BagsTableUpdateCompanionBuilder = BagsCompanion Function({
  Value<String> id,
  Value<String?> ownerId,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  Value<DateTime?> deletedAt,
  Value<String> beanId,
  Value<String?> parentBagId,
  Value<DateTime> roastDate,
  Value<int> initialWeightG,
  Value<BagStatus> status,
  Value<DateTime?> openedAt,
  Value<DateTime?> finishedAt,
  Value<int> rowid,
});

final class $$BagsTableReferences
    extends BaseReferences<_$AppDatabase, $BagsTable, Bag> {
  $$BagsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $BeansTable _beanIdTable(_$AppDatabase db) =>
      db.beans.createAlias('bags__bean_id__beans__id');

  $$BeansTableProcessedTableManager get beanId {
    final $_column = $_itemColumn<String>('bean_id')!;

    final manager = $$BeansTableTableManager(
      $_db,
      $_db.beans,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_beanIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $BagsTable _parentBagIdTable(_$AppDatabase db) =>
      db.bags.createAlias('bags__parent_bag_id__bags__id');

  $$BagsTableProcessedTableManager? get parentBagId {
    final $_column = $_itemColumn<String>('parent_bag_id');
    if ($_column == null) return null;
    final manager = $$BagsTableTableManager(
      $_db,
      $_db.bags,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_parentBagIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$FreezePeriodsTable, List<FreezePeriod>>
  _freezePeriodsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.freezePeriods,
    aliasName: 'bags__id__freeze_periods__bag_id',
  );

  $$FreezePeriodsTableProcessedTableManager get freezePeriodsRefs {
    final manager = $$FreezePeriodsTableTableManager(
      $_db,
      $_db.freezePeriods,
    ).filter((f) => f.bagId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_freezePeriodsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$CupsTable, List<Cup>> _cupsRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.cups,
    aliasName: 'bags__id__cups__bag_id',
  );

  $$CupsTableProcessedTableManager get cupsRefs {
    final manager = $$CupsTableTableManager(
      $_db,
      $_db.cups,
    ).filter((f) => f.bagId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_cupsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$StockMovementsTable, List<StockMovement>>
  _stockMovementsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.stockMovements,
    aliasName: 'bags__id__stock_movements__bag_id',
  );

  $$StockMovementsTableProcessedTableManager get stockMovementsRefs {
    final manager = $$StockMovementsTableTableManager(
      $_db,
      $_db.stockMovements,
    ).filter((f) => f.bagId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_stockMovementsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$SuggestionsTable, List<Suggestion>>
  _suggestionsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.suggestions,
    aliasName: 'bags__id__suggestions__bag_id',
  );

  $$SuggestionsTableProcessedTableManager get suggestionsRefs {
    final manager = $$SuggestionsTableTableManager(
      $_db,
      $_db.suggestions,
    ).filter((f) => f.bagId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_suggestionsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$BagsTableFilterComposer extends Composer<_$AppDatabase, $BagsTable> {
  $$BagsTableFilterComposer({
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

  ColumnFilters<String> get ownerId => $composableBuilder(
    column: $table.ownerId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get roastDate => $composableBuilder(
    column: $table.roastDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get initialWeightG => $composableBuilder(
    column: $table.initialWeightG,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<BagStatus, BagStatus, String> get status =>
      $composableBuilder(
        column: $table.status,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<DateTime> get openedAt => $composableBuilder(
    column: $table.openedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get finishedAt => $composableBuilder(
    column: $table.finishedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$BeansTableFilterComposer get beanId {
    final $$BeansTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.beanId,
      referencedTable: $db.beans,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BeansTableFilterComposer(
            $db: $db,
            $table: $db.beans,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$BagsTableFilterComposer get parentBagId {
    final $$BagsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.parentBagId,
      referencedTable: $db.bags,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BagsTableFilterComposer(
            $db: $db,
            $table: $db.bags,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> freezePeriodsRefs(
    Expression<bool> Function($$FreezePeriodsTableFilterComposer f) f,
  ) {
    final $$FreezePeriodsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.freezePeriods,
      getReferencedColumn: (t) => t.bagId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FreezePeriodsTableFilterComposer(
            $db: $db,
            $table: $db.freezePeriods,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> cupsRefs(
    Expression<bool> Function($$CupsTableFilterComposer f) f,
  ) {
    final $$CupsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.cups,
      getReferencedColumn: (t) => t.bagId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CupsTableFilterComposer(
            $db: $db,
            $table: $db.cups,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> stockMovementsRefs(
    Expression<bool> Function($$StockMovementsTableFilterComposer f) f,
  ) {
    final $$StockMovementsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.stockMovements,
      getReferencedColumn: (t) => t.bagId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StockMovementsTableFilterComposer(
            $db: $db,
            $table: $db.stockMovements,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> suggestionsRefs(
    Expression<bool> Function($$SuggestionsTableFilterComposer f) f,
  ) {
    final $$SuggestionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.suggestions,
      getReferencedColumn: (t) => t.bagId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SuggestionsTableFilterComposer(
            $db: $db,
            $table: $db.suggestions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$BagsTableOrderingComposer extends Composer<_$AppDatabase, $BagsTable> {
  $$BagsTableOrderingComposer({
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

  ColumnOrderings<String> get ownerId => $composableBuilder(
    column: $table.ownerId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get roastDate => $composableBuilder(
    column: $table.roastDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get initialWeightG => $composableBuilder(
    column: $table.initialWeightG,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get openedAt => $composableBuilder(
    column: $table.openedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get finishedAt => $composableBuilder(
    column: $table.finishedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$BeansTableOrderingComposer get beanId {
    final $$BeansTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.beanId,
      referencedTable: $db.beans,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BeansTableOrderingComposer(
            $db: $db,
            $table: $db.beans,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$BagsTableOrderingComposer get parentBagId {
    final $$BagsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.parentBagId,
      referencedTable: $db.bags,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BagsTableOrderingComposer(
            $db: $db,
            $table: $db.bags,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$BagsTableAnnotationComposer
    extends Composer<_$AppDatabase, $BagsTable> {
  $$BagsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get ownerId =>
      $composableBuilder(column: $table.ownerId, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get roastDate =>
      $composableBuilder(column: $table.roastDate, builder: (column) => column);

  GeneratedColumn<int> get initialWeightG => $composableBuilder(
    column: $table.initialWeightG,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<BagStatus, String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<DateTime> get openedAt =>
      $composableBuilder(column: $table.openedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get finishedAt => $composableBuilder(
    column: $table.finishedAt,
    builder: (column) => column,
  );

  $$BeansTableAnnotationComposer get beanId {
    final $$BeansTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.beanId,
      referencedTable: $db.beans,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BeansTableAnnotationComposer(
            $db: $db,
            $table: $db.beans,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$BagsTableAnnotationComposer get parentBagId {
    final $$BagsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.parentBagId,
      referencedTable: $db.bags,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BagsTableAnnotationComposer(
            $db: $db,
            $table: $db.bags,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> freezePeriodsRefs<T extends Object>(
    Expression<T> Function($$FreezePeriodsTableAnnotationComposer a) f,
  ) {
    final $$FreezePeriodsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.freezePeriods,
      getReferencedColumn: (t) => t.bagId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FreezePeriodsTableAnnotationComposer(
            $db: $db,
            $table: $db.freezePeriods,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> cupsRefs<T extends Object>(
    Expression<T> Function($$CupsTableAnnotationComposer a) f,
  ) {
    final $$CupsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.cups,
      getReferencedColumn: (t) => t.bagId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CupsTableAnnotationComposer(
            $db: $db,
            $table: $db.cups,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> stockMovementsRefs<T extends Object>(
    Expression<T> Function($$StockMovementsTableAnnotationComposer a) f,
  ) {
    final $$StockMovementsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.stockMovements,
      getReferencedColumn: (t) => t.bagId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StockMovementsTableAnnotationComposer(
            $db: $db,
            $table: $db.stockMovements,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> suggestionsRefs<T extends Object>(
    Expression<T> Function($$SuggestionsTableAnnotationComposer a) f,
  ) {
    final $$SuggestionsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.suggestions,
      getReferencedColumn: (t) => t.bagId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SuggestionsTableAnnotationComposer(
            $db: $db,
            $table: $db.suggestions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$BagsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $BagsTable,
          Bag,
          $$BagsTableFilterComposer,
          $$BagsTableOrderingComposer,
          $$BagsTableAnnotationComposer,
          $$BagsTableCreateCompanionBuilder,
          $$BagsTableUpdateCompanionBuilder,
          (Bag, $$BagsTableReferences),
          Bag,
          PrefetchHooks Function({
            bool beanId,
            bool parentBagId,
            bool freezePeriodsRefs,
            bool cupsRefs,
            bool stockMovementsRefs,
            bool suggestionsRefs,
          })
        > {
  $$BagsTableTableManager(_$AppDatabase db, $BagsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$BagsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$BagsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$BagsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String?> ownerId = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<String> beanId = const Value.absent(),
                Value<String?> parentBagId = const Value.absent(),
                Value<DateTime> roastDate = const Value.absent(),
                Value<int> initialWeightG = const Value.absent(),
                Value<BagStatus> status = const Value.absent(),
                Value<DateTime?> openedAt = const Value.absent(),
                Value<DateTime?> finishedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => BagsCompanion(
                id: id,
                ownerId: ownerId,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                beanId: beanId,
                parentBagId: parentBagId,
                roastDate: roastDate,
                initialWeightG: initialWeightG,
                status: status,
                openedAt: openedAt,
                finishedAt: finishedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String?> ownerId = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                required String beanId,
                Value<String?> parentBagId = const Value.absent(),
                required DateTime roastDate,
                required int initialWeightG,
                Value<BagStatus> status = const Value.absent(),
                Value<DateTime?> openedAt = const Value.absent(),
                Value<DateTime?> finishedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => BagsCompanion.insert(
                id: id,
                ownerId: ownerId,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                beanId: beanId,
                parentBagId: parentBagId,
                roastDate: roastDate,
                initialWeightG: initialWeightG,
                status: status,
                openedAt: openedAt,
                finishedAt: finishedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$BagsTable, Bag>(table),
                  $$BagsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                beanId = false,
                parentBagId = false,
                freezePeriodsRefs = false,
                cupsRefs = false,
                stockMovementsRefs = false,
                suggestionsRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (freezePeriodsRefs) db.freezePeriods,
                    if (cupsRefs) db.cups,
                    if (stockMovementsRefs) db.stockMovements,
                    if (suggestionsRefs) db.suggestions,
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
                        if (beanId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.beanId,
                            referencedTable: $$BagsTableReferences._beanIdTable(
                              db,
                            ),
                            referencedColumn: $$BagsTableReferences
                                ._beanIdTable(db)
                                .id,
                          ) as T;
                        }
                        if (parentBagId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.parentBagId,
                            referencedTable: $$BagsTableReferences
                                ._parentBagIdTable(db),
                            referencedColumn: $$BagsTableReferences
                                ._parentBagIdTable(db)
                                .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (freezePeriodsRefs)
                        await $_getPrefetchedDataByColumns<
                          Bag,
                          $BagsTable,
                          FreezePeriod,
                          $FreezePeriodsTable
                        >(
                          currentTable: table,
                          referencedTable: $$BagsTableReferences
                              ._freezePeriodsRefsTable(db),
                          managerFromTypedResult: (p0) => $$BagsTableReferences(
                            db,
                            table,
                            p0,
                          ).freezePeriodsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'bag_id',
                          typedResults: items,
                        ),
                      if (cupsRefs)
                        await $_getPrefetchedDataByColumns<
                          Bag,
                          $BagsTable,
                          Cup,
                          $CupsTable
                        >(
                          currentTable: table,
                          referencedTable: $$BagsTableReferences._cupsRefsTable(
                            db,
                          ),
                          managerFromTypedResult: (p0) =>
                              $$BagsTableReferences(db, table, p0).cupsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'bag_id',
                          typedResults: items,
                        ),
                      if (stockMovementsRefs)
                        await $_getPrefetchedDataByColumns<
                          Bag,
                          $BagsTable,
                          StockMovement,
                          $StockMovementsTable
                        >(
                          currentTable: table,
                          referencedTable: $$BagsTableReferences
                              ._stockMovementsRefsTable(db),
                          managerFromTypedResult: (p0) => $$BagsTableReferences(
                            db,
                            table,
                            p0,
                          ).stockMovementsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'bag_id',
                          typedResults: items,
                        ),
                      if (suggestionsRefs)
                        await $_getPrefetchedDataByColumns<
                          Bag,
                          $BagsTable,
                          Suggestion,
                          $SuggestionsTable
                        >(
                          currentTable: table,
                          referencedTable: $$BagsTableReferences
                              ._suggestionsRefsTable(db),
                          managerFromTypedResult: (p0) => $$BagsTableReferences(
                            db,
                            table,
                            p0,
                          ).suggestionsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'bag_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$BagsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $BagsTable,
      Bag,
      $$BagsTableFilterComposer,
      $$BagsTableOrderingComposer,
      $$BagsTableAnnotationComposer,
      $$BagsTableCreateCompanionBuilder,
      $$BagsTableUpdateCompanionBuilder,
      (Bag, $$BagsTableReferences),
      Bag,
      PrefetchHooks Function({
        bool beanId,
        bool parentBagId,
        bool freezePeriodsRefs,
        bool cupsRefs,
        bool stockMovementsRefs,
        bool suggestionsRefs,
      })
    >;
typedef $$FreezePeriodsTableCreateCompanionBuilder =
    FreezePeriodsCompanion Function({
      Value<String> id,
      Value<String?> ownerId,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<DateTime?> deletedAt,
      required String bagId,
      required DateTime frozenAt,
      Value<DateTime?> thawedAt,
      Value<int> rowid,
    });
typedef $$FreezePeriodsTableUpdateCompanionBuilder =
    FreezePeriodsCompanion Function({
      Value<String> id,
      Value<String?> ownerId,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<DateTime?> deletedAt,
      Value<String> bagId,
      Value<DateTime> frozenAt,
      Value<DateTime?> thawedAt,
      Value<int> rowid,
    });

final class $$FreezePeriodsTableReferences
    extends BaseReferences<_$AppDatabase, $FreezePeriodsTable, FreezePeriod> {
  $$FreezePeriodsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $BagsTable _bagIdTable(_$AppDatabase db) =>
      db.bags.createAlias('freeze_periods__bag_id__bags__id');

  $$BagsTableProcessedTableManager get bagId {
    final $_column = $_itemColumn<String>('bag_id')!;

    final manager = $$BagsTableTableManager(
      $_db,
      $_db.bags,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_bagIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$FreezePeriodsTableFilterComposer
    extends Composer<_$AppDatabase, $FreezePeriodsTable> {
  $$FreezePeriodsTableFilterComposer({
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

  ColumnFilters<String> get ownerId => $composableBuilder(
    column: $table.ownerId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get frozenAt => $composableBuilder(
    column: $table.frozenAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get thawedAt => $composableBuilder(
    column: $table.thawedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$BagsTableFilterComposer get bagId {
    final $$BagsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.bagId,
      referencedTable: $db.bags,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BagsTableFilterComposer(
            $db: $db,
            $table: $db.bags,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$FreezePeriodsTableOrderingComposer
    extends Composer<_$AppDatabase, $FreezePeriodsTable> {
  $$FreezePeriodsTableOrderingComposer({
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

  ColumnOrderings<String> get ownerId => $composableBuilder(
    column: $table.ownerId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get frozenAt => $composableBuilder(
    column: $table.frozenAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get thawedAt => $composableBuilder(
    column: $table.thawedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$BagsTableOrderingComposer get bagId {
    final $$BagsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.bagId,
      referencedTable: $db.bags,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BagsTableOrderingComposer(
            $db: $db,
            $table: $db.bags,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$FreezePeriodsTableAnnotationComposer
    extends Composer<_$AppDatabase, $FreezePeriodsTable> {
  $$FreezePeriodsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get ownerId =>
      $composableBuilder(column: $table.ownerId, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get frozenAt =>
      $composableBuilder(column: $table.frozenAt, builder: (column) => column);

  GeneratedColumn<DateTime> get thawedAt =>
      $composableBuilder(column: $table.thawedAt, builder: (column) => column);

  $$BagsTableAnnotationComposer get bagId {
    final $$BagsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.bagId,
      referencedTable: $db.bags,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BagsTableAnnotationComposer(
            $db: $db,
            $table: $db.bags,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$FreezePeriodsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $FreezePeriodsTable,
          FreezePeriod,
          $$FreezePeriodsTableFilterComposer,
          $$FreezePeriodsTableOrderingComposer,
          $$FreezePeriodsTableAnnotationComposer,
          $$FreezePeriodsTableCreateCompanionBuilder,
          $$FreezePeriodsTableUpdateCompanionBuilder,
          (FreezePeriod, $$FreezePeriodsTableReferences),
          FreezePeriod,
          PrefetchHooks Function({bool bagId})
        > {
  $$FreezePeriodsTableTableManager(_$AppDatabase db, $FreezePeriodsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$FreezePeriodsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$FreezePeriodsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$FreezePeriodsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String?> ownerId = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<String> bagId = const Value.absent(),
                Value<DateTime> frozenAt = const Value.absent(),
                Value<DateTime?> thawedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => FreezePeriodsCompanion(
                id: id,
                ownerId: ownerId,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                bagId: bagId,
                frozenAt: frozenAt,
                thawedAt: thawedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String?> ownerId = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                required String bagId,
                required DateTime frozenAt,
                Value<DateTime?> thawedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => FreezePeriodsCompanion.insert(
                id: id,
                ownerId: ownerId,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                bagId: bagId,
                frozenAt: frozenAt,
                thawedAt: thawedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$FreezePeriodsTable, FreezePeriod>(table),
                  $$FreezePeriodsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({bagId = false}) {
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
                    if (bagId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.bagId,
                        referencedTable: $$FreezePeriodsTableReferences
                            ._bagIdTable(db),
                        referencedColumn: $$FreezePeriodsTableReferences
                            ._bagIdTable(db)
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

typedef $$FreezePeriodsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $FreezePeriodsTable,
      FreezePeriod,
      $$FreezePeriodsTableFilterComposer,
      $$FreezePeriodsTableOrderingComposer,
      $$FreezePeriodsTableAnnotationComposer,
      $$FreezePeriodsTableCreateCompanionBuilder,
      $$FreezePeriodsTableUpdateCompanionBuilder,
      (FreezePeriod, $$FreezePeriodsTableReferences),
      FreezePeriod,
      PrefetchHooks Function({bool bagId})
    >;
typedef $$VenuesTableCreateCompanionBuilder = VenuesCompanion Function({
  Value<String> id,
  Value<String?> ownerId,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  Value<DateTime?> deletedAt,
  required String name,
  Value<String?> city,
  Value<int> rowid,
});
typedef $$VenuesTableUpdateCompanionBuilder = VenuesCompanion Function({
  Value<String> id,
  Value<String?> ownerId,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  Value<DateTime?> deletedAt,
  Value<String> name,
  Value<String?> city,
  Value<int> rowid,
});

final class $$VenuesTableReferences
    extends BaseReferences<_$AppDatabase, $VenuesTable, Venue> {
  $$VenuesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$CupsTable, List<Cup>> _cupsRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.cups,
    aliasName: 'venues__id__cups__venue_id',
  );

  $$CupsTableProcessedTableManager get cupsRefs {
    final manager = $$CupsTableTableManager(
      $_db,
      $_db.cups,
    ).filter((f) => f.venueId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_cupsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$VenuesTableFilterComposer
    extends Composer<_$AppDatabase, $VenuesTable> {
  $$VenuesTableFilterComposer({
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

  ColumnFilters<String> get ownerId => $composableBuilder(
    column: $table.ownerId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get city => $composableBuilder(
    column: $table.city,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> cupsRefs(
    Expression<bool> Function($$CupsTableFilterComposer f) f,
  ) {
    final $$CupsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.cups,
      getReferencedColumn: (t) => t.venueId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CupsTableFilterComposer(
            $db: $db,
            $table: $db.cups,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$VenuesTableOrderingComposer
    extends Composer<_$AppDatabase, $VenuesTable> {
  $$VenuesTableOrderingComposer({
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

  ColumnOrderings<String> get ownerId => $composableBuilder(
    column: $table.ownerId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get city => $composableBuilder(
    column: $table.city,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$VenuesTableAnnotationComposer
    extends Composer<_$AppDatabase, $VenuesTable> {
  $$VenuesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get ownerId =>
      $composableBuilder(column: $table.ownerId, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get city =>
      $composableBuilder(column: $table.city, builder: (column) => column);

  Expression<T> cupsRefs<T extends Object>(
    Expression<T> Function($$CupsTableAnnotationComposer a) f,
  ) {
    final $$CupsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.cups,
      getReferencedColumn: (t) => t.venueId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CupsTableAnnotationComposer(
            $db: $db,
            $table: $db.cups,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$VenuesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $VenuesTable,
          Venue,
          $$VenuesTableFilterComposer,
          $$VenuesTableOrderingComposer,
          $$VenuesTableAnnotationComposer,
          $$VenuesTableCreateCompanionBuilder,
          $$VenuesTableUpdateCompanionBuilder,
          (Venue, $$VenuesTableReferences),
          Venue,
          PrefetchHooks Function({bool cupsRefs})
        > {
  $$VenuesTableTableManager(_$AppDatabase db, $VenuesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$VenuesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$VenuesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$VenuesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String?> ownerId = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String?> city = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => VenuesCompanion(
                id: id,
                ownerId: ownerId,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                name: name,
                city: city,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String?> ownerId = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                required String name,
                Value<String?> city = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => VenuesCompanion.insert(
                id: id,
                ownerId: ownerId,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                name: name,
                city: city,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$VenuesTable, Venue>(table),
                  $$VenuesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({cupsRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [if (cupsRefs) db.cups],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (cupsRefs)
                    await $_getPrefetchedDataByColumns<
                      Venue,
                      $VenuesTable,
                      Cup,
                      $CupsTable
                    >(
                      currentTable: table,
                      referencedTable: $$VenuesTableReferences._cupsRefsTable(
                        db,
                      ),
                      managerFromTypedResult: (p0) =>
                          $$VenuesTableReferences(db, table, p0).cupsRefs,
                      currentColumn: 'id',
                      referencedColumn: 'venue_id',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$VenuesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $VenuesTable,
      Venue,
      $$VenuesTableFilterComposer,
      $$VenuesTableOrderingComposer,
      $$VenuesTableAnnotationComposer,
      $$VenuesTableCreateCompanionBuilder,
      $$VenuesTableUpdateCompanionBuilder,
      (Venue, $$VenuesTableReferences),
      Venue,
      PrefetchHooks Function({bool cupsRefs})
    >;
typedef $$MethodDefinitionsTableCreateCompanionBuilder =
    MethodDefinitionsCompanion Function({
      Value<String> id,
      Value<String?> ownerId,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<DateTime?> deletedAt,
      Value<String?> code,
      required MethodKind kind,
      Value<String?> customName,
      required String variablesJson,
      Value<bool> builtIn,
      Value<int> version,
      Value<int> rowid,
    });
typedef $$MethodDefinitionsTableUpdateCompanionBuilder =
    MethodDefinitionsCompanion Function({
      Value<String> id,
      Value<String?> ownerId,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<DateTime?> deletedAt,
      Value<String?> code,
      Value<MethodKind> kind,
      Value<String?> customName,
      Value<String> variablesJson,
      Value<bool> builtIn,
      Value<int> version,
      Value<int> rowid,
    });

final class $$MethodDefinitionsTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $MethodDefinitionsTable,
          MethodDefinition
        > {
  $$MethodDefinitionsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static MultiTypedResultKey<$CupsTable, List<Cup>> _cupsRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.cups,
    aliasName: 'method_definitions__id__cups__method_id',
  );

  $$CupsTableProcessedTableManager get cupsRefs {
    final manager = $$CupsTableTableManager(
      $_db,
      $_db.cups,
    ).filter((f) => f.methodId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_cupsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$RecipesTable, List<Recipe>> _recipesRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.recipes,
    aliasName: 'method_definitions__id__recipes__method_id',
  );

  $$RecipesTableProcessedTableManager get recipesRefs {
    final manager = $$RecipesTableTableManager(
      $_db,
      $_db.recipes,
    ).filter((f) => f.methodId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_recipesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$SuggestionsTable, List<Suggestion>>
  _suggestionsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.suggestions,
    aliasName: 'method_definitions__id__suggestions__method_id',
  );

  $$SuggestionsTableProcessedTableManager get suggestionsRefs {
    final manager = $$SuggestionsTableTableManager(
      $_db,
      $_db.suggestions,
    ).filter((f) => f.methodId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_suggestionsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$MethodDefinitionsTableFilterComposer
    extends Composer<_$AppDatabase, $MethodDefinitionsTable> {
  $$MethodDefinitionsTableFilterComposer({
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

  ColumnFilters<String> get ownerId => $composableBuilder(
    column: $table.ownerId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get code => $composableBuilder(
    column: $table.code,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<MethodKind, MethodKind, String> get kind =>
      $composableBuilder(
        column: $table.kind,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<String> get customName => $composableBuilder(
    column: $table.customName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get variablesJson => $composableBuilder(
    column: $table.variablesJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get builtIn => $composableBuilder(
    column: $table.builtIn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> cupsRefs(
    Expression<bool> Function($$CupsTableFilterComposer f) f,
  ) {
    final $$CupsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.cups,
      getReferencedColumn: (t) => t.methodId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CupsTableFilterComposer(
            $db: $db,
            $table: $db.cups,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> recipesRefs(
    Expression<bool> Function($$RecipesTableFilterComposer f) f,
  ) {
    final $$RecipesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.recipes,
      getReferencedColumn: (t) => t.methodId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RecipesTableFilterComposer(
            $db: $db,
            $table: $db.recipes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> suggestionsRefs(
    Expression<bool> Function($$SuggestionsTableFilterComposer f) f,
  ) {
    final $$SuggestionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.suggestions,
      getReferencedColumn: (t) => t.methodId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SuggestionsTableFilterComposer(
            $db: $db,
            $table: $db.suggestions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$MethodDefinitionsTableOrderingComposer
    extends Composer<_$AppDatabase, $MethodDefinitionsTable> {
  $$MethodDefinitionsTableOrderingComposer({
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

  ColumnOrderings<String> get ownerId => $composableBuilder(
    column: $table.ownerId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get code => $composableBuilder(
    column: $table.code,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get customName => $composableBuilder(
    column: $table.customName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get variablesJson => $composableBuilder(
    column: $table.variablesJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get builtIn => $composableBuilder(
    column: $table.builtIn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$MethodDefinitionsTableAnnotationComposer
    extends Composer<_$AppDatabase, $MethodDefinitionsTable> {
  $$MethodDefinitionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get ownerId =>
      $composableBuilder(column: $table.ownerId, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumn<String> get code =>
      $composableBuilder(column: $table.code, builder: (column) => column);

  GeneratedColumnWithTypeConverter<MethodKind, String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<String> get customName => $composableBuilder(
    column: $table.customName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get variablesJson => $composableBuilder(
    column: $table.variablesJson,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get builtIn =>
      $composableBuilder(column: $table.builtIn, builder: (column) => column);

  GeneratedColumn<int> get version =>
      $composableBuilder(column: $table.version, builder: (column) => column);

  Expression<T> cupsRefs<T extends Object>(
    Expression<T> Function($$CupsTableAnnotationComposer a) f,
  ) {
    final $$CupsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.cups,
      getReferencedColumn: (t) => t.methodId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CupsTableAnnotationComposer(
            $db: $db,
            $table: $db.cups,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> recipesRefs<T extends Object>(
    Expression<T> Function($$RecipesTableAnnotationComposer a) f,
  ) {
    final $$RecipesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.recipes,
      getReferencedColumn: (t) => t.methodId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RecipesTableAnnotationComposer(
            $db: $db,
            $table: $db.recipes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> suggestionsRefs<T extends Object>(
    Expression<T> Function($$SuggestionsTableAnnotationComposer a) f,
  ) {
    final $$SuggestionsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.suggestions,
      getReferencedColumn: (t) => t.methodId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SuggestionsTableAnnotationComposer(
            $db: $db,
            $table: $db.suggestions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$MethodDefinitionsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $MethodDefinitionsTable,
          MethodDefinition,
          $$MethodDefinitionsTableFilterComposer,
          $$MethodDefinitionsTableOrderingComposer,
          $$MethodDefinitionsTableAnnotationComposer,
          $$MethodDefinitionsTableCreateCompanionBuilder,
          $$MethodDefinitionsTableUpdateCompanionBuilder,
          (MethodDefinition, $$MethodDefinitionsTableReferences),
          MethodDefinition,
          PrefetchHooks Function({
            bool cupsRefs,
            bool recipesRefs,
            bool suggestionsRefs,
          })
        > {
  $$MethodDefinitionsTableTableManager(
    _$AppDatabase db,
    $MethodDefinitionsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MethodDefinitionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MethodDefinitionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$MethodDefinitionsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String?> ownerId = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<String?> code = const Value.absent(),
                Value<MethodKind> kind = const Value.absent(),
                Value<String?> customName = const Value.absent(),
                Value<String> variablesJson = const Value.absent(),
                Value<bool> builtIn = const Value.absent(),
                Value<int> version = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MethodDefinitionsCompanion(
                id: id,
                ownerId: ownerId,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                code: code,
                kind: kind,
                customName: customName,
                variablesJson: variablesJson,
                builtIn: builtIn,
                version: version,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String?> ownerId = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<String?> code = const Value.absent(),
                required MethodKind kind,
                Value<String?> customName = const Value.absent(),
                required String variablesJson,
                Value<bool> builtIn = const Value.absent(),
                Value<int> version = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MethodDefinitionsCompanion.insert(
                id: id,
                ownerId: ownerId,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                code: code,
                kind: kind,
                customName: customName,
                variablesJson: variablesJson,
                builtIn: builtIn,
                version: version,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$MethodDefinitionsTable, MethodDefinition>(table),
                  $$MethodDefinitionsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                cupsRefs = false,
                recipesRefs = false,
                suggestionsRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (cupsRefs) db.cups,
                    if (recipesRefs) db.recipes,
                    if (suggestionsRefs) db.suggestions,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (cupsRefs)
                        await $_getPrefetchedDataByColumns<
                          MethodDefinition,
                          $MethodDefinitionsTable,
                          Cup,
                          $CupsTable
                        >(
                          currentTable: table,
                          referencedTable: $$MethodDefinitionsTableReferences
                              ._cupsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$MethodDefinitionsTableReferences(
                                db,
                                table,
                                p0,
                              ).cupsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'method_id',
                          typedResults: items,
                        ),
                      if (recipesRefs)
                        await $_getPrefetchedDataByColumns<
                          MethodDefinition,
                          $MethodDefinitionsTable,
                          Recipe,
                          $RecipesTable
                        >(
                          currentTable: table,
                          referencedTable: $$MethodDefinitionsTableReferences
                              ._recipesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$MethodDefinitionsTableReferences(
                                db,
                                table,
                                p0,
                              ).recipesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'method_id',
                          typedResults: items,
                        ),
                      if (suggestionsRefs)
                        await $_getPrefetchedDataByColumns<
                          MethodDefinition,
                          $MethodDefinitionsTable,
                          Suggestion,
                          $SuggestionsTable
                        >(
                          currentTable: table,
                          referencedTable: $$MethodDefinitionsTableReferences
                              ._suggestionsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$MethodDefinitionsTableReferences(
                                db,
                                table,
                                p0,
                              ).suggestionsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'method_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$MethodDefinitionsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $MethodDefinitionsTable,
      MethodDefinition,
      $$MethodDefinitionsTableFilterComposer,
      $$MethodDefinitionsTableOrderingComposer,
      $$MethodDefinitionsTableAnnotationComposer,
      $$MethodDefinitionsTableCreateCompanionBuilder,
      $$MethodDefinitionsTableUpdateCompanionBuilder,
      (MethodDefinition, $$MethodDefinitionsTableReferences),
      MethodDefinition,
      PrefetchHooks Function({
        bool cupsRefs,
        bool recipesRefs,
        bool suggestionsRefs,
      })
    >;
typedef $$GearTableCreateCompanionBuilder = GearCompanion Function({
  Value<String> id,
  Value<String?> ownerId,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  Value<DateTime?> deletedAt,
  required GearType type,
  required String name,
  Value<String?> presetCode,
  Value<String> capabilitiesJson,
  Value<int?> clicksPerRotation,
  Value<int?> maxSetting,
  Value<int> rowid,
});
typedef $$GearTableUpdateCompanionBuilder = GearCompanion Function({
  Value<String> id,
  Value<String?> ownerId,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  Value<DateTime?> deletedAt,
  Value<GearType> type,
  Value<String> name,
  Value<String?> presetCode,
  Value<String> capabilitiesJson,
  Value<int?> clicksPerRotation,
  Value<int?> maxSetting,
  Value<int> rowid,
});

final class $$GearTableReferences
    extends BaseReferences<_$AppDatabase, $GearTable, GearItem> {
  $$GearTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$CupsTable, List<Cup>> _groundCupsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.cups,
    aliasName: 'gear__id__cups__grinder_id',
  );

  $$CupsTableProcessedTableManager get groundCups {
    final manager = $$CupsTableTableManager(
      $_db,
      $_db.cups,
    ).filter((f) => f.grinderId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_groundCupsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$CupsTable, List<Cup>> _paperCupsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.cups,
    aliasName: 'gear__id__cups__paper_id',
  );

  $$CupsTableProcessedTableManager get paperCups {
    final manager = $$CupsTableTableManager(
      $_db,
      $_db.cups,
    ).filter((f) => f.paperId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_paperCupsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$CupsTable, List<Cup>> _waterCupsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.cups,
    aliasName: 'gear__id__cups__water_id',
  );

  $$CupsTableProcessedTableManager get waterCups {
    final manager = $$CupsTableTableManager(
      $_db,
      $_db.cups,
    ).filter((f) => f.waterId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_waterCupsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$GearTableFilterComposer extends Composer<_$AppDatabase, $GearTable> {
  $$GearTableFilterComposer({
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

  ColumnFilters<String> get ownerId => $composableBuilder(
    column: $table.ownerId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<GearType, GearType, String> get type =>
      $composableBuilder(
        column: $table.type,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get presetCode => $composableBuilder(
    column: $table.presetCode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get capabilitiesJson => $composableBuilder(
    column: $table.capabilitiesJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get clicksPerRotation => $composableBuilder(
    column: $table.clicksPerRotation,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get maxSetting => $composableBuilder(
    column: $table.maxSetting,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> groundCups(
    Expression<bool> Function($$CupsTableFilterComposer f) f,
  ) {
    final $$CupsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.cups,
      getReferencedColumn: (t) => t.grinderId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CupsTableFilterComposer(
            $db: $db,
            $table: $db.cups,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> paperCups(
    Expression<bool> Function($$CupsTableFilterComposer f) f,
  ) {
    final $$CupsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.cups,
      getReferencedColumn: (t) => t.paperId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CupsTableFilterComposer(
            $db: $db,
            $table: $db.cups,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> waterCups(
    Expression<bool> Function($$CupsTableFilterComposer f) f,
  ) {
    final $$CupsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.cups,
      getReferencedColumn: (t) => t.waterId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CupsTableFilterComposer(
            $db: $db,
            $table: $db.cups,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$GearTableOrderingComposer extends Composer<_$AppDatabase, $GearTable> {
  $$GearTableOrderingComposer({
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

  ColumnOrderings<String> get ownerId => $composableBuilder(
    column: $table.ownerId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get presetCode => $composableBuilder(
    column: $table.presetCode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get capabilitiesJson => $composableBuilder(
    column: $table.capabilitiesJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get clicksPerRotation => $composableBuilder(
    column: $table.clicksPerRotation,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get maxSetting => $composableBuilder(
    column: $table.maxSetting,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$GearTableAnnotationComposer
    extends Composer<_$AppDatabase, $GearTable> {
  $$GearTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get ownerId =>
      $composableBuilder(column: $table.ownerId, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumnWithTypeConverter<GearType, String> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get presetCode => $composableBuilder(
    column: $table.presetCode,
    builder: (column) => column,
  );

  GeneratedColumn<String> get capabilitiesJson => $composableBuilder(
    column: $table.capabilitiesJson,
    builder: (column) => column,
  );

  GeneratedColumn<int> get clicksPerRotation => $composableBuilder(
    column: $table.clicksPerRotation,
    builder: (column) => column,
  );

  GeneratedColumn<int> get maxSetting => $composableBuilder(
    column: $table.maxSetting,
    builder: (column) => column,
  );

  Expression<T> groundCups<T extends Object>(
    Expression<T> Function($$CupsTableAnnotationComposer a) f,
  ) {
    final $$CupsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.cups,
      getReferencedColumn: (t) => t.grinderId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CupsTableAnnotationComposer(
            $db: $db,
            $table: $db.cups,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> paperCups<T extends Object>(
    Expression<T> Function($$CupsTableAnnotationComposer a) f,
  ) {
    final $$CupsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.cups,
      getReferencedColumn: (t) => t.paperId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CupsTableAnnotationComposer(
            $db: $db,
            $table: $db.cups,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> waterCups<T extends Object>(
    Expression<T> Function($$CupsTableAnnotationComposer a) f,
  ) {
    final $$CupsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.cups,
      getReferencedColumn: (t) => t.waterId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CupsTableAnnotationComposer(
            $db: $db,
            $table: $db.cups,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$GearTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $GearTable,
          GearItem,
          $$GearTableFilterComposer,
          $$GearTableOrderingComposer,
          $$GearTableAnnotationComposer,
          $$GearTableCreateCompanionBuilder,
          $$GearTableUpdateCompanionBuilder,
          (GearItem, $$GearTableReferences),
          GearItem,
          PrefetchHooks Function({
            bool groundCups,
            bool paperCups,
            bool waterCups,
          })
        > {
  $$GearTableTableManager(_$AppDatabase db, $GearTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$GearTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$GearTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$GearTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String?> ownerId = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<GearType> type = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String?> presetCode = const Value.absent(),
                Value<String> capabilitiesJson = const Value.absent(),
                Value<int?> clicksPerRotation = const Value.absent(),
                Value<int?> maxSetting = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => GearCompanion(
                id: id,
                ownerId: ownerId,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                type: type,
                name: name,
                presetCode: presetCode,
                capabilitiesJson: capabilitiesJson,
                clicksPerRotation: clicksPerRotation,
                maxSetting: maxSetting,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String?> ownerId = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                required GearType type,
                required String name,
                Value<String?> presetCode = const Value.absent(),
                Value<String> capabilitiesJson = const Value.absent(),
                Value<int?> clicksPerRotation = const Value.absent(),
                Value<int?> maxSetting = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => GearCompanion.insert(
                id: id,
                ownerId: ownerId,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                type: type,
                name: name,
                presetCode: presetCode,
                capabilitiesJson: capabilitiesJson,
                clicksPerRotation: clicksPerRotation,
                maxSetting: maxSetting,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$GearTable, GearItem>(table),
                  $$GearTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({groundCups = false, paperCups = false, waterCups = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (groundCups) db.cups,
                    if (paperCups) db.cups,
                    if (waterCups) db.cups,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (groundCups)
                        await $_getPrefetchedDataByColumns<
                          GearItem,
                          $GearTable,
                          Cup,
                          $CupsTable
                        >(
                          currentTable: table,
                          referencedTable: $$GearTableReferences
                              ._groundCupsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$GearTableReferences(db, table, p0).groundCups,
                          currentColumn: 'id',
                          referencedColumn: 'grinder_id',
                          typedResults: items,
                        ),
                      if (paperCups)
                        await $_getPrefetchedDataByColumns<
                          GearItem,
                          $GearTable,
                          Cup,
                          $CupsTable
                        >(
                          currentTable: table,
                          referencedTable: $$GearTableReferences
                              ._paperCupsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$GearTableReferences(db, table, p0).paperCups,
                          currentColumn: 'id',
                          referencedColumn: 'paper_id',
                          typedResults: items,
                        ),
                      if (waterCups)
                        await $_getPrefetchedDataByColumns<
                          GearItem,
                          $GearTable,
                          Cup,
                          $CupsTable
                        >(
                          currentTable: table,
                          referencedTable: $$GearTableReferences
                              ._waterCupsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$GearTableReferences(db, table, p0).waterCups,
                          currentColumn: 'id',
                          referencedColumn: 'water_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$GearTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $GearTable,
      GearItem,
      $$GearTableFilterComposer,
      $$GearTableOrderingComposer,
      $$GearTableAnnotationComposer,
      $$GearTableCreateCompanionBuilder,
      $$GearTableUpdateCompanionBuilder,
      (GearItem, $$GearTableReferences),
      GearItem,
      PrefetchHooks Function({bool groundCups, bool paperCups, bool waterCups})
    >;
typedef $$CupsTableCreateCompanionBuilder = CupsCompanion Function({
  Value<String> id,
  Value<String?> ownerId,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  Value<DateTime?> deletedAt,
  required CupKind kind,
  Value<String?> bagId,
  Value<String?> beanId,
  Value<String?> venueId,
  Value<String?> methodId,
  required DateTime brewedAt,
  Value<StartKind?> startKind,
  Value<String?> startRefId,
  Value<double?> doseG,
  Value<double?> waterOrYieldG,
  Value<double?> targetOutG,
  Value<int?> targetTimeS,
  Value<String?> grinderId,
  Value<int?> grindSetting,
  Value<double?> tempC,
  Value<String?> tempLevel,
  Value<int?> totalTimeS,
  Value<String?> paperId,
  Value<String?> waterId,
  Value<String?> valuesJson,
  Value<String?> drinkType,
  Value<String?> milkType,
  Value<double?> milkG,
  Value<double?> grade,
  Value<double?> sweetness,
  Value<double?> acidity,
  Value<double?> bitterness,
  Value<double?> body,
  Value<double?> clarity,
  Value<double?> finish,
  Value<double?> balance,
  Value<double?> astringency,
  Value<int> flags,
  Value<String?> notes,
  Value<bool> excluded,
  Value<int> rowid,
});
typedef $$CupsTableUpdateCompanionBuilder = CupsCompanion Function({
  Value<String> id,
  Value<String?> ownerId,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  Value<DateTime?> deletedAt,
  Value<CupKind> kind,
  Value<String?> bagId,
  Value<String?> beanId,
  Value<String?> venueId,
  Value<String?> methodId,
  Value<DateTime> brewedAt,
  Value<StartKind?> startKind,
  Value<String?> startRefId,
  Value<double?> doseG,
  Value<double?> waterOrYieldG,
  Value<double?> targetOutG,
  Value<int?> targetTimeS,
  Value<String?> grinderId,
  Value<int?> grindSetting,
  Value<double?> tempC,
  Value<String?> tempLevel,
  Value<int?> totalTimeS,
  Value<String?> paperId,
  Value<String?> waterId,
  Value<String?> valuesJson,
  Value<String?> drinkType,
  Value<String?> milkType,
  Value<double?> milkG,
  Value<double?> grade,
  Value<double?> sweetness,
  Value<double?> acidity,
  Value<double?> bitterness,
  Value<double?> body,
  Value<double?> clarity,
  Value<double?> finish,
  Value<double?> balance,
  Value<double?> astringency,
  Value<int> flags,
  Value<String?> notes,
  Value<bool> excluded,
  Value<int> rowid,
});

final class $$CupsTableReferences
    extends BaseReferences<_$AppDatabase, $CupsTable, Cup> {
  $$CupsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $BagsTable _bagIdTable(_$AppDatabase db) =>
      db.bags.createAlias('cups__bag_id__bags__id');

  $$BagsTableProcessedTableManager? get bagId {
    final $_column = $_itemColumn<String>('bag_id');
    if ($_column == null) return null;
    final manager = $$BagsTableTableManager(
      $_db,
      $_db.bags,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_bagIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $BeansTable _beanIdTable(_$AppDatabase db) =>
      db.beans.createAlias('cups__bean_id__beans__id');

  $$BeansTableProcessedTableManager? get beanId {
    final $_column = $_itemColumn<String>('bean_id');
    if ($_column == null) return null;
    final manager = $$BeansTableTableManager(
      $_db,
      $_db.beans,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_beanIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $VenuesTable _venueIdTable(_$AppDatabase db) =>
      db.venues.createAlias('cups__venue_id__venues__id');

  $$VenuesTableProcessedTableManager? get venueId {
    final $_column = $_itemColumn<String>('venue_id');
    if ($_column == null) return null;
    final manager = $$VenuesTableTableManager(
      $_db,
      $_db.venues,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_venueIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $MethodDefinitionsTable _methodIdTable(_$AppDatabase db) => db
      .methodDefinitions
      .createAlias('cups__method_id__method_definitions__id');

  $$MethodDefinitionsTableProcessedTableManager? get methodId {
    final $_column = $_itemColumn<String>('method_id');
    if ($_column == null) return null;
    final manager = $$MethodDefinitionsTableTableManager(
      $_db,
      $_db.methodDefinitions,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_methodIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $GearTable _grinderIdTable(_$AppDatabase db) =>
      db.gear.createAlias('cups__grinder_id__gear__id');

  $$GearTableProcessedTableManager? get grinderId {
    final $_column = $_itemColumn<String>('grinder_id');
    if ($_column == null) return null;
    final manager = $$GearTableTableManager(
      $_db,
      $_db.gear,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_grinderIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $GearTable _paperIdTable(_$AppDatabase db) =>
      db.gear.createAlias('cups__paper_id__gear__id');

  $$GearTableProcessedTableManager? get paperId {
    final $_column = $_itemColumn<String>('paper_id');
    if ($_column == null) return null;
    final manager = $$GearTableTableManager(
      $_db,
      $_db.gear,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_paperIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $GearTable _waterIdTable(_$AppDatabase db) =>
      db.gear.createAlias('cups__water_id__gear__id');

  $$GearTableProcessedTableManager? get waterId {
    final $_column = $_itemColumn<String>('water_id');
    if ($_column == null) return null;
    final manager = $$GearTableTableManager(
      $_db,
      $_db.gear,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_waterIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$StockMovementsTable, List<StockMovement>>
  _stockMovementsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.stockMovements,
    aliasName: 'cups__id__stock_movements__cup_id',
  );

  $$StockMovementsTableProcessedTableManager get stockMovementsRefs {
    final manager = $$StockMovementsTableTableManager(
      $_db,
      $_db.stockMovements,
    ).filter((f) => f.cupId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_stockMovementsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$CupFlavoursTable, List<CupFlavour>>
  _cupFlavoursRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.cupFlavours,
    aliasName: 'cups__id__cup_flavours__cup_id',
  );

  $$CupFlavoursTableProcessedTableManager get cupFlavoursRefs {
    final manager = $$CupFlavoursTableTableManager(
      $_db,
      $_db.cupFlavours,
    ).filter((f) => f.cupId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_cupFlavoursRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$SuggestionsTable, List<Suggestion>>
  _suggestionsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.suggestions,
    aliasName: 'cups__id__suggestions__followed_by_cup_id',
  );

  $$SuggestionsTableProcessedTableManager get suggestionsRefs {
    final manager = $$SuggestionsTableTableManager($_db, $_db.suggestions)
        .filter(
          (f) => f.followedByCupId.id.sqlEquals($_itemColumn<String>('id')!),
        );

    final cache = $_typedResult.readTableOrNull(_suggestionsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$CupsTableFilterComposer extends Composer<_$AppDatabase, $CupsTable> {
  $$CupsTableFilterComposer({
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

  ColumnFilters<String> get ownerId => $composableBuilder(
    column: $table.ownerId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<CupKind, CupKind, String> get kind =>
      $composableBuilder(
        column: $table.kind,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<DateTime> get brewedAt => $composableBuilder(
    column: $table.brewedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<StartKind?, StartKind, String> get startKind =>
      $composableBuilder(
        column: $table.startKind,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<String> get startRefId => $composableBuilder(
    column: $table.startRefId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get doseG => $composableBuilder(
    column: $table.doseG,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get waterOrYieldG => $composableBuilder(
    column: $table.waterOrYieldG,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get targetOutG => $composableBuilder(
    column: $table.targetOutG,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get targetTimeS => $composableBuilder(
    column: $table.targetTimeS,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get grindSetting => $composableBuilder(
    column: $table.grindSetting,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get tempC => $composableBuilder(
    column: $table.tempC,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get tempLevel => $composableBuilder(
    column: $table.tempLevel,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get totalTimeS => $composableBuilder(
    column: $table.totalTimeS,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get valuesJson => $composableBuilder(
    column: $table.valuesJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get drinkType => $composableBuilder(
    column: $table.drinkType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get milkType => $composableBuilder(
    column: $table.milkType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get milkG => $composableBuilder(
    column: $table.milkG,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get grade => $composableBuilder(
    column: $table.grade,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get sweetness => $composableBuilder(
    column: $table.sweetness,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get acidity => $composableBuilder(
    column: $table.acidity,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get bitterness => $composableBuilder(
    column: $table.bitterness,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get body => $composableBuilder(
    column: $table.body,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get clarity => $composableBuilder(
    column: $table.clarity,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get finish => $composableBuilder(
    column: $table.finish,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get balance => $composableBuilder(
    column: $table.balance,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get astringency => $composableBuilder(
    column: $table.astringency,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get flags => $composableBuilder(
    column: $table.flags,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get excluded => $composableBuilder(
    column: $table.excluded,
    builder: (column) => ColumnFilters(column),
  );

  $$BagsTableFilterComposer get bagId {
    final $$BagsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.bagId,
      referencedTable: $db.bags,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BagsTableFilterComposer(
            $db: $db,
            $table: $db.bags,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$BeansTableFilterComposer get beanId {
    final $$BeansTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.beanId,
      referencedTable: $db.beans,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BeansTableFilterComposer(
            $db: $db,
            $table: $db.beans,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$VenuesTableFilterComposer get venueId {
    final $$VenuesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.venueId,
      referencedTable: $db.venues,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$VenuesTableFilterComposer(
            $db: $db,
            $table: $db.venues,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$MethodDefinitionsTableFilterComposer get methodId {
    final $$MethodDefinitionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.methodId,
      referencedTable: $db.methodDefinitions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MethodDefinitionsTableFilterComposer(
            $db: $db,
            $table: $db.methodDefinitions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$GearTableFilterComposer get grinderId {
    final $$GearTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.grinderId,
      referencedTable: $db.gear,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$GearTableFilterComposer(
            $db: $db,
            $table: $db.gear,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$GearTableFilterComposer get paperId {
    final $$GearTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.paperId,
      referencedTable: $db.gear,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$GearTableFilterComposer(
            $db: $db,
            $table: $db.gear,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$GearTableFilterComposer get waterId {
    final $$GearTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.waterId,
      referencedTable: $db.gear,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$GearTableFilterComposer(
            $db: $db,
            $table: $db.gear,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> stockMovementsRefs(
    Expression<bool> Function($$StockMovementsTableFilterComposer f) f,
  ) {
    final $$StockMovementsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.stockMovements,
      getReferencedColumn: (t) => t.cupId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StockMovementsTableFilterComposer(
            $db: $db,
            $table: $db.stockMovements,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> cupFlavoursRefs(
    Expression<bool> Function($$CupFlavoursTableFilterComposer f) f,
  ) {
    final $$CupFlavoursTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.cupFlavours,
      getReferencedColumn: (t) => t.cupId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CupFlavoursTableFilterComposer(
            $db: $db,
            $table: $db.cupFlavours,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> suggestionsRefs(
    Expression<bool> Function($$SuggestionsTableFilterComposer f) f,
  ) {
    final $$SuggestionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.suggestions,
      getReferencedColumn: (t) => t.followedByCupId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SuggestionsTableFilterComposer(
            $db: $db,
            $table: $db.suggestions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$CupsTableOrderingComposer extends Composer<_$AppDatabase, $CupsTable> {
  $$CupsTableOrderingComposer({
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

  ColumnOrderings<String> get ownerId => $composableBuilder(
    column: $table.ownerId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get brewedAt => $composableBuilder(
    column: $table.brewedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get startKind => $composableBuilder(
    column: $table.startKind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get startRefId => $composableBuilder(
    column: $table.startRefId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get doseG => $composableBuilder(
    column: $table.doseG,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get waterOrYieldG => $composableBuilder(
    column: $table.waterOrYieldG,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get targetOutG => $composableBuilder(
    column: $table.targetOutG,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get targetTimeS => $composableBuilder(
    column: $table.targetTimeS,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get grindSetting => $composableBuilder(
    column: $table.grindSetting,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get tempC => $composableBuilder(
    column: $table.tempC,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get tempLevel => $composableBuilder(
    column: $table.tempLevel,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get totalTimeS => $composableBuilder(
    column: $table.totalTimeS,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get valuesJson => $composableBuilder(
    column: $table.valuesJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get drinkType => $composableBuilder(
    column: $table.drinkType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get milkType => $composableBuilder(
    column: $table.milkType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get milkG => $composableBuilder(
    column: $table.milkG,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get grade => $composableBuilder(
    column: $table.grade,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get sweetness => $composableBuilder(
    column: $table.sweetness,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get acidity => $composableBuilder(
    column: $table.acidity,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get bitterness => $composableBuilder(
    column: $table.bitterness,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get body => $composableBuilder(
    column: $table.body,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get clarity => $composableBuilder(
    column: $table.clarity,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get finish => $composableBuilder(
    column: $table.finish,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get balance => $composableBuilder(
    column: $table.balance,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get astringency => $composableBuilder(
    column: $table.astringency,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get flags => $composableBuilder(
    column: $table.flags,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get excluded => $composableBuilder(
    column: $table.excluded,
    builder: (column) => ColumnOrderings(column),
  );

  $$BagsTableOrderingComposer get bagId {
    final $$BagsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.bagId,
      referencedTable: $db.bags,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BagsTableOrderingComposer(
            $db: $db,
            $table: $db.bags,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$BeansTableOrderingComposer get beanId {
    final $$BeansTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.beanId,
      referencedTable: $db.beans,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BeansTableOrderingComposer(
            $db: $db,
            $table: $db.beans,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$VenuesTableOrderingComposer get venueId {
    final $$VenuesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.venueId,
      referencedTable: $db.venues,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$VenuesTableOrderingComposer(
            $db: $db,
            $table: $db.venues,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$MethodDefinitionsTableOrderingComposer get methodId {
    final $$MethodDefinitionsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.methodId,
      referencedTable: $db.methodDefinitions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MethodDefinitionsTableOrderingComposer(
            $db: $db,
            $table: $db.methodDefinitions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$GearTableOrderingComposer get grinderId {
    final $$GearTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.grinderId,
      referencedTable: $db.gear,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$GearTableOrderingComposer(
            $db: $db,
            $table: $db.gear,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$GearTableOrderingComposer get paperId {
    final $$GearTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.paperId,
      referencedTable: $db.gear,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$GearTableOrderingComposer(
            $db: $db,
            $table: $db.gear,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$GearTableOrderingComposer get waterId {
    final $$GearTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.waterId,
      referencedTable: $db.gear,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$GearTableOrderingComposer(
            $db: $db,
            $table: $db.gear,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$CupsTableAnnotationComposer
    extends Composer<_$AppDatabase, $CupsTable> {
  $$CupsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get ownerId =>
      $composableBuilder(column: $table.ownerId, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumnWithTypeConverter<CupKind, String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<DateTime> get brewedAt =>
      $composableBuilder(column: $table.brewedAt, builder: (column) => column);

  GeneratedColumnWithTypeConverter<StartKind?, String> get startKind =>
      $composableBuilder(column: $table.startKind, builder: (column) => column);

  GeneratedColumn<String> get startRefId => $composableBuilder(
    column: $table.startRefId,
    builder: (column) => column,
  );

  GeneratedColumn<double> get doseG =>
      $composableBuilder(column: $table.doseG, builder: (column) => column);

  GeneratedColumn<double> get waterOrYieldG => $composableBuilder(
    column: $table.waterOrYieldG,
    builder: (column) => column,
  );

  GeneratedColumn<double> get targetOutG => $composableBuilder(
    column: $table.targetOutG,
    builder: (column) => column,
  );

  GeneratedColumn<int> get targetTimeS => $composableBuilder(
    column: $table.targetTimeS,
    builder: (column) => column,
  );

  GeneratedColumn<int> get grindSetting => $composableBuilder(
    column: $table.grindSetting,
    builder: (column) => column,
  );

  GeneratedColumn<double> get tempC =>
      $composableBuilder(column: $table.tempC, builder: (column) => column);

  GeneratedColumn<String> get tempLevel =>
      $composableBuilder(column: $table.tempLevel, builder: (column) => column);

  GeneratedColumn<int> get totalTimeS => $composableBuilder(
    column: $table.totalTimeS,
    builder: (column) => column,
  );

  GeneratedColumn<String> get valuesJson => $composableBuilder(
    column: $table.valuesJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get drinkType =>
      $composableBuilder(column: $table.drinkType, builder: (column) => column);

  GeneratedColumn<String> get milkType =>
      $composableBuilder(column: $table.milkType, builder: (column) => column);

  GeneratedColumn<double> get milkG =>
      $composableBuilder(column: $table.milkG, builder: (column) => column);

  GeneratedColumn<double> get grade =>
      $composableBuilder(column: $table.grade, builder: (column) => column);

  GeneratedColumn<double> get sweetness =>
      $composableBuilder(column: $table.sweetness, builder: (column) => column);

  GeneratedColumn<double> get acidity =>
      $composableBuilder(column: $table.acidity, builder: (column) => column);

  GeneratedColumn<double> get bitterness => $composableBuilder(
    column: $table.bitterness,
    builder: (column) => column,
  );

  GeneratedColumn<double> get body =>
      $composableBuilder(column: $table.body, builder: (column) => column);

  GeneratedColumn<double> get clarity =>
      $composableBuilder(column: $table.clarity, builder: (column) => column);

  GeneratedColumn<double> get finish =>
      $composableBuilder(column: $table.finish, builder: (column) => column);

  GeneratedColumn<double> get balance =>
      $composableBuilder(column: $table.balance, builder: (column) => column);

  GeneratedColumn<double> get astringency => $composableBuilder(
    column: $table.astringency,
    builder: (column) => column,
  );

  GeneratedColumn<int> get flags =>
      $composableBuilder(column: $table.flags, builder: (column) => column);

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumn<bool> get excluded =>
      $composableBuilder(column: $table.excluded, builder: (column) => column);

  $$BagsTableAnnotationComposer get bagId {
    final $$BagsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.bagId,
      referencedTable: $db.bags,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BagsTableAnnotationComposer(
            $db: $db,
            $table: $db.bags,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$BeansTableAnnotationComposer get beanId {
    final $$BeansTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.beanId,
      referencedTable: $db.beans,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BeansTableAnnotationComposer(
            $db: $db,
            $table: $db.beans,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$VenuesTableAnnotationComposer get venueId {
    final $$VenuesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.venueId,
      referencedTable: $db.venues,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$VenuesTableAnnotationComposer(
            $db: $db,
            $table: $db.venues,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$MethodDefinitionsTableAnnotationComposer get methodId {
    final $$MethodDefinitionsTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.methodId,
          referencedTable: $db.methodDefinitions,
          getReferencedColumn: (t) => t.id,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$MethodDefinitionsTableAnnotationComposer(
                $db: $db,
                $table: $db.methodDefinitions,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return composer;
  }

  $$GearTableAnnotationComposer get grinderId {
    final $$GearTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.grinderId,
      referencedTable: $db.gear,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$GearTableAnnotationComposer(
            $db: $db,
            $table: $db.gear,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$GearTableAnnotationComposer get paperId {
    final $$GearTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.paperId,
      referencedTable: $db.gear,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$GearTableAnnotationComposer(
            $db: $db,
            $table: $db.gear,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$GearTableAnnotationComposer get waterId {
    final $$GearTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.waterId,
      referencedTable: $db.gear,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$GearTableAnnotationComposer(
            $db: $db,
            $table: $db.gear,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> stockMovementsRefs<T extends Object>(
    Expression<T> Function($$StockMovementsTableAnnotationComposer a) f,
  ) {
    final $$StockMovementsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.stockMovements,
      getReferencedColumn: (t) => t.cupId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StockMovementsTableAnnotationComposer(
            $db: $db,
            $table: $db.stockMovements,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> cupFlavoursRefs<T extends Object>(
    Expression<T> Function($$CupFlavoursTableAnnotationComposer a) f,
  ) {
    final $$CupFlavoursTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.cupFlavours,
      getReferencedColumn: (t) => t.cupId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CupFlavoursTableAnnotationComposer(
            $db: $db,
            $table: $db.cupFlavours,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> suggestionsRefs<T extends Object>(
    Expression<T> Function($$SuggestionsTableAnnotationComposer a) f,
  ) {
    final $$SuggestionsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.suggestions,
      getReferencedColumn: (t) => t.followedByCupId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SuggestionsTableAnnotationComposer(
            $db: $db,
            $table: $db.suggestions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$CupsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CupsTable,
          Cup,
          $$CupsTableFilterComposer,
          $$CupsTableOrderingComposer,
          $$CupsTableAnnotationComposer,
          $$CupsTableCreateCompanionBuilder,
          $$CupsTableUpdateCompanionBuilder,
          (Cup, $$CupsTableReferences),
          Cup,
          PrefetchHooks Function({
            bool bagId,
            bool beanId,
            bool venueId,
            bool methodId,
            bool grinderId,
            bool paperId,
            bool waterId,
            bool stockMovementsRefs,
            bool cupFlavoursRefs,
            bool suggestionsRefs,
          })
        > {
  $$CupsTableTableManager(_$AppDatabase db, $CupsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CupsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CupsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CupsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String?> ownerId = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<CupKind> kind = const Value.absent(),
                Value<String?> bagId = const Value.absent(),
                Value<String?> beanId = const Value.absent(),
                Value<String?> venueId = const Value.absent(),
                Value<String?> methodId = const Value.absent(),
                Value<DateTime> brewedAt = const Value.absent(),
                Value<StartKind?> startKind = const Value.absent(),
                Value<String?> startRefId = const Value.absent(),
                Value<double?> doseG = const Value.absent(),
                Value<double?> waterOrYieldG = const Value.absent(),
                Value<double?> targetOutG = const Value.absent(),
                Value<int?> targetTimeS = const Value.absent(),
                Value<String?> grinderId = const Value.absent(),
                Value<int?> grindSetting = const Value.absent(),
                Value<double?> tempC = const Value.absent(),
                Value<String?> tempLevel = const Value.absent(),
                Value<int?> totalTimeS = const Value.absent(),
                Value<String?> paperId = const Value.absent(),
                Value<String?> waterId = const Value.absent(),
                Value<String?> valuesJson = const Value.absent(),
                Value<String?> drinkType = const Value.absent(),
                Value<String?> milkType = const Value.absent(),
                Value<double?> milkG = const Value.absent(),
                Value<double?> grade = const Value.absent(),
                Value<double?> sweetness = const Value.absent(),
                Value<double?> acidity = const Value.absent(),
                Value<double?> bitterness = const Value.absent(),
                Value<double?> body = const Value.absent(),
                Value<double?> clarity = const Value.absent(),
                Value<double?> finish = const Value.absent(),
                Value<double?> balance = const Value.absent(),
                Value<double?> astringency = const Value.absent(),
                Value<int> flags = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<bool> excluded = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CupsCompanion(
                id: id,
                ownerId: ownerId,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                kind: kind,
                bagId: bagId,
                beanId: beanId,
                venueId: venueId,
                methodId: methodId,
                brewedAt: brewedAt,
                startKind: startKind,
                startRefId: startRefId,
                doseG: doseG,
                waterOrYieldG: waterOrYieldG,
                targetOutG: targetOutG,
                targetTimeS: targetTimeS,
                grinderId: grinderId,
                grindSetting: grindSetting,
                tempC: tempC,
                tempLevel: tempLevel,
                totalTimeS: totalTimeS,
                paperId: paperId,
                waterId: waterId,
                valuesJson: valuesJson,
                drinkType: drinkType,
                milkType: milkType,
                milkG: milkG,
                grade: grade,
                sweetness: sweetness,
                acidity: acidity,
                bitterness: bitterness,
                body: body,
                clarity: clarity,
                finish: finish,
                balance: balance,
                astringency: astringency,
                flags: flags,
                notes: notes,
                excluded: excluded,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String?> ownerId = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                required CupKind kind,
                Value<String?> bagId = const Value.absent(),
                Value<String?> beanId = const Value.absent(),
                Value<String?> venueId = const Value.absent(),
                Value<String?> methodId = const Value.absent(),
                required DateTime brewedAt,
                Value<StartKind?> startKind = const Value.absent(),
                Value<String?> startRefId = const Value.absent(),
                Value<double?> doseG = const Value.absent(),
                Value<double?> waterOrYieldG = const Value.absent(),
                Value<double?> targetOutG = const Value.absent(),
                Value<int?> targetTimeS = const Value.absent(),
                Value<String?> grinderId = const Value.absent(),
                Value<int?> grindSetting = const Value.absent(),
                Value<double?> tempC = const Value.absent(),
                Value<String?> tempLevel = const Value.absent(),
                Value<int?> totalTimeS = const Value.absent(),
                Value<String?> paperId = const Value.absent(),
                Value<String?> waterId = const Value.absent(),
                Value<String?> valuesJson = const Value.absent(),
                Value<String?> drinkType = const Value.absent(),
                Value<String?> milkType = const Value.absent(),
                Value<double?> milkG = const Value.absent(),
                Value<double?> grade = const Value.absent(),
                Value<double?> sweetness = const Value.absent(),
                Value<double?> acidity = const Value.absent(),
                Value<double?> bitterness = const Value.absent(),
                Value<double?> body = const Value.absent(),
                Value<double?> clarity = const Value.absent(),
                Value<double?> finish = const Value.absent(),
                Value<double?> balance = const Value.absent(),
                Value<double?> astringency = const Value.absent(),
                Value<int> flags = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<bool> excluded = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CupsCompanion.insert(
                id: id,
                ownerId: ownerId,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                kind: kind,
                bagId: bagId,
                beanId: beanId,
                venueId: venueId,
                methodId: methodId,
                brewedAt: brewedAt,
                startKind: startKind,
                startRefId: startRefId,
                doseG: doseG,
                waterOrYieldG: waterOrYieldG,
                targetOutG: targetOutG,
                targetTimeS: targetTimeS,
                grinderId: grinderId,
                grindSetting: grindSetting,
                tempC: tempC,
                tempLevel: tempLevel,
                totalTimeS: totalTimeS,
                paperId: paperId,
                waterId: waterId,
                valuesJson: valuesJson,
                drinkType: drinkType,
                milkType: milkType,
                milkG: milkG,
                grade: grade,
                sweetness: sweetness,
                acidity: acidity,
                bitterness: bitterness,
                body: body,
                clarity: clarity,
                finish: finish,
                balance: balance,
                astringency: astringency,
                flags: flags,
                notes: notes,
                excluded: excluded,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CupsTable, Cup>(table),
                  $$CupsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                bagId = false,
                beanId = false,
                venueId = false,
                methodId = false,
                grinderId = false,
                paperId = false,
                waterId = false,
                stockMovementsRefs = false,
                cupFlavoursRefs = false,
                suggestionsRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (stockMovementsRefs) db.stockMovements,
                    if (cupFlavoursRefs) db.cupFlavours,
                    if (suggestionsRefs) db.suggestions,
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
                        if (bagId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.bagId,
                            referencedTable: $$CupsTableReferences._bagIdTable(
                              db,
                            ),
                            referencedColumn: $$CupsTableReferences
                                ._bagIdTable(db)
                                .id,
                          ) as T;
                        }
                        if (beanId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.beanId,
                            referencedTable: $$CupsTableReferences._beanIdTable(
                              db,
                            ),
                            referencedColumn: $$CupsTableReferences
                                ._beanIdTable(db)
                                .id,
                          ) as T;
                        }
                        if (venueId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.venueId,
                            referencedTable: $$CupsTableReferences
                                ._venueIdTable(db),
                            referencedColumn: $$CupsTableReferences
                                ._venueIdTable(db)
                                .id,
                          ) as T;
                        }
                        if (methodId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.methodId,
                            referencedTable: $$CupsTableReferences
                                ._methodIdTable(db),
                            referencedColumn: $$CupsTableReferences
                                ._methodIdTable(db)
                                .id,
                          ) as T;
                        }
                        if (grinderId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.grinderId,
                            referencedTable: $$CupsTableReferences
                                ._grinderIdTable(db),
                            referencedColumn: $$CupsTableReferences
                                ._grinderIdTable(db)
                                .id,
                          ) as T;
                        }
                        if (paperId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.paperId,
                            referencedTable: $$CupsTableReferences
                                ._paperIdTable(db),
                            referencedColumn: $$CupsTableReferences
                                ._paperIdTable(db)
                                .id,
                          ) as T;
                        }
                        if (waterId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.waterId,
                            referencedTable: $$CupsTableReferences
                                ._waterIdTable(db),
                            referencedColumn: $$CupsTableReferences
                                ._waterIdTable(db)
                                .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (stockMovementsRefs)
                        await $_getPrefetchedDataByColumns<
                          Cup,
                          $CupsTable,
                          StockMovement,
                          $StockMovementsTable
                        >(
                          currentTable: table,
                          referencedTable: $$CupsTableReferences
                              ._stockMovementsRefsTable(db),
                          managerFromTypedResult: (p0) => $$CupsTableReferences(
                            db,
                            table,
                            p0,
                          ).stockMovementsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'cup_id',
                          typedResults: items,
                        ),
                      if (cupFlavoursRefs)
                        await $_getPrefetchedDataByColumns<
                          Cup,
                          $CupsTable,
                          CupFlavour,
                          $CupFlavoursTable
                        >(
                          currentTable: table,
                          referencedTable: $$CupsTableReferences
                              ._cupFlavoursRefsTable(db),
                          managerFromTypedResult: (p0) => $$CupsTableReferences(
                            db,
                            table,
                            p0,
                          ).cupFlavoursRefs,
                          currentColumn: 'id',
                          referencedColumn: 'cup_id',
                          typedResults: items,
                        ),
                      if (suggestionsRefs)
                        await $_getPrefetchedDataByColumns<
                          Cup,
                          $CupsTable,
                          Suggestion,
                          $SuggestionsTable
                        >(
                          currentTable: table,
                          referencedTable: $$CupsTableReferences
                              ._suggestionsRefsTable(db),
                          managerFromTypedResult: (p0) => $$CupsTableReferences(
                            db,
                            table,
                            p0,
                          ).suggestionsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'followed_by_cup_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$CupsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CupsTable,
      Cup,
      $$CupsTableFilterComposer,
      $$CupsTableOrderingComposer,
      $$CupsTableAnnotationComposer,
      $$CupsTableCreateCompanionBuilder,
      $$CupsTableUpdateCompanionBuilder,
      (Cup, $$CupsTableReferences),
      Cup,
      PrefetchHooks Function({
        bool bagId,
        bool beanId,
        bool venueId,
        bool methodId,
        bool grinderId,
        bool paperId,
        bool waterId,
        bool stockMovementsRefs,
        bool cupFlavoursRefs,
        bool suggestionsRefs,
      })
    >;
typedef $$StockMovementsTableCreateCompanionBuilder =
    StockMovementsCompanion Function({
      Value<String> id,
      Value<String?> ownerId,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<DateTime?> deletedAt,
      required String bagId,
      required double deltaG,
      required StockReason reason,
      Value<String?> cupId,
      Value<int> rowid,
    });
typedef $$StockMovementsTableUpdateCompanionBuilder =
    StockMovementsCompanion Function({
      Value<String> id,
      Value<String?> ownerId,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<DateTime?> deletedAt,
      Value<String> bagId,
      Value<double> deltaG,
      Value<StockReason> reason,
      Value<String?> cupId,
      Value<int> rowid,
    });

final class $$StockMovementsTableReferences
    extends BaseReferences<_$AppDatabase, $StockMovementsTable, StockMovement> {
  $$StockMovementsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $BagsTable _bagIdTable(_$AppDatabase db) =>
      db.bags.createAlias('stock_movements__bag_id__bags__id');

  $$BagsTableProcessedTableManager get bagId {
    final $_column = $_itemColumn<String>('bag_id')!;

    final manager = $$BagsTableTableManager(
      $_db,
      $_db.bags,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_bagIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $CupsTable _cupIdTable(_$AppDatabase db) =>
      db.cups.createAlias('stock_movements__cup_id__cups__id');

  $$CupsTableProcessedTableManager? get cupId {
    final $_column = $_itemColumn<String>('cup_id');
    if ($_column == null) return null;
    final manager = $$CupsTableTableManager(
      $_db,
      $_db.cups,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_cupIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$StockMovementsTableFilterComposer
    extends Composer<_$AppDatabase, $StockMovementsTable> {
  $$StockMovementsTableFilterComposer({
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

  ColumnFilters<String> get ownerId => $composableBuilder(
    column: $table.ownerId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get deltaG => $composableBuilder(
    column: $table.deltaG,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<StockReason, StockReason, String> get reason =>
      $composableBuilder(
        column: $table.reason,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  $$BagsTableFilterComposer get bagId {
    final $$BagsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.bagId,
      referencedTable: $db.bags,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BagsTableFilterComposer(
            $db: $db,
            $table: $db.bags,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$CupsTableFilterComposer get cupId {
    final $$CupsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.cupId,
      referencedTable: $db.cups,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CupsTableFilterComposer(
            $db: $db,
            $table: $db.cups,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$StockMovementsTableOrderingComposer
    extends Composer<_$AppDatabase, $StockMovementsTable> {
  $$StockMovementsTableOrderingComposer({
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

  ColumnOrderings<String> get ownerId => $composableBuilder(
    column: $table.ownerId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get deltaG => $composableBuilder(
    column: $table.deltaG,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get reason => $composableBuilder(
    column: $table.reason,
    builder: (column) => ColumnOrderings(column),
  );

  $$BagsTableOrderingComposer get bagId {
    final $$BagsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.bagId,
      referencedTable: $db.bags,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BagsTableOrderingComposer(
            $db: $db,
            $table: $db.bags,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$CupsTableOrderingComposer get cupId {
    final $$CupsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.cupId,
      referencedTable: $db.cups,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CupsTableOrderingComposer(
            $db: $db,
            $table: $db.cups,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$StockMovementsTableAnnotationComposer
    extends Composer<_$AppDatabase, $StockMovementsTable> {
  $$StockMovementsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get ownerId =>
      $composableBuilder(column: $table.ownerId, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumn<double> get deltaG =>
      $composableBuilder(column: $table.deltaG, builder: (column) => column);

  GeneratedColumnWithTypeConverter<StockReason, String> get reason =>
      $composableBuilder(column: $table.reason, builder: (column) => column);

  $$BagsTableAnnotationComposer get bagId {
    final $$BagsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.bagId,
      referencedTable: $db.bags,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BagsTableAnnotationComposer(
            $db: $db,
            $table: $db.bags,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$CupsTableAnnotationComposer get cupId {
    final $$CupsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.cupId,
      referencedTable: $db.cups,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CupsTableAnnotationComposer(
            $db: $db,
            $table: $db.cups,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$StockMovementsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $StockMovementsTable,
          StockMovement,
          $$StockMovementsTableFilterComposer,
          $$StockMovementsTableOrderingComposer,
          $$StockMovementsTableAnnotationComposer,
          $$StockMovementsTableCreateCompanionBuilder,
          $$StockMovementsTableUpdateCompanionBuilder,
          (StockMovement, $$StockMovementsTableReferences),
          StockMovement,
          PrefetchHooks Function({bool bagId, bool cupId})
        > {
  $$StockMovementsTableTableManager(
    _$AppDatabase db,
    $StockMovementsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$StockMovementsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$StockMovementsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$StockMovementsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String?> ownerId = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<String> bagId = const Value.absent(),
                Value<double> deltaG = const Value.absent(),
                Value<StockReason> reason = const Value.absent(),
                Value<String?> cupId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => StockMovementsCompanion(
                id: id,
                ownerId: ownerId,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                bagId: bagId,
                deltaG: deltaG,
                reason: reason,
                cupId: cupId,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String?> ownerId = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                required String bagId,
                required double deltaG,
                required StockReason reason,
                Value<String?> cupId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => StockMovementsCompanion.insert(
                id: id,
                ownerId: ownerId,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                bagId: bagId,
                deltaG: deltaG,
                reason: reason,
                cupId: cupId,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$StockMovementsTable, StockMovement>(table),
                  $$StockMovementsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({bagId = false, cupId = false}) {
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
                    if (bagId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.bagId,
                        referencedTable: $$StockMovementsTableReferences
                            ._bagIdTable(db),
                        referencedColumn: $$StockMovementsTableReferences
                            ._bagIdTable(db)
                            .id,
                      ) as T;
                    }
                    if (cupId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.cupId,
                        referencedTable: $$StockMovementsTableReferences
                            ._cupIdTable(db),
                        referencedColumn: $$StockMovementsTableReferences
                            ._cupIdTable(db)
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

typedef $$StockMovementsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $StockMovementsTable,
      StockMovement,
      $$StockMovementsTableFilterComposer,
      $$StockMovementsTableOrderingComposer,
      $$StockMovementsTableAnnotationComposer,
      $$StockMovementsTableCreateCompanionBuilder,
      $$StockMovementsTableUpdateCompanionBuilder,
      (StockMovement, $$StockMovementsTableReferences),
      StockMovement,
      PrefetchHooks Function({bool bagId, bool cupId})
    >;
typedef $$RecipesTableCreateCompanionBuilder = RecipesCompanion Function({
  Value<String> id,
  Value<String?> ownerId,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  Value<DateTime?> deletedAt,
  Value<String?> code,
  required String methodId,
  required String name,
  required double ratio,
  Value<double?> doseG,
  Value<int?> targetTimeMinS,
  Value<int?> targetTimeMaxS,
  Value<String?> agitation,
  Value<String> phasesJson,
  Value<int> rowid,
});
typedef $$RecipesTableUpdateCompanionBuilder = RecipesCompanion Function({
  Value<String> id,
  Value<String?> ownerId,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  Value<DateTime?> deletedAt,
  Value<String?> code,
  Value<String> methodId,
  Value<String> name,
  Value<double> ratio,
  Value<double?> doseG,
  Value<int?> targetTimeMinS,
  Value<int?> targetTimeMaxS,
  Value<String?> agitation,
  Value<String> phasesJson,
  Value<int> rowid,
});

final class $$RecipesTableReferences
    extends BaseReferences<_$AppDatabase, $RecipesTable, Recipe> {
  $$RecipesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $MethodDefinitionsTable _methodIdTable(_$AppDatabase db) => db
      .methodDefinitions
      .createAlias('recipes__method_id__method_definitions__id');

  $$MethodDefinitionsTableProcessedTableManager get methodId {
    final $_column = $_itemColumn<String>('method_id')!;

    final manager = $$MethodDefinitionsTableTableManager(
      $_db,
      $_db.methodDefinitions,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_methodIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$RecipesTableFilterComposer
    extends Composer<_$AppDatabase, $RecipesTable> {
  $$RecipesTableFilterComposer({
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

  ColumnFilters<String> get ownerId => $composableBuilder(
    column: $table.ownerId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get code => $composableBuilder(
    column: $table.code,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get ratio => $composableBuilder(
    column: $table.ratio,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get doseG => $composableBuilder(
    column: $table.doseG,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get targetTimeMinS => $composableBuilder(
    column: $table.targetTimeMinS,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get targetTimeMaxS => $composableBuilder(
    column: $table.targetTimeMaxS,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get agitation => $composableBuilder(
    column: $table.agitation,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get phasesJson => $composableBuilder(
    column: $table.phasesJson,
    builder: (column) => ColumnFilters(column),
  );

  $$MethodDefinitionsTableFilterComposer get methodId {
    final $$MethodDefinitionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.methodId,
      referencedTable: $db.methodDefinitions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MethodDefinitionsTableFilterComposer(
            $db: $db,
            $table: $db.methodDefinitions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$RecipesTableOrderingComposer
    extends Composer<_$AppDatabase, $RecipesTable> {
  $$RecipesTableOrderingComposer({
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

  ColumnOrderings<String> get ownerId => $composableBuilder(
    column: $table.ownerId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get code => $composableBuilder(
    column: $table.code,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get ratio => $composableBuilder(
    column: $table.ratio,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get doseG => $composableBuilder(
    column: $table.doseG,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get targetTimeMinS => $composableBuilder(
    column: $table.targetTimeMinS,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get targetTimeMaxS => $composableBuilder(
    column: $table.targetTimeMaxS,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get agitation => $composableBuilder(
    column: $table.agitation,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get phasesJson => $composableBuilder(
    column: $table.phasesJson,
    builder: (column) => ColumnOrderings(column),
  );

  $$MethodDefinitionsTableOrderingComposer get methodId {
    final $$MethodDefinitionsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.methodId,
      referencedTable: $db.methodDefinitions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MethodDefinitionsTableOrderingComposer(
            $db: $db,
            $table: $db.methodDefinitions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$RecipesTableAnnotationComposer
    extends Composer<_$AppDatabase, $RecipesTable> {
  $$RecipesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get ownerId =>
      $composableBuilder(column: $table.ownerId, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumn<String> get code =>
      $composableBuilder(column: $table.code, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<double> get ratio =>
      $composableBuilder(column: $table.ratio, builder: (column) => column);

  GeneratedColumn<double> get doseG =>
      $composableBuilder(column: $table.doseG, builder: (column) => column);

  GeneratedColumn<int> get targetTimeMinS => $composableBuilder(
    column: $table.targetTimeMinS,
    builder: (column) => column,
  );

  GeneratedColumn<int> get targetTimeMaxS => $composableBuilder(
    column: $table.targetTimeMaxS,
    builder: (column) => column,
  );

  GeneratedColumn<String> get agitation =>
      $composableBuilder(column: $table.agitation, builder: (column) => column);

  GeneratedColumn<String> get phasesJson => $composableBuilder(
    column: $table.phasesJson,
    builder: (column) => column,
  );

  $$MethodDefinitionsTableAnnotationComposer get methodId {
    final $$MethodDefinitionsTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.methodId,
          referencedTable: $db.methodDefinitions,
          getReferencedColumn: (t) => t.id,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$MethodDefinitionsTableAnnotationComposer(
                $db: $db,
                $table: $db.methodDefinitions,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return composer;
  }
}

class $$RecipesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $RecipesTable,
          Recipe,
          $$RecipesTableFilterComposer,
          $$RecipesTableOrderingComposer,
          $$RecipesTableAnnotationComposer,
          $$RecipesTableCreateCompanionBuilder,
          $$RecipesTableUpdateCompanionBuilder,
          (Recipe, $$RecipesTableReferences),
          Recipe,
          PrefetchHooks Function({bool methodId})
        > {
  $$RecipesTableTableManager(_$AppDatabase db, $RecipesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$RecipesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$RecipesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$RecipesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String?> ownerId = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<String?> code = const Value.absent(),
                Value<String> methodId = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<double> ratio = const Value.absent(),
                Value<double?> doseG = const Value.absent(),
                Value<int?> targetTimeMinS = const Value.absent(),
                Value<int?> targetTimeMaxS = const Value.absent(),
                Value<String?> agitation = const Value.absent(),
                Value<String> phasesJson = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => RecipesCompanion(
                id: id,
                ownerId: ownerId,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                code: code,
                methodId: methodId,
                name: name,
                ratio: ratio,
                doseG: doseG,
                targetTimeMinS: targetTimeMinS,
                targetTimeMaxS: targetTimeMaxS,
                agitation: agitation,
                phasesJson: phasesJson,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String?> ownerId = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<String?> code = const Value.absent(),
                required String methodId,
                required String name,
                required double ratio,
                Value<double?> doseG = const Value.absent(),
                Value<int?> targetTimeMinS = const Value.absent(),
                Value<int?> targetTimeMaxS = const Value.absent(),
                Value<String?> agitation = const Value.absent(),
                Value<String> phasesJson = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => RecipesCompanion.insert(
                id: id,
                ownerId: ownerId,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                code: code,
                methodId: methodId,
                name: name,
                ratio: ratio,
                doseG: doseG,
                targetTimeMinS: targetTimeMinS,
                targetTimeMaxS: targetTimeMaxS,
                agitation: agitation,
                phasesJson: phasesJson,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$RecipesTable, Recipe>(table),
                  $$RecipesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({methodId = false}) {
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
                    if (methodId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.methodId,
                        referencedTable: $$RecipesTableReferences
                            ._methodIdTable(db),
                        referencedColumn: $$RecipesTableReferences
                            ._methodIdTable(db)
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

typedef $$RecipesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $RecipesTable,
      Recipe,
      $$RecipesTableFilterComposer,
      $$RecipesTableOrderingComposer,
      $$RecipesTableAnnotationComposer,
      $$RecipesTableCreateCompanionBuilder,
      $$RecipesTableUpdateCompanionBuilder,
      (Recipe, $$RecipesTableReferences),
      Recipe,
      PrefetchHooks Function({bool methodId})
    >;
typedef $$CupFlavoursTableCreateCompanionBuilder =
    CupFlavoursCompanion Function({
      required String cupId,
      required String flavour,
      Value<int> rowid,
    });
typedef $$CupFlavoursTableUpdateCompanionBuilder =
    CupFlavoursCompanion Function({
      Value<String> cupId,
      Value<String> flavour,
      Value<int> rowid,
    });

final class $$CupFlavoursTableReferences
    extends BaseReferences<_$AppDatabase, $CupFlavoursTable, CupFlavour> {
  $$CupFlavoursTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $CupsTable _cupIdTable(_$AppDatabase db) =>
      db.cups.createAlias('cup_flavours__cup_id__cups__id');

  $$CupsTableProcessedTableManager get cupId {
    final $_column = $_itemColumn<String>('cup_id')!;

    final manager = $$CupsTableTableManager(
      $_db,
      $_db.cups,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_cupIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$CupFlavoursTableFilterComposer
    extends Composer<_$AppDatabase, $CupFlavoursTable> {
  $$CupFlavoursTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get flavour => $composableBuilder(
    column: $table.flavour,
    builder: (column) => ColumnFilters(column),
  );

  $$CupsTableFilterComposer get cupId {
    final $$CupsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.cupId,
      referencedTable: $db.cups,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CupsTableFilterComposer(
            $db: $db,
            $table: $db.cups,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$CupFlavoursTableOrderingComposer
    extends Composer<_$AppDatabase, $CupFlavoursTable> {
  $$CupFlavoursTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get flavour => $composableBuilder(
    column: $table.flavour,
    builder: (column) => ColumnOrderings(column),
  );

  $$CupsTableOrderingComposer get cupId {
    final $$CupsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.cupId,
      referencedTable: $db.cups,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CupsTableOrderingComposer(
            $db: $db,
            $table: $db.cups,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$CupFlavoursTableAnnotationComposer
    extends Composer<_$AppDatabase, $CupFlavoursTable> {
  $$CupFlavoursTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get flavour =>
      $composableBuilder(column: $table.flavour, builder: (column) => column);

  $$CupsTableAnnotationComposer get cupId {
    final $$CupsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.cupId,
      referencedTable: $db.cups,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CupsTableAnnotationComposer(
            $db: $db,
            $table: $db.cups,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$CupFlavoursTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CupFlavoursTable,
          CupFlavour,
          $$CupFlavoursTableFilterComposer,
          $$CupFlavoursTableOrderingComposer,
          $$CupFlavoursTableAnnotationComposer,
          $$CupFlavoursTableCreateCompanionBuilder,
          $$CupFlavoursTableUpdateCompanionBuilder,
          (CupFlavour, $$CupFlavoursTableReferences),
          CupFlavour,
          PrefetchHooks Function({bool cupId})
        > {
  $$CupFlavoursTableTableManager(_$AppDatabase db, $CupFlavoursTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CupFlavoursTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CupFlavoursTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CupFlavoursTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> cupId = const Value.absent(),
                Value<String> flavour = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CupFlavoursCompanion(
                cupId: cupId,
                flavour: flavour,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String cupId,
                required String flavour,
                Value<int> rowid = const Value.absent(),
              }) => CupFlavoursCompanion.insert(
                cupId: cupId,
                flavour: flavour,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CupFlavoursTable, CupFlavour>(table),
                  $$CupFlavoursTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({cupId = false}) {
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
                    if (cupId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.cupId,
                        referencedTable: $$CupFlavoursTableReferences
                            ._cupIdTable(db),
                        referencedColumn: $$CupFlavoursTableReferences
                            ._cupIdTable(db)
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

typedef $$CupFlavoursTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CupFlavoursTable,
      CupFlavour,
      $$CupFlavoursTableFilterComposer,
      $$CupFlavoursTableOrderingComposer,
      $$CupFlavoursTableAnnotationComposer,
      $$CupFlavoursTableCreateCompanionBuilder,
      $$CupFlavoursTableUpdateCompanionBuilder,
      (CupFlavour, $$CupFlavoursTableReferences),
      CupFlavour,
      PrefetchHooks Function({bool cupId})
    >;
typedef $$SuggestionsTableCreateCompanionBuilder =
    SuggestionsCompanion Function({
      Value<String> id,
      Value<String?> ownerId,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<DateTime?> deletedAt,
      required String bagId,
      required String methodId,
      required String ruleId,
      required String payloadJson,
      Value<String?> followedByCupId,
      Value<SuggestionOutcome?> outcome,
      Value<int> rowid,
    });
typedef $$SuggestionsTableUpdateCompanionBuilder =
    SuggestionsCompanion Function({
      Value<String> id,
      Value<String?> ownerId,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<DateTime?> deletedAt,
      Value<String> bagId,
      Value<String> methodId,
      Value<String> ruleId,
      Value<String> payloadJson,
      Value<String?> followedByCupId,
      Value<SuggestionOutcome?> outcome,
      Value<int> rowid,
    });

final class $$SuggestionsTableReferences
    extends BaseReferences<_$AppDatabase, $SuggestionsTable, Suggestion> {
  $$SuggestionsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $BagsTable _bagIdTable(_$AppDatabase db) =>
      db.bags.createAlias('suggestions__bag_id__bags__id');

  $$BagsTableProcessedTableManager get bagId {
    final $_column = $_itemColumn<String>('bag_id')!;

    final manager = $$BagsTableTableManager(
      $_db,
      $_db.bags,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_bagIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $MethodDefinitionsTable _methodIdTable(_$AppDatabase db) => db
      .methodDefinitions
      .createAlias('suggestions__method_id__method_definitions__id');

  $$MethodDefinitionsTableProcessedTableManager get methodId {
    final $_column = $_itemColumn<String>('method_id')!;

    final manager = $$MethodDefinitionsTableTableManager(
      $_db,
      $_db.methodDefinitions,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_methodIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $CupsTable _followedByCupIdTable(_$AppDatabase db) =>
      db.cups.createAlias('suggestions__followed_by_cup_id__cups__id');

  $$CupsTableProcessedTableManager? get followedByCupId {
    final $_column = $_itemColumn<String>('followed_by_cup_id');
    if ($_column == null) return null;
    final manager = $$CupsTableTableManager(
      $_db,
      $_db.cups,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_followedByCupIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$SuggestionsTableFilterComposer
    extends Composer<_$AppDatabase, $SuggestionsTable> {
  $$SuggestionsTableFilterComposer({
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

  ColumnFilters<String> get ownerId => $composableBuilder(
    column: $table.ownerId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get ruleId => $composableBuilder(
    column: $table.ruleId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get payloadJson => $composableBuilder(
    column: $table.payloadJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<SuggestionOutcome?, SuggestionOutcome, String>
  get outcome => $composableBuilder(
    column: $table.outcome,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  $$BagsTableFilterComposer get bagId {
    final $$BagsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.bagId,
      referencedTable: $db.bags,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BagsTableFilterComposer(
            $db: $db,
            $table: $db.bags,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$MethodDefinitionsTableFilterComposer get methodId {
    final $$MethodDefinitionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.methodId,
      referencedTable: $db.methodDefinitions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MethodDefinitionsTableFilterComposer(
            $db: $db,
            $table: $db.methodDefinitions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$CupsTableFilterComposer get followedByCupId {
    final $$CupsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.followedByCupId,
      referencedTable: $db.cups,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CupsTableFilterComposer(
            $db: $db,
            $table: $db.cups,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SuggestionsTableOrderingComposer
    extends Composer<_$AppDatabase, $SuggestionsTable> {
  $$SuggestionsTableOrderingComposer({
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

  ColumnOrderings<String> get ownerId => $composableBuilder(
    column: $table.ownerId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get ruleId => $composableBuilder(
    column: $table.ruleId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get payloadJson => $composableBuilder(
    column: $table.payloadJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get outcome => $composableBuilder(
    column: $table.outcome,
    builder: (column) => ColumnOrderings(column),
  );

  $$BagsTableOrderingComposer get bagId {
    final $$BagsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.bagId,
      referencedTable: $db.bags,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BagsTableOrderingComposer(
            $db: $db,
            $table: $db.bags,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$MethodDefinitionsTableOrderingComposer get methodId {
    final $$MethodDefinitionsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.methodId,
      referencedTable: $db.methodDefinitions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MethodDefinitionsTableOrderingComposer(
            $db: $db,
            $table: $db.methodDefinitions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$CupsTableOrderingComposer get followedByCupId {
    final $$CupsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.followedByCupId,
      referencedTable: $db.cups,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CupsTableOrderingComposer(
            $db: $db,
            $table: $db.cups,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SuggestionsTableAnnotationComposer
    extends Composer<_$AppDatabase, $SuggestionsTable> {
  $$SuggestionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get ownerId =>
      $composableBuilder(column: $table.ownerId, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);

  GeneratedColumn<String> get ruleId =>
      $composableBuilder(column: $table.ruleId, builder: (column) => column);

  GeneratedColumn<String> get payloadJson => $composableBuilder(
    column: $table.payloadJson,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<SuggestionOutcome?, String> get outcome =>
      $composableBuilder(column: $table.outcome, builder: (column) => column);

  $$BagsTableAnnotationComposer get bagId {
    final $$BagsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.bagId,
      referencedTable: $db.bags,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BagsTableAnnotationComposer(
            $db: $db,
            $table: $db.bags,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$MethodDefinitionsTableAnnotationComposer get methodId {
    final $$MethodDefinitionsTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.methodId,
          referencedTable: $db.methodDefinitions,
          getReferencedColumn: (t) => t.id,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$MethodDefinitionsTableAnnotationComposer(
                $db: $db,
                $table: $db.methodDefinitions,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return composer;
  }

  $$CupsTableAnnotationComposer get followedByCupId {
    final $$CupsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.followedByCupId,
      referencedTable: $db.cups,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CupsTableAnnotationComposer(
            $db: $db,
            $table: $db.cups,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SuggestionsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SuggestionsTable,
          Suggestion,
          $$SuggestionsTableFilterComposer,
          $$SuggestionsTableOrderingComposer,
          $$SuggestionsTableAnnotationComposer,
          $$SuggestionsTableCreateCompanionBuilder,
          $$SuggestionsTableUpdateCompanionBuilder,
          (Suggestion, $$SuggestionsTableReferences),
          Suggestion,
          PrefetchHooks Function({
            bool bagId,
            bool methodId,
            bool followedByCupId,
          })
        > {
  $$SuggestionsTableTableManager(_$AppDatabase db, $SuggestionsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SuggestionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SuggestionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SuggestionsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String?> ownerId = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                Value<String> bagId = const Value.absent(),
                Value<String> methodId = const Value.absent(),
                Value<String> ruleId = const Value.absent(),
                Value<String> payloadJson = const Value.absent(),
                Value<String?> followedByCupId = const Value.absent(),
                Value<SuggestionOutcome?> outcome = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SuggestionsCompanion(
                id: id,
                ownerId: ownerId,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                bagId: bagId,
                methodId: methodId,
                ruleId: ruleId,
                payloadJson: payloadJson,
                followedByCupId: followedByCupId,
                outcome: outcome,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String?> ownerId = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<DateTime?> deletedAt = const Value.absent(),
                required String bagId,
                required String methodId,
                required String ruleId,
                required String payloadJson,
                Value<String?> followedByCupId = const Value.absent(),
                Value<SuggestionOutcome?> outcome = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SuggestionsCompanion.insert(
                id: id,
                ownerId: ownerId,
                createdAt: createdAt,
                updatedAt: updatedAt,
                deletedAt: deletedAt,
                bagId: bagId,
                methodId: methodId,
                ruleId: ruleId,
                payloadJson: payloadJson,
                followedByCupId: followedByCupId,
                outcome: outcome,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SuggestionsTable, Suggestion>(table),
                  $$SuggestionsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({bagId = false, methodId = false, followedByCupId = false}) {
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
                        if (bagId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.bagId,
                            referencedTable: $$SuggestionsTableReferences
                                ._bagIdTable(db),
                            referencedColumn: $$SuggestionsTableReferences
                                ._bagIdTable(db)
                                .id,
                          ) as T;
                        }
                        if (methodId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.methodId,
                            referencedTable: $$SuggestionsTableReferences
                                ._methodIdTable(db),
                            referencedColumn: $$SuggestionsTableReferences
                                ._methodIdTable(db)
                                .id,
                          ) as T;
                        }
                        if (followedByCupId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.followedByCupId,
                            referencedTable: $$SuggestionsTableReferences
                                ._followedByCupIdTable(db),
                            referencedColumn: $$SuggestionsTableReferences
                                ._followedByCupIdTable(db)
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

typedef $$SuggestionsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SuggestionsTable,
      Suggestion,
      $$SuggestionsTableFilterComposer,
      $$SuggestionsTableOrderingComposer,
      $$SuggestionsTableAnnotationComposer,
      $$SuggestionsTableCreateCompanionBuilder,
      $$SuggestionsTableUpdateCompanionBuilder,
      (Suggestion, $$SuggestionsTableReferences),
      Suggestion,
      PrefetchHooks Function({bool bagId, bool methodId, bool followedByCupId})
    >;
typedef $$SettingsTableCreateCompanionBuilder = SettingsCompanion Function({
  required String key,
  required String value,
  Value<DateTime> updatedAt,
  Value<int> rowid,
});
typedef $$SettingsTableUpdateCompanionBuilder = SettingsCompanion Function({
  Value<String> key,
  Value<String> value,
  Value<DateTime> updatedAt,
  Value<int> rowid,
});

class $$SettingsTableFilterComposer
    extends Composer<_$AppDatabase, $SettingsTable> {
  $$SettingsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SettingsTableOrderingComposer
    extends Composer<_$AppDatabase, $SettingsTable> {
  $$SettingsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SettingsTableAnnotationComposer
    extends Composer<_$AppDatabase, $SettingsTable> {
  $$SettingsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get key =>
      $composableBuilder(column: $table.key, builder: (column) => column);

  GeneratedColumn<String> get value =>
      $composableBuilder(column: $table.value, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$SettingsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SettingsTable,
          Setting,
          $$SettingsTableFilterComposer,
          $$SettingsTableOrderingComposer,
          $$SettingsTableAnnotationComposer,
          $$SettingsTableCreateCompanionBuilder,
          $$SettingsTableUpdateCompanionBuilder,
          (Setting, BaseReferences<_$AppDatabase, $SettingsTable, Setting>),
          Setting,
          PrefetchHooks Function()
        > {
  $$SettingsTableTableManager(_$AppDatabase db, $SettingsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SettingsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SettingsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SettingsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> key = const Value.absent(),
                Value<String> value = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SettingsCompanion(
                key: key,
                value: value,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String key,
                required String value,
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SettingsCompanion.insert(
                key: key,
                value: value,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SettingsTable, Setting>(table),
                  BaseReferences<_$AppDatabase, $SettingsTable, Setting>(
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

typedef $$SettingsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SettingsTable,
      Setting,
      $$SettingsTableFilterComposer,
      $$SettingsTableOrderingComposer,
      $$SettingsTableAnnotationComposer,
      $$SettingsTableCreateCompanionBuilder,
      $$SettingsTableUpdateCompanionBuilder,
      (Setting, BaseReferences<_$AppDatabase, $SettingsTable, Setting>),
      Setting,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$RoastersTableTableManager get roasters =>
      $$RoastersTableTableManager(_db, _db.roasters);
  $$BeansTableTableManager get beans =>
      $$BeansTableTableManager(_db, _db.beans);
  $$BeanCountriesTableTableManager get beanCountries =>
      $$BeanCountriesTableTableManager(_db, _db.beanCountries);
  $$BeanVarietiesTableTableManager get beanVarieties =>
      $$BeanVarietiesTableTableManager(_db, _db.beanVarieties);
  $$BeanRoasterNotesTableTableManager get beanRoasterNotes =>
      $$BeanRoasterNotesTableTableManager(_db, _db.beanRoasterNotes);
  $$BagsTableTableManager get bags => $$BagsTableTableManager(_db, _db.bags);
  $$FreezePeriodsTableTableManager get freezePeriods =>
      $$FreezePeriodsTableTableManager(_db, _db.freezePeriods);
  $$VenuesTableTableManager get venues =>
      $$VenuesTableTableManager(_db, _db.venues);
  $$MethodDefinitionsTableTableManager get methodDefinitions =>
      $$MethodDefinitionsTableTableManager(_db, _db.methodDefinitions);
  $$GearTableTableManager get gear => $$GearTableTableManager(_db, _db.gear);
  $$CupsTableTableManager get cups => $$CupsTableTableManager(_db, _db.cups);
  $$StockMovementsTableTableManager get stockMovements =>
      $$StockMovementsTableTableManager(_db, _db.stockMovements);
  $$RecipesTableTableManager get recipes =>
      $$RecipesTableTableManager(_db, _db.recipes);
  $$CupFlavoursTableTableManager get cupFlavours =>
      $$CupFlavoursTableTableManager(_db, _db.cupFlavours);
  $$SuggestionsTableTableManager get suggestions =>
      $$SuggestionsTableTableManager(_db, _db.suggestions);
  $$SettingsTableTableManager get settings =>
      $$SettingsTableTableManager(_db, _db.settings);
}
