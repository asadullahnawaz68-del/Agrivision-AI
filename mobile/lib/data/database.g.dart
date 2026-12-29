// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'database.dart';

// ignore_for_file: type=lint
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
  @override
  List<GeneratedColumn> get $columns => [key, value];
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
  const Setting({required this.key, required this.value});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['key'] = Variable<String>(key);
    map['value'] = Variable<String>(value);
    return map;
  }

  SettingsCompanion toCompanion(bool nullToAbsent) {
    return SettingsCompanion(key: Value(key), value: Value(value));
  }

  factory Setting.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Setting(
      key: serializer.fromJson<String>(json['key']),
      value: serializer.fromJson<String>(json['value']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'key': serializer.toJson<String>(key),
      'value': serializer.toJson<String>(value),
    };
  }

  Setting copyWith({String? key, String? value}) =>
      Setting(key: key ?? this.key, value: value ?? this.value);
  Setting copyWithCompanion(SettingsCompanion data) {
    return Setting(
      key: data.key.present ? data.key.value : this.key,
      value: data.value.present ? data.value.value : this.value,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Setting(')
          ..write('key: $key, ')
          ..write('value: $value')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(key, value);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Setting && other.key == this.key && other.value == this.value);
}

class SettingsCompanion extends UpdateCompanion<Setting> {
  final Value<String> key;
  final Value<String> value;
  final Value<int> rowid;
  const SettingsCompanion({
    this.key = const Value.absent(),
    this.value = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SettingsCompanion.insert({
    required String key,
    required String value,
    this.rowid = const Value.absent(),
  }) : key = Value(key),
       value = Value(value);
  static Insertable<Setting> custom({
    Expression<String>? key,
    Expression<String>? value,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (key != null) 'key': key,
      if (value != null) 'value': value,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SettingsCompanion copyWith({
    Value<String>? key,
    Value<String>? value,
    Value<int>? rowid,
  }) {
    return SettingsCompanion(
      key: key ?? this.key,
      value: value ?? this.value,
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
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ConsentsTable extends Consents with TableInfo<$ConsentsTable, Consent> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ConsentsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _termsVersionMeta = const VerificationMeta(
    'termsVersion',
  );
  @override
  late final GeneratedColumn<String> termsVersion = GeneratedColumn<String>(
    'terms_version',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _acceptedAtMeta = const VerificationMeta(
    'acceptedAt',
  );
  @override
  late final GeneratedColumn<DateTime> acceptedAt = GeneratedColumn<DateTime>(
    'accepted_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sharePhotosMeta = const VerificationMeta(
    'sharePhotos',
  );
  @override
  late final GeneratedColumn<bool> sharePhotos = GeneratedColumn<bool>(
    'share_photos',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("share_photos" IN (0, 1))',
    ),
  );
  static const VerificationMeta _syncedMeta = const VerificationMeta('synced');
  @override
  late final GeneratedColumn<bool> synced = GeneratedColumn<bool>(
    'synced',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("synced" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    termsVersion,
    acceptedAt,
    sharePhotos,
    synced,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'consents';
  @override
  VerificationContext validateIntegrity(
    Insertable<Consent> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('terms_version')) {
      context.handle(
        _termsVersionMeta,
        termsVersion.isAcceptableOrUnknown(
          data['terms_version']!,
          _termsVersionMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_termsVersionMeta);
    }
    if (data.containsKey('accepted_at')) {
      context.handle(
        _acceptedAtMeta,
        acceptedAt.isAcceptableOrUnknown(data['accepted_at']!, _acceptedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_acceptedAtMeta);
    }
    if (data.containsKey('share_photos')) {
      context.handle(
        _sharePhotosMeta,
        sharePhotos.isAcceptableOrUnknown(
          data['share_photos']!,
          _sharePhotosMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_sharePhotosMeta);
    }
    if (data.containsKey('synced')) {
      context.handle(
        _syncedMeta,
        synced.isAcceptableOrUnknown(data['synced']!, _syncedMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {termsVersion};
  @override
  Consent map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Consent(
      termsVersion: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}terms_version'],
      )!,
      acceptedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}accepted_at'],
      )!,
      sharePhotos: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}share_photos'],
      )!,
      synced: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}synced'],
      )!,
    );
  }

  @override
  $ConsentsTable createAlias(String alias) {
    return $ConsentsTable(attachedDatabase, alias);
  }
}

class Consent extends DataClass implements Insertable<Consent> {
  final String termsVersion;
  final DateTime acceptedAt;
  final bool sharePhotos;

  /// True after the server has stored it. Guests are never sent to the server.
  final bool synced;
  const Consent({
    required this.termsVersion,
    required this.acceptedAt,
    required this.sharePhotos,
    required this.synced,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['terms_version'] = Variable<String>(termsVersion);
    map['accepted_at'] = Variable<DateTime>(acceptedAt);
    map['share_photos'] = Variable<bool>(sharePhotos);
    map['synced'] = Variable<bool>(synced);
    return map;
  }

  ConsentsCompanion toCompanion(bool nullToAbsent) {
    return ConsentsCompanion(
      termsVersion: Value(termsVersion),
      acceptedAt: Value(acceptedAt),
      sharePhotos: Value(sharePhotos),
      synced: Value(synced),
    );
  }

  factory Consent.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Consent(
      termsVersion: serializer.fromJson<String>(json['termsVersion']),
      acceptedAt: serializer.fromJson<DateTime>(json['acceptedAt']),
      sharePhotos: serializer.fromJson<bool>(json['sharePhotos']),
      synced: serializer.fromJson<bool>(json['synced']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'termsVersion': serializer.toJson<String>(termsVersion),
      'acceptedAt': serializer.toJson<DateTime>(acceptedAt),
      'sharePhotos': serializer.toJson<bool>(sharePhotos),
      'synced': serializer.toJson<bool>(synced),
    };
  }

  Consent copyWith({
    String? termsVersion,
    DateTime? acceptedAt,
    bool? sharePhotos,
    bool? synced,
  }) => Consent(
    termsVersion: termsVersion ?? this.termsVersion,
    acceptedAt: acceptedAt ?? this.acceptedAt,
    sharePhotos: sharePhotos ?? this.sharePhotos,
    synced: synced ?? this.synced,
  );
  Consent copyWithCompanion(ConsentsCompanion data) {
    return Consent(
      termsVersion: data.termsVersion.present
          ? data.termsVersion.value
          : this.termsVersion,
      acceptedAt: data.acceptedAt.present
          ? data.acceptedAt.value
          : this.acceptedAt,
      sharePhotos: data.sharePhotos.present
          ? data.sharePhotos.value
          : this.sharePhotos,
      synced: data.synced.present ? data.synced.value : this.synced,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Consent(')
          ..write('termsVersion: $termsVersion, ')
          ..write('acceptedAt: $acceptedAt, ')
          ..write('sharePhotos: $sharePhotos, ')
          ..write('synced: $synced')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(termsVersion, acceptedAt, sharePhotos, synced);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Consent &&
          other.termsVersion == this.termsVersion &&
          other.acceptedAt == this.acceptedAt &&
          other.sharePhotos == this.sharePhotos &&
          other.synced == this.synced);
}

class ConsentsCompanion extends UpdateCompanion<Consent> {
  final Value<String> termsVersion;
  final Value<DateTime> acceptedAt;
  final Value<bool> sharePhotos;
  final Value<bool> synced;
  final Value<int> rowid;
  const ConsentsCompanion({
    this.termsVersion = const Value.absent(),
    this.acceptedAt = const Value.absent(),
    this.sharePhotos = const Value.absent(),
    this.synced = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ConsentsCompanion.insert({
    required String termsVersion,
    required DateTime acceptedAt,
    required bool sharePhotos,
    this.synced = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : termsVersion = Value(termsVersion),
       acceptedAt = Value(acceptedAt),
       sharePhotos = Value(sharePhotos);
  static Insertable<Consent> custom({
    Expression<String>? termsVersion,
    Expression<DateTime>? acceptedAt,
    Expression<bool>? sharePhotos,
    Expression<bool>? synced,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (termsVersion != null) 'terms_version': termsVersion,
      if (acceptedAt != null) 'accepted_at': acceptedAt,
      if (sharePhotos != null) 'share_photos': sharePhotos,
      if (synced != null) 'synced': synced,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ConsentsCompanion copyWith({
    Value<String>? termsVersion,
    Value<DateTime>? acceptedAt,
    Value<bool>? sharePhotos,
    Value<bool>? synced,
    Value<int>? rowid,
  }) {
    return ConsentsCompanion(
      termsVersion: termsVersion ?? this.termsVersion,
      acceptedAt: acceptedAt ?? this.acceptedAt,
      sharePhotos: sharePhotos ?? this.sharePhotos,
      synced: synced ?? this.synced,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (termsVersion.present) {
      map['terms_version'] = Variable<String>(termsVersion.value);
    }
    if (acceptedAt.present) {
      map['accepted_at'] = Variable<DateTime>(acceptedAt.value);
    }
    if (sharePhotos.present) {
      map['share_photos'] = Variable<bool>(sharePhotos.value);
    }
    if (synced.present) {
      map['synced'] = Variable<bool>(synced.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ConsentsCompanion(')
          ..write('termsVersion: $termsVersion, ')
          ..write('acceptedAt: $acceptedAt, ')
          ..write('sharePhotos: $sharePhotos, ')
          ..write('synced: $synced, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ScansTable extends Scans with TableInfo<$ScansTable, Scan> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ScansTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _ownerIdMeta = const VerificationMeta(
    'ownerId',
  );
  @override
  late final GeneratedColumn<String> ownerId = GeneratedColumn<String>(
    'owner_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _photoPathMeta = const VerificationMeta(
    'photoPath',
  );
  @override
  late final GeneratedColumn<String> photoPath = GeneratedColumn<String>(
    'photo_path',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _cropIdMeta = const VerificationMeta('cropId');
  @override
  late final GeneratedColumn<String> cropId = GeneratedColumn<String>(
    'crop_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _confidenceMeta = const VerificationMeta(
    'confidence',
  );
  @override
  late final GeneratedColumn<double> confidence = GeneratedColumn<double>(
    'confidence',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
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
    requiredDuringInsert: true,
  );
  static const VerificationMeta _diseaseIdMeta = const VerificationMeta(
    'diseaseId',
  );
  @override
  late final GeneratedColumn<String> diseaseId = GeneratedColumn<String>(
    'disease_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _outcomeMeta = const VerificationMeta(
    'outcome',
  );
  @override
  late final GeneratedColumn<String> outcome = GeneratedColumn<String>(
    'outcome',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _topThreeMeta = const VerificationMeta(
    'topThree',
  );
  @override
  late final GeneratedColumn<String> topThree = GeneratedColumn<String>(
    'top_three',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _serverResultMeta = const VerificationMeta(
    'serverResult',
  );
  @override
  late final GeneratedColumn<String> serverResult = GeneratedColumn<String>(
    'server_result',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _severityPercentMeta = const VerificationMeta(
    'severityPercent',
  );
  @override
  late final GeneratedColumn<double> severityPercent = GeneratedColumn<double>(
    'severity_percent',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _selectedCropMeta = const VerificationMeta(
    'selectedCrop',
  );
  @override
  late final GeneratedColumn<String> selectedCrop = GeneratedColumn<String>(
    'selected_crop',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _modelVersionMeta = const VerificationMeta(
    'modelVersion',
  );
  @override
  late final GeneratedColumn<String> modelVersion = GeneratedColumn<String>(
    'model_version',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    ownerId,
    photoPath,
    cropId,
    confidence,
    createdAt,
    diseaseId,
    outcome,
    topThree,
    serverResult,
    severityPercent,
    selectedCrop,
    modelVersion,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'scans';
  @override
  VerificationContext validateIntegrity(
    Insertable<Scan> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('owner_id')) {
      context.handle(
        _ownerIdMeta,
        ownerId.isAcceptableOrUnknown(data['owner_id']!, _ownerIdMeta),
      );
    } else if (isInserting) {
      context.missing(_ownerIdMeta);
    }
    if (data.containsKey('photo_path')) {
      context.handle(
        _photoPathMeta,
        photoPath.isAcceptableOrUnknown(data['photo_path']!, _photoPathMeta),
      );
    } else if (isInserting) {
      context.missing(_photoPathMeta);
    }
    if (data.containsKey('crop_id')) {
      context.handle(
        _cropIdMeta,
        cropId.isAcceptableOrUnknown(data['crop_id']!, _cropIdMeta),
      );
    } else if (isInserting) {
      context.missing(_cropIdMeta);
    }
    if (data.containsKey('confidence')) {
      context.handle(
        _confidenceMeta,
        confidence.isAcceptableOrUnknown(data['confidence']!, _confidenceMeta),
      );
    } else if (isInserting) {
      context.missing(_confidenceMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('disease_id')) {
      context.handle(
        _diseaseIdMeta,
        diseaseId.isAcceptableOrUnknown(data['disease_id']!, _diseaseIdMeta),
      );
    }
    if (data.containsKey('outcome')) {
      context.handle(
        _outcomeMeta,
        outcome.isAcceptableOrUnknown(data['outcome']!, _outcomeMeta),
      );
    }
    if (data.containsKey('top_three')) {
      context.handle(
        _topThreeMeta,
        topThree.isAcceptableOrUnknown(data['top_three']!, _topThreeMeta),
      );
    }
    if (data.containsKey('server_result')) {
      context.handle(
        _serverResultMeta,
        serverResult.isAcceptableOrUnknown(
          data['server_result']!,
          _serverResultMeta,
        ),
      );
    }
    if (data.containsKey('severity_percent')) {
      context.handle(
        _severityPercentMeta,
        severityPercent.isAcceptableOrUnknown(
          data['severity_percent']!,
          _severityPercentMeta,
        ),
      );
    }
    if (data.containsKey('selected_crop')) {
      context.handle(
        _selectedCropMeta,
        selectedCrop.isAcceptableOrUnknown(
          data['selected_crop']!,
          _selectedCropMeta,
        ),
      );
    }
    if (data.containsKey('model_version')) {
      context.handle(
        _modelVersionMeta,
        modelVersion.isAcceptableOrUnknown(
          data['model_version']!,
          _modelVersionMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Scan map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Scan(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      ownerId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}owner_id'],
      )!,
      photoPath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}photo_path'],
      )!,
      cropId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}crop_id'],
      )!,
      confidence: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}confidence'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      diseaseId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}disease_id'],
      ),
      outcome: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}outcome'],
      ),
      topThree: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}top_three'],
      ),
      serverResult: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}server_result'],
      ),
      severityPercent: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}severity_percent'],
      ),
      selectedCrop: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}selected_crop'],
      ),
      modelVersion: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}model_version'],
      ),
    );
  }

  @override
  $ScansTable createAlias(String alias) {
    return $ScansTable(attachedDatabase, alias);
  }
}

class Scan extends DataClass implements Insertable<Scan> {
  final String id;
  final String ownerId;
  final String photoPath;
  final String cropId;
  final double confidence;
  final DateTime createdAt;

  /// Null together with an [outcome] means a healthy leaf.
  final String? diseaseId;

  /// The name of a `ResultOutcome`.
  final String? outcome;

  /// JSON: the three best classes of the phone, and the answer of the server.
  final String? topThree;
  final String? serverResult;
  final double? severityPercent;
  final String? selectedCrop;
  final String? modelVersion;
  const Scan({
    required this.id,
    required this.ownerId,
    required this.photoPath,
    required this.cropId,
    required this.confidence,
    required this.createdAt,
    this.diseaseId,
    this.outcome,
    this.topThree,
    this.serverResult,
    this.severityPercent,
    this.selectedCrop,
    this.modelVersion,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['owner_id'] = Variable<String>(ownerId);
    map['photo_path'] = Variable<String>(photoPath);
    map['crop_id'] = Variable<String>(cropId);
    map['confidence'] = Variable<double>(confidence);
    map['created_at'] = Variable<DateTime>(createdAt);
    if (!nullToAbsent || diseaseId != null) {
      map['disease_id'] = Variable<String>(diseaseId);
    }
    if (!nullToAbsent || outcome != null) {
      map['outcome'] = Variable<String>(outcome);
    }
    if (!nullToAbsent || topThree != null) {
      map['top_three'] = Variable<String>(topThree);
    }
    if (!nullToAbsent || serverResult != null) {
      map['server_result'] = Variable<String>(serverResult);
    }
    if (!nullToAbsent || severityPercent != null) {
      map['severity_percent'] = Variable<double>(severityPercent);
    }
    if (!nullToAbsent || selectedCrop != null) {
      map['selected_crop'] = Variable<String>(selectedCrop);
    }
    if (!nullToAbsent || modelVersion != null) {
      map['model_version'] = Variable<String>(modelVersion);
    }
    return map;
  }

  ScansCompanion toCompanion(bool nullToAbsent) {
    return ScansCompanion(
      id: Value(id),
      ownerId: Value(ownerId),
      photoPath: Value(photoPath),
      cropId: Value(cropId),
      confidence: Value(confidence),
      createdAt: Value(createdAt),
      diseaseId: diseaseId == null && nullToAbsent
          ? const Value.absent()
          : Value(diseaseId),
      outcome: outcome == null && nullToAbsent
          ? const Value.absent()
          : Value(outcome),
      topThree: topThree == null && nullToAbsent
          ? const Value.absent()
          : Value(topThree),
      serverResult: serverResult == null && nullToAbsent
          ? const Value.absent()
          : Value(serverResult),
      severityPercent: severityPercent == null && nullToAbsent
          ? const Value.absent()
          : Value(severityPercent),
      selectedCrop: selectedCrop == null && nullToAbsent
          ? const Value.absent()
          : Value(selectedCrop),
      modelVersion: modelVersion == null && nullToAbsent
          ? const Value.absent()
          : Value(modelVersion),
    );
  }

  factory Scan.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Scan(
      id: serializer.fromJson<String>(json['id']),
      ownerId: serializer.fromJson<String>(json['ownerId']),
      photoPath: serializer.fromJson<String>(json['photoPath']),
      cropId: serializer.fromJson<String>(json['cropId']),
      confidence: serializer.fromJson<double>(json['confidence']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      diseaseId: serializer.fromJson<String?>(json['diseaseId']),
      outcome: serializer.fromJson<String?>(json['outcome']),
      topThree: serializer.fromJson<String?>(json['topThree']),
      serverResult: serializer.fromJson<String?>(json['serverResult']),
      severityPercent: serializer.fromJson<double?>(json['severityPercent']),
      selectedCrop: serializer.fromJson<String?>(json['selectedCrop']),
      modelVersion: serializer.fromJson<String?>(json['modelVersion']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'ownerId': serializer.toJson<String>(ownerId),
      'photoPath': serializer.toJson<String>(photoPath),
      'cropId': serializer.toJson<String>(cropId),
      'confidence': serializer.toJson<double>(confidence),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'diseaseId': serializer.toJson<String?>(diseaseId),
      'outcome': serializer.toJson<String?>(outcome),
      'topThree': serializer.toJson<String?>(topThree),
      'serverResult': serializer.toJson<String?>(serverResult),
      'severityPercent': serializer.toJson<double?>(severityPercent),
      'selectedCrop': serializer.toJson<String?>(selectedCrop),
      'modelVersion': serializer.toJson<String?>(modelVersion),
    };
  }

  Scan copyWith({
    String? id,
    String? ownerId,
    String? photoPath,
    String? cropId,
    double? confidence,
    DateTime? createdAt,
    Value<String?> diseaseId = const Value.absent(),
    Value<String?> outcome = const Value.absent(),
    Value<String?> topThree = const Value.absent(),
    Value<String?> serverResult = const Value.absent(),
    Value<double?> severityPercent = const Value.absent(),
    Value<String?> selectedCrop = const Value.absent(),
    Value<String?> modelVersion = const Value.absent(),
  }) => Scan(
    id: id ?? this.id,
    ownerId: ownerId ?? this.ownerId,
    photoPath: photoPath ?? this.photoPath,
    cropId: cropId ?? this.cropId,
    confidence: confidence ?? this.confidence,
    createdAt: createdAt ?? this.createdAt,
    diseaseId: diseaseId.present ? diseaseId.value : this.diseaseId,
    outcome: outcome.present ? outcome.value : this.outcome,
    topThree: topThree.present ? topThree.value : this.topThree,
    serverResult: serverResult.present ? serverResult.value : this.serverResult,
    severityPercent: severityPercent.present
        ? severityPercent.value
        : this.severityPercent,
    selectedCrop: selectedCrop.present ? selectedCrop.value : this.selectedCrop,
    modelVersion: modelVersion.present ? modelVersion.value : this.modelVersion,
  );
  Scan copyWithCompanion(ScansCompanion data) {
    return Scan(
      id: data.id.present ? data.id.value : this.id,
      ownerId: data.ownerId.present ? data.ownerId.value : this.ownerId,
      photoPath: data.photoPath.present ? data.photoPath.value : this.photoPath,
      cropId: data.cropId.present ? data.cropId.value : this.cropId,
      confidence: data.confidence.present
          ? data.confidence.value
          : this.confidence,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      diseaseId: data.diseaseId.present ? data.diseaseId.value : this.diseaseId,
      outcome: data.outcome.present ? data.outcome.value : this.outcome,
      topThree: data.topThree.present ? data.topThree.value : this.topThree,
      serverResult: data.serverResult.present
          ? data.serverResult.value
          : this.serverResult,
      severityPercent: data.severityPercent.present
          ? data.severityPercent.value
          : this.severityPercent,
      selectedCrop: data.selectedCrop.present
          ? data.selectedCrop.value
          : this.selectedCrop,
      modelVersion: data.modelVersion.present
          ? data.modelVersion.value
          : this.modelVersion,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Scan(')
          ..write('id: $id, ')
          ..write('ownerId: $ownerId, ')
          ..write('photoPath: $photoPath, ')
          ..write('cropId: $cropId, ')
          ..write('confidence: $confidence, ')
          ..write('createdAt: $createdAt, ')
          ..write('diseaseId: $diseaseId, ')
          ..write('outcome: $outcome, ')
          ..write('topThree: $topThree, ')
          ..write('serverResult: $serverResult, ')
          ..write('severityPercent: $severityPercent, ')
          ..write('selectedCrop: $selectedCrop, ')
          ..write('modelVersion: $modelVersion')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    ownerId,
    photoPath,
    cropId,
    confidence,
    createdAt,
    diseaseId,
    outcome,
    topThree,
    serverResult,
    severityPercent,
    selectedCrop,
    modelVersion,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Scan &&
          other.id == this.id &&
          other.ownerId == this.ownerId &&
          other.photoPath == this.photoPath &&
          other.cropId == this.cropId &&
          other.confidence == this.confidence &&
          other.createdAt == this.createdAt &&
          other.diseaseId == this.diseaseId &&
          other.outcome == this.outcome &&
          other.topThree == this.topThree &&
          other.serverResult == this.serverResult &&
          other.severityPercent == this.severityPercent &&
          other.selectedCrop == this.selectedCrop &&
          other.modelVersion == this.modelVersion);
}

class ScansCompanion extends UpdateCompanion<Scan> {
  final Value<String> id;
  final Value<String> ownerId;
  final Value<String> photoPath;
  final Value<String> cropId;
  final Value<double> confidence;
  final Value<DateTime> createdAt;
  final Value<String?> diseaseId;
  final Value<String?> outcome;
  final Value<String?> topThree;
  final Value<String?> serverResult;
  final Value<double?> severityPercent;
  final Value<String?> selectedCrop;
  final Value<String?> modelVersion;
  final Value<int> rowid;
  const ScansCompanion({
    this.id = const Value.absent(),
    this.ownerId = const Value.absent(),
    this.photoPath = const Value.absent(),
    this.cropId = const Value.absent(),
    this.confidence = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.diseaseId = const Value.absent(),
    this.outcome = const Value.absent(),
    this.topThree = const Value.absent(),
    this.serverResult = const Value.absent(),
    this.severityPercent = const Value.absent(),
    this.selectedCrop = const Value.absent(),
    this.modelVersion = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ScansCompanion.insert({
    required String id,
    required String ownerId,
    required String photoPath,
    required String cropId,
    required double confidence,
    required DateTime createdAt,
    this.diseaseId = const Value.absent(),
    this.outcome = const Value.absent(),
    this.topThree = const Value.absent(),
    this.serverResult = const Value.absent(),
    this.severityPercent = const Value.absent(),
    this.selectedCrop = const Value.absent(),
    this.modelVersion = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       ownerId = Value(ownerId),
       photoPath = Value(photoPath),
       cropId = Value(cropId),
       confidence = Value(confidence),
       createdAt = Value(createdAt);
  static Insertable<Scan> custom({
    Expression<String>? id,
    Expression<String>? ownerId,
    Expression<String>? photoPath,
    Expression<String>? cropId,
    Expression<double>? confidence,
    Expression<DateTime>? createdAt,
    Expression<String>? diseaseId,
    Expression<String>? outcome,
    Expression<String>? topThree,
    Expression<String>? serverResult,
    Expression<double>? severityPercent,
    Expression<String>? selectedCrop,
    Expression<String>? modelVersion,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (ownerId != null) 'owner_id': ownerId,
      if (photoPath != null) 'photo_path': photoPath,
      if (cropId != null) 'crop_id': cropId,
      if (confidence != null) 'confidence': confidence,
      if (createdAt != null) 'created_at': createdAt,
      if (diseaseId != null) 'disease_id': diseaseId,
      if (outcome != null) 'outcome': outcome,
      if (topThree != null) 'top_three': topThree,
      if (serverResult != null) 'server_result': serverResult,
      if (severityPercent != null) 'severity_percent': severityPercent,
      if (selectedCrop != null) 'selected_crop': selectedCrop,
      if (modelVersion != null) 'model_version': modelVersion,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ScansCompanion copyWith({
    Value<String>? id,
    Value<String>? ownerId,
    Value<String>? photoPath,
    Value<String>? cropId,
    Value<double>? confidence,
    Value<DateTime>? createdAt,
    Value<String?>? diseaseId,
    Value<String?>? outcome,
    Value<String?>? topThree,
    Value<String?>? serverResult,
    Value<double?>? severityPercent,
    Value<String?>? selectedCrop,
    Value<String?>? modelVersion,
    Value<int>? rowid,
  }) {
    return ScansCompanion(
      id: id ?? this.id,
      ownerId: ownerId ?? this.ownerId,
      photoPath: photoPath ?? this.photoPath,
      cropId: cropId ?? this.cropId,
      confidence: confidence ?? this.confidence,
      createdAt: createdAt ?? this.createdAt,
      diseaseId: diseaseId ?? this.diseaseId,
      outcome: outcome ?? this.outcome,
      topThree: topThree ?? this.topThree,
      serverResult: serverResult ?? this.serverResult,
      severityPercent: severityPercent ?? this.severityPercent,
      selectedCrop: selectedCrop ?? this.selectedCrop,
      modelVersion: modelVersion ?? this.modelVersion,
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
    if (photoPath.present) {
      map['photo_path'] = Variable<String>(photoPath.value);
    }
    if (cropId.present) {
      map['crop_id'] = Variable<String>(cropId.value);
    }
    if (confidence.present) {
      map['confidence'] = Variable<double>(confidence.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (diseaseId.present) {
      map['disease_id'] = Variable<String>(diseaseId.value);
    }
    if (outcome.present) {
      map['outcome'] = Variable<String>(outcome.value);
    }
    if (topThree.present) {
      map['top_three'] = Variable<String>(topThree.value);
    }
    if (serverResult.present) {
      map['server_result'] = Variable<String>(serverResult.value);
    }
    if (severityPercent.present) {
      map['severity_percent'] = Variable<double>(severityPercent.value);
    }
    if (selectedCrop.present) {
      map['selected_crop'] = Variable<String>(selectedCrop.value);
    }
    if (modelVersion.present) {
      map['model_version'] = Variable<String>(modelVersion.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ScansCompanion(')
          ..write('id: $id, ')
          ..write('ownerId: $ownerId, ')
          ..write('photoPath: $photoPath, ')
          ..write('cropId: $cropId, ')
          ..write('confidence: $confidence, ')
          ..write('createdAt: $createdAt, ')
          ..write('diseaseId: $diseaseId, ')
          ..write('outcome: $outcome, ')
          ..write('topThree: $topThree, ')
          ..write('serverResult: $serverResult, ')
          ..write('severityPercent: $severityPercent, ')
          ..write('selectedCrop: $selectedCrop, ')
          ..write('modelVersion: $modelVersion, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $SettingsTable settings = $SettingsTable(this);
  late final $ConsentsTable consents = $ConsentsTable(this);
  late final $ScansTable scans = $ScansTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    settings,
    consents,
    scans,
  ];
}

typedef $$SettingsTableCreateCompanionBuilder = SettingsCompanion Function({
  required String key,
  required String value,
  Value<int> rowid,
});
typedef $$SettingsTableUpdateCompanionBuilder = SettingsCompanion Function({
  Value<String> key,
  Value<String> value,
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
          updateCompanionCallback: ({
            Value<String> key = const Value.absent(),
            Value<String> value = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) => SettingsCompanion(key: key, value: value, rowid: rowid),
          createCompanionCallback: ({
            required String key,
            required String value,
            Value<int> rowid = const Value.absent(),
          }) => SettingsCompanion.insert(key: key, value: value, rowid: rowid),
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
typedef $$ConsentsTableCreateCompanionBuilder = ConsentsCompanion Function({
  required String termsVersion,
  required DateTime acceptedAt,
  required bool sharePhotos,
  Value<bool> synced,
  Value<int> rowid,
});
typedef $$ConsentsTableUpdateCompanionBuilder = ConsentsCompanion Function({
  Value<String> termsVersion,
  Value<DateTime> acceptedAt,
  Value<bool> sharePhotos,
  Value<bool> synced,
  Value<int> rowid,
});

class $$ConsentsTableFilterComposer
    extends Composer<_$AppDatabase, $ConsentsTable> {
  $$ConsentsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get termsVersion => $composableBuilder(
    column: $table.termsVersion,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get acceptedAt => $composableBuilder(
    column: $table.acceptedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get sharePhotos => $composableBuilder(
    column: $table.sharePhotos,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get synced => $composableBuilder(
    column: $table.synced,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ConsentsTableOrderingComposer
    extends Composer<_$AppDatabase, $ConsentsTable> {
  $$ConsentsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get termsVersion => $composableBuilder(
    column: $table.termsVersion,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get acceptedAt => $composableBuilder(
    column: $table.acceptedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get sharePhotos => $composableBuilder(
    column: $table.sharePhotos,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get synced => $composableBuilder(
    column: $table.synced,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ConsentsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ConsentsTable> {
  $$ConsentsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get termsVersion => $composableBuilder(
    column: $table.termsVersion,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get acceptedAt => $composableBuilder(
    column: $table.acceptedAt,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get sharePhotos => $composableBuilder(
    column: $table.sharePhotos,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get synced =>
      $composableBuilder(column: $table.synced, builder: (column) => column);
}

class $$ConsentsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ConsentsTable,
          Consent,
          $$ConsentsTableFilterComposer,
          $$ConsentsTableOrderingComposer,
          $$ConsentsTableAnnotationComposer,
          $$ConsentsTableCreateCompanionBuilder,
          $$ConsentsTableUpdateCompanionBuilder,
          (Consent, BaseReferences<_$AppDatabase, $ConsentsTable, Consent>),
          Consent,
          PrefetchHooks Function()
        > {
  $$ConsentsTableTableManager(_$AppDatabase db, $ConsentsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ConsentsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ConsentsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ConsentsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> termsVersion = const Value.absent(),
                Value<DateTime> acceptedAt = const Value.absent(),
                Value<bool> sharePhotos = const Value.absent(),
                Value<bool> synced = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ConsentsCompanion(
                termsVersion: termsVersion,
                acceptedAt: acceptedAt,
                sharePhotos: sharePhotos,
                synced: synced,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String termsVersion,
                required DateTime acceptedAt,
                required bool sharePhotos,
                Value<bool> synced = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ConsentsCompanion.insert(
                termsVersion: termsVersion,
                acceptedAt: acceptedAt,
                sharePhotos: sharePhotos,
                synced: synced,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ConsentsTable, Consent>(table),
                  BaseReferences<_$AppDatabase, $ConsentsTable, Consent>(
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

typedef $$ConsentsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ConsentsTable,
      Consent,
      $$ConsentsTableFilterComposer,
      $$ConsentsTableOrderingComposer,
      $$ConsentsTableAnnotationComposer,
      $$ConsentsTableCreateCompanionBuilder,
      $$ConsentsTableUpdateCompanionBuilder,
      (Consent, BaseReferences<_$AppDatabase, $ConsentsTable, Consent>),
      Consent,
      PrefetchHooks Function()
    >;
typedef $$ScansTableCreateCompanionBuilder = ScansCompanion Function({
  required String id,
  required String ownerId,
  required String photoPath,
  required String cropId,
  required double confidence,
  required DateTime createdAt,
  Value<String?> diseaseId,
  Value<String?> outcome,
  Value<String?> topThree,
  Value<String?> serverResult,
  Value<double?> severityPercent,
  Value<String?> selectedCrop,
  Value<String?> modelVersion,
  Value<int> rowid,
});
typedef $$ScansTableUpdateCompanionBuilder = ScansCompanion Function({
  Value<String> id,
  Value<String> ownerId,
  Value<String> photoPath,
  Value<String> cropId,
  Value<double> confidence,
  Value<DateTime> createdAt,
  Value<String?> diseaseId,
  Value<String?> outcome,
  Value<String?> topThree,
  Value<String?> serverResult,
  Value<double?> severityPercent,
  Value<String?> selectedCrop,
  Value<String?> modelVersion,
  Value<int> rowid,
});

class $$ScansTableFilterComposer extends Composer<_$AppDatabase, $ScansTable> {
  $$ScansTableFilterComposer({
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

  ColumnFilters<String> get photoPath => $composableBuilder(
    column: $table.photoPath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get cropId => $composableBuilder(
    column: $table.cropId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get confidence => $composableBuilder(
    column: $table.confidence,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get diseaseId => $composableBuilder(
    column: $table.diseaseId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get outcome => $composableBuilder(
    column: $table.outcome,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get topThree => $composableBuilder(
    column: $table.topThree,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get serverResult => $composableBuilder(
    column: $table.serverResult,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get severityPercent => $composableBuilder(
    column: $table.severityPercent,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get selectedCrop => $composableBuilder(
    column: $table.selectedCrop,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get modelVersion => $composableBuilder(
    column: $table.modelVersion,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ScansTableOrderingComposer
    extends Composer<_$AppDatabase, $ScansTable> {
  $$ScansTableOrderingComposer({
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

  ColumnOrderings<String> get photoPath => $composableBuilder(
    column: $table.photoPath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get cropId => $composableBuilder(
    column: $table.cropId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get confidence => $composableBuilder(
    column: $table.confidence,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get diseaseId => $composableBuilder(
    column: $table.diseaseId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get outcome => $composableBuilder(
    column: $table.outcome,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get topThree => $composableBuilder(
    column: $table.topThree,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get serverResult => $composableBuilder(
    column: $table.serverResult,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get severityPercent => $composableBuilder(
    column: $table.severityPercent,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get selectedCrop => $composableBuilder(
    column: $table.selectedCrop,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get modelVersion => $composableBuilder(
    column: $table.modelVersion,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ScansTableAnnotationComposer
    extends Composer<_$AppDatabase, $ScansTable> {
  $$ScansTableAnnotationComposer({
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

  GeneratedColumn<String> get photoPath =>
      $composableBuilder(column: $table.photoPath, builder: (column) => column);

  GeneratedColumn<String> get cropId =>
      $composableBuilder(column: $table.cropId, builder: (column) => column);

  GeneratedColumn<double> get confidence => $composableBuilder(
    column: $table.confidence,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<String> get diseaseId =>
      $composableBuilder(column: $table.diseaseId, builder: (column) => column);

  GeneratedColumn<String> get outcome =>
      $composableBuilder(column: $table.outcome, builder: (column) => column);

  GeneratedColumn<String> get topThree =>
      $composableBuilder(column: $table.topThree, builder: (column) => column);

  GeneratedColumn<String> get serverResult => $composableBuilder(
    column: $table.serverResult,
    builder: (column) => column,
  );

  GeneratedColumn<double> get severityPercent => $composableBuilder(
    column: $table.severityPercent,
    builder: (column) => column,
  );

  GeneratedColumn<String> get selectedCrop => $composableBuilder(
    column: $table.selectedCrop,
    builder: (column) => column,
  );

  GeneratedColumn<String> get modelVersion => $composableBuilder(
    column: $table.modelVersion,
    builder: (column) => column,
  );
}

class $$ScansTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ScansTable,
          Scan,
          $$ScansTableFilterComposer,
          $$ScansTableOrderingComposer,
          $$ScansTableAnnotationComposer,
          $$ScansTableCreateCompanionBuilder,
          $$ScansTableUpdateCompanionBuilder,
          (Scan, BaseReferences<_$AppDatabase, $ScansTable, Scan>),
          Scan,
          PrefetchHooks Function()
        > {
  $$ScansTableTableManager(_$AppDatabase db, $ScansTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ScansTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ScansTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ScansTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> ownerId = const Value.absent(),
                Value<String> photoPath = const Value.absent(),
                Value<String> cropId = const Value.absent(),
                Value<double> confidence = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<String?> diseaseId = const Value.absent(),
                Value<String?> outcome = const Value.absent(),
                Value<String?> topThree = const Value.absent(),
                Value<String?> serverResult = const Value.absent(),
                Value<double?> severityPercent = const Value.absent(),
                Value<String?> selectedCrop = const Value.absent(),
                Value<String?> modelVersion = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ScansCompanion(
                id: id,
                ownerId: ownerId,
                photoPath: photoPath,
                cropId: cropId,
                confidence: confidence,
                createdAt: createdAt,
                diseaseId: diseaseId,
                outcome: outcome,
                topThree: topThree,
                serverResult: serverResult,
                severityPercent: severityPercent,
                selectedCrop: selectedCrop,
                modelVersion: modelVersion,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String ownerId,
                required String photoPath,
                required String cropId,
                required double confidence,
                required DateTime createdAt,
                Value<String?> diseaseId = const Value.absent(),
                Value<String?> outcome = const Value.absent(),
                Value<String?> topThree = const Value.absent(),
                Value<String?> serverResult = const Value.absent(),
                Value<double?> severityPercent = const Value.absent(),
                Value<String?> selectedCrop = const Value.absent(),
                Value<String?> modelVersion = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ScansCompanion.insert(
                id: id,
                ownerId: ownerId,
                photoPath: photoPath,
                cropId: cropId,
                confidence: confidence,
                createdAt: createdAt,
                diseaseId: diseaseId,
                outcome: outcome,
                topThree: topThree,
                serverResult: serverResult,
                severityPercent: severityPercent,
                selectedCrop: selectedCrop,
                modelVersion: modelVersion,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ScansTable, Scan>(table),
                  BaseReferences<_$AppDatabase, $ScansTable, Scan>(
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

typedef $$ScansTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ScansTable,
      Scan,
      $$ScansTableFilterComposer,
      $$ScansTableOrderingComposer,
      $$ScansTableAnnotationComposer,
      $$ScansTableCreateCompanionBuilder,
      $$ScansTableUpdateCompanionBuilder,
      (Scan, BaseReferences<_$AppDatabase, $ScansTable, Scan>),
      Scan,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$SettingsTableTableManager get settings =>
      $$SettingsTableTableManager(_db, _db.settings);
  $$ConsentsTableTableManager get consents =>
      $$ConsentsTableTableManager(_db, _db.consents);
  $$ScansTableTableManager get scans =>
      $$ScansTableTableManager(_db, _db.scans);
}
