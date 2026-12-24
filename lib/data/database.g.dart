// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'database.dart';

// ignore_for_file: type=lint
class $MembersTable extends Members with TableInfo<$MembersTable, Member> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MembersTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedByMeta = const VerificationMeta(
    'updatedBy',
  );
  @override
  late final GeneratedColumn<String> updatedBy = GeneratedColumn<String>(
    'updated_by',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedMeta = const VerificationMeta(
    'deleted',
  );
  @override
  late final GeneratedColumn<bool> deleted = GeneratedColumn<bool>(
    'deleted',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("deleted" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<Day?, String> birthDate =
      GeneratedColumn<String>(
        'birth_date',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      ).withConverter<Day?>($MembersTable.$converterbirthDaten);
  @override
  late final GeneratedColumnWithTypeConverter<Sex?, String> sex =
      GeneratedColumn<String>(
        'sex',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      ).withConverter<Sex?>($MembersTable.$convertersexn);
  static const VerificationMeta _colorMeta = const VerificationMeta('color');
  @override
  late final GeneratedColumn<int> color = GeneratedColumn<int>(
    'color',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<Set<MeasurementType>, String>
  tracked = GeneratedColumn<String>(
    'tracked',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  ).withConverter<Set<MeasurementType>>($MembersTable.$convertertracked);
  @override
  List<GeneratedColumn> get $columns => [
    id,
    updatedAt,
    updatedBy,
    deleted,
    name,
    birthDate,
    sex,
    color,
    tracked,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'members';
  @override
  VerificationContext validateIntegrity(
    Insertable<Member> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('updated_by')) {
      context.handle(
        _updatedByMeta,
        updatedBy.isAcceptableOrUnknown(data['updated_by']!, _updatedByMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedByMeta);
    }
    if (data.containsKey('deleted')) {
      context.handle(
        _deletedMeta,
        deleted.isAcceptableOrUnknown(data['deleted']!, _deletedMeta),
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
    if (data.containsKey('color')) {
      context.handle(
        _colorMeta,
        color.isAcceptableOrUnknown(data['color']!, _colorMeta),
      );
    } else if (isInserting) {
      context.missing(_colorMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Member map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Member(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at'],
      )!,
      updatedBy: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}updated_by'],
      )!,
      deleted: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}deleted'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      birthDate: $MembersTable.$converterbirthDaten.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}birth_date'],
        ),
      ),
      sex: $MembersTable.$convertersexn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}sex'],
        ),
      ),
      color: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}color'],
      )!,
      tracked: $MembersTable.$convertertracked.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}tracked'],
        )!,
      ),
    );
  }

  @override
  $MembersTable createAlias(String alias) {
    return $MembersTable(attachedDatabase, alias);
  }

  static TypeConverter<Day, String> $converterbirthDate = const DayConverter();
  static TypeConverter<Day?, String?> $converterbirthDaten =
      NullAwareTypeConverter.wrap($converterbirthDate);
  static JsonTypeConverter2<Sex, String, String> $convertersex =
      const EnumNameConverter<Sex>(Sex.values);
  static JsonTypeConverter2<Sex?, String?, String?> $convertersexn =
      JsonTypeConverter2.asNullable($convertersex);
  static TypeConverter<Set<MeasurementType>, String> $convertertracked =
      const MeasurementTypesConverter();
}

