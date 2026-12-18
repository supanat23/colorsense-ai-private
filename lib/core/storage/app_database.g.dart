// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $UsersTable extends Users with TableInfo<$UsersTable, User> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $UsersTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, createdAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'users';
  @override
  VerificationContext validateIntegrity(
    Insertable<User> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  User map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return User(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $UsersTable createAlias(String alias) {
    return $UsersTable(attachedDatabase, alias);
  }
}

class User extends DataClass implements Insertable<User> {
  final String id;
  final int createdAt;
  const User({required this.id, required this.createdAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['created_at'] = Variable<int>(createdAt);
    return map;
  }

  UsersCompanion toCompanion(bool nullToAbsent) {
    return UsersCompanion(id: Value(id), createdAt: Value(createdAt));
  }

  factory User.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return User(
      id: serializer.fromJson<String>(json['id']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'createdAt': serializer.toJson<int>(createdAt),
    };
  }

  User copyWith({String? id, int? createdAt}) =>
      User(id: id ?? this.id, createdAt: createdAt ?? this.createdAt);
  User copyWithCompanion(UsersCompanion data) {
    return User(
      id: data.id.present ? data.id.value : this.id,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('User(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is User &&
          other.id == this.id &&
          other.createdAt == this.createdAt);
}

class UsersCompanion extends UpdateCompanion<User> {
  final Value<String> id;
  final Value<int> createdAt;
  final Value<int> rowid;
  const UsersCompanion({
    this.id = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  UsersCompanion.insert({
    required String id,
    required int createdAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       createdAt = Value(createdAt);
  static Insertable<User> custom({
    Expression<String>? id,
    Expression<int>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  UsersCompanion copyWith({
    Value<String>? id,
    Value<int>? createdAt,
    Value<int>? rowid,
  }) {
    return UsersCompanion(
      id: id ?? this.id,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('UsersCompanion(')
          ..write('id: $id, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $UserProfilesTable extends UserProfiles
    with TableInfo<$UserProfilesTable, UserProfile> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $UserProfilesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _userIdMeta = const VerificationMeta('userId');
  @override
  late final GeneratedColumn<String> userId = GeneratedColumn<String>(
    'user_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES users (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _visionProfileMeta = const VerificationMeta(
    'visionProfile',
  );
  @override
  late final GeneratedColumn<String> visionProfile = GeneratedColumn<String>(
    'vision_profile',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _displayNameMeta = const VerificationMeta(
    'displayName',
  );
  @override
  late final GeneratedColumn<String> displayName = GeneratedColumn<String>(
    'display_name',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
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
  @override
  List<GeneratedColumn> get $columns => [
    userId,
    visionProfile,
    displayName,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'user_profiles';
  @override
  VerificationContext validateIntegrity(
    Insertable<UserProfile> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('user_id')) {
      context.handle(
        _userIdMeta,
        userId.isAcceptableOrUnknown(data['user_id']!, _userIdMeta),
      );
    } else if (isInserting) {
      context.missing(_userIdMeta);
    }
    if (data.containsKey('vision_profile')) {
      context.handle(
        _visionProfileMeta,
        visionProfile.isAcceptableOrUnknown(
          data['vision_profile']!,
          _visionProfileMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_visionProfileMeta);
    }
    if (data.containsKey('display_name')) {
      context.handle(
        _displayNameMeta,
        displayName.isAcceptableOrUnknown(
          data['display_name']!,
          _displayNameMeta,
        ),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {userId};
  @override
  UserProfile map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return UserProfile(
      userId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}user_id'],
      )!,
      visionProfile: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}vision_profile'],
      )!,
      displayName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}display_name'],
      ),
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $UserProfilesTable createAlias(String alias) {
    return $UserProfilesTable(attachedDatabase, alias);
  }
}

class UserProfile extends DataClass implements Insertable<UserProfile> {
  final String userId;
  final String visionProfile;
  final String? displayName;
  final int updatedAt;
  const UserProfile({
    required this.userId,
    required this.visionProfile,
    this.displayName,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['user_id'] = Variable<String>(userId);
    map['vision_profile'] = Variable<String>(visionProfile);
    if (!nullToAbsent || displayName != null) {
      map['display_name'] = Variable<String>(displayName);
    }
    map['updated_at'] = Variable<int>(updatedAt);
    return map;
  }

  UserProfilesCompanion toCompanion(bool nullToAbsent) {
    return UserProfilesCompanion(
      userId: Value(userId),
      visionProfile: Value(visionProfile),
      displayName: displayName == null && nullToAbsent
          ? const Value.absent()
          : Value(displayName),
      updatedAt: Value(updatedAt),
    );
  }

  factory UserProfile.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return UserProfile(
      userId: serializer.fromJson<String>(json['userId']),
      visionProfile: serializer.fromJson<String>(json['visionProfile']),
      displayName: serializer.fromJson<String?>(json['displayName']),
      updatedAt: serializer.fromJson<int>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'userId': serializer.toJson<String>(userId),
      'visionProfile': serializer.toJson<String>(visionProfile),
      'displayName': serializer.toJson<String?>(displayName),
      'updatedAt': serializer.toJson<int>(updatedAt),
    };
  }

  UserProfile copyWith({
    String? userId,
    String? visionProfile,
    Value<String?> displayName = const Value.absent(),
    int? updatedAt,
  }) => UserProfile(
    userId: userId ?? this.userId,
    visionProfile: visionProfile ?? this.visionProfile,
    displayName: displayName.present ? displayName.value : this.displayName,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  UserProfile copyWithCompanion(UserProfilesCompanion data) {
    return UserProfile(
      userId: data.userId.present ? data.userId.value : this.userId,
      visionProfile: data.visionProfile.present
          ? data.visionProfile.value
          : this.visionProfile,
      displayName: data.displayName.present
          ? data.displayName.value
          : this.displayName,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('UserProfile(')
          ..write('userId: $userId, ')
          ..write('visionProfile: $visionProfile, ')
          ..write('displayName: $displayName, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(userId, visionProfile, displayName, updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is UserProfile &&
          other.userId == this.userId &&
          other.visionProfile == this.visionProfile &&
          other.displayName == this.displayName &&
          other.updatedAt == this.updatedAt);
}

class UserProfilesCompanion extends UpdateCompanion<UserProfile> {
  final Value<String> userId;
  final Value<String> visionProfile;
  final Value<String?> displayName;
  final Value<int> updatedAt;
  final Value<int> rowid;
  const UserProfilesCompanion({
    this.userId = const Value.absent(),
    this.visionProfile = const Value.absent(),
    this.displayName = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  UserProfilesCompanion.insert({
    required String userId,
    required String visionProfile,
    this.displayName = const Value.absent(),
    required int updatedAt,
    this.rowid = const Value.absent(),
  }) : userId = Value(userId),
       visionProfile = Value(visionProfile),
       updatedAt = Value(updatedAt);
  static Insertable<UserProfile> custom({
    Expression<String>? userId,
    Expression<String>? visionProfile,
    Expression<String>? displayName,
    Expression<int>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (userId != null) 'user_id': userId,
      if (visionProfile != null) 'vision_profile': visionProfile,
      if (displayName != null) 'display_name': displayName,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  UserProfilesCompanion copyWith({
    Value<String>? userId,
    Value<String>? visionProfile,
    Value<String?>? displayName,
    Value<int>? updatedAt,
    Value<int>? rowid,
  }) {
    return UserProfilesCompanion(
      userId: userId ?? this.userId,
      visionProfile: visionProfile ?? this.visionProfile,
      displayName: displayName ?? this.displayName,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (userId.present) {
      map['user_id'] = Variable<String>(userId.value);
    }
    if (visionProfile.present) {
      map['vision_profile'] = Variable<String>(visionProfile.value);
    }
    if (displayName.present) {
      map['display_name'] = Variable<String>(displayName.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('UserProfilesCompanion(')
          ..write('userId: $userId, ')
          ..write('visionProfile: $visionProfile, ')
          ..write('displayName: $displayName, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AppSettingsTableTable extends AppSettingsTable
    with TableInfo<$AppSettingsTableTable, AppSettingsRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AppSettingsTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _userIdMeta = const VerificationMeta('userId');
  @override
  late final GeneratedColumn<String> userId = GeneratedColumn<String>(
    'user_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES users (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _languageMeta = const VerificationMeta(
    'language',
  );
  @override
  late final GeneratedColumn<String> language = GeneratedColumn<String>(
    'language',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _themeModeMeta = const VerificationMeta(
    'themeMode',
  );
  @override
  late final GeneratedColumn<String> themeMode = GeneratedColumn<String>(
    'theme_mode',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _visionProfileMeta = const VerificationMeta(
    'visionProfile',
  );
  @override
  late final GeneratedColumn<String> visionProfile = GeneratedColumn<String>(
    'vision_profile',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _accentMeta = const VerificationMeta('accent');
  @override
  late final GeneratedColumn<String> accent = GeneratedColumn<String>(
    'accent',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _fontScaleMeta = const VerificationMeta(
    'fontScale',
  );
  @override
  late final GeneratedColumn<double> fontScale = GeneratedColumn<double>(
    'font_scale',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _speechRateMeta = const VerificationMeta(
    'speechRate',
  );
  @override
  late final GeneratedColumn<double> speechRate = GeneratedColumn<double>(
    'speech_rate',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _aiModeMeta = const VerificationMeta('aiMode');
  @override
  late final GeneratedColumn<String> aiMode = GeneratedColumn<String>(
    'ai_mode',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _metricsEnabledMeta = const VerificationMeta(
    'metricsEnabled',
  );
  @override
  late final GeneratedColumn<int> metricsEnabled = GeneratedColumn<int>(
    'metrics_enabled',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    userId,
    language,
    themeMode,
    visionProfile,
    accent,
    fontScale,
    speechRate,
    aiMode,
    metricsEnabled,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'app_settings';
  @override
  VerificationContext validateIntegrity(
    Insertable<AppSettingsRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('user_id')) {
      context.handle(
        _userIdMeta,
        userId.isAcceptableOrUnknown(data['user_id']!, _userIdMeta),
      );
    } else if (isInserting) {
      context.missing(_userIdMeta);
    }
    if (data.containsKey('language')) {
      context.handle(
        _languageMeta,
        language.isAcceptableOrUnknown(data['language']!, _languageMeta),
      );
    }
    if (data.containsKey('theme_mode')) {
      context.handle(
        _themeModeMeta,
        themeMode.isAcceptableOrUnknown(data['theme_mode']!, _themeModeMeta),
      );
    } else if (isInserting) {
      context.missing(_themeModeMeta);
    }
    if (data.containsKey('vision_profile')) {
      context.handle(
        _visionProfileMeta,
        visionProfile.isAcceptableOrUnknown(
          data['vision_profile']!,
          _visionProfileMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_visionProfileMeta);
    }
    if (data.containsKey('accent')) {
      context.handle(
        _accentMeta,
        accent.isAcceptableOrUnknown(data['accent']!, _accentMeta),
      );
    } else if (isInserting) {
      context.missing(_accentMeta);
    }
    if (data.containsKey('font_scale')) {
      context.handle(
        _fontScaleMeta,
        fontScale.isAcceptableOrUnknown(data['font_scale']!, _fontScaleMeta),
      );
    } else if (isInserting) {
      context.missing(_fontScaleMeta);
    }
    if (data.containsKey('speech_rate')) {
      context.handle(
        _speechRateMeta,
        speechRate.isAcceptableOrUnknown(data['speech_rate']!, _speechRateMeta),
      );
    } else if (isInserting) {
      context.missing(_speechRateMeta);
    }
    if (data.containsKey('ai_mode')) {
      context.handle(
        _aiModeMeta,
        aiMode.isAcceptableOrUnknown(data['ai_mode']!, _aiModeMeta),
      );
    } else if (isInserting) {
      context.missing(_aiModeMeta);
    }
    if (data.containsKey('metrics_enabled')) {
      context.handle(
        _metricsEnabledMeta,
        metricsEnabled.isAcceptableOrUnknown(
          data['metrics_enabled']!,
          _metricsEnabledMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_metricsEnabledMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {userId};
  @override
  AppSettingsRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AppSettingsRow(
      userId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}user_id'],
      )!,
      language: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}language'],
      ),
      themeMode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}theme_mode'],
      )!,
      visionProfile: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}vision_profile'],
      )!,
      accent: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}accent'],
      )!,
      fontScale: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}font_scale'],
      )!,
      speechRate: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}speech_rate'],
      )!,
      aiMode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}ai_mode'],
      )!,
      metricsEnabled: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}metrics_enabled'],
      )!,
    );
  }

  @override
  $AppSettingsTableTable createAlias(String alias) {
    return $AppSettingsTableTable(attachedDatabase, alias);
  }
}

class AppSettingsRow extends DataClass implements Insertable<AppSettingsRow> {
  final String userId;
  final String? language;
  final String themeMode;
  final String visionProfile;
  final String accent;
  final double fontScale;
  final double speechRate;
  final String aiMode;
  final int metricsEnabled;
  const AppSettingsRow({
    required this.userId,
    this.language,
    required this.themeMode,
    required this.visionProfile,
    required this.accent,
    required this.fontScale,
    required this.speechRate,
    required this.aiMode,
    required this.metricsEnabled,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['user_id'] = Variable<String>(userId);
    if (!nullToAbsent || language != null) {
      map['language'] = Variable<String>(language);
    }
    map['theme_mode'] = Variable<String>(themeMode);
    map['vision_profile'] = Variable<String>(visionProfile);
    map['accent'] = Variable<String>(accent);
    map['font_scale'] = Variable<double>(fontScale);
    map['speech_rate'] = Variable<double>(speechRate);
    map['ai_mode'] = Variable<String>(aiMode);
    map['metrics_enabled'] = Variable<int>(metricsEnabled);
    return map;
  }

  AppSettingsTableCompanion toCompanion(bool nullToAbsent) {
    return AppSettingsTableCompanion(
      userId: Value(userId),
      language: language == null && nullToAbsent
          ? const Value.absent()
          : Value(language),
      themeMode: Value(themeMode),
      visionProfile: Value(visionProfile),
      accent: Value(accent),
      fontScale: Value(fontScale),
      speechRate: Value(speechRate),
      aiMode: Value(aiMode),
      metricsEnabled: Value(metricsEnabled),
    );
  }

  factory AppSettingsRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AppSettingsRow(
      userId: serializer.fromJson<String>(json['userId']),
      language: serializer.fromJson<String?>(json['language']),
      themeMode: serializer.fromJson<String>(json['themeMode']),
      visionProfile: serializer.fromJson<String>(json['visionProfile']),
      accent: serializer.fromJson<String>(json['accent']),
      fontScale: serializer.fromJson<double>(json['fontScale']),
      speechRate: serializer.fromJson<double>(json['speechRate']),
      aiMode: serializer.fromJson<String>(json['aiMode']),
      metricsEnabled: serializer.fromJson<int>(json['metricsEnabled']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'userId': serializer.toJson<String>(userId),
      'language': serializer.toJson<String?>(language),
      'themeMode': serializer.toJson<String>(themeMode),
      'visionProfile': serializer.toJson<String>(visionProfile),
      'accent': serializer.toJson<String>(accent),
      'fontScale': serializer.toJson<double>(fontScale),
      'speechRate': serializer.toJson<double>(speechRate),
      'aiMode': serializer.toJson<String>(aiMode),
      'metricsEnabled': serializer.toJson<int>(metricsEnabled),
    };
  }

  AppSettingsRow copyWith({
    String? userId,
    Value<String?> language = const Value.absent(),
    String? themeMode,
    String? visionProfile,
    String? accent,
    double? fontScale,
    double? speechRate,
    String? aiMode,
    int? metricsEnabled,
  }) => AppSettingsRow(
    userId: userId ?? this.userId,
    language: language.present ? language.value : this.language,
    themeMode: themeMode ?? this.themeMode,
    visionProfile: visionProfile ?? this.visionProfile,
    accent: accent ?? this.accent,
    fontScale: fontScale ?? this.fontScale,
    speechRate: speechRate ?? this.speechRate,
    aiMode: aiMode ?? this.aiMode,
    metricsEnabled: metricsEnabled ?? this.metricsEnabled,
  );
  AppSettingsRow copyWithCompanion(AppSettingsTableCompanion data) {
    return AppSettingsRow(
      userId: data.userId.present ? data.userId.value : this.userId,
      language: data.language.present ? data.language.value : this.language,
      themeMode: data.themeMode.present ? data.themeMode.value : this.themeMode,
      visionProfile: data.visionProfile.present
          ? data.visionProfile.value
          : this.visionProfile,
      accent: data.accent.present ? data.accent.value : this.accent,
      fontScale: data.fontScale.present ? data.fontScale.value : this.fontScale,
      speechRate: data.speechRate.present
          ? data.speechRate.value
          : this.speechRate,
      aiMode: data.aiMode.present ? data.aiMode.value : this.aiMode,
      metricsEnabled: data.metricsEnabled.present
          ? data.metricsEnabled.value
          : this.metricsEnabled,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AppSettingsRow(')
          ..write('userId: $userId, ')
          ..write('language: $language, ')
          ..write('themeMode: $themeMode, ')
          ..write('visionProfile: $visionProfile, ')
          ..write('accent: $accent, ')
          ..write('fontScale: $fontScale, ')
          ..write('speechRate: $speechRate, ')
          ..write('aiMode: $aiMode, ')
          ..write('metricsEnabled: $metricsEnabled')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    userId,
    language,
    themeMode,
    visionProfile,
    accent,
    fontScale,
    speechRate,
    aiMode,
    metricsEnabled,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AppSettingsRow &&
          other.userId == this.userId &&
          other.language == this.language &&
          other.themeMode == this.themeMode &&
          other.visionProfile == this.visionProfile &&
          other.accent == this.accent &&
          other.fontScale == this.fontScale &&
          other.speechRate == this.speechRate &&
          other.aiMode == this.aiMode &&
          other.metricsEnabled == this.metricsEnabled);
}

class AppSettingsTableCompanion extends UpdateCompanion<AppSettingsRow> {
  final Value<String> userId;
  final Value<String?> language;
  final Value<String> themeMode;
  final Value<String> visionProfile;
  final Value<String> accent;
  final Value<double> fontScale;
  final Value<double> speechRate;
  final Value<String> aiMode;
  final Value<int> metricsEnabled;
  final Value<int> rowid;
  const AppSettingsTableCompanion({
    this.userId = const Value.absent(),
    this.language = const Value.absent(),
    this.themeMode = const Value.absent(),
    this.visionProfile = const Value.absent(),
    this.accent = const Value.absent(),
    this.fontScale = const Value.absent(),
    this.speechRate = const Value.absent(),
    this.aiMode = const Value.absent(),
    this.metricsEnabled = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AppSettingsTableCompanion.insert({
    required String userId,
    this.language = const Value.absent(),
    required String themeMode,
    required String visionProfile,
    required String accent,
    required double fontScale,
    required double speechRate,
    required String aiMode,
    required int metricsEnabled,
    this.rowid = const Value.absent(),
  }) : userId = Value(userId),
       themeMode = Value(themeMode),
       visionProfile = Value(visionProfile),
       accent = Value(accent),
       fontScale = Value(fontScale),
       speechRate = Value(speechRate),
       aiMode = Value(aiMode),
       metricsEnabled = Value(metricsEnabled);
  static Insertable<AppSettingsRow> custom({
    Expression<String>? userId,
    Expression<String>? language,
    Expression<String>? themeMode,
    Expression<String>? visionProfile,
    Expression<String>? accent,
    Expression<double>? fontScale,
    Expression<double>? speechRate,
    Expression<String>? aiMode,
    Expression<int>? metricsEnabled,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (userId != null) 'user_id': userId,
      if (language != null) 'language': language,
      if (themeMode != null) 'theme_mode': themeMode,
      if (visionProfile != null) 'vision_profile': visionProfile,
      if (accent != null) 'accent': accent,
      if (fontScale != null) 'font_scale': fontScale,
      if (speechRate != null) 'speech_rate': speechRate,
      if (aiMode != null) 'ai_mode': aiMode,
      if (metricsEnabled != null) 'metrics_enabled': metricsEnabled,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AppSettingsTableCompanion copyWith({
    Value<String>? userId,
    Value<String?>? language,
    Value<String>? themeMode,
    Value<String>? visionProfile,
    Value<String>? accent,
    Value<double>? fontScale,
    Value<double>? speechRate,
    Value<String>? aiMode,
    Value<int>? metricsEnabled,
    Value<int>? rowid,
  }) {
    return AppSettingsTableCompanion(
      userId: userId ?? this.userId,
      language: language ?? this.language,
      themeMode: themeMode ?? this.themeMode,
      visionProfile: visionProfile ?? this.visionProfile,
      accent: accent ?? this.accent,
      fontScale: fontScale ?? this.fontScale,
      speechRate: speechRate ?? this.speechRate,
      aiMode: aiMode ?? this.aiMode,
      metricsEnabled: metricsEnabled ?? this.metricsEnabled,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (userId.present) {
      map['user_id'] = Variable<String>(userId.value);
    }
    if (language.present) {
      map['language'] = Variable<String>(language.value);
    }
    if (themeMode.present) {
      map['theme_mode'] = Variable<String>(themeMode.value);
    }
    if (visionProfile.present) {
      map['vision_profile'] = Variable<String>(visionProfile.value);
    }
    if (accent.present) {
      map['accent'] = Variable<String>(accent.value);
    }
    if (fontScale.present) {
      map['font_scale'] = Variable<double>(fontScale.value);
    }
    if (speechRate.present) {
      map['speech_rate'] = Variable<double>(speechRate.value);
    }
    if (aiMode.present) {
      map['ai_mode'] = Variable<String>(aiMode.value);
    }
    if (metricsEnabled.present) {
      map['metrics_enabled'] = Variable<int>(metricsEnabled.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AppSettingsTableCompanion(')
          ..write('userId: $userId, ')
          ..write('language: $language, ')
          ..write('themeMode: $themeMode, ')
          ..write('visionProfile: $visionProfile, ')
          ..write('accent: $accent, ')
          ..write('fontScale: $fontScale, ')
          ..write('speechRate: $speechRate, ')
          ..write('aiMode: $aiMode, ')
          ..write('metricsEnabled: $metricsEnabled, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $VisionScreeningResultsTable extends VisionScreeningResults
    with TableInfo<$VisionScreeningResultsTable, VisionScreeningResult> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $VisionScreeningResultsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _userIdMeta = const VerificationMeta('userId');
  @override
  late final GeneratedColumn<String> userId = GeneratedColumn<String>(
    'user_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES users (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _totalPlatesMeta = const VerificationMeta(
    'totalPlates',
  );
  @override
  late final GeneratedColumn<int> totalPlates = GeneratedColumn<int>(
    'total_plates',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _correctMeta = const VerificationMeta(
    'correct',
  );
  @override
  late final GeneratedColumn<int> correct = GeneratedColumn<int>(
    'correct',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _suggestedProfileMeta = const VerificationMeta(
    'suggestedProfile',
  );
  @override
  late final GeneratedColumn<String> suggestedProfile = GeneratedColumn<String>(
    'suggested_profile',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _answersJsonMeta = const VerificationMeta(
    'answersJson',
  );
  @override
  late final GeneratedColumn<String> answersJson = GeneratedColumn<String>(
    'answers_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    userId,
    totalPlates,
    correct,
    suggestedProfile,
    answersJson,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'vision_screening_results';
  @override
  VerificationContext validateIntegrity(
    Insertable<VisionScreeningResult> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('user_id')) {
      context.handle(
        _userIdMeta,
        userId.isAcceptableOrUnknown(data['user_id']!, _userIdMeta),
      );
    } else if (isInserting) {
      context.missing(_userIdMeta);
    }
    if (data.containsKey('total_plates')) {
      context.handle(
        _totalPlatesMeta,
        totalPlates.isAcceptableOrUnknown(
          data['total_plates']!,
          _totalPlatesMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_totalPlatesMeta);
    }
    if (data.containsKey('correct')) {
      context.handle(
        _correctMeta,
        correct.isAcceptableOrUnknown(data['correct']!, _correctMeta),
      );
    } else if (isInserting) {
      context.missing(_correctMeta);
    }
    if (data.containsKey('suggested_profile')) {
      context.handle(
        _suggestedProfileMeta,
        suggestedProfile.isAcceptableOrUnknown(
          data['suggested_profile']!,
          _suggestedProfileMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_suggestedProfileMeta);
    }
    if (data.containsKey('answers_json')) {
      context.handle(
        _answersJsonMeta,
        answersJson.isAcceptableOrUnknown(
          data['answers_json']!,
          _answersJsonMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_answersJsonMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  VisionScreeningResult map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return VisionScreeningResult(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      userId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}user_id'],
      )!,
      totalPlates: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}total_plates'],
      )!,
      correct: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}correct'],
      )!,
      suggestedProfile: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}suggested_profile'],
      )!,
      answersJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}answers_json'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $VisionScreeningResultsTable createAlias(String alias) {
    return $VisionScreeningResultsTable(attachedDatabase, alias);
  }
}

class VisionScreeningResult extends DataClass
    implements Insertable<VisionScreeningResult> {
  final int id;
  final String userId;
  final int totalPlates;
  final int correct;
  final String suggestedProfile;
  final String answersJson;
  final int createdAt;
  const VisionScreeningResult({
    required this.id,
    required this.userId,
    required this.totalPlates,
    required this.correct,
    required this.suggestedProfile,
    required this.answersJson,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['user_id'] = Variable<String>(userId);
    map['total_plates'] = Variable<int>(totalPlates);
    map['correct'] = Variable<int>(correct);
    map['suggested_profile'] = Variable<String>(suggestedProfile);
    map['answers_json'] = Variable<String>(answersJson);
    map['created_at'] = Variable<int>(createdAt);
    return map;
  }

  VisionScreeningResultsCompanion toCompanion(bool nullToAbsent) {
    return VisionScreeningResultsCompanion(
      id: Value(id),
      userId: Value(userId),
      totalPlates: Value(totalPlates),
      correct: Value(correct),
      suggestedProfile: Value(suggestedProfile),
      answersJson: Value(answersJson),
      createdAt: Value(createdAt),
    );
  }

  factory VisionScreeningResult.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return VisionScreeningResult(
      id: serializer.fromJson<int>(json['id']),
      userId: serializer.fromJson<String>(json['userId']),
      totalPlates: serializer.fromJson<int>(json['totalPlates']),
      correct: serializer.fromJson<int>(json['correct']),
      suggestedProfile: serializer.fromJson<String>(json['suggestedProfile']),
      answersJson: serializer.fromJson<String>(json['answersJson']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'userId': serializer.toJson<String>(userId),
      'totalPlates': serializer.toJson<int>(totalPlates),
      'correct': serializer.toJson<int>(correct),
      'suggestedProfile': serializer.toJson<String>(suggestedProfile),
      'answersJson': serializer.toJson<String>(answersJson),
      'createdAt': serializer.toJson<int>(createdAt),
    };
  }

  VisionScreeningResult copyWith({
    int? id,
    String? userId,
    int? totalPlates,
    int? correct,
    String? suggestedProfile,
    String? answersJson,
    int? createdAt,
  }) => VisionScreeningResult(
    id: id ?? this.id,
    userId: userId ?? this.userId,
    totalPlates: totalPlates ?? this.totalPlates,
    correct: correct ?? this.correct,
    suggestedProfile: suggestedProfile ?? this.suggestedProfile,
    answersJson: answersJson ?? this.answersJson,
    createdAt: createdAt ?? this.createdAt,
  );
  VisionScreeningResult copyWithCompanion(
    VisionScreeningResultsCompanion data,
  ) {
    return VisionScreeningResult(
      id: data.id.present ? data.id.value : this.id,
      userId: data.userId.present ? data.userId.value : this.userId,
      totalPlates: data.totalPlates.present
          ? data.totalPlates.value
          : this.totalPlates,
      correct: data.correct.present ? data.correct.value : this.correct,
      suggestedProfile: data.suggestedProfile.present
          ? data.suggestedProfile.value
          : this.suggestedProfile,
      answersJson: data.answersJson.present
          ? data.answersJson.value
          : this.answersJson,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('VisionScreeningResult(')
          ..write('id: $id, ')
          ..write('userId: $userId, ')
          ..write('totalPlates: $totalPlates, ')
          ..write('correct: $correct, ')
          ..write('suggestedProfile: $suggestedProfile, ')
          ..write('answersJson: $answersJson, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    userId,
    totalPlates,
    correct,
    suggestedProfile,
    answersJson,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is VisionScreeningResult &&
          other.id == this.id &&
          other.userId == this.userId &&
          other.totalPlates == this.totalPlates &&
          other.correct == this.correct &&
          other.suggestedProfile == this.suggestedProfile &&
          other.answersJson == this.answersJson &&
          other.createdAt == this.createdAt);
}

class VisionScreeningResultsCompanion
    extends UpdateCompanion<VisionScreeningResult> {
  final Value<int> id;
  final Value<String> userId;
  final Value<int> totalPlates;
  final Value<int> correct;
  final Value<String> suggestedProfile;
  final Value<String> answersJson;
  final Value<int> createdAt;
  const VisionScreeningResultsCompanion({
    this.id = const Value.absent(),
    this.userId = const Value.absent(),
    this.totalPlates = const Value.absent(),
    this.correct = const Value.absent(),
    this.suggestedProfile = const Value.absent(),
    this.answersJson = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  VisionScreeningResultsCompanion.insert({
    this.id = const Value.absent(),
    required String userId,
    required int totalPlates,
    required int correct,
    required String suggestedProfile,
    required String answersJson,
    required int createdAt,
  }) : userId = Value(userId),
       totalPlates = Value(totalPlates),
       correct = Value(correct),
       suggestedProfile = Value(suggestedProfile),
       answersJson = Value(answersJson),
       createdAt = Value(createdAt);
  static Insertable<VisionScreeningResult> custom({
    Expression<int>? id,
    Expression<String>? userId,
    Expression<int>? totalPlates,
    Expression<int>? correct,
    Expression<String>? suggestedProfile,
    Expression<String>? answersJson,
    Expression<int>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (userId != null) 'user_id': userId,
      if (totalPlates != null) 'total_plates': totalPlates,
      if (correct != null) 'correct': correct,
      if (suggestedProfile != null) 'suggested_profile': suggestedProfile,
      if (answersJson != null) 'answers_json': answersJson,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  VisionScreeningResultsCompanion copyWith({
    Value<int>? id,
    Value<String>? userId,
    Value<int>? totalPlates,
    Value<int>? correct,
    Value<String>? suggestedProfile,
    Value<String>? answersJson,
    Value<int>? createdAt,
  }) {
    return VisionScreeningResultsCompanion(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      totalPlates: totalPlates ?? this.totalPlates,
      correct: correct ?? this.correct,
      suggestedProfile: suggestedProfile ?? this.suggestedProfile,
      answersJson: answersJson ?? this.answersJson,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (userId.present) {
      map['user_id'] = Variable<String>(userId.value);
    }
    if (totalPlates.present) {
      map['total_plates'] = Variable<int>(totalPlates.value);
    }
    if (correct.present) {
      map['correct'] = Variable<int>(correct.value);
    }
    if (suggestedProfile.present) {
      map['suggested_profile'] = Variable<String>(suggestedProfile.value);
    }
    if (answersJson.present) {
      map['answers_json'] = Variable<String>(answersJson.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('VisionScreeningResultsCompanion(')
          ..write('id: $id, ')
          ..write('userId: $userId, ')
          ..write('totalPlates: $totalPlates, ')
          ..write('correct: $correct, ')
          ..write('suggestedProfile: $suggestedProfile, ')
          ..write('answersJson: $answersJson, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

class $VisionProfileThemesTable extends VisionProfileThemes
    with TableInfo<$VisionProfileThemesTable, VisionProfileTheme> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $VisionProfileThemesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _profileMeta = const VerificationMeta(
    'profile',
  );
  @override
  late final GeneratedColumn<String> profile = GeneratedColumn<String>(
    'profile',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _modeMeta = const VerificationMeta('mode');
  @override
  late final GeneratedColumn<String> mode = GeneratedColumn<String>(
    'mode',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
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
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, profile, mode, version];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'vision_profile_themes';
  @override
  VerificationContext validateIntegrity(
    Insertable<VisionProfileTheme> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('profile')) {
      context.handle(
        _profileMeta,
        profile.isAcceptableOrUnknown(data['profile']!, _profileMeta),
      );
    } else if (isInserting) {
      context.missing(_profileMeta);
    }
    if (data.containsKey('mode')) {
      context.handle(
        _modeMeta,
        mode.isAcceptableOrUnknown(data['mode']!, _modeMeta),
      );
    } else if (isInserting) {
      context.missing(_modeMeta);
    }
    if (data.containsKey('version')) {
      context.handle(
        _versionMeta,
        version.isAcceptableOrUnknown(data['version']!, _versionMeta),
      );
    } else if (isInserting) {
      context.missing(_versionMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  VisionProfileTheme map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return VisionProfileTheme(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      profile: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}profile'],
      )!,
      mode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}mode'],
      )!,
      version: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}version'],
      )!,
    );
  }

  @override
  $VisionProfileThemesTable createAlias(String alias) {
    return $VisionProfileThemesTable(attachedDatabase, alias);
  }
}

class VisionProfileTheme extends DataClass
    implements Insertable<VisionProfileTheme> {
  final String id;
  final String profile;
  final String mode;
  final int version;
  const VisionProfileTheme({
    required this.id,
    required this.profile,
    required this.mode,
    required this.version,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['profile'] = Variable<String>(profile);
    map['mode'] = Variable<String>(mode);
    map['version'] = Variable<int>(version);
    return map;
  }

  VisionProfileThemesCompanion toCompanion(bool nullToAbsent) {
    return VisionProfileThemesCompanion(
      id: Value(id),
      profile: Value(profile),
      mode: Value(mode),
      version: Value(version),
    );
  }

  factory VisionProfileTheme.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return VisionProfileTheme(
      id: serializer.fromJson<String>(json['id']),
      profile: serializer.fromJson<String>(json['profile']),
      mode: serializer.fromJson<String>(json['mode']),
      version: serializer.fromJson<int>(json['version']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'profile': serializer.toJson<String>(profile),
      'mode': serializer.toJson<String>(mode),
      'version': serializer.toJson<int>(version),
    };
  }

  VisionProfileTheme copyWith({
    String? id,
    String? profile,
    String? mode,
    int? version,
  }) => VisionProfileTheme(
    id: id ?? this.id,
    profile: profile ?? this.profile,
    mode: mode ?? this.mode,
    version: version ?? this.version,
  );
  VisionProfileTheme copyWithCompanion(VisionProfileThemesCompanion data) {
    return VisionProfileTheme(
      id: data.id.present ? data.id.value : this.id,
      profile: data.profile.present ? data.profile.value : this.profile,
      mode: data.mode.present ? data.mode.value : this.mode,
      version: data.version.present ? data.version.value : this.version,
    );
  }

  @override
  String toString() {
    return (StringBuffer('VisionProfileTheme(')
          ..write('id: $id, ')
          ..write('profile: $profile, ')
          ..write('mode: $mode, ')
          ..write('version: $version')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, profile, mode, version);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is VisionProfileTheme &&
          other.id == this.id &&
          other.profile == this.profile &&
          other.mode == this.mode &&
          other.version == this.version);
}

class VisionProfileThemesCompanion extends UpdateCompanion<VisionProfileTheme> {
  final Value<String> id;
  final Value<String> profile;
  final Value<String> mode;
  final Value<int> version;
  final Value<int> rowid;
  const VisionProfileThemesCompanion({
    this.id = const Value.absent(),
    this.profile = const Value.absent(),
    this.mode = const Value.absent(),
    this.version = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  VisionProfileThemesCompanion.insert({
    required String id,
    required String profile,
    required String mode,
    required int version,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       profile = Value(profile),
       mode = Value(mode),
       version = Value(version);
  static Insertable<VisionProfileTheme> custom({
    Expression<String>? id,
    Expression<String>? profile,
    Expression<String>? mode,
    Expression<int>? version,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (profile != null) 'profile': profile,
      if (mode != null) 'mode': mode,
      if (version != null) 'version': version,
      if (rowid != null) 'rowid': rowid,
    });
  }

  VisionProfileThemesCompanion copyWith({
    Value<String>? id,
    Value<String>? profile,
    Value<String>? mode,
    Value<int>? version,
    Value<int>? rowid,
  }) {
    return VisionProfileThemesCompanion(
      id: id ?? this.id,
      profile: profile ?? this.profile,
      mode: mode ?? this.mode,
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
    if (profile.present) {
      map['profile'] = Variable<String>(profile.value);
    }
    if (mode.present) {
      map['mode'] = Variable<String>(mode.value);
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
    return (StringBuffer('VisionProfileThemesCompanion(')
          ..write('id: $id, ')
          ..write('profile: $profile, ')
          ..write('mode: $mode, ')
          ..write('version: $version, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ThemeColorTokensTable extends ThemeColorTokens
    with TableInfo<$ThemeColorTokensTable, ThemeColorToken> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ThemeColorTokensTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _themeIdMeta = const VerificationMeta(
    'themeId',
  );
  @override
  late final GeneratedColumn<String> themeId = GeneratedColumn<String>(
    'theme_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES vision_profile_themes (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _tokenMeta = const VerificationMeta('token');
  @override
  late final GeneratedColumn<String> token = GeneratedColumn<String>(
    'token',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _hexMeta = const VerificationMeta('hex');
  @override
  late final GeneratedColumn<String> hex = GeneratedColumn<String>(
    'hex',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _rMeta = const VerificationMeta('r');
  @override
  late final GeneratedColumn<int> r = GeneratedColumn<int>(
    'r',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _gMeta = const VerificationMeta('g');
  @override
  late final GeneratedColumn<int> g = GeneratedColumn<int>(
    'g',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _bMeta = const VerificationMeta('b');
  @override
  late final GeneratedColumn<int> b = GeneratedColumn<int>(
    'b',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, themeId, token, hex, r, g, b];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'theme_color_tokens';
  @override
  VerificationContext validateIntegrity(
    Insertable<ThemeColorToken> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('theme_id')) {
      context.handle(
        _themeIdMeta,
        themeId.isAcceptableOrUnknown(data['theme_id']!, _themeIdMeta),
      );
    } else if (isInserting) {
      context.missing(_themeIdMeta);
    }
    if (data.containsKey('token')) {
      context.handle(
        _tokenMeta,
        token.isAcceptableOrUnknown(data['token']!, _tokenMeta),
      );
    } else if (isInserting) {
      context.missing(_tokenMeta);
    }
    if (data.containsKey('hex')) {
      context.handle(
        _hexMeta,
        hex.isAcceptableOrUnknown(data['hex']!, _hexMeta),
      );
    } else if (isInserting) {
      context.missing(_hexMeta);
    }
    if (data.containsKey('r')) {
      context.handle(_rMeta, r.isAcceptableOrUnknown(data['r']!, _rMeta));
    } else if (isInserting) {
      context.missing(_rMeta);
    }
    if (data.containsKey('g')) {
      context.handle(_gMeta, g.isAcceptableOrUnknown(data['g']!, _gMeta));
    } else if (isInserting) {
      context.missing(_gMeta);
    }
    if (data.containsKey('b')) {
      context.handle(_bMeta, b.isAcceptableOrUnknown(data['b']!, _bMeta));
    } else if (isInserting) {
      context.missing(_bMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {themeId, token},
  ];
  @override
  ThemeColorToken map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ThemeColorToken(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      themeId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}theme_id'],
      )!,
      token: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}token'],
      )!,
      hex: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}hex'],
      )!,
      r: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}r'],
      )!,
      g: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}g'],
      )!,
      b: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}b'],
      )!,
    );
  }

  @override
  $ThemeColorTokensTable createAlias(String alias) {
    return $ThemeColorTokensTable(attachedDatabase, alias);
  }
}

class ThemeColorToken extends DataClass implements Insertable<ThemeColorToken> {
  final int id;
  final String themeId;
  final String token;
  final String hex;
  final int r;
  final int g;
  final int b;
  const ThemeColorToken({
    required this.id,
    required this.themeId,
    required this.token,
    required this.hex,
    required this.r,
    required this.g,
    required this.b,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['theme_id'] = Variable<String>(themeId);
    map['token'] = Variable<String>(token);
    map['hex'] = Variable<String>(hex);
    map['r'] = Variable<int>(r);
    map['g'] = Variable<int>(g);
    map['b'] = Variable<int>(b);
    return map;
  }

  ThemeColorTokensCompanion toCompanion(bool nullToAbsent) {
    return ThemeColorTokensCompanion(
      id: Value(id),
      themeId: Value(themeId),
      token: Value(token),
      hex: Value(hex),
      r: Value(r),
      g: Value(g),
      b: Value(b),
    );
  }

  factory ThemeColorToken.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ThemeColorToken(
      id: serializer.fromJson<int>(json['id']),
      themeId: serializer.fromJson<String>(json['themeId']),
      token: serializer.fromJson<String>(json['token']),
      hex: serializer.fromJson<String>(json['hex']),
      r: serializer.fromJson<int>(json['r']),
      g: serializer.fromJson<int>(json['g']),
      b: serializer.fromJson<int>(json['b']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'themeId': serializer.toJson<String>(themeId),
      'token': serializer.toJson<String>(token),
      'hex': serializer.toJson<String>(hex),
      'r': serializer.toJson<int>(r),
      'g': serializer.toJson<int>(g),
      'b': serializer.toJson<int>(b),
    };
  }

  ThemeColorToken copyWith({
    int? id,
    String? themeId,
    String? token,
    String? hex,
    int? r,
    int? g,
    int? b,
  }) => ThemeColorToken(
    id: id ?? this.id,
    themeId: themeId ?? this.themeId,
    token: token ?? this.token,
    hex: hex ?? this.hex,
    r: r ?? this.r,
    g: g ?? this.g,
    b: b ?? this.b,
  );
  ThemeColorToken copyWithCompanion(ThemeColorTokensCompanion data) {
    return ThemeColorToken(
      id: data.id.present ? data.id.value : this.id,
      themeId: data.themeId.present ? data.themeId.value : this.themeId,
      token: data.token.present ? data.token.value : this.token,
      hex: data.hex.present ? data.hex.value : this.hex,
      r: data.r.present ? data.r.value : this.r,
      g: data.g.present ? data.g.value : this.g,
      b: data.b.present ? data.b.value : this.b,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ThemeColorToken(')
          ..write('id: $id, ')
          ..write('themeId: $themeId, ')
          ..write('token: $token, ')
          ..write('hex: $hex, ')
          ..write('r: $r, ')
          ..write('g: $g, ')
          ..write('b: $b')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, themeId, token, hex, r, g, b);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ThemeColorToken &&
          other.id == this.id &&
          other.themeId == this.themeId &&
          other.token == this.token &&
          other.hex == this.hex &&
          other.r == this.r &&
          other.g == this.g &&
          other.b == this.b);
}

class ThemeColorTokensCompanion extends UpdateCompanion<ThemeColorToken> {
  final Value<int> id;
  final Value<String> themeId;
  final Value<String> token;
  final Value<String> hex;
  final Value<int> r;
  final Value<int> g;
  final Value<int> b;
  const ThemeColorTokensCompanion({
    this.id = const Value.absent(),
    this.themeId = const Value.absent(),
    this.token = const Value.absent(),
    this.hex = const Value.absent(),
    this.r = const Value.absent(),
    this.g = const Value.absent(),
    this.b = const Value.absent(),
  });
  ThemeColorTokensCompanion.insert({
    this.id = const Value.absent(),
    required String themeId,
    required String token,
    required String hex,
    required int r,
    required int g,
    required int b,
  }) : themeId = Value(themeId),
       token = Value(token),
       hex = Value(hex),
       r = Value(r),
       g = Value(g),
       b = Value(b);
  static Insertable<ThemeColorToken> custom({
    Expression<int>? id,
    Expression<String>? themeId,
    Expression<String>? token,
    Expression<String>? hex,
    Expression<int>? r,
    Expression<int>? g,
    Expression<int>? b,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (themeId != null) 'theme_id': themeId,
      if (token != null) 'token': token,
      if (hex != null) 'hex': hex,
      if (r != null) 'r': r,
      if (g != null) 'g': g,
      if (b != null) 'b': b,
    });
  }

  ThemeColorTokensCompanion copyWith({
    Value<int>? id,
    Value<String>? themeId,
    Value<String>? token,
    Value<String>? hex,
    Value<int>? r,
    Value<int>? g,
    Value<int>? b,
  }) {
    return ThemeColorTokensCompanion(
      id: id ?? this.id,
      themeId: themeId ?? this.themeId,
      token: token ?? this.token,
      hex: hex ?? this.hex,
      r: r ?? this.r,
      g: g ?? this.g,
      b: b ?? this.b,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (themeId.present) {
      map['theme_id'] = Variable<String>(themeId.value);
    }
    if (token.present) {
      map['token'] = Variable<String>(token.value);
    }
    if (hex.present) {
      map['hex'] = Variable<String>(hex.value);
    }
    if (r.present) {
      map['r'] = Variable<int>(r.value);
    }
    if (g.present) {
      map['g'] = Variable<int>(g.value);
    }
    if (b.present) {
      map['b'] = Variable<int>(b.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ThemeColorTokensCompanion(')
          ..write('id: $id, ')
          ..write('themeId: $themeId, ')
          ..write('token: $token, ')
          ..write('hex: $hex, ')
          ..write('r: $r, ')
          ..write('g: $g, ')
          ..write('b: $b')
          ..write(')'))
        .toString();
  }
}

class $ColorContrastValidationTable extends ColorContrastValidation
    with TableInfo<$ColorContrastValidationTable, ContrastValidationRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ColorContrastValidationTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _themeIdMeta = const VerificationMeta(
    'themeId',
  );
  @override
  late final GeneratedColumn<String> themeId = GeneratedColumn<String>(
    'theme_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES vision_profile_themes (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _fgTokenMeta = const VerificationMeta(
    'fgToken',
  );
  @override
  late final GeneratedColumn<String> fgToken = GeneratedColumn<String>(
    'fg_token',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _bgTokenMeta = const VerificationMeta(
    'bgToken',
  );
  @override
  late final GeneratedColumn<String> bgToken = GeneratedColumn<String>(
    'bg_token',
    aliasedName,
    false,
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
  static const VerificationMeta _requiredRatioMeta = const VerificationMeta(
    'requiredRatio',
  );
  @override
  late final GeneratedColumn<double> requiredRatio = GeneratedColumn<double>(
    'required',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _passedMeta = const VerificationMeta('passed');
  @override
  late final GeneratedColumn<int> passed = GeneratedColumn<int>(
    'passed',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _checkedAtMeta = const VerificationMeta(
    'checkedAt',
  );
  @override
  late final GeneratedColumn<int> checkedAt = GeneratedColumn<int>(
    'checked_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    themeId,
    fgToken,
    bgToken,
    ratio,
    requiredRatio,
    passed,
    checkedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'color_contrast_validation';
  @override
  VerificationContext validateIntegrity(
    Insertable<ContrastValidationRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('theme_id')) {
      context.handle(
        _themeIdMeta,
        themeId.isAcceptableOrUnknown(data['theme_id']!, _themeIdMeta),
      );
    } else if (isInserting) {
      context.missing(_themeIdMeta);
    }
    if (data.containsKey('fg_token')) {
      context.handle(
        _fgTokenMeta,
        fgToken.isAcceptableOrUnknown(data['fg_token']!, _fgTokenMeta),
      );
    } else if (isInserting) {
      context.missing(_fgTokenMeta);
    }
    if (data.containsKey('bg_token')) {
      context.handle(
        _bgTokenMeta,
        bgToken.isAcceptableOrUnknown(data['bg_token']!, _bgTokenMeta),
      );
    } else if (isInserting) {
      context.missing(_bgTokenMeta);
    }
    if (data.containsKey('ratio')) {
      context.handle(
        _ratioMeta,
        ratio.isAcceptableOrUnknown(data['ratio']!, _ratioMeta),
      );
    } else if (isInserting) {
      context.missing(_ratioMeta);
    }
    if (data.containsKey('required')) {
      context.handle(
        _requiredRatioMeta,
        requiredRatio.isAcceptableOrUnknown(
          data['required']!,
          _requiredRatioMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_requiredRatioMeta);
    }
    if (data.containsKey('passed')) {
      context.handle(
        _passedMeta,
        passed.isAcceptableOrUnknown(data['passed']!, _passedMeta),
      );
    } else if (isInserting) {
      context.missing(_passedMeta);
    }
    if (data.containsKey('checked_at')) {
      context.handle(
        _checkedAtMeta,
        checkedAt.isAcceptableOrUnknown(data['checked_at']!, _checkedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_checkedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ContrastValidationRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ContrastValidationRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      themeId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}theme_id'],
      )!,
      fgToken: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}fg_token'],
      )!,
      bgToken: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}bg_token'],
      )!,
      ratio: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}ratio'],
      )!,
      requiredRatio: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}required'],
      )!,
      passed: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}passed'],
      )!,
      checkedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}checked_at'],
      )!,
    );
  }

  @override
  $ColorContrastValidationTable createAlias(String alias) {
    return $ColorContrastValidationTable(attachedDatabase, alias);
  }
}

class ContrastValidationRow extends DataClass
    implements Insertable<ContrastValidationRow> {
  final int id;
  final String themeId;
  final String fgToken;
  final String bgToken;
  final double ratio;
  final double requiredRatio;
  final int passed;
  final int checkedAt;
  const ContrastValidationRow({
    required this.id,
    required this.themeId,
    required this.fgToken,
    required this.bgToken,
    required this.ratio,
    required this.requiredRatio,
    required this.passed,
    required this.checkedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['theme_id'] = Variable<String>(themeId);
    map['fg_token'] = Variable<String>(fgToken);
    map['bg_token'] = Variable<String>(bgToken);
    map['ratio'] = Variable<double>(ratio);
    map['required'] = Variable<double>(requiredRatio);
    map['passed'] = Variable<int>(passed);
    map['checked_at'] = Variable<int>(checkedAt);
    return map;
  }

  ColorContrastValidationCompanion toCompanion(bool nullToAbsent) {
    return ColorContrastValidationCompanion(
      id: Value(id),
      themeId: Value(themeId),
      fgToken: Value(fgToken),
      bgToken: Value(bgToken),
      ratio: Value(ratio),
      requiredRatio: Value(requiredRatio),
      passed: Value(passed),
      checkedAt: Value(checkedAt),
    );
  }

  factory ContrastValidationRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ContrastValidationRow(
      id: serializer.fromJson<int>(json['id']),
      themeId: serializer.fromJson<String>(json['themeId']),
      fgToken: serializer.fromJson<String>(json['fgToken']),
      bgToken: serializer.fromJson<String>(json['bgToken']),
      ratio: serializer.fromJson<double>(json['ratio']),
      requiredRatio: serializer.fromJson<double>(json['requiredRatio']),
      passed: serializer.fromJson<int>(json['passed']),
      checkedAt: serializer.fromJson<int>(json['checkedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'themeId': serializer.toJson<String>(themeId),
      'fgToken': serializer.toJson<String>(fgToken),
      'bgToken': serializer.toJson<String>(bgToken),
      'ratio': serializer.toJson<double>(ratio),
      'requiredRatio': serializer.toJson<double>(requiredRatio),
      'passed': serializer.toJson<int>(passed),
      'checkedAt': serializer.toJson<int>(checkedAt),
    };
  }

  ContrastValidationRow copyWith({
    int? id,
    String? themeId,
    String? fgToken,
    String? bgToken,
    double? ratio,
    double? requiredRatio,
    int? passed,
    int? checkedAt,
  }) => ContrastValidationRow(
    id: id ?? this.id,
    themeId: themeId ?? this.themeId,
    fgToken: fgToken ?? this.fgToken,
    bgToken: bgToken ?? this.bgToken,
    ratio: ratio ?? this.ratio,
    requiredRatio: requiredRatio ?? this.requiredRatio,
    passed: passed ?? this.passed,
    checkedAt: checkedAt ?? this.checkedAt,
  );
  ContrastValidationRow copyWithCompanion(
    ColorContrastValidationCompanion data,
  ) {
    return ContrastValidationRow(
      id: data.id.present ? data.id.value : this.id,
      themeId: data.themeId.present ? data.themeId.value : this.themeId,
      fgToken: data.fgToken.present ? data.fgToken.value : this.fgToken,
      bgToken: data.bgToken.present ? data.bgToken.value : this.bgToken,
      ratio: data.ratio.present ? data.ratio.value : this.ratio,
      requiredRatio: data.requiredRatio.present
          ? data.requiredRatio.value
          : this.requiredRatio,
      passed: data.passed.present ? data.passed.value : this.passed,
      checkedAt: data.checkedAt.present ? data.checkedAt.value : this.checkedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ContrastValidationRow(')
          ..write('id: $id, ')
          ..write('themeId: $themeId, ')
          ..write('fgToken: $fgToken, ')
          ..write('bgToken: $bgToken, ')
          ..write('ratio: $ratio, ')
          ..write('requiredRatio: $requiredRatio, ')
          ..write('passed: $passed, ')
          ..write('checkedAt: $checkedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    themeId,
    fgToken,
    bgToken,
    ratio,
    requiredRatio,
    passed,
    checkedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ContrastValidationRow &&
          other.id == this.id &&
          other.themeId == this.themeId &&
          other.fgToken == this.fgToken &&
          other.bgToken == this.bgToken &&
          other.ratio == this.ratio &&
          other.requiredRatio == this.requiredRatio &&
          other.passed == this.passed &&
          other.checkedAt == this.checkedAt);
}

class ColorContrastValidationCompanion
    extends UpdateCompanion<ContrastValidationRow> {
  final Value<int> id;
  final Value<String> themeId;
  final Value<String> fgToken;
  final Value<String> bgToken;
  final Value<double> ratio;
  final Value<double> requiredRatio;
  final Value<int> passed;
  final Value<int> checkedAt;
  const ColorContrastValidationCompanion({
    this.id = const Value.absent(),
    this.themeId = const Value.absent(),
    this.fgToken = const Value.absent(),
    this.bgToken = const Value.absent(),
    this.ratio = const Value.absent(),
    this.requiredRatio = const Value.absent(),
    this.passed = const Value.absent(),
    this.checkedAt = const Value.absent(),
  });
  ColorContrastValidationCompanion.insert({
    this.id = const Value.absent(),
    required String themeId,
    required String fgToken,
    required String bgToken,
    required double ratio,
    required double requiredRatio,
    required int passed,
    required int checkedAt,
  }) : themeId = Value(themeId),
       fgToken = Value(fgToken),
       bgToken = Value(bgToken),
       ratio = Value(ratio),
       requiredRatio = Value(requiredRatio),
       passed = Value(passed),
       checkedAt = Value(checkedAt);
  static Insertable<ContrastValidationRow> custom({
    Expression<int>? id,
    Expression<String>? themeId,
    Expression<String>? fgToken,
    Expression<String>? bgToken,
    Expression<double>? ratio,
    Expression<double>? requiredRatio,
    Expression<int>? passed,
    Expression<int>? checkedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (themeId != null) 'theme_id': themeId,
      if (fgToken != null) 'fg_token': fgToken,
      if (bgToken != null) 'bg_token': bgToken,
      if (ratio != null) 'ratio': ratio,
      if (requiredRatio != null) 'required': requiredRatio,
      if (passed != null) 'passed': passed,
      if (checkedAt != null) 'checked_at': checkedAt,
    });
  }

  ColorContrastValidationCompanion copyWith({
    Value<int>? id,
    Value<String>? themeId,
    Value<String>? fgToken,
    Value<String>? bgToken,
    Value<double>? ratio,
    Value<double>? requiredRatio,
    Value<int>? passed,
    Value<int>? checkedAt,
  }) {
    return ColorContrastValidationCompanion(
      id: id ?? this.id,
      themeId: themeId ?? this.themeId,
      fgToken: fgToken ?? this.fgToken,
      bgToken: bgToken ?? this.bgToken,
      ratio: ratio ?? this.ratio,
      requiredRatio: requiredRatio ?? this.requiredRatio,
      passed: passed ?? this.passed,
      checkedAt: checkedAt ?? this.checkedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (themeId.present) {
      map['theme_id'] = Variable<String>(themeId.value);
    }
    if (fgToken.present) {
      map['fg_token'] = Variable<String>(fgToken.value);
    }
    if (bgToken.present) {
      map['bg_token'] = Variable<String>(bgToken.value);
    }
    if (ratio.present) {
      map['ratio'] = Variable<double>(ratio.value);
    }
    if (requiredRatio.present) {
      map['required'] = Variable<double>(requiredRatio.value);
    }
    if (passed.present) {
      map['passed'] = Variable<int>(passed.value);
    }
    if (checkedAt.present) {
      map['checked_at'] = Variable<int>(checkedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ColorContrastValidationCompanion(')
          ..write('id: $id, ')
          ..write('themeId: $themeId, ')
          ..write('fgToken: $fgToken, ')
          ..write('bgToken: $bgToken, ')
          ..write('ratio: $ratio, ')
          ..write('requiredRatio: $requiredRatio, ')
          ..write('passed: $passed, ')
          ..write('checkedAt: $checkedAt')
          ..write(')'))
        .toString();
  }
}

class $ColorReferencesTable extends ColorReferences
    with TableInfo<$ColorReferencesTable, ColorReferenceRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ColorReferencesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _keyMeta = const VerificationMeta('key');
  @override
  late final GeneratedColumn<String> key = GeneratedColumn<String>(
    'key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _nameThMeta = const VerificationMeta('nameTh');
  @override
  late final GeneratedColumn<String> nameTh = GeneratedColumn<String>(
    'name_th',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameEnMeta = const VerificationMeta('nameEn');
  @override
  late final GeneratedColumn<String> nameEn = GeneratedColumn<String>(
    'name_en',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _hexMeta = const VerificationMeta('hex');
  @override
  late final GeneratedColumn<String> hex = GeneratedColumn<String>(
    'hex',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _lMeta = const VerificationMeta('l');
  @override
  late final GeneratedColumn<double> l = GeneratedColumn<double>(
    'l',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _aMeta = const VerificationMeta('a');
  @override
  late final GeneratedColumn<double> a = GeneratedColumn<double>(
    'a',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _bMeta = const VerificationMeta('b');
  @override
  late final GeneratedColumn<double> b = GeneratedColumn<double>(
    'b',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _colorsymCodeMeta = const VerificationMeta(
    'colorsymCode',
  );
  @override
  late final GeneratedColumn<String> colorsymCode = GeneratedColumn<String>(
    'colorsym_code',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _familyMeta = const VerificationMeta('family');
  @override
  late final GeneratedColumn<String> family = GeneratedColumn<String>(
    'family',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    key,
    nameTh,
    nameEn,
    hex,
    l,
    a,
    b,
    colorsymCode,
    family,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'color_references';
  @override
  VerificationContext validateIntegrity(
    Insertable<ColorReferenceRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('key')) {
      context.handle(
        _keyMeta,
        key.isAcceptableOrUnknown(data['key']!, _keyMeta),
      );
    } else if (isInserting) {
      context.missing(_keyMeta);
    }
    if (data.containsKey('name_th')) {
      context.handle(
        _nameThMeta,
        nameTh.isAcceptableOrUnknown(data['name_th']!, _nameThMeta),
      );
    } else if (isInserting) {
      context.missing(_nameThMeta);
    }
    if (data.containsKey('name_en')) {
      context.handle(
        _nameEnMeta,
        nameEn.isAcceptableOrUnknown(data['name_en']!, _nameEnMeta),
      );
    } else if (isInserting) {
      context.missing(_nameEnMeta);
    }
    if (data.containsKey('hex')) {
      context.handle(
        _hexMeta,
        hex.isAcceptableOrUnknown(data['hex']!, _hexMeta),
      );
    } else if (isInserting) {
      context.missing(_hexMeta);
    }
    if (data.containsKey('l')) {
      context.handle(_lMeta, l.isAcceptableOrUnknown(data['l']!, _lMeta));
    } else if (isInserting) {
      context.missing(_lMeta);
    }
    if (data.containsKey('a')) {
      context.handle(_aMeta, a.isAcceptableOrUnknown(data['a']!, _aMeta));
    } else if (isInserting) {
      context.missing(_aMeta);
    }
    if (data.containsKey('b')) {
      context.handle(_bMeta, b.isAcceptableOrUnknown(data['b']!, _bMeta));
    } else if (isInserting) {
      context.missing(_bMeta);
    }
    if (data.containsKey('colorsym_code')) {
      context.handle(
        _colorsymCodeMeta,
        colorsymCode.isAcceptableOrUnknown(
          data['colorsym_code']!,
          _colorsymCodeMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_colorsymCodeMeta);
    }
    if (data.containsKey('family')) {
      context.handle(
        _familyMeta,
        family.isAcceptableOrUnknown(data['family']!, _familyMeta),
      );
    } else if (isInserting) {
      context.missing(_familyMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ColorReferenceRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ColorReferenceRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      key: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}key'],
      )!,
      nameTh: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name_th'],
      )!,
      nameEn: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name_en'],
      )!,
      hex: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}hex'],
      )!,
      l: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}l'],
      )!,
      a: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}a'],
      )!,
      b: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}b'],
      )!,
      colorsymCode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}colorsym_code'],
      )!,
      family: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}family'],
      )!,
    );
  }

  @override
  $ColorReferencesTable createAlias(String alias) {
    return $ColorReferencesTable(attachedDatabase, alias);
  }
}

class ColorReferenceRow extends DataClass
    implements Insertable<ColorReferenceRow> {
  final int id;
  final String key;
  final String nameTh;
  final String nameEn;
  final String hex;
  final double l;
  final double a;
  final double b;
  final String colorsymCode;
  final String family;
  const ColorReferenceRow({
    required this.id,
    required this.key,
    required this.nameTh,
    required this.nameEn,
    required this.hex,
    required this.l,
    required this.a,
    required this.b,
    required this.colorsymCode,
    required this.family,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['key'] = Variable<String>(key);
    map['name_th'] = Variable<String>(nameTh);
    map['name_en'] = Variable<String>(nameEn);
    map['hex'] = Variable<String>(hex);
    map['l'] = Variable<double>(l);
    map['a'] = Variable<double>(a);
    map['b'] = Variable<double>(b);
    map['colorsym_code'] = Variable<String>(colorsymCode);
    map['family'] = Variable<String>(family);
    return map;
  }

  ColorReferencesCompanion toCompanion(bool nullToAbsent) {
    return ColorReferencesCompanion(
      id: Value(id),
      key: Value(key),
      nameTh: Value(nameTh),
      nameEn: Value(nameEn),
      hex: Value(hex),
      l: Value(l),
      a: Value(a),
      b: Value(b),
      colorsymCode: Value(colorsymCode),
      family: Value(family),
    );
  }

  factory ColorReferenceRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ColorReferenceRow(
      id: serializer.fromJson<int>(json['id']),
      key: serializer.fromJson<String>(json['key']),
      nameTh: serializer.fromJson<String>(json['nameTh']),
      nameEn: serializer.fromJson<String>(json['nameEn']),
      hex: serializer.fromJson<String>(json['hex']),
      l: serializer.fromJson<double>(json['l']),
      a: serializer.fromJson<double>(json['a']),
      b: serializer.fromJson<double>(json['b']),
      colorsymCode: serializer.fromJson<String>(json['colorsymCode']),
      family: serializer.fromJson<String>(json['family']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'key': serializer.toJson<String>(key),
      'nameTh': serializer.toJson<String>(nameTh),
      'nameEn': serializer.toJson<String>(nameEn),
      'hex': serializer.toJson<String>(hex),
      'l': serializer.toJson<double>(l),
      'a': serializer.toJson<double>(a),
      'b': serializer.toJson<double>(b),
      'colorsymCode': serializer.toJson<String>(colorsymCode),
      'family': serializer.toJson<String>(family),
    };
  }

  ColorReferenceRow copyWith({
    int? id,
    String? key,
    String? nameTh,
    String? nameEn,
    String? hex,
    double? l,
    double? a,
    double? b,
    String? colorsymCode,
    String? family,
  }) => ColorReferenceRow(
    id: id ?? this.id,
    key: key ?? this.key,
    nameTh: nameTh ?? this.nameTh,
    nameEn: nameEn ?? this.nameEn,
    hex: hex ?? this.hex,
    l: l ?? this.l,
    a: a ?? this.a,
    b: b ?? this.b,
    colorsymCode: colorsymCode ?? this.colorsymCode,
    family: family ?? this.family,
  );
  ColorReferenceRow copyWithCompanion(ColorReferencesCompanion data) {
    return ColorReferenceRow(
      id: data.id.present ? data.id.value : this.id,
      key: data.key.present ? data.key.value : this.key,
      nameTh: data.nameTh.present ? data.nameTh.value : this.nameTh,
      nameEn: data.nameEn.present ? data.nameEn.value : this.nameEn,
      hex: data.hex.present ? data.hex.value : this.hex,
      l: data.l.present ? data.l.value : this.l,
      a: data.a.present ? data.a.value : this.a,
      b: data.b.present ? data.b.value : this.b,
      colorsymCode: data.colorsymCode.present
          ? data.colorsymCode.value
          : this.colorsymCode,
      family: data.family.present ? data.family.value : this.family,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ColorReferenceRow(')
          ..write('id: $id, ')
          ..write('key: $key, ')
          ..write('nameTh: $nameTh, ')
          ..write('nameEn: $nameEn, ')
          ..write('hex: $hex, ')
          ..write('l: $l, ')
          ..write('a: $a, ')
          ..write('b: $b, ')
          ..write('colorsymCode: $colorsymCode, ')
          ..write('family: $family')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, key, nameTh, nameEn, hex, l, a, b, colorsymCode, family);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ColorReferenceRow &&
          other.id == this.id &&
          other.key == this.key &&
          other.nameTh == this.nameTh &&
          other.nameEn == this.nameEn &&
          other.hex == this.hex &&
          other.l == this.l &&
          other.a == this.a &&
          other.b == this.b &&
          other.colorsymCode == this.colorsymCode &&
          other.family == this.family);
}

class ColorReferencesCompanion extends UpdateCompanion<ColorReferenceRow> {
  final Value<int> id;
  final Value<String> key;
  final Value<String> nameTh;
  final Value<String> nameEn;
  final Value<String> hex;
  final Value<double> l;
  final Value<double> a;
  final Value<double> b;
  final Value<String> colorsymCode;
  final Value<String> family;
  const ColorReferencesCompanion({
    this.id = const Value.absent(),
    this.key = const Value.absent(),
    this.nameTh = const Value.absent(),
    this.nameEn = const Value.absent(),
    this.hex = const Value.absent(),
    this.l = const Value.absent(),
    this.a = const Value.absent(),
    this.b = const Value.absent(),
    this.colorsymCode = const Value.absent(),
    this.family = const Value.absent(),
  });
  ColorReferencesCompanion.insert({
    this.id = const Value.absent(),
    required String key,
    required String nameTh,
    required String nameEn,
    required String hex,
    required double l,
    required double a,
    required double b,
    required String colorsymCode,
    required String family,
  }) : key = Value(key),
       nameTh = Value(nameTh),
       nameEn = Value(nameEn),
       hex = Value(hex),
       l = Value(l),
       a = Value(a),
       b = Value(b),
       colorsymCode = Value(colorsymCode),
       family = Value(family);
  static Insertable<ColorReferenceRow> custom({
    Expression<int>? id,
    Expression<String>? key,
    Expression<String>? nameTh,
    Expression<String>? nameEn,
    Expression<String>? hex,
    Expression<double>? l,
    Expression<double>? a,
    Expression<double>? b,
    Expression<String>? colorsymCode,
    Expression<String>? family,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (key != null) 'key': key,
      if (nameTh != null) 'name_th': nameTh,
      if (nameEn != null) 'name_en': nameEn,
      if (hex != null) 'hex': hex,
      if (l != null) 'l': l,
      if (a != null) 'a': a,
      if (b != null) 'b': b,
      if (colorsymCode != null) 'colorsym_code': colorsymCode,
      if (family != null) 'family': family,
    });
  }

  ColorReferencesCompanion copyWith({
    Value<int>? id,
    Value<String>? key,
    Value<String>? nameTh,
    Value<String>? nameEn,
    Value<String>? hex,
    Value<double>? l,
    Value<double>? a,
    Value<double>? b,
    Value<String>? colorsymCode,
    Value<String>? family,
  }) {
    return ColorReferencesCompanion(
      id: id ?? this.id,
      key: key ?? this.key,
      nameTh: nameTh ?? this.nameTh,
      nameEn: nameEn ?? this.nameEn,
      hex: hex ?? this.hex,
      l: l ?? this.l,
      a: a ?? this.a,
      b: b ?? this.b,
      colorsymCode: colorsymCode ?? this.colorsymCode,
      family: family ?? this.family,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (key.present) {
      map['key'] = Variable<String>(key.value);
    }
    if (nameTh.present) {
      map['name_th'] = Variable<String>(nameTh.value);
    }
    if (nameEn.present) {
      map['name_en'] = Variable<String>(nameEn.value);
    }
    if (hex.present) {
      map['hex'] = Variable<String>(hex.value);
    }
    if (l.present) {
      map['l'] = Variable<double>(l.value);
    }
    if (a.present) {
      map['a'] = Variable<double>(a.value);
    }
    if (b.present) {
      map['b'] = Variable<double>(b.value);
    }
    if (colorsymCode.present) {
      map['colorsym_code'] = Variable<String>(colorsymCode.value);
    }
    if (family.present) {
      map['family'] = Variable<String>(family.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ColorReferencesCompanion(')
          ..write('id: $id, ')
          ..write('key: $key, ')
          ..write('nameTh: $nameTh, ')
          ..write('nameEn: $nameEn, ')
          ..write('hex: $hex, ')
          ..write('l: $l, ')
          ..write('a: $a, ')
          ..write('b: $b, ')
          ..write('colorsymCode: $colorsymCode, ')
          ..write('family: $family')
          ..write(')'))
        .toString();
  }
}

class $AnalysisHistoryTable extends AnalysisHistory
    with TableInfo<$AnalysisHistoryTable, AnalysisHistoryRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AnalysisHistoryTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _userIdMeta = const VerificationMeta('userId');
  @override
  late final GeneratedColumn<String> userId = GeneratedColumn<String>(
    'user_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES users (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _featureMeta = const VerificationMeta(
    'feature',
  );
  @override
  late final GeneratedColumn<String> feature = GeneratedColumn<String>(
    'feature',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _imagePathMeta = const VerificationMeta(
    'imagePath',
  );
  @override
  late final GeneratedColumn<String> imagePath = GeneratedColumn<String>(
    'image_path',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _summaryThMeta = const VerificationMeta(
    'summaryTh',
  );
  @override
  late final GeneratedColumn<String> summaryTh = GeneratedColumn<String>(
    'summary_th',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _summaryEnMeta = const VerificationMeta(
    'summaryEn',
  );
  @override
  late final GeneratedColumn<String> summaryEn = GeneratedColumn<String>(
    'summary_en',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    userId,
    feature,
    imagePath,
    summaryTh,
    summaryEn,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'analysis_history';
  @override
  VerificationContext validateIntegrity(
    Insertable<AnalysisHistoryRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('user_id')) {
      context.handle(
        _userIdMeta,
        userId.isAcceptableOrUnknown(data['user_id']!, _userIdMeta),
      );
    } else if (isInserting) {
      context.missing(_userIdMeta);
    }
    if (data.containsKey('feature')) {
      context.handle(
        _featureMeta,
        feature.isAcceptableOrUnknown(data['feature']!, _featureMeta),
      );
    } else if (isInserting) {
      context.missing(_featureMeta);
    }
    if (data.containsKey('image_path')) {
      context.handle(
        _imagePathMeta,
        imagePath.isAcceptableOrUnknown(data['image_path']!, _imagePathMeta),
      );
    }
    if (data.containsKey('summary_th')) {
      context.handle(
        _summaryThMeta,
        summaryTh.isAcceptableOrUnknown(data['summary_th']!, _summaryThMeta),
      );
    } else if (isInserting) {
      context.missing(_summaryThMeta);
    }
    if (data.containsKey('summary_en')) {
      context.handle(
        _summaryEnMeta,
        summaryEn.isAcceptableOrUnknown(data['summary_en']!, _summaryEnMeta),
      );
    } else if (isInserting) {
      context.missing(_summaryEnMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  AnalysisHistoryRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AnalysisHistoryRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      userId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}user_id'],
      )!,
      feature: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}feature'],
      )!,
      imagePath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}image_path'],
      ),
      summaryTh: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}summary_th'],
      )!,
      summaryEn: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}summary_en'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $AnalysisHistoryTable createAlias(String alias) {
    return $AnalysisHistoryTable(attachedDatabase, alias);
  }
}

class AnalysisHistoryRow extends DataClass
    implements Insertable<AnalysisHistoryRow> {
  final int id;
  final String userId;
  final String feature;

  /// null ถ้าผู้ใช้ไม่ได้เลือกบันทึกภาพ
  final String? imagePath;
  final String summaryTh;
  final String summaryEn;
  final int createdAt;
  const AnalysisHistoryRow({
    required this.id,
    required this.userId,
    required this.feature,
    this.imagePath,
    required this.summaryTh,
    required this.summaryEn,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['user_id'] = Variable<String>(userId);
    map['feature'] = Variable<String>(feature);
    if (!nullToAbsent || imagePath != null) {
      map['image_path'] = Variable<String>(imagePath);
    }
    map['summary_th'] = Variable<String>(summaryTh);
    map['summary_en'] = Variable<String>(summaryEn);
    map['created_at'] = Variable<int>(createdAt);
    return map;
  }

  AnalysisHistoryCompanion toCompanion(bool nullToAbsent) {
    return AnalysisHistoryCompanion(
      id: Value(id),
      userId: Value(userId),
      feature: Value(feature),
      imagePath: imagePath == null && nullToAbsent
          ? const Value.absent()
          : Value(imagePath),
      summaryTh: Value(summaryTh),
      summaryEn: Value(summaryEn),
      createdAt: Value(createdAt),
    );
  }

  factory AnalysisHistoryRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AnalysisHistoryRow(
      id: serializer.fromJson<int>(json['id']),
      userId: serializer.fromJson<String>(json['userId']),
      feature: serializer.fromJson<String>(json['feature']),
      imagePath: serializer.fromJson<String?>(json['imagePath']),
      summaryTh: serializer.fromJson<String>(json['summaryTh']),
      summaryEn: serializer.fromJson<String>(json['summaryEn']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'userId': serializer.toJson<String>(userId),
      'feature': serializer.toJson<String>(feature),
      'imagePath': serializer.toJson<String?>(imagePath),
      'summaryTh': serializer.toJson<String>(summaryTh),
      'summaryEn': serializer.toJson<String>(summaryEn),
      'createdAt': serializer.toJson<int>(createdAt),
    };
  }

  AnalysisHistoryRow copyWith({
    int? id,
    String? userId,
    String? feature,
    Value<String?> imagePath = const Value.absent(),
    String? summaryTh,
    String? summaryEn,
    int? createdAt,
  }) => AnalysisHistoryRow(
    id: id ?? this.id,
    userId: userId ?? this.userId,
    feature: feature ?? this.feature,
    imagePath: imagePath.present ? imagePath.value : this.imagePath,
    summaryTh: summaryTh ?? this.summaryTh,
    summaryEn: summaryEn ?? this.summaryEn,
    createdAt: createdAt ?? this.createdAt,
  );
  AnalysisHistoryRow copyWithCompanion(AnalysisHistoryCompanion data) {
    return AnalysisHistoryRow(
      id: data.id.present ? data.id.value : this.id,
      userId: data.userId.present ? data.userId.value : this.userId,
      feature: data.feature.present ? data.feature.value : this.feature,
      imagePath: data.imagePath.present ? data.imagePath.value : this.imagePath,
      summaryTh: data.summaryTh.present ? data.summaryTh.value : this.summaryTh,
      summaryEn: data.summaryEn.present ? data.summaryEn.value : this.summaryEn,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AnalysisHistoryRow(')
          ..write('id: $id, ')
          ..write('userId: $userId, ')
          ..write('feature: $feature, ')
          ..write('imagePath: $imagePath, ')
          ..write('summaryTh: $summaryTh, ')
          ..write('summaryEn: $summaryEn, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    userId,
    feature,
    imagePath,
    summaryTh,
    summaryEn,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AnalysisHistoryRow &&
          other.id == this.id &&
          other.userId == this.userId &&
          other.feature == this.feature &&
          other.imagePath == this.imagePath &&
          other.summaryTh == this.summaryTh &&
          other.summaryEn == this.summaryEn &&
          other.createdAt == this.createdAt);
}

class AnalysisHistoryCompanion extends UpdateCompanion<AnalysisHistoryRow> {
  final Value<int> id;
  final Value<String> userId;
  final Value<String> feature;
  final Value<String?> imagePath;
  final Value<String> summaryTh;
  final Value<String> summaryEn;
  final Value<int> createdAt;
  const AnalysisHistoryCompanion({
    this.id = const Value.absent(),
    this.userId = const Value.absent(),
    this.feature = const Value.absent(),
    this.imagePath = const Value.absent(),
    this.summaryTh = const Value.absent(),
    this.summaryEn = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  AnalysisHistoryCompanion.insert({
    this.id = const Value.absent(),
    required String userId,
    required String feature,
    this.imagePath = const Value.absent(),
    required String summaryTh,
    required String summaryEn,
    required int createdAt,
  }) : userId = Value(userId),
       feature = Value(feature),
       summaryTh = Value(summaryTh),
       summaryEn = Value(summaryEn),
       createdAt = Value(createdAt);
  static Insertable<AnalysisHistoryRow> custom({
    Expression<int>? id,
    Expression<String>? userId,
    Expression<String>? feature,
    Expression<String>? imagePath,
    Expression<String>? summaryTh,
    Expression<String>? summaryEn,
    Expression<int>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (userId != null) 'user_id': userId,
      if (feature != null) 'feature': feature,
      if (imagePath != null) 'image_path': imagePath,
      if (summaryTh != null) 'summary_th': summaryTh,
      if (summaryEn != null) 'summary_en': summaryEn,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  AnalysisHistoryCompanion copyWith({
    Value<int>? id,
    Value<String>? userId,
    Value<String>? feature,
    Value<String?>? imagePath,
    Value<String>? summaryTh,
    Value<String>? summaryEn,
    Value<int>? createdAt,
  }) {
    return AnalysisHistoryCompanion(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      feature: feature ?? this.feature,
      imagePath: imagePath ?? this.imagePath,
      summaryTh: summaryTh ?? this.summaryTh,
      summaryEn: summaryEn ?? this.summaryEn,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (userId.present) {
      map['user_id'] = Variable<String>(userId.value);
    }
    if (feature.present) {
      map['feature'] = Variable<String>(feature.value);
    }
    if (imagePath.present) {
      map['image_path'] = Variable<String>(imagePath.value);
    }
    if (summaryTh.present) {
      map['summary_th'] = Variable<String>(summaryTh.value);
    }
    if (summaryEn.present) {
      map['summary_en'] = Variable<String>(summaryEn.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AnalysisHistoryCompanion(')
          ..write('id: $id, ')
          ..write('userId: $userId, ')
          ..write('feature: $feature, ')
          ..write('imagePath: $imagePath, ')
          ..write('summaryTh: $summaryTh, ')
          ..write('summaryEn: $summaryEn, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

class $ColorAnalysisTable extends ColorAnalysis
    with TableInfo<$ColorAnalysisTable, ColorAnalysisRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ColorAnalysisTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _historyIdMeta = const VerificationMeta(
    'historyId',
  );
  @override
  late final GeneratedColumn<int> historyId = GeneratedColumn<int>(
    'history_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES analysis_history (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _rMeta = const VerificationMeta('r');
  @override
  late final GeneratedColumn<int> r = GeneratedColumn<int>(
    'r',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _gMeta = const VerificationMeta('g');
  @override
  late final GeneratedColumn<int> g = GeneratedColumn<int>(
    'g',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _bMeta = const VerificationMeta('b');
  @override
  late final GeneratedColumn<int> b = GeneratedColumn<int>(
    'b',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _hexMeta = const VerificationMeta('hex');
  @override
  late final GeneratedColumn<String> hex = GeneratedColumn<String>(
    'hex',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _labLMeta = const VerificationMeta('labL');
  @override
  late final GeneratedColumn<double> labL = GeneratedColumn<double>(
    'lab_l',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _labAMeta = const VerificationMeta('labA');
  @override
  late final GeneratedColumn<double> labA = GeneratedColumn<double>(
    'lab_a',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _labBMeta = const VerificationMeta('labB');
  @override
  late final GeneratedColumn<double> labB = GeneratedColumn<double>(
    'lab_b',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _referenceIdMeta = const VerificationMeta(
    'referenceId',
  );
  @override
  late final GeneratedColumn<int> referenceId = GeneratedColumn<int>(
    'reference_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES color_references (id)',
    ),
  );
  static const VerificationMeta _deltaEMeta = const VerificationMeta('deltaE');
  @override
  late final GeneratedColumn<double> deltaE = GeneratedColumn<double>(
    'delta_e',
    aliasedName,
    false,
    type: DriftSqlType.double,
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
  static const VerificationMeta _sourceMeta = const VerificationMeta('source');
  @override
  late final GeneratedColumn<String> source = GeneratedColumn<String>(
    'source',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    historyId,
    r,
    g,
    b,
    hex,
    labL,
    labA,
    labB,
    referenceId,
    deltaE,
    confidence,
    source,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'color_analysis';
  @override
  VerificationContext validateIntegrity(
    Insertable<ColorAnalysisRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('history_id')) {
      context.handle(
        _historyIdMeta,
        historyId.isAcceptableOrUnknown(data['history_id']!, _historyIdMeta),
      );
    }
    if (data.containsKey('r')) {
      context.handle(_rMeta, r.isAcceptableOrUnknown(data['r']!, _rMeta));
    } else if (isInserting) {
      context.missing(_rMeta);
    }
    if (data.containsKey('g')) {
      context.handle(_gMeta, g.isAcceptableOrUnknown(data['g']!, _gMeta));
    } else if (isInserting) {
      context.missing(_gMeta);
    }
    if (data.containsKey('b')) {
      context.handle(_bMeta, b.isAcceptableOrUnknown(data['b']!, _bMeta));
    } else if (isInserting) {
      context.missing(_bMeta);
    }
    if (data.containsKey('hex')) {
      context.handle(
        _hexMeta,
        hex.isAcceptableOrUnknown(data['hex']!, _hexMeta),
      );
    } else if (isInserting) {
      context.missing(_hexMeta);
    }
    if (data.containsKey('lab_l')) {
      context.handle(
        _labLMeta,
        labL.isAcceptableOrUnknown(data['lab_l']!, _labLMeta),
      );
    } else if (isInserting) {
      context.missing(_labLMeta);
    }
    if (data.containsKey('lab_a')) {
      context.handle(
        _labAMeta,
        labA.isAcceptableOrUnknown(data['lab_a']!, _labAMeta),
      );
    } else if (isInserting) {
      context.missing(_labAMeta);
    }
    if (data.containsKey('lab_b')) {
      context.handle(
        _labBMeta,
        labB.isAcceptableOrUnknown(data['lab_b']!, _labBMeta),
      );
    } else if (isInserting) {
      context.missing(_labBMeta);
    }
    if (data.containsKey('reference_id')) {
      context.handle(
        _referenceIdMeta,
        referenceId.isAcceptableOrUnknown(
          data['reference_id']!,
          _referenceIdMeta,
        ),
      );
    }
    if (data.containsKey('delta_e')) {
      context.handle(
        _deltaEMeta,
        deltaE.isAcceptableOrUnknown(data['delta_e']!, _deltaEMeta),
      );
    } else if (isInserting) {
      context.missing(_deltaEMeta);
    }
    if (data.containsKey('confidence')) {
      context.handle(
        _confidenceMeta,
        confidence.isAcceptableOrUnknown(data['confidence']!, _confidenceMeta),
      );
    } else if (isInserting) {
      context.missing(_confidenceMeta);
    }
    if (data.containsKey('source')) {
      context.handle(
        _sourceMeta,
        source.isAcceptableOrUnknown(data['source']!, _sourceMeta),
      );
    } else if (isInserting) {
      context.missing(_sourceMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {historyId};
  @override
  ColorAnalysisRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ColorAnalysisRow(
      historyId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}history_id'],
      )!,
      r: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}r'],
      )!,
      g: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}g'],
      )!,
      b: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}b'],
      )!,
      hex: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}hex'],
      )!,
      labL: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}lab_l'],
      )!,
      labA: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}lab_a'],
      )!,
      labB: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}lab_b'],
      )!,
      referenceId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}reference_id'],
      ),
      deltaE: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}delta_e'],
      )!,
      confidence: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}confidence'],
      )!,
      source: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source'],
      )!,
    );
  }

  @override
  $ColorAnalysisTable createAlias(String alias) {
    return $ColorAnalysisTable(attachedDatabase, alias);
  }
}

class ColorAnalysisRow extends DataClass
    implements Insertable<ColorAnalysisRow> {
  final int historyId;
  final int r;
  final int g;
  final int b;
  final String hex;
  final double labL;
  final double labA;
  final double labB;
  final int? referenceId;
  final double deltaE;
  final double confidence;
  final String source;
  const ColorAnalysisRow({
    required this.historyId,
    required this.r,
    required this.g,
    required this.b,
    required this.hex,
    required this.labL,
    required this.labA,
    required this.labB,
    this.referenceId,
    required this.deltaE,
    required this.confidence,
    required this.source,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['history_id'] = Variable<int>(historyId);
    map['r'] = Variable<int>(r);
    map['g'] = Variable<int>(g);
    map['b'] = Variable<int>(b);
    map['hex'] = Variable<String>(hex);
    map['lab_l'] = Variable<double>(labL);
    map['lab_a'] = Variable<double>(labA);
    map['lab_b'] = Variable<double>(labB);
    if (!nullToAbsent || referenceId != null) {
      map['reference_id'] = Variable<int>(referenceId);
    }
    map['delta_e'] = Variable<double>(deltaE);
    map['confidence'] = Variable<double>(confidence);
    map['source'] = Variable<String>(source);
    return map;
  }

  ColorAnalysisCompanion toCompanion(bool nullToAbsent) {
    return ColorAnalysisCompanion(
      historyId: Value(historyId),
      r: Value(r),
      g: Value(g),
      b: Value(b),
      hex: Value(hex),
      labL: Value(labL),
      labA: Value(labA),
      labB: Value(labB),
      referenceId: referenceId == null && nullToAbsent
          ? const Value.absent()
          : Value(referenceId),
      deltaE: Value(deltaE),
      confidence: Value(confidence),
      source: Value(source),
    );
  }

  factory ColorAnalysisRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ColorAnalysisRow(
      historyId: serializer.fromJson<int>(json['historyId']),
      r: serializer.fromJson<int>(json['r']),
      g: serializer.fromJson<int>(json['g']),
      b: serializer.fromJson<int>(json['b']),
      hex: serializer.fromJson<String>(json['hex']),
      labL: serializer.fromJson<double>(json['labL']),
      labA: serializer.fromJson<double>(json['labA']),
      labB: serializer.fromJson<double>(json['labB']),
      referenceId: serializer.fromJson<int?>(json['referenceId']),
      deltaE: serializer.fromJson<double>(json['deltaE']),
      confidence: serializer.fromJson<double>(json['confidence']),
      source: serializer.fromJson<String>(json['source']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'historyId': serializer.toJson<int>(historyId),
      'r': serializer.toJson<int>(r),
      'g': serializer.toJson<int>(g),
      'b': serializer.toJson<int>(b),
      'hex': serializer.toJson<String>(hex),
      'labL': serializer.toJson<double>(labL),
      'labA': serializer.toJson<double>(labA),
      'labB': serializer.toJson<double>(labB),
      'referenceId': serializer.toJson<int?>(referenceId),
      'deltaE': serializer.toJson<double>(deltaE),
      'confidence': serializer.toJson<double>(confidence),
      'source': serializer.toJson<String>(source),
    };
  }

  ColorAnalysisRow copyWith({
    int? historyId,
    int? r,
    int? g,
    int? b,
    String? hex,
    double? labL,
    double? labA,
    double? labB,
    Value<int?> referenceId = const Value.absent(),
    double? deltaE,
    double? confidence,
    String? source,
  }) => ColorAnalysisRow(
    historyId: historyId ?? this.historyId,
    r: r ?? this.r,
    g: g ?? this.g,
    b: b ?? this.b,
    hex: hex ?? this.hex,
    labL: labL ?? this.labL,
    labA: labA ?? this.labA,
    labB: labB ?? this.labB,
    referenceId: referenceId.present ? referenceId.value : this.referenceId,
    deltaE: deltaE ?? this.deltaE,
    confidence: confidence ?? this.confidence,
    source: source ?? this.source,
  );
  ColorAnalysisRow copyWithCompanion(ColorAnalysisCompanion data) {
    return ColorAnalysisRow(
      historyId: data.historyId.present ? data.historyId.value : this.historyId,
      r: data.r.present ? data.r.value : this.r,
      g: data.g.present ? data.g.value : this.g,
      b: data.b.present ? data.b.value : this.b,
      hex: data.hex.present ? data.hex.value : this.hex,
      labL: data.labL.present ? data.labL.value : this.labL,
      labA: data.labA.present ? data.labA.value : this.labA,
      labB: data.labB.present ? data.labB.value : this.labB,
      referenceId: data.referenceId.present
          ? data.referenceId.value
          : this.referenceId,
      deltaE: data.deltaE.present ? data.deltaE.value : this.deltaE,
      confidence: data.confidence.present
          ? data.confidence.value
          : this.confidence,
      source: data.source.present ? data.source.value : this.source,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ColorAnalysisRow(')
          ..write('historyId: $historyId, ')
          ..write('r: $r, ')
          ..write('g: $g, ')
          ..write('b: $b, ')
          ..write('hex: $hex, ')
          ..write('labL: $labL, ')
          ..write('labA: $labA, ')
          ..write('labB: $labB, ')
          ..write('referenceId: $referenceId, ')
          ..write('deltaE: $deltaE, ')
          ..write('confidence: $confidence, ')
          ..write('source: $source')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    historyId,
    r,
    g,
    b,
    hex,
    labL,
    labA,
    labB,
    referenceId,
    deltaE,
    confidence,
    source,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ColorAnalysisRow &&
          other.historyId == this.historyId &&
          other.r == this.r &&
          other.g == this.g &&
          other.b == this.b &&
          other.hex == this.hex &&
          other.labL == this.labL &&
          other.labA == this.labA &&
          other.labB == this.labB &&
          other.referenceId == this.referenceId &&
          other.deltaE == this.deltaE &&
          other.confidence == this.confidence &&
          other.source == this.source);
}

class ColorAnalysisCompanion extends UpdateCompanion<ColorAnalysisRow> {
  final Value<int> historyId;
  final Value<int> r;
  final Value<int> g;
  final Value<int> b;
  final Value<String> hex;
  final Value<double> labL;
  final Value<double> labA;
  final Value<double> labB;
  final Value<int?> referenceId;
  final Value<double> deltaE;
  final Value<double> confidence;
  final Value<String> source;
  const ColorAnalysisCompanion({
    this.historyId = const Value.absent(),
    this.r = const Value.absent(),
    this.g = const Value.absent(),
    this.b = const Value.absent(),
    this.hex = const Value.absent(),
    this.labL = const Value.absent(),
    this.labA = const Value.absent(),
    this.labB = const Value.absent(),
    this.referenceId = const Value.absent(),
    this.deltaE = const Value.absent(),
    this.confidence = const Value.absent(),
    this.source = const Value.absent(),
  });
  ColorAnalysisCompanion.insert({
    this.historyId = const Value.absent(),
    required int r,
    required int g,
    required int b,
    required String hex,
    required double labL,
    required double labA,
    required double labB,
    this.referenceId = const Value.absent(),
    required double deltaE,
    required double confidence,
    required String source,
  }) : r = Value(r),
       g = Value(g),
       b = Value(b),
       hex = Value(hex),
       labL = Value(labL),
       labA = Value(labA),
       labB = Value(labB),
       deltaE = Value(deltaE),
       confidence = Value(confidence),
       source = Value(source);
  static Insertable<ColorAnalysisRow> custom({
    Expression<int>? historyId,
    Expression<int>? r,
    Expression<int>? g,
    Expression<int>? b,
    Expression<String>? hex,
    Expression<double>? labL,
    Expression<double>? labA,
    Expression<double>? labB,
    Expression<int>? referenceId,
    Expression<double>? deltaE,
    Expression<double>? confidence,
    Expression<String>? source,
  }) {
    return RawValuesInsertable({
      if (historyId != null) 'history_id': historyId,
      if (r != null) 'r': r,
      if (g != null) 'g': g,
      if (b != null) 'b': b,
      if (hex != null) 'hex': hex,
      if (labL != null) 'lab_l': labL,
      if (labA != null) 'lab_a': labA,
      if (labB != null) 'lab_b': labB,
      if (referenceId != null) 'reference_id': referenceId,
      if (deltaE != null) 'delta_e': deltaE,
      if (confidence != null) 'confidence': confidence,
      if (source != null) 'source': source,
    });
  }

  ColorAnalysisCompanion copyWith({
    Value<int>? historyId,
    Value<int>? r,
    Value<int>? g,
    Value<int>? b,
    Value<String>? hex,
    Value<double>? labL,
    Value<double>? labA,
    Value<double>? labB,
    Value<int?>? referenceId,
    Value<double>? deltaE,
    Value<double>? confidence,
    Value<String>? source,
  }) {
    return ColorAnalysisCompanion(
      historyId: historyId ?? this.historyId,
      r: r ?? this.r,
      g: g ?? this.g,
      b: b ?? this.b,
      hex: hex ?? this.hex,
      labL: labL ?? this.labL,
      labA: labA ?? this.labA,
      labB: labB ?? this.labB,
      referenceId: referenceId ?? this.referenceId,
      deltaE: deltaE ?? this.deltaE,
      confidence: confidence ?? this.confidence,
      source: source ?? this.source,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (historyId.present) {
      map['history_id'] = Variable<int>(historyId.value);
    }
    if (r.present) {
      map['r'] = Variable<int>(r.value);
    }
    if (g.present) {
      map['g'] = Variable<int>(g.value);
    }
    if (b.present) {
      map['b'] = Variable<int>(b.value);
    }
    if (hex.present) {
      map['hex'] = Variable<String>(hex.value);
    }
    if (labL.present) {
      map['lab_l'] = Variable<double>(labL.value);
    }
    if (labA.present) {
      map['lab_a'] = Variable<double>(labA.value);
    }
    if (labB.present) {
      map['lab_b'] = Variable<double>(labB.value);
    }
    if (referenceId.present) {
      map['reference_id'] = Variable<int>(referenceId.value);
    }
    if (deltaE.present) {
      map['delta_e'] = Variable<double>(deltaE.value);
    }
    if (confidence.present) {
      map['confidence'] = Variable<double>(confidence.value);
    }
    if (source.present) {
      map['source'] = Variable<String>(source.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ColorAnalysisCompanion(')
          ..write('historyId: $historyId, ')
          ..write('r: $r, ')
          ..write('g: $g, ')
          ..write('b: $b, ')
          ..write('hex: $hex, ')
          ..write('labL: $labL, ')
          ..write('labA: $labA, ')
          ..write('labB: $labB, ')
          ..write('referenceId: $referenceId, ')
          ..write('deltaE: $deltaE, ')
          ..write('confidence: $confidence, ')
          ..write('source: $source')
          ..write(')'))
        .toString();
  }
}

class $FoodAnalysisTable extends FoodAnalysis
    with TableInfo<$FoodAnalysisTable, FoodAnalysisRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $FoodAnalysisTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _historyIdMeta = const VerificationMeta(
    'historyId',
  );
  @override
  late final GeneratedColumn<int> historyId = GeneratedColumn<int>(
    'history_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES analysis_history (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _foodTypeMeta = const VerificationMeta(
    'foodType',
  );
  @override
  late final GeneratedColumn<String> foodType = GeneratedColumn<String>(
    'food_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _stageMeta = const VerificationMeta('stage');
  @override
  late final GeneratedColumn<String> stage = GeneratedColumn<String>(
    'stage',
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
  static const VerificationMeta _explanationMeta = const VerificationMeta(
    'explanation',
  );
  @override
  late final GeneratedColumn<String> explanation = GeneratedColumn<String>(
    'explanation',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sourceMeta = const VerificationMeta('source');
  @override
  late final GeneratedColumn<String> source = GeneratedColumn<String>(
    'source',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    historyId,
    foodType,
    stage,
    confidence,
    explanation,
    source,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'food_analysis';
  @override
  VerificationContext validateIntegrity(
    Insertable<FoodAnalysisRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('history_id')) {
      context.handle(
        _historyIdMeta,
        historyId.isAcceptableOrUnknown(data['history_id']!, _historyIdMeta),
      );
    }
    if (data.containsKey('food_type')) {
      context.handle(
        _foodTypeMeta,
        foodType.isAcceptableOrUnknown(data['food_type']!, _foodTypeMeta),
      );
    } else if (isInserting) {
      context.missing(_foodTypeMeta);
    }
    if (data.containsKey('stage')) {
      context.handle(
        _stageMeta,
        stage.isAcceptableOrUnknown(data['stage']!, _stageMeta),
      );
    } else if (isInserting) {
      context.missing(_stageMeta);
    }
    if (data.containsKey('confidence')) {
      context.handle(
        _confidenceMeta,
        confidence.isAcceptableOrUnknown(data['confidence']!, _confidenceMeta),
      );
    } else if (isInserting) {
      context.missing(_confidenceMeta);
    }
    if (data.containsKey('explanation')) {
      context.handle(
        _explanationMeta,
        explanation.isAcceptableOrUnknown(
          data['explanation']!,
          _explanationMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_explanationMeta);
    }
    if (data.containsKey('source')) {
      context.handle(
        _sourceMeta,
        source.isAcceptableOrUnknown(data['source']!, _sourceMeta),
      );
    } else if (isInserting) {
      context.missing(_sourceMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {historyId};
  @override
  FoodAnalysisRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return FoodAnalysisRow(
      historyId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}history_id'],
      )!,
      foodType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}food_type'],
      )!,
      stage: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}stage'],
      )!,
      confidence: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}confidence'],
      )!,
      explanation: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}explanation'],
      )!,
      source: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source'],
      )!,
    );
  }

  @override
  $FoodAnalysisTable createAlias(String alias) {
    return $FoodAnalysisTable(attachedDatabase, alias);
  }
}

class FoodAnalysisRow extends DataClass implements Insertable<FoodAnalysisRow> {
  final int historyId;
  final String foodType;
  final String stage;
  final double confidence;
  final String explanation;
  final String source;
  const FoodAnalysisRow({
    required this.historyId,
    required this.foodType,
    required this.stage,
    required this.confidence,
    required this.explanation,
    required this.source,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['history_id'] = Variable<int>(historyId);
    map['food_type'] = Variable<String>(foodType);
    map['stage'] = Variable<String>(stage);
    map['confidence'] = Variable<double>(confidence);
    map['explanation'] = Variable<String>(explanation);
    map['source'] = Variable<String>(source);
    return map;
  }

  FoodAnalysisCompanion toCompanion(bool nullToAbsent) {
    return FoodAnalysisCompanion(
      historyId: Value(historyId),
      foodType: Value(foodType),
      stage: Value(stage),
      confidence: Value(confidence),
      explanation: Value(explanation),
      source: Value(source),
    );
  }

  factory FoodAnalysisRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return FoodAnalysisRow(
      historyId: serializer.fromJson<int>(json['historyId']),
      foodType: serializer.fromJson<String>(json['foodType']),
      stage: serializer.fromJson<String>(json['stage']),
      confidence: serializer.fromJson<double>(json['confidence']),
      explanation: serializer.fromJson<String>(json['explanation']),
      source: serializer.fromJson<String>(json['source']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'historyId': serializer.toJson<int>(historyId),
      'foodType': serializer.toJson<String>(foodType),
      'stage': serializer.toJson<String>(stage),
      'confidence': serializer.toJson<double>(confidence),
      'explanation': serializer.toJson<String>(explanation),
      'source': serializer.toJson<String>(source),
    };
  }

  FoodAnalysisRow copyWith({
    int? historyId,
    String? foodType,
    String? stage,
    double? confidence,
    String? explanation,
    String? source,
  }) => FoodAnalysisRow(
    historyId: historyId ?? this.historyId,
    foodType: foodType ?? this.foodType,
    stage: stage ?? this.stage,
    confidence: confidence ?? this.confidence,
    explanation: explanation ?? this.explanation,
    source: source ?? this.source,
  );
  FoodAnalysisRow copyWithCompanion(FoodAnalysisCompanion data) {
    return FoodAnalysisRow(
      historyId: data.historyId.present ? data.historyId.value : this.historyId,
      foodType: data.foodType.present ? data.foodType.value : this.foodType,
      stage: data.stage.present ? data.stage.value : this.stage,
      confidence: data.confidence.present
          ? data.confidence.value
          : this.confidence,
      explanation: data.explanation.present
          ? data.explanation.value
          : this.explanation,
      source: data.source.present ? data.source.value : this.source,
    );
  }

  @override
  String toString() {
    return (StringBuffer('FoodAnalysisRow(')
          ..write('historyId: $historyId, ')
          ..write('foodType: $foodType, ')
          ..write('stage: $stage, ')
          ..write('confidence: $confidence, ')
          ..write('explanation: $explanation, ')
          ..write('source: $source')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(historyId, foodType, stage, confidence, explanation, source);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is FoodAnalysisRow &&
          other.historyId == this.historyId &&
          other.foodType == this.foodType &&
          other.stage == this.stage &&
          other.confidence == this.confidence &&
          other.explanation == this.explanation &&
          other.source == this.source);
}

class FoodAnalysisCompanion extends UpdateCompanion<FoodAnalysisRow> {
  final Value<int> historyId;
  final Value<String> foodType;
  final Value<String> stage;
  final Value<double> confidence;
  final Value<String> explanation;
  final Value<String> source;
  const FoodAnalysisCompanion({
    this.historyId = const Value.absent(),
    this.foodType = const Value.absent(),
    this.stage = const Value.absent(),
    this.confidence = const Value.absent(),
    this.explanation = const Value.absent(),
    this.source = const Value.absent(),
  });
  FoodAnalysisCompanion.insert({
    this.historyId = const Value.absent(),
    required String foodType,
    required String stage,
    required double confidence,
    required String explanation,
    required String source,
  }) : foodType = Value(foodType),
       stage = Value(stage),
       confidence = Value(confidence),
       explanation = Value(explanation),
       source = Value(source);
  static Insertable<FoodAnalysisRow> custom({
    Expression<int>? historyId,
    Expression<String>? foodType,
    Expression<String>? stage,
    Expression<double>? confidence,
    Expression<String>? explanation,
    Expression<String>? source,
  }) {
    return RawValuesInsertable({
      if (historyId != null) 'history_id': historyId,
      if (foodType != null) 'food_type': foodType,
      if (stage != null) 'stage': stage,
      if (confidence != null) 'confidence': confidence,
      if (explanation != null) 'explanation': explanation,
      if (source != null) 'source': source,
    });
  }

  FoodAnalysisCompanion copyWith({
    Value<int>? historyId,
    Value<String>? foodType,
    Value<String>? stage,
    Value<double>? confidence,
    Value<String>? explanation,
    Value<String>? source,
  }) {
    return FoodAnalysisCompanion(
      historyId: historyId ?? this.historyId,
      foodType: foodType ?? this.foodType,
      stage: stage ?? this.stage,
      confidence: confidence ?? this.confidence,
      explanation: explanation ?? this.explanation,
      source: source ?? this.source,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (historyId.present) {
      map['history_id'] = Variable<int>(historyId.value);
    }
    if (foodType.present) {
      map['food_type'] = Variable<String>(foodType.value);
    }
    if (stage.present) {
      map['stage'] = Variable<String>(stage.value);
    }
    if (confidence.present) {
      map['confidence'] = Variable<double>(confidence.value);
    }
    if (explanation.present) {
      map['explanation'] = Variable<String>(explanation.value);
    }
    if (source.present) {
      map['source'] = Variable<String>(source.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('FoodAnalysisCompanion(')
          ..write('historyId: $historyId, ')
          ..write('foodType: $foodType, ')
          ..write('stage: $stage, ')
          ..write('confidence: $confidence, ')
          ..write('explanation: $explanation, ')
          ..write('source: $source')
          ..write(')'))
        .toString();
  }
}

class $FashionAnalysisTable extends FashionAnalysis
    with TableInfo<$FashionAnalysisTable, FashionAnalysisRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $FashionAnalysisTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _historyIdMeta = const VerificationMeta(
    'historyId',
  );
  @override
  late final GeneratedColumn<int> historyId = GeneratedColumn<int>(
    'history_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES analysis_history (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _mainHexMeta = const VerificationMeta(
    'mainHex',
  );
  @override
  late final GeneratedColumn<String> mainHex = GeneratedColumn<String>(
    'main_hex',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _mainNameMeta = const VerificationMeta(
    'mainName',
  );
  @override
  late final GeneratedColumn<String> mainName = GeneratedColumn<String>(
    'main_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _suggestionsJsonMeta = const VerificationMeta(
    'suggestionsJson',
  );
  @override
  late final GeneratedColumn<String> suggestionsJson = GeneratedColumn<String>(
    'suggestions_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _harmonyRuleMeta = const VerificationMeta(
    'harmonyRule',
  );
  @override
  late final GeneratedColumn<String> harmonyRule = GeneratedColumn<String>(
    'harmony_rule',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    historyId,
    mainHex,
    mainName,
    suggestionsJson,
    harmonyRule,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'fashion_analysis';
  @override
  VerificationContext validateIntegrity(
    Insertable<FashionAnalysisRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('history_id')) {
      context.handle(
        _historyIdMeta,
        historyId.isAcceptableOrUnknown(data['history_id']!, _historyIdMeta),
      );
    }
    if (data.containsKey('main_hex')) {
      context.handle(
        _mainHexMeta,
        mainHex.isAcceptableOrUnknown(data['main_hex']!, _mainHexMeta),
      );
    } else if (isInserting) {
      context.missing(_mainHexMeta);
    }
    if (data.containsKey('main_name')) {
      context.handle(
        _mainNameMeta,
        mainName.isAcceptableOrUnknown(data['main_name']!, _mainNameMeta),
      );
    } else if (isInserting) {
      context.missing(_mainNameMeta);
    }
    if (data.containsKey('suggestions_json')) {
      context.handle(
        _suggestionsJsonMeta,
        suggestionsJson.isAcceptableOrUnknown(
          data['suggestions_json']!,
          _suggestionsJsonMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_suggestionsJsonMeta);
    }
    if (data.containsKey('harmony_rule')) {
      context.handle(
        _harmonyRuleMeta,
        harmonyRule.isAcceptableOrUnknown(
          data['harmony_rule']!,
          _harmonyRuleMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_harmonyRuleMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {historyId};
  @override
  FashionAnalysisRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return FashionAnalysisRow(
      historyId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}history_id'],
      )!,
      mainHex: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}main_hex'],
      )!,
      mainName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}main_name'],
      )!,
      suggestionsJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}suggestions_json'],
      )!,
      harmonyRule: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}harmony_rule'],
      )!,
    );
  }

  @override
  $FashionAnalysisTable createAlias(String alias) {
    return $FashionAnalysisTable(attachedDatabase, alias);
  }
}

class FashionAnalysisRow extends DataClass
    implements Insertable<FashionAnalysisRow> {
  final int historyId;
  final String mainHex;
  final String mainName;
  final String suggestionsJson;
  final String harmonyRule;
  const FashionAnalysisRow({
    required this.historyId,
    required this.mainHex,
    required this.mainName,
    required this.suggestionsJson,
    required this.harmonyRule,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['history_id'] = Variable<int>(historyId);
    map['main_hex'] = Variable<String>(mainHex);
    map['main_name'] = Variable<String>(mainName);
    map['suggestions_json'] = Variable<String>(suggestionsJson);
    map['harmony_rule'] = Variable<String>(harmonyRule);
    return map;
  }

  FashionAnalysisCompanion toCompanion(bool nullToAbsent) {
    return FashionAnalysisCompanion(
      historyId: Value(historyId),
      mainHex: Value(mainHex),
      mainName: Value(mainName),
      suggestionsJson: Value(suggestionsJson),
      harmonyRule: Value(harmonyRule),
    );
  }

  factory FashionAnalysisRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return FashionAnalysisRow(
      historyId: serializer.fromJson<int>(json['historyId']),
      mainHex: serializer.fromJson<String>(json['mainHex']),
      mainName: serializer.fromJson<String>(json['mainName']),
      suggestionsJson: serializer.fromJson<String>(json['suggestionsJson']),
      harmonyRule: serializer.fromJson<String>(json['harmonyRule']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'historyId': serializer.toJson<int>(historyId),
      'mainHex': serializer.toJson<String>(mainHex),
      'mainName': serializer.toJson<String>(mainName),
      'suggestionsJson': serializer.toJson<String>(suggestionsJson),
      'harmonyRule': serializer.toJson<String>(harmonyRule),
    };
  }

  FashionAnalysisRow copyWith({
    int? historyId,
    String? mainHex,
    String? mainName,
    String? suggestionsJson,
    String? harmonyRule,
  }) => FashionAnalysisRow(
    historyId: historyId ?? this.historyId,
    mainHex: mainHex ?? this.mainHex,
    mainName: mainName ?? this.mainName,
    suggestionsJson: suggestionsJson ?? this.suggestionsJson,
    harmonyRule: harmonyRule ?? this.harmonyRule,
  );
  FashionAnalysisRow copyWithCompanion(FashionAnalysisCompanion data) {
    return FashionAnalysisRow(
      historyId: data.historyId.present ? data.historyId.value : this.historyId,
      mainHex: data.mainHex.present ? data.mainHex.value : this.mainHex,
      mainName: data.mainName.present ? data.mainName.value : this.mainName,
      suggestionsJson: data.suggestionsJson.present
          ? data.suggestionsJson.value
          : this.suggestionsJson,
      harmonyRule: data.harmonyRule.present
          ? data.harmonyRule.value
          : this.harmonyRule,
    );
  }

  @override
  String toString() {
    return (StringBuffer('FashionAnalysisRow(')
          ..write('historyId: $historyId, ')
          ..write('mainHex: $mainHex, ')
          ..write('mainName: $mainName, ')
          ..write('suggestionsJson: $suggestionsJson, ')
          ..write('harmonyRule: $harmonyRule')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(historyId, mainHex, mainName, suggestionsJson, harmonyRule);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is FashionAnalysisRow &&
          other.historyId == this.historyId &&
          other.mainHex == this.mainHex &&
          other.mainName == this.mainName &&
          other.suggestionsJson == this.suggestionsJson &&
          other.harmonyRule == this.harmonyRule);
}

class FashionAnalysisCompanion extends UpdateCompanion<FashionAnalysisRow> {
  final Value<int> historyId;
  final Value<String> mainHex;
  final Value<String> mainName;
  final Value<String> suggestionsJson;
  final Value<String> harmonyRule;
  const FashionAnalysisCompanion({
    this.historyId = const Value.absent(),
    this.mainHex = const Value.absent(),
    this.mainName = const Value.absent(),
    this.suggestionsJson = const Value.absent(),
    this.harmonyRule = const Value.absent(),
  });
  FashionAnalysisCompanion.insert({
    this.historyId = const Value.absent(),
    required String mainHex,
    required String mainName,
    required String suggestionsJson,
    required String harmonyRule,
  }) : mainHex = Value(mainHex),
       mainName = Value(mainName),
       suggestionsJson = Value(suggestionsJson),
       harmonyRule = Value(harmonyRule);
  static Insertable<FashionAnalysisRow> custom({
    Expression<int>? historyId,
    Expression<String>? mainHex,
    Expression<String>? mainName,
    Expression<String>? suggestionsJson,
    Expression<String>? harmonyRule,
  }) {
    return RawValuesInsertable({
      if (historyId != null) 'history_id': historyId,
      if (mainHex != null) 'main_hex': mainHex,
      if (mainName != null) 'main_name': mainName,
      if (suggestionsJson != null) 'suggestions_json': suggestionsJson,
      if (harmonyRule != null) 'harmony_rule': harmonyRule,
    });
  }

  FashionAnalysisCompanion copyWith({
    Value<int>? historyId,
    Value<String>? mainHex,
    Value<String>? mainName,
    Value<String>? suggestionsJson,
    Value<String>? harmonyRule,
  }) {
    return FashionAnalysisCompanion(
      historyId: historyId ?? this.historyId,
      mainHex: mainHex ?? this.mainHex,
      mainName: mainName ?? this.mainName,
      suggestionsJson: suggestionsJson ?? this.suggestionsJson,
      harmonyRule: harmonyRule ?? this.harmonyRule,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (historyId.present) {
      map['history_id'] = Variable<int>(historyId.value);
    }
    if (mainHex.present) {
      map['main_hex'] = Variable<String>(mainHex.value);
    }
    if (mainName.present) {
      map['main_name'] = Variable<String>(mainName.value);
    }
    if (suggestionsJson.present) {
      map['suggestions_json'] = Variable<String>(suggestionsJson.value);
    }
    if (harmonyRule.present) {
      map['harmony_rule'] = Variable<String>(harmonyRule.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('FashionAnalysisCompanion(')
          ..write('historyId: $historyId, ')
          ..write('mainHex: $mainHex, ')
          ..write('mainName: $mainName, ')
          ..write('suggestionsJson: $suggestionsJson, ')
          ..write('harmonyRule: $harmonyRule')
          ..write(')'))
        .toString();
  }
}

class $TrafficAnalysisTable extends TrafficAnalysis
    with TableInfo<$TrafficAnalysisTable, TrafficAnalysisRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TrafficAnalysisTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _historyIdMeta = const VerificationMeta(
    'historyId',
  );
  @override
  late final GeneratedColumn<int> historyId = GeneratedColumn<int>(
    'history_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES analysis_history (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _signalMeta = const VerificationMeta('signal');
  @override
  late final GeneratedColumn<String> signal = GeneratedColumn<String>(
    'signal',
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
  static const VerificationMeta _sourceMeta = const VerificationMeta('source');
  @override
  late final GeneratedColumn<String> source = GeneratedColumn<String>(
    'source',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [historyId, signal, confidence, source];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'traffic_analysis';
  @override
  VerificationContext validateIntegrity(
    Insertable<TrafficAnalysisRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('history_id')) {
      context.handle(
        _historyIdMeta,
        historyId.isAcceptableOrUnknown(data['history_id']!, _historyIdMeta),
      );
    }
    if (data.containsKey('signal')) {
      context.handle(
        _signalMeta,
        signal.isAcceptableOrUnknown(data['signal']!, _signalMeta),
      );
    } else if (isInserting) {
      context.missing(_signalMeta);
    }
    if (data.containsKey('confidence')) {
      context.handle(
        _confidenceMeta,
        confidence.isAcceptableOrUnknown(data['confidence']!, _confidenceMeta),
      );
    } else if (isInserting) {
      context.missing(_confidenceMeta);
    }
    if (data.containsKey('source')) {
      context.handle(
        _sourceMeta,
        source.isAcceptableOrUnknown(data['source']!, _sourceMeta),
      );
    } else if (isInserting) {
      context.missing(_sourceMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {historyId};
  @override
  TrafficAnalysisRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TrafficAnalysisRow(
      historyId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}history_id'],
      )!,
      signal: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}signal'],
      )!,
      confidence: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}confidence'],
      )!,
      source: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source'],
      )!,
    );
  }

  @override
  $TrafficAnalysisTable createAlias(String alias) {
    return $TrafficAnalysisTable(attachedDatabase, alias);
  }
}

class TrafficAnalysisRow extends DataClass
    implements Insertable<TrafficAnalysisRow> {
  final int historyId;

  /// red / yellow / green / unknown
  final String signal;
  final double confidence;
  final String source;
  const TrafficAnalysisRow({
    required this.historyId,
    required this.signal,
    required this.confidence,
    required this.source,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['history_id'] = Variable<int>(historyId);
    map['signal'] = Variable<String>(signal);
    map['confidence'] = Variable<double>(confidence);
    map['source'] = Variable<String>(source);
    return map;
  }

  TrafficAnalysisCompanion toCompanion(bool nullToAbsent) {
    return TrafficAnalysisCompanion(
      historyId: Value(historyId),
      signal: Value(signal),
      confidence: Value(confidence),
      source: Value(source),
    );
  }

  factory TrafficAnalysisRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TrafficAnalysisRow(
      historyId: serializer.fromJson<int>(json['historyId']),
      signal: serializer.fromJson<String>(json['signal']),
      confidence: serializer.fromJson<double>(json['confidence']),
      source: serializer.fromJson<String>(json['source']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'historyId': serializer.toJson<int>(historyId),
      'signal': serializer.toJson<String>(signal),
      'confidence': serializer.toJson<double>(confidence),
      'source': serializer.toJson<String>(source),
    };
  }

  TrafficAnalysisRow copyWith({
    int? historyId,
    String? signal,
    double? confidence,
    String? source,
  }) => TrafficAnalysisRow(
    historyId: historyId ?? this.historyId,
    signal: signal ?? this.signal,
    confidence: confidence ?? this.confidence,
    source: source ?? this.source,
  );
  TrafficAnalysisRow copyWithCompanion(TrafficAnalysisCompanion data) {
    return TrafficAnalysisRow(
      historyId: data.historyId.present ? data.historyId.value : this.historyId,
      signal: data.signal.present ? data.signal.value : this.signal,
      confidence: data.confidence.present
          ? data.confidence.value
          : this.confidence,
      source: data.source.present ? data.source.value : this.source,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TrafficAnalysisRow(')
          ..write('historyId: $historyId, ')
          ..write('signal: $signal, ')
          ..write('confidence: $confidence, ')
          ..write('source: $source')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(historyId, signal, confidence, source);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TrafficAnalysisRow &&
          other.historyId == this.historyId &&
          other.signal == this.signal &&
          other.confidence == this.confidence &&
          other.source == this.source);
}

class TrafficAnalysisCompanion extends UpdateCompanion<TrafficAnalysisRow> {
  final Value<int> historyId;
  final Value<String> signal;
  final Value<double> confidence;
  final Value<String> source;
  const TrafficAnalysisCompanion({
    this.historyId = const Value.absent(),
    this.signal = const Value.absent(),
    this.confidence = const Value.absent(),
    this.source = const Value.absent(),
  });
  TrafficAnalysisCompanion.insert({
    this.historyId = const Value.absent(),
    required String signal,
    required double confidence,
    required String source,
  }) : signal = Value(signal),
       confidence = Value(confidence),
       source = Value(source);
  static Insertable<TrafficAnalysisRow> custom({
    Expression<int>? historyId,
    Expression<String>? signal,
    Expression<double>? confidence,
    Expression<String>? source,
  }) {
    return RawValuesInsertable({
      if (historyId != null) 'history_id': historyId,
      if (signal != null) 'signal': signal,
      if (confidence != null) 'confidence': confidence,
      if (source != null) 'source': source,
    });
  }

  TrafficAnalysisCompanion copyWith({
    Value<int>? historyId,
    Value<String>? signal,
    Value<double>? confidence,
    Value<String>? source,
  }) {
    return TrafficAnalysisCompanion(
      historyId: historyId ?? this.historyId,
      signal: signal ?? this.signal,
      confidence: confidence ?? this.confidence,
      source: source ?? this.source,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (historyId.present) {
      map['history_id'] = Variable<int>(historyId.value);
    }
    if (signal.present) {
      map['signal'] = Variable<String>(signal.value);
    }
    if (confidence.present) {
      map['confidence'] = Variable<double>(confidence.value);
    }
    if (source.present) {
      map['source'] = Variable<String>(source.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TrafficAnalysisCompanion(')
          ..write('historyId: $historyId, ')
          ..write('signal: $signal, ')
          ..write('confidence: $confidence, ')
          ..write('source: $source')
          ..write(')'))
        .toString();
  }
}

class $AiProcessingLogsTable extends AiProcessingLogs
    with TableInfo<$AiProcessingLogsTable, AiProcessingLog> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AiProcessingLogsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _historyIdMeta = const VerificationMeta(
    'historyId',
  );
  @override
  late final GeneratedColumn<int> historyId = GeneratedColumn<int>(
    'history_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES analysis_history (id) ON DELETE SET NULL',
    ),
  );
  static const VerificationMeta _featureMeta = const VerificationMeta(
    'feature',
  );
  @override
  late final GeneratedColumn<String> feature = GeneratedColumn<String>(
    'feature',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _modeMeta = const VerificationMeta('mode');
  @override
  late final GeneratedColumn<String> mode = GeneratedColumn<String>(
    'mode',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _durationMsMeta = const VerificationMeta(
    'durationMs',
  );
  @override
  late final GeneratedColumn<int> durationMs = GeneratedColumn<int>(
    'duration_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _successMeta = const VerificationMeta(
    'success',
  );
  @override
  late final GeneratedColumn<int> success = GeneratedColumn<int>(
    'success',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _errorCodeMeta = const VerificationMeta(
    'errorCode',
  );
  @override
  late final GeneratedColumn<String> errorCode = GeneratedColumn<String>(
    'error_code',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    historyId,
    feature,
    mode,
    durationMs,
    success,
    errorCode,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'ai_processing_logs';
  @override
  VerificationContext validateIntegrity(
    Insertable<AiProcessingLog> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('history_id')) {
      context.handle(
        _historyIdMeta,
        historyId.isAcceptableOrUnknown(data['history_id']!, _historyIdMeta),
      );
    }
    if (data.containsKey('feature')) {
      context.handle(
        _featureMeta,
        feature.isAcceptableOrUnknown(data['feature']!, _featureMeta),
      );
    } else if (isInserting) {
      context.missing(_featureMeta);
    }
    if (data.containsKey('mode')) {
      context.handle(
        _modeMeta,
        mode.isAcceptableOrUnknown(data['mode']!, _modeMeta),
      );
    } else if (isInserting) {
      context.missing(_modeMeta);
    }
    if (data.containsKey('duration_ms')) {
      context.handle(
        _durationMsMeta,
        durationMs.isAcceptableOrUnknown(data['duration_ms']!, _durationMsMeta),
      );
    } else if (isInserting) {
      context.missing(_durationMsMeta);
    }
    if (data.containsKey('success')) {
      context.handle(
        _successMeta,
        success.isAcceptableOrUnknown(data['success']!, _successMeta),
      );
    } else if (isInserting) {
      context.missing(_successMeta);
    }
    if (data.containsKey('error_code')) {
      context.handle(
        _errorCodeMeta,
        errorCode.isAcceptableOrUnknown(data['error_code']!, _errorCodeMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  AiProcessingLog map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AiProcessingLog(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      historyId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}history_id'],
      ),
      feature: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}feature'],
      )!,
      mode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}mode'],
      )!,
      durationMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}duration_ms'],
      )!,
      success: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}success'],
      )!,
      errorCode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}error_code'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $AiProcessingLogsTable createAlias(String alias) {
    return $AiProcessingLogsTable(attachedDatabase, alias);
  }
}

class AiProcessingLog extends DataClass implements Insertable<AiProcessingLog> {
  final int id;
  final int? historyId;
  final String feature;
  final String mode;
  final int durationMs;
  final int success;
  final String? errorCode;
  final int createdAt;
  const AiProcessingLog({
    required this.id,
    this.historyId,
    required this.feature,
    required this.mode,
    required this.durationMs,
    required this.success,
    this.errorCode,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    if (!nullToAbsent || historyId != null) {
      map['history_id'] = Variable<int>(historyId);
    }
    map['feature'] = Variable<String>(feature);
    map['mode'] = Variable<String>(mode);
    map['duration_ms'] = Variable<int>(durationMs);
    map['success'] = Variable<int>(success);
    if (!nullToAbsent || errorCode != null) {
      map['error_code'] = Variable<String>(errorCode);
    }
    map['created_at'] = Variable<int>(createdAt);
    return map;
  }

  AiProcessingLogsCompanion toCompanion(bool nullToAbsent) {
    return AiProcessingLogsCompanion(
      id: Value(id),
      historyId: historyId == null && nullToAbsent
          ? const Value.absent()
          : Value(historyId),
      feature: Value(feature),
      mode: Value(mode),
      durationMs: Value(durationMs),
      success: Value(success),
      errorCode: errorCode == null && nullToAbsent
          ? const Value.absent()
          : Value(errorCode),
      createdAt: Value(createdAt),
    );
  }

  factory AiProcessingLog.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AiProcessingLog(
      id: serializer.fromJson<int>(json['id']),
      historyId: serializer.fromJson<int?>(json['historyId']),
      feature: serializer.fromJson<String>(json['feature']),
      mode: serializer.fromJson<String>(json['mode']),
      durationMs: serializer.fromJson<int>(json['durationMs']),
      success: serializer.fromJson<int>(json['success']),
      errorCode: serializer.fromJson<String?>(json['errorCode']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'historyId': serializer.toJson<int?>(historyId),
      'feature': serializer.toJson<String>(feature),
      'mode': serializer.toJson<String>(mode),
      'durationMs': serializer.toJson<int>(durationMs),
      'success': serializer.toJson<int>(success),
      'errorCode': serializer.toJson<String?>(errorCode),
      'createdAt': serializer.toJson<int>(createdAt),
    };
  }

  AiProcessingLog copyWith({
    int? id,
    Value<int?> historyId = const Value.absent(),
    String? feature,
    String? mode,
    int? durationMs,
    int? success,
    Value<String?> errorCode = const Value.absent(),
    int? createdAt,
  }) => AiProcessingLog(
    id: id ?? this.id,
    historyId: historyId.present ? historyId.value : this.historyId,
    feature: feature ?? this.feature,
    mode: mode ?? this.mode,
    durationMs: durationMs ?? this.durationMs,
    success: success ?? this.success,
    errorCode: errorCode.present ? errorCode.value : this.errorCode,
    createdAt: createdAt ?? this.createdAt,
  );
  AiProcessingLog copyWithCompanion(AiProcessingLogsCompanion data) {
    return AiProcessingLog(
      id: data.id.present ? data.id.value : this.id,
      historyId: data.historyId.present ? data.historyId.value : this.historyId,
      feature: data.feature.present ? data.feature.value : this.feature,
      mode: data.mode.present ? data.mode.value : this.mode,
      durationMs: data.durationMs.present
          ? data.durationMs.value
          : this.durationMs,
      success: data.success.present ? data.success.value : this.success,
      errorCode: data.errorCode.present ? data.errorCode.value : this.errorCode,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AiProcessingLog(')
          ..write('id: $id, ')
          ..write('historyId: $historyId, ')
          ..write('feature: $feature, ')
          ..write('mode: $mode, ')
          ..write('durationMs: $durationMs, ')
          ..write('success: $success, ')
          ..write('errorCode: $errorCode, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    historyId,
    feature,
    mode,
    durationMs,
    success,
    errorCode,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AiProcessingLog &&
          other.id == this.id &&
          other.historyId == this.historyId &&
          other.feature == this.feature &&
          other.mode == this.mode &&
          other.durationMs == this.durationMs &&
          other.success == this.success &&
          other.errorCode == this.errorCode &&
          other.createdAt == this.createdAt);
}

class AiProcessingLogsCompanion extends UpdateCompanion<AiProcessingLog> {
  final Value<int> id;
  final Value<int?> historyId;
  final Value<String> feature;
  final Value<String> mode;
  final Value<int> durationMs;
  final Value<int> success;
  final Value<String?> errorCode;
  final Value<int> createdAt;
  const AiProcessingLogsCompanion({
    this.id = const Value.absent(),
    this.historyId = const Value.absent(),
    this.feature = const Value.absent(),
    this.mode = const Value.absent(),
    this.durationMs = const Value.absent(),
    this.success = const Value.absent(),
    this.errorCode = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  AiProcessingLogsCompanion.insert({
    this.id = const Value.absent(),
    this.historyId = const Value.absent(),
    required String feature,
    required String mode,
    required int durationMs,
    required int success,
    this.errorCode = const Value.absent(),
    required int createdAt,
  }) : feature = Value(feature),
       mode = Value(mode),
       durationMs = Value(durationMs),
       success = Value(success),
       createdAt = Value(createdAt);
  static Insertable<AiProcessingLog> custom({
    Expression<int>? id,
    Expression<int>? historyId,
    Expression<String>? feature,
    Expression<String>? mode,
    Expression<int>? durationMs,
    Expression<int>? success,
    Expression<String>? errorCode,
    Expression<int>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (historyId != null) 'history_id': historyId,
      if (feature != null) 'feature': feature,
      if (mode != null) 'mode': mode,
      if (durationMs != null) 'duration_ms': durationMs,
      if (success != null) 'success': success,
      if (errorCode != null) 'error_code': errorCode,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  AiProcessingLogsCompanion copyWith({
    Value<int>? id,
    Value<int?>? historyId,
    Value<String>? feature,
    Value<String>? mode,
    Value<int>? durationMs,
    Value<int>? success,
    Value<String?>? errorCode,
    Value<int>? createdAt,
  }) {
    return AiProcessingLogsCompanion(
      id: id ?? this.id,
      historyId: historyId ?? this.historyId,
      feature: feature ?? this.feature,
      mode: mode ?? this.mode,
      durationMs: durationMs ?? this.durationMs,
      success: success ?? this.success,
      errorCode: errorCode ?? this.errorCode,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (historyId.present) {
      map['history_id'] = Variable<int>(historyId.value);
    }
    if (feature.present) {
      map['feature'] = Variable<String>(feature.value);
    }
    if (mode.present) {
      map['mode'] = Variable<String>(mode.value);
    }
    if (durationMs.present) {
      map['duration_ms'] = Variable<int>(durationMs.value);
    }
    if (success.present) {
      map['success'] = Variable<int>(success.value);
    }
    if (errorCode.present) {
      map['error_code'] = Variable<String>(errorCode.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AiProcessingLogsCompanion(')
          ..write('id: $id, ')
          ..write('historyId: $historyId, ')
          ..write('feature: $feature, ')
          ..write('mode: $mode, ')
          ..write('durationMs: $durationMs, ')
          ..write('success: $success, ')
          ..write('errorCode: $errorCode, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

class $VoiceCommandsTable extends VoiceCommands
    with TableInfo<$VoiceCommandsTable, VoiceCommand> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $VoiceCommandsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _userIdMeta = const VerificationMeta('userId');
  @override
  late final GeneratedColumn<String> userId = GeneratedColumn<String>(
    'user_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES users (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _transcriptMeta = const VerificationMeta(
    'transcript',
  );
  @override
  late final GeneratedColumn<String> transcript = GeneratedColumn<String>(
    'transcript',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _matchedCommandMeta = const VerificationMeta(
    'matchedCommand',
  );
  @override
  late final GeneratedColumn<String> matchedCommand = GeneratedColumn<String>(
    'matched_command',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _languageMeta = const VerificationMeta(
    'language',
  );
  @override
  late final GeneratedColumn<String> language = GeneratedColumn<String>(
    'language',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _successMeta = const VerificationMeta(
    'success',
  );
  @override
  late final GeneratedColumn<int> success = GeneratedColumn<int>(
    'success',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    userId,
    transcript,
    matchedCommand,
    language,
    success,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'voice_commands';
  @override
  VerificationContext validateIntegrity(
    Insertable<VoiceCommand> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('user_id')) {
      context.handle(
        _userIdMeta,
        userId.isAcceptableOrUnknown(data['user_id']!, _userIdMeta),
      );
    } else if (isInserting) {
      context.missing(_userIdMeta);
    }
    if (data.containsKey('transcript')) {
      context.handle(
        _transcriptMeta,
        transcript.isAcceptableOrUnknown(data['transcript']!, _transcriptMeta),
      );
    } else if (isInserting) {
      context.missing(_transcriptMeta);
    }
    if (data.containsKey('matched_command')) {
      context.handle(
        _matchedCommandMeta,
        matchedCommand.isAcceptableOrUnknown(
          data['matched_command']!,
          _matchedCommandMeta,
        ),
      );
    }
    if (data.containsKey('language')) {
      context.handle(
        _languageMeta,
        language.isAcceptableOrUnknown(data['language']!, _languageMeta),
      );
    } else if (isInserting) {
      context.missing(_languageMeta);
    }
    if (data.containsKey('success')) {
      context.handle(
        _successMeta,
        success.isAcceptableOrUnknown(data['success']!, _successMeta),
      );
    } else if (isInserting) {
      context.missing(_successMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  VoiceCommand map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return VoiceCommand(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      userId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}user_id'],
      )!,
      transcript: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}transcript'],
      )!,
      matchedCommand: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}matched_command'],
      ),
      language: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}language'],
      )!,
      success: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}success'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $VoiceCommandsTable createAlias(String alias) {
    return $VoiceCommandsTable(attachedDatabase, alias);
  }
}

class VoiceCommand extends DataClass implements Insertable<VoiceCommand> {
  final int id;
  final String userId;
  final String transcript;
  final String? matchedCommand;
  final String language;
  final int success;
  final int createdAt;
  const VoiceCommand({
    required this.id,
    required this.userId,
    required this.transcript,
    this.matchedCommand,
    required this.language,
    required this.success,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['user_id'] = Variable<String>(userId);
    map['transcript'] = Variable<String>(transcript);
    if (!nullToAbsent || matchedCommand != null) {
      map['matched_command'] = Variable<String>(matchedCommand);
    }
    map['language'] = Variable<String>(language);
    map['success'] = Variable<int>(success);
    map['created_at'] = Variable<int>(createdAt);
    return map;
  }

  VoiceCommandsCompanion toCompanion(bool nullToAbsent) {
    return VoiceCommandsCompanion(
      id: Value(id),
      userId: Value(userId),
      transcript: Value(transcript),
      matchedCommand: matchedCommand == null && nullToAbsent
          ? const Value.absent()
          : Value(matchedCommand),
      language: Value(language),
      success: Value(success),
      createdAt: Value(createdAt),
    );
  }

  factory VoiceCommand.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return VoiceCommand(
      id: serializer.fromJson<int>(json['id']),
      userId: serializer.fromJson<String>(json['userId']),
      transcript: serializer.fromJson<String>(json['transcript']),
      matchedCommand: serializer.fromJson<String?>(json['matchedCommand']),
      language: serializer.fromJson<String>(json['language']),
      success: serializer.fromJson<int>(json['success']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'userId': serializer.toJson<String>(userId),
      'transcript': serializer.toJson<String>(transcript),
      'matchedCommand': serializer.toJson<String?>(matchedCommand),
      'language': serializer.toJson<String>(language),
      'success': serializer.toJson<int>(success),
      'createdAt': serializer.toJson<int>(createdAt),
    };
  }

  VoiceCommand copyWith({
    int? id,
    String? userId,
    String? transcript,
    Value<String?> matchedCommand = const Value.absent(),
    String? language,
    int? success,
    int? createdAt,
  }) => VoiceCommand(
    id: id ?? this.id,
    userId: userId ?? this.userId,
    transcript: transcript ?? this.transcript,
    matchedCommand: matchedCommand.present
        ? matchedCommand.value
        : this.matchedCommand,
    language: language ?? this.language,
    success: success ?? this.success,
    createdAt: createdAt ?? this.createdAt,
  );
  VoiceCommand copyWithCompanion(VoiceCommandsCompanion data) {
    return VoiceCommand(
      id: data.id.present ? data.id.value : this.id,
      userId: data.userId.present ? data.userId.value : this.userId,
      transcript: data.transcript.present
          ? data.transcript.value
          : this.transcript,
      matchedCommand: data.matchedCommand.present
          ? data.matchedCommand.value
          : this.matchedCommand,
      language: data.language.present ? data.language.value : this.language,
      success: data.success.present ? data.success.value : this.success,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('VoiceCommand(')
          ..write('id: $id, ')
          ..write('userId: $userId, ')
          ..write('transcript: $transcript, ')
          ..write('matchedCommand: $matchedCommand, ')
          ..write('language: $language, ')
          ..write('success: $success, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    userId,
    transcript,
    matchedCommand,
    language,
    success,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is VoiceCommand &&
          other.id == this.id &&
          other.userId == this.userId &&
          other.transcript == this.transcript &&
          other.matchedCommand == this.matchedCommand &&
          other.language == this.language &&
          other.success == this.success &&
          other.createdAt == this.createdAt);
}

class VoiceCommandsCompanion extends UpdateCompanion<VoiceCommand> {
  final Value<int> id;
  final Value<String> userId;
  final Value<String> transcript;
  final Value<String?> matchedCommand;
  final Value<String> language;
  final Value<int> success;
  final Value<int> createdAt;
  const VoiceCommandsCompanion({
    this.id = const Value.absent(),
    this.userId = const Value.absent(),
    this.transcript = const Value.absent(),
    this.matchedCommand = const Value.absent(),
    this.language = const Value.absent(),
    this.success = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  VoiceCommandsCompanion.insert({
    this.id = const Value.absent(),
    required String userId,
    required String transcript,
    this.matchedCommand = const Value.absent(),
    required String language,
    required int success,
    required int createdAt,
  }) : userId = Value(userId),
       transcript = Value(transcript),
       language = Value(language),
       success = Value(success),
       createdAt = Value(createdAt);
  static Insertable<VoiceCommand> custom({
    Expression<int>? id,
    Expression<String>? userId,
    Expression<String>? transcript,
    Expression<String>? matchedCommand,
    Expression<String>? language,
    Expression<int>? success,
    Expression<int>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (userId != null) 'user_id': userId,
      if (transcript != null) 'transcript': transcript,
      if (matchedCommand != null) 'matched_command': matchedCommand,
      if (language != null) 'language': language,
      if (success != null) 'success': success,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  VoiceCommandsCompanion copyWith({
    Value<int>? id,
    Value<String>? userId,
    Value<String>? transcript,
    Value<String?>? matchedCommand,
    Value<String>? language,
    Value<int>? success,
    Value<int>? createdAt,
  }) {
    return VoiceCommandsCompanion(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      transcript: transcript ?? this.transcript,
      matchedCommand: matchedCommand ?? this.matchedCommand,
      language: language ?? this.language,
      success: success ?? this.success,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (userId.present) {
      map['user_id'] = Variable<String>(userId.value);
    }
    if (transcript.present) {
      map['transcript'] = Variable<String>(transcript.value);
    }
    if (matchedCommand.present) {
      map['matched_command'] = Variable<String>(matchedCommand.value);
    }
    if (language.present) {
      map['language'] = Variable<String>(language.value);
    }
    if (success.present) {
      map['success'] = Variable<int>(success.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('VoiceCommandsCompanion(')
          ..write('id: $id, ')
          ..write('userId: $userId, ')
          ..write('transcript: $transcript, ')
          ..write('matchedCommand: $matchedCommand, ')
          ..write('language: $language, ')
          ..write('success: $success, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

class $UsageEventsTable extends UsageEvents
    with TableInfo<$UsageEventsTable, UsageEvent> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $UsageEventsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _eventMeta = const VerificationMeta('event');
  @override
  late final GeneratedColumn<String> event = GeneratedColumn<String>(
    'event',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _featureMeta = const VerificationMeta(
    'feature',
  );
  @override
  late final GeneratedColumn<String> feature = GeneratedColumn<String>(
    'feature',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _valueMeta = const VerificationMeta('value');
  @override
  late final GeneratedColumn<int> value = GeneratedColumn<int>(
    'value',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, event, feature, value, createdAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'usage_events';
  @override
  VerificationContext validateIntegrity(
    Insertable<UsageEvent> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('event')) {
      context.handle(
        _eventMeta,
        event.isAcceptableOrUnknown(data['event']!, _eventMeta),
      );
    } else if (isInserting) {
      context.missing(_eventMeta);
    }
    if (data.containsKey('feature')) {
      context.handle(
        _featureMeta,
        feature.isAcceptableOrUnknown(data['feature']!, _featureMeta),
      );
    }
    if (data.containsKey('value')) {
      context.handle(
        _valueMeta,
        value.isAcceptableOrUnknown(data['value']!, _valueMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  UsageEvent map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return UsageEvent(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      event: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}event'],
      )!,
      feature: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}feature'],
      ),
      value: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}value'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $UsageEventsTable createAlias(String alias) {
    return $UsageEventsTable(attachedDatabase, alias);
  }
}

class UsageEvent extends DataClass implements Insertable<UsageEvent> {
  final int id;
  final String event;
  final String? feature;
  final int? value;
  final int createdAt;
  const UsageEvent({
    required this.id,
    required this.event,
    this.feature,
    this.value,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['event'] = Variable<String>(event);
    if (!nullToAbsent || feature != null) {
      map['feature'] = Variable<String>(feature);
    }
    if (!nullToAbsent || value != null) {
      map['value'] = Variable<int>(value);
    }
    map['created_at'] = Variable<int>(createdAt);
    return map;
  }

  UsageEventsCompanion toCompanion(bool nullToAbsent) {
    return UsageEventsCompanion(
      id: Value(id),
      event: Value(event),
      feature: feature == null && nullToAbsent
          ? const Value.absent()
          : Value(feature),
      value: value == null && nullToAbsent
          ? const Value.absent()
          : Value(value),
      createdAt: Value(createdAt),
    );
  }

  factory UsageEvent.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return UsageEvent(
      id: serializer.fromJson<int>(json['id']),
      event: serializer.fromJson<String>(json['event']),
      feature: serializer.fromJson<String?>(json['feature']),
      value: serializer.fromJson<int?>(json['value']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'event': serializer.toJson<String>(event),
      'feature': serializer.toJson<String?>(feature),
      'value': serializer.toJson<int?>(value),
      'createdAt': serializer.toJson<int>(createdAt),
    };
  }

  UsageEvent copyWith({
    int? id,
    String? event,
    Value<String?> feature = const Value.absent(),
    Value<int?> value = const Value.absent(),
    int? createdAt,
  }) => UsageEvent(
    id: id ?? this.id,
    event: event ?? this.event,
    feature: feature.present ? feature.value : this.feature,
    value: value.present ? value.value : this.value,
    createdAt: createdAt ?? this.createdAt,
  );
  UsageEvent copyWithCompanion(UsageEventsCompanion data) {
    return UsageEvent(
      id: data.id.present ? data.id.value : this.id,
      event: data.event.present ? data.event.value : this.event,
      feature: data.feature.present ? data.feature.value : this.feature,
      value: data.value.present ? data.value.value : this.value,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('UsageEvent(')
          ..write('id: $id, ')
          ..write('event: $event, ')
          ..write('feature: $feature, ')
          ..write('value: $value, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, event, feature, value, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is UsageEvent &&
          other.id == this.id &&
          other.event == this.event &&
          other.feature == this.feature &&
          other.value == this.value &&
          other.createdAt == this.createdAt);
}

class UsageEventsCompanion extends UpdateCompanion<UsageEvent> {
  final Value<int> id;
  final Value<String> event;
  final Value<String?> feature;
  final Value<int?> value;
  final Value<int> createdAt;
  const UsageEventsCompanion({
    this.id = const Value.absent(),
    this.event = const Value.absent(),
    this.feature = const Value.absent(),
    this.value = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  UsageEventsCompanion.insert({
    this.id = const Value.absent(),
    required String event,
    this.feature = const Value.absent(),
    this.value = const Value.absent(),
    required int createdAt,
  }) : event = Value(event),
       createdAt = Value(createdAt);
  static Insertable<UsageEvent> custom({
    Expression<int>? id,
    Expression<String>? event,
    Expression<String>? feature,
    Expression<int>? value,
    Expression<int>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (event != null) 'event': event,
      if (feature != null) 'feature': feature,
      if (value != null) 'value': value,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  UsageEventsCompanion copyWith({
    Value<int>? id,
    Value<String>? event,
    Value<String?>? feature,
    Value<int?>? value,
    Value<int>? createdAt,
  }) {
    return UsageEventsCompanion(
      id: id ?? this.id,
      event: event ?? this.event,
      feature: feature ?? this.feature,
      value: value ?? this.value,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (event.present) {
      map['event'] = Variable<String>(event.value);
    }
    if (feature.present) {
      map['feature'] = Variable<String>(feature.value);
    }
    if (value.present) {
      map['value'] = Variable<int>(value.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('UsageEventsCompanion(')
          ..write('id: $id, ')
          ..write('event: $event, ')
          ..write('feature: $feature, ')
          ..write('value: $value, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $UsersTable users = $UsersTable(this);
  late final $UserProfilesTable userProfiles = $UserProfilesTable(this);
  late final $AppSettingsTableTable appSettingsTable = $AppSettingsTableTable(
    this,
  );
  late final $VisionScreeningResultsTable visionScreeningResults =
      $VisionScreeningResultsTable(this);
  late final $VisionProfileThemesTable visionProfileThemes =
      $VisionProfileThemesTable(this);
  late final $ThemeColorTokensTable themeColorTokens = $ThemeColorTokensTable(
    this,
  );
  late final $ColorContrastValidationTable colorContrastValidation =
      $ColorContrastValidationTable(this);
  late final $ColorReferencesTable colorReferences = $ColorReferencesTable(
    this,
  );
  late final $AnalysisHistoryTable analysisHistory = $AnalysisHistoryTable(
    this,
  );
  late final $ColorAnalysisTable colorAnalysis = $ColorAnalysisTable(this);
  late final $FoodAnalysisTable foodAnalysis = $FoodAnalysisTable(this);
  late final $FashionAnalysisTable fashionAnalysis = $FashionAnalysisTable(
    this,
  );
  late final $TrafficAnalysisTable trafficAnalysis = $TrafficAnalysisTable(
    this,
  );
  late final $AiProcessingLogsTable aiProcessingLogs = $AiProcessingLogsTable(
    this,
  );
  late final $VoiceCommandsTable voiceCommands = $VoiceCommandsTable(this);
  late final $UsageEventsTable usageEvents = $UsageEventsTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    users,
    userProfiles,
    appSettingsTable,
    visionScreeningResults,
    visionProfileThemes,
    themeColorTokens,
    colorContrastValidation,
    colorReferences,
    analysisHistory,
    colorAnalysis,
    foodAnalysis,
    fashionAnalysis,
    trafficAnalysis,
    aiProcessingLogs,
    voiceCommands,
    usageEvents,
  ];
  @override
  StreamQueryUpdateRules get streamUpdateRules => const StreamQueryUpdateRules([
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'users',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('user_profiles', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'users',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('app_settings', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'users',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [
        TableUpdate('vision_screening_results', kind: UpdateKind.delete),
      ],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'vision_profile_themes',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('theme_color_tokens', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'vision_profile_themes',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [
        TableUpdate('color_contrast_validation', kind: UpdateKind.delete),
      ],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'users',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('analysis_history', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'analysis_history',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('color_analysis', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'analysis_history',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('food_analysis', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'analysis_history',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('fashion_analysis', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'analysis_history',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('traffic_analysis', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'analysis_history',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('ai_processing_logs', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'users',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('voice_commands', kind: UpdateKind.delete)],
    ),
  ]);
}

typedef $$UsersTableCreateCompanionBuilder = UsersCompanion Function({
  required String id,
  required int createdAt,
  Value<int> rowid,
});
typedef $$UsersTableUpdateCompanionBuilder = UsersCompanion Function({
  Value<String> id,
  Value<int> createdAt,
  Value<int> rowid,
});

final class $$UsersTableReferences
    extends BaseReferences<_$AppDatabase, $UsersTable, User> {
  $$UsersTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$UserProfilesTable, List<UserProfile>>
  _userProfilesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.userProfiles,
    aliasName: 'users__id__user_profiles__user_id',
  );

  $$UserProfilesTableProcessedTableManager get userProfilesRefs {
    final manager = $$UserProfilesTableTableManager(
      $_db,
      $_db.userProfiles,
    ).filter((f) => f.userId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_userProfilesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$AppSettingsTableTable, List<AppSettingsRow>>
  _appSettingsTableRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.appSettingsTable,
    aliasName: 'users__id__app_settings__user_id',
  );

  $$AppSettingsTableTableProcessedTableManager get appSettingsTableRefs {
    final manager = $$AppSettingsTableTableTableManager(
      $_db,
      $_db.appSettingsTable,
    ).filter((f) => f.userId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _appSettingsTableRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<
    $VisionScreeningResultsTable,
    List<VisionScreeningResult>
  >
  _visionScreeningResultsRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.visionScreeningResults,
        aliasName: 'users__id__vision_screening_results__user_id',
      );

  $$VisionScreeningResultsTableProcessedTableManager
  get visionScreeningResultsRefs {
    final manager = $$VisionScreeningResultsTableTableManager(
      $_db,
      $_db.visionScreeningResults,
    ).filter((f) => f.userId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _visionScreeningResultsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$AnalysisHistoryTable, List<AnalysisHistoryRow>>
  _analysisHistoryRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.analysisHistory,
    aliasName: 'users__id__analysis_history__user_id',
  );

  $$AnalysisHistoryTableProcessedTableManager get analysisHistoryRefs {
    final manager = $$AnalysisHistoryTableTableManager(
      $_db,
      $_db.analysisHistory,
    ).filter((f) => f.userId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _analysisHistoryRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$VoiceCommandsTable, List<VoiceCommand>>
  _voiceCommandsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.voiceCommands,
    aliasName: 'users__id__voice_commands__user_id',
  );

  $$VoiceCommandsTableProcessedTableManager get voiceCommandsRefs {
    final manager = $$VoiceCommandsTableTableManager(
      $_db,
      $_db.voiceCommands,
    ).filter((f) => f.userId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_voiceCommandsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$UsersTableFilterComposer extends Composer<_$AppDatabase, $UsersTable> {
  $$UsersTableFilterComposer({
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

  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> userProfilesRefs(
    Expression<bool> Function($$UserProfilesTableFilterComposer f) f,
  ) {
    final $$UserProfilesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.userProfiles,
      getReferencedColumn: (t) => t.userId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$UserProfilesTableFilterComposer(
            $db: $db,
            $table: $db.userProfiles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> appSettingsTableRefs(
    Expression<bool> Function($$AppSettingsTableTableFilterComposer f) f,
  ) {
    final $$AppSettingsTableTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.appSettingsTable,
      getReferencedColumn: (t) => t.userId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AppSettingsTableTableFilterComposer(
            $db: $db,
            $table: $db.appSettingsTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> visionScreeningResultsRefs(
    Expression<bool> Function($$VisionScreeningResultsTableFilterComposer f) f,
  ) {
    final $$VisionScreeningResultsTableFilterComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.visionScreeningResults,
          getReferencedColumn: (t) => t.userId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$VisionScreeningResultsTableFilterComposer(
                $db: $db,
                $table: $db.visionScreeningResults,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<bool> analysisHistoryRefs(
    Expression<bool> Function($$AnalysisHistoryTableFilterComposer f) f,
  ) {
    final $$AnalysisHistoryTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.analysisHistory,
      getReferencedColumn: (t) => t.userId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AnalysisHistoryTableFilterComposer(
            $db: $db,
            $table: $db.analysisHistory,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> voiceCommandsRefs(
    Expression<bool> Function($$VoiceCommandsTableFilterComposer f) f,
  ) {
    final $$VoiceCommandsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.voiceCommands,
      getReferencedColumn: (t) => t.userId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$VoiceCommandsTableFilterComposer(
            $db: $db,
            $table: $db.voiceCommands,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$UsersTableOrderingComposer
    extends Composer<_$AppDatabase, $UsersTable> {
  $$UsersTableOrderingComposer({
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

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$UsersTableAnnotationComposer
    extends Composer<_$AppDatabase, $UsersTable> {
  $$UsersTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  Expression<T> userProfilesRefs<T extends Object>(
    Expression<T> Function($$UserProfilesTableAnnotationComposer a) f,
  ) {
    final $$UserProfilesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.userProfiles,
      getReferencedColumn: (t) => t.userId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$UserProfilesTableAnnotationComposer(
            $db: $db,
            $table: $db.userProfiles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> appSettingsTableRefs<T extends Object>(
    Expression<T> Function($$AppSettingsTableTableAnnotationComposer a) f,
  ) {
    final $$AppSettingsTableTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.appSettingsTable,
      getReferencedColumn: (t) => t.userId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AppSettingsTableTableAnnotationComposer(
            $db: $db,
            $table: $db.appSettingsTable,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> visionScreeningResultsRefs<T extends Object>(
    Expression<T> Function($$VisionScreeningResultsTableAnnotationComposer a) f,
  ) {
    final $$VisionScreeningResultsTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.visionScreeningResults,
          getReferencedColumn: (t) => t.userId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$VisionScreeningResultsTableAnnotationComposer(
                $db: $db,
                $table: $db.visionScreeningResults,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<T> analysisHistoryRefs<T extends Object>(
    Expression<T> Function($$AnalysisHistoryTableAnnotationComposer a) f,
  ) {
    final $$AnalysisHistoryTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.analysisHistory,
      getReferencedColumn: (t) => t.userId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AnalysisHistoryTableAnnotationComposer(
            $db: $db,
            $table: $db.analysisHistory,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> voiceCommandsRefs<T extends Object>(
    Expression<T> Function($$VoiceCommandsTableAnnotationComposer a) f,
  ) {
    final $$VoiceCommandsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.voiceCommands,
      getReferencedColumn: (t) => t.userId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$VoiceCommandsTableAnnotationComposer(
            $db: $db,
            $table: $db.voiceCommands,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$UsersTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $UsersTable,
          User,
          $$UsersTableFilterComposer,
          $$UsersTableOrderingComposer,
          $$UsersTableAnnotationComposer,
          $$UsersTableCreateCompanionBuilder,
          $$UsersTableUpdateCompanionBuilder,
          (User, $$UsersTableReferences),
          User,
          PrefetchHooks Function({
            bool userProfilesRefs,
            bool appSettingsTableRefs,
            bool visionScreeningResultsRefs,
            bool analysisHistoryRefs,
            bool voiceCommandsRefs,
          })
        > {
  $$UsersTableTableManager(_$AppDatabase db, $UsersTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$UsersTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$UsersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$UsersTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<int> createdAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) => UsersCompanion(id: id, createdAt: createdAt, rowid: rowid),
          createCompanionCallback:
              ({
                required String id,
                required int createdAt,
                Value<int> rowid = const Value.absent(),
              }) => UsersCompanion.insert(
                id: id,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$UsersTable, User>(table),
                  $$UsersTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                userProfilesRefs = false,
                appSettingsTableRefs = false,
                visionScreeningResultsRefs = false,
                analysisHistoryRefs = false,
                voiceCommandsRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (userProfilesRefs) db.userProfiles,
                    if (appSettingsTableRefs) db.appSettingsTable,
                    if (visionScreeningResultsRefs) db.visionScreeningResults,
                    if (analysisHistoryRefs) db.analysisHistory,
                    if (voiceCommandsRefs) db.voiceCommands,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (userProfilesRefs)
                        await $_getPrefetchedDataByColumns<
                          User,
                          $UsersTable,
                          UserProfile,
                          $UserProfilesTable
                        >(
                          currentTable: table,
                          referencedTable: $$UsersTableReferences
                              ._userProfilesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$UsersTableReferences(
                                db,
                                table,
                                p0,
                              ).userProfilesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'user_id',
                          typedResults: items,
                        ),
                      if (appSettingsTableRefs)
                        await $_getPrefetchedDataByColumns<
                          User,
                          $UsersTable,
                          AppSettingsRow,
                          $AppSettingsTableTable
                        >(
                          currentTable: table,
                          referencedTable: $$UsersTableReferences
                              ._appSettingsTableRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$UsersTableReferences(
                                db,
                                table,
                                p0,
                              ).appSettingsTableRefs,
                          currentColumn: 'id',
                          referencedColumn: 'user_id',
                          typedResults: items,
                        ),
                      if (visionScreeningResultsRefs)
                        await $_getPrefetchedDataByColumns<
                          User,
                          $UsersTable,
                          VisionScreeningResult,
                          $VisionScreeningResultsTable
                        >(
                          currentTable: table,
                          referencedTable: $$UsersTableReferences
                              ._visionScreeningResultsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$UsersTableReferences(
                                db,
                                table,
                                p0,
                              ).visionScreeningResultsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'user_id',
                          typedResults: items,
                        ),
                      if (analysisHistoryRefs)
                        await $_getPrefetchedDataByColumns<
                          User,
                          $UsersTable,
                          AnalysisHistoryRow,
                          $AnalysisHistoryTable
                        >(
                          currentTable: table,
                          referencedTable: $$UsersTableReferences
                              ._analysisHistoryRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$UsersTableReferences(
                                db,
                                table,
                                p0,
                              ).analysisHistoryRefs,
                          currentColumn: 'id',
                          referencedColumn: 'user_id',
                          typedResults: items,
                        ),
                      if (voiceCommandsRefs)
                        await $_getPrefetchedDataByColumns<
                          User,
                          $UsersTable,
                          VoiceCommand,
                          $VoiceCommandsTable
                        >(
                          currentTable: table,
                          referencedTable: $$UsersTableReferences
                              ._voiceCommandsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$UsersTableReferences(
                                db,
                                table,
                                p0,
                              ).voiceCommandsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'user_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$UsersTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $UsersTable,
      User,
      $$UsersTableFilterComposer,
      $$UsersTableOrderingComposer,
      $$UsersTableAnnotationComposer,
      $$UsersTableCreateCompanionBuilder,
      $$UsersTableUpdateCompanionBuilder,
      (User, $$UsersTableReferences),
      User,
      PrefetchHooks Function({
        bool userProfilesRefs,
        bool appSettingsTableRefs,
        bool visionScreeningResultsRefs,
        bool analysisHistoryRefs,
        bool voiceCommandsRefs,
      })
    >;
typedef $$UserProfilesTableCreateCompanionBuilder =
    UserProfilesCompanion Function({
      required String userId,
      required String visionProfile,
      Value<String?> displayName,
      required int updatedAt,
      Value<int> rowid,
    });
typedef $$UserProfilesTableUpdateCompanionBuilder =
    UserProfilesCompanion Function({
      Value<String> userId,
      Value<String> visionProfile,
      Value<String?> displayName,
      Value<int> updatedAt,
      Value<int> rowid,
    });

final class $$UserProfilesTableReferences
    extends BaseReferences<_$AppDatabase, $UserProfilesTable, UserProfile> {
  $$UserProfilesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $UsersTable _userIdTable(_$AppDatabase db) =>
      db.users.createAlias('user_profiles__user_id__users__id');

  $$UsersTableProcessedTableManager get userId {
    final $_column = $_itemColumn<String>('user_id')!;

    final manager = $$UsersTableTableManager(
      $_db,
      $_db.users,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_userIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$UserProfilesTableFilterComposer
    extends Composer<_$AppDatabase, $UserProfilesTable> {
  $$UserProfilesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get visionProfile => $composableBuilder(
    column: $table.visionProfile,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get displayName => $composableBuilder(
    column: $table.displayName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$UsersTableFilterComposer get userId {
    final $$UsersTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.userId,
      referencedTable: $db.users,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$UsersTableFilterComposer(
            $db: $db,
            $table: $db.users,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$UserProfilesTableOrderingComposer
    extends Composer<_$AppDatabase, $UserProfilesTable> {
  $$UserProfilesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get visionProfile => $composableBuilder(
    column: $table.visionProfile,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get displayName => $composableBuilder(
    column: $table.displayName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$UsersTableOrderingComposer get userId {
    final $$UsersTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.userId,
      referencedTable: $db.users,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$UsersTableOrderingComposer(
            $db: $db,
            $table: $db.users,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$UserProfilesTableAnnotationComposer
    extends Composer<_$AppDatabase, $UserProfilesTable> {
  $$UserProfilesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get visionProfile => $composableBuilder(
    column: $table.visionProfile,
    builder: (column) => column,
  );

  GeneratedColumn<String> get displayName => $composableBuilder(
    column: $table.displayName,
    builder: (column) => column,
  );

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  $$UsersTableAnnotationComposer get userId {
    final $$UsersTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.userId,
      referencedTable: $db.users,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$UsersTableAnnotationComposer(
            $db: $db,
            $table: $db.users,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$UserProfilesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $UserProfilesTable,
          UserProfile,
          $$UserProfilesTableFilterComposer,
          $$UserProfilesTableOrderingComposer,
          $$UserProfilesTableAnnotationComposer,
          $$UserProfilesTableCreateCompanionBuilder,
          $$UserProfilesTableUpdateCompanionBuilder,
          (UserProfile, $$UserProfilesTableReferences),
          UserProfile,
          PrefetchHooks Function({bool userId})
        > {
  $$UserProfilesTableTableManager(_$AppDatabase db, $UserProfilesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$UserProfilesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$UserProfilesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$UserProfilesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> userId = const Value.absent(),
                Value<String> visionProfile = const Value.absent(),
                Value<String?> displayName = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => UserProfilesCompanion(
                userId: userId,
                visionProfile: visionProfile,
                displayName: displayName,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String userId,
                required String visionProfile,
                Value<String?> displayName = const Value.absent(),
                required int updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => UserProfilesCompanion.insert(
                userId: userId,
                visionProfile: visionProfile,
                displayName: displayName,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$UserProfilesTable, UserProfile>(table),
                  $$UserProfilesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({userId = false}) {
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
                    if (userId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.userId,
                        referencedTable: $$UserProfilesTableReferences
                            ._userIdTable(db),
                        referencedColumn: $$UserProfilesTableReferences
                            ._userIdTable(db)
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

typedef $$UserProfilesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $UserProfilesTable,
      UserProfile,
      $$UserProfilesTableFilterComposer,
      $$UserProfilesTableOrderingComposer,
      $$UserProfilesTableAnnotationComposer,
      $$UserProfilesTableCreateCompanionBuilder,
      $$UserProfilesTableUpdateCompanionBuilder,
      (UserProfile, $$UserProfilesTableReferences),
      UserProfile,
      PrefetchHooks Function({bool userId})
    >;
typedef $$AppSettingsTableTableCreateCompanionBuilder =
    AppSettingsTableCompanion Function({
      required String userId,
      Value<String?> language,
      required String themeMode,
      required String visionProfile,
      required String accent,
      required double fontScale,
      required double speechRate,
      required String aiMode,
      required int metricsEnabled,
      Value<int> rowid,
    });
typedef $$AppSettingsTableTableUpdateCompanionBuilder =
    AppSettingsTableCompanion Function({
      Value<String> userId,
      Value<String?> language,
      Value<String> themeMode,
      Value<String> visionProfile,
      Value<String> accent,
      Value<double> fontScale,
      Value<double> speechRate,
      Value<String> aiMode,
      Value<int> metricsEnabled,
      Value<int> rowid,
    });

final class $$AppSettingsTableTableReferences
    extends
        BaseReferences<_$AppDatabase, $AppSettingsTableTable, AppSettingsRow> {
  $$AppSettingsTableTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $UsersTable _userIdTable(_$AppDatabase db) =>
      db.users.createAlias('app_settings__user_id__users__id');

  $$UsersTableProcessedTableManager get userId {
    final $_column = $_itemColumn<String>('user_id')!;

    final manager = $$UsersTableTableManager(
      $_db,
      $_db.users,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_userIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$AppSettingsTableTableFilterComposer
    extends Composer<_$AppDatabase, $AppSettingsTableTable> {
  $$AppSettingsTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get language => $composableBuilder(
    column: $table.language,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get themeMode => $composableBuilder(
    column: $table.themeMode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get visionProfile => $composableBuilder(
    column: $table.visionProfile,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get accent => $composableBuilder(
    column: $table.accent,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get fontScale => $composableBuilder(
    column: $table.fontScale,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get speechRate => $composableBuilder(
    column: $table.speechRate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get aiMode => $composableBuilder(
    column: $table.aiMode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get metricsEnabled => $composableBuilder(
    column: $table.metricsEnabled,
    builder: (column) => ColumnFilters(column),
  );

  $$UsersTableFilterComposer get userId {
    final $$UsersTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.userId,
      referencedTable: $db.users,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$UsersTableFilterComposer(
            $db: $db,
            $table: $db.users,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$AppSettingsTableTableOrderingComposer
    extends Composer<_$AppDatabase, $AppSettingsTableTable> {
  $$AppSettingsTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get language => $composableBuilder(
    column: $table.language,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get themeMode => $composableBuilder(
    column: $table.themeMode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get visionProfile => $composableBuilder(
    column: $table.visionProfile,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get accent => $composableBuilder(
    column: $table.accent,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get fontScale => $composableBuilder(
    column: $table.fontScale,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get speechRate => $composableBuilder(
    column: $table.speechRate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get aiMode => $composableBuilder(
    column: $table.aiMode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get metricsEnabled => $composableBuilder(
    column: $table.metricsEnabled,
    builder: (column) => ColumnOrderings(column),
  );

  $$UsersTableOrderingComposer get userId {
    final $$UsersTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.userId,
      referencedTable: $db.users,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$UsersTableOrderingComposer(
            $db: $db,
            $table: $db.users,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$AppSettingsTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $AppSettingsTableTable> {
  $$AppSettingsTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get language =>
      $composableBuilder(column: $table.language, builder: (column) => column);

  GeneratedColumn<String> get themeMode =>
      $composableBuilder(column: $table.themeMode, builder: (column) => column);

  GeneratedColumn<String> get visionProfile => $composableBuilder(
    column: $table.visionProfile,
    builder: (column) => column,
  );

  GeneratedColumn<String> get accent =>
      $composableBuilder(column: $table.accent, builder: (column) => column);

  GeneratedColumn<double> get fontScale =>
      $composableBuilder(column: $table.fontScale, builder: (column) => column);

  GeneratedColumn<double> get speechRate => $composableBuilder(
    column: $table.speechRate,
    builder: (column) => column,
  );

  GeneratedColumn<String> get aiMode =>
      $composableBuilder(column: $table.aiMode, builder: (column) => column);

  GeneratedColumn<int> get metricsEnabled => $composableBuilder(
    column: $table.metricsEnabled,
    builder: (column) => column,
  );

  $$UsersTableAnnotationComposer get userId {
    final $$UsersTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.userId,
      referencedTable: $db.users,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$UsersTableAnnotationComposer(
            $db: $db,
            $table: $db.users,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$AppSettingsTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AppSettingsTableTable,
          AppSettingsRow,
          $$AppSettingsTableTableFilterComposer,
          $$AppSettingsTableTableOrderingComposer,
          $$AppSettingsTableTableAnnotationComposer,
          $$AppSettingsTableTableCreateCompanionBuilder,
          $$AppSettingsTableTableUpdateCompanionBuilder,
          (AppSettingsRow, $$AppSettingsTableTableReferences),
          AppSettingsRow,
          PrefetchHooks Function({bool userId})
        > {
  $$AppSettingsTableTableTableManager(
    _$AppDatabase db,
    $AppSettingsTableTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AppSettingsTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AppSettingsTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AppSettingsTableTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> userId = const Value.absent(),
                Value<String?> language = const Value.absent(),
                Value<String> themeMode = const Value.absent(),
                Value<String> visionProfile = const Value.absent(),
                Value<String> accent = const Value.absent(),
                Value<double> fontScale = const Value.absent(),
                Value<double> speechRate = const Value.absent(),
                Value<String> aiMode = const Value.absent(),
                Value<int> metricsEnabled = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AppSettingsTableCompanion(
                userId: userId,
                language: language,
                themeMode: themeMode,
                visionProfile: visionProfile,
                accent: accent,
                fontScale: fontScale,
                speechRate: speechRate,
                aiMode: aiMode,
                metricsEnabled: metricsEnabled,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String userId,
                Value<String?> language = const Value.absent(),
                required String themeMode,
                required String visionProfile,
                required String accent,
                required double fontScale,
                required double speechRate,
                required String aiMode,
                required int metricsEnabled,
                Value<int> rowid = const Value.absent(),
              }) => AppSettingsTableCompanion.insert(
                userId: userId,
                language: language,
                themeMode: themeMode,
                visionProfile: visionProfile,
                accent: accent,
                fontScale: fontScale,
                speechRate: speechRate,
                aiMode: aiMode,
                metricsEnabled: metricsEnabled,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AppSettingsTableTable, AppSettingsRow>(table),
                  $$AppSettingsTableTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({userId = false}) {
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
                    if (userId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.userId,
                        referencedTable: $$AppSettingsTableTableReferences
                            ._userIdTable(db),
                        referencedColumn: $$AppSettingsTableTableReferences
                            ._userIdTable(db)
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

typedef $$AppSettingsTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AppSettingsTableTable,
      AppSettingsRow,
      $$AppSettingsTableTableFilterComposer,
      $$AppSettingsTableTableOrderingComposer,
      $$AppSettingsTableTableAnnotationComposer,
      $$AppSettingsTableTableCreateCompanionBuilder,
      $$AppSettingsTableTableUpdateCompanionBuilder,
      (AppSettingsRow, $$AppSettingsTableTableReferences),
      AppSettingsRow,
      PrefetchHooks Function({bool userId})
    >;
typedef $$VisionScreeningResultsTableCreateCompanionBuilder =
    VisionScreeningResultsCompanion Function({
      Value<int> id,
      required String userId,
      required int totalPlates,
      required int correct,
      required String suggestedProfile,
      required String answersJson,
      required int createdAt,
    });
typedef $$VisionScreeningResultsTableUpdateCompanionBuilder =
    VisionScreeningResultsCompanion Function({
      Value<int> id,
      Value<String> userId,
      Value<int> totalPlates,
      Value<int> correct,
      Value<String> suggestedProfile,
      Value<String> answersJson,
      Value<int> createdAt,
    });

final class $$VisionScreeningResultsTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $VisionScreeningResultsTable,
          VisionScreeningResult
        > {
  $$VisionScreeningResultsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $UsersTable _userIdTable(_$AppDatabase db) =>
      db.users.createAlias('vision_screening_results__user_id__users__id');

  $$UsersTableProcessedTableManager get userId {
    final $_column = $_itemColumn<String>('user_id')!;

    final manager = $$UsersTableTableManager(
      $_db,
      $_db.users,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_userIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$VisionScreeningResultsTableFilterComposer
    extends Composer<_$AppDatabase, $VisionScreeningResultsTable> {
  $$VisionScreeningResultsTableFilterComposer({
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

  ColumnFilters<int> get totalPlates => $composableBuilder(
    column: $table.totalPlates,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get correct => $composableBuilder(
    column: $table.correct,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get suggestedProfile => $composableBuilder(
    column: $table.suggestedProfile,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get answersJson => $composableBuilder(
    column: $table.answersJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  $$UsersTableFilterComposer get userId {
    final $$UsersTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.userId,
      referencedTable: $db.users,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$UsersTableFilterComposer(
            $db: $db,
            $table: $db.users,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$VisionScreeningResultsTableOrderingComposer
    extends Composer<_$AppDatabase, $VisionScreeningResultsTable> {
  $$VisionScreeningResultsTableOrderingComposer({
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

  ColumnOrderings<int> get totalPlates => $composableBuilder(
    column: $table.totalPlates,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get correct => $composableBuilder(
    column: $table.correct,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get suggestedProfile => $composableBuilder(
    column: $table.suggestedProfile,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get answersJson => $composableBuilder(
    column: $table.answersJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$UsersTableOrderingComposer get userId {
    final $$UsersTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.userId,
      referencedTable: $db.users,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$UsersTableOrderingComposer(
            $db: $db,
            $table: $db.users,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$VisionScreeningResultsTableAnnotationComposer
    extends Composer<_$AppDatabase, $VisionScreeningResultsTable> {
  $$VisionScreeningResultsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get totalPlates => $composableBuilder(
    column: $table.totalPlates,
    builder: (column) => column,
  );

  GeneratedColumn<int> get correct =>
      $composableBuilder(column: $table.correct, builder: (column) => column);

  GeneratedColumn<String> get suggestedProfile => $composableBuilder(
    column: $table.suggestedProfile,
    builder: (column) => column,
  );

  GeneratedColumn<String> get answersJson => $composableBuilder(
    column: $table.answersJson,
    builder: (column) => column,
  );

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  $$UsersTableAnnotationComposer get userId {
    final $$UsersTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.userId,
      referencedTable: $db.users,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$UsersTableAnnotationComposer(
            $db: $db,
            $table: $db.users,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$VisionScreeningResultsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $VisionScreeningResultsTable,
          VisionScreeningResult,
          $$VisionScreeningResultsTableFilterComposer,
          $$VisionScreeningResultsTableOrderingComposer,
          $$VisionScreeningResultsTableAnnotationComposer,
          $$VisionScreeningResultsTableCreateCompanionBuilder,
          $$VisionScreeningResultsTableUpdateCompanionBuilder,
          (VisionScreeningResult, $$VisionScreeningResultsTableReferences),
          VisionScreeningResult,
          PrefetchHooks Function({bool userId})
        > {
  $$VisionScreeningResultsTableTableManager(
    _$AppDatabase db,
    $VisionScreeningResultsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$VisionScreeningResultsTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer: () =>
              $$VisionScreeningResultsTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$VisionScreeningResultsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> userId = const Value.absent(),
                Value<int> totalPlates = const Value.absent(),
                Value<int> correct = const Value.absent(),
                Value<String> suggestedProfile = const Value.absent(),
                Value<String> answersJson = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
              }) => VisionScreeningResultsCompanion(
                id: id,
                userId: userId,
                totalPlates: totalPlates,
                correct: correct,
                suggestedProfile: suggestedProfile,
                answersJson: answersJson,
                createdAt: createdAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String userId,
                required int totalPlates,
                required int correct,
                required String suggestedProfile,
                required String answersJson,
                required int createdAt,
              }) => VisionScreeningResultsCompanion.insert(
                id: id,
                userId: userId,
                totalPlates: totalPlates,
                correct: correct,
                suggestedProfile: suggestedProfile,
                answersJson: answersJson,
                createdAt: createdAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<
                    $VisionScreeningResultsTable,
                    VisionScreeningResult
                  >(table),
                  $$VisionScreeningResultsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({userId = false}) {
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
                    if (userId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.userId,
                        referencedTable: $$VisionScreeningResultsTableReferences
                            ._userIdTable(db),
                        referencedColumn:
                            $$VisionScreeningResultsTableReferences
                                ._userIdTable(db)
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

typedef $$VisionScreeningResultsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $VisionScreeningResultsTable,
      VisionScreeningResult,
      $$VisionScreeningResultsTableFilterComposer,
      $$VisionScreeningResultsTableOrderingComposer,
      $$VisionScreeningResultsTableAnnotationComposer,
      $$VisionScreeningResultsTableCreateCompanionBuilder,
      $$VisionScreeningResultsTableUpdateCompanionBuilder,
      (VisionScreeningResult, $$VisionScreeningResultsTableReferences),
      VisionScreeningResult,
      PrefetchHooks Function({bool userId})
    >;
typedef $$VisionProfileThemesTableCreateCompanionBuilder =
    VisionProfileThemesCompanion Function({
      required String id,
      required String profile,
      required String mode,
      required int version,
      Value<int> rowid,
    });
typedef $$VisionProfileThemesTableUpdateCompanionBuilder =
    VisionProfileThemesCompanion Function({
      Value<String> id,
      Value<String> profile,
      Value<String> mode,
      Value<int> version,
      Value<int> rowid,
    });

final class $$VisionProfileThemesTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $VisionProfileThemesTable,
          VisionProfileTheme
        > {
  $$VisionProfileThemesTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static MultiTypedResultKey<$ThemeColorTokensTable, List<ThemeColorToken>>
  _themeColorTokensRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.themeColorTokens,
    aliasName: 'vision_profile_themes__id__theme_color_tokens__theme_id',
  );

  $$ThemeColorTokensTableProcessedTableManager get themeColorTokensRefs {
    final manager = $$ThemeColorTokensTableTableManager(
      $_db,
      $_db.themeColorTokens,
    ).filter((f) => f.themeId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _themeColorTokensRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<
    $ColorContrastValidationTable,
    List<ContrastValidationRow>
  >
  _colorContrastValidationRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.colorContrastValidation,
        aliasName:
            'vision_profile_themes__id__color_contrast_validation__theme_id',
      );

  $$ColorContrastValidationTableProcessedTableManager
  get colorContrastValidationRefs {
    final manager = $$ColorContrastValidationTableTableManager(
      $_db,
      $_db.colorContrastValidation,
    ).filter((f) => f.themeId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _colorContrastValidationRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$VisionProfileThemesTableFilterComposer
    extends Composer<_$AppDatabase, $VisionProfileThemesTable> {
  $$VisionProfileThemesTableFilterComposer({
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

  ColumnFilters<String> get profile => $composableBuilder(
    column: $table.profile,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get mode => $composableBuilder(
    column: $table.mode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> themeColorTokensRefs(
    Expression<bool> Function($$ThemeColorTokensTableFilterComposer f) f,
  ) {
    final $$ThemeColorTokensTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.themeColorTokens,
      getReferencedColumn: (t) => t.themeId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ThemeColorTokensTableFilterComposer(
            $db: $db,
            $table: $db.themeColorTokens,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> colorContrastValidationRefs(
    Expression<bool> Function($$ColorContrastValidationTableFilterComposer f) f,
  ) {
    final $$ColorContrastValidationTableFilterComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.colorContrastValidation,
          getReferencedColumn: (t) => t.themeId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$ColorContrastValidationTableFilterComposer(
                $db: $db,
                $table: $db.colorContrastValidation,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }
}

class $$VisionProfileThemesTableOrderingComposer
    extends Composer<_$AppDatabase, $VisionProfileThemesTable> {
  $$VisionProfileThemesTableOrderingComposer({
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

  ColumnOrderings<String> get profile => $composableBuilder(
    column: $table.profile,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get mode => $composableBuilder(
    column: $table.mode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$VisionProfileThemesTableAnnotationComposer
    extends Composer<_$AppDatabase, $VisionProfileThemesTable> {
  $$VisionProfileThemesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get profile =>
      $composableBuilder(column: $table.profile, builder: (column) => column);

  GeneratedColumn<String> get mode =>
      $composableBuilder(column: $table.mode, builder: (column) => column);

  GeneratedColumn<int> get version =>
      $composableBuilder(column: $table.version, builder: (column) => column);

  Expression<T> themeColorTokensRefs<T extends Object>(
    Expression<T> Function($$ThemeColorTokensTableAnnotationComposer a) f,
  ) {
    final $$ThemeColorTokensTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.themeColorTokens,
      getReferencedColumn: (t) => t.themeId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ThemeColorTokensTableAnnotationComposer(
            $db: $db,
            $table: $db.themeColorTokens,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> colorContrastValidationRefs<T extends Object>(
    Expression<T> Function($$ColorContrastValidationTableAnnotationComposer a)
    f,
  ) {
    final $$ColorContrastValidationTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.colorContrastValidation,
          getReferencedColumn: (t) => t.themeId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$ColorContrastValidationTableAnnotationComposer(
                $db: $db,
                $table: $db.colorContrastValidation,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }
}

class $$VisionProfileThemesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $VisionProfileThemesTable,
          VisionProfileTheme,
          $$VisionProfileThemesTableFilterComposer,
          $$VisionProfileThemesTableOrderingComposer,
          $$VisionProfileThemesTableAnnotationComposer,
          $$VisionProfileThemesTableCreateCompanionBuilder,
          $$VisionProfileThemesTableUpdateCompanionBuilder,
          (VisionProfileTheme, $$VisionProfileThemesTableReferences),
          VisionProfileTheme,
          PrefetchHooks Function({
            bool themeColorTokensRefs,
            bool colorContrastValidationRefs,
          })
        > {
  $$VisionProfileThemesTableTableManager(
    _$AppDatabase db,
    $VisionProfileThemesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$VisionProfileThemesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$VisionProfileThemesTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$VisionProfileThemesTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> profile = const Value.absent(),
                Value<String> mode = const Value.absent(),
                Value<int> version = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => VisionProfileThemesCompanion(
                id: id,
                profile: profile,
                mode: mode,
                version: version,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String profile,
                required String mode,
                required int version,
                Value<int> rowid = const Value.absent(),
              }) => VisionProfileThemesCompanion.insert(
                id: id,
                profile: profile,
                mode: mode,
                version: version,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$VisionProfileThemesTable, VisionProfileTheme>(
                    table,
                  ),
                  $$VisionProfileThemesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                themeColorTokensRefs = false,
                colorContrastValidationRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (themeColorTokensRefs) db.themeColorTokens,
                    if (colorContrastValidationRefs) db.colorContrastValidation,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (themeColorTokensRefs)
                        await $_getPrefetchedDataByColumns<
                          VisionProfileTheme,
                          $VisionProfileThemesTable,
                          ThemeColorToken,
                          $ThemeColorTokensTable
                        >(
                          currentTable: table,
                          referencedTable: $$VisionProfileThemesTableReferences
                              ._themeColorTokensRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$VisionProfileThemesTableReferences(
                                db,
                                table,
                                p0,
                              ).themeColorTokensRefs,
                          currentColumn: 'id',
                          referencedColumn: 'theme_id',
                          typedResults: items,
                        ),
                      if (colorContrastValidationRefs)
                        await $_getPrefetchedDataByColumns<
                          VisionProfileTheme,
                          $VisionProfileThemesTable,
                          ContrastValidationRow,
                          $ColorContrastValidationTable
                        >(
                          currentTable: table,
                          referencedTable: $$VisionProfileThemesTableReferences
                              ._colorContrastValidationRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$VisionProfileThemesTableReferences(
                                db,
                                table,
                                p0,
                              ).colorContrastValidationRefs,
                          currentColumn: 'id',
                          referencedColumn: 'theme_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$VisionProfileThemesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $VisionProfileThemesTable,
      VisionProfileTheme,
      $$VisionProfileThemesTableFilterComposer,
      $$VisionProfileThemesTableOrderingComposer,
      $$VisionProfileThemesTableAnnotationComposer,
      $$VisionProfileThemesTableCreateCompanionBuilder,
      $$VisionProfileThemesTableUpdateCompanionBuilder,
      (VisionProfileTheme, $$VisionProfileThemesTableReferences),
      VisionProfileTheme,
      PrefetchHooks Function({
        bool themeColorTokensRefs,
        bool colorContrastValidationRefs,
      })
    >;
typedef $$ThemeColorTokensTableCreateCompanionBuilder =
    ThemeColorTokensCompanion Function({
      Value<int> id,
      required String themeId,
      required String token,
      required String hex,
      required int r,
      required int g,
      required int b,
    });
typedef $$ThemeColorTokensTableUpdateCompanionBuilder =
    ThemeColorTokensCompanion Function({
      Value<int> id,
      Value<String> themeId,
      Value<String> token,
      Value<String> hex,
      Value<int> r,
      Value<int> g,
      Value<int> b,
    });

final class $$ThemeColorTokensTableReferences
    extends
        BaseReferences<_$AppDatabase, $ThemeColorTokensTable, ThemeColorToken> {
  $$ThemeColorTokensTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $VisionProfileThemesTable _themeIdTable(_$AppDatabase db) => db
      .visionProfileThemes
      .createAlias('theme_color_tokens__theme_id__vision_profile_themes__id');

  $$VisionProfileThemesTableProcessedTableManager get themeId {
    final $_column = $_itemColumn<String>('theme_id')!;

    final manager = $$VisionProfileThemesTableTableManager(
      $_db,
      $_db.visionProfileThemes,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_themeIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$ThemeColorTokensTableFilterComposer
    extends Composer<_$AppDatabase, $ThemeColorTokensTable> {
  $$ThemeColorTokensTableFilterComposer({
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

  ColumnFilters<String> get token => $composableBuilder(
    column: $table.token,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get hex => $composableBuilder(
    column: $table.hex,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get r => $composableBuilder(
    column: $table.r,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get g => $composableBuilder(
    column: $table.g,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get b => $composableBuilder(
    column: $table.b,
    builder: (column) => ColumnFilters(column),
  );

  $$VisionProfileThemesTableFilterComposer get themeId {
    final $$VisionProfileThemesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.themeId,
      referencedTable: $db.visionProfileThemes,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$VisionProfileThemesTableFilterComposer(
            $db: $db,
            $table: $db.visionProfileThemes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ThemeColorTokensTableOrderingComposer
    extends Composer<_$AppDatabase, $ThemeColorTokensTable> {
  $$ThemeColorTokensTableOrderingComposer({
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

  ColumnOrderings<String> get token => $composableBuilder(
    column: $table.token,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get hex => $composableBuilder(
    column: $table.hex,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get r => $composableBuilder(
    column: $table.r,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get g => $composableBuilder(
    column: $table.g,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get b => $composableBuilder(
    column: $table.b,
    builder: (column) => ColumnOrderings(column),
  );

  $$VisionProfileThemesTableOrderingComposer get themeId {
    final $$VisionProfileThemesTableOrderingComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.themeId,
          referencedTable: $db.visionProfileThemes,
          getReferencedColumn: (t) => t.id,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$VisionProfileThemesTableOrderingComposer(
                $db: $db,
                $table: $db.visionProfileThemes,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return composer;
  }
}

class $$ThemeColorTokensTableAnnotationComposer
    extends Composer<_$AppDatabase, $ThemeColorTokensTable> {
  $$ThemeColorTokensTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get token =>
      $composableBuilder(column: $table.token, builder: (column) => column);

  GeneratedColumn<String> get hex =>
      $composableBuilder(column: $table.hex, builder: (column) => column);

  GeneratedColumn<int> get r =>
      $composableBuilder(column: $table.r, builder: (column) => column);

  GeneratedColumn<int> get g =>
      $composableBuilder(column: $table.g, builder: (column) => column);

  GeneratedColumn<int> get b =>
      $composableBuilder(column: $table.b, builder: (column) => column);

  $$VisionProfileThemesTableAnnotationComposer get themeId {
    final $$VisionProfileThemesTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.themeId,
          referencedTable: $db.visionProfileThemes,
          getReferencedColumn: (t) => t.id,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$VisionProfileThemesTableAnnotationComposer(
                $db: $db,
                $table: $db.visionProfileThemes,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return composer;
  }
}

class $$ThemeColorTokensTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ThemeColorTokensTable,
          ThemeColorToken,
          $$ThemeColorTokensTableFilterComposer,
          $$ThemeColorTokensTableOrderingComposer,
          $$ThemeColorTokensTableAnnotationComposer,
          $$ThemeColorTokensTableCreateCompanionBuilder,
          $$ThemeColorTokensTableUpdateCompanionBuilder,
          (ThemeColorToken, $$ThemeColorTokensTableReferences),
          ThemeColorToken,
          PrefetchHooks Function({bool themeId})
        > {
  $$ThemeColorTokensTableTableManager(
    _$AppDatabase db,
    $ThemeColorTokensTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ThemeColorTokensTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ThemeColorTokensTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ThemeColorTokensTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> themeId = const Value.absent(),
                Value<String> token = const Value.absent(),
                Value<String> hex = const Value.absent(),
                Value<int> r = const Value.absent(),
                Value<int> g = const Value.absent(),
                Value<int> b = const Value.absent(),
              }) => ThemeColorTokensCompanion(
                id: id,
                themeId: themeId,
                token: token,
                hex: hex,
                r: r,
                g: g,
                b: b,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String themeId,
                required String token,
                required String hex,
                required int r,
                required int g,
                required int b,
              }) => ThemeColorTokensCompanion.insert(
                id: id,
                themeId: themeId,
                token: token,
                hex: hex,
                r: r,
                g: g,
                b: b,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ThemeColorTokensTable, ThemeColorToken>(table),
                  $$ThemeColorTokensTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({themeId = false}) {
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
                    if (themeId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.themeId,
                        referencedTable: $$ThemeColorTokensTableReferences
                            ._themeIdTable(db),
                        referencedColumn: $$ThemeColorTokensTableReferences
                            ._themeIdTable(db)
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

typedef $$ThemeColorTokensTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ThemeColorTokensTable,
      ThemeColorToken,
      $$ThemeColorTokensTableFilterComposer,
      $$ThemeColorTokensTableOrderingComposer,
      $$ThemeColorTokensTableAnnotationComposer,
      $$ThemeColorTokensTableCreateCompanionBuilder,
      $$ThemeColorTokensTableUpdateCompanionBuilder,
      (ThemeColorToken, $$ThemeColorTokensTableReferences),
      ThemeColorToken,
      PrefetchHooks Function({bool themeId})
    >;
typedef $$ColorContrastValidationTableCreateCompanionBuilder =
    ColorContrastValidationCompanion Function({
      Value<int> id,
      required String themeId,
      required String fgToken,
      required String bgToken,
      required double ratio,
      required double requiredRatio,
      required int passed,
      required int checkedAt,
    });
typedef $$ColorContrastValidationTableUpdateCompanionBuilder =
    ColorContrastValidationCompanion Function({
      Value<int> id,
      Value<String> themeId,
      Value<String> fgToken,
      Value<String> bgToken,
      Value<double> ratio,
      Value<double> requiredRatio,
      Value<int> passed,
      Value<int> checkedAt,
    });

final class $$ColorContrastValidationTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $ColorContrastValidationTable,
          ContrastValidationRow
        > {
  $$ColorContrastValidationTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $VisionProfileThemesTable _themeIdTable(_$AppDatabase db) =>
      db.visionProfileThemes.createAlias(
        'color_contrast_validation__theme_id__vision_profile_themes__id',
      );

  $$VisionProfileThemesTableProcessedTableManager get themeId {
    final $_column = $_itemColumn<String>('theme_id')!;

    final manager = $$VisionProfileThemesTableTableManager(
      $_db,
      $_db.visionProfileThemes,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_themeIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$ColorContrastValidationTableFilterComposer
    extends Composer<_$AppDatabase, $ColorContrastValidationTable> {
  $$ColorContrastValidationTableFilterComposer({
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

  ColumnFilters<String> get fgToken => $composableBuilder(
    column: $table.fgToken,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get bgToken => $composableBuilder(
    column: $table.bgToken,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get ratio => $composableBuilder(
    column: $table.ratio,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get requiredRatio => $composableBuilder(
    column: $table.requiredRatio,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get passed => $composableBuilder(
    column: $table.passed,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get checkedAt => $composableBuilder(
    column: $table.checkedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$VisionProfileThemesTableFilterComposer get themeId {
    final $$VisionProfileThemesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.themeId,
      referencedTable: $db.visionProfileThemes,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$VisionProfileThemesTableFilterComposer(
            $db: $db,
            $table: $db.visionProfileThemes,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ColorContrastValidationTableOrderingComposer
    extends Composer<_$AppDatabase, $ColorContrastValidationTable> {
  $$ColorContrastValidationTableOrderingComposer({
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

  ColumnOrderings<String> get fgToken => $composableBuilder(
    column: $table.fgToken,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get bgToken => $composableBuilder(
    column: $table.bgToken,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get ratio => $composableBuilder(
    column: $table.ratio,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get requiredRatio => $composableBuilder(
    column: $table.requiredRatio,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get passed => $composableBuilder(
    column: $table.passed,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get checkedAt => $composableBuilder(
    column: $table.checkedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$VisionProfileThemesTableOrderingComposer get themeId {
    final $$VisionProfileThemesTableOrderingComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.themeId,
          referencedTable: $db.visionProfileThemes,
          getReferencedColumn: (t) => t.id,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$VisionProfileThemesTableOrderingComposer(
                $db: $db,
                $table: $db.visionProfileThemes,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return composer;
  }
}

class $$ColorContrastValidationTableAnnotationComposer
    extends Composer<_$AppDatabase, $ColorContrastValidationTable> {
  $$ColorContrastValidationTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get fgToken =>
      $composableBuilder(column: $table.fgToken, builder: (column) => column);

  GeneratedColumn<String> get bgToken =>
      $composableBuilder(column: $table.bgToken, builder: (column) => column);

  GeneratedColumn<double> get ratio =>
      $composableBuilder(column: $table.ratio, builder: (column) => column);

  GeneratedColumn<double> get requiredRatio => $composableBuilder(
    column: $table.requiredRatio,
    builder: (column) => column,
  );

  GeneratedColumn<int> get passed =>
      $composableBuilder(column: $table.passed, builder: (column) => column);

  GeneratedColumn<int> get checkedAt =>
      $composableBuilder(column: $table.checkedAt, builder: (column) => column);

  $$VisionProfileThemesTableAnnotationComposer get themeId {
    final $$VisionProfileThemesTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.themeId,
          referencedTable: $db.visionProfileThemes,
          getReferencedColumn: (t) => t.id,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$VisionProfileThemesTableAnnotationComposer(
                $db: $db,
                $table: $db.visionProfileThemes,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return composer;
  }
}

class $$ColorContrastValidationTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ColorContrastValidationTable,
          ContrastValidationRow,
          $$ColorContrastValidationTableFilterComposer,
          $$ColorContrastValidationTableOrderingComposer,
          $$ColorContrastValidationTableAnnotationComposer,
          $$ColorContrastValidationTableCreateCompanionBuilder,
          $$ColorContrastValidationTableUpdateCompanionBuilder,
          (ContrastValidationRow, $$ColorContrastValidationTableReferences),
          ContrastValidationRow,
          PrefetchHooks Function({bool themeId})
        > {
  $$ColorContrastValidationTableTableManager(
    _$AppDatabase db,
    $ColorContrastValidationTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ColorContrastValidationTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer: () =>
              $$ColorContrastValidationTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$ColorContrastValidationTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> themeId = const Value.absent(),
                Value<String> fgToken = const Value.absent(),
                Value<String> bgToken = const Value.absent(),
                Value<double> ratio = const Value.absent(),
                Value<double> requiredRatio = const Value.absent(),
                Value<int> passed = const Value.absent(),
                Value<int> checkedAt = const Value.absent(),
              }) => ColorContrastValidationCompanion(
                id: id,
                themeId: themeId,
                fgToken: fgToken,
                bgToken: bgToken,
                ratio: ratio,
                requiredRatio: requiredRatio,
                passed: passed,
                checkedAt: checkedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String themeId,
                required String fgToken,
                required String bgToken,
                required double ratio,
                required double requiredRatio,
                required int passed,
                required int checkedAt,
              }) => ColorContrastValidationCompanion.insert(
                id: id,
                themeId: themeId,
                fgToken: fgToken,
                bgToken: bgToken,
                ratio: ratio,
                requiredRatio: requiredRatio,
                passed: passed,
                checkedAt: checkedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<
                    $ColorContrastValidationTable,
                    ContrastValidationRow
                  >(table),
                  $$ColorContrastValidationTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({themeId = false}) {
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
                    if (themeId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.themeId,
                        referencedTable:
                            $$ColorContrastValidationTableReferences
                                ._themeIdTable(db),
                        referencedColumn:
                            $$ColorContrastValidationTableReferences
                                ._themeIdTable(db)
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

typedef $$ColorContrastValidationTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ColorContrastValidationTable,
      ContrastValidationRow,
      $$ColorContrastValidationTableFilterComposer,
      $$ColorContrastValidationTableOrderingComposer,
      $$ColorContrastValidationTableAnnotationComposer,
      $$ColorContrastValidationTableCreateCompanionBuilder,
      $$ColorContrastValidationTableUpdateCompanionBuilder,
      (ContrastValidationRow, $$ColorContrastValidationTableReferences),
      ContrastValidationRow,
      PrefetchHooks Function({bool themeId})
    >;
typedef $$ColorReferencesTableCreateCompanionBuilder =
    ColorReferencesCompanion Function({
      Value<int> id,
      required String key,
      required String nameTh,
      required String nameEn,
      required String hex,
      required double l,
      required double a,
      required double b,
      required String colorsymCode,
      required String family,
    });
typedef $$ColorReferencesTableUpdateCompanionBuilder =
    ColorReferencesCompanion Function({
      Value<int> id,
      Value<String> key,
      Value<String> nameTh,
      Value<String> nameEn,
      Value<String> hex,
      Value<double> l,
      Value<double> a,
      Value<double> b,
      Value<String> colorsymCode,
      Value<String> family,
    });

final class $$ColorReferencesTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $ColorReferencesTable,
          ColorReferenceRow
        > {
  $$ColorReferencesTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static MultiTypedResultKey<$ColorAnalysisTable, List<ColorAnalysisRow>>
  _colorAnalysisRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.colorAnalysis,
    aliasName: 'color_references__id__color_analysis__reference_id',
  );

  $$ColorAnalysisTableProcessedTableManager get colorAnalysisRefs {
    final manager = $$ColorAnalysisTableTableManager(
      $_db,
      $_db.colorAnalysis,
    ).filter((f) => f.referenceId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_colorAnalysisRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$ColorReferencesTableFilterComposer
    extends Composer<_$AppDatabase, $ColorReferencesTable> {
  $$ColorReferencesTableFilterComposer({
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

  ColumnFilters<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nameTh => $composableBuilder(
    column: $table.nameTh,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get nameEn => $composableBuilder(
    column: $table.nameEn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get hex => $composableBuilder(
    column: $table.hex,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get l => $composableBuilder(
    column: $table.l,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get a => $composableBuilder(
    column: $table.a,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get b => $composableBuilder(
    column: $table.b,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get colorsymCode => $composableBuilder(
    column: $table.colorsymCode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get family => $composableBuilder(
    column: $table.family,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> colorAnalysisRefs(
    Expression<bool> Function($$ColorAnalysisTableFilterComposer f) f,
  ) {
    final $$ColorAnalysisTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.colorAnalysis,
      getReferencedColumn: (t) => t.referenceId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ColorAnalysisTableFilterComposer(
            $db: $db,
            $table: $db.colorAnalysis,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ColorReferencesTableOrderingComposer
    extends Composer<_$AppDatabase, $ColorReferencesTable> {
  $$ColorReferencesTableOrderingComposer({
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

  ColumnOrderings<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nameTh => $composableBuilder(
    column: $table.nameTh,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get nameEn => $composableBuilder(
    column: $table.nameEn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get hex => $composableBuilder(
    column: $table.hex,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get l => $composableBuilder(
    column: $table.l,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get a => $composableBuilder(
    column: $table.a,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get b => $composableBuilder(
    column: $table.b,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get colorsymCode => $composableBuilder(
    column: $table.colorsymCode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get family => $composableBuilder(
    column: $table.family,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ColorReferencesTableAnnotationComposer
    extends Composer<_$AppDatabase, $ColorReferencesTable> {
  $$ColorReferencesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get key =>
      $composableBuilder(column: $table.key, builder: (column) => column);

  GeneratedColumn<String> get nameTh =>
      $composableBuilder(column: $table.nameTh, builder: (column) => column);

  GeneratedColumn<String> get nameEn =>
      $composableBuilder(column: $table.nameEn, builder: (column) => column);

  GeneratedColumn<String> get hex =>
      $composableBuilder(column: $table.hex, builder: (column) => column);

  GeneratedColumn<double> get l =>
      $composableBuilder(column: $table.l, builder: (column) => column);

  GeneratedColumn<double> get a =>
      $composableBuilder(column: $table.a, builder: (column) => column);

  GeneratedColumn<double> get b =>
      $composableBuilder(column: $table.b, builder: (column) => column);

  GeneratedColumn<String> get colorsymCode => $composableBuilder(
    column: $table.colorsymCode,
    builder: (column) => column,
  );

  GeneratedColumn<String> get family =>
      $composableBuilder(column: $table.family, builder: (column) => column);

  Expression<T> colorAnalysisRefs<T extends Object>(
    Expression<T> Function($$ColorAnalysisTableAnnotationComposer a) f,
  ) {
    final $$ColorAnalysisTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.colorAnalysis,
      getReferencedColumn: (t) => t.referenceId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ColorAnalysisTableAnnotationComposer(
            $db: $db,
            $table: $db.colorAnalysis,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ColorReferencesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ColorReferencesTable,
          ColorReferenceRow,
          $$ColorReferencesTableFilterComposer,
          $$ColorReferencesTableOrderingComposer,
          $$ColorReferencesTableAnnotationComposer,
          $$ColorReferencesTableCreateCompanionBuilder,
          $$ColorReferencesTableUpdateCompanionBuilder,
          (ColorReferenceRow, $$ColorReferencesTableReferences),
          ColorReferenceRow,
          PrefetchHooks Function({bool colorAnalysisRefs})
        > {
  $$ColorReferencesTableTableManager(
    _$AppDatabase db,
    $ColorReferencesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ColorReferencesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ColorReferencesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ColorReferencesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> key = const Value.absent(),
                Value<String> nameTh = const Value.absent(),
                Value<String> nameEn = const Value.absent(),
                Value<String> hex = const Value.absent(),
                Value<double> l = const Value.absent(),
                Value<double> a = const Value.absent(),
                Value<double> b = const Value.absent(),
                Value<String> colorsymCode = const Value.absent(),
                Value<String> family = const Value.absent(),
              }) => ColorReferencesCompanion(
                id: id,
                key: key,
                nameTh: nameTh,
                nameEn: nameEn,
                hex: hex,
                l: l,
                a: a,
                b: b,
                colorsymCode: colorsymCode,
                family: family,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String key,
                required String nameTh,
                required String nameEn,
                required String hex,
                required double l,
                required double a,
                required double b,
                required String colorsymCode,
                required String family,
              }) => ColorReferencesCompanion.insert(
                id: id,
                key: key,
                nameTh: nameTh,
                nameEn: nameEn,
                hex: hex,
                l: l,
                a: a,
                b: b,
                colorsymCode: colorsymCode,
                family: family,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ColorReferencesTable, ColorReferenceRow>(table),
                  $$ColorReferencesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({colorAnalysisRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (colorAnalysisRefs) db.colorAnalysis,
              ],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (colorAnalysisRefs)
                    await $_getPrefetchedDataByColumns<
                      ColorReferenceRow,
                      $ColorReferencesTable,
                      ColorAnalysisRow,
                      $ColorAnalysisTable
                    >(
                      currentTable: table,
                      referencedTable: $$ColorReferencesTableReferences
                          ._colorAnalysisRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$ColorReferencesTableReferences(
                            db,
                            table,
                            p0,
                          ).colorAnalysisRefs,
                      currentColumn: 'id',
                      referencedColumn: 'reference_id',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$ColorReferencesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ColorReferencesTable,
      ColorReferenceRow,
      $$ColorReferencesTableFilterComposer,
      $$ColorReferencesTableOrderingComposer,
      $$ColorReferencesTableAnnotationComposer,
      $$ColorReferencesTableCreateCompanionBuilder,
      $$ColorReferencesTableUpdateCompanionBuilder,
      (ColorReferenceRow, $$ColorReferencesTableReferences),
      ColorReferenceRow,
      PrefetchHooks Function({bool colorAnalysisRefs})
    >;
typedef $$AnalysisHistoryTableCreateCompanionBuilder =
    AnalysisHistoryCompanion Function({
      Value<int> id,
      required String userId,
      required String feature,
      Value<String?> imagePath,
      required String summaryTh,
      required String summaryEn,
      required int createdAt,
    });
typedef $$AnalysisHistoryTableUpdateCompanionBuilder =
    AnalysisHistoryCompanion Function({
      Value<int> id,
      Value<String> userId,
      Value<String> feature,
      Value<String?> imagePath,
      Value<String> summaryTh,
      Value<String> summaryEn,
      Value<int> createdAt,
    });

final class $$AnalysisHistoryTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $AnalysisHistoryTable,
          AnalysisHistoryRow
        > {
  $$AnalysisHistoryTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $UsersTable _userIdTable(_$AppDatabase db) =>
      db.users.createAlias('analysis_history__user_id__users__id');

  $$UsersTableProcessedTableManager get userId {
    final $_column = $_itemColumn<String>('user_id')!;

    final manager = $$UsersTableTableManager(
      $_db,
      $_db.users,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_userIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$ColorAnalysisTable, List<ColorAnalysisRow>>
  _colorAnalysisRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.colorAnalysis,
    aliasName: 'analysis_history__id__color_analysis__history_id',
  );

  $$ColorAnalysisTableProcessedTableManager get colorAnalysisRefs {
    final manager = $$ColorAnalysisTableTableManager(
      $_db,
      $_db.colorAnalysis,
    ).filter((f) => f.historyId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_colorAnalysisRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$FoodAnalysisTable, List<FoodAnalysisRow>>
  _foodAnalysisRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.foodAnalysis,
    aliasName: 'analysis_history__id__food_analysis__history_id',
  );

  $$FoodAnalysisTableProcessedTableManager get foodAnalysisRefs {
    final manager = $$FoodAnalysisTableTableManager(
      $_db,
      $_db.foodAnalysis,
    ).filter((f) => f.historyId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_foodAnalysisRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$FashionAnalysisTable, List<FashionAnalysisRow>>
  _fashionAnalysisRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.fashionAnalysis,
    aliasName: 'analysis_history__id__fashion_analysis__history_id',
  );

  $$FashionAnalysisTableProcessedTableManager get fashionAnalysisRefs {
    final manager = $$FashionAnalysisTableTableManager(
      $_db,
      $_db.fashionAnalysis,
    ).filter((f) => f.historyId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _fashionAnalysisRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$TrafficAnalysisTable, List<TrafficAnalysisRow>>
  _trafficAnalysisRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.trafficAnalysis,
    aliasName: 'analysis_history__id__traffic_analysis__history_id',
  );

  $$TrafficAnalysisTableProcessedTableManager get trafficAnalysisRefs {
    final manager = $$TrafficAnalysisTableTableManager(
      $_db,
      $_db.trafficAnalysis,
    ).filter((f) => f.historyId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _trafficAnalysisRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$AiProcessingLogsTable, List<AiProcessingLog>>
  _aiProcessingLogsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.aiProcessingLogs,
    aliasName: 'analysis_history__id__ai_processing_logs__history_id',
  );

  $$AiProcessingLogsTableProcessedTableManager get aiProcessingLogsRefs {
    final manager = $$AiProcessingLogsTableTableManager(
      $_db,
      $_db.aiProcessingLogs,
    ).filter((f) => f.historyId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _aiProcessingLogsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$AnalysisHistoryTableFilterComposer
    extends Composer<_$AppDatabase, $AnalysisHistoryTable> {
  $$AnalysisHistoryTableFilterComposer({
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

  ColumnFilters<String> get feature => $composableBuilder(
    column: $table.feature,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get imagePath => $composableBuilder(
    column: $table.imagePath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get summaryTh => $composableBuilder(
    column: $table.summaryTh,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get summaryEn => $composableBuilder(
    column: $table.summaryEn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  $$UsersTableFilterComposer get userId {
    final $$UsersTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.userId,
      referencedTable: $db.users,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$UsersTableFilterComposer(
            $db: $db,
            $table: $db.users,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> colorAnalysisRefs(
    Expression<bool> Function($$ColorAnalysisTableFilterComposer f) f,
  ) {
    final $$ColorAnalysisTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.colorAnalysis,
      getReferencedColumn: (t) => t.historyId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ColorAnalysisTableFilterComposer(
            $db: $db,
            $table: $db.colorAnalysis,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> foodAnalysisRefs(
    Expression<bool> Function($$FoodAnalysisTableFilterComposer f) f,
  ) {
    final $$FoodAnalysisTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.foodAnalysis,
      getReferencedColumn: (t) => t.historyId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FoodAnalysisTableFilterComposer(
            $db: $db,
            $table: $db.foodAnalysis,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> fashionAnalysisRefs(
    Expression<bool> Function($$FashionAnalysisTableFilterComposer f) f,
  ) {
    final $$FashionAnalysisTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.fashionAnalysis,
      getReferencedColumn: (t) => t.historyId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FashionAnalysisTableFilterComposer(
            $db: $db,
            $table: $db.fashionAnalysis,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> trafficAnalysisRefs(
    Expression<bool> Function($$TrafficAnalysisTableFilterComposer f) f,
  ) {
    final $$TrafficAnalysisTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.trafficAnalysis,
      getReferencedColumn: (t) => t.historyId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TrafficAnalysisTableFilterComposer(
            $db: $db,
            $table: $db.trafficAnalysis,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> aiProcessingLogsRefs(
    Expression<bool> Function($$AiProcessingLogsTableFilterComposer f) f,
  ) {
    final $$AiProcessingLogsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.aiProcessingLogs,
      getReferencedColumn: (t) => t.historyId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AiProcessingLogsTableFilterComposer(
            $db: $db,
            $table: $db.aiProcessingLogs,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$AnalysisHistoryTableOrderingComposer
    extends Composer<_$AppDatabase, $AnalysisHistoryTable> {
  $$AnalysisHistoryTableOrderingComposer({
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

  ColumnOrderings<String> get feature => $composableBuilder(
    column: $table.feature,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get imagePath => $composableBuilder(
    column: $table.imagePath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get summaryTh => $composableBuilder(
    column: $table.summaryTh,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get summaryEn => $composableBuilder(
    column: $table.summaryEn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$UsersTableOrderingComposer get userId {
    final $$UsersTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.userId,
      referencedTable: $db.users,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$UsersTableOrderingComposer(
            $db: $db,
            $table: $db.users,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$AnalysisHistoryTableAnnotationComposer
    extends Composer<_$AppDatabase, $AnalysisHistoryTable> {
  $$AnalysisHistoryTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get feature =>
      $composableBuilder(column: $table.feature, builder: (column) => column);

  GeneratedColumn<String> get imagePath =>
      $composableBuilder(column: $table.imagePath, builder: (column) => column);

  GeneratedColumn<String> get summaryTh =>
      $composableBuilder(column: $table.summaryTh, builder: (column) => column);

  GeneratedColumn<String> get summaryEn =>
      $composableBuilder(column: $table.summaryEn, builder: (column) => column);

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  $$UsersTableAnnotationComposer get userId {
    final $$UsersTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.userId,
      referencedTable: $db.users,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$UsersTableAnnotationComposer(
            $db: $db,
            $table: $db.users,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> colorAnalysisRefs<T extends Object>(
    Expression<T> Function($$ColorAnalysisTableAnnotationComposer a) f,
  ) {
    final $$ColorAnalysisTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.colorAnalysis,
      getReferencedColumn: (t) => t.historyId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ColorAnalysisTableAnnotationComposer(
            $db: $db,
            $table: $db.colorAnalysis,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> foodAnalysisRefs<T extends Object>(
    Expression<T> Function($$FoodAnalysisTableAnnotationComposer a) f,
  ) {
    final $$FoodAnalysisTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.foodAnalysis,
      getReferencedColumn: (t) => t.historyId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FoodAnalysisTableAnnotationComposer(
            $db: $db,
            $table: $db.foodAnalysis,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> fashionAnalysisRefs<T extends Object>(
    Expression<T> Function($$FashionAnalysisTableAnnotationComposer a) f,
  ) {
    final $$FashionAnalysisTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.fashionAnalysis,
      getReferencedColumn: (t) => t.historyId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$FashionAnalysisTableAnnotationComposer(
            $db: $db,
            $table: $db.fashionAnalysis,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> trafficAnalysisRefs<T extends Object>(
    Expression<T> Function($$TrafficAnalysisTableAnnotationComposer a) f,
  ) {
    final $$TrafficAnalysisTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.trafficAnalysis,
      getReferencedColumn: (t) => t.historyId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TrafficAnalysisTableAnnotationComposer(
            $db: $db,
            $table: $db.trafficAnalysis,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> aiProcessingLogsRefs<T extends Object>(
    Expression<T> Function($$AiProcessingLogsTableAnnotationComposer a) f,
  ) {
    final $$AiProcessingLogsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.aiProcessingLogs,
      getReferencedColumn: (t) => t.historyId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AiProcessingLogsTableAnnotationComposer(
            $db: $db,
            $table: $db.aiProcessingLogs,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$AnalysisHistoryTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AnalysisHistoryTable,
          AnalysisHistoryRow,
          $$AnalysisHistoryTableFilterComposer,
          $$AnalysisHistoryTableOrderingComposer,
          $$AnalysisHistoryTableAnnotationComposer,
          $$AnalysisHistoryTableCreateCompanionBuilder,
          $$AnalysisHistoryTableUpdateCompanionBuilder,
          (AnalysisHistoryRow, $$AnalysisHistoryTableReferences),
          AnalysisHistoryRow,
          PrefetchHooks Function({
            bool userId,
            bool colorAnalysisRefs,
            bool foodAnalysisRefs,
            bool fashionAnalysisRefs,
            bool trafficAnalysisRefs,
            bool aiProcessingLogsRefs,
          })
        > {
  $$AnalysisHistoryTableTableManager(
    _$AppDatabase db,
    $AnalysisHistoryTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AnalysisHistoryTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AnalysisHistoryTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AnalysisHistoryTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> userId = const Value.absent(),
                Value<String> feature = const Value.absent(),
                Value<String?> imagePath = const Value.absent(),
                Value<String> summaryTh = const Value.absent(),
                Value<String> summaryEn = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
              }) => AnalysisHistoryCompanion(
                id: id,
                userId: userId,
                feature: feature,
                imagePath: imagePath,
                summaryTh: summaryTh,
                summaryEn: summaryEn,
                createdAt: createdAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String userId,
                required String feature,
                Value<String?> imagePath = const Value.absent(),
                required String summaryTh,
                required String summaryEn,
                required int createdAt,
              }) => AnalysisHistoryCompanion.insert(
                id: id,
                userId: userId,
                feature: feature,
                imagePath: imagePath,
                summaryTh: summaryTh,
                summaryEn: summaryEn,
                createdAt: createdAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AnalysisHistoryTable, AnalysisHistoryRow>(table),
                  $$AnalysisHistoryTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                userId = false,
                colorAnalysisRefs = false,
                foodAnalysisRefs = false,
                fashionAnalysisRefs = false,
                trafficAnalysisRefs = false,
                aiProcessingLogsRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (colorAnalysisRefs) db.colorAnalysis,
                    if (foodAnalysisRefs) db.foodAnalysis,
                    if (fashionAnalysisRefs) db.fashionAnalysis,
                    if (trafficAnalysisRefs) db.trafficAnalysis,
                    if (aiProcessingLogsRefs) db.aiProcessingLogs,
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
                        if (userId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.userId,
                            referencedTable: $$AnalysisHistoryTableReferences
                                ._userIdTable(db),
                            referencedColumn: $$AnalysisHistoryTableReferences
                                ._userIdTable(db)
                                .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (colorAnalysisRefs)
                        await $_getPrefetchedDataByColumns<
                          AnalysisHistoryRow,
                          $AnalysisHistoryTable,
                          ColorAnalysisRow,
                          $ColorAnalysisTable
                        >(
                          currentTable: table,
                          referencedTable: $$AnalysisHistoryTableReferences
                              ._colorAnalysisRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$AnalysisHistoryTableReferences(
                                db,
                                table,
                                p0,
                              ).colorAnalysisRefs,
                          currentColumn: 'id',
                          referencedColumn: 'history_id',
                          typedResults: items,
                        ),
                      if (foodAnalysisRefs)
                        await $_getPrefetchedDataByColumns<
                          AnalysisHistoryRow,
                          $AnalysisHistoryTable,
                          FoodAnalysisRow,
                          $FoodAnalysisTable
                        >(
                          currentTable: table,
                          referencedTable: $$AnalysisHistoryTableReferences
                              ._foodAnalysisRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$AnalysisHistoryTableReferences(
                                db,
                                table,
                                p0,
                              ).foodAnalysisRefs,
                          currentColumn: 'id',
                          referencedColumn: 'history_id',
                          typedResults: items,
                        ),
                      if (fashionAnalysisRefs)
                        await $_getPrefetchedDataByColumns<
                          AnalysisHistoryRow,
                          $AnalysisHistoryTable,
                          FashionAnalysisRow,
                          $FashionAnalysisTable
                        >(
                          currentTable: table,
                          referencedTable: $$AnalysisHistoryTableReferences
                              ._fashionAnalysisRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$AnalysisHistoryTableReferences(
                                db,
                                table,
                                p0,
                              ).fashionAnalysisRefs,
                          currentColumn: 'id',
                          referencedColumn: 'history_id',
                          typedResults: items,
                        ),
                      if (trafficAnalysisRefs)
                        await $_getPrefetchedDataByColumns<
                          AnalysisHistoryRow,
                          $AnalysisHistoryTable,
                          TrafficAnalysisRow,
                          $TrafficAnalysisTable
                        >(
                          currentTable: table,
                          referencedTable: $$AnalysisHistoryTableReferences
                              ._trafficAnalysisRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$AnalysisHistoryTableReferences(
                                db,
                                table,
                                p0,
                              ).trafficAnalysisRefs,
                          currentColumn: 'id',
                          referencedColumn: 'history_id',
                          typedResults: items,
                        ),
                      if (aiProcessingLogsRefs)
                        await $_getPrefetchedDataByColumns<
                          AnalysisHistoryRow,
                          $AnalysisHistoryTable,
                          AiProcessingLog,
                          $AiProcessingLogsTable
                        >(
                          currentTable: table,
                          referencedTable: $$AnalysisHistoryTableReferences
                              ._aiProcessingLogsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$AnalysisHistoryTableReferences(
                                db,
                                table,
                                p0,
                              ).aiProcessingLogsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'history_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$AnalysisHistoryTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AnalysisHistoryTable,
      AnalysisHistoryRow,
      $$AnalysisHistoryTableFilterComposer,
      $$AnalysisHistoryTableOrderingComposer,
      $$AnalysisHistoryTableAnnotationComposer,
      $$AnalysisHistoryTableCreateCompanionBuilder,
      $$AnalysisHistoryTableUpdateCompanionBuilder,
      (AnalysisHistoryRow, $$AnalysisHistoryTableReferences),
      AnalysisHistoryRow,
      PrefetchHooks Function({
        bool userId,
        bool colorAnalysisRefs,
        bool foodAnalysisRefs,
        bool fashionAnalysisRefs,
        bool trafficAnalysisRefs,
        bool aiProcessingLogsRefs,
      })
    >;
typedef $$ColorAnalysisTableCreateCompanionBuilder =
    ColorAnalysisCompanion Function({
      Value<int> historyId,
      required int r,
      required int g,
      required int b,
      required String hex,
      required double labL,
      required double labA,
      required double labB,
      Value<int?> referenceId,
      required double deltaE,
      required double confidence,
      required String source,
    });
typedef $$ColorAnalysisTableUpdateCompanionBuilder =
    ColorAnalysisCompanion Function({
      Value<int> historyId,
      Value<int> r,
      Value<int> g,
      Value<int> b,
      Value<String> hex,
      Value<double> labL,
      Value<double> labA,
      Value<double> labB,
      Value<int?> referenceId,
      Value<double> deltaE,
      Value<double> confidence,
      Value<String> source,
    });

final class $$ColorAnalysisTableReferences
    extends
        BaseReferences<_$AppDatabase, $ColorAnalysisTable, ColorAnalysisRow> {
  $$ColorAnalysisTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $AnalysisHistoryTable _historyIdTable(_$AppDatabase db) => db
      .analysisHistory
      .createAlias('color_analysis__history_id__analysis_history__id');

  $$AnalysisHistoryTableProcessedTableManager get historyId {
    final $_column = $_itemColumn<int>('history_id')!;

    final manager = $$AnalysisHistoryTableTableManager(
      $_db,
      $_db.analysisHistory,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_historyIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $ColorReferencesTable _referenceIdTable(_$AppDatabase db) => db
      .colorReferences
      .createAlias('color_analysis__reference_id__color_references__id');

  $$ColorReferencesTableProcessedTableManager? get referenceId {
    final $_column = $_itemColumn<int>('reference_id');
    if ($_column == null) return null;
    final manager = $$ColorReferencesTableTableManager(
      $_db,
      $_db.colorReferences,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_referenceIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$ColorAnalysisTableFilterComposer
    extends Composer<_$AppDatabase, $ColorAnalysisTable> {
  $$ColorAnalysisTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get r => $composableBuilder(
    column: $table.r,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get g => $composableBuilder(
    column: $table.g,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get b => $composableBuilder(
    column: $table.b,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get hex => $composableBuilder(
    column: $table.hex,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get labL => $composableBuilder(
    column: $table.labL,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get labA => $composableBuilder(
    column: $table.labA,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get labB => $composableBuilder(
    column: $table.labB,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get deltaE => $composableBuilder(
    column: $table.deltaE,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get confidence => $composableBuilder(
    column: $table.confidence,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnFilters(column),
  );

  $$AnalysisHistoryTableFilterComposer get historyId {
    final $$AnalysisHistoryTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.historyId,
      referencedTable: $db.analysisHistory,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AnalysisHistoryTableFilterComposer(
            $db: $db,
            $table: $db.analysisHistory,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ColorReferencesTableFilterComposer get referenceId {
    final $$ColorReferencesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.referenceId,
      referencedTable: $db.colorReferences,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ColorReferencesTableFilterComposer(
            $db: $db,
            $table: $db.colorReferences,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ColorAnalysisTableOrderingComposer
    extends Composer<_$AppDatabase, $ColorAnalysisTable> {
  $$ColorAnalysisTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get r => $composableBuilder(
    column: $table.r,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get g => $composableBuilder(
    column: $table.g,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get b => $composableBuilder(
    column: $table.b,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get hex => $composableBuilder(
    column: $table.hex,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get labL => $composableBuilder(
    column: $table.labL,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get labA => $composableBuilder(
    column: $table.labA,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get labB => $composableBuilder(
    column: $table.labB,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get deltaE => $composableBuilder(
    column: $table.deltaE,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get confidence => $composableBuilder(
    column: $table.confidence,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnOrderings(column),
  );

  $$AnalysisHistoryTableOrderingComposer get historyId {
    final $$AnalysisHistoryTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.historyId,
      referencedTable: $db.analysisHistory,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AnalysisHistoryTableOrderingComposer(
            $db: $db,
            $table: $db.analysisHistory,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ColorReferencesTableOrderingComposer get referenceId {
    final $$ColorReferencesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.referenceId,
      referencedTable: $db.colorReferences,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ColorReferencesTableOrderingComposer(
            $db: $db,
            $table: $db.colorReferences,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ColorAnalysisTableAnnotationComposer
    extends Composer<_$AppDatabase, $ColorAnalysisTable> {
  $$ColorAnalysisTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get r =>
      $composableBuilder(column: $table.r, builder: (column) => column);

  GeneratedColumn<int> get g =>
      $composableBuilder(column: $table.g, builder: (column) => column);

  GeneratedColumn<int> get b =>
      $composableBuilder(column: $table.b, builder: (column) => column);

  GeneratedColumn<String> get hex =>
      $composableBuilder(column: $table.hex, builder: (column) => column);

  GeneratedColumn<double> get labL =>
      $composableBuilder(column: $table.labL, builder: (column) => column);

  GeneratedColumn<double> get labA =>
      $composableBuilder(column: $table.labA, builder: (column) => column);

  GeneratedColumn<double> get labB =>
      $composableBuilder(column: $table.labB, builder: (column) => column);

  GeneratedColumn<double> get deltaE =>
      $composableBuilder(column: $table.deltaE, builder: (column) => column);

  GeneratedColumn<double> get confidence => $composableBuilder(
    column: $table.confidence,
    builder: (column) => column,
  );

  GeneratedColumn<String> get source =>
      $composableBuilder(column: $table.source, builder: (column) => column);

  $$AnalysisHistoryTableAnnotationComposer get historyId {
    final $$AnalysisHistoryTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.historyId,
      referencedTable: $db.analysisHistory,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AnalysisHistoryTableAnnotationComposer(
            $db: $db,
            $table: $db.analysisHistory,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ColorReferencesTableAnnotationComposer get referenceId {
    final $$ColorReferencesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.referenceId,
      referencedTable: $db.colorReferences,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ColorReferencesTableAnnotationComposer(
            $db: $db,
            $table: $db.colorReferences,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ColorAnalysisTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ColorAnalysisTable,
          ColorAnalysisRow,
          $$ColorAnalysisTableFilterComposer,
          $$ColorAnalysisTableOrderingComposer,
          $$ColorAnalysisTableAnnotationComposer,
          $$ColorAnalysisTableCreateCompanionBuilder,
          $$ColorAnalysisTableUpdateCompanionBuilder,
          (ColorAnalysisRow, $$ColorAnalysisTableReferences),
          ColorAnalysisRow,
          PrefetchHooks Function({bool historyId, bool referenceId})
        > {
  $$ColorAnalysisTableTableManager(_$AppDatabase db, $ColorAnalysisTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ColorAnalysisTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ColorAnalysisTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ColorAnalysisTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> historyId = const Value.absent(),
                Value<int> r = const Value.absent(),
                Value<int> g = const Value.absent(),
                Value<int> b = const Value.absent(),
                Value<String> hex = const Value.absent(),
                Value<double> labL = const Value.absent(),
                Value<double> labA = const Value.absent(),
                Value<double> labB = const Value.absent(),
                Value<int?> referenceId = const Value.absent(),
                Value<double> deltaE = const Value.absent(),
                Value<double> confidence = const Value.absent(),
                Value<String> source = const Value.absent(),
              }) => ColorAnalysisCompanion(
                historyId: historyId,
                r: r,
                g: g,
                b: b,
                hex: hex,
                labL: labL,
                labA: labA,
                labB: labB,
                referenceId: referenceId,
                deltaE: deltaE,
                confidence: confidence,
                source: source,
              ),
          createCompanionCallback:
              ({
                Value<int> historyId = const Value.absent(),
                required int r,
                required int g,
                required int b,
                required String hex,
                required double labL,
                required double labA,
                required double labB,
                Value<int?> referenceId = const Value.absent(),
                required double deltaE,
                required double confidence,
                required String source,
              }) => ColorAnalysisCompanion.insert(
                historyId: historyId,
                r: r,
                g: g,
                b: b,
                hex: hex,
                labL: labL,
                labA: labA,
                labB: labB,
                referenceId: referenceId,
                deltaE: deltaE,
                confidence: confidence,
                source: source,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ColorAnalysisTable, ColorAnalysisRow>(table),
                  $$ColorAnalysisTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({historyId = false, referenceId = false}) {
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
                    if (historyId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.historyId,
                        referencedTable: $$ColorAnalysisTableReferences
                            ._historyIdTable(db),
                        referencedColumn: $$ColorAnalysisTableReferences
                            ._historyIdTable(db)
                            .id,
                      ) as T;
                    }
                    if (referenceId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.referenceId,
                        referencedTable: $$ColorAnalysisTableReferences
                            ._referenceIdTable(db),
                        referencedColumn: $$ColorAnalysisTableReferences
                            ._referenceIdTable(db)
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

typedef $$ColorAnalysisTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ColorAnalysisTable,
      ColorAnalysisRow,
      $$ColorAnalysisTableFilterComposer,
      $$ColorAnalysisTableOrderingComposer,
      $$ColorAnalysisTableAnnotationComposer,
      $$ColorAnalysisTableCreateCompanionBuilder,
      $$ColorAnalysisTableUpdateCompanionBuilder,
      (ColorAnalysisRow, $$ColorAnalysisTableReferences),
      ColorAnalysisRow,
      PrefetchHooks Function({bool historyId, bool referenceId})
    >;
typedef $$FoodAnalysisTableCreateCompanionBuilder =
    FoodAnalysisCompanion Function({
      Value<int> historyId,
      required String foodType,
      required String stage,
      required double confidence,
      required String explanation,
      required String source,
    });
typedef $$FoodAnalysisTableUpdateCompanionBuilder =
    FoodAnalysisCompanion Function({
      Value<int> historyId,
      Value<String> foodType,
      Value<String> stage,
      Value<double> confidence,
      Value<String> explanation,
      Value<String> source,
    });

final class $$FoodAnalysisTableReferences
    extends BaseReferences<_$AppDatabase, $FoodAnalysisTable, FoodAnalysisRow> {
  $$FoodAnalysisTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $AnalysisHistoryTable _historyIdTable(_$AppDatabase db) => db
      .analysisHistory
      .createAlias('food_analysis__history_id__analysis_history__id');

  $$AnalysisHistoryTableProcessedTableManager get historyId {
    final $_column = $_itemColumn<int>('history_id')!;

    final manager = $$AnalysisHistoryTableTableManager(
      $_db,
      $_db.analysisHistory,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_historyIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$FoodAnalysisTableFilterComposer
    extends Composer<_$AppDatabase, $FoodAnalysisTable> {
  $$FoodAnalysisTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get foodType => $composableBuilder(
    column: $table.foodType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get stage => $composableBuilder(
    column: $table.stage,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get confidence => $composableBuilder(
    column: $table.confidence,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get explanation => $composableBuilder(
    column: $table.explanation,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnFilters(column),
  );

  $$AnalysisHistoryTableFilterComposer get historyId {
    final $$AnalysisHistoryTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.historyId,
      referencedTable: $db.analysisHistory,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AnalysisHistoryTableFilterComposer(
            $db: $db,
            $table: $db.analysisHistory,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$FoodAnalysisTableOrderingComposer
    extends Composer<_$AppDatabase, $FoodAnalysisTable> {
  $$FoodAnalysisTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get foodType => $composableBuilder(
    column: $table.foodType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get stage => $composableBuilder(
    column: $table.stage,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get confidence => $composableBuilder(
    column: $table.confidence,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get explanation => $composableBuilder(
    column: $table.explanation,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnOrderings(column),
  );

  $$AnalysisHistoryTableOrderingComposer get historyId {
    final $$AnalysisHistoryTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.historyId,
      referencedTable: $db.analysisHistory,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AnalysisHistoryTableOrderingComposer(
            $db: $db,
            $table: $db.analysisHistory,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$FoodAnalysisTableAnnotationComposer
    extends Composer<_$AppDatabase, $FoodAnalysisTable> {
  $$FoodAnalysisTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get foodType =>
      $composableBuilder(column: $table.foodType, builder: (column) => column);

  GeneratedColumn<String> get stage =>
      $composableBuilder(column: $table.stage, builder: (column) => column);

  GeneratedColumn<double> get confidence => $composableBuilder(
    column: $table.confidence,
    builder: (column) => column,
  );

  GeneratedColumn<String> get explanation => $composableBuilder(
    column: $table.explanation,
    builder: (column) => column,
  );

  GeneratedColumn<String> get source =>
      $composableBuilder(column: $table.source, builder: (column) => column);

  $$AnalysisHistoryTableAnnotationComposer get historyId {
    final $$AnalysisHistoryTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.historyId,
      referencedTable: $db.analysisHistory,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AnalysisHistoryTableAnnotationComposer(
            $db: $db,
            $table: $db.analysisHistory,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$FoodAnalysisTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $FoodAnalysisTable,
          FoodAnalysisRow,
          $$FoodAnalysisTableFilterComposer,
          $$FoodAnalysisTableOrderingComposer,
          $$FoodAnalysisTableAnnotationComposer,
          $$FoodAnalysisTableCreateCompanionBuilder,
          $$FoodAnalysisTableUpdateCompanionBuilder,
          (FoodAnalysisRow, $$FoodAnalysisTableReferences),
          FoodAnalysisRow,
          PrefetchHooks Function({bool historyId})
        > {
  $$FoodAnalysisTableTableManager(_$AppDatabase db, $FoodAnalysisTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$FoodAnalysisTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$FoodAnalysisTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$FoodAnalysisTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> historyId = const Value.absent(),
                Value<String> foodType = const Value.absent(),
                Value<String> stage = const Value.absent(),
                Value<double> confidence = const Value.absent(),
                Value<String> explanation = const Value.absent(),
                Value<String> source = const Value.absent(),
              }) => FoodAnalysisCompanion(
                historyId: historyId,
                foodType: foodType,
                stage: stage,
                confidence: confidence,
                explanation: explanation,
                source: source,
              ),
          createCompanionCallback:
              ({
                Value<int> historyId = const Value.absent(),
                required String foodType,
                required String stage,
                required double confidence,
                required String explanation,
                required String source,
              }) => FoodAnalysisCompanion.insert(
                historyId: historyId,
                foodType: foodType,
                stage: stage,
                confidence: confidence,
                explanation: explanation,
                source: source,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$FoodAnalysisTable, FoodAnalysisRow>(table),
                  $$FoodAnalysisTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({historyId = false}) {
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
                    if (historyId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.historyId,
                        referencedTable: $$FoodAnalysisTableReferences
                            ._historyIdTable(db),
                        referencedColumn: $$FoodAnalysisTableReferences
                            ._historyIdTable(db)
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

typedef $$FoodAnalysisTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $FoodAnalysisTable,
      FoodAnalysisRow,
      $$FoodAnalysisTableFilterComposer,
      $$FoodAnalysisTableOrderingComposer,
      $$FoodAnalysisTableAnnotationComposer,
      $$FoodAnalysisTableCreateCompanionBuilder,
      $$FoodAnalysisTableUpdateCompanionBuilder,
      (FoodAnalysisRow, $$FoodAnalysisTableReferences),
      FoodAnalysisRow,
      PrefetchHooks Function({bool historyId})
    >;
typedef $$FashionAnalysisTableCreateCompanionBuilder =
    FashionAnalysisCompanion Function({
      Value<int> historyId,
      required String mainHex,
      required String mainName,
      required String suggestionsJson,
      required String harmonyRule,
    });
typedef $$FashionAnalysisTableUpdateCompanionBuilder =
    FashionAnalysisCompanion Function({
      Value<int> historyId,
      Value<String> mainHex,
      Value<String> mainName,
      Value<String> suggestionsJson,
      Value<String> harmonyRule,
    });

final class $$FashionAnalysisTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $FashionAnalysisTable,
          FashionAnalysisRow
        > {
  $$FashionAnalysisTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $AnalysisHistoryTable _historyIdTable(_$AppDatabase db) => db
      .analysisHistory
      .createAlias('fashion_analysis__history_id__analysis_history__id');

  $$AnalysisHistoryTableProcessedTableManager get historyId {
    final $_column = $_itemColumn<int>('history_id')!;

    final manager = $$AnalysisHistoryTableTableManager(
      $_db,
      $_db.analysisHistory,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_historyIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$FashionAnalysisTableFilterComposer
    extends Composer<_$AppDatabase, $FashionAnalysisTable> {
  $$FashionAnalysisTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get mainHex => $composableBuilder(
    column: $table.mainHex,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get mainName => $composableBuilder(
    column: $table.mainName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get suggestionsJson => $composableBuilder(
    column: $table.suggestionsJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get harmonyRule => $composableBuilder(
    column: $table.harmonyRule,
    builder: (column) => ColumnFilters(column),
  );

  $$AnalysisHistoryTableFilterComposer get historyId {
    final $$AnalysisHistoryTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.historyId,
      referencedTable: $db.analysisHistory,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AnalysisHistoryTableFilterComposer(
            $db: $db,
            $table: $db.analysisHistory,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$FashionAnalysisTableOrderingComposer
    extends Composer<_$AppDatabase, $FashionAnalysisTable> {
  $$FashionAnalysisTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get mainHex => $composableBuilder(
    column: $table.mainHex,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get mainName => $composableBuilder(
    column: $table.mainName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get suggestionsJson => $composableBuilder(
    column: $table.suggestionsJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get harmonyRule => $composableBuilder(
    column: $table.harmonyRule,
    builder: (column) => ColumnOrderings(column),
  );

  $$AnalysisHistoryTableOrderingComposer get historyId {
    final $$AnalysisHistoryTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.historyId,
      referencedTable: $db.analysisHistory,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AnalysisHistoryTableOrderingComposer(
            $db: $db,
            $table: $db.analysisHistory,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$FashionAnalysisTableAnnotationComposer
    extends Composer<_$AppDatabase, $FashionAnalysisTable> {
  $$FashionAnalysisTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get mainHex =>
      $composableBuilder(column: $table.mainHex, builder: (column) => column);

  GeneratedColumn<String> get mainName =>
      $composableBuilder(column: $table.mainName, builder: (column) => column);

  GeneratedColumn<String> get suggestionsJson => $composableBuilder(
    column: $table.suggestionsJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get harmonyRule => $composableBuilder(
    column: $table.harmonyRule,
    builder: (column) => column,
  );

  $$AnalysisHistoryTableAnnotationComposer get historyId {
    final $$AnalysisHistoryTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.historyId,
      referencedTable: $db.analysisHistory,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AnalysisHistoryTableAnnotationComposer(
            $db: $db,
            $table: $db.analysisHistory,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$FashionAnalysisTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $FashionAnalysisTable,
          FashionAnalysisRow,
          $$FashionAnalysisTableFilterComposer,
          $$FashionAnalysisTableOrderingComposer,
          $$FashionAnalysisTableAnnotationComposer,
          $$FashionAnalysisTableCreateCompanionBuilder,
          $$FashionAnalysisTableUpdateCompanionBuilder,
          (FashionAnalysisRow, $$FashionAnalysisTableReferences),
          FashionAnalysisRow,
          PrefetchHooks Function({bool historyId})
        > {
  $$FashionAnalysisTableTableManager(
    _$AppDatabase db,
    $FashionAnalysisTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$FashionAnalysisTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$FashionAnalysisTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$FashionAnalysisTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> historyId = const Value.absent(),
                Value<String> mainHex = const Value.absent(),
                Value<String> mainName = const Value.absent(),
                Value<String> suggestionsJson = const Value.absent(),
                Value<String> harmonyRule = const Value.absent(),
              }) => FashionAnalysisCompanion(
                historyId: historyId,
                mainHex: mainHex,
                mainName: mainName,
                suggestionsJson: suggestionsJson,
                harmonyRule: harmonyRule,
              ),
          createCompanionCallback:
              ({
                Value<int> historyId = const Value.absent(),
                required String mainHex,
                required String mainName,
                required String suggestionsJson,
                required String harmonyRule,
              }) => FashionAnalysisCompanion.insert(
                historyId: historyId,
                mainHex: mainHex,
                mainName: mainName,
                suggestionsJson: suggestionsJson,
                harmonyRule: harmonyRule,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$FashionAnalysisTable, FashionAnalysisRow>(table),
                  $$FashionAnalysisTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({historyId = false}) {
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
                    if (historyId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.historyId,
                        referencedTable: $$FashionAnalysisTableReferences
                            ._historyIdTable(db),
                        referencedColumn: $$FashionAnalysisTableReferences
                            ._historyIdTable(db)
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

typedef $$FashionAnalysisTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $FashionAnalysisTable,
      FashionAnalysisRow,
      $$FashionAnalysisTableFilterComposer,
      $$FashionAnalysisTableOrderingComposer,
      $$FashionAnalysisTableAnnotationComposer,
      $$FashionAnalysisTableCreateCompanionBuilder,
      $$FashionAnalysisTableUpdateCompanionBuilder,
      (FashionAnalysisRow, $$FashionAnalysisTableReferences),
      FashionAnalysisRow,
      PrefetchHooks Function({bool historyId})
    >;
typedef $$TrafficAnalysisTableCreateCompanionBuilder =
    TrafficAnalysisCompanion Function({
      Value<int> historyId,
      required String signal,
      required double confidence,
      required String source,
    });
typedef $$TrafficAnalysisTableUpdateCompanionBuilder =
    TrafficAnalysisCompanion Function({
      Value<int> historyId,
      Value<String> signal,
      Value<double> confidence,
      Value<String> source,
    });

final class $$TrafficAnalysisTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $TrafficAnalysisTable,
          TrafficAnalysisRow
        > {
  $$TrafficAnalysisTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $AnalysisHistoryTable _historyIdTable(_$AppDatabase db) => db
      .analysisHistory
      .createAlias('traffic_analysis__history_id__analysis_history__id');

  $$AnalysisHistoryTableProcessedTableManager get historyId {
    final $_column = $_itemColumn<int>('history_id')!;

    final manager = $$AnalysisHistoryTableTableManager(
      $_db,
      $_db.analysisHistory,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_historyIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$TrafficAnalysisTableFilterComposer
    extends Composer<_$AppDatabase, $TrafficAnalysisTable> {
  $$TrafficAnalysisTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get signal => $composableBuilder(
    column: $table.signal,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get confidence => $composableBuilder(
    column: $table.confidence,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnFilters(column),
  );

  $$AnalysisHistoryTableFilterComposer get historyId {
    final $$AnalysisHistoryTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.historyId,
      referencedTable: $db.analysisHistory,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AnalysisHistoryTableFilterComposer(
            $db: $db,
            $table: $db.analysisHistory,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$TrafficAnalysisTableOrderingComposer
    extends Composer<_$AppDatabase, $TrafficAnalysisTable> {
  $$TrafficAnalysisTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get signal => $composableBuilder(
    column: $table.signal,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get confidence => $composableBuilder(
    column: $table.confidence,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnOrderings(column),
  );

  $$AnalysisHistoryTableOrderingComposer get historyId {
    final $$AnalysisHistoryTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.historyId,
      referencedTable: $db.analysisHistory,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AnalysisHistoryTableOrderingComposer(
            $db: $db,
            $table: $db.analysisHistory,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$TrafficAnalysisTableAnnotationComposer
    extends Composer<_$AppDatabase, $TrafficAnalysisTable> {
  $$TrafficAnalysisTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get signal =>
      $composableBuilder(column: $table.signal, builder: (column) => column);

  GeneratedColumn<double> get confidence => $composableBuilder(
    column: $table.confidence,
    builder: (column) => column,
  );

  GeneratedColumn<String> get source =>
      $composableBuilder(column: $table.source, builder: (column) => column);

  $$AnalysisHistoryTableAnnotationComposer get historyId {
    final $$AnalysisHistoryTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.historyId,
      referencedTable: $db.analysisHistory,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AnalysisHistoryTableAnnotationComposer(
            $db: $db,
            $table: $db.analysisHistory,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$TrafficAnalysisTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $TrafficAnalysisTable,
          TrafficAnalysisRow,
          $$TrafficAnalysisTableFilterComposer,
          $$TrafficAnalysisTableOrderingComposer,
          $$TrafficAnalysisTableAnnotationComposer,
          $$TrafficAnalysisTableCreateCompanionBuilder,
          $$TrafficAnalysisTableUpdateCompanionBuilder,
          (TrafficAnalysisRow, $$TrafficAnalysisTableReferences),
          TrafficAnalysisRow,
          PrefetchHooks Function({bool historyId})
        > {
  $$TrafficAnalysisTableTableManager(
    _$AppDatabase db,
    $TrafficAnalysisTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TrafficAnalysisTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TrafficAnalysisTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TrafficAnalysisTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> historyId = const Value.absent(),
                Value<String> signal = const Value.absent(),
                Value<double> confidence = const Value.absent(),
                Value<String> source = const Value.absent(),
              }) => TrafficAnalysisCompanion(
                historyId: historyId,
                signal: signal,
                confidence: confidence,
                source: source,
              ),
          createCompanionCallback:
              ({
                Value<int> historyId = const Value.absent(),
                required String signal,
                required double confidence,
                required String source,
              }) => TrafficAnalysisCompanion.insert(
                historyId: historyId,
                signal: signal,
                confidence: confidence,
                source: source,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$TrafficAnalysisTable, TrafficAnalysisRow>(table),
                  $$TrafficAnalysisTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({historyId = false}) {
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
                    if (historyId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.historyId,
                        referencedTable: $$TrafficAnalysisTableReferences
                            ._historyIdTable(db),
                        referencedColumn: $$TrafficAnalysisTableReferences
                            ._historyIdTable(db)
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

typedef $$TrafficAnalysisTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $TrafficAnalysisTable,
      TrafficAnalysisRow,
      $$TrafficAnalysisTableFilterComposer,
      $$TrafficAnalysisTableOrderingComposer,
      $$TrafficAnalysisTableAnnotationComposer,
      $$TrafficAnalysisTableCreateCompanionBuilder,
      $$TrafficAnalysisTableUpdateCompanionBuilder,
      (TrafficAnalysisRow, $$TrafficAnalysisTableReferences),
      TrafficAnalysisRow,
      PrefetchHooks Function({bool historyId})
    >;
typedef $$AiProcessingLogsTableCreateCompanionBuilder =
    AiProcessingLogsCompanion Function({
      Value<int> id,
      Value<int?> historyId,
      required String feature,
      required String mode,
      required int durationMs,
      required int success,
      Value<String?> errorCode,
      required int createdAt,
    });
typedef $$AiProcessingLogsTableUpdateCompanionBuilder =
    AiProcessingLogsCompanion Function({
      Value<int> id,
      Value<int?> historyId,
      Value<String> feature,
      Value<String> mode,
      Value<int> durationMs,
      Value<int> success,
      Value<String?> errorCode,
      Value<int> createdAt,
    });

final class $$AiProcessingLogsTableReferences
    extends
        BaseReferences<_$AppDatabase, $AiProcessingLogsTable, AiProcessingLog> {
  $$AiProcessingLogsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $AnalysisHistoryTable _historyIdTable(_$AppDatabase db) => db
      .analysisHistory
      .createAlias('ai_processing_logs__history_id__analysis_history__id');

  $$AnalysisHistoryTableProcessedTableManager? get historyId {
    final $_column = $_itemColumn<int>('history_id');
    if ($_column == null) return null;
    final manager = $$AnalysisHistoryTableTableManager(
      $_db,
      $_db.analysisHistory,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_historyIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$AiProcessingLogsTableFilterComposer
    extends Composer<_$AppDatabase, $AiProcessingLogsTable> {
  $$AiProcessingLogsTableFilterComposer({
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

  ColumnFilters<String> get feature => $composableBuilder(
    column: $table.feature,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get mode => $composableBuilder(
    column: $table.mode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get durationMs => $composableBuilder(
    column: $table.durationMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get success => $composableBuilder(
    column: $table.success,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get errorCode => $composableBuilder(
    column: $table.errorCode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  $$AnalysisHistoryTableFilterComposer get historyId {
    final $$AnalysisHistoryTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.historyId,
      referencedTable: $db.analysisHistory,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AnalysisHistoryTableFilterComposer(
            $db: $db,
            $table: $db.analysisHistory,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$AiProcessingLogsTableOrderingComposer
    extends Composer<_$AppDatabase, $AiProcessingLogsTable> {
  $$AiProcessingLogsTableOrderingComposer({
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

  ColumnOrderings<String> get feature => $composableBuilder(
    column: $table.feature,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get mode => $composableBuilder(
    column: $table.mode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get durationMs => $composableBuilder(
    column: $table.durationMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get success => $composableBuilder(
    column: $table.success,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get errorCode => $composableBuilder(
    column: $table.errorCode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$AnalysisHistoryTableOrderingComposer get historyId {
    final $$AnalysisHistoryTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.historyId,
      referencedTable: $db.analysisHistory,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AnalysisHistoryTableOrderingComposer(
            $db: $db,
            $table: $db.analysisHistory,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$AiProcessingLogsTableAnnotationComposer
    extends Composer<_$AppDatabase, $AiProcessingLogsTable> {
  $$AiProcessingLogsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get feature =>
      $composableBuilder(column: $table.feature, builder: (column) => column);

  GeneratedColumn<String> get mode =>
      $composableBuilder(column: $table.mode, builder: (column) => column);

  GeneratedColumn<int> get durationMs => $composableBuilder(
    column: $table.durationMs,
    builder: (column) => column,
  );

  GeneratedColumn<int> get success =>
      $composableBuilder(column: $table.success, builder: (column) => column);

  GeneratedColumn<String> get errorCode =>
      $composableBuilder(column: $table.errorCode, builder: (column) => column);

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  $$AnalysisHistoryTableAnnotationComposer get historyId {
    final $$AnalysisHistoryTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.historyId,
      referencedTable: $db.analysisHistory,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AnalysisHistoryTableAnnotationComposer(
            $db: $db,
            $table: $db.analysisHistory,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$AiProcessingLogsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AiProcessingLogsTable,
          AiProcessingLog,
          $$AiProcessingLogsTableFilterComposer,
          $$AiProcessingLogsTableOrderingComposer,
          $$AiProcessingLogsTableAnnotationComposer,
          $$AiProcessingLogsTableCreateCompanionBuilder,
          $$AiProcessingLogsTableUpdateCompanionBuilder,
          (AiProcessingLog, $$AiProcessingLogsTableReferences),
          AiProcessingLog,
          PrefetchHooks Function({bool historyId})
        > {
  $$AiProcessingLogsTableTableManager(
    _$AppDatabase db,
    $AiProcessingLogsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AiProcessingLogsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AiProcessingLogsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AiProcessingLogsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int?> historyId = const Value.absent(),
                Value<String> feature = const Value.absent(),
                Value<String> mode = const Value.absent(),
                Value<int> durationMs = const Value.absent(),
                Value<int> success = const Value.absent(),
                Value<String?> errorCode = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
              }) => AiProcessingLogsCompanion(
                id: id,
                historyId: historyId,
                feature: feature,
                mode: mode,
                durationMs: durationMs,
                success: success,
                errorCode: errorCode,
                createdAt: createdAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int?> historyId = const Value.absent(),
                required String feature,
                required String mode,
                required int durationMs,
                required int success,
                Value<String?> errorCode = const Value.absent(),
                required int createdAt,
              }) => AiProcessingLogsCompanion.insert(
                id: id,
                historyId: historyId,
                feature: feature,
                mode: mode,
                durationMs: durationMs,
                success: success,
                errorCode: errorCode,
                createdAt: createdAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AiProcessingLogsTable, AiProcessingLog>(table),
                  $$AiProcessingLogsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({historyId = false}) {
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
                    if (historyId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.historyId,
                        referencedTable: $$AiProcessingLogsTableReferences
                            ._historyIdTable(db),
                        referencedColumn: $$AiProcessingLogsTableReferences
                            ._historyIdTable(db)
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

typedef $$AiProcessingLogsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AiProcessingLogsTable,
      AiProcessingLog,
      $$AiProcessingLogsTableFilterComposer,
      $$AiProcessingLogsTableOrderingComposer,
      $$AiProcessingLogsTableAnnotationComposer,
      $$AiProcessingLogsTableCreateCompanionBuilder,
      $$AiProcessingLogsTableUpdateCompanionBuilder,
      (AiProcessingLog, $$AiProcessingLogsTableReferences),
      AiProcessingLog,
      PrefetchHooks Function({bool historyId})
    >;
typedef $$VoiceCommandsTableCreateCompanionBuilder =
    VoiceCommandsCompanion Function({
      Value<int> id,
      required String userId,
      required String transcript,
      Value<String?> matchedCommand,
      required String language,
      required int success,
      required int createdAt,
    });
typedef $$VoiceCommandsTableUpdateCompanionBuilder =
    VoiceCommandsCompanion Function({
      Value<int> id,
      Value<String> userId,
      Value<String> transcript,
      Value<String?> matchedCommand,
      Value<String> language,
      Value<int> success,
      Value<int> createdAt,
    });

final class $$VoiceCommandsTableReferences
    extends BaseReferences<_$AppDatabase, $VoiceCommandsTable, VoiceCommand> {
  $$VoiceCommandsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $UsersTable _userIdTable(_$AppDatabase db) =>
      db.users.createAlias('voice_commands__user_id__users__id');

  $$UsersTableProcessedTableManager get userId {
    final $_column = $_itemColumn<String>('user_id')!;

    final manager = $$UsersTableTableManager(
      $_db,
      $_db.users,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_userIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$VoiceCommandsTableFilterComposer
    extends Composer<_$AppDatabase, $VoiceCommandsTable> {
  $$VoiceCommandsTableFilterComposer({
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

  ColumnFilters<String> get transcript => $composableBuilder(
    column: $table.transcript,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get matchedCommand => $composableBuilder(
    column: $table.matchedCommand,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get language => $composableBuilder(
    column: $table.language,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get success => $composableBuilder(
    column: $table.success,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  $$UsersTableFilterComposer get userId {
    final $$UsersTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.userId,
      referencedTable: $db.users,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$UsersTableFilterComposer(
            $db: $db,
            $table: $db.users,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$VoiceCommandsTableOrderingComposer
    extends Composer<_$AppDatabase, $VoiceCommandsTable> {
  $$VoiceCommandsTableOrderingComposer({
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

  ColumnOrderings<String> get transcript => $composableBuilder(
    column: $table.transcript,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get matchedCommand => $composableBuilder(
    column: $table.matchedCommand,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get language => $composableBuilder(
    column: $table.language,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get success => $composableBuilder(
    column: $table.success,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$UsersTableOrderingComposer get userId {
    final $$UsersTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.userId,
      referencedTable: $db.users,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$UsersTableOrderingComposer(
            $db: $db,
            $table: $db.users,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$VoiceCommandsTableAnnotationComposer
    extends Composer<_$AppDatabase, $VoiceCommandsTable> {
  $$VoiceCommandsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get transcript => $composableBuilder(
    column: $table.transcript,
    builder: (column) => column,
  );

  GeneratedColumn<String> get matchedCommand => $composableBuilder(
    column: $table.matchedCommand,
    builder: (column) => column,
  );

  GeneratedColumn<String> get language =>
      $composableBuilder(column: $table.language, builder: (column) => column);

  GeneratedColumn<int> get success =>
      $composableBuilder(column: $table.success, builder: (column) => column);

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  $$UsersTableAnnotationComposer get userId {
    final $$UsersTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.userId,
      referencedTable: $db.users,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$UsersTableAnnotationComposer(
            $db: $db,
            $table: $db.users,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$VoiceCommandsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $VoiceCommandsTable,
          VoiceCommand,
          $$VoiceCommandsTableFilterComposer,
          $$VoiceCommandsTableOrderingComposer,
          $$VoiceCommandsTableAnnotationComposer,
          $$VoiceCommandsTableCreateCompanionBuilder,
          $$VoiceCommandsTableUpdateCompanionBuilder,
          (VoiceCommand, $$VoiceCommandsTableReferences),
          VoiceCommand,
          PrefetchHooks Function({bool userId})
        > {
  $$VoiceCommandsTableTableManager(_$AppDatabase db, $VoiceCommandsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$VoiceCommandsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$VoiceCommandsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$VoiceCommandsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> userId = const Value.absent(),
                Value<String> transcript = const Value.absent(),
                Value<String?> matchedCommand = const Value.absent(),
                Value<String> language = const Value.absent(),
                Value<int> success = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
              }) => VoiceCommandsCompanion(
                id: id,
                userId: userId,
                transcript: transcript,
                matchedCommand: matchedCommand,
                language: language,
                success: success,
                createdAt: createdAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String userId,
                required String transcript,
                Value<String?> matchedCommand = const Value.absent(),
                required String language,
                required int success,
                required int createdAt,
              }) => VoiceCommandsCompanion.insert(
                id: id,
                userId: userId,
                transcript: transcript,
                matchedCommand: matchedCommand,
                language: language,
                success: success,
                createdAt: createdAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$VoiceCommandsTable, VoiceCommand>(table),
                  $$VoiceCommandsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({userId = false}) {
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
                    if (userId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.userId,
                        referencedTable: $$VoiceCommandsTableReferences
                            ._userIdTable(db),
                        referencedColumn: $$VoiceCommandsTableReferences
                            ._userIdTable(db)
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

typedef $$VoiceCommandsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $VoiceCommandsTable,
      VoiceCommand,
      $$VoiceCommandsTableFilterComposer,
      $$VoiceCommandsTableOrderingComposer,
      $$VoiceCommandsTableAnnotationComposer,
      $$VoiceCommandsTableCreateCompanionBuilder,
      $$VoiceCommandsTableUpdateCompanionBuilder,
      (VoiceCommand, $$VoiceCommandsTableReferences),
      VoiceCommand,
      PrefetchHooks Function({bool userId})
    >;
typedef $$UsageEventsTableCreateCompanionBuilder =
    UsageEventsCompanion Function({
      Value<int> id,
      required String event,
      Value<String?> feature,
      Value<int?> value,
      required int createdAt,
    });
typedef $$UsageEventsTableUpdateCompanionBuilder =
    UsageEventsCompanion Function({
      Value<int> id,
      Value<String> event,
      Value<String?> feature,
      Value<int?> value,
      Value<int> createdAt,
    });

class $$UsageEventsTableFilterComposer
    extends Composer<_$AppDatabase, $UsageEventsTable> {
  $$UsageEventsTableFilterComposer({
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

  ColumnFilters<String> get event => $composableBuilder(
    column: $table.event,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get feature => $composableBuilder(
    column: $table.feature,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$UsageEventsTableOrderingComposer
    extends Composer<_$AppDatabase, $UsageEventsTable> {
  $$UsageEventsTableOrderingComposer({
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

  ColumnOrderings<String> get event => $composableBuilder(
    column: $table.event,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get feature => $composableBuilder(
    column: $table.feature,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$UsageEventsTableAnnotationComposer
    extends Composer<_$AppDatabase, $UsageEventsTable> {
  $$UsageEventsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get event =>
      $composableBuilder(column: $table.event, builder: (column) => column);

  GeneratedColumn<String> get feature =>
      $composableBuilder(column: $table.feature, builder: (column) => column);

  GeneratedColumn<int> get value =>
      $composableBuilder(column: $table.value, builder: (column) => column);

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$UsageEventsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $UsageEventsTable,
          UsageEvent,
          $$UsageEventsTableFilterComposer,
          $$UsageEventsTableOrderingComposer,
          $$UsageEventsTableAnnotationComposer,
          $$UsageEventsTableCreateCompanionBuilder,
          $$UsageEventsTableUpdateCompanionBuilder,
          (
            UsageEvent,
            BaseReferences<_$AppDatabase, $UsageEventsTable, UsageEvent>,
          ),
          UsageEvent,
          PrefetchHooks Function()
        > {
  $$UsageEventsTableTableManager(_$AppDatabase db, $UsageEventsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$UsageEventsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$UsageEventsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$UsageEventsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> event = const Value.absent(),
                Value<String?> feature = const Value.absent(),
                Value<int?> value = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
              }) => UsageEventsCompanion(
                id: id,
                event: event,
                feature: feature,
                value: value,
                createdAt: createdAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String event,
                Value<String?> feature = const Value.absent(),
                Value<int?> value = const Value.absent(),
                required int createdAt,
              }) => UsageEventsCompanion.insert(
                id: id,
                event: event,
                feature: feature,
                value: value,
                createdAt: createdAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$UsageEventsTable, UsageEvent>(table),
                  BaseReferences<_$AppDatabase, $UsageEventsTable, UsageEvent>(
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

typedef $$UsageEventsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $UsageEventsTable,
      UsageEvent,
      $$UsageEventsTableFilterComposer,
      $$UsageEventsTableOrderingComposer,
      $$UsageEventsTableAnnotationComposer,
      $$UsageEventsTableCreateCompanionBuilder,
      $$UsageEventsTableUpdateCompanionBuilder,
      (
        UsageEvent,
        BaseReferences<_$AppDatabase, $UsageEventsTable, UsageEvent>,
      ),
      UsageEvent,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$UsersTableTableManager get users =>
      $$UsersTableTableManager(_db, _db.users);
  $$UserProfilesTableTableManager get userProfiles =>
      $$UserProfilesTableTableManager(_db, _db.userProfiles);
  $$AppSettingsTableTableTableManager get appSettingsTable =>
      $$AppSettingsTableTableTableManager(_db, _db.appSettingsTable);
  $$VisionScreeningResultsTableTableManager get visionScreeningResults =>
      $$VisionScreeningResultsTableTableManager(
        _db,
        _db.visionScreeningResults,
      );
  $$VisionProfileThemesTableTableManager get visionProfileThemes =>
      $$VisionProfileThemesTableTableManager(_db, _db.visionProfileThemes);
  $$ThemeColorTokensTableTableManager get themeColorTokens =>
      $$ThemeColorTokensTableTableManager(_db, _db.themeColorTokens);
  $$ColorContrastValidationTableTableManager get colorContrastValidation =>
      $$ColorContrastValidationTableTableManager(
        _db,
        _db.colorContrastValidation,
      );
  $$ColorReferencesTableTableManager get colorReferences =>
      $$ColorReferencesTableTableManager(_db, _db.colorReferences);
  $$AnalysisHistoryTableTableManager get analysisHistory =>
      $$AnalysisHistoryTableTableManager(_db, _db.analysisHistory);
  $$ColorAnalysisTableTableManager get colorAnalysis =>
      $$ColorAnalysisTableTableManager(_db, _db.colorAnalysis);
  $$FoodAnalysisTableTableManager get foodAnalysis =>
      $$FoodAnalysisTableTableManager(_db, _db.foodAnalysis);
  $$FashionAnalysisTableTableManager get fashionAnalysis =>
      $$FashionAnalysisTableTableManager(_db, _db.fashionAnalysis);
  $$TrafficAnalysisTableTableManager get trafficAnalysis =>
      $$TrafficAnalysisTableTableManager(_db, _db.trafficAnalysis);
  $$AiProcessingLogsTableTableManager get aiProcessingLogs =>
      $$AiProcessingLogsTableTableManager(_db, _db.aiProcessingLogs);
  $$VoiceCommandsTableTableManager get voiceCommands =>
      $$VoiceCommandsTableTableManager(_db, _db.voiceCommands);
  $$UsageEventsTableTableManager get usageEvents =>
      $$UsageEventsTableTableManager(_db, _db.usageEvents);
}