class Member extends DataClass implements Insertable<Member> {
  final String id;
  final int updatedAt;
  final String updatedBy;
  final bool deleted;
  final String name;
  final Day? birthDate;
  final Sex? sex;
  final int color;
  final Set<MeasurementType> tracked;
  const Member({
    required this.id,
    required this.updatedAt,
    required this.updatedBy,
    required this.deleted,
    required this.name,
    this.birthDate,
    this.sex,
    required this.color,
    required this.tracked,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['updated_at'] = Variable<int>(updatedAt);
    map['updated_by'] = Variable<String>(updatedBy);
    map['deleted'] = Variable<bool>(deleted);
    map['name'] = Variable<String>(name);
    if (!nullToAbsent || birthDate != null) {
      map['birth_date'] = Variable<String>(
        $MembersTable.$converterbirthDaten.toSql(birthDate),
      );
    }
    if (!nullToAbsent || sex != null) {
      map['sex'] = Variable<String>($MembersTable.$convertersexn.toSql(sex));
    }
    map['color'] = Variable<int>(color);
    {
      map['tracked'] = Variable<String>(
        $MembersTable.$convertertracked.toSql(tracked),
      );
    }
    return map;
  }

  MembersCompanion toCompanion(bool nullToAbsent) {
    return MembersCompanion(
      id: Value(id),
      updatedAt: Value(updatedAt),
      updatedBy: Value(updatedBy),
      deleted: Value(deleted),
      name: Value(name),
      birthDate: birthDate == null && nullToAbsent
          ? const Value.absent()
          : Value(birthDate),
      sex: sex == null && nullToAbsent ? const Value.absent() : Value(sex),
      color: Value(color),
      tracked: Value(tracked),
    );
  }

  factory Member.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Member(
      id: serializer.fromJson<String>(json['id']),
      updatedAt: serializer.fromJson<int>(json['updatedAt']),
      updatedBy: serializer.fromJson<String>(json['updatedBy']),
      deleted: serializer.fromJson<bool>(json['deleted']),
      name: serializer.fromJson<String>(json['name']),
      birthDate: serializer.fromJson<Day?>(json['birthDate']),
      sex: $MembersTable.$convertersexn.fromJson(
        serializer.fromJson<String?>(json['sex']),
      ),
      color: serializer.fromJson<int>(json['color']),
      tracked: serializer.fromJson<Set<MeasurementType>>(json['tracked']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'updatedAt': serializer.toJson<int>(updatedAt),
      'updatedBy': serializer.toJson<String>(updatedBy),
      'deleted': serializer.toJson<bool>(deleted),
      'name': serializer.toJson<String>(name),
      'birthDate': serializer.toJson<Day?>(birthDate),
      'sex': serializer.toJson<String?>(
        $MembersTable.$convertersexn.toJson(sex),
      ),
      'color': serializer.toJson<int>(color),
      'tracked': serializer.toJson<Set<MeasurementType>>(tracked),
    };
  }

  Member copyWith({
    String? id,
    int? updatedAt,
    String? updatedBy,
    bool? deleted,
    String? name,
    Value<Day?> birthDate = const Value.absent(),
    Value<Sex?> sex = const Value.absent(),
    int? color,
    Set<MeasurementType>? tracked,
  }) => Member(
    id: id ?? this.id,
    updatedAt: updatedAt ?? this.updatedAt,
    updatedBy: updatedBy ?? this.updatedBy,
    deleted: deleted ?? this.deleted,
    name: name ?? this.name,
    birthDate: birthDate.present ? birthDate.value : this.birthDate,
    sex: sex.present ? sex.value : this.sex,
    color: color ?? this.color,
    tracked: tracked ?? this.tracked,
  );
  Member copyWithCompanion(MembersCompanion data) {
    return Member(
      id: data.id.present ? data.id.value : this.id,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      updatedBy: data.updatedBy.present ? data.updatedBy.value : this.updatedBy,
      deleted: data.deleted.present ? data.deleted.value : this.deleted,
      name: data.name.present ? data.name.value : this.name,
      birthDate: data.birthDate.present ? data.birthDate.value : this.birthDate,
      sex: data.sex.present ? data.sex.value : this.sex,
      color: data.color.present ? data.color.value : this.color,
      tracked: data.tracked.present ? data.tracked.value : this.tracked,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Member(')
          ..write('id: $id, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('updatedBy: $updatedBy, ')
          ..write('deleted: $deleted, ')
          ..write('name: $name, ')
          ..write('birthDate: $birthDate, ')
          ..write('sex: $sex, ')
          ..write('color: $color, ')
          ..write('tracked: $tracked')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    updatedAt,
    updatedBy,
    deleted,
    name,
    birthDate,
    sex,
    color,
    tracked,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Member &&
          other.id == this.id &&
          other.updatedAt == this.updatedAt &&
          other.updatedBy == this.updatedBy &&
          other.deleted == this.deleted &&
          other.name == this.name &&
          other.birthDate == this.birthDate &&
          other.sex == this.sex &&
          other.color == this.color &&
          other.tracked == this.tracked);
}

class MembersCompanion extends UpdateCompanion<Member> {
  final Value<String> id;
  final Value<int> updatedAt;
  final Value<String> updatedBy;
  final Value<bool> deleted;
  final Value<String> name;
  final Value<Day?> birthDate;
  final Value<Sex?> sex;
  final Value<int> color;
  final Value<Set<MeasurementType>> tracked;
  final Value<int> rowid;
  const MembersCompanion({
    this.id = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.updatedBy = const Value.absent(),
    this.deleted = const Value.absent(),
    this.name = const Value.absent(),
    this.birthDate = const Value.absent(),
    this.sex = const Value.absent(),
    this.color = const Value.absent(),
    this.tracked = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  MembersCompanion.insert({
    required String id,
    required int updatedAt,
    required String updatedBy,
    this.deleted = const Value.absent(),
    required String name,
    this.birthDate = const Value.absent(),
    this.sex = const Value.absent(),
    required int color,
    required Set<MeasurementType> tracked,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       updatedAt = Value(updatedAt),
       updatedBy = Value(updatedBy),
       name = Value(name),
       color = Value(color),
       tracked = Value(tracked);
  static Insertable<Member> custom({
    Expression<String>? id,
    Expression<int>? updatedAt,
    Expression<String>? updatedBy,
    Expression<bool>? deleted,
    Expression<String>? name,
    Expression<String>? birthDate,
    Expression<String>? sex,
    Expression<int>? color,
    Expression<String>? tracked,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (updatedBy != null) 'updated_by': updatedBy,
      if (deleted != null) 'deleted': deleted,
      if (name != null) 'name': name,
      if (birthDate != null) 'birth_date': birthDate,
      if (sex != null) 'sex': sex,
      if (color != null) 'color': color,
      if (tracked != null) 'tracked': tracked,
      if (rowid != null) 'rowid': rowid,
    });
  }

  MembersCompanion copyWith({
    Value<String>? id,
    Value<int>? updatedAt,
    Value<String>? updatedBy,
    Value<bool>? deleted,
    Value<String>? name,
    Value<Day?>? birthDate,
    Value<Sex?>? sex,
    Value<int>? color,
    Value<Set<MeasurementType>>? tracked,
    Value<int>? rowid,
  }) {
    return MembersCompanion(
      id: id ?? this.id,
      updatedAt: updatedAt ?? this.updatedAt,
      updatedBy: updatedBy ?? this.updatedBy,
      deleted: deleted ?? this.deleted,
      name: name ?? this.name,
      birthDate: birthDate ?? this.birthDate,
      sex: sex ?? this.sex,
      color: color ?? this.color,
      tracked: tracked ?? this.tracked,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (updatedBy.present) {
      map['updated_by'] = Variable<String>(updatedBy.value);
    }
    if (deleted.present) {
      map['deleted'] = Variable<bool>(deleted.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (birthDate.present) {
      map['birth_date'] = Variable<String>(
        $MembersTable.$converterbirthDaten.toSql(birthDate.value),
      );
    }
    if (sex.present) {
      map['sex'] = Variable<String>(
        $MembersTable.$convertersexn.toSql(sex.value),
      );
    }
    if (color.present) {
      map['color'] = Variable<int>(color.value);
    }
    if (tracked.present) {
      map['tracked'] = Variable<String>(
        $MembersTable.$convertertracked.toSql(tracked.value),
      );
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MembersCompanion(')
          ..write('id: $id, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('updatedBy: $updatedBy, ')
          ..write('deleted: $deleted, ')
          ..write('name: $name, ')
          ..write('birthDate: $birthDate, ')
          ..write('sex: $sex, ')
          ..write('color: $color, ')
          ..write('tracked: $tracked, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $MedicinesTable extends Medicines
    with TableInfo<$MedicinesTable, Medicine> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MedicinesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedByMeta = const VerificationMeta(
    'updatedBy',
  );
  @override
  late final GeneratedColumn<String> updatedBy = GeneratedColumn<String>(
    'updated_by',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedMeta = const VerificationMeta(
    'deleted',
  );
  @override
  late final GeneratedColumn<bool> deleted = GeneratedColumn<bool>(
    'deleted',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("deleted" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<MedicineKind, String> kind =
      GeneratedColumn<String>(
        'kind',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<MedicineKind>($MedicinesTable.$converterkind);
  static const VerificationMeta _noteMeta = const VerificationMeta('note');
  @override
  late final GeneratedColumn<String> note = GeneratedColumn<String>(
    'note',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  @override
  late final GeneratedColumnWithTypeConverter<Amount, String> defaultAmount =
      GeneratedColumn<String>(
        'default_amount',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<Amount>($MedicinesTable.$converterdefaultAmount);
  @override
  late final GeneratedColumnWithTypeConverter<DoseUnit, String> defaultUnit =
      GeneratedColumn<String>(
        'default_unit',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<DoseUnit>($MedicinesTable.$converterdefaultUnit);
  static const VerificationMeta _defaultOnDemandMeta = const VerificationMeta(
    'defaultOnDemand',
  );
  @override
  late final GeneratedColumn<bool> defaultOnDemand = GeneratedColumn<bool>(
    'default_on_demand',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("default_on_demand" IN (0, 1))',
    ),
  );
  @override
  late final GeneratedColumnWithTypeConverter<List<int>, String> defaultTimes =
      GeneratedColumn<String>(
        'default_times',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<List<int>>($MedicinesTable.$converterdefaultTimes);
  @override
  List<GeneratedColumn> get $columns => [
    id,
    updatedAt,
    updatedBy,
    deleted,
    name,
    kind,
    note,
    defaultAmount,
    defaultUnit,
    defaultOnDemand,
    defaultTimes,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'medicines';
  @override
  VerificationContext validateIntegrity(
    Insertable<Medicine> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('updated_by')) {
      context.handle(
        _updatedByMeta,
        updatedBy.isAcceptableOrUnknown(data['updated_by']!, _updatedByMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedByMeta);
    }
    if (data.containsKey('deleted')) {
      context.handle(
        _deletedMeta,
        deleted.isAcceptableOrUnknown(data['deleted']!, _deletedMeta),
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
    if (data.containsKey('note')) {
      context.handle(
        _noteMeta,
        note.isAcceptableOrUnknown(data['note']!, _noteMeta),
      );
    }
    if (data.containsKey('default_on_demand')) {
      context.handle(
        _defaultOnDemandMeta,
        defaultOnDemand.isAcceptableOrUnknown(
          data['default_on_demand']!,
          _defaultOnDemandMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_defaultOnDemandMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Medicine map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Medicine(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at'],
      )!,
      updatedBy: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}updated_by'],
      )!,
      deleted: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}deleted'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      kind: $MedicinesTable.$converterkind.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}kind'],
        )!,
      ),
      note: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note'],
      )!,
      defaultAmount: $MedicinesTable.$converterdefaultAmount.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}default_amount'],
        )!,
      ),
      defaultUnit: $MedicinesTable.$converterdefaultUnit.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}default_unit'],
        )!,
      ),
      defaultOnDemand: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}default_on_demand'],
      )!,
      defaultTimes: $MedicinesTable.$converterdefaultTimes.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}default_times'],
        )!,
      ),
    );
  }

  @override
  $MedicinesTable createAlias(String alias) {
    return $MedicinesTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<MedicineKind, String, String> $converterkind =
      const EnumNameConverter<MedicineKind>(MedicineKind.values);
  static TypeConverter<Amount, String> $converterdefaultAmount =
      const AmountConverter();
  static JsonTypeConverter2<DoseUnit, String, String> $converterdefaultUnit =
      const EnumNameConverter<DoseUnit>(DoseUnit.values);
  static TypeConverter<List<int>, String> $converterdefaultTimes =
      const MinutesConverter();
}

class Medicine extends DataClass implements Insertable<Medicine> {
  final String id;
  final int updatedAt;
  final String updatedBy;
  final bool deleted;
  final String name;
  final MedicineKind kind;
  final String note;
  final Amount defaultAmount;
  final DoseUnit defaultUnit;
  final bool defaultOnDemand;
  final List<int> defaultTimes;
  const Medicine({
    required this.id,
    required this.updatedAt,
    required this.updatedBy,
    required this.deleted,
    required this.name,
    required this.kind,
    required this.note,
    required this.defaultAmount,
    required this.defaultUnit,
    required this.defaultOnDemand,
    required this.defaultTimes,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['updated_at'] = Variable<int>(updatedAt);
    map['updated_by'] = Variable<String>(updatedBy);
    map['deleted'] = Variable<bool>(deleted);
    map['name'] = Variable<String>(name);
    {
      map['kind'] = Variable<String>(
        $MedicinesTable.$converterkind.toSql(kind),
      );
    }
    map['note'] = Variable<String>(note);
    {
      map['default_amount'] = Variable<String>(
        $MedicinesTable.$converterdefaultAmount.toSql(defaultAmount),
      );
    }
    {
      map['default_unit'] = Variable<String>(
        $MedicinesTable.$converterdefaultUnit.toSql(defaultUnit),
      );
    }
    map['default_on_demand'] = Variable<bool>(defaultOnDemand);
    {
      map['default_times'] = Variable<String>(
        $MedicinesTable.$converterdefaultTimes.toSql(defaultTimes),
      );
    }
    return map;
  }

  MedicinesCompanion toCompanion(bool nullToAbsent) {
    return MedicinesCompanion(
      id: Value(id),
      updatedAt: Value(updatedAt),
      updatedBy: Value(updatedBy),
      deleted: Value(deleted),
      name: Value(name),
      kind: Value(kind),
      note: Value(note),
      defaultAmount: Value(defaultAmount),
      defaultUnit: Value(defaultUnit),
      defaultOnDemand: Value(defaultOnDemand),
      defaultTimes: Value(defaultTimes),
    );
  }

  factory Medicine.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Medicine(
      id: serializer.fromJson<String>(json['id']),
      updatedAt: serializer.fromJson<int>(json['updatedAt']),
      updatedBy: serializer.fromJson<String>(json['updatedBy']),
      deleted: serializer.fromJson<bool>(json['deleted']),
      name: serializer.fromJson<String>(json['name']),
      kind: $MedicinesTable.$converterkind.fromJson(
        serializer.fromJson<String>(json['kind']),
      ),
      note: serializer.fromJson<String>(json['note']),
      defaultAmount: serializer.fromJson<Amount>(json['defaultAmount']),
      defaultUnit: $MedicinesTable.$converterdefaultUnit.fromJson(
        serializer.fromJson<String>(json['defaultUnit']),
      ),
      defaultOnDemand: serializer.fromJson<bool>(json['defaultOnDemand']),
      defaultTimes: serializer.fromJson<List<int>>(json['defaultTimes']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'updatedAt': serializer.toJson<int>(updatedAt),
      'updatedBy': serializer.toJson<String>(updatedBy),
      'deleted': serializer.toJson<bool>(deleted),
      'name': serializer.toJson<String>(name),
      'kind': serializer.toJson<String>(
        $MedicinesTable.$converterkind.toJson(kind),
      ),
      'note': serializer.toJson<String>(note),
      'defaultAmount': serializer.toJson<Amount>(defaultAmount),
      'defaultUnit': serializer.toJson<String>(
        $MedicinesTable.$converterdefaultUnit.toJson(defaultUnit),
      ),
      'defaultOnDemand': serializer.toJson<bool>(defaultOnDemand),
      'defaultTimes': serializer.toJson<List<int>>(defaultTimes),
    };
  }

  Medicine copyWith({
    String? id,
    int? updatedAt,
    String? updatedBy,
    bool? deleted,
    String? name,
    MedicineKind? kind,
    String? note,
    Amount? defaultAmount,
    DoseUnit? defaultUnit,
    bool? defaultOnDemand,
    List<int>? defaultTimes,
  }) => Medicine(
    id: id ?? this.id,
    updatedAt: updatedAt ?? this.updatedAt,
    updatedBy: updatedBy ?? this.updatedBy,
    deleted: deleted ?? this.deleted,
    name: name ?? this.name,
    kind: kind ?? this.kind,
    note: note ?? this.note,
    defaultAmount: defaultAmount ?? this.defaultAmount,
    defaultUnit: defaultUnit ?? this.defaultUnit,
    defaultOnDemand: defaultOnDemand ?? this.defaultOnDemand,
    defaultTimes: defaultTimes ?? this.defaultTimes,
  );
  Medicine copyWithCompanion(MedicinesCompanion data) {
    return Medicine(
      id: data.id.present ? data.id.value : this.id,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      updatedBy: data.updatedBy.present ? data.updatedBy.value : this.updatedBy,
      deleted: data.deleted.present ? data.deleted.value : this.deleted,
      name: data.name.present ? data.name.value : this.name,
      kind: data.kind.present ? data.kind.value : this.kind,
      note: data.note.present ? data.note.value : this.note,
      defaultAmount: data.defaultAmount.present
          ? data.defaultAmount.value
          : this.defaultAmount,
      defaultUnit: data.defaultUnit.present
          ? data.defaultUnit.value
          : this.defaultUnit,
      defaultOnDemand: data.defaultOnDemand.present
          ? data.defaultOnDemand.value
          : this.defaultOnDemand,
      defaultTimes: data.defaultTimes.present
          ? data.defaultTimes.value
          : this.defaultTimes,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Medicine(')
          ..write('id: $id, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('updatedBy: $updatedBy, ')
          ..write('deleted: $deleted, ')
          ..write('name: $name, ')
          ..write('kind: $kind, ')
          ..write('note: $note, ')
          ..write('defaultAmount: $defaultAmount, ')
          ..write('defaultUnit: $defaultUnit, ')
          ..write('defaultOnDemand: $defaultOnDemand, ')
          ..write('defaultTimes: $defaultTimes')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    updatedAt,
    updatedBy,
    deleted,
    name,
    kind,
    note,
    defaultAmount,
    defaultUnit,
    defaultOnDemand,
    defaultTimes,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Medicine &&
          other.id == this.id &&
          other.updatedAt == this.updatedAt &&
          other.updatedBy == this.updatedBy &&
          other.deleted == this.deleted &&
          other.name == this.name &&
          other.kind == this.kind &&
          other.note == this.note &&
          other.defaultAmount == this.defaultAmount &&
          other.defaultUnit == this.defaultUnit &&
          other.defaultOnDemand == this.defaultOnDemand &&
          other.defaultTimes == this.defaultTimes);
}

class MedicinesCompanion extends UpdateCompanion<Medicine> {
  final Value<String> id;
  final Value<int> updatedAt;
  final Value<String> updatedBy;
  final Value<bool> deleted;
  final Value<String> name;
  final Value<MedicineKind> kind;
  final Value<String> note;
  final Value<Amount> defaultAmount;
  final Value<DoseUnit> defaultUnit;
  final Value<bool> defaultOnDemand;
  final Value<List<int>> defaultTimes;
  final Value<int> rowid;
  const MedicinesCompanion({
    this.id = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.updatedBy = const Value.absent(),
    this.deleted = const Value.absent(),
    this.name = const Value.absent(),
    this.kind = const Value.absent(),
    this.note = const Value.absent(),
    this.defaultAmount = const Value.absent(),
    this.defaultUnit = const Value.absent(),
    this.defaultOnDemand = const Value.absent(),
    this.defaultTimes = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  MedicinesCompanion.insert({
    required String id,
    required int updatedAt,
    required String updatedBy,
    this.deleted = const Value.absent(),
    required String name,
    required MedicineKind kind,
    this.note = const Value.absent(),
    required Amount defaultAmount,
    required DoseUnit defaultUnit,
    required bool defaultOnDemand,
    required List<int> defaultTimes,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       updatedAt = Value(updatedAt),
       updatedBy = Value(updatedBy),
       name = Value(name),
       kind = Value(kind),
       defaultAmount = Value(defaultAmount),
       defaultUnit = Value(defaultUnit),
       defaultOnDemand = Value(defaultOnDemand),
       defaultTimes = Value(defaultTimes);
  static Insertable<Medicine> custom({
    Expression<String>? id,
    Expression<int>? updatedAt,
    Expression<String>? updatedBy,
    Expression<bool>? deleted,
    Expression<String>? name,
    Expression<String>? kind,
    Expression<String>? note,
    Expression<String>? defaultAmount,
    Expression<String>? defaultUnit,
    Expression<bool>? defaultOnDemand,
    Expression<String>? defaultTimes,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (updatedBy != null) 'updated_by': updatedBy,
      if (deleted != null) 'deleted': deleted,
      if (name != null) 'name': name,
      if (kind != null) 'kind': kind,
      if (note != null) 'note': note,
      if (defaultAmount != null) 'default_amount': defaultAmount,
      if (defaultUnit != null) 'default_unit': defaultUnit,
      if (defaultOnDemand != null) 'default_on_demand': defaultOnDemand,
      if (defaultTimes != null) 'default_times': defaultTimes,
      if (rowid != null) 'rowid': rowid,
    });
  }

  MedicinesCompanion copyWith({
    Value<String>? id,
    Value<int>? updatedAt,
    Value<String>? updatedBy,
    Value<bool>? deleted,
    Value<String>? name,
    Value<MedicineKind>? kind,
    Value<String>? note,
    Value<Amount>? defaultAmount,
    Value<DoseUnit>? defaultUnit,
    Value<bool>? defaultOnDemand,
    Value<List<int>>? defaultTimes,
    Value<int>? rowid,
  }) {
    return MedicinesCompanion(
      id: id ?? this.id,
      updatedAt: updatedAt ?? this.updatedAt,
      updatedBy: updatedBy ?? this.updatedBy,
      deleted: deleted ?? this.deleted,
      name: name ?? this.name,
      kind: kind ?? this.kind,
      note: note ?? this.note,
      defaultAmount: defaultAmount ?? this.defaultAmount,
      defaultUnit: defaultUnit ?? this.defaultUnit,
      defaultOnDemand: defaultOnDemand ?? this.defaultOnDemand,
      defaultTimes: defaultTimes ?? this.defaultTimes,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (updatedBy.present) {
      map['updated_by'] = Variable<String>(updatedBy.value);
    }
    if (deleted.present) {
      map['deleted'] = Variable<bool>(deleted.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(
        $MedicinesTable.$converterkind.toSql(kind.value),
      );
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (defaultAmount.present) {
      map['default_amount'] = Variable<String>(
        $MedicinesTable.$converterdefaultAmount.toSql(defaultAmount.value),
      );
    }
    if (defaultUnit.present) {
      map['default_unit'] = Variable<String>(
        $MedicinesTable.$converterdefaultUnit.toSql(defaultUnit.value),
      );
    }
    if (defaultOnDemand.present) {
      map['default_on_demand'] = Variable<bool>(defaultOnDemand.value);
    }
    if (defaultTimes.present) {
      map['default_times'] = Variable<String>(
        $MedicinesTable.$converterdefaultTimes.toSql(defaultTimes.value),
      );
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MedicinesCompanion(')
          ..write('id: $id, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('updatedBy: $updatedBy, ')
          ..write('deleted: $deleted, ')
          ..write('name: $name, ')
          ..write('kind: $kind, ')
          ..write('note: $note, ')
          ..write('defaultAmount: $defaultAmount, ')
          ..write('defaultUnit: $defaultUnit, ')
          ..write('defaultOnDemand: $defaultOnDemand, ')
          ..write('defaultTimes: $defaultTimes, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PackagesTable extends Packages with TableInfo<$PackagesTable, Package> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PackagesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedByMeta = const VerificationMeta(
    'updatedBy',
  );
  @override
  late final GeneratedColumn<String> updatedBy = GeneratedColumn<String>(
    'updated_by',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedMeta = const VerificationMeta(
    'deleted',
  );
  @override
  late final GeneratedColumn<bool> deleted = GeneratedColumn<bool>(
    'deleted',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("deleted" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _medicineIdMeta = const VerificationMeta(
    'medicineId',
  );
  @override
  late final GeneratedColumn<String> medicineId = GeneratedColumn<String>(
    'medicine_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _amountMeta = const VerificationMeta('amount');
  @override
  late final GeneratedColumn<double> amount = GeneratedColumn<double>(
    'amount',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<DoseUnit, String> unit =
      GeneratedColumn<String>(
        'unit',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<DoseUnit>($PackagesTable.$converterunit);
  @override
  late final GeneratedColumnWithTypeConverter<Day?, String> expires =
      GeneratedColumn<String>(
        'expires',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      ).withConverter<Day?>($PackagesTable.$converterexpiresn);
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, int> countedAt =
      GeneratedColumn<int>(
        'counted_at',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($PackagesTable.$convertercountedAt);
  @override
  List<GeneratedColumn> get $columns => [
    id,
    updatedAt,
    updatedBy,
    deleted,
    medicineId,
    amount,
    unit,
    expires,
    countedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'packages';
  @override
  VerificationContext validateIntegrity(
    Insertable<Package> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('updated_by')) {
      context.handle(
        _updatedByMeta,
        updatedBy.isAcceptableOrUnknown(data['updated_by']!, _updatedByMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedByMeta);
    }
    if (data.containsKey('deleted')) {
      context.handle(
        _deletedMeta,
        deleted.isAcceptableOrUnknown(data['deleted']!, _deletedMeta),
      );
    }
    if (data.containsKey('medicine_id')) {
      context.handle(
        _medicineIdMeta,
        medicineId.isAcceptableOrUnknown(data['medicine_id']!, _medicineIdMeta),
      );
    } else if (isInserting) {
      context.missing(_medicineIdMeta);
    }
    if (data.containsKey('amount')) {
      context.handle(
        _amountMeta,
        amount.isAcceptableOrUnknown(data['amount']!, _amountMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Package map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Package(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at'],
      )!,
      updatedBy: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}updated_by'],
      )!,
      deleted: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}deleted'],
      )!,
      medicineId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}medicine_id'],
      )!,
      amount: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}amount'],
      ),
      unit: $PackagesTable.$converterunit.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}unit'],
        )!,
      ),
      expires: $PackagesTable.$converterexpiresn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}expires'],
        ),
      ),
      countedAt: $PackagesTable.$convertercountedAt.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}counted_at'],
        )!,
      ),
    );
  }

  @override
  $PackagesTable createAlias(String alias) {
    return $PackagesTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<DoseUnit, String, String> $converterunit =
      const EnumNameConverter<DoseUnit>(DoseUnit.values);
  static TypeConverter<Day, String> $converterexpires = const DayConverter();
  static TypeConverter<Day?, String?> $converterexpiresn =
      NullAwareTypeConverter.wrap($converterexpires);
  static TypeConverter<DateTime, int> $convertercountedAt =
      const MomentConverter();
}

class Package extends DataClass implements Insertable<Package> {
  final String id;
  final int updatedAt;
  final String updatedBy;
  final bool deleted;
  final String medicineId;

  /// How much there was at [countedAt], or null when only the expiry date is
  /// followed. Doses taken later are subtracted when reading, so that devices
  /// which recorded doses separately still agree after a sync.
  final double? amount;
  final DoseUnit unit;
  final Day? expires;
  final DateTime countedAt;
  const Package({
    required this.id,
    required this.updatedAt,
    required this.updatedBy,
    required this.deleted,
    required this.medicineId,
    this.amount,
    required this.unit,
    this.expires,
    required this.countedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['updated_at'] = Variable<int>(updatedAt);
    map['updated_by'] = Variable<String>(updatedBy);
    map['deleted'] = Variable<bool>(deleted);
    map['medicine_id'] = Variable<String>(medicineId);
    if (!nullToAbsent || amount != null) {
      map['amount'] = Variable<double>(amount);
    }
    {
      map['unit'] = Variable<String>($PackagesTable.$converterunit.toSql(unit));
    }
    if (!nullToAbsent || expires != null) {
      map['expires'] = Variable<String>(
        $PackagesTable.$converterexpiresn.toSql(expires),
      );
    }
    {
      map['counted_at'] = Variable<int>(
        $PackagesTable.$convertercountedAt.toSql(countedAt),
      );
    }
    return map;
  }

  PackagesCompanion toCompanion(bool nullToAbsent) {
    return PackagesCompanion(
      id: Value(id),
      updatedAt: Value(updatedAt),
      updatedBy: Value(updatedBy),
      deleted: Value(deleted),
      medicineId: Value(medicineId),
      amount: amount == null && nullToAbsent
          ? const Value.absent()
          : Value(amount),
      unit: Value(unit),
      expires: expires == null && nullToAbsent
          ? const Value.absent()
          : Value(expires),
      countedAt: Value(countedAt),
    );
  }

  factory Package.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Package(
      id: serializer.fromJson<String>(json['id']),
      updatedAt: serializer.fromJson<int>(json['updatedAt']),
      updatedBy: serializer.fromJson<String>(json['updatedBy']),
      deleted: serializer.fromJson<bool>(json['deleted']),
      medicineId: serializer.fromJson<String>(json['medicineId']),
      amount: serializer.fromJson<double?>(json['amount']),
      unit: $PackagesTable.$converterunit.fromJson(
        serializer.fromJson<String>(json['unit']),
      ),
      expires: serializer.fromJson<Day?>(json['expires']),
      countedAt: serializer.fromJson<DateTime>(json['countedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'updatedAt': serializer.toJson<int>(updatedAt),
      'updatedBy': serializer.toJson<String>(updatedBy),
      'deleted': serializer.toJson<bool>(deleted),
      'medicineId': serializer.toJson<String>(medicineId),
      'amount': serializer.toJson<double?>(amount),
      'unit': serializer.toJson<String>(
        $PackagesTable.$converterunit.toJson(unit),
      ),
      'expires': serializer.toJson<Day?>(expires),
      'countedAt': serializer.toJson<DateTime>(countedAt),
    };
  }

  Package copyWith({
    String? id,
    int? updatedAt,
    String? updatedBy,
    bool? deleted,
    String? medicineId,
    Value<double?> amount = const Value.absent(),
    DoseUnit? unit,
    Value<Day?> expires = const Value.absent(),
    DateTime? countedAt,
  }) => Package(
    id: id ?? this.id,
    updatedAt: updatedAt ?? this.updatedAt,
    updatedBy: updatedBy ?? this.updatedBy,
    deleted: deleted ?? this.deleted,
    medicineId: medicineId ?? this.medicineId,
    amount: amount.present ? amount.value : this.amount,
    unit: unit ?? this.unit,
    expires: expires.present ? expires.value : this.expires,
    countedAt: countedAt ?? this.countedAt,
  );
  Package copyWithCompanion(PackagesCompanion data) {
    return Package(
      id: data.id.present ? data.id.value : this.id,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      updatedBy: data.updatedBy.present ? data.updatedBy.value : this.updatedBy,
      deleted: data.deleted.present ? data.deleted.value : this.deleted,
      medicineId: data.medicineId.present
          ? data.medicineId.value
          : this.medicineId,
      amount: data.amount.present ? data.amount.value : this.amount,
      unit: data.unit.present ? data.unit.value : this.unit,
      expires: data.expires.present ? data.expires.value : this.expires,
      countedAt: data.countedAt.present ? data.countedAt.value : this.countedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Package(')
          ..write('id: $id, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('updatedBy: $updatedBy, ')
          ..write('deleted: $deleted, ')
          ..write('medicineId: $medicineId, ')
          ..write('amount: $amount, ')
          ..write('unit: $unit, ')
          ..write('expires: $expires, ')
          ..write('countedAt: $countedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    updatedAt,
    updatedBy,
    deleted,
    medicineId,
    amount,
    unit,
    expires,
    countedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Package &&
          other.id == this.id &&
          other.updatedAt == this.updatedAt &&
          other.updatedBy == this.updatedBy &&
          other.deleted == this.deleted &&
          other.medicineId == this.medicineId &&
          other.amount == this.amount &&
          other.unit == this.unit &&
          other.expires == this.expires &&
          other.countedAt == this.countedAt);
}

class PackagesCompanion extends UpdateCompanion<Package> {
  final Value<String> id;
  final Value<int> updatedAt;
  final Value<String> updatedBy;
  final Value<bool> deleted;
  final Value<String> medicineId;
  final Value<double?> amount;
  final Value<DoseUnit> unit;
  final Value<Day?> expires;
  final Value<DateTime> countedAt;
  final Value<int> rowid;
  const PackagesCompanion({
    this.id = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.updatedBy = const Value.absent(),
    this.deleted = const Value.absent(),
    this.medicineId = const Value.absent(),
    this.amount = const Value.absent(),
    this.unit = const Value.absent(),
    this.expires = const Value.absent(),
    this.countedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PackagesCompanion.insert({
    required String id,
    required int updatedAt,
    required String updatedBy,
    this.deleted = const Value.absent(),
    required String medicineId,
    this.amount = const Value.absent(),
    required DoseUnit unit,
    this.expires = const Value.absent(),
    required DateTime countedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       updatedAt = Value(updatedAt),
       updatedBy = Value(updatedBy),
       medicineId = Value(medicineId),
       unit = Value(unit),
       countedAt = Value(countedAt);
  static Insertable<Package> custom({
    Expression<String>? id,
    Expression<int>? updatedAt,
    Expression<String>? updatedBy,
    Expression<bool>? deleted,
    Expression<String>? medicineId,
    Expression<double>? amount,
    Expression<String>? unit,
    Expression<String>? expires,
    Expression<int>? countedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (updatedBy != null) 'updated_by': updatedBy,
      if (deleted != null) 'deleted': deleted,
      if (medicineId != null) 'medicine_id': medicineId,
      if (amount != null) 'amount': amount,
      if (unit != null) 'unit': unit,
      if (expires != null) 'expires': expires,
      if (countedAt != null) 'counted_at': countedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PackagesCompanion copyWith({
    Value<String>? id,
    Value<int>? updatedAt,
    Value<String>? updatedBy,
    Value<bool>? deleted,
    Value<String>? medicineId,
    Value<double?>? amount,
    Value<DoseUnit>? unit,
    Value<Day?>? expires,
    Value<DateTime>? countedAt,
    Value<int>? rowid,
  }) {
    return PackagesCompanion(
      id: id ?? this.id,
      updatedAt: updatedAt ?? this.updatedAt,
      updatedBy: updatedBy ?? this.updatedBy,
      deleted: deleted ?? this.deleted,
      medicineId: medicineId ?? this.medicineId,
      amount: amount ?? this.amount,
      unit: unit ?? this.unit,
      expires: expires ?? this.expires,
      countedAt: countedAt ?? this.countedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (updatedBy.present) {
      map['updated_by'] = Variable<String>(updatedBy.value);
    }
    if (deleted.present) {
      map['deleted'] = Variable<bool>(deleted.value);
    }
    if (medicineId.present) {
      map['medicine_id'] = Variable<String>(medicineId.value);
    }
    if (amount.present) {
      map['amount'] = Variable<double>(amount.value);
    }
    if (unit.present) {
      map['unit'] = Variable<String>(
        $PackagesTable.$converterunit.toSql(unit.value),
      );
    }
    if (expires.present) {
      map['expires'] = Variable<String>(
        $PackagesTable.$converterexpiresn.toSql(expires.value),
      );
    }
    if (countedAt.present) {
      map['counted_at'] = Variable<int>(
        $PackagesTable.$convertercountedAt.toSql(countedAt.value),
      );
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PackagesCompanion(')
          ..write('id: $id, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('updatedBy: $updatedBy, ')
          ..write('deleted: $deleted, ')
          ..write('medicineId: $medicineId, ')
          ..write('amount: $amount, ')
          ..write('unit: $unit, ')
          ..write('expires: $expires, ')
          ..write('countedAt: $countedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PlansTable extends Plans with TableInfo<$PlansTable, Plan> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PlansTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedByMeta = const VerificationMeta(
    'updatedBy',
  );
  @override
  late final GeneratedColumn<String> updatedBy = GeneratedColumn<String>(
    'updated_by',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedMeta = const VerificationMeta(
    'deleted',
  );
  @override
  late final GeneratedColumn<bool> deleted = GeneratedColumn<bool>(
    'deleted',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("deleted" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _memberIdMeta = const VerificationMeta(
    'memberId',
  );
  @override
  late final GeneratedColumn<String> memberId = GeneratedColumn<String>(
    'member_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _medicineIdMeta = const VerificationMeta(
    'medicineId',
  );
  @override
  late final GeneratedColumn<String> medicineId = GeneratedColumn<String>(
    'medicine_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<Schedule, String> schedule =
      GeneratedColumn<String>(
        'schedule',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<Schedule>($PlansTable.$converterschedule);
  @override
  late final GeneratedColumnWithTypeConverter<Day?, String> endDate =
      GeneratedColumn<String>(
        'end_date',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      ).withConverter<Day?>($PlansTable.$converterendDaten);
  @override
  List<GeneratedColumn> get $columns => [
    id,
    updatedAt,
    updatedBy,
    deleted,
    memberId,
    medicineId,
    schedule,
    endDate,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'plans';
  @override
  VerificationContext validateIntegrity(
    Insertable<Plan> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('updated_by')) {
      context.handle(
        _updatedByMeta,
        updatedBy.isAcceptableOrUnknown(data['updated_by']!, _updatedByMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedByMeta);
    }
    if (data.containsKey('deleted')) {
      context.handle(
        _deletedMeta,
        deleted.isAcceptableOrUnknown(data['deleted']!, _deletedMeta),
      );
    }
    if (data.containsKey('member_id')) {
      context.handle(
        _memberIdMeta,
        memberId.isAcceptableOrUnknown(data['member_id']!, _memberIdMeta),
      );
    } else if (isInserting) {
      context.missing(_memberIdMeta);
    }
    if (data.containsKey('medicine_id')) {
      context.handle(
        _medicineIdMeta,
        medicineId.isAcceptableOrUnknown(data['medicine_id']!, _medicineIdMeta),
      );
    } else if (isInserting) {
      context.missing(_medicineIdMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Plan map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Plan(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at'],
      )!,
      updatedBy: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}updated_by'],
      )!,
      deleted: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}deleted'],
      )!,
      memberId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}member_id'],
      )!,
      medicineId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}medicine_id'],
      )!,
      schedule: $PlansTable.$converterschedule.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}schedule'],
        )!,
      ),
      endDate: $PlansTable.$converterendDaten.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}end_date'],
        ),
      ),
    );
  }

  @override
  $PlansTable createAlias(String alias) {
    return $PlansTable(attachedDatabase, alias);
  }

  static TypeConverter<Schedule, String> $converterschedule =
      const ScheduleConverter();
  static TypeConverter<Day, String> $converterendDate = const DayConverter();
  static TypeConverter<Day?, String?> $converterendDaten =
      NullAwareTypeConverter.wrap($converterendDate);
}

class Plan extends DataClass implements Insertable<Plan> {
  final String id;
  final int updatedAt;
  final String updatedBy;
  final bool deleted;
  final String memberId;
  final String medicineId;
  final Schedule schedule;
  final Day? endDate;
  const Plan({
    required this.id,
    required this.updatedAt,
    required this.updatedBy,
    required this.deleted,
    required this.memberId,
    required this.medicineId,
    required this.schedule,
    this.endDate,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['updated_at'] = Variable<int>(updatedAt);
    map['updated_by'] = Variable<String>(updatedBy);
    map['deleted'] = Variable<bool>(deleted);
    map['member_id'] = Variable<String>(memberId);
    map['medicine_id'] = Variable<String>(medicineId);
    {
      map['schedule'] = Variable<String>(
        $PlansTable.$converterschedule.toSql(schedule),
      );
    }
    if (!nullToAbsent || endDate != null) {
      map['end_date'] = Variable<String>(
        $PlansTable.$converterendDaten.toSql(endDate),
      );
    }
    return map;
  }

  PlansCompanion toCompanion(bool nullToAbsent) {
    return PlansCompanion(
      id: Value(id),
      updatedAt: Value(updatedAt),
      updatedBy: Value(updatedBy),
      deleted: Value(deleted),
      memberId: Value(memberId),
      medicineId: Value(medicineId),
      schedule: Value(schedule),
      endDate: endDate == null && nullToAbsent
          ? const Value.absent()
          : Value(endDate),
    );
  }

  factory Plan.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Plan(
      id: serializer.fromJson<String>(json['id']),
      updatedAt: serializer.fromJson<int>(json['updatedAt']),
      updatedBy: serializer.fromJson<String>(json['updatedBy']),
      deleted: serializer.fromJson<bool>(json['deleted']),
      memberId: serializer.fromJson<String>(json['memberId']),
      medicineId: serializer.fromJson<String>(json['medicineId']),
      schedule: serializer.fromJson<Schedule>(json['schedule']),
      endDate: serializer.fromJson<Day?>(json['endDate']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'updatedAt': serializer.toJson<int>(updatedAt),
      'updatedBy': serializer.toJson<String>(updatedBy),
      'deleted': serializer.toJson<bool>(deleted),
      'memberId': serializer.toJson<String>(memberId),
      'medicineId': serializer.toJson<String>(medicineId),
      'schedule': serializer.toJson<Schedule>(schedule),
      'endDate': serializer.toJson<Day?>(endDate),
    };
  }

  Plan copyWith({
    String? id,
    int? updatedAt,
    String? updatedBy,
    bool? deleted,
    String? memberId,
    String? medicineId,
    Schedule? schedule,
    Value<Day?> endDate = const Value.absent(),
  }) => Plan(
    id: id ?? this.id,
    updatedAt: updatedAt ?? this.updatedAt,
    updatedBy: updatedBy ?? this.updatedBy,
    deleted: deleted ?? this.deleted,
    memberId: memberId ?? this.memberId,
    medicineId: medicineId ?? this.medicineId,
    schedule: schedule ?? this.schedule,
    endDate: endDate.present ? endDate.value : this.endDate,
  );
  Plan copyWithCompanion(PlansCompanion data) {
    return Plan(
      id: data.id.present ? data.id.value : this.id,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      updatedBy: data.updatedBy.present ? data.updatedBy.value : this.updatedBy,
      deleted: data.deleted.present ? data.deleted.value : this.deleted,
      memberId: data.memberId.present ? data.memberId.value : this.memberId,
      medicineId: data.medicineId.present
          ? data.medicineId.value
          : this.medicineId,
      schedule: data.schedule.present ? data.schedule.value : this.schedule,
      endDate: data.endDate.present ? data.endDate.value : this.endDate,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Plan(')
          ..write('id: $id, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('updatedBy: $updatedBy, ')
          ..write('deleted: $deleted, ')
          ..write('memberId: $memberId, ')
          ..write('medicineId: $medicineId, ')
          ..write('schedule: $schedule, ')
          ..write('endDate: $endDate')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    updatedAt,
    updatedBy,
    deleted,
    memberId,
    medicineId,
    schedule,
    endDate,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Plan &&
          other.id == this.id &&
          other.updatedAt == this.updatedAt &&
          other.updatedBy == this.updatedBy &&
          other.deleted == this.deleted &&
          other.memberId == this.memberId &&
          other.medicineId == this.medicineId &&
          other.schedule == this.schedule &&
          other.endDate == this.endDate);
}

class PlansCompanion extends UpdateCompanion<Plan> {
  final Value<String> id;
  final Value<int> updatedAt;
  final Value<String> updatedBy;
  final Value<bool> deleted;
  final Value<String> memberId;
  final Value<String> medicineId;
  final Value<Schedule> schedule;
  final Value<Day?> endDate;
  final Value<int> rowid;
  const PlansCompanion({
    this.id = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.updatedBy = const Value.absent(),
    this.deleted = const Value.absent(),
    this.memberId = const Value.absent(),
    this.medicineId = const Value.absent(),
    this.schedule = const Value.absent(),
    this.endDate = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PlansCompanion.insert({
    required String id,
    required int updatedAt,
    required String updatedBy,
    this.deleted = const Value.absent(),
    required String memberId,
    required String medicineId,
    required Schedule schedule,
    this.endDate = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       updatedAt = Value(updatedAt),
       updatedBy = Value(updatedBy),
       memberId = Value(memberId),
       medicineId = Value(medicineId),
       schedule = Value(schedule);
  static Insertable<Plan> custom({
    Expression<String>? id,
    Expression<int>? updatedAt,
    Expression<String>? updatedBy,
    Expression<bool>? deleted,
    Expression<String>? memberId,
    Expression<String>? medicineId,
    Expression<String>? schedule,
    Expression<String>? endDate,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (updatedBy != null) 'updated_by': updatedBy,
      if (deleted != null) 'deleted': deleted,
      if (memberId != null) 'member_id': memberId,
      if (medicineId != null) 'medicine_id': medicineId,
      if (schedule != null) 'schedule': schedule,
      if (endDate != null) 'end_date': endDate,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PlansCompanion copyWith({
    Value<String>? id,
    Value<int>? updatedAt,
    Value<String>? updatedBy,
    Value<bool>? deleted,
    Value<String>? memberId,
    Value<String>? medicineId,
    Value<Schedule>? schedule,
    Value<Day?>? endDate,
    Value<int>? rowid,
  }) {
    return PlansCompanion(
      id: id ?? this.id,
      updatedAt: updatedAt ?? this.updatedAt,
      updatedBy: updatedBy ?? this.updatedBy,
      deleted: deleted ?? this.deleted,
      memberId: memberId ?? this.memberId,
      medicineId: medicineId ?? this.medicineId,
      schedule: schedule ?? this.schedule,
      endDate: endDate ?? this.endDate,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (updatedBy.present) {
      map['updated_by'] = Variable<String>(updatedBy.value);
    }
    if (deleted.present) {
      map['deleted'] = Variable<bool>(deleted.value);
    }
    if (memberId.present) {
      map['member_id'] = Variable<String>(memberId.value);
    }
    if (medicineId.present) {
      map['medicine_id'] = Variable<String>(medicineId.value);
    }
    if (schedule.present) {
      map['schedule'] = Variable<String>(
        $PlansTable.$converterschedule.toSql(schedule.value),
      );
    }
    if (endDate.present) {
      map['end_date'] = Variable<String>(
        $PlansTable.$converterendDaten.toSql(endDate.value),
      );
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PlansCompanion(')
          ..write('id: $id, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('updatedBy: $updatedBy, ')
          ..write('deleted: $deleted, ')
          ..write('memberId: $memberId, ')
          ..write('medicineId: $medicineId, ')
          ..write('schedule: $schedule, ')
          ..write('endDate: $endDate, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $DoseLogsTable extends DoseLogs with TableInfo<$DoseLogsTable, DoseLog> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DoseLogsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedByMeta = const VerificationMeta(
    'updatedBy',
  );
  @override
  late final GeneratedColumn<String> updatedBy = GeneratedColumn<String>(
    'updated_by',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedMeta = const VerificationMeta(
    'deleted',
  );
  @override
  late final GeneratedColumn<bool> deleted = GeneratedColumn<bool>(
    'deleted',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("deleted" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _planIdMeta = const VerificationMeta('planId');
  @override
  late final GeneratedColumn<String> planId = GeneratedColumn<String>(
    'plan_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _memberIdMeta = const VerificationMeta(
    'memberId',
  );
  @override
  late final GeneratedColumn<String> memberId = GeneratedColumn<String>(
    'member_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _medicineIdMeta = const VerificationMeta(
    'medicineId',
  );
  @override
  late final GeneratedColumn<String> medicineId = GeneratedColumn<String>(
    'medicine_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _slotIdMeta = const VerificationMeta('slotId');
  @override
  late final GeneratedColumn<String> slotId = GeneratedColumn<String>(
    'slot_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<Day, String> day =
      GeneratedColumn<String>(
        'day',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<Day>($DoseLogsTable.$converterday);
  @override
  late final GeneratedColumnWithTypeConverter<DoseStatus, String> status =
      GeneratedColumn<String>(
        'status',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<DoseStatus>($DoseLogsTable.$converterstatus);
  @override
  late final GeneratedColumnWithTypeConverter<Amount, String> amount =
      GeneratedColumn<String>(
        'amount',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<Amount>($DoseLogsTable.$converteramount);
  @override
  late final GeneratedColumnWithTypeConverter<DoseUnit, String> unit =
      GeneratedColumn<String>(
        'unit',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<DoseUnit>($DoseLogsTable.$converterunit);
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, int> moment =
      GeneratedColumn<int>(
        'moment',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($DoseLogsTable.$convertermoment);
  static const VerificationMeta _givenByMeta = const VerificationMeta(
    'givenBy',
  );
  @override
  late final GeneratedColumn<String> givenBy = GeneratedColumn<String>(
    'given_by',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _noteMeta = const VerificationMeta('note');
  @override
  late final GeneratedColumn<String> note = GeneratedColumn<String>(
    'note',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    updatedAt,
    updatedBy,
    deleted,
    planId,
    memberId,
    medicineId,
    slotId,
    day,
    status,
    amount,
    unit,
    moment,
    givenBy,
    note,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'dose_logs';
  @override
  VerificationContext validateIntegrity(
    Insertable<DoseLog> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('updated_by')) {
      context.handle(
        _updatedByMeta,
        updatedBy.isAcceptableOrUnknown(data['updated_by']!, _updatedByMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedByMeta);
    }
    if (data.containsKey('deleted')) {
      context.handle(
        _deletedMeta,
        deleted.isAcceptableOrUnknown(data['deleted']!, _deletedMeta),
      );
    }
    if (data.containsKey('plan_id')) {
      context.handle(
        _planIdMeta,
        planId.isAcceptableOrUnknown(data['plan_id']!, _planIdMeta),
      );
    } else if (isInserting) {
      context.missing(_planIdMeta);
    }
    if (data.containsKey('member_id')) {
      context.handle(
        _memberIdMeta,
        memberId.isAcceptableOrUnknown(data['member_id']!, _memberIdMeta),
      );
    } else if (isInserting) {
      context.missing(_memberIdMeta);
    }
    if (data.containsKey('medicine_id')) {
      context.handle(
        _medicineIdMeta,
        medicineId.isAcceptableOrUnknown(data['medicine_id']!, _medicineIdMeta),
      );
    } else if (isInserting) {
      context.missing(_medicineIdMeta);
    }
    if (data.containsKey('slot_id')) {
      context.handle(
        _slotIdMeta,
        slotId.isAcceptableOrUnknown(data['slot_id']!, _slotIdMeta),
      );
    }
    if (data.containsKey('given_by')) {
      context.handle(
        _givenByMeta,
        givenBy.isAcceptableOrUnknown(data['given_by']!, _givenByMeta),
      );
    }
    if (data.containsKey('note')) {
      context.handle(
        _noteMeta,
        note.isAcceptableOrUnknown(data['note']!, _noteMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  DoseLog map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DoseLog(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at'],
      )!,
      updatedBy: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}updated_by'],
      )!,
      deleted: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}deleted'],
      )!,
      planId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}plan_id'],
      )!,
      memberId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}member_id'],
      )!,
      medicineId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}medicine_id'],
      )!,
      slotId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}slot_id'],
      ),
      day: $DoseLogsTable.$converterday.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}day'],
        )!,
      ),
      status: $DoseLogsTable.$converterstatus.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}status'],
        )!,
      ),
      amount: $DoseLogsTable.$converteramount.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}amount'],
        )!,
      ),
      unit: $DoseLogsTable.$converterunit.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}unit'],
        )!,
      ),
      moment: $DoseLogsTable.$convertermoment.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}moment'],
        )!,
      ),
      givenBy: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}given_by'],
      )!,
      note: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note'],
      )!,
    );
  }

  @override
  $DoseLogsTable createAlias(String alias) {
    return $DoseLogsTable(attachedDatabase, alias);
  }

  static TypeConverter<Day, String> $converterday = const DayConverter();
  static JsonTypeConverter2<DoseStatus, String, String> $converterstatus =
      const EnumNameConverter<DoseStatus>(DoseStatus.values);
  static TypeConverter<Amount, String> $converteramount =
      const AmountConverter();
  static JsonTypeConverter2<DoseUnit, String, String> $converterunit =
      const EnumNameConverter<DoseUnit>(DoseUnit.values);
  static TypeConverter<DateTime, int> $convertermoment =
      const MomentConverter();
}

class DoseLog extends DataClass implements Insertable<DoseLog> {
  final String id;
  final int updatedAt;
  final String updatedBy;
  final bool deleted;
  final String planId;
  final String memberId;
  final String medicineId;

  /// The slot this dose belongs to, or null when it was on demand.
  final String? slotId;
  final Day day;
  final DoseStatus status;
  final Amount amount;
  final DoseUnit unit;

  /// When it was taken or skipped.
  final DateTime moment;
  final String givenBy;
  final String note;
  const DoseLog({
    required this.id,
    required this.updatedAt,
    required this.updatedBy,
    required this.deleted,
    required this.planId,
    required this.memberId,
    required this.medicineId,
    this.slotId,
    required this.day,
    required this.status,
    required this.amount,
    required this.unit,
    required this.moment,
    required this.givenBy,
    required this.note,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['updated_at'] = Variable<int>(updatedAt);
    map['updated_by'] = Variable<String>(updatedBy);
    map['deleted'] = Variable<bool>(deleted);
    map['plan_id'] = Variable<String>(planId);
    map['member_id'] = Variable<String>(memberId);
    map['medicine_id'] = Variable<String>(medicineId);
    if (!nullToAbsent || slotId != null) {
      map['slot_id'] = Variable<String>(slotId);
    }
    {
      map['day'] = Variable<String>($DoseLogsTable.$converterday.toSql(day));
    }
    {
      map['status'] = Variable<String>(
        $DoseLogsTable.$converterstatus.toSql(status),
      );
    }
    {
      map['amount'] = Variable<String>(
        $DoseLogsTable.$converteramount.toSql(amount),
      );
    }
    {
      map['unit'] = Variable<String>($DoseLogsTable.$converterunit.toSql(unit));
    }
    {
      map['moment'] = Variable<int>(
        $DoseLogsTable.$convertermoment.toSql(moment),
      );
    }
    map['given_by'] = Variable<String>(givenBy);
    map['note'] = Variable<String>(note);
    return map;
  }

  DoseLogsCompanion toCompanion(bool nullToAbsent) {
    return DoseLogsCompanion(
      id: Value(id),
      updatedAt: Value(updatedAt),
      updatedBy: Value(updatedBy),
      deleted: Value(deleted),
      planId: Value(planId),
      memberId: Value(memberId),
      medicineId: Value(medicineId),
      slotId: slotId == null && nullToAbsent
          ? const Value.absent()
          : Value(slotId),
      day: Value(day),
      status: Value(status),
      amount: Value(amount),
      unit: Value(unit),
      moment: Value(moment),
      givenBy: Value(givenBy),
      note: Value(note),
    );
  }

  factory DoseLog.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DoseLog(
      id: serializer.fromJson<String>(json['id']),
      updatedAt: serializer.fromJson<int>(json['updatedAt']),
      updatedBy: serializer.fromJson<String>(json['updatedBy']),
      deleted: serializer.fromJson<bool>(json['deleted']),
      planId: serializer.fromJson<String>(json['planId']),
      memberId: serializer.fromJson<String>(json['memberId']),
      medicineId: serializer.fromJson<String>(json['medicineId']),
      slotId: serializer.fromJson<String?>(json['slotId']),
      day: serializer.fromJson<Day>(json['day']),
      status: $DoseLogsTable.$converterstatus.fromJson(
        serializer.fromJson<String>(json['status']),
      ),
      amount: serializer.fromJson<Amount>(json['amount']),
      unit: $DoseLogsTable.$converterunit.fromJson(
        serializer.fromJson<String>(json['unit']),
      ),
      moment: serializer.fromJson<DateTime>(json['moment']),
      givenBy: serializer.fromJson<String>(json['givenBy']),
      note: serializer.fromJson<String>(json['note']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'updatedAt': serializer.toJson<int>(updatedAt),
      'updatedBy': serializer.toJson<String>(updatedBy),
      'deleted': serializer.toJson<bool>(deleted),
      'planId': serializer.toJson<String>(planId),
      'memberId': serializer.toJson<String>(memberId),
      'medicineId': serializer.toJson<String>(medicineId),
      'slotId': serializer.toJson<String?>(slotId),
      'day': serializer.toJson<Day>(day),
      'status': serializer.toJson<String>(
        $DoseLogsTable.$converterstatus.toJson(status),
      ),
      'amount': serializer.toJson<Amount>(amount),
      'unit': serializer.toJson<String>(
        $DoseLogsTable.$converterunit.toJson(unit),
      ),
      'moment': serializer.toJson<DateTime>(moment),
      'givenBy': serializer.toJson<String>(givenBy),
      'note': serializer.toJson<String>(note),
    };
  }

  DoseLog copyWith({
    String? id,
    int? updatedAt,
    String? updatedBy,
    bool? deleted,
    String? planId,
    String? memberId,
    String? medicineId,
    Value<String?> slotId = const Value.absent(),
    Day? day,
    DoseStatus? status,
    Amount? amount,
    DoseUnit? unit,
    DateTime? moment,
    String? givenBy,
    String? note,
  }) => DoseLog(
    id: id ?? this.id,
    updatedAt: updatedAt ?? this.updatedAt,
    updatedBy: updatedBy ?? this.updatedBy,
    deleted: deleted ?? this.deleted,
    planId: planId ?? this.planId,
    memberId: memberId ?? this.memberId,
    medicineId: medicineId ?? this.medicineId,
    slotId: slotId.present ? slotId.value : this.slotId,
    day: day ?? this.day,
    status: status ?? this.status,
    amount: amount ?? this.amount,
    unit: unit ?? this.unit,
    moment: moment ?? this.moment,
    givenBy: givenBy ?? this.givenBy,
    note: note ?? this.note,
  );
  DoseLog copyWithCompanion(DoseLogsCompanion data) {
    return DoseLog(
      id: data.id.present ? data.id.value : this.id,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      updatedBy: data.updatedBy.present ? data.updatedBy.value : this.updatedBy,
      deleted: data.deleted.present ? data.deleted.value : this.deleted,
      planId: data.planId.present ? data.planId.value : this.planId,
      memberId: data.memberId.present ? data.memberId.value : this.memberId,
      medicineId: data.medicineId.present
          ? data.medicineId.value
          : this.medicineId,
      slotId: data.slotId.present ? data.slotId.value : this.slotId,
      day: data.day.present ? data.day.value : this.day,
      status: data.status.present ? data.status.value : this.status,
      amount: data.amount.present ? data.amount.value : this.amount,
      unit: data.unit.present ? data.unit.value : this.unit,
      moment: data.moment.present ? data.moment.value : this.moment,
      givenBy: data.givenBy.present ? data.givenBy.value : this.givenBy,
      note: data.note.present ? data.note.value : this.note,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DoseLog(')
          ..write('id: $id, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('updatedBy: $updatedBy, ')
          ..write('deleted: $deleted, ')
          ..write('planId: $planId, ')
          ..write('memberId: $memberId, ')
          ..write('medicineId: $medicineId, ')
          ..write('slotId: $slotId, ')
          ..write('day: $day, ')
          ..write('status: $status, ')
          ..write('amount: $amount, ')
          ..write('unit: $unit, ')
          ..write('moment: $moment, ')
          ..write('givenBy: $givenBy, ')
          ..write('note: $note')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    updatedAt,
    updatedBy,
    deleted,
    planId,
    memberId,
    medicineId,
    slotId,
    day,
    status,
    amount,
    unit,
    moment,
    givenBy,
    note,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DoseLog &&
          other.id == this.id &&
          other.updatedAt == this.updatedAt &&
          other.updatedBy == this.updatedBy &&
          other.deleted == this.deleted &&
          other.planId == this.planId &&
          other.memberId == this.memberId &&
          other.medicineId == this.medicineId &&
          other.slotId == this.slotId &&
          other.day == this.day &&
          other.status == this.status &&
          other.amount == this.amount &&
          other.unit == this.unit &&
          other.moment == this.moment &&
          other.givenBy == this.givenBy &&
          other.note == this.note);
}

class DoseLogsCompanion extends UpdateCompanion<DoseLog> {
  final Value<String> id;
  final Value<int> updatedAt;
  final Value<String> updatedBy;
  final Value<bool> deleted;
  final Value<String> planId;
  final Value<String> memberId;
  final Value<String> medicineId;
  final Value<String?> slotId;
  final Value<Day> day;
  final Value<DoseStatus> status;
  final Value<Amount> amount;
  final Value<DoseUnit> unit;
  final Value<DateTime> moment;
  final Value<String> givenBy;
  final Value<String> note;
  final Value<int> rowid;
  const DoseLogsCompanion({
    this.id = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.updatedBy = const Value.absent(),
    this.deleted = const Value.absent(),
    this.planId = const Value.absent(),
    this.memberId = const Value.absent(),
    this.medicineId = const Value.absent(),
    this.slotId = const Value.absent(),
    this.day = const Value.absent(),
    this.status = const Value.absent(),
    this.amount = const Value.absent(),
    this.unit = const Value.absent(),
    this.moment = const Value.absent(),
    this.givenBy = const Value.absent(),
    this.note = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  DoseLogsCompanion.insert({
    required String id,
    required int updatedAt,
    required String updatedBy,
    this.deleted = const Value.absent(),
    required String planId,
    required String memberId,
    required String medicineId,
    this.slotId = const Value.absent(),
    required Day day,
    required DoseStatus status,
    required Amount amount,
    required DoseUnit unit,
    required DateTime moment,
    this.givenBy = const Value.absent(),
    this.note = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       updatedAt = Value(updatedAt),
       updatedBy = Value(updatedBy),
       planId = Value(planId),
       memberId = Value(memberId),
       medicineId = Value(medicineId),
       day = Value(day),
       status = Value(status),
       amount = Value(amount),
       unit = Value(unit),
       moment = Value(moment);
  static Insertable<DoseLog> custom({
    Expression<String>? id,
    Expression<int>? updatedAt,
    Expression<String>? updatedBy,
    Expression<bool>? deleted,
    Expression<String>? planId,
    Expression<String>? memberId,
    Expression<String>? medicineId,
    Expression<String>? slotId,
    Expression<String>? day,
    Expression<String>? status,
    Expression<String>? amount,
    Expression<String>? unit,
    Expression<int>? moment,
    Expression<String>? givenBy,
    Expression<String>? note,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (updatedBy != null) 'updated_by': updatedBy,
      if (deleted != null) 'deleted': deleted,
      if (planId != null) 'plan_id': planId,
      if (memberId != null) 'member_id': memberId,
      if (medicineId != null) 'medicine_id': medicineId,
      if (slotId != null) 'slot_id': slotId,
      if (day != null) 'day': day,
      if (status != null) 'status': status,
      if (amount != null) 'amount': amount,
      if (unit != null) 'unit': unit,
      if (moment != null) 'moment': moment,
      if (givenBy != null) 'given_by': givenBy,
      if (note != null) 'note': note,
      if (rowid != null) 'rowid': rowid,
    });
  }

  DoseLogsCompanion copyWith({
    Value<String>? id,
    Value<int>? updatedAt,
    Value<String>? updatedBy,
    Value<bool>? deleted,
    Value<String>? planId,
    Value<String>? memberId,
    Value<String>? medicineId,
    Value<String?>? slotId,
    Value<Day>? day,
    Value<DoseStatus>? status,
    Value<Amount>? amount,
    Value<DoseUnit>? unit,
    Value<DateTime>? moment,
    Value<String>? givenBy,
    Value<String>? note,
    Value<int>? rowid,
  }) {
    return DoseLogsCompanion(
      id: id ?? this.id,
      updatedAt: updatedAt ?? this.updatedAt,
      updatedBy: updatedBy ?? this.updatedBy,
      deleted: deleted ?? this.deleted,
      planId: planId ?? this.planId,
      memberId: memberId ?? this.memberId,
      medicineId: medicineId ?? this.medicineId,
      slotId: slotId ?? this.slotId,
      day: day ?? this.day,
      status: status ?? this.status,
      amount: amount ?? this.amount,
      unit: unit ?? this.unit,
      moment: moment ?? this.moment,
      givenBy: givenBy ?? this.givenBy,
      note: note ?? this.note,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (updatedBy.present) {
      map['updated_by'] = Variable<String>(updatedBy.value);
    }
    if (deleted.present) {
      map['deleted'] = Variable<bool>(deleted.value);
    }
    if (planId.present) {
      map['plan_id'] = Variable<String>(planId.value);
    }
    if (memberId.present) {
      map['member_id'] = Variable<String>(memberId.value);
    }
    if (medicineId.present) {
      map['medicine_id'] = Variable<String>(medicineId.value);
    }
    if (slotId.present) {
      map['slot_id'] = Variable<String>(slotId.value);
    }
    if (day.present) {
      map['day'] = Variable<String>(
        $DoseLogsTable.$converterday.toSql(day.value),
      );
    }
    if (status.present) {
      map['status'] = Variable<String>(
        $DoseLogsTable.$converterstatus.toSql(status.value),
      );
    }
    if (amount.present) {
      map['amount'] = Variable<String>(
        $DoseLogsTable.$converteramount.toSql(amount.value),
      );
    }
    if (unit.present) {
      map['unit'] = Variable<String>(
        $DoseLogsTable.$converterunit.toSql(unit.value),
      );
    }
    if (moment.present) {
      map['moment'] = Variable<int>(
        $DoseLogsTable.$convertermoment.toSql(moment.value),
      );
    }
    if (givenBy.present) {
      map['given_by'] = Variable<String>(givenBy.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DoseLogsCompanion(')
          ..write('id: $id, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('updatedBy: $updatedBy, ')
          ..write('deleted: $deleted, ')
          ..write('planId: $planId, ')
          ..write('memberId: $memberId, ')
          ..write('medicineId: $medicineId, ')
          ..write('slotId: $slotId, ')
          ..write('day: $day, ')
          ..write('status: $status, ')
          ..write('amount: $amount, ')
          ..write('unit: $unit, ')
          ..write('moment: $moment, ')
          ..write('givenBy: $givenBy, ')
          ..write('note: $note, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $MeasurementsTable extends Measurements
    with TableInfo<$MeasurementsTable, Measurement> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MeasurementsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedByMeta = const VerificationMeta(
    'updatedBy',
  );
  @override
  late final GeneratedColumn<String> updatedBy = GeneratedColumn<String>(
    'updated_by',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedMeta = const VerificationMeta(
    'deleted',
  );
  @override
  late final GeneratedColumn<bool> deleted = GeneratedColumn<bool>(
    'deleted',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("deleted" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _memberIdMeta = const VerificationMeta(
    'memberId',
  );
  @override
  late final GeneratedColumn<String> memberId = GeneratedColumn<String>(
    'member_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<MeasurementType, String> type =
      GeneratedColumn<String>(
        'type',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<MeasurementType>($MeasurementsTable.$convertertype);
  static const VerificationMeta _valueMeta = const VerificationMeta('value');
  @override
  late final GeneratedColumn<double> value = GeneratedColumn<double>(
    'value',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, int> moment =
      GeneratedColumn<int>(
        'moment',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($MeasurementsTable.$convertermoment);
  @override
  List<GeneratedColumn> get $columns => [
    id,
    updatedAt,
    updatedBy,
    deleted,
    memberId,
    type,
    value,
    moment,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'measurements';
  @override
  VerificationContext validateIntegrity(
    Insertable<Measurement> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('updated_by')) {
      context.handle(
        _updatedByMeta,
        updatedBy.isAcceptableOrUnknown(data['updated_by']!, _updatedByMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedByMeta);
    }
    if (data.containsKey('deleted')) {
      context.handle(
        _deletedMeta,
        deleted.isAcceptableOrUnknown(data['deleted']!, _deletedMeta),
      );
    }
    if (data.containsKey('member_id')) {
      context.handle(
        _memberIdMeta,
        memberId.isAcceptableOrUnknown(data['member_id']!, _memberIdMeta),
      );
    } else if (isInserting) {
      context.missing(_memberIdMeta);
    }
    if (data.containsKey('value')) {
      context.handle(
        _valueMeta,
        value.isAcceptableOrUnknown(data['value']!, _valueMeta),
      );
    } else if (isInserting) {
      context.missing(_valueMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Measurement map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Measurement(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at'],
      )!,
      updatedBy: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}updated_by'],
      )!,
      deleted: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}deleted'],
      )!,
      memberId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}member_id'],
      )!,
      type: $MeasurementsTable.$convertertype.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}type'],
        )!,
      ),
      value: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}value'],
      )!,
      moment: $MeasurementsTable.$convertermoment.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}moment'],
        )!,
      ),
    );
  }

  @override
  $MeasurementsTable createAlias(String alias) {
    return $MeasurementsTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<MeasurementType, String, String> $convertertype =
      const EnumNameConverter<MeasurementType>(MeasurementType.values);
  static TypeConverter<DateTime, int> $convertermoment =
      const MomentConverter();
}

class Measurement extends DataClass implements Insertable<Measurement> {
  final String id;
  final int updatedAt;
  final String updatedBy;
  final bool deleted;
  final String memberId;
  final MeasurementType type;
  final double value;
  final DateTime moment;
  const Measurement({
    required this.id,
    required this.updatedAt,
    required this.updatedBy,
    required this.deleted,
    required this.memberId,
    required this.type,
    required this.value,
    required this.moment,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['updated_at'] = Variable<int>(updatedAt);
    map['updated_by'] = Variable<String>(updatedBy);
    map['deleted'] = Variable<bool>(deleted);
    map['member_id'] = Variable<String>(memberId);
    {
      map['type'] = Variable<String>(
        $MeasurementsTable.$convertertype.toSql(type),
      );
    }
    map['value'] = Variable<double>(value);
    {
      map['moment'] = Variable<int>(
        $MeasurementsTable.$convertermoment.toSql(moment),
      );
    }
    return map;
  }

  MeasurementsCompanion toCompanion(bool nullToAbsent) {
    return MeasurementsCompanion(
      id: Value(id),
      updatedAt: Value(updatedAt),
      updatedBy: Value(updatedBy),
      deleted: Value(deleted),
      memberId: Value(memberId),
      type: Value(type),
      value: Value(value),
      moment: Value(moment),
    );
  }

  factory Measurement.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Measurement(
      id: serializer.fromJson<String>(json['id']),
      updatedAt: serializer.fromJson<int>(json['updatedAt']),
      updatedBy: serializer.fromJson<String>(json['updatedBy']),
      deleted: serializer.fromJson<bool>(json['deleted']),
      memberId: serializer.fromJson<String>(json['memberId']),
      type: $MeasurementsTable.$convertertype.fromJson(
        serializer.fromJson<String>(json['type']),
      ),
      value: serializer.fromJson<double>(json['value']),
      moment: serializer.fromJson<DateTime>(json['moment']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'updatedAt': serializer.toJson<int>(updatedAt),
      'updatedBy': serializer.toJson<String>(updatedBy),
      'deleted': serializer.toJson<bool>(deleted),
      'memberId': serializer.toJson<String>(memberId),
      'type': serializer.toJson<String>(
        $MeasurementsTable.$convertertype.toJson(type),
      ),
      'value': serializer.toJson<double>(value),
      'moment': serializer.toJson<DateTime>(moment),
    };
  }

  Measurement copyWith({
    String? id,
    int? updatedAt,
    String? updatedBy,
    bool? deleted,
    String? memberId,
    MeasurementType? type,
    double? value,
    DateTime? moment,
  }) => Measurement(
    id: id ?? this.id,
    updatedAt: updatedAt ?? this.updatedAt,
    updatedBy: updatedBy ?? this.updatedBy,
    deleted: deleted ?? this.deleted,
    memberId: memberId ?? this.memberId,
    type: type ?? this.type,
    value: value ?? this.value,
    moment: moment ?? this.moment,
  );
  Measurement copyWithCompanion(MeasurementsCompanion data) {
    return Measurement(
      id: data.id.present ? data.id.value : this.id,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      updatedBy: data.updatedBy.present ? data.updatedBy.value : this.updatedBy,
      deleted: data.deleted.present ? data.deleted.value : this.deleted,
      memberId: data.memberId.present ? data.memberId.value : this.memberId,
      type: data.type.present ? data.type.value : this.type,
      value: data.value.present ? data.value.value : this.value,
      moment: data.moment.present ? data.moment.value : this.moment,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Measurement(')
          ..write('id: $id, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('updatedBy: $updatedBy, ')
          ..write('deleted: $deleted, ')
          ..write('memberId: $memberId, ')
          ..write('type: $type, ')
          ..write('value: $value, ')
          ..write('moment: $moment')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    updatedAt,
    updatedBy,
    deleted,
    memberId,
    type,
    value,
    moment,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Measurement &&
          other.id == this.id &&
          other.updatedAt == this.updatedAt &&
          other.updatedBy == this.updatedBy &&
          other.deleted == this.deleted &&
          other.memberId == this.memberId &&
          other.type == this.type &&
          other.value == this.value &&
          other.moment == this.moment);
}

class MeasurementsCompanion extends UpdateCompanion<Measurement> {
  final Value<String> id;
  final Value<int> updatedAt;
  final Value<String> updatedBy;
  final Value<bool> deleted;
  final Value<String> memberId;
  final Value<MeasurementType> type;
  final Value<double> value;
  final Value<DateTime> moment;
  final Value<int> rowid;
  const MeasurementsCompanion({
    this.id = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.updatedBy = const Value.absent(),
    this.deleted = const Value.absent(),
    this.memberId = const Value.absent(),
    this.type = const Value.absent(),
    this.value = const Value.absent(),
    this.moment = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  MeasurementsCompanion.insert({
    required String id,
    required int updatedAt,
    required String updatedBy,
    this.deleted = const Value.absent(),
    required String memberId,
    required MeasurementType type,
    required double value,
    required DateTime moment,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       updatedAt = Value(updatedAt),
       updatedBy = Value(updatedBy),
       memberId = Value(memberId),
       type = Value(type),
       value = Value(value),
       moment = Value(moment);
  static Insertable<Measurement> custom({
    Expression<String>? id,
    Expression<int>? updatedAt,
    Expression<String>? updatedBy,
    Expression<bool>? deleted,
    Expression<String>? memberId,
    Expression<String>? type,
    Expression<double>? value,
    Expression<int>? moment,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (updatedBy != null) 'updated_by': updatedBy,
      if (deleted != null) 'deleted': deleted,
      if (memberId != null) 'member_id': memberId,
      if (type != null) 'type': type,
      if (value != null) 'value': value,
      if (moment != null) 'moment': moment,
      if (rowid != null) 'rowid': rowid,
    });
  }

  MeasurementsCompanion copyWith({
    Value<String>? id,
    Value<int>? updatedAt,
    Value<String>? updatedBy,
    Value<bool>? deleted,
    Value<String>? memberId,
    Value<MeasurementType>? type,
    Value<double>? value,
    Value<DateTime>? moment,
    Value<int>? rowid,
  }) {
    return MeasurementsCompanion(
      id: id ?? this.id,
      updatedAt: updatedAt ?? this.updatedAt,
      updatedBy: updatedBy ?? this.updatedBy,
      deleted: deleted ?? this.deleted,
      memberId: memberId ?? this.memberId,
      type: type ?? this.type,
      value: value ?? this.value,
      moment: moment ?? this.moment,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (updatedBy.present) {
      map['updated_by'] = Variable<String>(updatedBy.value);
    }
    if (deleted.present) {
      map['deleted'] = Variable<bool>(deleted.value);
    }
    if (memberId.present) {
      map['member_id'] = Variable<String>(memberId.value);
    }
    if (type.present) {
      map['type'] = Variable<String>(
        $MeasurementsTable.$convertertype.toSql(type.value),
      );
    }
    if (value.present) {
      map['value'] = Variable<double>(value.value);
    }
    if (moment.present) {
      map['moment'] = Variable<int>(
        $MeasurementsTable.$convertermoment.toSql(moment.value),
      );
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MeasurementsCompanion(')
          ..write('id: $id, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('updatedBy: $updatedBy, ')
          ..write('deleted: $deleted, ')
          ..write('memberId: $memberId, ')
          ..write('type: $type, ')
          ..write('value: $value, ')
          ..write('moment: $moment, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $MembersTable members = $MembersTable(this);
  late final $MedicinesTable medicines = $MedicinesTable(this);
  late final $PackagesTable packages = $PackagesTable(this);
  late final $PlansTable plans = $PlansTable(this);
  late final $DoseLogsTable doseLogs = $DoseLogsTable(this);
  late final $MeasurementsTable measurements = $MeasurementsTable(this);
  late final Index packagesMedicine = Index(
    'packages_medicine',
    'CREATE INDEX packages_medicine ON packages (medicine_id)',
  );
  late final Index doseLogsDay = Index(
    'dose_logs_day',
    'CREATE INDEX dose_logs_day ON dose_logs (day)',
  );
  late final Index doseLogsMoment = Index(
    'dose_logs_moment',
    'CREATE INDEX dose_logs_moment ON dose_logs (moment)',
  );
  late final Index measurementsMember = Index(
    'measurements_member',
    'CREATE INDEX measurements_member ON measurements (member_id)',
  );
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    members,
    medicines,
    packages,
    plans,
    doseLogs,
    measurements,
    packagesMedicine,
    doseLogsDay,
    doseLogsMoment,
    measurementsMember,
  ];
}

typedef $$MembersTableCreateCompanionBuilder = MembersCompanion Function({
  required String id,
  required int updatedAt,
  required String updatedBy,
  Value<bool> deleted,
  required String name,
  Value<Day?> birthDate,
  Value<Sex?> sex,
  required int color,
  required Set<MeasurementType> tracked,
  Value<int> rowid,
});
typedef $$MembersTableUpdateCompanionBuilder = MembersCompanion Function({
  Value<String> id,
  Value<int> updatedAt,
  Value<String> updatedBy,
  Value<bool> deleted,
  Value<String> name,
  Value<Day?> birthDate,
  Value<Sex?> sex,
  Value<int> color,
  Value<Set<MeasurementType>> tracked,
  Value<int> rowid,
});

class $$MembersTableFilterComposer
    extends Composer<_$AppDatabase, $MembersTable> {
  $$MembersTableFilterComposer({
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

  ColumnFilters<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get updatedBy => $composableBuilder(
    column: $table.updatedBy,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<Day?, Day, String> get birthDate =>
      $composableBuilder(
        column: $table.birthDate,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<Sex?, Sex, String> get sex =>
      $composableBuilder(
        column: $table.sex,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<int> get color => $composableBuilder(
    column: $table.color,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<
    Set<MeasurementType>,
    Set<MeasurementType>,
    String
  >
  get tracked => $composableBuilder(
    column: $table.tracked,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );
}

class $$MembersTableOrderingComposer
    extends Composer<_$AppDatabase, $MembersTable> {
  $$MembersTableOrderingComposer({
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

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get updatedBy => $composableBuilder(
    column: $table.updatedBy,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get birthDate => $composableBuilder(
    column: $table.birthDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sex => $composableBuilder(
    column: $table.sex,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get color => $composableBuilder(
    column: $table.color,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get tracked => $composableBuilder(
    column: $table.tracked,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$MembersTableAnnotationComposer
    extends Composer<_$AppDatabase, $MembersTable> {
  $$MembersTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<String> get updatedBy =>
      $composableBuilder(column: $table.updatedBy, builder: (column) => column);

  GeneratedColumn<bool> get deleted =>
      $composableBuilder(column: $table.deleted, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Day?, String> get birthDate =>
      $composableBuilder(column: $table.birthDate, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Sex?, String> get sex =>
      $composableBuilder(column: $table.sex, builder: (column) => column);

  GeneratedColumn<int> get color =>
      $composableBuilder(column: $table.color, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Set<MeasurementType>, String> get tracked =>
      $composableBuilder(column: $table.tracked, builder: (column) => column);
}

class $$MembersTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $MembersTable,
          Member,
          $$MembersTableFilterComposer,
          $$MembersTableOrderingComposer,
          $$MembersTableAnnotationComposer,
          $$MembersTableCreateCompanionBuilder,
          $$MembersTableUpdateCompanionBuilder,
          (Member, BaseReferences<_$AppDatabase, $MembersTable, Member>),
          Member,
          PrefetchHooks Function()
        > {
  $$MembersTableTableManager(_$AppDatabase db, $MembersTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MembersTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MembersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$MembersTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<String> updatedBy = const Value.absent(),
                Value<bool> deleted = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<Day?> birthDate = const Value.absent(),
                Value<Sex?> sex = const Value.absent(),
                Value<int> color = const Value.absent(),
                Value<Set<MeasurementType>> tracked = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MembersCompanion(
                id: id,
                updatedAt: updatedAt,
                updatedBy: updatedBy,
                deleted: deleted,
                name: name,
                birthDate: birthDate,
                sex: sex,
                color: color,
                tracked: tracked,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required int updatedAt,
                required String updatedBy,
                Value<bool> deleted = const Value.absent(),
                required String name,
                Value<Day?> birthDate = const Value.absent(),
                Value<Sex?> sex = const Value.absent(),
                required int color,
                required Set<MeasurementType> tracked,
                Value<int> rowid = const Value.absent(),
              }) => MembersCompanion.insert(
                id: id,
                updatedAt: updatedAt,
                updatedBy: updatedBy,
                deleted: deleted,
                name: name,
                birthDate: birthDate,
                sex: sex,
                color: color,
                tracked: tracked,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$MembersTable, Member>(table),
                  BaseReferences<_$AppDatabase, $MembersTable, Member>(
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

typedef $$MembersTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $MembersTable,
      Member,
      $$MembersTableFilterComposer,
      $$MembersTableOrderingComposer,
      $$MembersTableAnnotationComposer,
      $$MembersTableCreateCompanionBuilder,
      $$MembersTableUpdateCompanionBuilder,
      (Member, BaseReferences<_$AppDatabase, $MembersTable, Member>),
      Member,
      PrefetchHooks Function()
    >;
typedef $$MedicinesTableCreateCompanionBuilder = MedicinesCompanion Function({
  required String id,
  required int updatedAt,
  required String updatedBy,
  Value<bool> deleted,
  required String name,
  required MedicineKind kind,
  Value<String> note,
  required Amount defaultAmount,
  required DoseUnit defaultUnit,
  required bool defaultOnDemand,
  required List<int> defaultTimes,
  Value<int> rowid,
});
typedef $$MedicinesTableUpdateCompanionBuilder = MedicinesCompanion Function({
  Value<String> id,
  Value<int> updatedAt,
  Value<String> updatedBy,
  Value<bool> deleted,
  Value<String> name,
  Value<MedicineKind> kind,
  Value<String> note,
  Value<Amount> defaultAmount,
  Value<DoseUnit> defaultUnit,
  Value<bool> defaultOnDemand,
  Value<List<int>> defaultTimes,
  Value<int> rowid,
});

class $$MedicinesTableFilterComposer
    extends Composer<_$AppDatabase, $MedicinesTable> {
  $$MedicinesTableFilterComposer({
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

  ColumnFilters<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get updatedBy => $composableBuilder(
    column: $table.updatedBy,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<MedicineKind, MedicineKind, String> get kind =>
      $composableBuilder(
        column: $table.kind,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<Amount, Amount, String> get defaultAmount =>
      $composableBuilder(
        column: $table.defaultAmount,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<DoseUnit, DoseUnit, String> get defaultUnit =>
      $composableBuilder(
        column: $table.defaultUnit,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<bool> get defaultOnDemand => $composableBuilder(
    column: $table.defaultOnDemand,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<List<int>, List<int>, String>
  get defaultTimes => $composableBuilder(
    column: $table.defaultTimes,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );
}

class $$MedicinesTableOrderingComposer
    extends Composer<_$AppDatabase, $MedicinesTable> {
  $$MedicinesTableOrderingComposer({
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

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get updatedBy => $composableBuilder(
    column: $table.updatedBy,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get defaultAmount => $composableBuilder(
    column: $table.defaultAmount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get defaultUnit => $composableBuilder(
    column: $table.defaultUnit,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get defaultOnDemand => $composableBuilder(
    column: $table.defaultOnDemand,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get defaultTimes => $composableBuilder(
    column: $table.defaultTimes,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$MedicinesTableAnnotationComposer
    extends Composer<_$AppDatabase, $MedicinesTable> {
  $$MedicinesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<String> get updatedBy =>
      $composableBuilder(column: $table.updatedBy, builder: (column) => column);

  GeneratedColumn<bool> get deleted =>
      $composableBuilder(column: $table.deleted, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumnWithTypeConverter<MedicineKind, String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Amount, String> get defaultAmount =>
      $composableBuilder(
        column: $table.defaultAmount,
        builder: (column) => column,
      );

  GeneratedColumnWithTypeConverter<DoseUnit, String> get defaultUnit =>
      $composableBuilder(
        column: $table.defaultUnit,
        builder: (column) => column,
      );

  GeneratedColumn<bool> get defaultOnDemand => $composableBuilder(
    column: $table.defaultOnDemand,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<List<int>, String> get defaultTimes =>
      $composableBuilder(
        column: $table.defaultTimes,
        builder: (column) => column,
      );
}

class $$MedicinesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $MedicinesTable,
          Medicine,
          $$MedicinesTableFilterComposer,
          $$MedicinesTableOrderingComposer,
          $$MedicinesTableAnnotationComposer,
          $$MedicinesTableCreateCompanionBuilder,
          $$MedicinesTableUpdateCompanionBuilder,
          (Medicine, BaseReferences<_$AppDatabase, $MedicinesTable, Medicine>),
          Medicine,
          PrefetchHooks Function()
        > {
  $$MedicinesTableTableManager(_$AppDatabase db, $MedicinesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MedicinesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MedicinesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$MedicinesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<String> updatedBy = const Value.absent(),
                Value<bool> deleted = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<MedicineKind> kind = const Value.absent(),
                Value<String> note = const Value.absent(),
                Value<Amount> defaultAmount = const Value.absent(),
                Value<DoseUnit> defaultUnit = const Value.absent(),
                Value<bool> defaultOnDemand = const Value.absent(),
                Value<List<int>> defaultTimes = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MedicinesCompanion(
                id: id,
                updatedAt: updatedAt,
                updatedBy: updatedBy,
                deleted: deleted,
                name: name,
                kind: kind,
                note: note,
                defaultAmount: defaultAmount,
                defaultUnit: defaultUnit,
                defaultOnDemand: defaultOnDemand,
                defaultTimes: defaultTimes,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required int updatedAt,
                required String updatedBy,
                Value<bool> deleted = const Value.absent(),
                required String name,
                required MedicineKind kind,
                Value<String> note = const Value.absent(),
                required Amount defaultAmount,
                required DoseUnit defaultUnit,
                required bool defaultOnDemand,
                required List<int> defaultTimes,
                Value<int> rowid = const Value.absent(),
              }) => MedicinesCompanion.insert(
                id: id,
                updatedAt: updatedAt,
                updatedBy: updatedBy,
                deleted: deleted,
                name: name,
                kind: kind,
                note: note,
                defaultAmount: defaultAmount,
                defaultUnit: defaultUnit,
                defaultOnDemand: defaultOnDemand,
                defaultTimes: defaultTimes,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$MedicinesTable, Medicine>(table),
                  BaseReferences<_$AppDatabase, $MedicinesTable, Medicine>(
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

typedef $$MedicinesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $MedicinesTable,
      Medicine,
      $$MedicinesTableFilterComposer,
      $$MedicinesTableOrderingComposer,
      $$MedicinesTableAnnotationComposer,
      $$MedicinesTableCreateCompanionBuilder,
      $$MedicinesTableUpdateCompanionBuilder,
      (Medicine, BaseReferences<_$AppDatabase, $MedicinesTable, Medicine>),
      Medicine,
      PrefetchHooks Function()
    >;
typedef $$PackagesTableCreateCompanionBuilder = PackagesCompanion Function({
  required String id,
  required int updatedAt,
  required String updatedBy,
  Value<bool> deleted,
  required String medicineId,
  Value<double?> amount,
  required DoseUnit unit,
  Value<Day?> expires,
  required DateTime countedAt,
  Value<int> rowid,
});
typedef $$PackagesTableUpdateCompanionBuilder = PackagesCompanion Function({
  Value<String> id,
  Value<int> updatedAt,
  Value<String> updatedBy,
  Value<bool> deleted,
  Value<String> medicineId,
  Value<double?> amount,
  Value<DoseUnit> unit,
  Value<Day?> expires,
  Value<DateTime> countedAt,
  Value<int> rowid,
});

class $$PackagesTableFilterComposer
    extends Composer<_$AppDatabase, $PackagesTable> {
  $$PackagesTableFilterComposer({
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

  ColumnFilters<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get updatedBy => $composableBuilder(
    column: $table.updatedBy,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get medicineId => $composableBuilder(
    column: $table.medicineId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<DoseUnit, DoseUnit, String> get unit =>
      $composableBuilder(
        column: $table.unit,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<Day?, Day, String> get expires =>
      $composableBuilder(
        column: $table.expires,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<DateTime, DateTime, int> get countedAt =>
      $composableBuilder(
        column: $table.countedAt,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );
}

class $$PackagesTableOrderingComposer
    extends Composer<_$AppDatabase, $PackagesTable> {
  $$PackagesTableOrderingComposer({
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

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get updatedBy => $composableBuilder(
    column: $table.updatedBy,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get medicineId => $composableBuilder(
    column: $table.medicineId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get unit => $composableBuilder(
    column: $table.unit,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get expires => $composableBuilder(
    column: $table.expires,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get countedAt => $composableBuilder(
    column: $table.countedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PackagesTableAnnotationComposer
    extends Composer<_$AppDatabase, $PackagesTable> {
  $$PackagesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<String> get updatedBy =>
      $composableBuilder(column: $table.updatedBy, builder: (column) => column);

  GeneratedColumn<bool> get deleted =>
      $composableBuilder(column: $table.deleted, builder: (column) => column);

  GeneratedColumn<String> get medicineId => $composableBuilder(
    column: $table.medicineId,
    builder: (column) => column,
  );

  GeneratedColumn<double> get amount =>
      $composableBuilder(column: $table.amount, builder: (column) => column);

  GeneratedColumnWithTypeConverter<DoseUnit, String> get unit =>
      $composableBuilder(column: $table.unit, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Day?, String> get expires =>
      $composableBuilder(column: $table.expires, builder: (column) => column);

  GeneratedColumnWithTypeConverter<DateTime, int> get countedAt =>
      $composableBuilder(column: $table.countedAt, builder: (column) => column);
}

class $$PackagesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PackagesTable,
          Package,
          $$PackagesTableFilterComposer,
          $$PackagesTableOrderingComposer,
          $$PackagesTableAnnotationComposer,
          $$PackagesTableCreateCompanionBuilder,
          $$PackagesTableUpdateCompanionBuilder,
          (Package, BaseReferences<_$AppDatabase, $PackagesTable, Package>),
          Package,
          PrefetchHooks Function()
        > {
  $$PackagesTableTableManager(_$AppDatabase db, $PackagesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PackagesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PackagesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PackagesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<String> updatedBy = const Value.absent(),
                Value<bool> deleted = const Value.absent(),
                Value<String> medicineId = const Value.absent(),
                Value<double?> amount = const Value.absent(),
                Value<DoseUnit> unit = const Value.absent(),
                Value<Day?> expires = const Value.absent(),
                Value<DateTime> countedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PackagesCompanion(
                id: id,
                updatedAt: updatedAt,
                updatedBy: updatedBy,
                deleted: deleted,
                medicineId: medicineId,
                amount: amount,
                unit: unit,
                expires: expires,
                countedAt: countedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required int updatedAt,
                required String updatedBy,
                Value<bool> deleted = const Value.absent(),
                required String medicineId,
                Value<double?> amount = const Value.absent(),
                required DoseUnit unit,
                Value<Day?> expires = const Value.absent(),
                required DateTime countedAt,
                Value<int> rowid = const Value.absent(),
              }) => PackagesCompanion.insert(
                id: id,
                updatedAt: updatedAt,
                updatedBy: updatedBy,
                deleted: deleted,
                medicineId: medicineId,
                amount: amount,
                unit: unit,
                expires: expires,
                countedAt: countedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PackagesTable, Package>(table),
                  BaseReferences<_$AppDatabase, $PackagesTable, Package>(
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

typedef $$PackagesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PackagesTable,
      Package,
      $$PackagesTableFilterComposer,
      $$PackagesTableOrderingComposer,
      $$PackagesTableAnnotationComposer,
      $$PackagesTableCreateCompanionBuilder,
      $$PackagesTableUpdateCompanionBuilder,
      (Package, BaseReferences<_$AppDatabase, $PackagesTable, Package>),
      Package,
      PrefetchHooks Function()
    >;
typedef $$PlansTableCreateCompanionBuilder = PlansCompanion Function({
  required String id,
  required int updatedAt,
  required String updatedBy,
  Value<bool> deleted,
  required String memberId,
  required String medicineId,
  required Schedule schedule,
  Value<Day?> endDate,
  Value<int> rowid,
});
typedef $$PlansTableUpdateCompanionBuilder = PlansCompanion Function({
  Value<String> id,
  Value<int> updatedAt,
  Value<String> updatedBy,
  Value<bool> deleted,
  Value<String> memberId,
  Value<String> medicineId,
  Value<Schedule> schedule,
  Value<Day?> endDate,
  Value<int> rowid,
});

class $$PlansTableFilterComposer extends Composer<_$AppDatabase, $PlansTable> {
  $$PlansTableFilterComposer({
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

  ColumnFilters<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get updatedBy => $composableBuilder(
    column: $table.updatedBy,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get memberId => $composableBuilder(
    column: $table.memberId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get medicineId => $composableBuilder(
    column: $table.medicineId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<Schedule, Schedule, String> get schedule =>
      $composableBuilder(
        column: $table.schedule,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<Day?, Day, String> get endDate =>
      $composableBuilder(
        column: $table.endDate,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );
}

class $$PlansTableOrderingComposer
    extends Composer<_$AppDatabase, $PlansTable> {
  $$PlansTableOrderingComposer({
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

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get updatedBy => $composableBuilder(
    column: $table.updatedBy,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get memberId => $composableBuilder(
    column: $table.memberId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get medicineId => $composableBuilder(
    column: $table.medicineId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get schedule => $composableBuilder(
    column: $table.schedule,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get endDate => $composableBuilder(
    column: $table.endDate,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PlansTableAnnotationComposer
    extends Composer<_$AppDatabase, $PlansTable> {
  $$PlansTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<String> get updatedBy =>
      $composableBuilder(column: $table.updatedBy, builder: (column) => column);

  GeneratedColumn<bool> get deleted =>
      $composableBuilder(column: $table.deleted, builder: (column) => column);

  GeneratedColumn<String> get memberId =>
      $composableBuilder(column: $table.memberId, builder: (column) => column);

  GeneratedColumn<String> get medicineId => $composableBuilder(
    column: $table.medicineId,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<Schedule, String> get schedule =>
      $composableBuilder(column: $table.schedule, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Day?, String> get endDate =>
      $composableBuilder(column: $table.endDate, builder: (column) => column);
}

class $$PlansTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PlansTable,
          Plan,
          $$PlansTableFilterComposer,
          $$PlansTableOrderingComposer,
          $$PlansTableAnnotationComposer,
          $$PlansTableCreateCompanionBuilder,
          $$PlansTableUpdateCompanionBuilder,
          (Plan, BaseReferences<_$AppDatabase, $PlansTable, Plan>),
          Plan,
          PrefetchHooks Function()
        > {
  $$PlansTableTableManager(_$AppDatabase db, $PlansTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PlansTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PlansTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PlansTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<String> updatedBy = const Value.absent(),
                Value<bool> deleted = const Value.absent(),
                Value<String> memberId = const Value.absent(),
                Value<String> medicineId = const Value.absent(),
                Value<Schedule> schedule = const Value.absent(),
                Value<Day?> endDate = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PlansCompanion(
                id: id,
                updatedAt: updatedAt,
                updatedBy: updatedBy,
                deleted: deleted,
                memberId: memberId,
                medicineId: medicineId,
                schedule: schedule,
                endDate: endDate,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required int updatedAt,
                required String updatedBy,
                Value<bool> deleted = const Value.absent(),
                required String memberId,
                required String medicineId,
                required Schedule schedule,
                Value<Day?> endDate = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PlansCompanion.insert(
                id: id,
                updatedAt: updatedAt,
                updatedBy: updatedBy,
                deleted: deleted,
                memberId: memberId,
                medicineId: medicineId,
                schedule: schedule,
                endDate: endDate,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PlansTable, Plan>(table),
                  BaseReferences<_$AppDatabase, $PlansTable, Plan>(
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

typedef $$PlansTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PlansTable,
      Plan,
      $$PlansTableFilterComposer,
      $$PlansTableOrderingComposer,
      $$PlansTableAnnotationComposer,
      $$PlansTableCreateCompanionBuilder,
      $$PlansTableUpdateCompanionBuilder,
      (Plan, BaseReferences<_$AppDatabase, $PlansTable, Plan>),
      Plan,
      PrefetchHooks Function()
    >;
typedef $$DoseLogsTableCreateCompanionBuilder = DoseLogsCompanion Function({
  required String id,
  required int updatedAt,
  required String updatedBy,
  Value<bool> deleted,
  required String planId,
  required String memberId,
  required String medicineId,
  Value<String?> slotId,
  required Day day,
  required DoseStatus status,
  required Amount amount,
  required DoseUnit unit,
  required DateTime moment,
  Value<String> givenBy,
  Value<String> note,
  Value<int> rowid,
});
typedef $$DoseLogsTableUpdateCompanionBuilder = DoseLogsCompanion Function({
  Value<String> id,
  Value<int> updatedAt,
  Value<String> updatedBy,
  Value<bool> deleted,
  Value<String> planId,
  Value<String> memberId,
  Value<String> medicineId,
  Value<String?> slotId,
  Value<Day> day,
  Value<DoseStatus> status,
  Value<Amount> amount,
  Value<DoseUnit> unit,
  Value<DateTime> moment,
  Value<String> givenBy,
  Value<String> note,
  Value<int> rowid,
});

class $$DoseLogsTableFilterComposer
    extends Composer<_$AppDatabase, $DoseLogsTable> {
  $$DoseLogsTableFilterComposer({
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

  ColumnFilters<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get updatedBy => $composableBuilder(
    column: $table.updatedBy,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get planId => $composableBuilder(
    column: $table.planId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get memberId => $composableBuilder(
    column: $table.memberId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get medicineId => $composableBuilder(
    column: $table.medicineId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get slotId => $composableBuilder(
    column: $table.slotId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<Day, Day, String> get day =>
      $composableBuilder(
        column: $table.day,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<DoseStatus, DoseStatus, String> get status =>
      $composableBuilder(
        column: $table.status,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<Amount, Amount, String> get amount =>
      $composableBuilder(
        column: $table.amount,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<DoseUnit, DoseUnit, String> get unit =>
      $composableBuilder(
        column: $table.unit,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<DateTime, DateTime, int> get moment =>
      $composableBuilder(
        column: $table.moment,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<String> get givenBy => $composableBuilder(
    column: $table.givenBy,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnFilters(column),
  );
}

class $$DoseLogsTableOrderingComposer
    extends Composer<_$AppDatabase, $DoseLogsTable> {
  $$DoseLogsTableOrderingComposer({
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

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get updatedBy => $composableBuilder(
    column: $table.updatedBy,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get planId => $composableBuilder(
    column: $table.planId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get memberId => $composableBuilder(
    column: $table.memberId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get medicineId => $composableBuilder(
    column: $table.medicineId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get slotId => $composableBuilder(
    column: $table.slotId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get day => $composableBuilder(
    column: $table.day,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get unit => $composableBuilder(
    column: $table.unit,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get moment => $composableBuilder(
    column: $table.moment,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get givenBy => $composableBuilder(
    column: $table.givenBy,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$DoseLogsTableAnnotationComposer
    extends Composer<_$AppDatabase, $DoseLogsTable> {
  $$DoseLogsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<String> get updatedBy =>
      $composableBuilder(column: $table.updatedBy, builder: (column) => column);

  GeneratedColumn<bool> get deleted =>
      $composableBuilder(column: $table.deleted, builder: (column) => column);

  GeneratedColumn<String> get planId =>
      $composableBuilder(column: $table.planId, builder: (column) => column);

  GeneratedColumn<String> get memberId =>
      $composableBuilder(column: $table.memberId, builder: (column) => column);

  GeneratedColumn<String> get medicineId => $composableBuilder(
    column: $table.medicineId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get slotId =>
      $composableBuilder(column: $table.slotId, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Day, String> get day =>
      $composableBuilder(column: $table.day, builder: (column) => column);

  GeneratedColumnWithTypeConverter<DoseStatus, String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Amount, String> get amount =>
      $composableBuilder(column: $table.amount, builder: (column) => column);

  GeneratedColumnWithTypeConverter<DoseUnit, String> get unit =>
      $composableBuilder(column: $table.unit, builder: (column) => column);

  GeneratedColumnWithTypeConverter<DateTime, int> get moment =>
      $composableBuilder(column: $table.moment, builder: (column) => column);

  GeneratedColumn<String> get givenBy =>
      $composableBuilder(column: $table.givenBy, builder: (column) => column);

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);
}

class $$DoseLogsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $DoseLogsTable,
          DoseLog,
          $$DoseLogsTableFilterComposer,
          $$DoseLogsTableOrderingComposer,
          $$DoseLogsTableAnnotationComposer,
          $$DoseLogsTableCreateCompanionBuilder,
          $$DoseLogsTableUpdateCompanionBuilder,
          (DoseLog, BaseReferences<_$AppDatabase, $DoseLogsTable, DoseLog>),
          DoseLog,
          PrefetchHooks Function()
        > {
  $$DoseLogsTableTableManager(_$AppDatabase db, $DoseLogsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DoseLogsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DoseLogsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DoseLogsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<String> updatedBy = const Value.absent(),
                Value<bool> deleted = const Value.absent(),
                Value<String> planId = const Value.absent(),
                Value<String> memberId = const Value.absent(),
                Value<String> medicineId = const Value.absent(),
                Value<String?> slotId = const Value.absent(),
                Value<Day> day = const Value.absent(),
                Value<DoseStatus> status = const Value.absent(),
                Value<Amount> amount = const Value.absent(),
                Value<DoseUnit> unit = const Value.absent(),
                Value<DateTime> moment = const Value.absent(),
                Value<String> givenBy = const Value.absent(),
                Value<String> note = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DoseLogsCompanion(
                id: id,
                updatedAt: updatedAt,
                updatedBy: updatedBy,
                deleted: deleted,
                planId: planId,
                memberId: memberId,
                medicineId: medicineId,
                slotId: slotId,
                day: day,
                status: status,
                amount: amount,
                unit: unit,
                moment: moment,
                givenBy: givenBy,
                note: note,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required int updatedAt,
                required String updatedBy,
                Value<bool> deleted = const Value.absent(),
                required String planId,
                required String memberId,
                required String medicineId,
                Value<String?> slotId = const Value.absent(),
                required Day day,
                required DoseStatus status,
                required Amount amount,
                required DoseUnit unit,
                required DateTime moment,
                Value<String> givenBy = const Value.absent(),
                Value<String> note = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DoseLogsCompanion.insert(
                id: id,
                updatedAt: updatedAt,
                updatedBy: updatedBy,
                deleted: deleted,
                planId: planId,
                memberId: memberId,
                medicineId: medicineId,
                slotId: slotId,
                day: day,
                status: status,
                amount: amount,
                unit: unit,
                moment: moment,
                givenBy: givenBy,
                note: note,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$DoseLogsTable, DoseLog>(table),
                  BaseReferences<_$AppDatabase, $DoseLogsTable, DoseLog>(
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

typedef $$DoseLogsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $DoseLogsTable,
      DoseLog,
      $$DoseLogsTableFilterComposer,
      $$DoseLogsTableOrderingComposer,
      $$DoseLogsTableAnnotationComposer,
      $$DoseLogsTableCreateCompanionBuilder,
      $$DoseLogsTableUpdateCompanionBuilder,
      (DoseLog, BaseReferences<_$AppDatabase, $DoseLogsTable, DoseLog>),
      DoseLog,
      PrefetchHooks Function()
    >;
typedef $$MeasurementsTableCreateCompanionBuilder =
    MeasurementsCompanion Function({
      required String id,
      required int updatedAt,
      required String updatedBy,
      Value<bool> deleted,
      required String memberId,
      required MeasurementType type,
      required double value,
      required DateTime moment,
      Value<int> rowid,
    });
typedef $$MeasurementsTableUpdateCompanionBuilder =
    MeasurementsCompanion Function({
      Value<String> id,
      Value<int> updatedAt,
      Value<String> updatedBy,
      Value<bool> deleted,
      Value<String> memberId,
      Value<MeasurementType> type,
      Value<double> value,
      Value<DateTime> moment,
      Value<int> rowid,
    });

class $$MeasurementsTableFilterComposer
    extends Composer<_$AppDatabase, $MeasurementsTable> {
  $$MeasurementsTableFilterComposer({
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

  ColumnFilters<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get updatedBy => $composableBuilder(
    column: $table.updatedBy,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get memberId => $composableBuilder(
    column: $table.memberId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<MeasurementType, MeasurementType, String>
  get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<double> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<DateTime, DateTime, int> get moment =>
      $composableBuilder(
        column: $table.moment,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );
}

class $$MeasurementsTableOrderingComposer
    extends Composer<_$AppDatabase, $MeasurementsTable> {
  $$MeasurementsTableOrderingComposer({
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

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get updatedBy => $composableBuilder(
    column: $table.updatedBy,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get memberId => $composableBuilder(
    column: $table.memberId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get moment => $composableBuilder(
    column: $table.moment,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$MeasurementsTableAnnotationComposer
    extends Composer<_$AppDatabase, $MeasurementsTable> {
  $$MeasurementsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<String> get updatedBy =>
      $composableBuilder(column: $table.updatedBy, builder: (column) => column);

  GeneratedColumn<bool> get deleted =>
      $composableBuilder(column: $table.deleted, builder: (column) => column);

  GeneratedColumn<String> get memberId =>
      $composableBuilder(column: $table.memberId, builder: (column) => column);

  GeneratedColumnWithTypeConverter<MeasurementType, String> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumn<double> get value =>
      $composableBuilder(column: $table.value, builder: (column) => column);

  GeneratedColumnWithTypeConverter<DateTime, int> get moment =>
      $composableBuilder(column: $table.moment, builder: (column) => column);
}

class $$MeasurementsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $MeasurementsTable,
          Measurement,
          $$MeasurementsTableFilterComposer,
          $$MeasurementsTableOrderingComposer,
          $$MeasurementsTableAnnotationComposer,
          $$MeasurementsTableCreateCompanionBuilder,
          $$MeasurementsTableUpdateCompanionBuilder,
          (
            Measurement,
            BaseReferences<_$AppDatabase, $MeasurementsTable, Measurement>,
          ),
          Measurement,
          PrefetchHooks Function()
        > {
  $$MeasurementsTableTableManager(_$AppDatabase db, $MeasurementsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MeasurementsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MeasurementsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$MeasurementsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<String> updatedBy = const Value.absent(),
                Value<bool> deleted = const Value.absent(),
                Value<String> memberId = const Value.absent(),
                Value<MeasurementType> type = const Value.absent(),
                Value<double> value = const Value.absent(),
                Value<DateTime> moment = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MeasurementsCompanion(
                id: id,
                updatedAt: updatedAt,
                updatedBy: updatedBy,
                deleted: deleted,
                memberId: memberId,
                type: type,
                value: value,
                moment: moment,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required int updatedAt,
                required String updatedBy,
                Value<bool> deleted = const Value.absent(),
                required String memberId,
                required MeasurementType type,
                required double value,
                required DateTime moment,
                Value<int> rowid = const Value.absent(),
              }) => MeasurementsCompanion.insert(
                id: id,
                updatedAt: updatedAt,
                updatedBy: updatedBy,
                deleted: deleted,
                memberId: memberId,
                type: type,
                value: value,
                moment: moment,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$MeasurementsTable, Measurement>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $MeasurementsTable,
                    Measurement
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$MeasurementsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $MeasurementsTable,
      Measurement,
      $$MeasurementsTableFilterComposer,
      $$MeasurementsTableOrderingComposer,
      $$MeasurementsTableAnnotationComposer,
      $$MeasurementsTableCreateCompanionBuilder,
      $$MeasurementsTableUpdateCompanionBuilder,
      (
        Measurement,
        BaseReferences<_$AppDatabase, $MeasurementsTable, Measurement>,
      ),
      Measurement,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$MembersTableTableManager get members =>
      $$MembersTableTableManager(_db, _db.members);
  $$MedicinesTableTableManager get medicines =>
      $$MedicinesTableTableManager(_db, _db.medicines);
  $$PackagesTableTableManager get packages =>
      $$PackagesTableTableManager(_db, _db.packages);
  $$PlansTableTableManager get plans =>
      $$PlansTableTableManager(_db, _db.plans);
  $$DoseLogsTableTableManager get doseLogs =>
      $$DoseLogsTableTableManager(_db, _db.doseLogs);
  $$MeasurementsTableTableManager get measurements =>
      $$MeasurementsTableTableManager(_db, _db.measurements);
}
