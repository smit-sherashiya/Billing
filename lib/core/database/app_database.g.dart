// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $AppUsersTable extends AppUsers with TableInfo<$AppUsersTable, AppUser> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AppUsersTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _usernameMeta = const VerificationMeta(
    'username',
  );
  @override
  late final GeneratedColumn<String> username = GeneratedColumn<String>(
    'username',
    aliasedName,
    false,
    additionalChecks: GeneratedColumn.checkTextLength(
      minTextLength: 3,
      maxTextLength: 64,
    ),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _passwordHashMeta = const VerificationMeta(
    'passwordHash',
  );
  @override
  late final GeneratedColumn<String> passwordHash = GeneratedColumn<String>(
    'password_hash',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _failedLoginAttemptsMeta =
      const VerificationMeta('failedLoginAttempts');
  @override
  late final GeneratedColumn<int> failedLoginAttempts = GeneratedColumn<int>(
    'failed_login_attempts',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _lockedUntilMeta = const VerificationMeta(
    'lockedUntil',
  );
  @override
  late final GeneratedColumn<DateTime> lockedUntil = GeneratedColumn<DateTime>(
    'locked_until',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _isActiveMeta = const VerificationMeta(
    'isActive',
  );
  @override
  late final GeneratedColumn<bool> isActive = GeneratedColumn<bool>(
    'is_active',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_active" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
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
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    username,
    passwordHash,
    failedLoginAttempts,
    lockedUntil,
    isActive,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'app_users';
  @override
  VerificationContext validateIntegrity(
    Insertable<AppUser> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('username')) {
      context.handle(
        _usernameMeta,
        username.isAcceptableOrUnknown(data['username']!, _usernameMeta),
      );
    } else if (isInserting) {
      context.missing(_usernameMeta);
    }
    if (data.containsKey('password_hash')) {
      context.handle(
        _passwordHashMeta,
        passwordHash.isAcceptableOrUnknown(
          data['password_hash']!,
          _passwordHashMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_passwordHashMeta);
    }
    if (data.containsKey('failed_login_attempts')) {
      context.handle(
        _failedLoginAttemptsMeta,
        failedLoginAttempts.isAcceptableOrUnknown(
          data['failed_login_attempts']!,
          _failedLoginAttemptsMeta,
        ),
      );
    }
    if (data.containsKey('locked_until')) {
      context.handle(
        _lockedUntilMeta,
        lockedUntil.isAcceptableOrUnknown(
          data['locked_until']!,
          _lockedUntilMeta,
        ),
      );
    }
    if (data.containsKey('is_active')) {
      context.handle(
        _isActiveMeta,
        isActive.isAcceptableOrUnknown(data['is_active']!, _isActiveMeta),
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
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  AppUser map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AppUser(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      username: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}username'],
      )!,
      passwordHash: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}password_hash'],
      )!,
      failedLoginAttempts: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}failed_login_attempts'],
      )!,
      lockedUntil: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}locked_until'],
      ),
      isActive: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_active'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $AppUsersTable createAlias(String alias) {
    return $AppUsersTable(attachedDatabase, alias);
  }
}

class AppUser extends DataClass implements Insertable<AppUser> {
  final int id;
  final String username;
  final String passwordHash;
  final int failedLoginAttempts;
  final DateTime? lockedUntil;
  final bool isActive;
  final DateTime createdAt;
  final DateTime updatedAt;
  const AppUser({
    required this.id,
    required this.username,
    required this.passwordHash,
    required this.failedLoginAttempts,
    this.lockedUntil,
    required this.isActive,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['username'] = Variable<String>(username);
    map['password_hash'] = Variable<String>(passwordHash);
    map['failed_login_attempts'] = Variable<int>(failedLoginAttempts);
    if (!nullToAbsent || lockedUntil != null) {
      map['locked_until'] = Variable<DateTime>(lockedUntil);
    }
    map['is_active'] = Variable<bool>(isActive);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  AppUsersCompanion toCompanion(bool nullToAbsent) {
    return AppUsersCompanion(
      id: Value(id),
      username: Value(username),
      passwordHash: Value(passwordHash),
      failedLoginAttempts: Value(failedLoginAttempts),
      lockedUntil: lockedUntil == null && nullToAbsent
          ? const Value.absent()
          : Value(lockedUntil),
      isActive: Value(isActive),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory AppUser.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AppUser(
      id: serializer.fromJson<int>(json['id']),
      username: serializer.fromJson<String>(json['username']),
      passwordHash: serializer.fromJson<String>(json['passwordHash']),
      failedLoginAttempts: serializer.fromJson<int>(
        json['failedLoginAttempts'],
      ),
      lockedUntil: serializer.fromJson<DateTime?>(json['lockedUntil']),
      isActive: serializer.fromJson<bool>(json['isActive']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'username': serializer.toJson<String>(username),
      'passwordHash': serializer.toJson<String>(passwordHash),
      'failedLoginAttempts': serializer.toJson<int>(failedLoginAttempts),
      'lockedUntil': serializer.toJson<DateTime?>(lockedUntil),
      'isActive': serializer.toJson<bool>(isActive),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  AppUser copyWith({
    int? id,
    String? username,
    String? passwordHash,
    int? failedLoginAttempts,
    Value<DateTime?> lockedUntil = const Value.absent(),
    bool? isActive,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => AppUser(
    id: id ?? this.id,
    username: username ?? this.username,
    passwordHash: passwordHash ?? this.passwordHash,
    failedLoginAttempts: failedLoginAttempts ?? this.failedLoginAttempts,
    lockedUntil: lockedUntil.present ? lockedUntil.value : this.lockedUntil,
    isActive: isActive ?? this.isActive,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  AppUser copyWithCompanion(AppUsersCompanion data) {
    return AppUser(
      id: data.id.present ? data.id.value : this.id,
      username: data.username.present ? data.username.value : this.username,
      passwordHash: data.passwordHash.present
          ? data.passwordHash.value
          : this.passwordHash,
      failedLoginAttempts: data.failedLoginAttempts.present
          ? data.failedLoginAttempts.value
          : this.failedLoginAttempts,
      lockedUntil: data.lockedUntil.present
          ? data.lockedUntil.value
          : this.lockedUntil,
      isActive: data.isActive.present ? data.isActive.value : this.isActive,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AppUser(')
          ..write('id: $id, ')
          ..write('username: $username, ')
          ..write('passwordHash: $passwordHash, ')
          ..write('failedLoginAttempts: $failedLoginAttempts, ')
          ..write('lockedUntil: $lockedUntil, ')
          ..write('isActive: $isActive, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    username,
    passwordHash,
    failedLoginAttempts,
    lockedUntil,
    isActive,
    createdAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AppUser &&
          other.id == this.id &&
          other.username == this.username &&
          other.passwordHash == this.passwordHash &&
          other.failedLoginAttempts == this.failedLoginAttempts &&
          other.lockedUntil == this.lockedUntil &&
          other.isActive == this.isActive &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class AppUsersCompanion extends UpdateCompanion<AppUser> {
  final Value<int> id;
  final Value<String> username;
  final Value<String> passwordHash;
  final Value<int> failedLoginAttempts;
  final Value<DateTime?> lockedUntil;
  final Value<bool> isActive;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  const AppUsersCompanion({
    this.id = const Value.absent(),
    this.username = const Value.absent(),
    this.passwordHash = const Value.absent(),
    this.failedLoginAttempts = const Value.absent(),
    this.lockedUntil = const Value.absent(),
    this.isActive = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  AppUsersCompanion.insert({
    this.id = const Value.absent(),
    required String username,
    required String passwordHash,
    this.failedLoginAttempts = const Value.absent(),
    this.lockedUntil = const Value.absent(),
    this.isActive = const Value.absent(),
    required DateTime createdAt,
    required DateTime updatedAt,
  }) : username = Value(username),
       passwordHash = Value(passwordHash),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<AppUser> custom({
    Expression<int>? id,
    Expression<String>? username,
    Expression<String>? passwordHash,
    Expression<int>? failedLoginAttempts,
    Expression<DateTime>? lockedUntil,
    Expression<bool>? isActive,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (username != null) 'username': username,
      if (passwordHash != null) 'password_hash': passwordHash,
      if (failedLoginAttempts != null)
        'failed_login_attempts': failedLoginAttempts,
      if (lockedUntil != null) 'locked_until': lockedUntil,
      if (isActive != null) 'is_active': isActive,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  AppUsersCompanion copyWith({
    Value<int>? id,
    Value<String>? username,
    Value<String>? passwordHash,
    Value<int>? failedLoginAttempts,
    Value<DateTime?>? lockedUntil,
    Value<bool>? isActive,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
  }) {
    return AppUsersCompanion(
      id: id ?? this.id,
      username: username ?? this.username,
      passwordHash: passwordHash ?? this.passwordHash,
      failedLoginAttempts: failedLoginAttempts ?? this.failedLoginAttempts,
      lockedUntil: lockedUntil ?? this.lockedUntil,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (username.present) {
      map['username'] = Variable<String>(username.value);
    }
    if (passwordHash.present) {
      map['password_hash'] = Variable<String>(passwordHash.value);
    }
    if (failedLoginAttempts.present) {
      map['failed_login_attempts'] = Variable<int>(failedLoginAttempts.value);
    }
    if (lockedUntil.present) {
      map['locked_until'] = Variable<DateTime>(lockedUntil.value);
    }
    if (isActive.present) {
      map['is_active'] = Variable<bool>(isActive.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AppUsersCompanion(')
          ..write('id: $id, ')
          ..write('username: $username, ')
          ..write('passwordHash: $passwordHash, ')
          ..write('failedLoginAttempts: $failedLoginAttempts, ')
          ..write('lockedUntil: $lockedUntil, ')
          ..write('isActive: $isActive, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

class $LicenceCacheTable extends LicenceCache
    with TableInfo<$LicenceCacheTable, LicenceCacheData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LicenceCacheTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _licenceIdentifierMeta = const VerificationMeta(
    'licenceIdentifier',
  );
  @override
  late final GeneratedColumn<String> licenceIdentifier =
      GeneratedColumn<String>(
        'licence_identifier',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _registeredDeviceIdentifierMeta =
      const VerificationMeta('registeredDeviceIdentifier');
  @override
  late final GeneratedColumn<String> registeredDeviceIdentifier =
      GeneratedColumn<String>(
        'registered_device_identifier',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _registeredMobileNumberMeta =
      const VerificationMeta('registeredMobileNumber');
  @override
  late final GeneratedColumn<String> registeredMobileNumber =
      GeneratedColumn<String>(
        'registered_mobile_number',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _activationDateMeta = const VerificationMeta(
    'activationDate',
  );
  @override
  late final GeneratedColumn<DateTime> activationDate =
      GeneratedColumn<DateTime>(
        'activation_date',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _lastValidationDateMeta =
      const VerificationMeta('lastValidationDate');
  @override
  late final GeneratedColumn<DateTime> lastValidationDate =
      GeneratedColumn<DateTime>(
        'last_validation_date',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _lastErrorCodeMeta = const VerificationMeta(
    'lastErrorCode',
  );
  @override
  late final GeneratedColumn<String> lastErrorCode = GeneratedColumn<String>(
    'last_error_code',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _signedPayloadMeta = const VerificationMeta(
    'signedPayload',
  );
  @override
  late final GeneratedColumn<String> signedPayload = GeneratedColumn<String>(
    'signed_payload',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _signedSignatureMeta = const VerificationMeta(
    'signedSignature',
  );
  @override
  late final GeneratedColumn<String> signedSignature = GeneratedColumn<String>(
    'signed_signature',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _signingKeyIdMeta = const VerificationMeta(
    'signingKeyId',
  );
  @override
  late final GeneratedColumn<String> signingKeyId = GeneratedColumn<String>(
    'signing_key_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _offlineValidUntilMeta = const VerificationMeta(
    'offlineValidUntil',
  );
  @override
  late final GeneratedColumn<DateTime> offlineValidUntil =
      GeneratedColumn<DateTime>(
        'offline_valid_until',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _lastTrustedServerTimeMeta =
      const VerificationMeta('lastTrustedServerTime');
  @override
  late final GeneratedColumn<DateTime> lastTrustedServerTime =
      GeneratedColumn<DateTime>(
        'last_trusted_server_time',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _lastAcceptedLocalTimeMeta =
      const VerificationMeta('lastAcceptedLocalTime');
  @override
  late final GeneratedColumn<DateTime> lastAcceptedLocalTime =
      GeneratedColumn<DateTime>(
        'last_accepted_local_time',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _tokenVersionMeta = const VerificationMeta(
    'tokenVersion',
  );
  @override
  late final GeneratedColumn<int> tokenVersion = GeneratedColumn<int>(
    'token_version',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _minimumSupportedAppVersionMeta =
      const VerificationMeta('minimumSupportedAppVersion');
  @override
  late final GeneratedColumn<String> minimumSupportedAppVersion =
      GeneratedColumn<String>(
        'minimum_supported_app_version',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _tokenIdMeta = const VerificationMeta(
    'tokenId',
  );
  @override
  late final GeneratedColumn<String> tokenId = GeneratedColumn<String>(
    'token_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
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
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    licenceIdentifier,
    status,
    registeredDeviceIdentifier,
    registeredMobileNumber,
    activationDate,
    lastValidationDate,
    lastErrorCode,
    signedPayload,
    signedSignature,
    signingKeyId,
    offlineValidUntil,
    lastTrustedServerTime,
    lastAcceptedLocalTime,
    tokenVersion,
    minimumSupportedAppVersion,
    tokenId,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'licence_cache';
  @override
  VerificationContext validateIntegrity(
    Insertable<LicenceCacheData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('licence_identifier')) {
      context.handle(
        _licenceIdentifierMeta,
        licenceIdentifier.isAcceptableOrUnknown(
          data['licence_identifier']!,
          _licenceIdentifierMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_licenceIdentifierMeta);
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    } else if (isInserting) {
      context.missing(_statusMeta);
    }
    if (data.containsKey('registered_device_identifier')) {
      context.handle(
        _registeredDeviceIdentifierMeta,
        registeredDeviceIdentifier.isAcceptableOrUnknown(
          data['registered_device_identifier']!,
          _registeredDeviceIdentifierMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_registeredDeviceIdentifierMeta);
    }
    if (data.containsKey('registered_mobile_number')) {
      context.handle(
        _registeredMobileNumberMeta,
        registeredMobileNumber.isAcceptableOrUnknown(
          data['registered_mobile_number']!,
          _registeredMobileNumberMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_registeredMobileNumberMeta);
    }
    if (data.containsKey('activation_date')) {
      context.handle(
        _activationDateMeta,
        activationDate.isAcceptableOrUnknown(
          data['activation_date']!,
          _activationDateMeta,
        ),
      );
    }
    if (data.containsKey('last_validation_date')) {
      context.handle(
        _lastValidationDateMeta,
        lastValidationDate.isAcceptableOrUnknown(
          data['last_validation_date']!,
          _lastValidationDateMeta,
        ),
      );
    }
    if (data.containsKey('last_error_code')) {
      context.handle(
        _lastErrorCodeMeta,
        lastErrorCode.isAcceptableOrUnknown(
          data['last_error_code']!,
          _lastErrorCodeMeta,
        ),
      );
    }
    if (data.containsKey('signed_payload')) {
      context.handle(
        _signedPayloadMeta,
        signedPayload.isAcceptableOrUnknown(
          data['signed_payload']!,
          _signedPayloadMeta,
        ),
      );
    }
    if (data.containsKey('signed_signature')) {
      context.handle(
        _signedSignatureMeta,
        signedSignature.isAcceptableOrUnknown(
          data['signed_signature']!,
          _signedSignatureMeta,
        ),
      );
    }
    if (data.containsKey('signing_key_id')) {
      context.handle(
        _signingKeyIdMeta,
        signingKeyId.isAcceptableOrUnknown(
          data['signing_key_id']!,
          _signingKeyIdMeta,
        ),
      );
    }
    if (data.containsKey('offline_valid_until')) {
      context.handle(
        _offlineValidUntilMeta,
        offlineValidUntil.isAcceptableOrUnknown(
          data['offline_valid_until']!,
          _offlineValidUntilMeta,
        ),
      );
    }
    if (data.containsKey('last_trusted_server_time')) {
      context.handle(
        _lastTrustedServerTimeMeta,
        lastTrustedServerTime.isAcceptableOrUnknown(
          data['last_trusted_server_time']!,
          _lastTrustedServerTimeMeta,
        ),
      );
    }
    if (data.containsKey('last_accepted_local_time')) {
      context.handle(
        _lastAcceptedLocalTimeMeta,
        lastAcceptedLocalTime.isAcceptableOrUnknown(
          data['last_accepted_local_time']!,
          _lastAcceptedLocalTimeMeta,
        ),
      );
    }
    if (data.containsKey('token_version')) {
      context.handle(
        _tokenVersionMeta,
        tokenVersion.isAcceptableOrUnknown(
          data['token_version']!,
          _tokenVersionMeta,
        ),
      );
    }
    if (data.containsKey('minimum_supported_app_version')) {
      context.handle(
        _minimumSupportedAppVersionMeta,
        minimumSupportedAppVersion.isAcceptableOrUnknown(
          data['minimum_supported_app_version']!,
          _minimumSupportedAppVersionMeta,
        ),
      );
    }
    if (data.containsKey('token_id')) {
      context.handle(
        _tokenIdMeta,
        tokenId.isAcceptableOrUnknown(data['token_id']!, _tokenIdMeta),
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
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  LicenceCacheData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LicenceCacheData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      licenceIdentifier: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}licence_identifier'],
      )!,
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      registeredDeviceIdentifier: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}registered_device_identifier'],
      )!,
      registeredMobileNumber: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}registered_mobile_number'],
      )!,
      activationDate: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}activation_date'],
      ),
      lastValidationDate: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}last_validation_date'],
      ),
      lastErrorCode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}last_error_code'],
      ),
      signedPayload: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}signed_payload'],
      ),
      signedSignature: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}signed_signature'],
      ),
      signingKeyId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}signing_key_id'],
      ),
      offlineValidUntil: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}offline_valid_until'],
      ),
      lastTrustedServerTime: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}last_trusted_server_time'],
      ),
      lastAcceptedLocalTime: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}last_accepted_local_time'],
      ),
      tokenVersion: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}token_version'],
      ),
      minimumSupportedAppVersion: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}minimum_supported_app_version'],
      ),
      tokenId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}token_id'],
      ),
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $LicenceCacheTable createAlias(String alias) {
    return $LicenceCacheTable(attachedDatabase, alias);
  }
}

class LicenceCacheData extends DataClass
    implements Insertable<LicenceCacheData> {
  final int id;
  final String licenceIdentifier;
  final String status;
  final String registeredDeviceIdentifier;
  final String registeredMobileNumber;
  final DateTime? activationDate;
  final DateTime? lastValidationDate;
  final String? lastErrorCode;
  final String? signedPayload;
  final String? signedSignature;
  final String? signingKeyId;
  final DateTime? offlineValidUntil;
  final DateTime? lastTrustedServerTime;
  final DateTime? lastAcceptedLocalTime;
  final int? tokenVersion;
  final String? minimumSupportedAppVersion;
  final String? tokenId;
  final DateTime updatedAt;
  const LicenceCacheData({
    required this.id,
    required this.licenceIdentifier,
    required this.status,
    required this.registeredDeviceIdentifier,
    required this.registeredMobileNumber,
    this.activationDate,
    this.lastValidationDate,
    this.lastErrorCode,
    this.signedPayload,
    this.signedSignature,
    this.signingKeyId,
    this.offlineValidUntil,
    this.lastTrustedServerTime,
    this.lastAcceptedLocalTime,
    this.tokenVersion,
    this.minimumSupportedAppVersion,
    this.tokenId,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['licence_identifier'] = Variable<String>(licenceIdentifier);
    map['status'] = Variable<String>(status);
    map['registered_device_identifier'] = Variable<String>(
      registeredDeviceIdentifier,
    );
    map['registered_mobile_number'] = Variable<String>(registeredMobileNumber);
    if (!nullToAbsent || activationDate != null) {
      map['activation_date'] = Variable<DateTime>(activationDate);
    }
    if (!nullToAbsent || lastValidationDate != null) {
      map['last_validation_date'] = Variable<DateTime>(lastValidationDate);
    }
    if (!nullToAbsent || lastErrorCode != null) {
      map['last_error_code'] = Variable<String>(lastErrorCode);
    }
    if (!nullToAbsent || signedPayload != null) {
      map['signed_payload'] = Variable<String>(signedPayload);
    }
    if (!nullToAbsent || signedSignature != null) {
      map['signed_signature'] = Variable<String>(signedSignature);
    }
    if (!nullToAbsent || signingKeyId != null) {
      map['signing_key_id'] = Variable<String>(signingKeyId);
    }
    if (!nullToAbsent || offlineValidUntil != null) {
      map['offline_valid_until'] = Variable<DateTime>(offlineValidUntil);
    }
    if (!nullToAbsent || lastTrustedServerTime != null) {
      map['last_trusted_server_time'] = Variable<DateTime>(
        lastTrustedServerTime,
      );
    }
    if (!nullToAbsent || lastAcceptedLocalTime != null) {
      map['last_accepted_local_time'] = Variable<DateTime>(
        lastAcceptedLocalTime,
      );
    }
    if (!nullToAbsent || tokenVersion != null) {
      map['token_version'] = Variable<int>(tokenVersion);
    }
    if (!nullToAbsent || minimumSupportedAppVersion != null) {
      map['minimum_supported_app_version'] = Variable<String>(
        minimumSupportedAppVersion,
      );
    }
    if (!nullToAbsent || tokenId != null) {
      map['token_id'] = Variable<String>(tokenId);
    }
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  LicenceCacheCompanion toCompanion(bool nullToAbsent) {
    return LicenceCacheCompanion(
      id: Value(id),
      licenceIdentifier: Value(licenceIdentifier),
      status: Value(status),
      registeredDeviceIdentifier: Value(registeredDeviceIdentifier),
      registeredMobileNumber: Value(registeredMobileNumber),
      activationDate: activationDate == null && nullToAbsent
          ? const Value.absent()
          : Value(activationDate),
      lastValidationDate: lastValidationDate == null && nullToAbsent
          ? const Value.absent()
          : Value(lastValidationDate),
      lastErrorCode: lastErrorCode == null && nullToAbsent
          ? const Value.absent()
          : Value(lastErrorCode),
      signedPayload: signedPayload == null && nullToAbsent
          ? const Value.absent()
          : Value(signedPayload),
      signedSignature: signedSignature == null && nullToAbsent
          ? const Value.absent()
          : Value(signedSignature),
      signingKeyId: signingKeyId == null && nullToAbsent
          ? const Value.absent()
          : Value(signingKeyId),
      offlineValidUntil: offlineValidUntil == null && nullToAbsent
          ? const Value.absent()
          : Value(offlineValidUntil),
      lastTrustedServerTime: lastTrustedServerTime == null && nullToAbsent
          ? const Value.absent()
          : Value(lastTrustedServerTime),
      lastAcceptedLocalTime: lastAcceptedLocalTime == null && nullToAbsent
          ? const Value.absent()
          : Value(lastAcceptedLocalTime),
      tokenVersion: tokenVersion == null && nullToAbsent
          ? const Value.absent()
          : Value(tokenVersion),
      minimumSupportedAppVersion:
          minimumSupportedAppVersion == null && nullToAbsent
          ? const Value.absent()
          : Value(minimumSupportedAppVersion),
      tokenId: tokenId == null && nullToAbsent
          ? const Value.absent()
          : Value(tokenId),
      updatedAt: Value(updatedAt),
    );
  }

  factory LicenceCacheData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LicenceCacheData(
      id: serializer.fromJson<int>(json['id']),
      licenceIdentifier: serializer.fromJson<String>(json['licenceIdentifier']),
      status: serializer.fromJson<String>(json['status']),
      registeredDeviceIdentifier: serializer.fromJson<String>(
        json['registeredDeviceIdentifier'],
      ),
      registeredMobileNumber: serializer.fromJson<String>(
        json['registeredMobileNumber'],
      ),
      activationDate: serializer.fromJson<DateTime?>(json['activationDate']),
      lastValidationDate: serializer.fromJson<DateTime?>(
        json['lastValidationDate'],
      ),
      lastErrorCode: serializer.fromJson<String?>(json['lastErrorCode']),
      signedPayload: serializer.fromJson<String?>(json['signedPayload']),
      signedSignature: serializer.fromJson<String?>(json['signedSignature']),
      signingKeyId: serializer.fromJson<String?>(json['signingKeyId']),
      offlineValidUntil: serializer.fromJson<DateTime?>(
        json['offlineValidUntil'],
      ),
      lastTrustedServerTime: serializer.fromJson<DateTime?>(
        json['lastTrustedServerTime'],
      ),
      lastAcceptedLocalTime: serializer.fromJson<DateTime?>(
        json['lastAcceptedLocalTime'],
      ),
      tokenVersion: serializer.fromJson<int?>(json['tokenVersion']),
      minimumSupportedAppVersion: serializer.fromJson<String?>(
        json['minimumSupportedAppVersion'],
      ),
      tokenId: serializer.fromJson<String?>(json['tokenId']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'licenceIdentifier': serializer.toJson<String>(licenceIdentifier),
      'status': serializer.toJson<String>(status),
      'registeredDeviceIdentifier': serializer.toJson<String>(
        registeredDeviceIdentifier,
      ),
      'registeredMobileNumber': serializer.toJson<String>(
        registeredMobileNumber,
      ),
      'activationDate': serializer.toJson<DateTime?>(activationDate),
      'lastValidationDate': serializer.toJson<DateTime?>(lastValidationDate),
      'lastErrorCode': serializer.toJson<String?>(lastErrorCode),
      'signedPayload': serializer.toJson<String?>(signedPayload),
      'signedSignature': serializer.toJson<String?>(signedSignature),
      'signingKeyId': serializer.toJson<String?>(signingKeyId),
      'offlineValidUntil': serializer.toJson<DateTime?>(offlineValidUntil),
      'lastTrustedServerTime': serializer.toJson<DateTime?>(
        lastTrustedServerTime,
      ),
      'lastAcceptedLocalTime': serializer.toJson<DateTime?>(
        lastAcceptedLocalTime,
      ),
      'tokenVersion': serializer.toJson<int?>(tokenVersion),
      'minimumSupportedAppVersion': serializer.toJson<String?>(
        minimumSupportedAppVersion,
      ),
      'tokenId': serializer.toJson<String?>(tokenId),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  LicenceCacheData copyWith({
    int? id,
    String? licenceIdentifier,
    String? status,
    String? registeredDeviceIdentifier,
    String? registeredMobileNumber,
    Value<DateTime?> activationDate = const Value.absent(),
    Value<DateTime?> lastValidationDate = const Value.absent(),
    Value<String?> lastErrorCode = const Value.absent(),
    Value<String?> signedPayload = const Value.absent(),
    Value<String?> signedSignature = const Value.absent(),
    Value<String?> signingKeyId = const Value.absent(),
    Value<DateTime?> offlineValidUntil = const Value.absent(),
    Value<DateTime?> lastTrustedServerTime = const Value.absent(),
    Value<DateTime?> lastAcceptedLocalTime = const Value.absent(),
    Value<int?> tokenVersion = const Value.absent(),
    Value<String?> minimumSupportedAppVersion = const Value.absent(),
    Value<String?> tokenId = const Value.absent(),
    DateTime? updatedAt,
  }) => LicenceCacheData(
    id: id ?? this.id,
    licenceIdentifier: licenceIdentifier ?? this.licenceIdentifier,
    status: status ?? this.status,
    registeredDeviceIdentifier:
        registeredDeviceIdentifier ?? this.registeredDeviceIdentifier,
    registeredMobileNumber:
        registeredMobileNumber ?? this.registeredMobileNumber,
    activationDate: activationDate.present
        ? activationDate.value
        : this.activationDate,
    lastValidationDate: lastValidationDate.present
        ? lastValidationDate.value
        : this.lastValidationDate,
    lastErrorCode: lastErrorCode.present
        ? lastErrorCode.value
        : this.lastErrorCode,
    signedPayload: signedPayload.present
        ? signedPayload.value
        : this.signedPayload,
    signedSignature: signedSignature.present
        ? signedSignature.value
        : this.signedSignature,
    signingKeyId: signingKeyId.present ? signingKeyId.value : this.signingKeyId,
    offlineValidUntil: offlineValidUntil.present
        ? offlineValidUntil.value
        : this.offlineValidUntil,
    lastTrustedServerTime: lastTrustedServerTime.present
        ? lastTrustedServerTime.value
        : this.lastTrustedServerTime,
    lastAcceptedLocalTime: lastAcceptedLocalTime.present
        ? lastAcceptedLocalTime.value
        : this.lastAcceptedLocalTime,
    tokenVersion: tokenVersion.present ? tokenVersion.value : this.tokenVersion,
    minimumSupportedAppVersion: minimumSupportedAppVersion.present
        ? minimumSupportedAppVersion.value
        : this.minimumSupportedAppVersion,
    tokenId: tokenId.present ? tokenId.value : this.tokenId,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  LicenceCacheData copyWithCompanion(LicenceCacheCompanion data) {
    return LicenceCacheData(
      id: data.id.present ? data.id.value : this.id,
      licenceIdentifier: data.licenceIdentifier.present
          ? data.licenceIdentifier.value
          : this.licenceIdentifier,
      status: data.status.present ? data.status.value : this.status,
      registeredDeviceIdentifier: data.registeredDeviceIdentifier.present
          ? data.registeredDeviceIdentifier.value
          : this.registeredDeviceIdentifier,
      registeredMobileNumber: data.registeredMobileNumber.present
          ? data.registeredMobileNumber.value
          : this.registeredMobileNumber,
      activationDate: data.activationDate.present
          ? data.activationDate.value
          : this.activationDate,
      lastValidationDate: data.lastValidationDate.present
          ? data.lastValidationDate.value
          : this.lastValidationDate,
      lastErrorCode: data.lastErrorCode.present
          ? data.lastErrorCode.value
          : this.lastErrorCode,
      signedPayload: data.signedPayload.present
          ? data.signedPayload.value
          : this.signedPayload,
      signedSignature: data.signedSignature.present
          ? data.signedSignature.value
          : this.signedSignature,
      signingKeyId: data.signingKeyId.present
          ? data.signingKeyId.value
          : this.signingKeyId,
      offlineValidUntil: data.offlineValidUntil.present
          ? data.offlineValidUntil.value
          : this.offlineValidUntil,
      lastTrustedServerTime: data.lastTrustedServerTime.present
          ? data.lastTrustedServerTime.value
          : this.lastTrustedServerTime,
      lastAcceptedLocalTime: data.lastAcceptedLocalTime.present
          ? data.lastAcceptedLocalTime.value
          : this.lastAcceptedLocalTime,
      tokenVersion: data.tokenVersion.present
          ? data.tokenVersion.value
          : this.tokenVersion,
      minimumSupportedAppVersion: data.minimumSupportedAppVersion.present
          ? data.minimumSupportedAppVersion.value
          : this.minimumSupportedAppVersion,
      tokenId: data.tokenId.present ? data.tokenId.value : this.tokenId,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LicenceCacheData(')
          ..write('id: $id, ')
          ..write('licenceIdentifier: $licenceIdentifier, ')
          ..write('status: $status, ')
          ..write('registeredDeviceIdentifier: $registeredDeviceIdentifier, ')
          ..write('registeredMobileNumber: $registeredMobileNumber, ')
          ..write('activationDate: $activationDate, ')
          ..write('lastValidationDate: $lastValidationDate, ')
          ..write('lastErrorCode: $lastErrorCode, ')
          ..write('signedPayload: $signedPayload, ')
          ..write('signedSignature: $signedSignature, ')
          ..write('signingKeyId: $signingKeyId, ')
          ..write('offlineValidUntil: $offlineValidUntil, ')
          ..write('lastTrustedServerTime: $lastTrustedServerTime, ')
          ..write('lastAcceptedLocalTime: $lastAcceptedLocalTime, ')
          ..write('tokenVersion: $tokenVersion, ')
          ..write('minimumSupportedAppVersion: $minimumSupportedAppVersion, ')
          ..write('tokenId: $tokenId, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    licenceIdentifier,
    status,
    registeredDeviceIdentifier,
    registeredMobileNumber,
    activationDate,
    lastValidationDate,
    lastErrorCode,
    signedPayload,
    signedSignature,
    signingKeyId,
    offlineValidUntil,
    lastTrustedServerTime,
    lastAcceptedLocalTime,
    tokenVersion,
    minimumSupportedAppVersion,
    tokenId,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LicenceCacheData &&
          other.id == this.id &&
          other.licenceIdentifier == this.licenceIdentifier &&
          other.status == this.status &&
          other.registeredDeviceIdentifier == this.registeredDeviceIdentifier &&
          other.registeredMobileNumber == this.registeredMobileNumber &&
          other.activationDate == this.activationDate &&
          other.lastValidationDate == this.lastValidationDate &&
          other.lastErrorCode == this.lastErrorCode &&
          other.signedPayload == this.signedPayload &&
          other.signedSignature == this.signedSignature &&
          other.signingKeyId == this.signingKeyId &&
          other.offlineValidUntil == this.offlineValidUntil &&
          other.lastTrustedServerTime == this.lastTrustedServerTime &&
          other.lastAcceptedLocalTime == this.lastAcceptedLocalTime &&
          other.tokenVersion == this.tokenVersion &&
          other.minimumSupportedAppVersion == this.minimumSupportedAppVersion &&
          other.tokenId == this.tokenId &&
          other.updatedAt == this.updatedAt);
}

class LicenceCacheCompanion extends UpdateCompanion<LicenceCacheData> {
  final Value<int> id;
  final Value<String> licenceIdentifier;
  final Value<String> status;
  final Value<String> registeredDeviceIdentifier;
  final Value<String> registeredMobileNumber;
  final Value<DateTime?> activationDate;
  final Value<DateTime?> lastValidationDate;
  final Value<String?> lastErrorCode;
  final Value<String?> signedPayload;
  final Value<String?> signedSignature;
  final Value<String?> signingKeyId;
  final Value<DateTime?> offlineValidUntil;
  final Value<DateTime?> lastTrustedServerTime;
  final Value<DateTime?> lastAcceptedLocalTime;
  final Value<int?> tokenVersion;
  final Value<String?> minimumSupportedAppVersion;
  final Value<String?> tokenId;
  final Value<DateTime> updatedAt;
  const LicenceCacheCompanion({
    this.id = const Value.absent(),
    this.licenceIdentifier = const Value.absent(),
    this.status = const Value.absent(),
    this.registeredDeviceIdentifier = const Value.absent(),
    this.registeredMobileNumber = const Value.absent(),
    this.activationDate = const Value.absent(),
    this.lastValidationDate = const Value.absent(),
    this.lastErrorCode = const Value.absent(),
    this.signedPayload = const Value.absent(),
    this.signedSignature = const Value.absent(),
    this.signingKeyId = const Value.absent(),
    this.offlineValidUntil = const Value.absent(),
    this.lastTrustedServerTime = const Value.absent(),
    this.lastAcceptedLocalTime = const Value.absent(),
    this.tokenVersion = const Value.absent(),
    this.minimumSupportedAppVersion = const Value.absent(),
    this.tokenId = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  LicenceCacheCompanion.insert({
    this.id = const Value.absent(),
    required String licenceIdentifier,
    required String status,
    required String registeredDeviceIdentifier,
    required String registeredMobileNumber,
    this.activationDate = const Value.absent(),
    this.lastValidationDate = const Value.absent(),
    this.lastErrorCode = const Value.absent(),
    this.signedPayload = const Value.absent(),
    this.signedSignature = const Value.absent(),
    this.signingKeyId = const Value.absent(),
    this.offlineValidUntil = const Value.absent(),
    this.lastTrustedServerTime = const Value.absent(),
    this.lastAcceptedLocalTime = const Value.absent(),
    this.tokenVersion = const Value.absent(),
    this.minimumSupportedAppVersion = const Value.absent(),
    this.tokenId = const Value.absent(),
    required DateTime updatedAt,
  }) : licenceIdentifier = Value(licenceIdentifier),
       status = Value(status),
       registeredDeviceIdentifier = Value(registeredDeviceIdentifier),
       registeredMobileNumber = Value(registeredMobileNumber),
       updatedAt = Value(updatedAt);
  static Insertable<LicenceCacheData> custom({
    Expression<int>? id,
    Expression<String>? licenceIdentifier,
    Expression<String>? status,
    Expression<String>? registeredDeviceIdentifier,
    Expression<String>? registeredMobileNumber,
    Expression<DateTime>? activationDate,
    Expression<DateTime>? lastValidationDate,
    Expression<String>? lastErrorCode,
    Expression<String>? signedPayload,
    Expression<String>? signedSignature,
    Expression<String>? signingKeyId,
    Expression<DateTime>? offlineValidUntil,
    Expression<DateTime>? lastTrustedServerTime,
    Expression<DateTime>? lastAcceptedLocalTime,
    Expression<int>? tokenVersion,
    Expression<String>? minimumSupportedAppVersion,
    Expression<String>? tokenId,
    Expression<DateTime>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (licenceIdentifier != null) 'licence_identifier': licenceIdentifier,
      if (status != null) 'status': status,
      if (registeredDeviceIdentifier != null)
        'registered_device_identifier': registeredDeviceIdentifier,
      if (registeredMobileNumber != null)
        'registered_mobile_number': registeredMobileNumber,
      if (activationDate != null) 'activation_date': activationDate,
      if (lastValidationDate != null)
        'last_validation_date': lastValidationDate,
      if (lastErrorCode != null) 'last_error_code': lastErrorCode,
      if (signedPayload != null) 'signed_payload': signedPayload,
      if (signedSignature != null) 'signed_signature': signedSignature,
      if (signingKeyId != null) 'signing_key_id': signingKeyId,
      if (offlineValidUntil != null) 'offline_valid_until': offlineValidUntil,
      if (lastTrustedServerTime != null)
        'last_trusted_server_time': lastTrustedServerTime,
      if (lastAcceptedLocalTime != null)
        'last_accepted_local_time': lastAcceptedLocalTime,
      if (tokenVersion != null) 'token_version': tokenVersion,
      if (minimumSupportedAppVersion != null)
        'minimum_supported_app_version': minimumSupportedAppVersion,
      if (tokenId != null) 'token_id': tokenId,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  LicenceCacheCompanion copyWith({
    Value<int>? id,
    Value<String>? licenceIdentifier,
    Value<String>? status,
    Value<String>? registeredDeviceIdentifier,
    Value<String>? registeredMobileNumber,
    Value<DateTime?>? activationDate,
    Value<DateTime?>? lastValidationDate,
    Value<String?>? lastErrorCode,
    Value<String?>? signedPayload,
    Value<String?>? signedSignature,
    Value<String?>? signingKeyId,
    Value<DateTime?>? offlineValidUntil,
    Value<DateTime?>? lastTrustedServerTime,
    Value<DateTime?>? lastAcceptedLocalTime,
    Value<int?>? tokenVersion,
    Value<String?>? minimumSupportedAppVersion,
    Value<String?>? tokenId,
    Value<DateTime>? updatedAt,
  }) {
    return LicenceCacheCompanion(
      id: id ?? this.id,
      licenceIdentifier: licenceIdentifier ?? this.licenceIdentifier,
      status: status ?? this.status,
      registeredDeviceIdentifier:
          registeredDeviceIdentifier ?? this.registeredDeviceIdentifier,
      registeredMobileNumber:
          registeredMobileNumber ?? this.registeredMobileNumber,
      activationDate: activationDate ?? this.activationDate,
      lastValidationDate: lastValidationDate ?? this.lastValidationDate,
      lastErrorCode: lastErrorCode ?? this.lastErrorCode,
      signedPayload: signedPayload ?? this.signedPayload,
      signedSignature: signedSignature ?? this.signedSignature,
      signingKeyId: signingKeyId ?? this.signingKeyId,
      offlineValidUntil: offlineValidUntil ?? this.offlineValidUntil,
      lastTrustedServerTime:
          lastTrustedServerTime ?? this.lastTrustedServerTime,
      lastAcceptedLocalTime:
          lastAcceptedLocalTime ?? this.lastAcceptedLocalTime,
      tokenVersion: tokenVersion ?? this.tokenVersion,
      minimumSupportedAppVersion:
          minimumSupportedAppVersion ?? this.minimumSupportedAppVersion,
      tokenId: tokenId ?? this.tokenId,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (licenceIdentifier.present) {
      map['licence_identifier'] = Variable<String>(licenceIdentifier.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (registeredDeviceIdentifier.present) {
      map['registered_device_identifier'] = Variable<String>(
        registeredDeviceIdentifier.value,
      );
    }
    if (registeredMobileNumber.present) {
      map['registered_mobile_number'] = Variable<String>(
        registeredMobileNumber.value,
      );
    }
    if (activationDate.present) {
      map['activation_date'] = Variable<DateTime>(activationDate.value);
    }
    if (lastValidationDate.present) {
      map['last_validation_date'] = Variable<DateTime>(
        lastValidationDate.value,
      );
    }
    if (lastErrorCode.present) {
      map['last_error_code'] = Variable<String>(lastErrorCode.value);
    }
    if (signedPayload.present) {
      map['signed_payload'] = Variable<String>(signedPayload.value);
    }
    if (signedSignature.present) {
      map['signed_signature'] = Variable<String>(signedSignature.value);
    }
    if (signingKeyId.present) {
      map['signing_key_id'] = Variable<String>(signingKeyId.value);
    }
    if (offlineValidUntil.present) {
      map['offline_valid_until'] = Variable<DateTime>(offlineValidUntil.value);
    }
    if (lastTrustedServerTime.present) {
      map['last_trusted_server_time'] = Variable<DateTime>(
        lastTrustedServerTime.value,
      );
    }
    if (lastAcceptedLocalTime.present) {
      map['last_accepted_local_time'] = Variable<DateTime>(
        lastAcceptedLocalTime.value,
      );
    }
    if (tokenVersion.present) {
      map['token_version'] = Variable<int>(tokenVersion.value);
    }
    if (minimumSupportedAppVersion.present) {
      map['minimum_supported_app_version'] = Variable<String>(
        minimumSupportedAppVersion.value,
      );
    }
    if (tokenId.present) {
      map['token_id'] = Variable<String>(tokenId.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LicenceCacheCompanion(')
          ..write('id: $id, ')
          ..write('licenceIdentifier: $licenceIdentifier, ')
          ..write('status: $status, ')
          ..write('registeredDeviceIdentifier: $registeredDeviceIdentifier, ')
          ..write('registeredMobileNumber: $registeredMobileNumber, ')
          ..write('activationDate: $activationDate, ')
          ..write('lastValidationDate: $lastValidationDate, ')
          ..write('lastErrorCode: $lastErrorCode, ')
          ..write('signedPayload: $signedPayload, ')
          ..write('signedSignature: $signedSignature, ')
          ..write('signingKeyId: $signingKeyId, ')
          ..write('offlineValidUntil: $offlineValidUntil, ')
          ..write('lastTrustedServerTime: $lastTrustedServerTime, ')
          ..write('lastAcceptedLocalTime: $lastAcceptedLocalTime, ')
          ..write('tokenVersion: $tokenVersion, ')
          ..write('minimumSupportedAppVersion: $minimumSupportedAppVersion, ')
          ..write('tokenId: $tokenId, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

class $ManagedAssetsTable extends ManagedAssets
    with TableInfo<$ManagedAssetsTable, ManagedAssetRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ManagedAssetsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _assetTypeMeta = const VerificationMeta(
    'assetType',
  );
  @override
  late final GeneratedColumn<String> assetType = GeneratedColumn<String>(
    'asset_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _mimeTypeMeta = const VerificationMeta(
    'mimeType',
  );
  @override
  late final GeneratedColumn<String> mimeType = GeneratedColumn<String>(
    'mime_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _originalFilenameMeta = const VerificationMeta(
    'originalFilename',
  );
  @override
  late final GeneratedColumn<String> originalFilename = GeneratedColumn<String>(
    'original_filename',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _imageBytesMeta = const VerificationMeta(
    'imageBytes',
  );
  @override
  late final GeneratedColumn<Uint8List> imageBytes = GeneratedColumn<Uint8List>(
    'image_bytes',
    aliasedName,
    false,
    type: DriftSqlType.blob,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sha256Meta = const VerificationMeta('sha256');
  @override
  late final GeneratedColumn<String> sha256 = GeneratedColumn<String>(
    'sha256',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _widthMeta = const VerificationMeta('width');
  @override
  late final GeneratedColumn<int> width = GeneratedColumn<int>(
    'width',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _heightMeta = const VerificationMeta('height');
  @override
  late final GeneratedColumn<int> height = GeneratedColumn<int>(
    'height',
    aliasedName,
    false,
    type: DriftSqlType.int,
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
  static const VerificationMeta _isActiveMeta = const VerificationMeta(
    'isActive',
  );
  @override
  late final GeneratedColumn<bool> isActive = GeneratedColumn<bool>(
    'is_active',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_active" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    assetType,
    mimeType,
    originalFilename,
    imageBytes,
    sha256,
    width,
    height,
    createdAt,
    isActive,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'managed_assets';
  @override
  VerificationContext validateIntegrity(
    Insertable<ManagedAssetRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('asset_type')) {
      context.handle(
        _assetTypeMeta,
        assetType.isAcceptableOrUnknown(data['asset_type']!, _assetTypeMeta),
      );
    } else if (isInserting) {
      context.missing(_assetTypeMeta);
    }
    if (data.containsKey('mime_type')) {
      context.handle(
        _mimeTypeMeta,
        mimeType.isAcceptableOrUnknown(data['mime_type']!, _mimeTypeMeta),
      );
    } else if (isInserting) {
      context.missing(_mimeTypeMeta);
    }
    if (data.containsKey('original_filename')) {
      context.handle(
        _originalFilenameMeta,
        originalFilename.isAcceptableOrUnknown(
          data['original_filename']!,
          _originalFilenameMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_originalFilenameMeta);
    }
    if (data.containsKey('image_bytes')) {
      context.handle(
        _imageBytesMeta,
        imageBytes.isAcceptableOrUnknown(data['image_bytes']!, _imageBytesMeta),
      );
    } else if (isInserting) {
      context.missing(_imageBytesMeta);
    }
    if (data.containsKey('sha256')) {
      context.handle(
        _sha256Meta,
        sha256.isAcceptableOrUnknown(data['sha256']!, _sha256Meta),
      );
    } else if (isInserting) {
      context.missing(_sha256Meta);
    }
    if (data.containsKey('width')) {
      context.handle(
        _widthMeta,
        width.isAcceptableOrUnknown(data['width']!, _widthMeta),
      );
    } else if (isInserting) {
      context.missing(_widthMeta);
    }
    if (data.containsKey('height')) {
      context.handle(
        _heightMeta,
        height.isAcceptableOrUnknown(data['height']!, _heightMeta),
      );
    } else if (isInserting) {
      context.missing(_heightMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('is_active')) {
      context.handle(
        _isActiveMeta,
        isActive.isAcceptableOrUnknown(data['is_active']!, _isActiveMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {assetType, sha256},
  ];
  @override
  ManagedAssetRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ManagedAssetRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      assetType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}asset_type'],
      )!,
      mimeType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}mime_type'],
      )!,
      originalFilename: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}original_filename'],
      )!,
      imageBytes: attachedDatabase.typeMapping.read(
        DriftSqlType.blob,
        data['${effectivePrefix}image_bytes'],
      )!,
      sha256: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sha256'],
      )!,
      width: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}width'],
      )!,
      height: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}height'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      isActive: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_active'],
      )!,
    );
  }

  @override
  $ManagedAssetsTable createAlias(String alias) {
    return $ManagedAssetsTable(attachedDatabase, alias);
  }
}

class ManagedAssetRow extends DataClass implements Insertable<ManagedAssetRow> {
  final String id;
  final String assetType;
  final String mimeType;
  final String originalFilename;
  final Uint8List imageBytes;
  final String sha256;
  final int width;
  final int height;
  final DateTime createdAt;
  final bool isActive;
  const ManagedAssetRow({
    required this.id,
    required this.assetType,
    required this.mimeType,
    required this.originalFilename,
    required this.imageBytes,
    required this.sha256,
    required this.width,
    required this.height,
    required this.createdAt,
    required this.isActive,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['asset_type'] = Variable<String>(assetType);
    map['mime_type'] = Variable<String>(mimeType);
    map['original_filename'] = Variable<String>(originalFilename);
    map['image_bytes'] = Variable<Uint8List>(imageBytes);
    map['sha256'] = Variable<String>(sha256);
    map['width'] = Variable<int>(width);
    map['height'] = Variable<int>(height);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['is_active'] = Variable<bool>(isActive);
    return map;
  }

  ManagedAssetsCompanion toCompanion(bool nullToAbsent) {
    return ManagedAssetsCompanion(
      id: Value(id),
      assetType: Value(assetType),
      mimeType: Value(mimeType),
      originalFilename: Value(originalFilename),
      imageBytes: Value(imageBytes),
      sha256: Value(sha256),
      width: Value(width),
      height: Value(height),
      createdAt: Value(createdAt),
      isActive: Value(isActive),
    );
  }

  factory ManagedAssetRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ManagedAssetRow(
      id: serializer.fromJson<String>(json['id']),
      assetType: serializer.fromJson<String>(json['assetType']),
      mimeType: serializer.fromJson<String>(json['mimeType']),
      originalFilename: serializer.fromJson<String>(json['originalFilename']),
      imageBytes: serializer.fromJson<Uint8List>(json['imageBytes']),
      sha256: serializer.fromJson<String>(json['sha256']),
      width: serializer.fromJson<int>(json['width']),
      height: serializer.fromJson<int>(json['height']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      isActive: serializer.fromJson<bool>(json['isActive']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'assetType': serializer.toJson<String>(assetType),
      'mimeType': serializer.toJson<String>(mimeType),
      'originalFilename': serializer.toJson<String>(originalFilename),
      'imageBytes': serializer.toJson<Uint8List>(imageBytes),
      'sha256': serializer.toJson<String>(sha256),
      'width': serializer.toJson<int>(width),
      'height': serializer.toJson<int>(height),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'isActive': serializer.toJson<bool>(isActive),
    };
  }

  ManagedAssetRow copyWith({
    String? id,
    String? assetType,
    String? mimeType,
    String? originalFilename,
    Uint8List? imageBytes,
    String? sha256,
    int? width,
    int? height,
    DateTime? createdAt,
    bool? isActive,
  }) => ManagedAssetRow(
    id: id ?? this.id,
    assetType: assetType ?? this.assetType,
    mimeType: mimeType ?? this.mimeType,
    originalFilename: originalFilename ?? this.originalFilename,
    imageBytes: imageBytes ?? this.imageBytes,
    sha256: sha256 ?? this.sha256,
    width: width ?? this.width,
    height: height ?? this.height,
    createdAt: createdAt ?? this.createdAt,
    isActive: isActive ?? this.isActive,
  );
  ManagedAssetRow copyWithCompanion(ManagedAssetsCompanion data) {
    return ManagedAssetRow(
      id: data.id.present ? data.id.value : this.id,
      assetType: data.assetType.present ? data.assetType.value : this.assetType,
      mimeType: data.mimeType.present ? data.mimeType.value : this.mimeType,
      originalFilename: data.originalFilename.present
          ? data.originalFilename.value
          : this.originalFilename,
      imageBytes: data.imageBytes.present
          ? data.imageBytes.value
          : this.imageBytes,
      sha256: data.sha256.present ? data.sha256.value : this.sha256,
      width: data.width.present ? data.width.value : this.width,
      height: data.height.present ? data.height.value : this.height,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      isActive: data.isActive.present ? data.isActive.value : this.isActive,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ManagedAssetRow(')
          ..write('id: $id, ')
          ..write('assetType: $assetType, ')
          ..write('mimeType: $mimeType, ')
          ..write('originalFilename: $originalFilename, ')
          ..write('imageBytes: $imageBytes, ')
          ..write('sha256: $sha256, ')
          ..write('width: $width, ')
          ..write('height: $height, ')
          ..write('createdAt: $createdAt, ')
          ..write('isActive: $isActive')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    assetType,
    mimeType,
    originalFilename,
    $driftBlobEquality.hash(imageBytes),
    sha256,
    width,
    height,
    createdAt,
    isActive,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ManagedAssetRow &&
          other.id == this.id &&
          other.assetType == this.assetType &&
          other.mimeType == this.mimeType &&
          other.originalFilename == this.originalFilename &&
          $driftBlobEquality.equals(other.imageBytes, this.imageBytes) &&
          other.sha256 == this.sha256 &&
          other.width == this.width &&
          other.height == this.height &&
          other.createdAt == this.createdAt &&
          other.isActive == this.isActive);
}

class ManagedAssetsCompanion extends UpdateCompanion<ManagedAssetRow> {
  final Value<String> id;
  final Value<String> assetType;
  final Value<String> mimeType;
  final Value<String> originalFilename;
  final Value<Uint8List> imageBytes;
  final Value<String> sha256;
  final Value<int> width;
  final Value<int> height;
  final Value<DateTime> createdAt;
  final Value<bool> isActive;
  final Value<int> rowid;
  const ManagedAssetsCompanion({
    this.id = const Value.absent(),
    this.assetType = const Value.absent(),
    this.mimeType = const Value.absent(),
    this.originalFilename = const Value.absent(),
    this.imageBytes = const Value.absent(),
    this.sha256 = const Value.absent(),
    this.width = const Value.absent(),
    this.height = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.isActive = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ManagedAssetsCompanion.insert({
    required String id,
    required String assetType,
    required String mimeType,
    required String originalFilename,
    required Uint8List imageBytes,
    required String sha256,
    required int width,
    required int height,
    required DateTime createdAt,
    this.isActive = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       assetType = Value(assetType),
       mimeType = Value(mimeType),
       originalFilename = Value(originalFilename),
       imageBytes = Value(imageBytes),
       sha256 = Value(sha256),
       width = Value(width),
       height = Value(height),
       createdAt = Value(createdAt);
  static Insertable<ManagedAssetRow> custom({
    Expression<String>? id,
    Expression<String>? assetType,
    Expression<String>? mimeType,
    Expression<String>? originalFilename,
    Expression<Uint8List>? imageBytes,
    Expression<String>? sha256,
    Expression<int>? width,
    Expression<int>? height,
    Expression<DateTime>? createdAt,
    Expression<bool>? isActive,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (assetType != null) 'asset_type': assetType,
      if (mimeType != null) 'mime_type': mimeType,
      if (originalFilename != null) 'original_filename': originalFilename,
      if (imageBytes != null) 'image_bytes': imageBytes,
      if (sha256 != null) 'sha256': sha256,
      if (width != null) 'width': width,
      if (height != null) 'height': height,
      if (createdAt != null) 'created_at': createdAt,
      if (isActive != null) 'is_active': isActive,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ManagedAssetsCompanion copyWith({
    Value<String>? id,
    Value<String>? assetType,
    Value<String>? mimeType,
    Value<String>? originalFilename,
    Value<Uint8List>? imageBytes,
    Value<String>? sha256,
    Value<int>? width,
    Value<int>? height,
    Value<DateTime>? createdAt,
    Value<bool>? isActive,
    Value<int>? rowid,
  }) {
    return ManagedAssetsCompanion(
      id: id ?? this.id,
      assetType: assetType ?? this.assetType,
      mimeType: mimeType ?? this.mimeType,
      originalFilename: originalFilename ?? this.originalFilename,
      imageBytes: imageBytes ?? this.imageBytes,
      sha256: sha256 ?? this.sha256,
      width: width ?? this.width,
      height: height ?? this.height,
      createdAt: createdAt ?? this.createdAt,
      isActive: isActive ?? this.isActive,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (assetType.present) {
      map['asset_type'] = Variable<String>(assetType.value);
    }
    if (mimeType.present) {
      map['mime_type'] = Variable<String>(mimeType.value);
    }
    if (originalFilename.present) {
      map['original_filename'] = Variable<String>(originalFilename.value);
    }
    if (imageBytes.present) {
      map['image_bytes'] = Variable<Uint8List>(imageBytes.value);
    }
    if (sha256.present) {
      map['sha256'] = Variable<String>(sha256.value);
    }
    if (width.present) {
      map['width'] = Variable<int>(width.value);
    }
    if (height.present) {
      map['height'] = Variable<int>(height.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (isActive.present) {
      map['is_active'] = Variable<bool>(isActive.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ManagedAssetsCompanion(')
          ..write('id: $id, ')
          ..write('assetType: $assetType, ')
          ..write('mimeType: $mimeType, ')
          ..write('originalFilename: $originalFilename, ')
          ..write('imageBytes: $imageBytes, ')
          ..write('sha256: $sha256, ')
          ..write('width: $width, ')
          ..write('height: $height, ')
          ..write('createdAt: $createdAt, ')
          ..write('isActive: $isActive, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $UserProfileRevisionsTable extends UserProfileRevisions
    with TableInfo<$UserProfileRevisionsTable, UserProfileRevisionRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $UserProfileRevisionsTable(this.attachedDatabase, [this._alias]);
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
  late final GeneratedColumn<int> userId = GeneratedColumn<int>(
    'user_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES app_users (id) ON DELETE RESTRICT',
    ),
  );
  static const VerificationMeta _revisionNumberMeta = const VerificationMeta(
    'revisionNumber',
  );
  @override
  late final GeneratedColumn<int> revisionNumber = GeneratedColumn<int>(
    'revision_number',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _displayNameMeta = const VerificationMeta(
    'displayName',
  );
  @override
  late final GeneratedColumn<String> displayName = GeneratedColumn<String>(
    'display_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _phoneNumberMeta = const VerificationMeta(
    'phoneNumber',
  );
  @override
  late final GeneratedColumn<String> phoneNumber = GeneratedColumn<String>(
    'phone_number',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _emailMeta = const VerificationMeta('email');
  @override
  late final GeneratedColumn<String> email = GeneratedColumn<String>(
    'email',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _photoAssetIdMeta = const VerificationMeta(
    'photoAssetId',
  );
  @override
  late final GeneratedColumn<String> photoAssetId = GeneratedColumn<String>(
    'photo_asset_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES managed_assets (id) ON DELETE RESTRICT',
    ),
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
  static const VerificationMeta _isCurrentMeta = const VerificationMeta(
    'isCurrent',
  );
  @override
  late final GeneratedColumn<bool> isCurrent = GeneratedColumn<bool>(
    'is_current',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_current" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    userId,
    revisionNumber,
    displayName,
    phoneNumber,
    email,
    photoAssetId,
    createdAt,
    isCurrent,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'user_profile_revisions';
  @override
  VerificationContext validateIntegrity(
    Insertable<UserProfileRevisionRow> instance, {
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
    if (data.containsKey('revision_number')) {
      context.handle(
        _revisionNumberMeta,
        revisionNumber.isAcceptableOrUnknown(
          data['revision_number']!,
          _revisionNumberMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_revisionNumberMeta);
    }
    if (data.containsKey('display_name')) {
      context.handle(
        _displayNameMeta,
        displayName.isAcceptableOrUnknown(
          data['display_name']!,
          _displayNameMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_displayNameMeta);
    }
    if (data.containsKey('phone_number')) {
      context.handle(
        _phoneNumberMeta,
        phoneNumber.isAcceptableOrUnknown(
          data['phone_number']!,
          _phoneNumberMeta,
        ),
      );
    }
    if (data.containsKey('email')) {
      context.handle(
        _emailMeta,
        email.isAcceptableOrUnknown(data['email']!, _emailMeta),
      );
    }
    if (data.containsKey('photo_asset_id')) {
      context.handle(
        _photoAssetIdMeta,
        photoAssetId.isAcceptableOrUnknown(
          data['photo_asset_id']!,
          _photoAssetIdMeta,
        ),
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
    if (data.containsKey('is_current')) {
      context.handle(
        _isCurrentMeta,
        isCurrent.isAcceptableOrUnknown(data['is_current']!, _isCurrentMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {userId, revisionNumber},
  ];
  @override
  UserProfileRevisionRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return UserProfileRevisionRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      userId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}user_id'],
      )!,
      revisionNumber: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}revision_number'],
      )!,
      displayName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}display_name'],
      )!,
      phoneNumber: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}phone_number'],
      ),
      email: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}email'],
      ),
      photoAssetId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}photo_asset_id'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      isCurrent: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_current'],
      )!,
    );
  }

  @override
  $UserProfileRevisionsTable createAlias(String alias) {
    return $UserProfileRevisionsTable(attachedDatabase, alias);
  }
}

class UserProfileRevisionRow extends DataClass
    implements Insertable<UserProfileRevisionRow> {
  final int id;
  final int userId;
  final int revisionNumber;
  final String displayName;
  final String? phoneNumber;
  final String? email;
  final String? photoAssetId;
  final DateTime createdAt;
  final bool isCurrent;
  const UserProfileRevisionRow({
    required this.id,
    required this.userId,
    required this.revisionNumber,
    required this.displayName,
    this.phoneNumber,
    this.email,
    this.photoAssetId,
    required this.createdAt,
    required this.isCurrent,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['user_id'] = Variable<int>(userId);
    map['revision_number'] = Variable<int>(revisionNumber);
    map['display_name'] = Variable<String>(displayName);
    if (!nullToAbsent || phoneNumber != null) {
      map['phone_number'] = Variable<String>(phoneNumber);
    }
    if (!nullToAbsent || email != null) {
      map['email'] = Variable<String>(email);
    }
    if (!nullToAbsent || photoAssetId != null) {
      map['photo_asset_id'] = Variable<String>(photoAssetId);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    map['is_current'] = Variable<bool>(isCurrent);
    return map;
  }

  UserProfileRevisionsCompanion toCompanion(bool nullToAbsent) {
    return UserProfileRevisionsCompanion(
      id: Value(id),
      userId: Value(userId),
      revisionNumber: Value(revisionNumber),
      displayName: Value(displayName),
      phoneNumber: phoneNumber == null && nullToAbsent
          ? const Value.absent()
          : Value(phoneNumber),
      email: email == null && nullToAbsent
          ? const Value.absent()
          : Value(email),
      photoAssetId: photoAssetId == null && nullToAbsent
          ? const Value.absent()
          : Value(photoAssetId),
      createdAt: Value(createdAt),
      isCurrent: Value(isCurrent),
    );
  }

  factory UserProfileRevisionRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return UserProfileRevisionRow(
      id: serializer.fromJson<int>(json['id']),
      userId: serializer.fromJson<int>(json['userId']),
      revisionNumber: serializer.fromJson<int>(json['revisionNumber']),
      displayName: serializer.fromJson<String>(json['displayName']),
      phoneNumber: serializer.fromJson<String?>(json['phoneNumber']),
      email: serializer.fromJson<String?>(json['email']),
      photoAssetId: serializer.fromJson<String?>(json['photoAssetId']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      isCurrent: serializer.fromJson<bool>(json['isCurrent']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'userId': serializer.toJson<int>(userId),
      'revisionNumber': serializer.toJson<int>(revisionNumber),
      'displayName': serializer.toJson<String>(displayName),
      'phoneNumber': serializer.toJson<String?>(phoneNumber),
      'email': serializer.toJson<String?>(email),
      'photoAssetId': serializer.toJson<String?>(photoAssetId),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'isCurrent': serializer.toJson<bool>(isCurrent),
    };
  }

  UserProfileRevisionRow copyWith({
    int? id,
    int? userId,
    int? revisionNumber,
    String? displayName,
    Value<String?> phoneNumber = const Value.absent(),
    Value<String?> email = const Value.absent(),
    Value<String?> photoAssetId = const Value.absent(),
    DateTime? createdAt,
    bool? isCurrent,
  }) => UserProfileRevisionRow(
    id: id ?? this.id,
    userId: userId ?? this.userId,
    revisionNumber: revisionNumber ?? this.revisionNumber,
    displayName: displayName ?? this.displayName,
    phoneNumber: phoneNumber.present ? phoneNumber.value : this.phoneNumber,
    email: email.present ? email.value : this.email,
    photoAssetId: photoAssetId.present ? photoAssetId.value : this.photoAssetId,
    createdAt: createdAt ?? this.createdAt,
    isCurrent: isCurrent ?? this.isCurrent,
  );
  UserProfileRevisionRow copyWithCompanion(UserProfileRevisionsCompanion data) {
    return UserProfileRevisionRow(
      id: data.id.present ? data.id.value : this.id,
      userId: data.userId.present ? data.userId.value : this.userId,
      revisionNumber: data.revisionNumber.present
          ? data.revisionNumber.value
          : this.revisionNumber,
      displayName: data.displayName.present
          ? data.displayName.value
          : this.displayName,
      phoneNumber: data.phoneNumber.present
          ? data.phoneNumber.value
          : this.phoneNumber,
      email: data.email.present ? data.email.value : this.email,
      photoAssetId: data.photoAssetId.present
          ? data.photoAssetId.value
          : this.photoAssetId,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      isCurrent: data.isCurrent.present ? data.isCurrent.value : this.isCurrent,
    );
  }

  @override
  String toString() {
    return (StringBuffer('UserProfileRevisionRow(')
          ..write('id: $id, ')
          ..write('userId: $userId, ')
          ..write('revisionNumber: $revisionNumber, ')
          ..write('displayName: $displayName, ')
          ..write('phoneNumber: $phoneNumber, ')
          ..write('email: $email, ')
          ..write('photoAssetId: $photoAssetId, ')
          ..write('createdAt: $createdAt, ')
          ..write('isCurrent: $isCurrent')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    userId,
    revisionNumber,
    displayName,
    phoneNumber,
    email,
    photoAssetId,
    createdAt,
    isCurrent,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is UserProfileRevisionRow &&
          other.id == this.id &&
          other.userId == this.userId &&
          other.revisionNumber == this.revisionNumber &&
          other.displayName == this.displayName &&
          other.phoneNumber == this.phoneNumber &&
          other.email == this.email &&
          other.photoAssetId == this.photoAssetId &&
          other.createdAt == this.createdAt &&
          other.isCurrent == this.isCurrent);
}

class UserProfileRevisionsCompanion
    extends UpdateCompanion<UserProfileRevisionRow> {
  final Value<int> id;
  final Value<int> userId;
  final Value<int> revisionNumber;
  final Value<String> displayName;
  final Value<String?> phoneNumber;
  final Value<String?> email;
  final Value<String?> photoAssetId;
  final Value<DateTime> createdAt;
  final Value<bool> isCurrent;
  const UserProfileRevisionsCompanion({
    this.id = const Value.absent(),
    this.userId = const Value.absent(),
    this.revisionNumber = const Value.absent(),
    this.displayName = const Value.absent(),
    this.phoneNumber = const Value.absent(),
    this.email = const Value.absent(),
    this.photoAssetId = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.isCurrent = const Value.absent(),
  });
  UserProfileRevisionsCompanion.insert({
    this.id = const Value.absent(),
    required int userId,
    required int revisionNumber,
    required String displayName,
    this.phoneNumber = const Value.absent(),
    this.email = const Value.absent(),
    this.photoAssetId = const Value.absent(),
    required DateTime createdAt,
    this.isCurrent = const Value.absent(),
  }) : userId = Value(userId),
       revisionNumber = Value(revisionNumber),
       displayName = Value(displayName),
       createdAt = Value(createdAt);
  static Insertable<UserProfileRevisionRow> custom({
    Expression<int>? id,
    Expression<int>? userId,
    Expression<int>? revisionNumber,
    Expression<String>? displayName,
    Expression<String>? phoneNumber,
    Expression<String>? email,
    Expression<String>? photoAssetId,
    Expression<DateTime>? createdAt,
    Expression<bool>? isCurrent,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (userId != null) 'user_id': userId,
      if (revisionNumber != null) 'revision_number': revisionNumber,
      if (displayName != null) 'display_name': displayName,
      if (phoneNumber != null) 'phone_number': phoneNumber,
      if (email != null) 'email': email,
      if (photoAssetId != null) 'photo_asset_id': photoAssetId,
      if (createdAt != null) 'created_at': createdAt,
      if (isCurrent != null) 'is_current': isCurrent,
    });
  }

  UserProfileRevisionsCompanion copyWith({
    Value<int>? id,
    Value<int>? userId,
    Value<int>? revisionNumber,
    Value<String>? displayName,
    Value<String?>? phoneNumber,
    Value<String?>? email,
    Value<String?>? photoAssetId,
    Value<DateTime>? createdAt,
    Value<bool>? isCurrent,
  }) {
    return UserProfileRevisionsCompanion(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      revisionNumber: revisionNumber ?? this.revisionNumber,
      displayName: displayName ?? this.displayName,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      email: email ?? this.email,
      photoAssetId: photoAssetId ?? this.photoAssetId,
      createdAt: createdAt ?? this.createdAt,
      isCurrent: isCurrent ?? this.isCurrent,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (userId.present) {
      map['user_id'] = Variable<int>(userId.value);
    }
    if (revisionNumber.present) {
      map['revision_number'] = Variable<int>(revisionNumber.value);
    }
    if (displayName.present) {
      map['display_name'] = Variable<String>(displayName.value);
    }
    if (phoneNumber.present) {
      map['phone_number'] = Variable<String>(phoneNumber.value);
    }
    if (email.present) {
      map['email'] = Variable<String>(email.value);
    }
    if (photoAssetId.present) {
      map['photo_asset_id'] = Variable<String>(photoAssetId.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (isCurrent.present) {
      map['is_current'] = Variable<bool>(isCurrent.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('UserProfileRevisionsCompanion(')
          ..write('id: $id, ')
          ..write('userId: $userId, ')
          ..write('revisionNumber: $revisionNumber, ')
          ..write('displayName: $displayName, ')
          ..write('phoneNumber: $phoneNumber, ')
          ..write('email: $email, ')
          ..write('photoAssetId: $photoAssetId, ')
          ..write('createdAt: $createdAt, ')
          ..write('isCurrent: $isCurrent')
          ..write(')'))
        .toString();
  }
}

class $BusinessProfileVersionsTable extends BusinessProfileVersions
    with TableInfo<$BusinessProfileVersionsTable, BusinessProfileVersionRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $BusinessProfileVersionsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _versionNumberMeta = const VerificationMeta(
    'versionNumber',
  );
  @override
  late final GeneratedColumn<int> versionNumber = GeneratedColumn<int>(
    'version_number',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _effectiveFromMeta = const VerificationMeta(
    'effectiveFrom',
  );
  @override
  late final GeneratedColumn<DateTime> effectiveFrom =
      GeneratedColumn<DateTime>(
        'effective_from',
        aliasedName,
        false,
        type: DriftSqlType.dateTime,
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
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _isActiveMeta = const VerificationMeta(
    'isActive',
  );
  @override
  late final GeneratedColumn<bool> isActive = GeneratedColumn<bool>(
    'is_active',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_active" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _isDraftMeta = const VerificationMeta(
    'isDraft',
  );
  @override
  late final GeneratedColumn<bool> isDraft = GeneratedColumn<bool>(
    'is_draft',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_draft" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _legalBusinessNameMeta = const VerificationMeta(
    'legalBusinessName',
  );
  @override
  late final GeneratedColumn<String> legalBusinessName =
      GeneratedColumn<String>(
        'legal_business_name',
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
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _logoPathMeta = const VerificationMeta(
    'logoPath',
  );
  @override
  late final GeneratedColumn<String> logoPath = GeneratedColumn<String>(
    'logo_path',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _logoAssetIdMeta = const VerificationMeta(
    'logoAssetId',
  );
  @override
  late final GeneratedColumn<String> logoAssetId = GeneratedColumn<String>(
    'logo_asset_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES managed_assets (id) ON DELETE RESTRICT',
    ),
  );
  static const VerificationMeta _addressLine1Meta = const VerificationMeta(
    'addressLine1',
  );
  @override
  late final GeneratedColumn<String> addressLine1 = GeneratedColumn<String>(
    'address_line1',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _addressLine2Meta = const VerificationMeta(
    'addressLine2',
  );
  @override
  late final GeneratedColumn<String> addressLine2 = GeneratedColumn<String>(
    'address_line2',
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
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _stateMeta = const VerificationMeta('state');
  @override
  late final GeneratedColumn<String> state = GeneratedColumn<String>(
    'state',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _stateCodeMeta = const VerificationMeta(
    'stateCode',
  );
  @override
  late final GeneratedColumn<String> stateCode = GeneratedColumn<String>(
    'state_code',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _pinCodeMeta = const VerificationMeta(
    'pinCode',
  );
  @override
  late final GeneratedColumn<String> pinCode = GeneratedColumn<String>(
    'pin_code',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _mobileNumberMeta = const VerificationMeta(
    'mobileNumber',
  );
  @override
  late final GeneratedColumn<String> mobileNumber = GeneratedColumn<String>(
    'mobile_number',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _emailMeta = const VerificationMeta('email');
  @override
  late final GeneratedColumn<String> email = GeneratedColumn<String>(
    'email',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _gstinMeta = const VerificationMeta('gstin');
  @override
  late final GeneratedColumn<String> gstin = GeneratedColumn<String>(
    'gstin',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _panMeta = const VerificationMeta('pan');
  @override
  late final GeneratedColumn<String> pan = GeneratedColumn<String>(
    'pan',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _bankNameMeta = const VerificationMeta(
    'bankName',
  );
  @override
  late final GeneratedColumn<String> bankName = GeneratedColumn<String>(
    'bank_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _accountHolderNameMeta = const VerificationMeta(
    'accountHolderName',
  );
  @override
  late final GeneratedColumn<String> accountHolderName =
      GeneratedColumn<String>(
        'account_holder_name',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _accountNumberMeta = const VerificationMeta(
    'accountNumber',
  );
  @override
  late final GeneratedColumn<String> accountNumber = GeneratedColumn<String>(
    'account_number',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _ifscCodeMeta = const VerificationMeta(
    'ifscCode',
  );
  @override
  late final GeneratedColumn<String> ifscCode = GeneratedColumn<String>(
    'ifsc_code',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _branchMeta = const VerificationMeta('branch');
  @override
  late final GeneratedColumn<String> branch = GeneratedColumn<String>(
    'branch',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _authorisedSignatoryNameMeta =
      const VerificationMeta('authorisedSignatoryName');
  @override
  late final GeneratedColumn<String> authorisedSignatoryName =
      GeneratedColumn<String>(
        'authorised_signatory_name',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _signatureImagePathMeta =
      const VerificationMeta('signatureImagePath');
  @override
  late final GeneratedColumn<String> signatureImagePath =
      GeneratedColumn<String>(
        'signature_image_path',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _invoiceTermsMeta = const VerificationMeta(
    'invoiceTerms',
  );
  @override
  late final GeneratedColumn<String> invoiceTerms = GeneratedColumn<String>(
    'invoice_terms',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _defaultFinancialYearMeta =
      const VerificationMeta('defaultFinancialYear');
  @override
  late final GeneratedColumn<String> defaultFinancialYear =
      GeneratedColumn<String>(
        'default_financial_year',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    versionNumber,
    effectiveFrom,
    createdAt,
    updatedAt,
    isActive,
    isDraft,
    legalBusinessName,
    displayName,
    logoPath,
    logoAssetId,
    addressLine1,
    addressLine2,
    city,
    state,
    stateCode,
    pinCode,
    mobileNumber,
    email,
    gstin,
    pan,
    bankName,
    accountHolderName,
    accountNumber,
    ifscCode,
    branch,
    authorisedSignatoryName,
    signatureImagePath,
    invoiceTerms,
    defaultFinancialYear,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'business_profile_versions';
  @override
  VerificationContext validateIntegrity(
    Insertable<BusinessProfileVersionRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('version_number')) {
      context.handle(
        _versionNumberMeta,
        versionNumber.isAcceptableOrUnknown(
          data['version_number']!,
          _versionNumberMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_versionNumberMeta);
    }
    if (data.containsKey('effective_from')) {
      context.handle(
        _effectiveFromMeta,
        effectiveFrom.isAcceptableOrUnknown(
          data['effective_from']!,
          _effectiveFromMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_effectiveFromMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('is_active')) {
      context.handle(
        _isActiveMeta,
        isActive.isAcceptableOrUnknown(data['is_active']!, _isActiveMeta),
      );
    }
    if (data.containsKey('is_draft')) {
      context.handle(
        _isDraftMeta,
        isDraft.isAcceptableOrUnknown(data['is_draft']!, _isDraftMeta),
      );
    }
    if (data.containsKey('legal_business_name')) {
      context.handle(
        _legalBusinessNameMeta,
        legalBusinessName.isAcceptableOrUnknown(
          data['legal_business_name']!,
          _legalBusinessNameMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_legalBusinessNameMeta);
    }
    if (data.containsKey('display_name')) {
      context.handle(
        _displayNameMeta,
        displayName.isAcceptableOrUnknown(
          data['display_name']!,
          _displayNameMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_displayNameMeta);
    }
    if (data.containsKey('logo_path')) {
      context.handle(
        _logoPathMeta,
        logoPath.isAcceptableOrUnknown(data['logo_path']!, _logoPathMeta),
      );
    }
    if (data.containsKey('logo_asset_id')) {
      context.handle(
        _logoAssetIdMeta,
        logoAssetId.isAcceptableOrUnknown(
          data['logo_asset_id']!,
          _logoAssetIdMeta,
        ),
      );
    }
    if (data.containsKey('address_line1')) {
      context.handle(
        _addressLine1Meta,
        addressLine1.isAcceptableOrUnknown(
          data['address_line1']!,
          _addressLine1Meta,
        ),
      );
    } else if (isInserting) {
      context.missing(_addressLine1Meta);
    }
    if (data.containsKey('address_line2')) {
      context.handle(
        _addressLine2Meta,
        addressLine2.isAcceptableOrUnknown(
          data['address_line2']!,
          _addressLine2Meta,
        ),
      );
    }
    if (data.containsKey('city')) {
      context.handle(
        _cityMeta,
        city.isAcceptableOrUnknown(data['city']!, _cityMeta),
      );
    } else if (isInserting) {
      context.missing(_cityMeta);
    }
    if (data.containsKey('state')) {
      context.handle(
        _stateMeta,
        state.isAcceptableOrUnknown(data['state']!, _stateMeta),
      );
    } else if (isInserting) {
      context.missing(_stateMeta);
    }
    if (data.containsKey('state_code')) {
      context.handle(
        _stateCodeMeta,
        stateCode.isAcceptableOrUnknown(data['state_code']!, _stateCodeMeta),
      );
    } else if (isInserting) {
      context.missing(_stateCodeMeta);
    }
    if (data.containsKey('pin_code')) {
      context.handle(
        _pinCodeMeta,
        pinCode.isAcceptableOrUnknown(data['pin_code']!, _pinCodeMeta),
      );
    } else if (isInserting) {
      context.missing(_pinCodeMeta);
    }
    if (data.containsKey('mobile_number')) {
      context.handle(
        _mobileNumberMeta,
        mobileNumber.isAcceptableOrUnknown(
          data['mobile_number']!,
          _mobileNumberMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_mobileNumberMeta);
    }
    if (data.containsKey('email')) {
      context.handle(
        _emailMeta,
        email.isAcceptableOrUnknown(data['email']!, _emailMeta),
      );
    }
    if (data.containsKey('gstin')) {
      context.handle(
        _gstinMeta,
        gstin.isAcceptableOrUnknown(data['gstin']!, _gstinMeta),
      );
    } else if (isInserting) {
      context.missing(_gstinMeta);
    }
    if (data.containsKey('pan')) {
      context.handle(
        _panMeta,
        pan.isAcceptableOrUnknown(data['pan']!, _panMeta),
      );
    } else if (isInserting) {
      context.missing(_panMeta);
    }
    if (data.containsKey('bank_name')) {
      context.handle(
        _bankNameMeta,
        bankName.isAcceptableOrUnknown(data['bank_name']!, _bankNameMeta),
      );
    } else if (isInserting) {
      context.missing(_bankNameMeta);
    }
    if (data.containsKey('account_holder_name')) {
      context.handle(
        _accountHolderNameMeta,
        accountHolderName.isAcceptableOrUnknown(
          data['account_holder_name']!,
          _accountHolderNameMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_accountHolderNameMeta);
    }
    if (data.containsKey('account_number')) {
      context.handle(
        _accountNumberMeta,
        accountNumber.isAcceptableOrUnknown(
          data['account_number']!,
          _accountNumberMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_accountNumberMeta);
    }
    if (data.containsKey('ifsc_code')) {
      context.handle(
        _ifscCodeMeta,
        ifscCode.isAcceptableOrUnknown(data['ifsc_code']!, _ifscCodeMeta),
      );
    } else if (isInserting) {
      context.missing(_ifscCodeMeta);
    }
    if (data.containsKey('branch')) {
      context.handle(
        _branchMeta,
        branch.isAcceptableOrUnknown(data['branch']!, _branchMeta),
      );
    } else if (isInserting) {
      context.missing(_branchMeta);
    }
    if (data.containsKey('authorised_signatory_name')) {
      context.handle(
        _authorisedSignatoryNameMeta,
        authorisedSignatoryName.isAcceptableOrUnknown(
          data['authorised_signatory_name']!,
          _authorisedSignatoryNameMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_authorisedSignatoryNameMeta);
    }
    if (data.containsKey('signature_image_path')) {
      context.handle(
        _signatureImagePathMeta,
        signatureImagePath.isAcceptableOrUnknown(
          data['signature_image_path']!,
          _signatureImagePathMeta,
        ),
      );
    }
    if (data.containsKey('invoice_terms')) {
      context.handle(
        _invoiceTermsMeta,
        invoiceTerms.isAcceptableOrUnknown(
          data['invoice_terms']!,
          _invoiceTermsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_invoiceTermsMeta);
    }
    if (data.containsKey('default_financial_year')) {
      context.handle(
        _defaultFinancialYearMeta,
        defaultFinancialYear.isAcceptableOrUnknown(
          data['default_financial_year']!,
          _defaultFinancialYearMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_defaultFinancialYearMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {versionNumber},
  ];
  @override
  BusinessProfileVersionRow map(
    Map<String, dynamic> data, {
    String? tablePrefix,
  }) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return BusinessProfileVersionRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      versionNumber: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}version_number'],
      )!,
      effectiveFrom: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}effective_from'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      isActive: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_active'],
      )!,
      isDraft: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_draft'],
      )!,
      legalBusinessName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}legal_business_name'],
      )!,
      displayName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}display_name'],
      )!,
      logoPath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}logo_path'],
      ),
      logoAssetId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}logo_asset_id'],
      ),
      addressLine1: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}address_line1'],
      )!,
      addressLine2: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}address_line2'],
      ),
      city: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}city'],
      )!,
      state: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}state'],
      )!,
      stateCode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}state_code'],
      )!,
      pinCode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}pin_code'],
      )!,
      mobileNumber: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}mobile_number'],
      )!,
      email: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}email'],
      ),
      gstin: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}gstin'],
      )!,
      pan: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}pan'],
      )!,
      bankName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}bank_name'],
      )!,
      accountHolderName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}account_holder_name'],
      )!,
      accountNumber: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}account_number'],
      )!,
      ifscCode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}ifsc_code'],
      )!,
      branch: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}branch'],
      )!,
      authorisedSignatoryName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}authorised_signatory_name'],
      )!,
      signatureImagePath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}signature_image_path'],
      ),
      invoiceTerms: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}invoice_terms'],
      )!,
      defaultFinancialYear: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}default_financial_year'],
      )!,
    );
  }

  @override
  $BusinessProfileVersionsTable createAlias(String alias) {
    return $BusinessProfileVersionsTable(attachedDatabase, alias);
  }
}

class BusinessProfileVersionRow extends DataClass
    implements Insertable<BusinessProfileVersionRow> {
  final int id;
  final int versionNumber;
  final DateTime effectiveFrom;
  final DateTime createdAt;
  final DateTime updatedAt;
  final bool isActive;
  final bool isDraft;
  final String legalBusinessName;
  final String displayName;
  final String? logoPath;
  final String? logoAssetId;
  final String addressLine1;
  final String? addressLine2;
  final String city;
  final String state;
  final String stateCode;
  final String pinCode;
  final String mobileNumber;
  final String? email;
  final String gstin;
  final String pan;
  final String bankName;
  final String accountHolderName;
  final String accountNumber;
  final String ifscCode;
  final String branch;
  final String authorisedSignatoryName;
  final String? signatureImagePath;
  final String invoiceTerms;
  final String defaultFinancialYear;
  const BusinessProfileVersionRow({
    required this.id,
    required this.versionNumber,
    required this.effectiveFrom,
    required this.createdAt,
    required this.updatedAt,
    required this.isActive,
    required this.isDraft,
    required this.legalBusinessName,
    required this.displayName,
    this.logoPath,
    this.logoAssetId,
    required this.addressLine1,
    this.addressLine2,
    required this.city,
    required this.state,
    required this.stateCode,
    required this.pinCode,
    required this.mobileNumber,
    this.email,
    required this.gstin,
    required this.pan,
    required this.bankName,
    required this.accountHolderName,
    required this.accountNumber,
    required this.ifscCode,
    required this.branch,
    required this.authorisedSignatoryName,
    this.signatureImagePath,
    required this.invoiceTerms,
    required this.defaultFinancialYear,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['version_number'] = Variable<int>(versionNumber);
    map['effective_from'] = Variable<DateTime>(effectiveFrom);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    map['is_active'] = Variable<bool>(isActive);
    map['is_draft'] = Variable<bool>(isDraft);
    map['legal_business_name'] = Variable<String>(legalBusinessName);
    map['display_name'] = Variable<String>(displayName);
    if (!nullToAbsent || logoPath != null) {
      map['logo_path'] = Variable<String>(logoPath);
    }
    if (!nullToAbsent || logoAssetId != null) {
      map['logo_asset_id'] = Variable<String>(logoAssetId);
    }
    map['address_line1'] = Variable<String>(addressLine1);
    if (!nullToAbsent || addressLine2 != null) {
      map['address_line2'] = Variable<String>(addressLine2);
    }
    map['city'] = Variable<String>(city);
    map['state'] = Variable<String>(state);
    map['state_code'] = Variable<String>(stateCode);
    map['pin_code'] = Variable<String>(pinCode);
    map['mobile_number'] = Variable<String>(mobileNumber);
    if (!nullToAbsent || email != null) {
      map['email'] = Variable<String>(email);
    }
    map['gstin'] = Variable<String>(gstin);
    map['pan'] = Variable<String>(pan);
    map['bank_name'] = Variable<String>(bankName);
    map['account_holder_name'] = Variable<String>(accountHolderName);
    map['account_number'] = Variable<String>(accountNumber);
    map['ifsc_code'] = Variable<String>(ifscCode);
    map['branch'] = Variable<String>(branch);
    map['authorised_signatory_name'] = Variable<String>(
      authorisedSignatoryName,
    );
    if (!nullToAbsent || signatureImagePath != null) {
      map['signature_image_path'] = Variable<String>(signatureImagePath);
    }
    map['invoice_terms'] = Variable<String>(invoiceTerms);
    map['default_financial_year'] = Variable<String>(defaultFinancialYear);
    return map;
  }

  BusinessProfileVersionsCompanion toCompanion(bool nullToAbsent) {
    return BusinessProfileVersionsCompanion(
      id: Value(id),
      versionNumber: Value(versionNumber),
      effectiveFrom: Value(effectiveFrom),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      isActive: Value(isActive),
      isDraft: Value(isDraft),
      legalBusinessName: Value(legalBusinessName),
      displayName: Value(displayName),
      logoPath: logoPath == null && nullToAbsent
          ? const Value.absent()
          : Value(logoPath),
      logoAssetId: logoAssetId == null && nullToAbsent
          ? const Value.absent()
          : Value(logoAssetId),
      addressLine1: Value(addressLine1),
      addressLine2: addressLine2 == null && nullToAbsent
          ? const Value.absent()
          : Value(addressLine2),
      city: Value(city),
      state: Value(state),
      stateCode: Value(stateCode),
      pinCode: Value(pinCode),
      mobileNumber: Value(mobileNumber),
      email: email == null && nullToAbsent
          ? const Value.absent()
          : Value(email),
      gstin: Value(gstin),
      pan: Value(pan),
      bankName: Value(bankName),
      accountHolderName: Value(accountHolderName),
      accountNumber: Value(accountNumber),
      ifscCode: Value(ifscCode),
      branch: Value(branch),
      authorisedSignatoryName: Value(authorisedSignatoryName),
      signatureImagePath: signatureImagePath == null && nullToAbsent
          ? const Value.absent()
          : Value(signatureImagePath),
      invoiceTerms: Value(invoiceTerms),
      defaultFinancialYear: Value(defaultFinancialYear),
    );
  }

  factory BusinessProfileVersionRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return BusinessProfileVersionRow(
      id: serializer.fromJson<int>(json['id']),
      versionNumber: serializer.fromJson<int>(json['versionNumber']),
      effectiveFrom: serializer.fromJson<DateTime>(json['effectiveFrom']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      isActive: serializer.fromJson<bool>(json['isActive']),
      isDraft: serializer.fromJson<bool>(json['isDraft']),
      legalBusinessName: serializer.fromJson<String>(json['legalBusinessName']),
      displayName: serializer.fromJson<String>(json['displayName']),
      logoPath: serializer.fromJson<String?>(json['logoPath']),
      logoAssetId: serializer.fromJson<String?>(json['logoAssetId']),
      addressLine1: serializer.fromJson<String>(json['addressLine1']),
      addressLine2: serializer.fromJson<String?>(json['addressLine2']),
      city: serializer.fromJson<String>(json['city']),
      state: serializer.fromJson<String>(json['state']),
      stateCode: serializer.fromJson<String>(json['stateCode']),
      pinCode: serializer.fromJson<String>(json['pinCode']),
      mobileNumber: serializer.fromJson<String>(json['mobileNumber']),
      email: serializer.fromJson<String?>(json['email']),
      gstin: serializer.fromJson<String>(json['gstin']),
      pan: serializer.fromJson<String>(json['pan']),
      bankName: serializer.fromJson<String>(json['bankName']),
      accountHolderName: serializer.fromJson<String>(json['accountHolderName']),
      accountNumber: serializer.fromJson<String>(json['accountNumber']),
      ifscCode: serializer.fromJson<String>(json['ifscCode']),
      branch: serializer.fromJson<String>(json['branch']),
      authorisedSignatoryName: serializer.fromJson<String>(
        json['authorisedSignatoryName'],
      ),
      signatureImagePath: serializer.fromJson<String?>(
        json['signatureImagePath'],
      ),
      invoiceTerms: serializer.fromJson<String>(json['invoiceTerms']),
      defaultFinancialYear: serializer.fromJson<String>(
        json['defaultFinancialYear'],
      ),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'versionNumber': serializer.toJson<int>(versionNumber),
      'effectiveFrom': serializer.toJson<DateTime>(effectiveFrom),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'isActive': serializer.toJson<bool>(isActive),
      'isDraft': serializer.toJson<bool>(isDraft),
      'legalBusinessName': serializer.toJson<String>(legalBusinessName),
      'displayName': serializer.toJson<String>(displayName),
      'logoPath': serializer.toJson<String?>(logoPath),
      'logoAssetId': serializer.toJson<String?>(logoAssetId),
      'addressLine1': serializer.toJson<String>(addressLine1),
      'addressLine2': serializer.toJson<String?>(addressLine2),
      'city': serializer.toJson<String>(city),
      'state': serializer.toJson<String>(state),
      'stateCode': serializer.toJson<String>(stateCode),
      'pinCode': serializer.toJson<String>(pinCode),
      'mobileNumber': serializer.toJson<String>(mobileNumber),
      'email': serializer.toJson<String?>(email),
      'gstin': serializer.toJson<String>(gstin),
      'pan': serializer.toJson<String>(pan),
      'bankName': serializer.toJson<String>(bankName),
      'accountHolderName': serializer.toJson<String>(accountHolderName),
      'accountNumber': serializer.toJson<String>(accountNumber),
      'ifscCode': serializer.toJson<String>(ifscCode),
      'branch': serializer.toJson<String>(branch),
      'authorisedSignatoryName': serializer.toJson<String>(
        authorisedSignatoryName,
      ),
      'signatureImagePath': serializer.toJson<String?>(signatureImagePath),
      'invoiceTerms': serializer.toJson<String>(invoiceTerms),
      'defaultFinancialYear': serializer.toJson<String>(defaultFinancialYear),
    };
  }

  BusinessProfileVersionRow copyWith({
    int? id,
    int? versionNumber,
    DateTime? effectiveFrom,
    DateTime? createdAt,
    DateTime? updatedAt,
    bool? isActive,
    bool? isDraft,
    String? legalBusinessName,
    String? displayName,
    Value<String?> logoPath = const Value.absent(),
    Value<String?> logoAssetId = const Value.absent(),
    String? addressLine1,
    Value<String?> addressLine2 = const Value.absent(),
    String? city,
    String? state,
    String? stateCode,
    String? pinCode,
    String? mobileNumber,
    Value<String?> email = const Value.absent(),
    String? gstin,
    String? pan,
    String? bankName,
    String? accountHolderName,
    String? accountNumber,
    String? ifscCode,
    String? branch,
    String? authorisedSignatoryName,
    Value<String?> signatureImagePath = const Value.absent(),
    String? invoiceTerms,
    String? defaultFinancialYear,
  }) => BusinessProfileVersionRow(
    id: id ?? this.id,
    versionNumber: versionNumber ?? this.versionNumber,
    effectiveFrom: effectiveFrom ?? this.effectiveFrom,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    isActive: isActive ?? this.isActive,
    isDraft: isDraft ?? this.isDraft,
    legalBusinessName: legalBusinessName ?? this.legalBusinessName,
    displayName: displayName ?? this.displayName,
    logoPath: logoPath.present ? logoPath.value : this.logoPath,
    logoAssetId: logoAssetId.present ? logoAssetId.value : this.logoAssetId,
    addressLine1: addressLine1 ?? this.addressLine1,
    addressLine2: addressLine2.present ? addressLine2.value : this.addressLine2,
    city: city ?? this.city,
    state: state ?? this.state,
    stateCode: stateCode ?? this.stateCode,
    pinCode: pinCode ?? this.pinCode,
    mobileNumber: mobileNumber ?? this.mobileNumber,
    email: email.present ? email.value : this.email,
    gstin: gstin ?? this.gstin,
    pan: pan ?? this.pan,
    bankName: bankName ?? this.bankName,
    accountHolderName: accountHolderName ?? this.accountHolderName,
    accountNumber: accountNumber ?? this.accountNumber,
    ifscCode: ifscCode ?? this.ifscCode,
    branch: branch ?? this.branch,
    authorisedSignatoryName:
        authorisedSignatoryName ?? this.authorisedSignatoryName,
    signatureImagePath: signatureImagePath.present
        ? signatureImagePath.value
        : this.signatureImagePath,
    invoiceTerms: invoiceTerms ?? this.invoiceTerms,
    defaultFinancialYear: defaultFinancialYear ?? this.defaultFinancialYear,
  );
  BusinessProfileVersionRow copyWithCompanion(
    BusinessProfileVersionsCompanion data,
  ) {
    return BusinessProfileVersionRow(
      id: data.id.present ? data.id.value : this.id,
      versionNumber: data.versionNumber.present
          ? data.versionNumber.value
          : this.versionNumber,
      effectiveFrom: data.effectiveFrom.present
          ? data.effectiveFrom.value
          : this.effectiveFrom,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      isActive: data.isActive.present ? data.isActive.value : this.isActive,
      isDraft: data.isDraft.present ? data.isDraft.value : this.isDraft,
      legalBusinessName: data.legalBusinessName.present
          ? data.legalBusinessName.value
          : this.legalBusinessName,
      displayName: data.displayName.present
          ? data.displayName.value
          : this.displayName,
      logoPath: data.logoPath.present ? data.logoPath.value : this.logoPath,
      logoAssetId: data.logoAssetId.present
          ? data.logoAssetId.value
          : this.logoAssetId,
      addressLine1: data.addressLine1.present
          ? data.addressLine1.value
          : this.addressLine1,
      addressLine2: data.addressLine2.present
          ? data.addressLine2.value
          : this.addressLine2,
      city: data.city.present ? data.city.value : this.city,
      state: data.state.present ? data.state.value : this.state,
      stateCode: data.stateCode.present ? data.stateCode.value : this.stateCode,
      pinCode: data.pinCode.present ? data.pinCode.value : this.pinCode,
      mobileNumber: data.mobileNumber.present
          ? data.mobileNumber.value
          : this.mobileNumber,
      email: data.email.present ? data.email.value : this.email,
      gstin: data.gstin.present ? data.gstin.value : this.gstin,
      pan: data.pan.present ? data.pan.value : this.pan,
      bankName: data.bankName.present ? data.bankName.value : this.bankName,
      accountHolderName: data.accountHolderName.present
          ? data.accountHolderName.value
          : this.accountHolderName,
      accountNumber: data.accountNumber.present
          ? data.accountNumber.value
          : this.accountNumber,
      ifscCode: data.ifscCode.present ? data.ifscCode.value : this.ifscCode,
      branch: data.branch.present ? data.branch.value : this.branch,
      authorisedSignatoryName: data.authorisedSignatoryName.present
          ? data.authorisedSignatoryName.value
          : this.authorisedSignatoryName,
      signatureImagePath: data.signatureImagePath.present
          ? data.signatureImagePath.value
          : this.signatureImagePath,
      invoiceTerms: data.invoiceTerms.present
          ? data.invoiceTerms.value
          : this.invoiceTerms,
      defaultFinancialYear: data.defaultFinancialYear.present
          ? data.defaultFinancialYear.value
          : this.defaultFinancialYear,
    );
  }

  @override
  String toString() {
    return (StringBuffer('BusinessProfileVersionRow(')
          ..write('id: $id, ')
          ..write('versionNumber: $versionNumber, ')
          ..write('effectiveFrom: $effectiveFrom, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('isActive: $isActive, ')
          ..write('isDraft: $isDraft, ')
          ..write('legalBusinessName: $legalBusinessName, ')
          ..write('displayName: $displayName, ')
          ..write('logoPath: $logoPath, ')
          ..write('logoAssetId: $logoAssetId, ')
          ..write('addressLine1: $addressLine1, ')
          ..write('addressLine2: $addressLine2, ')
          ..write('city: $city, ')
          ..write('state: $state, ')
          ..write('stateCode: $stateCode, ')
          ..write('pinCode: $pinCode, ')
          ..write('mobileNumber: $mobileNumber, ')
          ..write('email: $email, ')
          ..write('gstin: $gstin, ')
          ..write('pan: $pan, ')
          ..write('bankName: $bankName, ')
          ..write('accountHolderName: $accountHolderName, ')
          ..write('accountNumber: $accountNumber, ')
          ..write('ifscCode: $ifscCode, ')
          ..write('branch: $branch, ')
          ..write('authorisedSignatoryName: $authorisedSignatoryName, ')
          ..write('signatureImagePath: $signatureImagePath, ')
          ..write('invoiceTerms: $invoiceTerms, ')
          ..write('defaultFinancialYear: $defaultFinancialYear')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hashAll([
    id,
    versionNumber,
    effectiveFrom,
    createdAt,
    updatedAt,
    isActive,
    isDraft,
    legalBusinessName,
    displayName,
    logoPath,
    logoAssetId,
    addressLine1,
    addressLine2,
    city,
    state,
    stateCode,
    pinCode,
    mobileNumber,
    email,
    gstin,
    pan,
    bankName,
    accountHolderName,
    accountNumber,
    ifscCode,
    branch,
    authorisedSignatoryName,
    signatureImagePath,
    invoiceTerms,
    defaultFinancialYear,
  ]);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is BusinessProfileVersionRow &&
          other.id == this.id &&
          other.versionNumber == this.versionNumber &&
          other.effectiveFrom == this.effectiveFrom &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.isActive == this.isActive &&
          other.isDraft == this.isDraft &&
          other.legalBusinessName == this.legalBusinessName &&
          other.displayName == this.displayName &&
          other.logoPath == this.logoPath &&
          other.logoAssetId == this.logoAssetId &&
          other.addressLine1 == this.addressLine1 &&
          other.addressLine2 == this.addressLine2 &&
          other.city == this.city &&
          other.state == this.state &&
          other.stateCode == this.stateCode &&
          other.pinCode == this.pinCode &&
          other.mobileNumber == this.mobileNumber &&
          other.email == this.email &&
          other.gstin == this.gstin &&
          other.pan == this.pan &&
          other.bankName == this.bankName &&
          other.accountHolderName == this.accountHolderName &&
          other.accountNumber == this.accountNumber &&
          other.ifscCode == this.ifscCode &&
          other.branch == this.branch &&
          other.authorisedSignatoryName == this.authorisedSignatoryName &&
          other.signatureImagePath == this.signatureImagePath &&
          other.invoiceTerms == this.invoiceTerms &&
          other.defaultFinancialYear == this.defaultFinancialYear);
}

class BusinessProfileVersionsCompanion
    extends UpdateCompanion<BusinessProfileVersionRow> {
  final Value<int> id;
  final Value<int> versionNumber;
  final Value<DateTime> effectiveFrom;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<bool> isActive;
  final Value<bool> isDraft;
  final Value<String> legalBusinessName;
  final Value<String> displayName;
  final Value<String?> logoPath;
  final Value<String?> logoAssetId;
  final Value<String> addressLine1;
  final Value<String?> addressLine2;
  final Value<String> city;
  final Value<String> state;
  final Value<String> stateCode;
  final Value<String> pinCode;
  final Value<String> mobileNumber;
  final Value<String?> email;
  final Value<String> gstin;
  final Value<String> pan;
  final Value<String> bankName;
  final Value<String> accountHolderName;
  final Value<String> accountNumber;
  final Value<String> ifscCode;
  final Value<String> branch;
  final Value<String> authorisedSignatoryName;
  final Value<String?> signatureImagePath;
  final Value<String> invoiceTerms;
  final Value<String> defaultFinancialYear;
  const BusinessProfileVersionsCompanion({
    this.id = const Value.absent(),
    this.versionNumber = const Value.absent(),
    this.effectiveFrom = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.isActive = const Value.absent(),
    this.isDraft = const Value.absent(),
    this.legalBusinessName = const Value.absent(),
    this.displayName = const Value.absent(),
    this.logoPath = const Value.absent(),
    this.logoAssetId = const Value.absent(),
    this.addressLine1 = const Value.absent(),
    this.addressLine2 = const Value.absent(),
    this.city = const Value.absent(),
    this.state = const Value.absent(),
    this.stateCode = const Value.absent(),
    this.pinCode = const Value.absent(),
    this.mobileNumber = const Value.absent(),
    this.email = const Value.absent(),
    this.gstin = const Value.absent(),
    this.pan = const Value.absent(),
    this.bankName = const Value.absent(),
    this.accountHolderName = const Value.absent(),
    this.accountNumber = const Value.absent(),
    this.ifscCode = const Value.absent(),
    this.branch = const Value.absent(),
    this.authorisedSignatoryName = const Value.absent(),
    this.signatureImagePath = const Value.absent(),
    this.invoiceTerms = const Value.absent(),
    this.defaultFinancialYear = const Value.absent(),
  });
  BusinessProfileVersionsCompanion.insert({
    this.id = const Value.absent(),
    required int versionNumber,
    required DateTime effectiveFrom,
    required DateTime createdAt,
    required DateTime updatedAt,
    this.isActive = const Value.absent(),
    this.isDraft = const Value.absent(),
    required String legalBusinessName,
    required String displayName,
    this.logoPath = const Value.absent(),
    this.logoAssetId = const Value.absent(),
    required String addressLine1,
    this.addressLine2 = const Value.absent(),
    required String city,
    required String state,
    required String stateCode,
    required String pinCode,
    required String mobileNumber,
    this.email = const Value.absent(),
    required String gstin,
    required String pan,
    required String bankName,
    required String accountHolderName,
    required String accountNumber,
    required String ifscCode,
    required String branch,
    required String authorisedSignatoryName,
    this.signatureImagePath = const Value.absent(),
    required String invoiceTerms,
    required String defaultFinancialYear,
  }) : versionNumber = Value(versionNumber),
       effectiveFrom = Value(effectiveFrom),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt),
       legalBusinessName = Value(legalBusinessName),
       displayName = Value(displayName),
       addressLine1 = Value(addressLine1),
       city = Value(city),
       state = Value(state),
       stateCode = Value(stateCode),
       pinCode = Value(pinCode),
       mobileNumber = Value(mobileNumber),
       gstin = Value(gstin),
       pan = Value(pan),
       bankName = Value(bankName),
       accountHolderName = Value(accountHolderName),
       accountNumber = Value(accountNumber),
       ifscCode = Value(ifscCode),
       branch = Value(branch),
       authorisedSignatoryName = Value(authorisedSignatoryName),
       invoiceTerms = Value(invoiceTerms),
       defaultFinancialYear = Value(defaultFinancialYear);
  static Insertable<BusinessProfileVersionRow> custom({
    Expression<int>? id,
    Expression<int>? versionNumber,
    Expression<DateTime>? effectiveFrom,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<bool>? isActive,
    Expression<bool>? isDraft,
    Expression<String>? legalBusinessName,
    Expression<String>? displayName,
    Expression<String>? logoPath,
    Expression<String>? logoAssetId,
    Expression<String>? addressLine1,
    Expression<String>? addressLine2,
    Expression<String>? city,
    Expression<String>? state,
    Expression<String>? stateCode,
    Expression<String>? pinCode,
    Expression<String>? mobileNumber,
    Expression<String>? email,
    Expression<String>? gstin,
    Expression<String>? pan,
    Expression<String>? bankName,
    Expression<String>? accountHolderName,
    Expression<String>? accountNumber,
    Expression<String>? ifscCode,
    Expression<String>? branch,
    Expression<String>? authorisedSignatoryName,
    Expression<String>? signatureImagePath,
    Expression<String>? invoiceTerms,
    Expression<String>? defaultFinancialYear,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (versionNumber != null) 'version_number': versionNumber,
      if (effectiveFrom != null) 'effective_from': effectiveFrom,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (isActive != null) 'is_active': isActive,
      if (isDraft != null) 'is_draft': isDraft,
      if (legalBusinessName != null) 'legal_business_name': legalBusinessName,
      if (displayName != null) 'display_name': displayName,
      if (logoPath != null) 'logo_path': logoPath,
      if (logoAssetId != null) 'logo_asset_id': logoAssetId,
      if (addressLine1 != null) 'address_line1': addressLine1,
      if (addressLine2 != null) 'address_line2': addressLine2,
      if (city != null) 'city': city,
      if (state != null) 'state': state,
      if (stateCode != null) 'state_code': stateCode,
      if (pinCode != null) 'pin_code': pinCode,
      if (mobileNumber != null) 'mobile_number': mobileNumber,
      if (email != null) 'email': email,
      if (gstin != null) 'gstin': gstin,
      if (pan != null) 'pan': pan,
      if (bankName != null) 'bank_name': bankName,
      if (accountHolderName != null) 'account_holder_name': accountHolderName,
      if (accountNumber != null) 'account_number': accountNumber,
      if (ifscCode != null) 'ifsc_code': ifscCode,
      if (branch != null) 'branch': branch,
      if (authorisedSignatoryName != null)
        'authorised_signatory_name': authorisedSignatoryName,
      if (signatureImagePath != null)
        'signature_image_path': signatureImagePath,
      if (invoiceTerms != null) 'invoice_terms': invoiceTerms,
      if (defaultFinancialYear != null)
        'default_financial_year': defaultFinancialYear,
    });
  }

  BusinessProfileVersionsCompanion copyWith({
    Value<int>? id,
    Value<int>? versionNumber,
    Value<DateTime>? effectiveFrom,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<bool>? isActive,
    Value<bool>? isDraft,
    Value<String>? legalBusinessName,
    Value<String>? displayName,
    Value<String?>? logoPath,
    Value<String?>? logoAssetId,
    Value<String>? addressLine1,
    Value<String?>? addressLine2,
    Value<String>? city,
    Value<String>? state,
    Value<String>? stateCode,
    Value<String>? pinCode,
    Value<String>? mobileNumber,
    Value<String?>? email,
    Value<String>? gstin,
    Value<String>? pan,
    Value<String>? bankName,
    Value<String>? accountHolderName,
    Value<String>? accountNumber,
    Value<String>? ifscCode,
    Value<String>? branch,
    Value<String>? authorisedSignatoryName,
    Value<String?>? signatureImagePath,
    Value<String>? invoiceTerms,
    Value<String>? defaultFinancialYear,
  }) {
    return BusinessProfileVersionsCompanion(
      id: id ?? this.id,
      versionNumber: versionNumber ?? this.versionNumber,
      effectiveFrom: effectiveFrom ?? this.effectiveFrom,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      isActive: isActive ?? this.isActive,
      isDraft: isDraft ?? this.isDraft,
      legalBusinessName: legalBusinessName ?? this.legalBusinessName,
      displayName: displayName ?? this.displayName,
      logoPath: logoPath ?? this.logoPath,
      logoAssetId: logoAssetId ?? this.logoAssetId,
      addressLine1: addressLine1 ?? this.addressLine1,
      addressLine2: addressLine2 ?? this.addressLine2,
      city: city ?? this.city,
      state: state ?? this.state,
      stateCode: stateCode ?? this.stateCode,
      pinCode: pinCode ?? this.pinCode,
      mobileNumber: mobileNumber ?? this.mobileNumber,
      email: email ?? this.email,
      gstin: gstin ?? this.gstin,
      pan: pan ?? this.pan,
      bankName: bankName ?? this.bankName,
      accountHolderName: accountHolderName ?? this.accountHolderName,
      accountNumber: accountNumber ?? this.accountNumber,
      ifscCode: ifscCode ?? this.ifscCode,
      branch: branch ?? this.branch,
      authorisedSignatoryName:
          authorisedSignatoryName ?? this.authorisedSignatoryName,
      signatureImagePath: signatureImagePath ?? this.signatureImagePath,
      invoiceTerms: invoiceTerms ?? this.invoiceTerms,
      defaultFinancialYear: defaultFinancialYear ?? this.defaultFinancialYear,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (versionNumber.present) {
      map['version_number'] = Variable<int>(versionNumber.value);
    }
    if (effectiveFrom.present) {
      map['effective_from'] = Variable<DateTime>(effectiveFrom.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (isActive.present) {
      map['is_active'] = Variable<bool>(isActive.value);
    }
    if (isDraft.present) {
      map['is_draft'] = Variable<bool>(isDraft.value);
    }
    if (legalBusinessName.present) {
      map['legal_business_name'] = Variable<String>(legalBusinessName.value);
    }
    if (displayName.present) {
      map['display_name'] = Variable<String>(displayName.value);
    }
    if (logoPath.present) {
      map['logo_path'] = Variable<String>(logoPath.value);
    }
    if (logoAssetId.present) {
      map['logo_asset_id'] = Variable<String>(logoAssetId.value);
    }
    if (addressLine1.present) {
      map['address_line1'] = Variable<String>(addressLine1.value);
    }
    if (addressLine2.present) {
      map['address_line2'] = Variable<String>(addressLine2.value);
    }
    if (city.present) {
      map['city'] = Variable<String>(city.value);
    }
    if (state.present) {
      map['state'] = Variable<String>(state.value);
    }
    if (stateCode.present) {
      map['state_code'] = Variable<String>(stateCode.value);
    }
    if (pinCode.present) {
      map['pin_code'] = Variable<String>(pinCode.value);
    }
    if (mobileNumber.present) {
      map['mobile_number'] = Variable<String>(mobileNumber.value);
    }
    if (email.present) {
      map['email'] = Variable<String>(email.value);
    }
    if (gstin.present) {
      map['gstin'] = Variable<String>(gstin.value);
    }
    if (pan.present) {
      map['pan'] = Variable<String>(pan.value);
    }
    if (bankName.present) {
      map['bank_name'] = Variable<String>(bankName.value);
    }
    if (accountHolderName.present) {
      map['account_holder_name'] = Variable<String>(accountHolderName.value);
    }
    if (accountNumber.present) {
      map['account_number'] = Variable<String>(accountNumber.value);
    }
    if (ifscCode.present) {
      map['ifsc_code'] = Variable<String>(ifscCode.value);
    }
    if (branch.present) {
      map['branch'] = Variable<String>(branch.value);
    }
    if (authorisedSignatoryName.present) {
      map['authorised_signatory_name'] = Variable<String>(
        authorisedSignatoryName.value,
      );
    }
    if (signatureImagePath.present) {
      map['signature_image_path'] = Variable<String>(signatureImagePath.value);
    }
    if (invoiceTerms.present) {
      map['invoice_terms'] = Variable<String>(invoiceTerms.value);
    }
    if (defaultFinancialYear.present) {
      map['default_financial_year'] = Variable<String>(
        defaultFinancialYear.value,
      );
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('BusinessProfileVersionsCompanion(')
          ..write('id: $id, ')
          ..write('versionNumber: $versionNumber, ')
          ..write('effectiveFrom: $effectiveFrom, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('isActive: $isActive, ')
          ..write('isDraft: $isDraft, ')
          ..write('legalBusinessName: $legalBusinessName, ')
          ..write('displayName: $displayName, ')
          ..write('logoPath: $logoPath, ')
          ..write('logoAssetId: $logoAssetId, ')
          ..write('addressLine1: $addressLine1, ')
          ..write('addressLine2: $addressLine2, ')
          ..write('city: $city, ')
          ..write('state: $state, ')
          ..write('stateCode: $stateCode, ')
          ..write('pinCode: $pinCode, ')
          ..write('mobileNumber: $mobileNumber, ')
          ..write('email: $email, ')
          ..write('gstin: $gstin, ')
          ..write('pan: $pan, ')
          ..write('bankName: $bankName, ')
          ..write('accountHolderName: $accountHolderName, ')
          ..write('accountNumber: $accountNumber, ')
          ..write('ifscCode: $ifscCode, ')
          ..write('branch: $branch, ')
          ..write('authorisedSignatoryName: $authorisedSignatoryName, ')
          ..write('signatureImagePath: $signatureImagePath, ')
          ..write('invoiceTerms: $invoiceTerms, ')
          ..write('defaultFinancialYear: $defaultFinancialYear')
          ..write(')'))
        .toString();
  }
}

class $AppSettingsTable extends AppSettings
    with TableInfo<$AppSettingsTable, AppSetting> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AppSettingsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _settingKeyMeta = const VerificationMeta(
    'settingKey',
  );
  @override
  late final GeneratedColumn<String> settingKey = GeneratedColumn<String>(
    'setting_key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _settingValueMeta = const VerificationMeta(
    'settingValue',
  );
  @override
  late final GeneratedColumn<String> settingValue = GeneratedColumn<String>(
    'setting_value',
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
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [settingKey, settingValue, updatedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'app_settings';
  @override
  VerificationContext validateIntegrity(
    Insertable<AppSetting> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('setting_key')) {
      context.handle(
        _settingKeyMeta,
        settingKey.isAcceptableOrUnknown(data['setting_key']!, _settingKeyMeta),
      );
    } else if (isInserting) {
      context.missing(_settingKeyMeta);
    }
    if (data.containsKey('setting_value')) {
      context.handle(
        _settingValueMeta,
        settingValue.isAcceptableOrUnknown(
          data['setting_value']!,
          _settingValueMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_settingValueMeta);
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
  Set<GeneratedColumn> get $primaryKey => {settingKey};
  @override
  AppSetting map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AppSetting(
      settingKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}setting_key'],
      )!,
      settingValue: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}setting_value'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $AppSettingsTable createAlias(String alias) {
    return $AppSettingsTable(attachedDatabase, alias);
  }
}

class AppSetting extends DataClass implements Insertable<AppSetting> {
  final String settingKey;
  final String settingValue;
  final DateTime updatedAt;
  const AppSetting({
    required this.settingKey,
    required this.settingValue,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['setting_key'] = Variable<String>(settingKey);
    map['setting_value'] = Variable<String>(settingValue);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  AppSettingsCompanion toCompanion(bool nullToAbsent) {
    return AppSettingsCompanion(
      settingKey: Value(settingKey),
      settingValue: Value(settingValue),
      updatedAt: Value(updatedAt),
    );
  }

  factory AppSetting.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AppSetting(
      settingKey: serializer.fromJson<String>(json['settingKey']),
      settingValue: serializer.fromJson<String>(json['settingValue']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'settingKey': serializer.toJson<String>(settingKey),
      'settingValue': serializer.toJson<String>(settingValue),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  AppSetting copyWith({
    String? settingKey,
    String? settingValue,
    DateTime? updatedAt,
  }) => AppSetting(
    settingKey: settingKey ?? this.settingKey,
    settingValue: settingValue ?? this.settingValue,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  AppSetting copyWithCompanion(AppSettingsCompanion data) {
    return AppSetting(
      settingKey: data.settingKey.present
          ? data.settingKey.value
          : this.settingKey,
      settingValue: data.settingValue.present
          ? data.settingValue.value
          : this.settingValue,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AppSetting(')
          ..write('settingKey: $settingKey, ')
          ..write('settingValue: $settingValue, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(settingKey, settingValue, updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AppSetting &&
          other.settingKey == this.settingKey &&
          other.settingValue == this.settingValue &&
          other.updatedAt == this.updatedAt);
}

class AppSettingsCompanion extends UpdateCompanion<AppSetting> {
  final Value<String> settingKey;
  final Value<String> settingValue;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const AppSettingsCompanion({
    this.settingKey = const Value.absent(),
    this.settingValue = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AppSettingsCompanion.insert({
    required String settingKey,
    required String settingValue,
    required DateTime updatedAt,
    this.rowid = const Value.absent(),
  }) : settingKey = Value(settingKey),
       settingValue = Value(settingValue),
       updatedAt = Value(updatedAt);
  static Insertable<AppSetting> custom({
    Expression<String>? settingKey,
    Expression<String>? settingValue,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (settingKey != null) 'setting_key': settingKey,
      if (settingValue != null) 'setting_value': settingValue,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AppSettingsCompanion copyWith({
    Value<String>? settingKey,
    Value<String>? settingValue,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return AppSettingsCompanion(
      settingKey: settingKey ?? this.settingKey,
      settingValue: settingValue ?? this.settingValue,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (settingKey.present) {
      map['setting_key'] = Variable<String>(settingKey.value);
    }
    if (settingValue.present) {
      map['setting_value'] = Variable<String>(settingValue.value);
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
    return (StringBuffer('AppSettingsCompanion(')
          ..write('settingKey: $settingKey, ')
          ..write('settingValue: $settingValue, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AuditEventsTable extends AuditEvents
    with TableInfo<$AuditEventsTable, AuditEvent> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AuditEventsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _eventTypeMeta = const VerificationMeta(
    'eventType',
  );
  @override
  late final GeneratedColumn<String> eventType = GeneratedColumn<String>(
    'event_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _actorUserIdMeta = const VerificationMeta(
    'actorUserId',
  );
  @override
  late final GeneratedColumn<int> actorUserId = GeneratedColumn<int>(
    'actor_user_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _redactedDetailsMeta = const VerificationMeta(
    'redactedDetails',
  );
  @override
  late final GeneratedColumn<String> redactedDetails = GeneratedColumn<String>(
    'redacted_details',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _occurredAtMeta = const VerificationMeta(
    'occurredAt',
  );
  @override
  late final GeneratedColumn<DateTime> occurredAt = GeneratedColumn<DateTime>(
    'occurred_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    eventType,
    actorUserId,
    redactedDetails,
    occurredAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'audit_events';
  @override
  VerificationContext validateIntegrity(
    Insertable<AuditEvent> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('event_type')) {
      context.handle(
        _eventTypeMeta,
        eventType.isAcceptableOrUnknown(data['event_type']!, _eventTypeMeta),
      );
    } else if (isInserting) {
      context.missing(_eventTypeMeta);
    }
    if (data.containsKey('actor_user_id')) {
      context.handle(
        _actorUserIdMeta,
        actorUserId.isAcceptableOrUnknown(
          data['actor_user_id']!,
          _actorUserIdMeta,
        ),
      );
    }
    if (data.containsKey('redacted_details')) {
      context.handle(
        _redactedDetailsMeta,
        redactedDetails.isAcceptableOrUnknown(
          data['redacted_details']!,
          _redactedDetailsMeta,
        ),
      );
    }
    if (data.containsKey('occurred_at')) {
      context.handle(
        _occurredAtMeta,
        occurredAt.isAcceptableOrUnknown(data['occurred_at']!, _occurredAtMeta),
      );
    } else if (isInserting) {
      context.missing(_occurredAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  AuditEvent map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AuditEvent(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      eventType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}event_type'],
      )!,
      actorUserId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}actor_user_id'],
      ),
      redactedDetails: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}redacted_details'],
      ),
      occurredAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}occurred_at'],
      )!,
    );
  }

  @override
  $AuditEventsTable createAlias(String alias) {
    return $AuditEventsTable(attachedDatabase, alias);
  }
}

class AuditEvent extends DataClass implements Insertable<AuditEvent> {
  final int id;
  final String eventType;
  final int? actorUserId;
  final String? redactedDetails;
  final DateTime occurredAt;
  const AuditEvent({
    required this.id,
    required this.eventType,
    this.actorUserId,
    this.redactedDetails,
    required this.occurredAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['event_type'] = Variable<String>(eventType);
    if (!nullToAbsent || actorUserId != null) {
      map['actor_user_id'] = Variable<int>(actorUserId);
    }
    if (!nullToAbsent || redactedDetails != null) {
      map['redacted_details'] = Variable<String>(redactedDetails);
    }
    map['occurred_at'] = Variable<DateTime>(occurredAt);
    return map;
  }

  AuditEventsCompanion toCompanion(bool nullToAbsent) {
    return AuditEventsCompanion(
      id: Value(id),
      eventType: Value(eventType),
      actorUserId: actorUserId == null && nullToAbsent
          ? const Value.absent()
          : Value(actorUserId),
      redactedDetails: redactedDetails == null && nullToAbsent
          ? const Value.absent()
          : Value(redactedDetails),
      occurredAt: Value(occurredAt),
    );
  }

  factory AuditEvent.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AuditEvent(
      id: serializer.fromJson<int>(json['id']),
      eventType: serializer.fromJson<String>(json['eventType']),
      actorUserId: serializer.fromJson<int?>(json['actorUserId']),
      redactedDetails: serializer.fromJson<String?>(json['redactedDetails']),
      occurredAt: serializer.fromJson<DateTime>(json['occurredAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'eventType': serializer.toJson<String>(eventType),
      'actorUserId': serializer.toJson<int?>(actorUserId),
      'redactedDetails': serializer.toJson<String?>(redactedDetails),
      'occurredAt': serializer.toJson<DateTime>(occurredAt),
    };
  }

  AuditEvent copyWith({
    int? id,
    String? eventType,
    Value<int?> actorUserId = const Value.absent(),
    Value<String?> redactedDetails = const Value.absent(),
    DateTime? occurredAt,
  }) => AuditEvent(
    id: id ?? this.id,
    eventType: eventType ?? this.eventType,
    actorUserId: actorUserId.present ? actorUserId.value : this.actorUserId,
    redactedDetails: redactedDetails.present
        ? redactedDetails.value
        : this.redactedDetails,
    occurredAt: occurredAt ?? this.occurredAt,
  );
  AuditEvent copyWithCompanion(AuditEventsCompanion data) {
    return AuditEvent(
      id: data.id.present ? data.id.value : this.id,
      eventType: data.eventType.present ? data.eventType.value : this.eventType,
      actorUserId: data.actorUserId.present
          ? data.actorUserId.value
          : this.actorUserId,
      redactedDetails: data.redactedDetails.present
          ? data.redactedDetails.value
          : this.redactedDetails,
      occurredAt: data.occurredAt.present
          ? data.occurredAt.value
          : this.occurredAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AuditEvent(')
          ..write('id: $id, ')
          ..write('eventType: $eventType, ')
          ..write('actorUserId: $actorUserId, ')
          ..write('redactedDetails: $redactedDetails, ')
          ..write('occurredAt: $occurredAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, eventType, actorUserId, redactedDetails, occurredAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AuditEvent &&
          other.id == this.id &&
          other.eventType == this.eventType &&
          other.actorUserId == this.actorUserId &&
          other.redactedDetails == this.redactedDetails &&
          other.occurredAt == this.occurredAt);
}

class AuditEventsCompanion extends UpdateCompanion<AuditEvent> {
  final Value<int> id;
  final Value<String> eventType;
  final Value<int?> actorUserId;
  final Value<String?> redactedDetails;
  final Value<DateTime> occurredAt;
  const AuditEventsCompanion({
    this.id = const Value.absent(),
    this.eventType = const Value.absent(),
    this.actorUserId = const Value.absent(),
    this.redactedDetails = const Value.absent(),
    this.occurredAt = const Value.absent(),
  });
  AuditEventsCompanion.insert({
    this.id = const Value.absent(),
    required String eventType,
    this.actorUserId = const Value.absent(),
    this.redactedDetails = const Value.absent(),
    required DateTime occurredAt,
  }) : eventType = Value(eventType),
       occurredAt = Value(occurredAt);
  static Insertable<AuditEvent> custom({
    Expression<int>? id,
    Expression<String>? eventType,
    Expression<int>? actorUserId,
    Expression<String>? redactedDetails,
    Expression<DateTime>? occurredAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (eventType != null) 'event_type': eventType,
      if (actorUserId != null) 'actor_user_id': actorUserId,
      if (redactedDetails != null) 'redacted_details': redactedDetails,
      if (occurredAt != null) 'occurred_at': occurredAt,
    });
  }

  AuditEventsCompanion copyWith({
    Value<int>? id,
    Value<String>? eventType,
    Value<int?>? actorUserId,
    Value<String?>? redactedDetails,
    Value<DateTime>? occurredAt,
  }) {
    return AuditEventsCompanion(
      id: id ?? this.id,
      eventType: eventType ?? this.eventType,
      actorUserId: actorUserId ?? this.actorUserId,
      redactedDetails: redactedDetails ?? this.redactedDetails,
      occurredAt: occurredAt ?? this.occurredAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (eventType.present) {
      map['event_type'] = Variable<String>(eventType.value);
    }
    if (actorUserId.present) {
      map['actor_user_id'] = Variable<int>(actorUserId.value);
    }
    if (redactedDetails.present) {
      map['redacted_details'] = Variable<String>(redactedDetails.value);
    }
    if (occurredAt.present) {
      map['occurred_at'] = Variable<DateTime>(occurredAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AuditEventsCompanion(')
          ..write('id: $id, ')
          ..write('eventType: $eventType, ')
          ..write('actorUserId: $actorUserId, ')
          ..write('redactedDetails: $redactedDetails, ')
          ..write('occurredAt: $occurredAt')
          ..write(')'))
        .toString();
  }
}

class $PartiesTable extends Parties with TableInfo<$PartiesTable, PartyRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PartiesTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _partyNameMeta = const VerificationMeta(
    'partyName',
  );
  @override
  late final GeneratedColumn<String> partyName = GeneratedColumn<String>(
    'party_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _normalizedNameMeta = const VerificationMeta(
    'normalizedName',
  );
  @override
  late final GeneratedColumn<String> normalizedName = GeneratedColumn<String>(
    'normalized_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _contactPersonNameMeta = const VerificationMeta(
    'contactPersonName',
  );
  @override
  late final GeneratedColumn<String> contactPersonName =
      GeneratedColumn<String>(
        'contact_person_name',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _normalizedContactNameMeta =
      const VerificationMeta('normalizedContactName');
  @override
  late final GeneratedColumn<String> normalizedContactName =
      GeneratedColumn<String>(
        'normalized_contact_name',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _mobileNumberMeta = const VerificationMeta(
    'mobileNumber',
  );
  @override
  late final GeneratedColumn<String> mobileNumber = GeneratedColumn<String>(
    'mobile_number',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _alternateMobileNumberMeta =
      const VerificationMeta('alternateMobileNumber');
  @override
  late final GeneratedColumn<String> alternateMobileNumber =
      GeneratedColumn<String>(
        'alternate_mobile_number',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _emailMeta = const VerificationMeta('email');
  @override
  late final GeneratedColumn<String> email = GeneratedColumn<String>(
    'email',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _billingAddressLine1Meta =
      const VerificationMeta('billingAddressLine1');
  @override
  late final GeneratedColumn<String> billingAddressLine1 =
      GeneratedColumn<String>(
        'billing_address_line1',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _billingAddressLine2Meta =
      const VerificationMeta('billingAddressLine2');
  @override
  late final GeneratedColumn<String> billingAddressLine2 =
      GeneratedColumn<String>(
        'billing_address_line2',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _billingCityMeta = const VerificationMeta(
    'billingCity',
  );
  @override
  late final GeneratedColumn<String> billingCity = GeneratedColumn<String>(
    'billing_city',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _billingStateMeta = const VerificationMeta(
    'billingState',
  );
  @override
  late final GeneratedColumn<String> billingState = GeneratedColumn<String>(
    'billing_state',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _billingStateCodeMeta = const VerificationMeta(
    'billingStateCode',
  );
  @override
  late final GeneratedColumn<String> billingStateCode = GeneratedColumn<String>(
    'billing_state_code',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _billingPinCodeMeta = const VerificationMeta(
    'billingPinCode',
  );
  @override
  late final GeneratedColumn<String> billingPinCode = GeneratedColumn<String>(
    'billing_pin_code',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _shippingSameAsBillingMeta =
      const VerificationMeta('shippingSameAsBilling');
  @override
  late final GeneratedColumn<bool> shippingSameAsBilling =
      GeneratedColumn<bool>(
        'shipping_same_as_billing',
        aliasedName,
        false,
        type: DriftSqlType.bool,
        requiredDuringInsert: false,
        defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("shipping_same_as_billing" IN (0, 1))',
        ),
        defaultValue: const Constant(true),
      );
  static const VerificationMeta _shippingAddressLine1Meta =
      const VerificationMeta('shippingAddressLine1');
  @override
  late final GeneratedColumn<String> shippingAddressLine1 =
      GeneratedColumn<String>(
        'shipping_address_line1',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _shippingAddressLine2Meta =
      const VerificationMeta('shippingAddressLine2');
  @override
  late final GeneratedColumn<String> shippingAddressLine2 =
      GeneratedColumn<String>(
        'shipping_address_line2',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _shippingCityMeta = const VerificationMeta(
    'shippingCity',
  );
  @override
  late final GeneratedColumn<String> shippingCity = GeneratedColumn<String>(
    'shipping_city',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _shippingStateMeta = const VerificationMeta(
    'shippingState',
  );
  @override
  late final GeneratedColumn<String> shippingState = GeneratedColumn<String>(
    'shipping_state',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _shippingStateCodeMeta = const VerificationMeta(
    'shippingStateCode',
  );
  @override
  late final GeneratedColumn<String> shippingStateCode =
      GeneratedColumn<String>(
        'shipping_state_code',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _shippingPinCodeMeta = const VerificationMeta(
    'shippingPinCode',
  );
  @override
  late final GeneratedColumn<String> shippingPinCode = GeneratedColumn<String>(
    'shipping_pin_code',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _gstRegisteredMeta = const VerificationMeta(
    'gstRegistered',
  );
  @override
  late final GeneratedColumn<bool> gstRegistered = GeneratedColumn<bool>(
    'gst_registered',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("gst_registered" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _gstinMeta = const VerificationMeta('gstin');
  @override
  late final GeneratedColumn<String> gstin = GeneratedColumn<String>(
    'gstin',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _panMeta = const VerificationMeta('pan');
  @override
  late final GeneratedColumn<String> pan = GeneratedColumn<String>(
    'pan',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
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
  static const VerificationMeta _isActiveMeta = const VerificationMeta(
    'isActive',
  );
  @override
  late final GeneratedColumn<bool> isActive = GeneratedColumn<bool>(
    'is_active',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_active" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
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
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    partyName,
    normalizedName,
    contactPersonName,
    normalizedContactName,
    mobileNumber,
    alternateMobileNumber,
    email,
    billingAddressLine1,
    billingAddressLine2,
    billingCity,
    billingState,
    billingStateCode,
    billingPinCode,
    shippingSameAsBilling,
    shippingAddressLine1,
    shippingAddressLine2,
    shippingCity,
    shippingState,
    shippingStateCode,
    shippingPinCode,
    gstRegistered,
    gstin,
    pan,
    notes,
    isActive,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'parties';
  @override
  VerificationContext validateIntegrity(
    Insertable<PartyRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('party_name')) {
      context.handle(
        _partyNameMeta,
        partyName.isAcceptableOrUnknown(data['party_name']!, _partyNameMeta),
      );
    } else if (isInserting) {
      context.missing(_partyNameMeta);
    }
    if (data.containsKey('normalized_name')) {
      context.handle(
        _normalizedNameMeta,
        normalizedName.isAcceptableOrUnknown(
          data['normalized_name']!,
          _normalizedNameMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_normalizedNameMeta);
    }
    if (data.containsKey('contact_person_name')) {
      context.handle(
        _contactPersonNameMeta,
        contactPersonName.isAcceptableOrUnknown(
          data['contact_person_name']!,
          _contactPersonNameMeta,
        ),
      );
    }
    if (data.containsKey('normalized_contact_name')) {
      context.handle(
        _normalizedContactNameMeta,
        normalizedContactName.isAcceptableOrUnknown(
          data['normalized_contact_name']!,
          _normalizedContactNameMeta,
        ),
      );
    }
    if (data.containsKey('mobile_number')) {
      context.handle(
        _mobileNumberMeta,
        mobileNumber.isAcceptableOrUnknown(
          data['mobile_number']!,
          _mobileNumberMeta,
        ),
      );
    }
    if (data.containsKey('alternate_mobile_number')) {
      context.handle(
        _alternateMobileNumberMeta,
        alternateMobileNumber.isAcceptableOrUnknown(
          data['alternate_mobile_number']!,
          _alternateMobileNumberMeta,
        ),
      );
    }
    if (data.containsKey('email')) {
      context.handle(
        _emailMeta,
        email.isAcceptableOrUnknown(data['email']!, _emailMeta),
      );
    }
    if (data.containsKey('billing_address_line1')) {
      context.handle(
        _billingAddressLine1Meta,
        billingAddressLine1.isAcceptableOrUnknown(
          data['billing_address_line1']!,
          _billingAddressLine1Meta,
        ),
      );
    }
    if (data.containsKey('billing_address_line2')) {
      context.handle(
        _billingAddressLine2Meta,
        billingAddressLine2.isAcceptableOrUnknown(
          data['billing_address_line2']!,
          _billingAddressLine2Meta,
        ),
      );
    }
    if (data.containsKey('billing_city')) {
      context.handle(
        _billingCityMeta,
        billingCity.isAcceptableOrUnknown(
          data['billing_city']!,
          _billingCityMeta,
        ),
      );
    }
    if (data.containsKey('billing_state')) {
      context.handle(
        _billingStateMeta,
        billingState.isAcceptableOrUnknown(
          data['billing_state']!,
          _billingStateMeta,
        ),
      );
    }
    if (data.containsKey('billing_state_code')) {
      context.handle(
        _billingStateCodeMeta,
        billingStateCode.isAcceptableOrUnknown(
          data['billing_state_code']!,
          _billingStateCodeMeta,
        ),
      );
    }
    if (data.containsKey('billing_pin_code')) {
      context.handle(
        _billingPinCodeMeta,
        billingPinCode.isAcceptableOrUnknown(
          data['billing_pin_code']!,
          _billingPinCodeMeta,
        ),
      );
    }
    if (data.containsKey('shipping_same_as_billing')) {
      context.handle(
        _shippingSameAsBillingMeta,
        shippingSameAsBilling.isAcceptableOrUnknown(
          data['shipping_same_as_billing']!,
          _shippingSameAsBillingMeta,
        ),
      );
    }
    if (data.containsKey('shipping_address_line1')) {
      context.handle(
        _shippingAddressLine1Meta,
        shippingAddressLine1.isAcceptableOrUnknown(
          data['shipping_address_line1']!,
          _shippingAddressLine1Meta,
        ),
      );
    }
    if (data.containsKey('shipping_address_line2')) {
      context.handle(
        _shippingAddressLine2Meta,
        shippingAddressLine2.isAcceptableOrUnknown(
          data['shipping_address_line2']!,
          _shippingAddressLine2Meta,
        ),
      );
    }
    if (data.containsKey('shipping_city')) {
      context.handle(
        _shippingCityMeta,
        shippingCity.isAcceptableOrUnknown(
          data['shipping_city']!,
          _shippingCityMeta,
        ),
      );
    }
    if (data.containsKey('shipping_state')) {
      context.handle(
        _shippingStateMeta,
        shippingState.isAcceptableOrUnknown(
          data['shipping_state']!,
          _shippingStateMeta,
        ),
      );
    }
    if (data.containsKey('shipping_state_code')) {
      context.handle(
        _shippingStateCodeMeta,
        shippingStateCode.isAcceptableOrUnknown(
          data['shipping_state_code']!,
          _shippingStateCodeMeta,
        ),
      );
    }
    if (data.containsKey('shipping_pin_code')) {
      context.handle(
        _shippingPinCodeMeta,
        shippingPinCode.isAcceptableOrUnknown(
          data['shipping_pin_code']!,
          _shippingPinCodeMeta,
        ),
      );
    }
    if (data.containsKey('gst_registered')) {
      context.handle(
        _gstRegisteredMeta,
        gstRegistered.isAcceptableOrUnknown(
          data['gst_registered']!,
          _gstRegisteredMeta,
        ),
      );
    }
    if (data.containsKey('gstin')) {
      context.handle(
        _gstinMeta,
        gstin.isAcceptableOrUnknown(data['gstin']!, _gstinMeta),
      );
    }
    if (data.containsKey('pan')) {
      context.handle(
        _panMeta,
        pan.isAcceptableOrUnknown(data['pan']!, _panMeta),
      );
    }
    if (data.containsKey('notes')) {
      context.handle(
        _notesMeta,
        notes.isAcceptableOrUnknown(data['notes']!, _notesMeta),
      );
    }
    if (data.containsKey('is_active')) {
      context.handle(
        _isActiveMeta,
        isActive.isAcceptableOrUnknown(data['is_active']!, _isActiveMeta),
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
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PartyRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PartyRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      partyName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}party_name'],
      )!,
      normalizedName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}normalized_name'],
      )!,
      contactPersonName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}contact_person_name'],
      ),
      normalizedContactName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}normalized_contact_name'],
      ),
      mobileNumber: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}mobile_number'],
      ),
      alternateMobileNumber: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}alternate_mobile_number'],
      ),
      email: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}email'],
      ),
      billingAddressLine1: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}billing_address_line1'],
      ),
      billingAddressLine2: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}billing_address_line2'],
      ),
      billingCity: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}billing_city'],
      ),
      billingState: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}billing_state'],
      ),
      billingStateCode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}billing_state_code'],
      ),
      billingPinCode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}billing_pin_code'],
      ),
      shippingSameAsBilling: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}shipping_same_as_billing'],
      )!,
      shippingAddressLine1: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}shipping_address_line1'],
      ),
      shippingAddressLine2: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}shipping_address_line2'],
      ),
      shippingCity: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}shipping_city'],
      ),
      shippingState: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}shipping_state'],
      ),
      shippingStateCode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}shipping_state_code'],
      ),
      shippingPinCode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}shipping_pin_code'],
      ),
      gstRegistered: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}gst_registered'],
      )!,
      gstin: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}gstin'],
      ),
      pan: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}pan'],
      ),
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      ),
      isActive: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_active'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $PartiesTable createAlias(String alias) {
    return $PartiesTable(attachedDatabase, alias);
  }
}

class PartyRow extends DataClass implements Insertable<PartyRow> {
  final int id;
  final String partyName;
  final String normalizedName;
  final String? contactPersonName;
  final String? normalizedContactName;
  final String? mobileNumber;
  final String? alternateMobileNumber;
  final String? email;
  final String? billingAddressLine1;
  final String? billingAddressLine2;
  final String? billingCity;
  final String? billingState;
  final String? billingStateCode;
  final String? billingPinCode;
  final bool shippingSameAsBilling;
  final String? shippingAddressLine1;
  final String? shippingAddressLine2;
  final String? shippingCity;
  final String? shippingState;
  final String? shippingStateCode;
  final String? shippingPinCode;
  final bool gstRegistered;
  final String? gstin;
  final String? pan;
  final String? notes;
  final bool isActive;
  final DateTime createdAt;
  final DateTime updatedAt;
  const PartyRow({
    required this.id,
    required this.partyName,
    required this.normalizedName,
    this.contactPersonName,
    this.normalizedContactName,
    this.mobileNumber,
    this.alternateMobileNumber,
    this.email,
    this.billingAddressLine1,
    this.billingAddressLine2,
    this.billingCity,
    this.billingState,
    this.billingStateCode,
    this.billingPinCode,
    required this.shippingSameAsBilling,
    this.shippingAddressLine1,
    this.shippingAddressLine2,
    this.shippingCity,
    this.shippingState,
    this.shippingStateCode,
    this.shippingPinCode,
    required this.gstRegistered,
    this.gstin,
    this.pan,
    this.notes,
    required this.isActive,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['party_name'] = Variable<String>(partyName);
    map['normalized_name'] = Variable<String>(normalizedName);
    if (!nullToAbsent || contactPersonName != null) {
      map['contact_person_name'] = Variable<String>(contactPersonName);
    }
    if (!nullToAbsent || normalizedContactName != null) {
      map['normalized_contact_name'] = Variable<String>(normalizedContactName);
    }
    if (!nullToAbsent || mobileNumber != null) {
      map['mobile_number'] = Variable<String>(mobileNumber);
    }
    if (!nullToAbsent || alternateMobileNumber != null) {
      map['alternate_mobile_number'] = Variable<String>(alternateMobileNumber);
    }
    if (!nullToAbsent || email != null) {
      map['email'] = Variable<String>(email);
    }
    if (!nullToAbsent || billingAddressLine1 != null) {
      map['billing_address_line1'] = Variable<String>(billingAddressLine1);
    }
    if (!nullToAbsent || billingAddressLine2 != null) {
      map['billing_address_line2'] = Variable<String>(billingAddressLine2);
    }
    if (!nullToAbsent || billingCity != null) {
      map['billing_city'] = Variable<String>(billingCity);
    }
    if (!nullToAbsent || billingState != null) {
      map['billing_state'] = Variable<String>(billingState);
    }
    if (!nullToAbsent || billingStateCode != null) {
      map['billing_state_code'] = Variable<String>(billingStateCode);
    }
    if (!nullToAbsent || billingPinCode != null) {
      map['billing_pin_code'] = Variable<String>(billingPinCode);
    }
    map['shipping_same_as_billing'] = Variable<bool>(shippingSameAsBilling);
    if (!nullToAbsent || shippingAddressLine1 != null) {
      map['shipping_address_line1'] = Variable<String>(shippingAddressLine1);
    }
    if (!nullToAbsent || shippingAddressLine2 != null) {
      map['shipping_address_line2'] = Variable<String>(shippingAddressLine2);
    }
    if (!nullToAbsent || shippingCity != null) {
      map['shipping_city'] = Variable<String>(shippingCity);
    }
    if (!nullToAbsent || shippingState != null) {
      map['shipping_state'] = Variable<String>(shippingState);
    }
    if (!nullToAbsent || shippingStateCode != null) {
      map['shipping_state_code'] = Variable<String>(shippingStateCode);
    }
    if (!nullToAbsent || shippingPinCode != null) {
      map['shipping_pin_code'] = Variable<String>(shippingPinCode);
    }
    map['gst_registered'] = Variable<bool>(gstRegistered);
    if (!nullToAbsent || gstin != null) {
      map['gstin'] = Variable<String>(gstin);
    }
    if (!nullToAbsent || pan != null) {
      map['pan'] = Variable<String>(pan);
    }
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    map['is_active'] = Variable<bool>(isActive);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  PartiesCompanion toCompanion(bool nullToAbsent) {
    return PartiesCompanion(
      id: Value(id),
      partyName: Value(partyName),
      normalizedName: Value(normalizedName),
      contactPersonName: contactPersonName == null && nullToAbsent
          ? const Value.absent()
          : Value(contactPersonName),
      normalizedContactName: normalizedContactName == null && nullToAbsent
          ? const Value.absent()
          : Value(normalizedContactName),
      mobileNumber: mobileNumber == null && nullToAbsent
          ? const Value.absent()
          : Value(mobileNumber),
      alternateMobileNumber: alternateMobileNumber == null && nullToAbsent
          ? const Value.absent()
          : Value(alternateMobileNumber),
      email: email == null && nullToAbsent
          ? const Value.absent()
          : Value(email),
      billingAddressLine1: billingAddressLine1 == null && nullToAbsent
          ? const Value.absent()
          : Value(billingAddressLine1),
      billingAddressLine2: billingAddressLine2 == null && nullToAbsent
          ? const Value.absent()
          : Value(billingAddressLine2),
      billingCity: billingCity == null && nullToAbsent
          ? const Value.absent()
          : Value(billingCity),
      billingState: billingState == null && nullToAbsent
          ? const Value.absent()
          : Value(billingState),
      billingStateCode: billingStateCode == null && nullToAbsent
          ? const Value.absent()
          : Value(billingStateCode),
      billingPinCode: billingPinCode == null && nullToAbsent
          ? const Value.absent()
          : Value(billingPinCode),
      shippingSameAsBilling: Value(shippingSameAsBilling),
      shippingAddressLine1: shippingAddressLine1 == null && nullToAbsent
          ? const Value.absent()
          : Value(shippingAddressLine1),
      shippingAddressLine2: shippingAddressLine2 == null && nullToAbsent
          ? const Value.absent()
          : Value(shippingAddressLine2),
      shippingCity: shippingCity == null && nullToAbsent
          ? const Value.absent()
          : Value(shippingCity),
      shippingState: shippingState == null && nullToAbsent
          ? const Value.absent()
          : Value(shippingState),
      shippingStateCode: shippingStateCode == null && nullToAbsent
          ? const Value.absent()
          : Value(shippingStateCode),
      shippingPinCode: shippingPinCode == null && nullToAbsent
          ? const Value.absent()
          : Value(shippingPinCode),
      gstRegistered: Value(gstRegistered),
      gstin: gstin == null && nullToAbsent
          ? const Value.absent()
          : Value(gstin),
      pan: pan == null && nullToAbsent ? const Value.absent() : Value(pan),
      notes: notes == null && nullToAbsent
          ? const Value.absent()
          : Value(notes),
      isActive: Value(isActive),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory PartyRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PartyRow(
      id: serializer.fromJson<int>(json['id']),
      partyName: serializer.fromJson<String>(json['partyName']),
      normalizedName: serializer.fromJson<String>(json['normalizedName']),
      contactPersonName: serializer.fromJson<String?>(
        json['contactPersonName'],
      ),
      normalizedContactName: serializer.fromJson<String?>(
        json['normalizedContactName'],
      ),
      mobileNumber: serializer.fromJson<String?>(json['mobileNumber']),
      alternateMobileNumber: serializer.fromJson<String?>(
        json['alternateMobileNumber'],
      ),
      email: serializer.fromJson<String?>(json['email']),
      billingAddressLine1: serializer.fromJson<String?>(
        json['billingAddressLine1'],
      ),
      billingAddressLine2: serializer.fromJson<String?>(
        json['billingAddressLine2'],
      ),
      billingCity: serializer.fromJson<String?>(json['billingCity']),
      billingState: serializer.fromJson<String?>(json['billingState']),
      billingStateCode: serializer.fromJson<String?>(json['billingStateCode']),
      billingPinCode: serializer.fromJson<String?>(json['billingPinCode']),
      shippingSameAsBilling: serializer.fromJson<bool>(
        json['shippingSameAsBilling'],
      ),
      shippingAddressLine1: serializer.fromJson<String?>(
        json['shippingAddressLine1'],
      ),
      shippingAddressLine2: serializer.fromJson<String?>(
        json['shippingAddressLine2'],
      ),
      shippingCity: serializer.fromJson<String?>(json['shippingCity']),
      shippingState: serializer.fromJson<String?>(json['shippingState']),
      shippingStateCode: serializer.fromJson<String?>(
        json['shippingStateCode'],
      ),
      shippingPinCode: serializer.fromJson<String?>(json['shippingPinCode']),
      gstRegistered: serializer.fromJson<bool>(json['gstRegistered']),
      gstin: serializer.fromJson<String?>(json['gstin']),
      pan: serializer.fromJson<String?>(json['pan']),
      notes: serializer.fromJson<String?>(json['notes']),
      isActive: serializer.fromJson<bool>(json['isActive']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'partyName': serializer.toJson<String>(partyName),
      'normalizedName': serializer.toJson<String>(normalizedName),
      'contactPersonName': serializer.toJson<String?>(contactPersonName),
      'normalizedContactName': serializer.toJson<String?>(
        normalizedContactName,
      ),
      'mobileNumber': serializer.toJson<String?>(mobileNumber),
      'alternateMobileNumber': serializer.toJson<String?>(
        alternateMobileNumber,
      ),
      'email': serializer.toJson<String?>(email),
      'billingAddressLine1': serializer.toJson<String?>(billingAddressLine1),
      'billingAddressLine2': serializer.toJson<String?>(billingAddressLine2),
      'billingCity': serializer.toJson<String?>(billingCity),
      'billingState': serializer.toJson<String?>(billingState),
      'billingStateCode': serializer.toJson<String?>(billingStateCode),
      'billingPinCode': serializer.toJson<String?>(billingPinCode),
      'shippingSameAsBilling': serializer.toJson<bool>(shippingSameAsBilling),
      'shippingAddressLine1': serializer.toJson<String?>(shippingAddressLine1),
      'shippingAddressLine2': serializer.toJson<String?>(shippingAddressLine2),
      'shippingCity': serializer.toJson<String?>(shippingCity),
      'shippingState': serializer.toJson<String?>(shippingState),
      'shippingStateCode': serializer.toJson<String?>(shippingStateCode),
      'shippingPinCode': serializer.toJson<String?>(shippingPinCode),
      'gstRegistered': serializer.toJson<bool>(gstRegistered),
      'gstin': serializer.toJson<String?>(gstin),
      'pan': serializer.toJson<String?>(pan),
      'notes': serializer.toJson<String?>(notes),
      'isActive': serializer.toJson<bool>(isActive),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  PartyRow copyWith({
    int? id,
    String? partyName,
    String? normalizedName,
    Value<String?> contactPersonName = const Value.absent(),
    Value<String?> normalizedContactName = const Value.absent(),
    Value<String?> mobileNumber = const Value.absent(),
    Value<String?> alternateMobileNumber = const Value.absent(),
    Value<String?> email = const Value.absent(),
    Value<String?> billingAddressLine1 = const Value.absent(),
    Value<String?> billingAddressLine2 = const Value.absent(),
    Value<String?> billingCity = const Value.absent(),
    Value<String?> billingState = const Value.absent(),
    Value<String?> billingStateCode = const Value.absent(),
    Value<String?> billingPinCode = const Value.absent(),
    bool? shippingSameAsBilling,
    Value<String?> shippingAddressLine1 = const Value.absent(),
    Value<String?> shippingAddressLine2 = const Value.absent(),
    Value<String?> shippingCity = const Value.absent(),
    Value<String?> shippingState = const Value.absent(),
    Value<String?> shippingStateCode = const Value.absent(),
    Value<String?> shippingPinCode = const Value.absent(),
    bool? gstRegistered,
    Value<String?> gstin = const Value.absent(),
    Value<String?> pan = const Value.absent(),
    Value<String?> notes = const Value.absent(),
    bool? isActive,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => PartyRow(
    id: id ?? this.id,
    partyName: partyName ?? this.partyName,
    normalizedName: normalizedName ?? this.normalizedName,
    contactPersonName: contactPersonName.present
        ? contactPersonName.value
        : this.contactPersonName,
    normalizedContactName: normalizedContactName.present
        ? normalizedContactName.value
        : this.normalizedContactName,
    mobileNumber: mobileNumber.present ? mobileNumber.value : this.mobileNumber,
    alternateMobileNumber: alternateMobileNumber.present
        ? alternateMobileNumber.value
        : this.alternateMobileNumber,
    email: email.present ? email.value : this.email,
    billingAddressLine1: billingAddressLine1.present
        ? billingAddressLine1.value
        : this.billingAddressLine1,
    billingAddressLine2: billingAddressLine2.present
        ? billingAddressLine2.value
        : this.billingAddressLine2,
    billingCity: billingCity.present ? billingCity.value : this.billingCity,
    billingState: billingState.present ? billingState.value : this.billingState,
    billingStateCode: billingStateCode.present
        ? billingStateCode.value
        : this.billingStateCode,
    billingPinCode: billingPinCode.present
        ? billingPinCode.value
        : this.billingPinCode,
    shippingSameAsBilling: shippingSameAsBilling ?? this.shippingSameAsBilling,
    shippingAddressLine1: shippingAddressLine1.present
        ? shippingAddressLine1.value
        : this.shippingAddressLine1,
    shippingAddressLine2: shippingAddressLine2.present
        ? shippingAddressLine2.value
        : this.shippingAddressLine2,
    shippingCity: shippingCity.present ? shippingCity.value : this.shippingCity,
    shippingState: shippingState.present
        ? shippingState.value
        : this.shippingState,
    shippingStateCode: shippingStateCode.present
        ? shippingStateCode.value
        : this.shippingStateCode,
    shippingPinCode: shippingPinCode.present
        ? shippingPinCode.value
        : this.shippingPinCode,
    gstRegistered: gstRegistered ?? this.gstRegistered,
    gstin: gstin.present ? gstin.value : this.gstin,
    pan: pan.present ? pan.value : this.pan,
    notes: notes.present ? notes.value : this.notes,
    isActive: isActive ?? this.isActive,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  PartyRow copyWithCompanion(PartiesCompanion data) {
    return PartyRow(
      id: data.id.present ? data.id.value : this.id,
      partyName: data.partyName.present ? data.partyName.value : this.partyName,
      normalizedName: data.normalizedName.present
          ? data.normalizedName.value
          : this.normalizedName,
      contactPersonName: data.contactPersonName.present
          ? data.contactPersonName.value
          : this.contactPersonName,
      normalizedContactName: data.normalizedContactName.present
          ? data.normalizedContactName.value
          : this.normalizedContactName,
      mobileNumber: data.mobileNumber.present
          ? data.mobileNumber.value
          : this.mobileNumber,
      alternateMobileNumber: data.alternateMobileNumber.present
          ? data.alternateMobileNumber.value
          : this.alternateMobileNumber,
      email: data.email.present ? data.email.value : this.email,
      billingAddressLine1: data.billingAddressLine1.present
          ? data.billingAddressLine1.value
          : this.billingAddressLine1,
      billingAddressLine2: data.billingAddressLine2.present
          ? data.billingAddressLine2.value
          : this.billingAddressLine2,
      billingCity: data.billingCity.present
          ? data.billingCity.value
          : this.billingCity,
      billingState: data.billingState.present
          ? data.billingState.value
          : this.billingState,
      billingStateCode: data.billingStateCode.present
          ? data.billingStateCode.value
          : this.billingStateCode,
      billingPinCode: data.billingPinCode.present
          ? data.billingPinCode.value
          : this.billingPinCode,
      shippingSameAsBilling: data.shippingSameAsBilling.present
          ? data.shippingSameAsBilling.value
          : this.shippingSameAsBilling,
      shippingAddressLine1: data.shippingAddressLine1.present
          ? data.shippingAddressLine1.value
          : this.shippingAddressLine1,
      shippingAddressLine2: data.shippingAddressLine2.present
          ? data.shippingAddressLine2.value
          : this.shippingAddressLine2,
      shippingCity: data.shippingCity.present
          ? data.shippingCity.value
          : this.shippingCity,
      shippingState: data.shippingState.present
          ? data.shippingState.value
          : this.shippingState,
      shippingStateCode: data.shippingStateCode.present
          ? data.shippingStateCode.value
          : this.shippingStateCode,
      shippingPinCode: data.shippingPinCode.present
          ? data.shippingPinCode.value
          : this.shippingPinCode,
      gstRegistered: data.gstRegistered.present
          ? data.gstRegistered.value
          : this.gstRegistered,
      gstin: data.gstin.present ? data.gstin.value : this.gstin,
      pan: data.pan.present ? data.pan.value : this.pan,
      notes: data.notes.present ? data.notes.value : this.notes,
      isActive: data.isActive.present ? data.isActive.value : this.isActive,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PartyRow(')
          ..write('id: $id, ')
          ..write('partyName: $partyName, ')
          ..write('normalizedName: $normalizedName, ')
          ..write('contactPersonName: $contactPersonName, ')
          ..write('normalizedContactName: $normalizedContactName, ')
          ..write('mobileNumber: $mobileNumber, ')
          ..write('alternateMobileNumber: $alternateMobileNumber, ')
          ..write('email: $email, ')
          ..write('billingAddressLine1: $billingAddressLine1, ')
          ..write('billingAddressLine2: $billingAddressLine2, ')
          ..write('billingCity: $billingCity, ')
          ..write('billingState: $billingState, ')
          ..write('billingStateCode: $billingStateCode, ')
          ..write('billingPinCode: $billingPinCode, ')
          ..write('shippingSameAsBilling: $shippingSameAsBilling, ')
          ..write('shippingAddressLine1: $shippingAddressLine1, ')
          ..write('shippingAddressLine2: $shippingAddressLine2, ')
          ..write('shippingCity: $shippingCity, ')
          ..write('shippingState: $shippingState, ')
          ..write('shippingStateCode: $shippingStateCode, ')
          ..write('shippingPinCode: $shippingPinCode, ')
          ..write('gstRegistered: $gstRegistered, ')
          ..write('gstin: $gstin, ')
          ..write('pan: $pan, ')
          ..write('notes: $notes, ')
          ..write('isActive: $isActive, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hashAll([
    id,
    partyName,
    normalizedName,
    contactPersonName,
    normalizedContactName,
    mobileNumber,
    alternateMobileNumber,
    email,
    billingAddressLine1,
    billingAddressLine2,
    billingCity,
    billingState,
    billingStateCode,
    billingPinCode,
    shippingSameAsBilling,
    shippingAddressLine1,
    shippingAddressLine2,
    shippingCity,
    shippingState,
    shippingStateCode,
    shippingPinCode,
    gstRegistered,
    gstin,
    pan,
    notes,
    isActive,
    createdAt,
    updatedAt,
  ]);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PartyRow &&
          other.id == this.id &&
          other.partyName == this.partyName &&
          other.normalizedName == this.normalizedName &&
          other.contactPersonName == this.contactPersonName &&
          other.normalizedContactName == this.normalizedContactName &&
          other.mobileNumber == this.mobileNumber &&
          other.alternateMobileNumber == this.alternateMobileNumber &&
          other.email == this.email &&
          other.billingAddressLine1 == this.billingAddressLine1 &&
          other.billingAddressLine2 == this.billingAddressLine2 &&
          other.billingCity == this.billingCity &&
          other.billingState == this.billingState &&
          other.billingStateCode == this.billingStateCode &&
          other.billingPinCode == this.billingPinCode &&
          other.shippingSameAsBilling == this.shippingSameAsBilling &&
          other.shippingAddressLine1 == this.shippingAddressLine1 &&
          other.shippingAddressLine2 == this.shippingAddressLine2 &&
          other.shippingCity == this.shippingCity &&
          other.shippingState == this.shippingState &&
          other.shippingStateCode == this.shippingStateCode &&
          other.shippingPinCode == this.shippingPinCode &&
          other.gstRegistered == this.gstRegistered &&
          other.gstin == this.gstin &&
          other.pan == this.pan &&
          other.notes == this.notes &&
          other.isActive == this.isActive &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class PartiesCompanion extends UpdateCompanion<PartyRow> {
  final Value<int> id;
  final Value<String> partyName;
  final Value<String> normalizedName;
  final Value<String?> contactPersonName;
  final Value<String?> normalizedContactName;
  final Value<String?> mobileNumber;
  final Value<String?> alternateMobileNumber;
  final Value<String?> email;
  final Value<String?> billingAddressLine1;
  final Value<String?> billingAddressLine2;
  final Value<String?> billingCity;
  final Value<String?> billingState;
  final Value<String?> billingStateCode;
  final Value<String?> billingPinCode;
  final Value<bool> shippingSameAsBilling;
  final Value<String?> shippingAddressLine1;
  final Value<String?> shippingAddressLine2;
  final Value<String?> shippingCity;
  final Value<String?> shippingState;
  final Value<String?> shippingStateCode;
  final Value<String?> shippingPinCode;
  final Value<bool> gstRegistered;
  final Value<String?> gstin;
  final Value<String?> pan;
  final Value<String?> notes;
  final Value<bool> isActive;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  const PartiesCompanion({
    this.id = const Value.absent(),
    this.partyName = const Value.absent(),
    this.normalizedName = const Value.absent(),
    this.contactPersonName = const Value.absent(),
    this.normalizedContactName = const Value.absent(),
    this.mobileNumber = const Value.absent(),
    this.alternateMobileNumber = const Value.absent(),
    this.email = const Value.absent(),
    this.billingAddressLine1 = const Value.absent(),
    this.billingAddressLine2 = const Value.absent(),
    this.billingCity = const Value.absent(),
    this.billingState = const Value.absent(),
    this.billingStateCode = const Value.absent(),
    this.billingPinCode = const Value.absent(),
    this.shippingSameAsBilling = const Value.absent(),
    this.shippingAddressLine1 = const Value.absent(),
    this.shippingAddressLine2 = const Value.absent(),
    this.shippingCity = const Value.absent(),
    this.shippingState = const Value.absent(),
    this.shippingStateCode = const Value.absent(),
    this.shippingPinCode = const Value.absent(),
    this.gstRegistered = const Value.absent(),
    this.gstin = const Value.absent(),
    this.pan = const Value.absent(),
    this.notes = const Value.absent(),
    this.isActive = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  PartiesCompanion.insert({
    this.id = const Value.absent(),
    required String partyName,
    required String normalizedName,
    this.contactPersonName = const Value.absent(),
    this.normalizedContactName = const Value.absent(),
    this.mobileNumber = const Value.absent(),
    this.alternateMobileNumber = const Value.absent(),
    this.email = const Value.absent(),
    this.billingAddressLine1 = const Value.absent(),
    this.billingAddressLine2 = const Value.absent(),
    this.billingCity = const Value.absent(),
    this.billingState = const Value.absent(),
    this.billingStateCode = const Value.absent(),
    this.billingPinCode = const Value.absent(),
    this.shippingSameAsBilling = const Value.absent(),
    this.shippingAddressLine1 = const Value.absent(),
    this.shippingAddressLine2 = const Value.absent(),
    this.shippingCity = const Value.absent(),
    this.shippingState = const Value.absent(),
    this.shippingStateCode = const Value.absent(),
    this.shippingPinCode = const Value.absent(),
    this.gstRegistered = const Value.absent(),
    this.gstin = const Value.absent(),
    this.pan = const Value.absent(),
    this.notes = const Value.absent(),
    this.isActive = const Value.absent(),
    required DateTime createdAt,
    required DateTime updatedAt,
  }) : partyName = Value(partyName),
       normalizedName = Value(normalizedName),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<PartyRow> custom({
    Expression<int>? id,
    Expression<String>? partyName,
    Expression<String>? normalizedName,
    Expression<String>? contactPersonName,
    Expression<String>? normalizedContactName,
    Expression<String>? mobileNumber,
    Expression<String>? alternateMobileNumber,
    Expression<String>? email,
    Expression<String>? billingAddressLine1,
    Expression<String>? billingAddressLine2,
    Expression<String>? billingCity,
    Expression<String>? billingState,
    Expression<String>? billingStateCode,
    Expression<String>? billingPinCode,
    Expression<bool>? shippingSameAsBilling,
    Expression<String>? shippingAddressLine1,
    Expression<String>? shippingAddressLine2,
    Expression<String>? shippingCity,
    Expression<String>? shippingState,
    Expression<String>? shippingStateCode,
    Expression<String>? shippingPinCode,
    Expression<bool>? gstRegistered,
    Expression<String>? gstin,
    Expression<String>? pan,
    Expression<String>? notes,
    Expression<bool>? isActive,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (partyName != null) 'party_name': partyName,
      if (normalizedName != null) 'normalized_name': normalizedName,
      if (contactPersonName != null) 'contact_person_name': contactPersonName,
      if (normalizedContactName != null)
        'normalized_contact_name': normalizedContactName,
      if (mobileNumber != null) 'mobile_number': mobileNumber,
      if (alternateMobileNumber != null)
        'alternate_mobile_number': alternateMobileNumber,
      if (email != null) 'email': email,
      if (billingAddressLine1 != null)
        'billing_address_line1': billingAddressLine1,
      if (billingAddressLine2 != null)
        'billing_address_line2': billingAddressLine2,
      if (billingCity != null) 'billing_city': billingCity,
      if (billingState != null) 'billing_state': billingState,
      if (billingStateCode != null) 'billing_state_code': billingStateCode,
      if (billingPinCode != null) 'billing_pin_code': billingPinCode,
      if (shippingSameAsBilling != null)
        'shipping_same_as_billing': shippingSameAsBilling,
      if (shippingAddressLine1 != null)
        'shipping_address_line1': shippingAddressLine1,
      if (shippingAddressLine2 != null)
        'shipping_address_line2': shippingAddressLine2,
      if (shippingCity != null) 'shipping_city': shippingCity,
      if (shippingState != null) 'shipping_state': shippingState,
      if (shippingStateCode != null) 'shipping_state_code': shippingStateCode,
      if (shippingPinCode != null) 'shipping_pin_code': shippingPinCode,
      if (gstRegistered != null) 'gst_registered': gstRegistered,
      if (gstin != null) 'gstin': gstin,
      if (pan != null) 'pan': pan,
      if (notes != null) 'notes': notes,
      if (isActive != null) 'is_active': isActive,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  PartiesCompanion copyWith({
    Value<int>? id,
    Value<String>? partyName,
    Value<String>? normalizedName,
    Value<String?>? contactPersonName,
    Value<String?>? normalizedContactName,
    Value<String?>? mobileNumber,
    Value<String?>? alternateMobileNumber,
    Value<String?>? email,
    Value<String?>? billingAddressLine1,
    Value<String?>? billingAddressLine2,
    Value<String?>? billingCity,
    Value<String?>? billingState,
    Value<String?>? billingStateCode,
    Value<String?>? billingPinCode,
    Value<bool>? shippingSameAsBilling,
    Value<String?>? shippingAddressLine1,
    Value<String?>? shippingAddressLine2,
    Value<String?>? shippingCity,
    Value<String?>? shippingState,
    Value<String?>? shippingStateCode,
    Value<String?>? shippingPinCode,
    Value<bool>? gstRegistered,
    Value<String?>? gstin,
    Value<String?>? pan,
    Value<String?>? notes,
    Value<bool>? isActive,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
  }) {
    return PartiesCompanion(
      id: id ?? this.id,
      partyName: partyName ?? this.partyName,
      normalizedName: normalizedName ?? this.normalizedName,
      contactPersonName: contactPersonName ?? this.contactPersonName,
      normalizedContactName:
          normalizedContactName ?? this.normalizedContactName,
      mobileNumber: mobileNumber ?? this.mobileNumber,
      alternateMobileNumber:
          alternateMobileNumber ?? this.alternateMobileNumber,
      email: email ?? this.email,
      billingAddressLine1: billingAddressLine1 ?? this.billingAddressLine1,
      billingAddressLine2: billingAddressLine2 ?? this.billingAddressLine2,
      billingCity: billingCity ?? this.billingCity,
      billingState: billingState ?? this.billingState,
      billingStateCode: billingStateCode ?? this.billingStateCode,
      billingPinCode: billingPinCode ?? this.billingPinCode,
      shippingSameAsBilling:
          shippingSameAsBilling ?? this.shippingSameAsBilling,
      shippingAddressLine1: shippingAddressLine1 ?? this.shippingAddressLine1,
      shippingAddressLine2: shippingAddressLine2 ?? this.shippingAddressLine2,
      shippingCity: shippingCity ?? this.shippingCity,
      shippingState: shippingState ?? this.shippingState,
      shippingStateCode: shippingStateCode ?? this.shippingStateCode,
      shippingPinCode: shippingPinCode ?? this.shippingPinCode,
      gstRegistered: gstRegistered ?? this.gstRegistered,
      gstin: gstin ?? this.gstin,
      pan: pan ?? this.pan,
      notes: notes ?? this.notes,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (partyName.present) {
      map['party_name'] = Variable<String>(partyName.value);
    }
    if (normalizedName.present) {
      map['normalized_name'] = Variable<String>(normalizedName.value);
    }
    if (contactPersonName.present) {
      map['contact_person_name'] = Variable<String>(contactPersonName.value);
    }
    if (normalizedContactName.present) {
      map['normalized_contact_name'] = Variable<String>(
        normalizedContactName.value,
      );
    }
    if (mobileNumber.present) {
      map['mobile_number'] = Variable<String>(mobileNumber.value);
    }
    if (alternateMobileNumber.present) {
      map['alternate_mobile_number'] = Variable<String>(
        alternateMobileNumber.value,
      );
    }
    if (email.present) {
      map['email'] = Variable<String>(email.value);
    }
    if (billingAddressLine1.present) {
      map['billing_address_line1'] = Variable<String>(
        billingAddressLine1.value,
      );
    }
    if (billingAddressLine2.present) {
      map['billing_address_line2'] = Variable<String>(
        billingAddressLine2.value,
      );
    }
    if (billingCity.present) {
      map['billing_city'] = Variable<String>(billingCity.value);
    }
    if (billingState.present) {
      map['billing_state'] = Variable<String>(billingState.value);
    }
    if (billingStateCode.present) {
      map['billing_state_code'] = Variable<String>(billingStateCode.value);
    }
    if (billingPinCode.present) {
      map['billing_pin_code'] = Variable<String>(billingPinCode.value);
    }
    if (shippingSameAsBilling.present) {
      map['shipping_same_as_billing'] = Variable<bool>(
        shippingSameAsBilling.value,
      );
    }
    if (shippingAddressLine1.present) {
      map['shipping_address_line1'] = Variable<String>(
        shippingAddressLine1.value,
      );
    }
    if (shippingAddressLine2.present) {
      map['shipping_address_line2'] = Variable<String>(
        shippingAddressLine2.value,
      );
    }
    if (shippingCity.present) {
      map['shipping_city'] = Variable<String>(shippingCity.value);
    }
    if (shippingState.present) {
      map['shipping_state'] = Variable<String>(shippingState.value);
    }
    if (shippingStateCode.present) {
      map['shipping_state_code'] = Variable<String>(shippingStateCode.value);
    }
    if (shippingPinCode.present) {
      map['shipping_pin_code'] = Variable<String>(shippingPinCode.value);
    }
    if (gstRegistered.present) {
      map['gst_registered'] = Variable<bool>(gstRegistered.value);
    }
    if (gstin.present) {
      map['gstin'] = Variable<String>(gstin.value);
    }
    if (pan.present) {
      map['pan'] = Variable<String>(pan.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (isActive.present) {
      map['is_active'] = Variable<bool>(isActive.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PartiesCompanion(')
          ..write('id: $id, ')
          ..write('partyName: $partyName, ')
          ..write('normalizedName: $normalizedName, ')
          ..write('contactPersonName: $contactPersonName, ')
          ..write('normalizedContactName: $normalizedContactName, ')
          ..write('mobileNumber: $mobileNumber, ')
          ..write('alternateMobileNumber: $alternateMobileNumber, ')
          ..write('email: $email, ')
          ..write('billingAddressLine1: $billingAddressLine1, ')
          ..write('billingAddressLine2: $billingAddressLine2, ')
          ..write('billingCity: $billingCity, ')
          ..write('billingState: $billingState, ')
          ..write('billingStateCode: $billingStateCode, ')
          ..write('billingPinCode: $billingPinCode, ')
          ..write('shippingSameAsBilling: $shippingSameAsBilling, ')
          ..write('shippingAddressLine1: $shippingAddressLine1, ')
          ..write('shippingAddressLine2: $shippingAddressLine2, ')
          ..write('shippingCity: $shippingCity, ')
          ..write('shippingState: $shippingState, ')
          ..write('shippingStateCode: $shippingStateCode, ')
          ..write('shippingPinCode: $shippingPinCode, ')
          ..write('gstRegistered: $gstRegistered, ')
          ..write('gstin: $gstin, ')
          ..write('pan: $pan, ')
          ..write('notes: $notes, ')
          ..write('isActive: $isActive, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

class $BrokersTable extends Brokers with TableInfo<$BrokersTable, BrokerRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $BrokersTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _brokerNameMeta = const VerificationMeta(
    'brokerName',
  );
  @override
  late final GeneratedColumn<String> brokerName = GeneratedColumn<String>(
    'broker_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _normalizedNameMeta = const VerificationMeta(
    'normalizedName',
  );
  @override
  late final GeneratedColumn<String> normalizedName = GeneratedColumn<String>(
    'normalized_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _contactPersonNameMeta = const VerificationMeta(
    'contactPersonName',
  );
  @override
  late final GeneratedColumn<String> contactPersonName =
      GeneratedColumn<String>(
        'contact_person_name',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _normalizedContactNameMeta =
      const VerificationMeta('normalizedContactName');
  @override
  late final GeneratedColumn<String> normalizedContactName =
      GeneratedColumn<String>(
        'normalized_contact_name',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _mobileNumberMeta = const VerificationMeta(
    'mobileNumber',
  );
  @override
  late final GeneratedColumn<String> mobileNumber = GeneratedColumn<String>(
    'mobile_number',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _alternateMobileNumberMeta =
      const VerificationMeta('alternateMobileNumber');
  @override
  late final GeneratedColumn<String> alternateMobileNumber =
      GeneratedColumn<String>(
        'alternate_mobile_number',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _emailMeta = const VerificationMeta('email');
  @override
  late final GeneratedColumn<String> email = GeneratedColumn<String>(
    'email',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _addressLine1Meta = const VerificationMeta(
    'addressLine1',
  );
  @override
  late final GeneratedColumn<String> addressLine1 = GeneratedColumn<String>(
    'address_line1',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _addressLine2Meta = const VerificationMeta(
    'addressLine2',
  );
  @override
  late final GeneratedColumn<String> addressLine2 = GeneratedColumn<String>(
    'address_line2',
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
  static const VerificationMeta _stateMeta = const VerificationMeta('state');
  @override
  late final GeneratedColumn<String> state = GeneratedColumn<String>(
    'state',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _pinCodeMeta = const VerificationMeta(
    'pinCode',
  );
  @override
  late final GeneratedColumn<String> pinCode = GeneratedColumn<String>(
    'pin_code',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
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
  static const VerificationMeta _isActiveMeta = const VerificationMeta(
    'isActive',
  );
  @override
  late final GeneratedColumn<bool> isActive = GeneratedColumn<bool>(
    'is_active',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_active" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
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
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    brokerName,
    normalizedName,
    contactPersonName,
    normalizedContactName,
    mobileNumber,
    alternateMobileNumber,
    email,
    addressLine1,
    addressLine2,
    city,
    state,
    pinCode,
    notes,
    isActive,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'brokers';
  @override
  VerificationContext validateIntegrity(
    Insertable<BrokerRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('broker_name')) {
      context.handle(
        _brokerNameMeta,
        brokerName.isAcceptableOrUnknown(data['broker_name']!, _brokerNameMeta),
      );
    } else if (isInserting) {
      context.missing(_brokerNameMeta);
    }
    if (data.containsKey('normalized_name')) {
      context.handle(
        _normalizedNameMeta,
        normalizedName.isAcceptableOrUnknown(
          data['normalized_name']!,
          _normalizedNameMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_normalizedNameMeta);
    }
    if (data.containsKey('contact_person_name')) {
      context.handle(
        _contactPersonNameMeta,
        contactPersonName.isAcceptableOrUnknown(
          data['contact_person_name']!,
          _contactPersonNameMeta,
        ),
      );
    }
    if (data.containsKey('normalized_contact_name')) {
      context.handle(
        _normalizedContactNameMeta,
        normalizedContactName.isAcceptableOrUnknown(
          data['normalized_contact_name']!,
          _normalizedContactNameMeta,
        ),
      );
    }
    if (data.containsKey('mobile_number')) {
      context.handle(
        _mobileNumberMeta,
        mobileNumber.isAcceptableOrUnknown(
          data['mobile_number']!,
          _mobileNumberMeta,
        ),
      );
    }
    if (data.containsKey('alternate_mobile_number')) {
      context.handle(
        _alternateMobileNumberMeta,
        alternateMobileNumber.isAcceptableOrUnknown(
          data['alternate_mobile_number']!,
          _alternateMobileNumberMeta,
        ),
      );
    }
    if (data.containsKey('email')) {
      context.handle(
        _emailMeta,
        email.isAcceptableOrUnknown(data['email']!, _emailMeta),
      );
    }
    if (data.containsKey('address_line1')) {
      context.handle(
        _addressLine1Meta,
        addressLine1.isAcceptableOrUnknown(
          data['address_line1']!,
          _addressLine1Meta,
        ),
      );
    }
    if (data.containsKey('address_line2')) {
      context.handle(
        _addressLine2Meta,
        addressLine2.isAcceptableOrUnknown(
          data['address_line2']!,
          _addressLine2Meta,
        ),
      );
    }
    if (data.containsKey('city')) {
      context.handle(
        _cityMeta,
        city.isAcceptableOrUnknown(data['city']!, _cityMeta),
      );
    }
    if (data.containsKey('state')) {
      context.handle(
        _stateMeta,
        state.isAcceptableOrUnknown(data['state']!, _stateMeta),
      );
    }
    if (data.containsKey('pin_code')) {
      context.handle(
        _pinCodeMeta,
        pinCode.isAcceptableOrUnknown(data['pin_code']!, _pinCodeMeta),
      );
    }
    if (data.containsKey('notes')) {
      context.handle(
        _notesMeta,
        notes.isAcceptableOrUnknown(data['notes']!, _notesMeta),
      );
    }
    if (data.containsKey('is_active')) {
      context.handle(
        _isActiveMeta,
        isActive.isAcceptableOrUnknown(data['is_active']!, _isActiveMeta),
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
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  BrokerRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return BrokerRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      brokerName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}broker_name'],
      )!,
      normalizedName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}normalized_name'],
      )!,
      contactPersonName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}contact_person_name'],
      ),
      normalizedContactName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}normalized_contact_name'],
      ),
      mobileNumber: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}mobile_number'],
      ),
      alternateMobileNumber: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}alternate_mobile_number'],
      ),
      email: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}email'],
      ),
      addressLine1: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}address_line1'],
      ),
      addressLine2: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}address_line2'],
      ),
      city: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}city'],
      ),
      state: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}state'],
      ),
      pinCode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}pin_code'],
      ),
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      ),
      isActive: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_active'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $BrokersTable createAlias(String alias) {
    return $BrokersTable(attachedDatabase, alias);
  }
}

class BrokerRow extends DataClass implements Insertable<BrokerRow> {
  final int id;
  final String brokerName;
  final String normalizedName;
  final String? contactPersonName;
  final String? normalizedContactName;
  final String? mobileNumber;
  final String? alternateMobileNumber;
  final String? email;
  final String? addressLine1;
  final String? addressLine2;
  final String? city;
  final String? state;
  final String? pinCode;
  final String? notes;
  final bool isActive;
  final DateTime createdAt;
  final DateTime updatedAt;
  const BrokerRow({
    required this.id,
    required this.brokerName,
    required this.normalizedName,
    this.contactPersonName,
    this.normalizedContactName,
    this.mobileNumber,
    this.alternateMobileNumber,
    this.email,
    this.addressLine1,
    this.addressLine2,
    this.city,
    this.state,
    this.pinCode,
    this.notes,
    required this.isActive,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['broker_name'] = Variable<String>(brokerName);
    map['normalized_name'] = Variable<String>(normalizedName);
    if (!nullToAbsent || contactPersonName != null) {
      map['contact_person_name'] = Variable<String>(contactPersonName);
    }
    if (!nullToAbsent || normalizedContactName != null) {
      map['normalized_contact_name'] = Variable<String>(normalizedContactName);
    }
    if (!nullToAbsent || mobileNumber != null) {
      map['mobile_number'] = Variable<String>(mobileNumber);
    }
    if (!nullToAbsent || alternateMobileNumber != null) {
      map['alternate_mobile_number'] = Variable<String>(alternateMobileNumber);
    }
    if (!nullToAbsent || email != null) {
      map['email'] = Variable<String>(email);
    }
    if (!nullToAbsent || addressLine1 != null) {
      map['address_line1'] = Variable<String>(addressLine1);
    }
    if (!nullToAbsent || addressLine2 != null) {
      map['address_line2'] = Variable<String>(addressLine2);
    }
    if (!nullToAbsent || city != null) {
      map['city'] = Variable<String>(city);
    }
    if (!nullToAbsent || state != null) {
      map['state'] = Variable<String>(state);
    }
    if (!nullToAbsent || pinCode != null) {
      map['pin_code'] = Variable<String>(pinCode);
    }
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    map['is_active'] = Variable<bool>(isActive);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  BrokersCompanion toCompanion(bool nullToAbsent) {
    return BrokersCompanion(
      id: Value(id),
      brokerName: Value(brokerName),
      normalizedName: Value(normalizedName),
      contactPersonName: contactPersonName == null && nullToAbsent
          ? const Value.absent()
          : Value(contactPersonName),
      normalizedContactName: normalizedContactName == null && nullToAbsent
          ? const Value.absent()
          : Value(normalizedContactName),
      mobileNumber: mobileNumber == null && nullToAbsent
          ? const Value.absent()
          : Value(mobileNumber),
      alternateMobileNumber: alternateMobileNumber == null && nullToAbsent
          ? const Value.absent()
          : Value(alternateMobileNumber),
      email: email == null && nullToAbsent
          ? const Value.absent()
          : Value(email),
      addressLine1: addressLine1 == null && nullToAbsent
          ? const Value.absent()
          : Value(addressLine1),
      addressLine2: addressLine2 == null && nullToAbsent
          ? const Value.absent()
          : Value(addressLine2),
      city: city == null && nullToAbsent ? const Value.absent() : Value(city),
      state: state == null && nullToAbsent
          ? const Value.absent()
          : Value(state),
      pinCode: pinCode == null && nullToAbsent
          ? const Value.absent()
          : Value(pinCode),
      notes: notes == null && nullToAbsent
          ? const Value.absent()
          : Value(notes),
      isActive: Value(isActive),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory BrokerRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return BrokerRow(
      id: serializer.fromJson<int>(json['id']),
      brokerName: serializer.fromJson<String>(json['brokerName']),
      normalizedName: serializer.fromJson<String>(json['normalizedName']),
      contactPersonName: serializer.fromJson<String?>(
        json['contactPersonName'],
      ),
      normalizedContactName: serializer.fromJson<String?>(
        json['normalizedContactName'],
      ),
      mobileNumber: serializer.fromJson<String?>(json['mobileNumber']),
      alternateMobileNumber: serializer.fromJson<String?>(
        json['alternateMobileNumber'],
      ),
      email: serializer.fromJson<String?>(json['email']),
      addressLine1: serializer.fromJson<String?>(json['addressLine1']),
      addressLine2: serializer.fromJson<String?>(json['addressLine2']),
      city: serializer.fromJson<String?>(json['city']),
      state: serializer.fromJson<String?>(json['state']),
      pinCode: serializer.fromJson<String?>(json['pinCode']),
      notes: serializer.fromJson<String?>(json['notes']),
      isActive: serializer.fromJson<bool>(json['isActive']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'brokerName': serializer.toJson<String>(brokerName),
      'normalizedName': serializer.toJson<String>(normalizedName),
      'contactPersonName': serializer.toJson<String?>(contactPersonName),
      'normalizedContactName': serializer.toJson<String?>(
        normalizedContactName,
      ),
      'mobileNumber': serializer.toJson<String?>(mobileNumber),
      'alternateMobileNumber': serializer.toJson<String?>(
        alternateMobileNumber,
      ),
      'email': serializer.toJson<String?>(email),
      'addressLine1': serializer.toJson<String?>(addressLine1),
      'addressLine2': serializer.toJson<String?>(addressLine2),
      'city': serializer.toJson<String?>(city),
      'state': serializer.toJson<String?>(state),
      'pinCode': serializer.toJson<String?>(pinCode),
      'notes': serializer.toJson<String?>(notes),
      'isActive': serializer.toJson<bool>(isActive),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  BrokerRow copyWith({
    int? id,
    String? brokerName,
    String? normalizedName,
    Value<String?> contactPersonName = const Value.absent(),
    Value<String?> normalizedContactName = const Value.absent(),
    Value<String?> mobileNumber = const Value.absent(),
    Value<String?> alternateMobileNumber = const Value.absent(),
    Value<String?> email = const Value.absent(),
    Value<String?> addressLine1 = const Value.absent(),
    Value<String?> addressLine2 = const Value.absent(),
    Value<String?> city = const Value.absent(),
    Value<String?> state = const Value.absent(),
    Value<String?> pinCode = const Value.absent(),
    Value<String?> notes = const Value.absent(),
    bool? isActive,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => BrokerRow(
    id: id ?? this.id,
    brokerName: brokerName ?? this.brokerName,
    normalizedName: normalizedName ?? this.normalizedName,
    contactPersonName: contactPersonName.present
        ? contactPersonName.value
        : this.contactPersonName,
    normalizedContactName: normalizedContactName.present
        ? normalizedContactName.value
        : this.normalizedContactName,
    mobileNumber: mobileNumber.present ? mobileNumber.value : this.mobileNumber,
    alternateMobileNumber: alternateMobileNumber.present
        ? alternateMobileNumber.value
        : this.alternateMobileNumber,
    email: email.present ? email.value : this.email,
    addressLine1: addressLine1.present ? addressLine1.value : this.addressLine1,
    addressLine2: addressLine2.present ? addressLine2.value : this.addressLine2,
    city: city.present ? city.value : this.city,
    state: state.present ? state.value : this.state,
    pinCode: pinCode.present ? pinCode.value : this.pinCode,
    notes: notes.present ? notes.value : this.notes,
    isActive: isActive ?? this.isActive,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  BrokerRow copyWithCompanion(BrokersCompanion data) {
    return BrokerRow(
      id: data.id.present ? data.id.value : this.id,
      brokerName: data.brokerName.present
          ? data.brokerName.value
          : this.brokerName,
      normalizedName: data.normalizedName.present
          ? data.normalizedName.value
          : this.normalizedName,
      contactPersonName: data.contactPersonName.present
          ? data.contactPersonName.value
          : this.contactPersonName,
      normalizedContactName: data.normalizedContactName.present
          ? data.normalizedContactName.value
          : this.normalizedContactName,
      mobileNumber: data.mobileNumber.present
          ? data.mobileNumber.value
          : this.mobileNumber,
      alternateMobileNumber: data.alternateMobileNumber.present
          ? data.alternateMobileNumber.value
          : this.alternateMobileNumber,
      email: data.email.present ? data.email.value : this.email,
      addressLine1: data.addressLine1.present
          ? data.addressLine1.value
          : this.addressLine1,
      addressLine2: data.addressLine2.present
          ? data.addressLine2.value
          : this.addressLine2,
      city: data.city.present ? data.city.value : this.city,
      state: data.state.present ? data.state.value : this.state,
      pinCode: data.pinCode.present ? data.pinCode.value : this.pinCode,
      notes: data.notes.present ? data.notes.value : this.notes,
      isActive: data.isActive.present ? data.isActive.value : this.isActive,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('BrokerRow(')
          ..write('id: $id, ')
          ..write('brokerName: $brokerName, ')
          ..write('normalizedName: $normalizedName, ')
          ..write('contactPersonName: $contactPersonName, ')
          ..write('normalizedContactName: $normalizedContactName, ')
          ..write('mobileNumber: $mobileNumber, ')
          ..write('alternateMobileNumber: $alternateMobileNumber, ')
          ..write('email: $email, ')
          ..write('addressLine1: $addressLine1, ')
          ..write('addressLine2: $addressLine2, ')
          ..write('city: $city, ')
          ..write('state: $state, ')
          ..write('pinCode: $pinCode, ')
          ..write('notes: $notes, ')
          ..write('isActive: $isActive, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    brokerName,
    normalizedName,
    contactPersonName,
    normalizedContactName,
    mobileNumber,
    alternateMobileNumber,
    email,
    addressLine1,
    addressLine2,
    city,
    state,
    pinCode,
    notes,
    isActive,
    createdAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is BrokerRow &&
          other.id == this.id &&
          other.brokerName == this.brokerName &&
          other.normalizedName == this.normalizedName &&
          other.contactPersonName == this.contactPersonName &&
          other.normalizedContactName == this.normalizedContactName &&
          other.mobileNumber == this.mobileNumber &&
          other.alternateMobileNumber == this.alternateMobileNumber &&
          other.email == this.email &&
          other.addressLine1 == this.addressLine1 &&
          other.addressLine2 == this.addressLine2 &&
          other.city == this.city &&
          other.state == this.state &&
          other.pinCode == this.pinCode &&
          other.notes == this.notes &&
          other.isActive == this.isActive &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class BrokersCompanion extends UpdateCompanion<BrokerRow> {
  final Value<int> id;
  final Value<String> brokerName;
  final Value<String> normalizedName;
  final Value<String?> contactPersonName;
  final Value<String?> normalizedContactName;
  final Value<String?> mobileNumber;
  final Value<String?> alternateMobileNumber;
  final Value<String?> email;
  final Value<String?> addressLine1;
  final Value<String?> addressLine2;
  final Value<String?> city;
  final Value<String?> state;
  final Value<String?> pinCode;
  final Value<String?> notes;
  final Value<bool> isActive;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  const BrokersCompanion({
    this.id = const Value.absent(),
    this.brokerName = const Value.absent(),
    this.normalizedName = const Value.absent(),
    this.contactPersonName = const Value.absent(),
    this.normalizedContactName = const Value.absent(),
    this.mobileNumber = const Value.absent(),
    this.alternateMobileNumber = const Value.absent(),
    this.email = const Value.absent(),
    this.addressLine1 = const Value.absent(),
    this.addressLine2 = const Value.absent(),
    this.city = const Value.absent(),
    this.state = const Value.absent(),
    this.pinCode = const Value.absent(),
    this.notes = const Value.absent(),
    this.isActive = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  BrokersCompanion.insert({
    this.id = const Value.absent(),
    required String brokerName,
    required String normalizedName,
    this.contactPersonName = const Value.absent(),
    this.normalizedContactName = const Value.absent(),
    this.mobileNumber = const Value.absent(),
    this.alternateMobileNumber = const Value.absent(),
    this.email = const Value.absent(),
    this.addressLine1 = const Value.absent(),
    this.addressLine2 = const Value.absent(),
    this.city = const Value.absent(),
    this.state = const Value.absent(),
    this.pinCode = const Value.absent(),
    this.notes = const Value.absent(),
    this.isActive = const Value.absent(),
    required DateTime createdAt,
    required DateTime updatedAt,
  }) : brokerName = Value(brokerName),
       normalizedName = Value(normalizedName),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<BrokerRow> custom({
    Expression<int>? id,
    Expression<String>? brokerName,
    Expression<String>? normalizedName,
    Expression<String>? contactPersonName,
    Expression<String>? normalizedContactName,
    Expression<String>? mobileNumber,
    Expression<String>? alternateMobileNumber,
    Expression<String>? email,
    Expression<String>? addressLine1,
    Expression<String>? addressLine2,
    Expression<String>? city,
    Expression<String>? state,
    Expression<String>? pinCode,
    Expression<String>? notes,
    Expression<bool>? isActive,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (brokerName != null) 'broker_name': brokerName,
      if (normalizedName != null) 'normalized_name': normalizedName,
      if (contactPersonName != null) 'contact_person_name': contactPersonName,
      if (normalizedContactName != null)
        'normalized_contact_name': normalizedContactName,
      if (mobileNumber != null) 'mobile_number': mobileNumber,
      if (alternateMobileNumber != null)
        'alternate_mobile_number': alternateMobileNumber,
      if (email != null) 'email': email,
      if (addressLine1 != null) 'address_line1': addressLine1,
      if (addressLine2 != null) 'address_line2': addressLine2,
      if (city != null) 'city': city,
      if (state != null) 'state': state,
      if (pinCode != null) 'pin_code': pinCode,
      if (notes != null) 'notes': notes,
      if (isActive != null) 'is_active': isActive,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  BrokersCompanion copyWith({
    Value<int>? id,
    Value<String>? brokerName,
    Value<String>? normalizedName,
    Value<String?>? contactPersonName,
    Value<String?>? normalizedContactName,
    Value<String?>? mobileNumber,
    Value<String?>? alternateMobileNumber,
    Value<String?>? email,
    Value<String?>? addressLine1,
    Value<String?>? addressLine2,
    Value<String?>? city,
    Value<String?>? state,
    Value<String?>? pinCode,
    Value<String?>? notes,
    Value<bool>? isActive,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
  }) {
    return BrokersCompanion(
      id: id ?? this.id,
      brokerName: brokerName ?? this.brokerName,
      normalizedName: normalizedName ?? this.normalizedName,
      contactPersonName: contactPersonName ?? this.contactPersonName,
      normalizedContactName:
          normalizedContactName ?? this.normalizedContactName,
      mobileNumber: mobileNumber ?? this.mobileNumber,
      alternateMobileNumber:
          alternateMobileNumber ?? this.alternateMobileNumber,
      email: email ?? this.email,
      addressLine1: addressLine1 ?? this.addressLine1,
      addressLine2: addressLine2 ?? this.addressLine2,
      city: city ?? this.city,
      state: state ?? this.state,
      pinCode: pinCode ?? this.pinCode,
      notes: notes ?? this.notes,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (brokerName.present) {
      map['broker_name'] = Variable<String>(brokerName.value);
    }
    if (normalizedName.present) {
      map['normalized_name'] = Variable<String>(normalizedName.value);
    }
    if (contactPersonName.present) {
      map['contact_person_name'] = Variable<String>(contactPersonName.value);
    }
    if (normalizedContactName.present) {
      map['normalized_contact_name'] = Variable<String>(
        normalizedContactName.value,
      );
    }
    if (mobileNumber.present) {
      map['mobile_number'] = Variable<String>(mobileNumber.value);
    }
    if (alternateMobileNumber.present) {
      map['alternate_mobile_number'] = Variable<String>(
        alternateMobileNumber.value,
      );
    }
    if (email.present) {
      map['email'] = Variable<String>(email.value);
    }
    if (addressLine1.present) {
      map['address_line1'] = Variable<String>(addressLine1.value);
    }
    if (addressLine2.present) {
      map['address_line2'] = Variable<String>(addressLine2.value);
    }
    if (city.present) {
      map['city'] = Variable<String>(city.value);
    }
    if (state.present) {
      map['state'] = Variable<String>(state.value);
    }
    if (pinCode.present) {
      map['pin_code'] = Variable<String>(pinCode.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (isActive.present) {
      map['is_active'] = Variable<bool>(isActive.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('BrokersCompanion(')
          ..write('id: $id, ')
          ..write('brokerName: $brokerName, ')
          ..write('normalizedName: $normalizedName, ')
          ..write('contactPersonName: $contactPersonName, ')
          ..write('normalizedContactName: $normalizedContactName, ')
          ..write('mobileNumber: $mobileNumber, ')
          ..write('alternateMobileNumber: $alternateMobileNumber, ')
          ..write('email: $email, ')
          ..write('addressLine1: $addressLine1, ')
          ..write('addressLine2: $addressLine2, ')
          ..write('city: $city, ')
          ..write('state: $state, ')
          ..write('pinCode: $pinCode, ')
          ..write('notes: $notes, ')
          ..write('isActive: $isActive, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

class $QualitiesTable extends Qualities
    with TableInfo<$QualitiesTable, QualityRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $QualitiesTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _qualityNameMeta = const VerificationMeta(
    'qualityName',
  );
  @override
  late final GeneratedColumn<String> qualityName = GeneratedColumn<String>(
    'quality_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _normalizedNameMeta = const VerificationMeta(
    'normalizedName',
  );
  @override
  late final GeneratedColumn<String> normalizedName = GeneratedColumn<String>(
    'normalized_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _hsnSacMeta = const VerificationMeta('hsnSac');
  @override
  late final GeneratedColumn<String> hsnSac = GeneratedColumn<String>(
    'hsn_sac',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _unitMeta = const VerificationMeta('unit');
  @override
  late final GeneratedColumn<String> unit = GeneratedColumn<String>(
    'unit',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _gstRateBasisPointsMeta =
      const VerificationMeta('gstRateBasisPoints');
  @override
  late final GeneratedColumn<int> gstRateBasisPoints = GeneratedColumn<int>(
    'gst_rate_basis_points',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _isActiveMeta = const VerificationMeta(
    'isActive',
  );
  @override
  late final GeneratedColumn<bool> isActive = GeneratedColumn<bool>(
    'is_active',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_active" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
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
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    qualityName,
    normalizedName,
    hsnSac,
    unit,
    gstRateBasisPoints,
    isActive,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'qualities';
  @override
  VerificationContext validateIntegrity(
    Insertable<QualityRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('quality_name')) {
      context.handle(
        _qualityNameMeta,
        qualityName.isAcceptableOrUnknown(
          data['quality_name']!,
          _qualityNameMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_qualityNameMeta);
    }
    if (data.containsKey('normalized_name')) {
      context.handle(
        _normalizedNameMeta,
        normalizedName.isAcceptableOrUnknown(
          data['normalized_name']!,
          _normalizedNameMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_normalizedNameMeta);
    }
    if (data.containsKey('hsn_sac')) {
      context.handle(
        _hsnSacMeta,
        hsnSac.isAcceptableOrUnknown(data['hsn_sac']!, _hsnSacMeta),
      );
    } else if (isInserting) {
      context.missing(_hsnSacMeta);
    }
    if (data.containsKey('unit')) {
      context.handle(
        _unitMeta,
        unit.isAcceptableOrUnknown(data['unit']!, _unitMeta),
      );
    } else if (isInserting) {
      context.missing(_unitMeta);
    }
    if (data.containsKey('gst_rate_basis_points')) {
      context.handle(
        _gstRateBasisPointsMeta,
        gstRateBasisPoints.isAcceptableOrUnknown(
          data['gst_rate_basis_points']!,
          _gstRateBasisPointsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_gstRateBasisPointsMeta);
    }
    if (data.containsKey('is_active')) {
      context.handle(
        _isActiveMeta,
        isActive.isAcceptableOrUnknown(data['is_active']!, _isActiveMeta),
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
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  QualityRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return QualityRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      qualityName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}quality_name'],
      )!,
      normalizedName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}normalized_name'],
      )!,
      hsnSac: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}hsn_sac'],
      )!,
      unit: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}unit'],
      )!,
      gstRateBasisPoints: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}gst_rate_basis_points'],
      )!,
      isActive: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_active'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $QualitiesTable createAlias(String alias) {
    return $QualitiesTable(attachedDatabase, alias);
  }
}

class QualityRow extends DataClass implements Insertable<QualityRow> {
  final int id;
  final String qualityName;
  final String normalizedName;
  final String hsnSac;
  final String unit;
  final int gstRateBasisPoints;
  final bool isActive;
  final DateTime createdAt;
  final DateTime updatedAt;
  const QualityRow({
    required this.id,
    required this.qualityName,
    required this.normalizedName,
    required this.hsnSac,
    required this.unit,
    required this.gstRateBasisPoints,
    required this.isActive,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['quality_name'] = Variable<String>(qualityName);
    map['normalized_name'] = Variable<String>(normalizedName);
    map['hsn_sac'] = Variable<String>(hsnSac);
    map['unit'] = Variable<String>(unit);
    map['gst_rate_basis_points'] = Variable<int>(gstRateBasisPoints);
    map['is_active'] = Variable<bool>(isActive);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  QualitiesCompanion toCompanion(bool nullToAbsent) {
    return QualitiesCompanion(
      id: Value(id),
      qualityName: Value(qualityName),
      normalizedName: Value(normalizedName),
      hsnSac: Value(hsnSac),
      unit: Value(unit),
      gstRateBasisPoints: Value(gstRateBasisPoints),
      isActive: Value(isActive),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory QualityRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return QualityRow(
      id: serializer.fromJson<int>(json['id']),
      qualityName: serializer.fromJson<String>(json['qualityName']),
      normalizedName: serializer.fromJson<String>(json['normalizedName']),
      hsnSac: serializer.fromJson<String>(json['hsnSac']),
      unit: serializer.fromJson<String>(json['unit']),
      gstRateBasisPoints: serializer.fromJson<int>(json['gstRateBasisPoints']),
      isActive: serializer.fromJson<bool>(json['isActive']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'qualityName': serializer.toJson<String>(qualityName),
      'normalizedName': serializer.toJson<String>(normalizedName),
      'hsnSac': serializer.toJson<String>(hsnSac),
      'unit': serializer.toJson<String>(unit),
      'gstRateBasisPoints': serializer.toJson<int>(gstRateBasisPoints),
      'isActive': serializer.toJson<bool>(isActive),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  QualityRow copyWith({
    int? id,
    String? qualityName,
    String? normalizedName,
    String? hsnSac,
    String? unit,
    int? gstRateBasisPoints,
    bool? isActive,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => QualityRow(
    id: id ?? this.id,
    qualityName: qualityName ?? this.qualityName,
    normalizedName: normalizedName ?? this.normalizedName,
    hsnSac: hsnSac ?? this.hsnSac,
    unit: unit ?? this.unit,
    gstRateBasisPoints: gstRateBasisPoints ?? this.gstRateBasisPoints,
    isActive: isActive ?? this.isActive,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  QualityRow copyWithCompanion(QualitiesCompanion data) {
    return QualityRow(
      id: data.id.present ? data.id.value : this.id,
      qualityName: data.qualityName.present
          ? data.qualityName.value
          : this.qualityName,
      normalizedName: data.normalizedName.present
          ? data.normalizedName.value
          : this.normalizedName,
      hsnSac: data.hsnSac.present ? data.hsnSac.value : this.hsnSac,
      unit: data.unit.present ? data.unit.value : this.unit,
      gstRateBasisPoints: data.gstRateBasisPoints.present
          ? data.gstRateBasisPoints.value
          : this.gstRateBasisPoints,
      isActive: data.isActive.present ? data.isActive.value : this.isActive,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('QualityRow(')
          ..write('id: $id, ')
          ..write('qualityName: $qualityName, ')
          ..write('normalizedName: $normalizedName, ')
          ..write('hsnSac: $hsnSac, ')
          ..write('unit: $unit, ')
          ..write('gstRateBasisPoints: $gstRateBasisPoints, ')
          ..write('isActive: $isActive, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    qualityName,
    normalizedName,
    hsnSac,
    unit,
    gstRateBasisPoints,
    isActive,
    createdAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is QualityRow &&
          other.id == this.id &&
          other.qualityName == this.qualityName &&
          other.normalizedName == this.normalizedName &&
          other.hsnSac == this.hsnSac &&
          other.unit == this.unit &&
          other.gstRateBasisPoints == this.gstRateBasisPoints &&
          other.isActive == this.isActive &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class QualitiesCompanion extends UpdateCompanion<QualityRow> {
  final Value<int> id;
  final Value<String> qualityName;
  final Value<String> normalizedName;
  final Value<String> hsnSac;
  final Value<String> unit;
  final Value<int> gstRateBasisPoints;
  final Value<bool> isActive;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  const QualitiesCompanion({
    this.id = const Value.absent(),
    this.qualityName = const Value.absent(),
    this.normalizedName = const Value.absent(),
    this.hsnSac = const Value.absent(),
    this.unit = const Value.absent(),
    this.gstRateBasisPoints = const Value.absent(),
    this.isActive = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  QualitiesCompanion.insert({
    this.id = const Value.absent(),
    required String qualityName,
    required String normalizedName,
    required String hsnSac,
    required String unit,
    required int gstRateBasisPoints,
    this.isActive = const Value.absent(),
    required DateTime createdAt,
    required DateTime updatedAt,
  }) : qualityName = Value(qualityName),
       normalizedName = Value(normalizedName),
       hsnSac = Value(hsnSac),
       unit = Value(unit),
       gstRateBasisPoints = Value(gstRateBasisPoints),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<QualityRow> custom({
    Expression<int>? id,
    Expression<String>? qualityName,
    Expression<String>? normalizedName,
    Expression<String>? hsnSac,
    Expression<String>? unit,
    Expression<int>? gstRateBasisPoints,
    Expression<bool>? isActive,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (qualityName != null) 'quality_name': qualityName,
      if (normalizedName != null) 'normalized_name': normalizedName,
      if (hsnSac != null) 'hsn_sac': hsnSac,
      if (unit != null) 'unit': unit,
      if (gstRateBasisPoints != null)
        'gst_rate_basis_points': gstRateBasisPoints,
      if (isActive != null) 'is_active': isActive,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  QualitiesCompanion copyWith({
    Value<int>? id,
    Value<String>? qualityName,
    Value<String>? normalizedName,
    Value<String>? hsnSac,
    Value<String>? unit,
    Value<int>? gstRateBasisPoints,
    Value<bool>? isActive,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
  }) {
    return QualitiesCompanion(
      id: id ?? this.id,
      qualityName: qualityName ?? this.qualityName,
      normalizedName: normalizedName ?? this.normalizedName,
      hsnSac: hsnSac ?? this.hsnSac,
      unit: unit ?? this.unit,
      gstRateBasisPoints: gstRateBasisPoints ?? this.gstRateBasisPoints,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (qualityName.present) {
      map['quality_name'] = Variable<String>(qualityName.value);
    }
    if (normalizedName.present) {
      map['normalized_name'] = Variable<String>(normalizedName.value);
    }
    if (hsnSac.present) {
      map['hsn_sac'] = Variable<String>(hsnSac.value);
    }
    if (unit.present) {
      map['unit'] = Variable<String>(unit.value);
    }
    if (gstRateBasisPoints.present) {
      map['gst_rate_basis_points'] = Variable<int>(gstRateBasisPoints.value);
    }
    if (isActive.present) {
      map['is_active'] = Variable<bool>(isActive.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('QualitiesCompanion(')
          ..write('id: $id, ')
          ..write('qualityName: $qualityName, ')
          ..write('normalizedName: $normalizedName, ')
          ..write('hsnSac: $hsnSac, ')
          ..write('unit: $unit, ')
          ..write('gstRateBasisPoints: $gstRateBasisPoints, ')
          ..write('isActive: $isActive, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

class $FinancialYearDocumentSequencesTable
    extends FinancialYearDocumentSequences
    with
        TableInfo<
          $FinancialYearDocumentSequencesTable,
          FinancialYearDocumentSequence
        > {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $FinancialYearDocumentSequencesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _financialYearMeta = const VerificationMeta(
    'financialYear',
  );
  @override
  late final GeneratedColumn<String> financialYear = GeneratedColumn<String>(
    'financial_year',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nextNumberMeta = const VerificationMeta(
    'nextNumber',
  );
  @override
  late final GeneratedColumn<int> nextNumber = GeneratedColumn<int>(
    'next_number',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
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
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [financialYear, nextNumber, updatedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'financial_year_document_sequences';
  @override
  VerificationContext validateIntegrity(
    Insertable<FinancialYearDocumentSequence> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('financial_year')) {
      context.handle(
        _financialYearMeta,
        financialYear.isAcceptableOrUnknown(
          data['financial_year']!,
          _financialYearMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_financialYearMeta);
    }
    if (data.containsKey('next_number')) {
      context.handle(
        _nextNumberMeta,
        nextNumber.isAcceptableOrUnknown(data['next_number']!, _nextNumberMeta),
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
  Set<GeneratedColumn> get $primaryKey => {financialYear};
  @override
  FinancialYearDocumentSequence map(
    Map<String, dynamic> data, {
    String? tablePrefix,
  }) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return FinancialYearDocumentSequence(
      financialYear: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}financial_year'],
      )!,
      nextNumber: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}next_number'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $FinancialYearDocumentSequencesTable createAlias(String alias) {
    return $FinancialYearDocumentSequencesTable(attachedDatabase, alias);
  }
}

class FinancialYearDocumentSequence extends DataClass
    implements Insertable<FinancialYearDocumentSequence> {
  final String financialYear;
  final int nextNumber;
  final DateTime updatedAt;
  const FinancialYearDocumentSequence({
    required this.financialYear,
    required this.nextNumber,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['financial_year'] = Variable<String>(financialYear);
    map['next_number'] = Variable<int>(nextNumber);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  FinancialYearDocumentSequencesCompanion toCompanion(bool nullToAbsent) {
    return FinancialYearDocumentSequencesCompanion(
      financialYear: Value(financialYear),
      nextNumber: Value(nextNumber),
      updatedAt: Value(updatedAt),
    );
  }

  factory FinancialYearDocumentSequence.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return FinancialYearDocumentSequence(
      financialYear: serializer.fromJson<String>(json['financialYear']),
      nextNumber: serializer.fromJson<int>(json['nextNumber']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'financialYear': serializer.toJson<String>(financialYear),
      'nextNumber': serializer.toJson<int>(nextNumber),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  FinancialYearDocumentSequence copyWith({
    String? financialYear,
    int? nextNumber,
    DateTime? updatedAt,
  }) => FinancialYearDocumentSequence(
    financialYear: financialYear ?? this.financialYear,
    nextNumber: nextNumber ?? this.nextNumber,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  FinancialYearDocumentSequence copyWithCompanion(
    FinancialYearDocumentSequencesCompanion data,
  ) {
    return FinancialYearDocumentSequence(
      financialYear: data.financialYear.present
          ? data.financialYear.value
          : this.financialYear,
      nextNumber: data.nextNumber.present
          ? data.nextNumber.value
          : this.nextNumber,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('FinancialYearDocumentSequence(')
          ..write('financialYear: $financialYear, ')
          ..write('nextNumber: $nextNumber, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(financialYear, nextNumber, updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is FinancialYearDocumentSequence &&
          other.financialYear == this.financialYear &&
          other.nextNumber == this.nextNumber &&
          other.updatedAt == this.updatedAt);
}

class FinancialYearDocumentSequencesCompanion
    extends UpdateCompanion<FinancialYearDocumentSequence> {
  final Value<String> financialYear;
  final Value<int> nextNumber;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const FinancialYearDocumentSequencesCompanion({
    this.financialYear = const Value.absent(),
    this.nextNumber = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  FinancialYearDocumentSequencesCompanion.insert({
    required String financialYear,
    this.nextNumber = const Value.absent(),
    required DateTime updatedAt,
    this.rowid = const Value.absent(),
  }) : financialYear = Value(financialYear),
       updatedAt = Value(updatedAt);
  static Insertable<FinancialYearDocumentSequence> custom({
    Expression<String>? financialYear,
    Expression<int>? nextNumber,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (financialYear != null) 'financial_year': financialYear,
      if (nextNumber != null) 'next_number': nextNumber,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  FinancialYearDocumentSequencesCompanion copyWith({
    Value<String>? financialYear,
    Value<int>? nextNumber,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return FinancialYearDocumentSequencesCompanion(
      financialYear: financialYear ?? this.financialYear,
      nextNumber: nextNumber ?? this.nextNumber,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (financialYear.present) {
      map['financial_year'] = Variable<String>(financialYear.value);
    }
    if (nextNumber.present) {
      map['next_number'] = Variable<int>(nextNumber.value);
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
    return (StringBuffer('FinancialYearDocumentSequencesCompanion(')
          ..write('financialYear: $financialYear, ')
          ..write('nextNumber: $nextNumber, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ChallansTable extends Challans
    with TableInfo<$ChallansTable, ChallanRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ChallansTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _clientSaveTokenMeta = const VerificationMeta(
    'clientSaveToken',
  );
  @override
  late final GeneratedColumn<String> clientSaveToken = GeneratedColumn<String>(
    'client_save_token',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _financialYearMeta = const VerificationMeta(
    'financialYear',
  );
  @override
  late final GeneratedColumn<String> financialYear = GeneratedColumn<String>(
    'financial_year',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _documentNumberMeta = const VerificationMeta(
    'documentNumber',
  );
  @override
  late final GeneratedColumn<int> documentNumber = GeneratedColumn<int>(
    'document_number',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _challanDateMeta = const VerificationMeta(
    'challanDate',
  );
  @override
  late final GeneratedColumn<DateTime> challanDate = GeneratedColumn<DateTime>(
    'challan_date',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _currentRevisionMeta = const VerificationMeta(
    'currentRevision',
  );
  @override
  late final GeneratedColumn<int> currentRevision = GeneratedColumn<int>(
    'current_revision',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _companyProfileVersionIdMeta =
      const VerificationMeta('companyProfileVersionId');
  @override
  late final GeneratedColumn<int> companyProfileVersionId =
      GeneratedColumn<int>(
        'company_profile_version_id',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _companySnapshotJsonMeta =
      const VerificationMeta('companySnapshotJson');
  @override
  late final GeneratedColumn<String> companySnapshotJson =
      GeneratedColumn<String>(
        'company_snapshot_json',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _partyIdMeta = const VerificationMeta(
    'partyId',
  );
  @override
  late final GeneratedColumn<int> partyId = GeneratedColumn<int>(
    'party_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES parties (id) ON DELETE SET NULL',
    ),
  );
  static const VerificationMeta _normalizedPartyNameMeta =
      const VerificationMeta('normalizedPartyName');
  @override
  late final GeneratedColumn<String> normalizedPartyName =
      GeneratedColumn<String>(
        'normalized_party_name',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _partySnapshotJsonMeta = const VerificationMeta(
    'partySnapshotJson',
  );
  @override
  late final GeneratedColumn<String> partySnapshotJson =
      GeneratedColumn<String>(
        'party_snapshot_json',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _brokerIdMeta = const VerificationMeta(
    'brokerId',
  );
  @override
  late final GeneratedColumn<int> brokerId = GeneratedColumn<int>(
    'broker_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES brokers (id) ON DELETE SET NULL',
    ),
  );
  static const VerificationMeta _brokerNameSnapshotMeta =
      const VerificationMeta('brokerNameSnapshot');
  @override
  late final GeneratedColumn<String> brokerNameSnapshot =
      GeneratedColumn<String>(
        'broker_name_snapshot',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _qualityIdMeta = const VerificationMeta(
    'qualityId',
  );
  @override
  late final GeneratedColumn<int> qualityId = GeneratedColumn<int>(
    'quality_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES qualities (id) ON DELETE SET NULL',
    ),
  );
  static const VerificationMeta _qualitySnapshotJsonMeta =
      const VerificationMeta('qualitySnapshotJson');
  @override
  late final GeneratedColumn<String> qualitySnapshotJson =
      GeneratedColumn<String>(
        'quality_snapshot_json',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _declarationMeta = const VerificationMeta(
    'declaration',
  );
  @override
  late final GeneratedColumn<String> declaration = GeneratedColumn<String>(
    'declaration',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(defaultChallanDeclaration),
  );
  static const VerificationMeta _remarksMeta = const VerificationMeta(
    'remarks',
  );
  @override
  late final GeneratedColumn<String> remarks = GeneratedColumn<String>(
    'remarks',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _totalTakaMeta = const VerificationMeta(
    'totalTaka',
  );
  @override
  late final GeneratedColumn<int> totalTaka = GeneratedColumn<int>(
    'total_taka',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _totalMetresHundredthsMeta =
      const VerificationMeta('totalMetresHundredths');
  @override
  late final GeneratedColumn<int> totalMetresHundredths = GeneratedColumn<int>(
    'total_metres_hundredths',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _cancellationReasonMeta =
      const VerificationMeta('cancellationReason');
  @override
  late final GeneratedColumn<String> cancellationReason =
      GeneratedColumn<String>(
        'cancellation_reason',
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
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    clientSaveToken,
    financialYear,
    documentNumber,
    challanDate,
    status,
    currentRevision,
    companyProfileVersionId,
    companySnapshotJson,
    partyId,
    normalizedPartyName,
    partySnapshotJson,
    brokerId,
    brokerNameSnapshot,
    qualityId,
    qualitySnapshotJson,
    declaration,
    remarks,
    totalTaka,
    totalMetresHundredths,
    cancellationReason,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'challans';
  @override
  VerificationContext validateIntegrity(
    Insertable<ChallanRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('client_save_token')) {
      context.handle(
        _clientSaveTokenMeta,
        clientSaveToken.isAcceptableOrUnknown(
          data['client_save_token']!,
          _clientSaveTokenMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_clientSaveTokenMeta);
    }
    if (data.containsKey('financial_year')) {
      context.handle(
        _financialYearMeta,
        financialYear.isAcceptableOrUnknown(
          data['financial_year']!,
          _financialYearMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_financialYearMeta);
    }
    if (data.containsKey('document_number')) {
      context.handle(
        _documentNumberMeta,
        documentNumber.isAcceptableOrUnknown(
          data['document_number']!,
          _documentNumberMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_documentNumberMeta);
    }
    if (data.containsKey('challan_date')) {
      context.handle(
        _challanDateMeta,
        challanDate.isAcceptableOrUnknown(
          data['challan_date']!,
          _challanDateMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_challanDateMeta);
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    } else if (isInserting) {
      context.missing(_statusMeta);
    }
    if (data.containsKey('current_revision')) {
      context.handle(
        _currentRevisionMeta,
        currentRevision.isAcceptableOrUnknown(
          data['current_revision']!,
          _currentRevisionMeta,
        ),
      );
    }
    if (data.containsKey('company_profile_version_id')) {
      context.handle(
        _companyProfileVersionIdMeta,
        companyProfileVersionId.isAcceptableOrUnknown(
          data['company_profile_version_id']!,
          _companyProfileVersionIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_companyProfileVersionIdMeta);
    }
    if (data.containsKey('company_snapshot_json')) {
      context.handle(
        _companySnapshotJsonMeta,
        companySnapshotJson.isAcceptableOrUnknown(
          data['company_snapshot_json']!,
          _companySnapshotJsonMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_companySnapshotJsonMeta);
    }
    if (data.containsKey('party_id')) {
      context.handle(
        _partyIdMeta,
        partyId.isAcceptableOrUnknown(data['party_id']!, _partyIdMeta),
      );
    }
    if (data.containsKey('normalized_party_name')) {
      context.handle(
        _normalizedPartyNameMeta,
        normalizedPartyName.isAcceptableOrUnknown(
          data['normalized_party_name']!,
          _normalizedPartyNameMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_normalizedPartyNameMeta);
    }
    if (data.containsKey('party_snapshot_json')) {
      context.handle(
        _partySnapshotJsonMeta,
        partySnapshotJson.isAcceptableOrUnknown(
          data['party_snapshot_json']!,
          _partySnapshotJsonMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_partySnapshotJsonMeta);
    }
    if (data.containsKey('broker_id')) {
      context.handle(
        _brokerIdMeta,
        brokerId.isAcceptableOrUnknown(data['broker_id']!, _brokerIdMeta),
      );
    }
    if (data.containsKey('broker_name_snapshot')) {
      context.handle(
        _brokerNameSnapshotMeta,
        brokerNameSnapshot.isAcceptableOrUnknown(
          data['broker_name_snapshot']!,
          _brokerNameSnapshotMeta,
        ),
      );
    }
    if (data.containsKey('quality_id')) {
      context.handle(
        _qualityIdMeta,
        qualityId.isAcceptableOrUnknown(data['quality_id']!, _qualityIdMeta),
      );
    }
    if (data.containsKey('quality_snapshot_json')) {
      context.handle(
        _qualitySnapshotJsonMeta,
        qualitySnapshotJson.isAcceptableOrUnknown(
          data['quality_snapshot_json']!,
          _qualitySnapshotJsonMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_qualitySnapshotJsonMeta);
    }
    if (data.containsKey('declaration')) {
      context.handle(
        _declarationMeta,
        declaration.isAcceptableOrUnknown(
          data['declaration']!,
          _declarationMeta,
        ),
      );
    }
    if (data.containsKey('remarks')) {
      context.handle(
        _remarksMeta,
        remarks.isAcceptableOrUnknown(data['remarks']!, _remarksMeta),
      );
    }
    if (data.containsKey('total_taka')) {
      context.handle(
        _totalTakaMeta,
        totalTaka.isAcceptableOrUnknown(data['total_taka']!, _totalTakaMeta),
      );
    } else if (isInserting) {
      context.missing(_totalTakaMeta);
    }
    if (data.containsKey('total_metres_hundredths')) {
      context.handle(
        _totalMetresHundredthsMeta,
        totalMetresHundredths.isAcceptableOrUnknown(
          data['total_metres_hundredths']!,
          _totalMetresHundredthsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_totalMetresHundredthsMeta);
    }
    if (data.containsKey('cancellation_reason')) {
      context.handle(
        _cancellationReasonMeta,
        cancellationReason.isAcceptableOrUnknown(
          data['cancellation_reason']!,
          _cancellationReasonMeta,
        ),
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
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {financialYear, documentNumber},
  ];
  @override
  ChallanRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ChallanRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      clientSaveToken: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}client_save_token'],
      )!,
      financialYear: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}financial_year'],
      )!,
      documentNumber: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}document_number'],
      )!,
      challanDate: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}challan_date'],
      )!,
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      currentRevision: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}current_revision'],
      )!,
      companyProfileVersionId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}company_profile_version_id'],
      )!,
      companySnapshotJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}company_snapshot_json'],
      )!,
      partyId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}party_id'],
      ),
      normalizedPartyName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}normalized_party_name'],
      )!,
      partySnapshotJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}party_snapshot_json'],
      )!,
      brokerId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}broker_id'],
      ),
      brokerNameSnapshot: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}broker_name_snapshot'],
      ),
      qualityId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}quality_id'],
      ),
      qualitySnapshotJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}quality_snapshot_json'],
      )!,
      declaration: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}declaration'],
      )!,
      remarks: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}remarks'],
      ),
      totalTaka: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}total_taka'],
      )!,
      totalMetresHundredths: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}total_metres_hundredths'],
      )!,
      cancellationReason: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}cancellation_reason'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $ChallansTable createAlias(String alias) {
    return $ChallansTable(attachedDatabase, alias);
  }
}

class ChallanRow extends DataClass implements Insertable<ChallanRow> {
  final int id;
  final String clientSaveToken;
  final String financialYear;
  final int documentNumber;
  final DateTime challanDate;
  final String status;
  final int currentRevision;
  final int companyProfileVersionId;
  final String companySnapshotJson;
  final int? partyId;
  final String normalizedPartyName;
  final String partySnapshotJson;
  final int? brokerId;
  final String? brokerNameSnapshot;
  final int? qualityId;
  final String qualitySnapshotJson;
  final String declaration;
  final String? remarks;
  final int totalTaka;
  final int totalMetresHundredths;
  final String? cancellationReason;
  final DateTime createdAt;
  final DateTime updatedAt;
  const ChallanRow({
    required this.id,
    required this.clientSaveToken,
    required this.financialYear,
    required this.documentNumber,
    required this.challanDate,
    required this.status,
    required this.currentRevision,
    required this.companyProfileVersionId,
    required this.companySnapshotJson,
    this.partyId,
    required this.normalizedPartyName,
    required this.partySnapshotJson,
    this.brokerId,
    this.brokerNameSnapshot,
    this.qualityId,
    required this.qualitySnapshotJson,
    required this.declaration,
    this.remarks,
    required this.totalTaka,
    required this.totalMetresHundredths,
    this.cancellationReason,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['client_save_token'] = Variable<String>(clientSaveToken);
    map['financial_year'] = Variable<String>(financialYear);
    map['document_number'] = Variable<int>(documentNumber);
    map['challan_date'] = Variable<DateTime>(challanDate);
    map['status'] = Variable<String>(status);
    map['current_revision'] = Variable<int>(currentRevision);
    map['company_profile_version_id'] = Variable<int>(companyProfileVersionId);
    map['company_snapshot_json'] = Variable<String>(companySnapshotJson);
    if (!nullToAbsent || partyId != null) {
      map['party_id'] = Variable<int>(partyId);
    }
    map['normalized_party_name'] = Variable<String>(normalizedPartyName);
    map['party_snapshot_json'] = Variable<String>(partySnapshotJson);
    if (!nullToAbsent || brokerId != null) {
      map['broker_id'] = Variable<int>(brokerId);
    }
    if (!nullToAbsent || brokerNameSnapshot != null) {
      map['broker_name_snapshot'] = Variable<String>(brokerNameSnapshot);
    }
    if (!nullToAbsent || qualityId != null) {
      map['quality_id'] = Variable<int>(qualityId);
    }
    map['quality_snapshot_json'] = Variable<String>(qualitySnapshotJson);
    map['declaration'] = Variable<String>(declaration);
    if (!nullToAbsent || remarks != null) {
      map['remarks'] = Variable<String>(remarks);
    }
    map['total_taka'] = Variable<int>(totalTaka);
    map['total_metres_hundredths'] = Variable<int>(totalMetresHundredths);
    if (!nullToAbsent || cancellationReason != null) {
      map['cancellation_reason'] = Variable<String>(cancellationReason);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  ChallansCompanion toCompanion(bool nullToAbsent) {
    return ChallansCompanion(
      id: Value(id),
      clientSaveToken: Value(clientSaveToken),
      financialYear: Value(financialYear),
      documentNumber: Value(documentNumber),
      challanDate: Value(challanDate),
      status: Value(status),
      currentRevision: Value(currentRevision),
      companyProfileVersionId: Value(companyProfileVersionId),
      companySnapshotJson: Value(companySnapshotJson),
      partyId: partyId == null && nullToAbsent
          ? const Value.absent()
          : Value(partyId),
      normalizedPartyName: Value(normalizedPartyName),
      partySnapshotJson: Value(partySnapshotJson),
      brokerId: brokerId == null && nullToAbsent
          ? const Value.absent()
          : Value(brokerId),
      brokerNameSnapshot: brokerNameSnapshot == null && nullToAbsent
          ? const Value.absent()
          : Value(brokerNameSnapshot),
      qualityId: qualityId == null && nullToAbsent
          ? const Value.absent()
          : Value(qualityId),
      qualitySnapshotJson: Value(qualitySnapshotJson),
      declaration: Value(declaration),
      remarks: remarks == null && nullToAbsent
          ? const Value.absent()
          : Value(remarks),
      totalTaka: Value(totalTaka),
      totalMetresHundredths: Value(totalMetresHundredths),
      cancellationReason: cancellationReason == null && nullToAbsent
          ? const Value.absent()
          : Value(cancellationReason),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory ChallanRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ChallanRow(
      id: serializer.fromJson<int>(json['id']),
      clientSaveToken: serializer.fromJson<String>(json['clientSaveToken']),
      financialYear: serializer.fromJson<String>(json['financialYear']),
      documentNumber: serializer.fromJson<int>(json['documentNumber']),
      challanDate: serializer.fromJson<DateTime>(json['challanDate']),
      status: serializer.fromJson<String>(json['status']),
      currentRevision: serializer.fromJson<int>(json['currentRevision']),
      companyProfileVersionId: serializer.fromJson<int>(
        json['companyProfileVersionId'],
      ),
      companySnapshotJson: serializer.fromJson<String>(
        json['companySnapshotJson'],
      ),
      partyId: serializer.fromJson<int?>(json['partyId']),
      normalizedPartyName: serializer.fromJson<String>(
        json['normalizedPartyName'],
      ),
      partySnapshotJson: serializer.fromJson<String>(json['partySnapshotJson']),
      brokerId: serializer.fromJson<int?>(json['brokerId']),
      brokerNameSnapshot: serializer.fromJson<String?>(
        json['brokerNameSnapshot'],
      ),
      qualityId: serializer.fromJson<int?>(json['qualityId']),
      qualitySnapshotJson: serializer.fromJson<String>(
        json['qualitySnapshotJson'],
      ),
      declaration: serializer.fromJson<String>(json['declaration']),
      remarks: serializer.fromJson<String?>(json['remarks']),
      totalTaka: serializer.fromJson<int>(json['totalTaka']),
      totalMetresHundredths: serializer.fromJson<int>(
        json['totalMetresHundredths'],
      ),
      cancellationReason: serializer.fromJson<String?>(
        json['cancellationReason'],
      ),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'clientSaveToken': serializer.toJson<String>(clientSaveToken),
      'financialYear': serializer.toJson<String>(financialYear),
      'documentNumber': serializer.toJson<int>(documentNumber),
      'challanDate': serializer.toJson<DateTime>(challanDate),
      'status': serializer.toJson<String>(status),
      'currentRevision': serializer.toJson<int>(currentRevision),
      'companyProfileVersionId': serializer.toJson<int>(
        companyProfileVersionId,
      ),
      'companySnapshotJson': serializer.toJson<String>(companySnapshotJson),
      'partyId': serializer.toJson<int?>(partyId),
      'normalizedPartyName': serializer.toJson<String>(normalizedPartyName),
      'partySnapshotJson': serializer.toJson<String>(partySnapshotJson),
      'brokerId': serializer.toJson<int?>(brokerId),
      'brokerNameSnapshot': serializer.toJson<String?>(brokerNameSnapshot),
      'qualityId': serializer.toJson<int?>(qualityId),
      'qualitySnapshotJson': serializer.toJson<String>(qualitySnapshotJson),
      'declaration': serializer.toJson<String>(declaration),
      'remarks': serializer.toJson<String?>(remarks),
      'totalTaka': serializer.toJson<int>(totalTaka),
      'totalMetresHundredths': serializer.toJson<int>(totalMetresHundredths),
      'cancellationReason': serializer.toJson<String?>(cancellationReason),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  ChallanRow copyWith({
    int? id,
    String? clientSaveToken,
    String? financialYear,
    int? documentNumber,
    DateTime? challanDate,
    String? status,
    int? currentRevision,
    int? companyProfileVersionId,
    String? companySnapshotJson,
    Value<int?> partyId = const Value.absent(),
    String? normalizedPartyName,
    String? partySnapshotJson,
    Value<int?> brokerId = const Value.absent(),
    Value<String?> brokerNameSnapshot = const Value.absent(),
    Value<int?> qualityId = const Value.absent(),
    String? qualitySnapshotJson,
    String? declaration,
    Value<String?> remarks = const Value.absent(),
    int? totalTaka,
    int? totalMetresHundredths,
    Value<String?> cancellationReason = const Value.absent(),
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => ChallanRow(
    id: id ?? this.id,
    clientSaveToken: clientSaveToken ?? this.clientSaveToken,
    financialYear: financialYear ?? this.financialYear,
    documentNumber: documentNumber ?? this.documentNumber,
    challanDate: challanDate ?? this.challanDate,
    status: status ?? this.status,
    currentRevision: currentRevision ?? this.currentRevision,
    companyProfileVersionId:
        companyProfileVersionId ?? this.companyProfileVersionId,
    companySnapshotJson: companySnapshotJson ?? this.companySnapshotJson,
    partyId: partyId.present ? partyId.value : this.partyId,
    normalizedPartyName: normalizedPartyName ?? this.normalizedPartyName,
    partySnapshotJson: partySnapshotJson ?? this.partySnapshotJson,
    brokerId: brokerId.present ? brokerId.value : this.brokerId,
    brokerNameSnapshot: brokerNameSnapshot.present
        ? brokerNameSnapshot.value
        : this.brokerNameSnapshot,
    qualityId: qualityId.present ? qualityId.value : this.qualityId,
    qualitySnapshotJson: qualitySnapshotJson ?? this.qualitySnapshotJson,
    declaration: declaration ?? this.declaration,
    remarks: remarks.present ? remarks.value : this.remarks,
    totalTaka: totalTaka ?? this.totalTaka,
    totalMetresHundredths: totalMetresHundredths ?? this.totalMetresHundredths,
    cancellationReason: cancellationReason.present
        ? cancellationReason.value
        : this.cancellationReason,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  ChallanRow copyWithCompanion(ChallansCompanion data) {
    return ChallanRow(
      id: data.id.present ? data.id.value : this.id,
      clientSaveToken: data.clientSaveToken.present
          ? data.clientSaveToken.value
          : this.clientSaveToken,
      financialYear: data.financialYear.present
          ? data.financialYear.value
          : this.financialYear,
      documentNumber: data.documentNumber.present
          ? data.documentNumber.value
          : this.documentNumber,
      challanDate: data.challanDate.present
          ? data.challanDate.value
          : this.challanDate,
      status: data.status.present ? data.status.value : this.status,
      currentRevision: data.currentRevision.present
          ? data.currentRevision.value
          : this.currentRevision,
      companyProfileVersionId: data.companyProfileVersionId.present
          ? data.companyProfileVersionId.value
          : this.companyProfileVersionId,
      companySnapshotJson: data.companySnapshotJson.present
          ? data.companySnapshotJson.value
          : this.companySnapshotJson,
      partyId: data.partyId.present ? data.partyId.value : this.partyId,
      normalizedPartyName: data.normalizedPartyName.present
          ? data.normalizedPartyName.value
          : this.normalizedPartyName,
      partySnapshotJson: data.partySnapshotJson.present
          ? data.partySnapshotJson.value
          : this.partySnapshotJson,
      brokerId: data.brokerId.present ? data.brokerId.value : this.brokerId,
      brokerNameSnapshot: data.brokerNameSnapshot.present
          ? data.brokerNameSnapshot.value
          : this.brokerNameSnapshot,
      qualityId: data.qualityId.present ? data.qualityId.value : this.qualityId,
      qualitySnapshotJson: data.qualitySnapshotJson.present
          ? data.qualitySnapshotJson.value
          : this.qualitySnapshotJson,
      declaration: data.declaration.present
          ? data.declaration.value
          : this.declaration,
      remarks: data.remarks.present ? data.remarks.value : this.remarks,
      totalTaka: data.totalTaka.present ? data.totalTaka.value : this.totalTaka,
      totalMetresHundredths: data.totalMetresHundredths.present
          ? data.totalMetresHundredths.value
          : this.totalMetresHundredths,
      cancellationReason: data.cancellationReason.present
          ? data.cancellationReason.value
          : this.cancellationReason,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ChallanRow(')
          ..write('id: $id, ')
          ..write('clientSaveToken: $clientSaveToken, ')
          ..write('financialYear: $financialYear, ')
          ..write('documentNumber: $documentNumber, ')
          ..write('challanDate: $challanDate, ')
          ..write('status: $status, ')
          ..write('currentRevision: $currentRevision, ')
          ..write('companyProfileVersionId: $companyProfileVersionId, ')
          ..write('companySnapshotJson: $companySnapshotJson, ')
          ..write('partyId: $partyId, ')
          ..write('normalizedPartyName: $normalizedPartyName, ')
          ..write('partySnapshotJson: $partySnapshotJson, ')
          ..write('brokerId: $brokerId, ')
          ..write('brokerNameSnapshot: $brokerNameSnapshot, ')
          ..write('qualityId: $qualityId, ')
          ..write('qualitySnapshotJson: $qualitySnapshotJson, ')
          ..write('declaration: $declaration, ')
          ..write('remarks: $remarks, ')
          ..write('totalTaka: $totalTaka, ')
          ..write('totalMetresHundredths: $totalMetresHundredths, ')
          ..write('cancellationReason: $cancellationReason, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hashAll([
    id,
    clientSaveToken,
    financialYear,
    documentNumber,
    challanDate,
    status,
    currentRevision,
    companyProfileVersionId,
    companySnapshotJson,
    partyId,
    normalizedPartyName,
    partySnapshotJson,
    brokerId,
    brokerNameSnapshot,
    qualityId,
    qualitySnapshotJson,
    declaration,
    remarks,
    totalTaka,
    totalMetresHundredths,
    cancellationReason,
    createdAt,
    updatedAt,
  ]);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ChallanRow &&
          other.id == this.id &&
          other.clientSaveToken == this.clientSaveToken &&
          other.financialYear == this.financialYear &&
          other.documentNumber == this.documentNumber &&
          other.challanDate == this.challanDate &&
          other.status == this.status &&
          other.currentRevision == this.currentRevision &&
          other.companyProfileVersionId == this.companyProfileVersionId &&
          other.companySnapshotJson == this.companySnapshotJson &&
          other.partyId == this.partyId &&
          other.normalizedPartyName == this.normalizedPartyName &&
          other.partySnapshotJson == this.partySnapshotJson &&
          other.brokerId == this.brokerId &&
          other.brokerNameSnapshot == this.brokerNameSnapshot &&
          other.qualityId == this.qualityId &&
          other.qualitySnapshotJson == this.qualitySnapshotJson &&
          other.declaration == this.declaration &&
          other.remarks == this.remarks &&
          other.totalTaka == this.totalTaka &&
          other.totalMetresHundredths == this.totalMetresHundredths &&
          other.cancellationReason == this.cancellationReason &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class ChallansCompanion extends UpdateCompanion<ChallanRow> {
  final Value<int> id;
  final Value<String> clientSaveToken;
  final Value<String> financialYear;
  final Value<int> documentNumber;
  final Value<DateTime> challanDate;
  final Value<String> status;
  final Value<int> currentRevision;
  final Value<int> companyProfileVersionId;
  final Value<String> companySnapshotJson;
  final Value<int?> partyId;
  final Value<String> normalizedPartyName;
  final Value<String> partySnapshotJson;
  final Value<int?> brokerId;
  final Value<String?> brokerNameSnapshot;
  final Value<int?> qualityId;
  final Value<String> qualitySnapshotJson;
  final Value<String> declaration;
  final Value<String?> remarks;
  final Value<int> totalTaka;
  final Value<int> totalMetresHundredths;
  final Value<String?> cancellationReason;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  const ChallansCompanion({
    this.id = const Value.absent(),
    this.clientSaveToken = const Value.absent(),
    this.financialYear = const Value.absent(),
    this.documentNumber = const Value.absent(),
    this.challanDate = const Value.absent(),
    this.status = const Value.absent(),
    this.currentRevision = const Value.absent(),
    this.companyProfileVersionId = const Value.absent(),
    this.companySnapshotJson = const Value.absent(),
    this.partyId = const Value.absent(),
    this.normalizedPartyName = const Value.absent(),
    this.partySnapshotJson = const Value.absent(),
    this.brokerId = const Value.absent(),
    this.brokerNameSnapshot = const Value.absent(),
    this.qualityId = const Value.absent(),
    this.qualitySnapshotJson = const Value.absent(),
    this.declaration = const Value.absent(),
    this.remarks = const Value.absent(),
    this.totalTaka = const Value.absent(),
    this.totalMetresHundredths = const Value.absent(),
    this.cancellationReason = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  ChallansCompanion.insert({
    this.id = const Value.absent(),
    required String clientSaveToken,
    required String financialYear,
    required int documentNumber,
    required DateTime challanDate,
    required String status,
    this.currentRevision = const Value.absent(),
    required int companyProfileVersionId,
    required String companySnapshotJson,
    this.partyId = const Value.absent(),
    required String normalizedPartyName,
    required String partySnapshotJson,
    this.brokerId = const Value.absent(),
    this.brokerNameSnapshot = const Value.absent(),
    this.qualityId = const Value.absent(),
    required String qualitySnapshotJson,
    this.declaration = const Value.absent(),
    this.remarks = const Value.absent(),
    required int totalTaka,
    required int totalMetresHundredths,
    this.cancellationReason = const Value.absent(),
    required DateTime createdAt,
    required DateTime updatedAt,
  }) : clientSaveToken = Value(clientSaveToken),
       financialYear = Value(financialYear),
       documentNumber = Value(documentNumber),
       challanDate = Value(challanDate),
       status = Value(status),
       companyProfileVersionId = Value(companyProfileVersionId),
       companySnapshotJson = Value(companySnapshotJson),
       normalizedPartyName = Value(normalizedPartyName),
       partySnapshotJson = Value(partySnapshotJson),
       qualitySnapshotJson = Value(qualitySnapshotJson),
       totalTaka = Value(totalTaka),
       totalMetresHundredths = Value(totalMetresHundredths),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<ChallanRow> custom({
    Expression<int>? id,
    Expression<String>? clientSaveToken,
    Expression<String>? financialYear,
    Expression<int>? documentNumber,
    Expression<DateTime>? challanDate,
    Expression<String>? status,
    Expression<int>? currentRevision,
    Expression<int>? companyProfileVersionId,
    Expression<String>? companySnapshotJson,
    Expression<int>? partyId,
    Expression<String>? normalizedPartyName,
    Expression<String>? partySnapshotJson,
    Expression<int>? brokerId,
    Expression<String>? brokerNameSnapshot,
    Expression<int>? qualityId,
    Expression<String>? qualitySnapshotJson,
    Expression<String>? declaration,
    Expression<String>? remarks,
    Expression<int>? totalTaka,
    Expression<int>? totalMetresHundredths,
    Expression<String>? cancellationReason,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (clientSaveToken != null) 'client_save_token': clientSaveToken,
      if (financialYear != null) 'financial_year': financialYear,
      if (documentNumber != null) 'document_number': documentNumber,
      if (challanDate != null) 'challan_date': challanDate,
      if (status != null) 'status': status,
      if (currentRevision != null) 'current_revision': currentRevision,
      if (companyProfileVersionId != null)
        'company_profile_version_id': companyProfileVersionId,
      if (companySnapshotJson != null)
        'company_snapshot_json': companySnapshotJson,
      if (partyId != null) 'party_id': partyId,
      if (normalizedPartyName != null)
        'normalized_party_name': normalizedPartyName,
      if (partySnapshotJson != null) 'party_snapshot_json': partySnapshotJson,
      if (brokerId != null) 'broker_id': brokerId,
      if (brokerNameSnapshot != null)
        'broker_name_snapshot': brokerNameSnapshot,
      if (qualityId != null) 'quality_id': qualityId,
      if (qualitySnapshotJson != null)
        'quality_snapshot_json': qualitySnapshotJson,
      if (declaration != null) 'declaration': declaration,
      if (remarks != null) 'remarks': remarks,
      if (totalTaka != null) 'total_taka': totalTaka,
      if (totalMetresHundredths != null)
        'total_metres_hundredths': totalMetresHundredths,
      if (cancellationReason != null) 'cancellation_reason': cancellationReason,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  ChallansCompanion copyWith({
    Value<int>? id,
    Value<String>? clientSaveToken,
    Value<String>? financialYear,
    Value<int>? documentNumber,
    Value<DateTime>? challanDate,
    Value<String>? status,
    Value<int>? currentRevision,
    Value<int>? companyProfileVersionId,
    Value<String>? companySnapshotJson,
    Value<int?>? partyId,
    Value<String>? normalizedPartyName,
    Value<String>? partySnapshotJson,
    Value<int?>? brokerId,
    Value<String?>? brokerNameSnapshot,
    Value<int?>? qualityId,
    Value<String>? qualitySnapshotJson,
    Value<String>? declaration,
    Value<String?>? remarks,
    Value<int>? totalTaka,
    Value<int>? totalMetresHundredths,
    Value<String?>? cancellationReason,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
  }) {
    return ChallansCompanion(
      id: id ?? this.id,
      clientSaveToken: clientSaveToken ?? this.clientSaveToken,
      financialYear: financialYear ?? this.financialYear,
      documentNumber: documentNumber ?? this.documentNumber,
      challanDate: challanDate ?? this.challanDate,
      status: status ?? this.status,
      currentRevision: currentRevision ?? this.currentRevision,
      companyProfileVersionId:
          companyProfileVersionId ?? this.companyProfileVersionId,
      companySnapshotJson: companySnapshotJson ?? this.companySnapshotJson,
      partyId: partyId ?? this.partyId,
      normalizedPartyName: normalizedPartyName ?? this.normalizedPartyName,
      partySnapshotJson: partySnapshotJson ?? this.partySnapshotJson,
      brokerId: brokerId ?? this.brokerId,
      brokerNameSnapshot: brokerNameSnapshot ?? this.brokerNameSnapshot,
      qualityId: qualityId ?? this.qualityId,
      qualitySnapshotJson: qualitySnapshotJson ?? this.qualitySnapshotJson,
      declaration: declaration ?? this.declaration,
      remarks: remarks ?? this.remarks,
      totalTaka: totalTaka ?? this.totalTaka,
      totalMetresHundredths:
          totalMetresHundredths ?? this.totalMetresHundredths,
      cancellationReason: cancellationReason ?? this.cancellationReason,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (clientSaveToken.present) {
      map['client_save_token'] = Variable<String>(clientSaveToken.value);
    }
    if (financialYear.present) {
      map['financial_year'] = Variable<String>(financialYear.value);
    }
    if (documentNumber.present) {
      map['document_number'] = Variable<int>(documentNumber.value);
    }
    if (challanDate.present) {
      map['challan_date'] = Variable<DateTime>(challanDate.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (currentRevision.present) {
      map['current_revision'] = Variable<int>(currentRevision.value);
    }
    if (companyProfileVersionId.present) {
      map['company_profile_version_id'] = Variable<int>(
        companyProfileVersionId.value,
      );
    }
    if (companySnapshotJson.present) {
      map['company_snapshot_json'] = Variable<String>(
        companySnapshotJson.value,
      );
    }
    if (partyId.present) {
      map['party_id'] = Variable<int>(partyId.value);
    }
    if (normalizedPartyName.present) {
      map['normalized_party_name'] = Variable<String>(
        normalizedPartyName.value,
      );
    }
    if (partySnapshotJson.present) {
      map['party_snapshot_json'] = Variable<String>(partySnapshotJson.value);
    }
    if (brokerId.present) {
      map['broker_id'] = Variable<int>(brokerId.value);
    }
    if (brokerNameSnapshot.present) {
      map['broker_name_snapshot'] = Variable<String>(brokerNameSnapshot.value);
    }
    if (qualityId.present) {
      map['quality_id'] = Variable<int>(qualityId.value);
    }
    if (qualitySnapshotJson.present) {
      map['quality_snapshot_json'] = Variable<String>(
        qualitySnapshotJson.value,
      );
    }
    if (declaration.present) {
      map['declaration'] = Variable<String>(declaration.value);
    }
    if (remarks.present) {
      map['remarks'] = Variable<String>(remarks.value);
    }
    if (totalTaka.present) {
      map['total_taka'] = Variable<int>(totalTaka.value);
    }
    if (totalMetresHundredths.present) {
      map['total_metres_hundredths'] = Variable<int>(
        totalMetresHundredths.value,
      );
    }
    if (cancellationReason.present) {
      map['cancellation_reason'] = Variable<String>(cancellationReason.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ChallansCompanion(')
          ..write('id: $id, ')
          ..write('clientSaveToken: $clientSaveToken, ')
          ..write('financialYear: $financialYear, ')
          ..write('documentNumber: $documentNumber, ')
          ..write('challanDate: $challanDate, ')
          ..write('status: $status, ')
          ..write('currentRevision: $currentRevision, ')
          ..write('companyProfileVersionId: $companyProfileVersionId, ')
          ..write('companySnapshotJson: $companySnapshotJson, ')
          ..write('partyId: $partyId, ')
          ..write('normalizedPartyName: $normalizedPartyName, ')
          ..write('partySnapshotJson: $partySnapshotJson, ')
          ..write('brokerId: $brokerId, ')
          ..write('brokerNameSnapshot: $brokerNameSnapshot, ')
          ..write('qualityId: $qualityId, ')
          ..write('qualitySnapshotJson: $qualitySnapshotJson, ')
          ..write('declaration: $declaration, ')
          ..write('remarks: $remarks, ')
          ..write('totalTaka: $totalTaka, ')
          ..write('totalMetresHundredths: $totalMetresHundredths, ')
          ..write('cancellationReason: $cancellationReason, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

class $ChallanTakaLinesTable extends ChallanTakaLines
    with TableInfo<$ChallanTakaLinesTable, ChallanTakaLineRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ChallanTakaLinesTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _challanIdMeta = const VerificationMeta(
    'challanId',
  );
  @override
  late final GeneratedColumn<int> challanId = GeneratedColumn<int>(
    'challan_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES challans (id) ON DELETE RESTRICT',
    ),
  );
  static const VerificationMeta _revisionNumberMeta = const VerificationMeta(
    'revisionNumber',
  );
  @override
  late final GeneratedColumn<int> revisionNumber = GeneratedColumn<int>(
    'revision_number',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _serialNumberMeta = const VerificationMeta(
    'serialNumber',
  );
  @override
  late final GeneratedColumn<int> serialNumber = GeneratedColumn<int>(
    'serial_number',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _takaNumberMeta = const VerificationMeta(
    'takaNumber',
  );
  @override
  late final GeneratedColumn<String> takaNumber = GeneratedColumn<String>(
    'taka_number',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _normalizedTakaNumberMeta =
      const VerificationMeta('normalizedTakaNumber');
  @override
  late final GeneratedColumn<String> normalizedTakaNumber =
      GeneratedColumn<String>(
        'normalized_taka_number',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _metresHundredthsMeta = const VerificationMeta(
    'metresHundredths',
  );
  @override
  late final GeneratedColumn<int> metresHundredths = GeneratedColumn<int>(
    'metres_hundredths',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    challanId,
    revisionNumber,
    serialNumber,
    takaNumber,
    normalizedTakaNumber,
    metresHundredths,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'challan_taka_lines';
  @override
  VerificationContext validateIntegrity(
    Insertable<ChallanTakaLineRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('challan_id')) {
      context.handle(
        _challanIdMeta,
        challanId.isAcceptableOrUnknown(data['challan_id']!, _challanIdMeta),
      );
    } else if (isInserting) {
      context.missing(_challanIdMeta);
    }
    if (data.containsKey('revision_number')) {
      context.handle(
        _revisionNumberMeta,
        revisionNumber.isAcceptableOrUnknown(
          data['revision_number']!,
          _revisionNumberMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_revisionNumberMeta);
    }
    if (data.containsKey('serial_number')) {
      context.handle(
        _serialNumberMeta,
        serialNumber.isAcceptableOrUnknown(
          data['serial_number']!,
          _serialNumberMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_serialNumberMeta);
    }
    if (data.containsKey('taka_number')) {
      context.handle(
        _takaNumberMeta,
        takaNumber.isAcceptableOrUnknown(data['taka_number']!, _takaNumberMeta),
      );
    } else if (isInserting) {
      context.missing(_takaNumberMeta);
    }
    if (data.containsKey('normalized_taka_number')) {
      context.handle(
        _normalizedTakaNumberMeta,
        normalizedTakaNumber.isAcceptableOrUnknown(
          data['normalized_taka_number']!,
          _normalizedTakaNumberMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_normalizedTakaNumberMeta);
    }
    if (data.containsKey('metres_hundredths')) {
      context.handle(
        _metresHundredthsMeta,
        metresHundredths.isAcceptableOrUnknown(
          data['metres_hundredths']!,
          _metresHundredthsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_metresHundredthsMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {challanId, revisionNumber, serialNumber},
    {challanId, revisionNumber, normalizedTakaNumber},
  ];
  @override
  ChallanTakaLineRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ChallanTakaLineRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      challanId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}challan_id'],
      )!,
      revisionNumber: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}revision_number'],
      )!,
      serialNumber: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}serial_number'],
      )!,
      takaNumber: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}taka_number'],
      )!,
      normalizedTakaNumber: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}normalized_taka_number'],
      )!,
      metresHundredths: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}metres_hundredths'],
      )!,
    );
  }

  @override
  $ChallanTakaLinesTable createAlias(String alias) {
    return $ChallanTakaLinesTable(attachedDatabase, alias);
  }
}

class ChallanTakaLineRow extends DataClass
    implements Insertable<ChallanTakaLineRow> {
  final int id;
  final int challanId;
  final int revisionNumber;
  final int serialNumber;
  final String takaNumber;
  final String normalizedTakaNumber;
  final int metresHundredths;
  const ChallanTakaLineRow({
    required this.id,
    required this.challanId,
    required this.revisionNumber,
    required this.serialNumber,
    required this.takaNumber,
    required this.normalizedTakaNumber,
    required this.metresHundredths,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['challan_id'] = Variable<int>(challanId);
    map['revision_number'] = Variable<int>(revisionNumber);
    map['serial_number'] = Variable<int>(serialNumber);
    map['taka_number'] = Variable<String>(takaNumber);
    map['normalized_taka_number'] = Variable<String>(normalizedTakaNumber);
    map['metres_hundredths'] = Variable<int>(metresHundredths);
    return map;
  }

  ChallanTakaLinesCompanion toCompanion(bool nullToAbsent) {
    return ChallanTakaLinesCompanion(
      id: Value(id),
      challanId: Value(challanId),
      revisionNumber: Value(revisionNumber),
      serialNumber: Value(serialNumber),
      takaNumber: Value(takaNumber),
      normalizedTakaNumber: Value(normalizedTakaNumber),
      metresHundredths: Value(metresHundredths),
    );
  }

  factory ChallanTakaLineRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ChallanTakaLineRow(
      id: serializer.fromJson<int>(json['id']),
      challanId: serializer.fromJson<int>(json['challanId']),
      revisionNumber: serializer.fromJson<int>(json['revisionNumber']),
      serialNumber: serializer.fromJson<int>(json['serialNumber']),
      takaNumber: serializer.fromJson<String>(json['takaNumber']),
      normalizedTakaNumber: serializer.fromJson<String>(
        json['normalizedTakaNumber'],
      ),
      metresHundredths: serializer.fromJson<int>(json['metresHundredths']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'challanId': serializer.toJson<int>(challanId),
      'revisionNumber': serializer.toJson<int>(revisionNumber),
      'serialNumber': serializer.toJson<int>(serialNumber),
      'takaNumber': serializer.toJson<String>(takaNumber),
      'normalizedTakaNumber': serializer.toJson<String>(normalizedTakaNumber),
      'metresHundredths': serializer.toJson<int>(metresHundredths),
    };
  }

  ChallanTakaLineRow copyWith({
    int? id,
    int? challanId,
    int? revisionNumber,
    int? serialNumber,
    String? takaNumber,
    String? normalizedTakaNumber,
    int? metresHundredths,
  }) => ChallanTakaLineRow(
    id: id ?? this.id,
    challanId: challanId ?? this.challanId,
    revisionNumber: revisionNumber ?? this.revisionNumber,
    serialNumber: serialNumber ?? this.serialNumber,
    takaNumber: takaNumber ?? this.takaNumber,
    normalizedTakaNumber: normalizedTakaNumber ?? this.normalizedTakaNumber,
    metresHundredths: metresHundredths ?? this.metresHundredths,
  );
  ChallanTakaLineRow copyWithCompanion(ChallanTakaLinesCompanion data) {
    return ChallanTakaLineRow(
      id: data.id.present ? data.id.value : this.id,
      challanId: data.challanId.present ? data.challanId.value : this.challanId,
      revisionNumber: data.revisionNumber.present
          ? data.revisionNumber.value
          : this.revisionNumber,
      serialNumber: data.serialNumber.present
          ? data.serialNumber.value
          : this.serialNumber,
      takaNumber: data.takaNumber.present
          ? data.takaNumber.value
          : this.takaNumber,
      normalizedTakaNumber: data.normalizedTakaNumber.present
          ? data.normalizedTakaNumber.value
          : this.normalizedTakaNumber,
      metresHundredths: data.metresHundredths.present
          ? data.metresHundredths.value
          : this.metresHundredths,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ChallanTakaLineRow(')
          ..write('id: $id, ')
          ..write('challanId: $challanId, ')
          ..write('revisionNumber: $revisionNumber, ')
          ..write('serialNumber: $serialNumber, ')
          ..write('takaNumber: $takaNumber, ')
          ..write('normalizedTakaNumber: $normalizedTakaNumber, ')
          ..write('metresHundredths: $metresHundredths')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    challanId,
    revisionNumber,
    serialNumber,
    takaNumber,
    normalizedTakaNumber,
    metresHundredths,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ChallanTakaLineRow &&
          other.id == this.id &&
          other.challanId == this.challanId &&
          other.revisionNumber == this.revisionNumber &&
          other.serialNumber == this.serialNumber &&
          other.takaNumber == this.takaNumber &&
          other.normalizedTakaNumber == this.normalizedTakaNumber &&
          other.metresHundredths == this.metresHundredths);
}

class ChallanTakaLinesCompanion extends UpdateCompanion<ChallanTakaLineRow> {
  final Value<int> id;
  final Value<int> challanId;
  final Value<int> revisionNumber;
  final Value<int> serialNumber;
  final Value<String> takaNumber;
  final Value<String> normalizedTakaNumber;
  final Value<int> metresHundredths;
  const ChallanTakaLinesCompanion({
    this.id = const Value.absent(),
    this.challanId = const Value.absent(),
    this.revisionNumber = const Value.absent(),
    this.serialNumber = const Value.absent(),
    this.takaNumber = const Value.absent(),
    this.normalizedTakaNumber = const Value.absent(),
    this.metresHundredths = const Value.absent(),
  });
  ChallanTakaLinesCompanion.insert({
    this.id = const Value.absent(),
    required int challanId,
    required int revisionNumber,
    required int serialNumber,
    required String takaNumber,
    required String normalizedTakaNumber,
    required int metresHundredths,
  }) : challanId = Value(challanId),
       revisionNumber = Value(revisionNumber),
       serialNumber = Value(serialNumber),
       takaNumber = Value(takaNumber),
       normalizedTakaNumber = Value(normalizedTakaNumber),
       metresHundredths = Value(metresHundredths);
  static Insertable<ChallanTakaLineRow> custom({
    Expression<int>? id,
    Expression<int>? challanId,
    Expression<int>? revisionNumber,
    Expression<int>? serialNumber,
    Expression<String>? takaNumber,
    Expression<String>? normalizedTakaNumber,
    Expression<int>? metresHundredths,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (challanId != null) 'challan_id': challanId,
      if (revisionNumber != null) 'revision_number': revisionNumber,
      if (serialNumber != null) 'serial_number': serialNumber,
      if (takaNumber != null) 'taka_number': takaNumber,
      if (normalizedTakaNumber != null)
        'normalized_taka_number': normalizedTakaNumber,
      if (metresHundredths != null) 'metres_hundredths': metresHundredths,
    });
  }

  ChallanTakaLinesCompanion copyWith({
    Value<int>? id,
    Value<int>? challanId,
    Value<int>? revisionNumber,
    Value<int>? serialNumber,
    Value<String>? takaNumber,
    Value<String>? normalizedTakaNumber,
    Value<int>? metresHundredths,
  }) {
    return ChallanTakaLinesCompanion(
      id: id ?? this.id,
      challanId: challanId ?? this.challanId,
      revisionNumber: revisionNumber ?? this.revisionNumber,
      serialNumber: serialNumber ?? this.serialNumber,
      takaNumber: takaNumber ?? this.takaNumber,
      normalizedTakaNumber: normalizedTakaNumber ?? this.normalizedTakaNumber,
      metresHundredths: metresHundredths ?? this.metresHundredths,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (challanId.present) {
      map['challan_id'] = Variable<int>(challanId.value);
    }
    if (revisionNumber.present) {
      map['revision_number'] = Variable<int>(revisionNumber.value);
    }
    if (serialNumber.present) {
      map['serial_number'] = Variable<int>(serialNumber.value);
    }
    if (takaNumber.present) {
      map['taka_number'] = Variable<String>(takaNumber.value);
    }
    if (normalizedTakaNumber.present) {
      map['normalized_taka_number'] = Variable<String>(
        normalizedTakaNumber.value,
      );
    }
    if (metresHundredths.present) {
      map['metres_hundredths'] = Variable<int>(metresHundredths.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ChallanTakaLinesCompanion(')
          ..write('id: $id, ')
          ..write('challanId: $challanId, ')
          ..write('revisionNumber: $revisionNumber, ')
          ..write('serialNumber: $serialNumber, ')
          ..write('takaNumber: $takaNumber, ')
          ..write('normalizedTakaNumber: $normalizedTakaNumber, ')
          ..write('metresHundredths: $metresHundredths')
          ..write(')'))
        .toString();
  }
}

class $ChallanRevisionsTable extends ChallanRevisions
    with TableInfo<$ChallanRevisionsTable, ChallanRevisionRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ChallanRevisionsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _challanIdMeta = const VerificationMeta(
    'challanId',
  );
  @override
  late final GeneratedColumn<int> challanId = GeneratedColumn<int>(
    'challan_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES challans (id) ON DELETE RESTRICT',
    ),
  );
  static const VerificationMeta _revisionNumberMeta = const VerificationMeta(
    'revisionNumber',
  );
  @override
  late final GeneratedColumn<int> revisionNumber = GeneratedColumn<int>(
    'revision_number',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _eventTypeMeta = const VerificationMeta(
    'eventType',
  );
  @override
  late final GeneratedColumn<String> eventType = GeneratedColumn<String>(
    'event_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _snapshotJsonMeta = const VerificationMeta(
    'snapshotJson',
  );
  @override
  late final GeneratedColumn<String> snapshotJson = GeneratedColumn<String>(
    'snapshot_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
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
  @override
  List<GeneratedColumn> get $columns => [
    id,
    challanId,
    revisionNumber,
    eventType,
    snapshotJson,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'challan_revisions';
  @override
  VerificationContext validateIntegrity(
    Insertable<ChallanRevisionRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('challan_id')) {
      context.handle(
        _challanIdMeta,
        challanId.isAcceptableOrUnknown(data['challan_id']!, _challanIdMeta),
      );
    } else if (isInserting) {
      context.missing(_challanIdMeta);
    }
    if (data.containsKey('revision_number')) {
      context.handle(
        _revisionNumberMeta,
        revisionNumber.isAcceptableOrUnknown(
          data['revision_number']!,
          _revisionNumberMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_revisionNumberMeta);
    }
    if (data.containsKey('event_type')) {
      context.handle(
        _eventTypeMeta,
        eventType.isAcceptableOrUnknown(data['event_type']!, _eventTypeMeta),
      );
    } else if (isInserting) {
      context.missing(_eventTypeMeta);
    }
    if (data.containsKey('snapshot_json')) {
      context.handle(
        _snapshotJsonMeta,
        snapshotJson.isAcceptableOrUnknown(
          data['snapshot_json']!,
          _snapshotJsonMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_snapshotJsonMeta);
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
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {challanId, revisionNumber},
  ];
  @override
  ChallanRevisionRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ChallanRevisionRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      challanId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}challan_id'],
      )!,
      revisionNumber: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}revision_number'],
      )!,
      eventType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}event_type'],
      )!,
      snapshotJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}snapshot_json'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $ChallanRevisionsTable createAlias(String alias) {
    return $ChallanRevisionsTable(attachedDatabase, alias);
  }
}

class ChallanRevisionRow extends DataClass
    implements Insertable<ChallanRevisionRow> {
  final int id;
  final int challanId;
  final int revisionNumber;
  final String eventType;
  final String snapshotJson;
  final DateTime createdAt;
  const ChallanRevisionRow({
    required this.id,
    required this.challanId,
    required this.revisionNumber,
    required this.eventType,
    required this.snapshotJson,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['challan_id'] = Variable<int>(challanId);
    map['revision_number'] = Variable<int>(revisionNumber);
    map['event_type'] = Variable<String>(eventType);
    map['snapshot_json'] = Variable<String>(snapshotJson);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  ChallanRevisionsCompanion toCompanion(bool nullToAbsent) {
    return ChallanRevisionsCompanion(
      id: Value(id),
      challanId: Value(challanId),
      revisionNumber: Value(revisionNumber),
      eventType: Value(eventType),
      snapshotJson: Value(snapshotJson),
      createdAt: Value(createdAt),
    );
  }

  factory ChallanRevisionRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ChallanRevisionRow(
      id: serializer.fromJson<int>(json['id']),
      challanId: serializer.fromJson<int>(json['challanId']),
      revisionNumber: serializer.fromJson<int>(json['revisionNumber']),
      eventType: serializer.fromJson<String>(json['eventType']),
      snapshotJson: serializer.fromJson<String>(json['snapshotJson']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'challanId': serializer.toJson<int>(challanId),
      'revisionNumber': serializer.toJson<int>(revisionNumber),
      'eventType': serializer.toJson<String>(eventType),
      'snapshotJson': serializer.toJson<String>(snapshotJson),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  ChallanRevisionRow copyWith({
    int? id,
    int? challanId,
    int? revisionNumber,
    String? eventType,
    String? snapshotJson,
    DateTime? createdAt,
  }) => ChallanRevisionRow(
    id: id ?? this.id,
    challanId: challanId ?? this.challanId,
    revisionNumber: revisionNumber ?? this.revisionNumber,
    eventType: eventType ?? this.eventType,
    snapshotJson: snapshotJson ?? this.snapshotJson,
    createdAt: createdAt ?? this.createdAt,
  );
  ChallanRevisionRow copyWithCompanion(ChallanRevisionsCompanion data) {
    return ChallanRevisionRow(
      id: data.id.present ? data.id.value : this.id,
      challanId: data.challanId.present ? data.challanId.value : this.challanId,
      revisionNumber: data.revisionNumber.present
          ? data.revisionNumber.value
          : this.revisionNumber,
      eventType: data.eventType.present ? data.eventType.value : this.eventType,
      snapshotJson: data.snapshotJson.present
          ? data.snapshotJson.value
          : this.snapshotJson,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ChallanRevisionRow(')
          ..write('id: $id, ')
          ..write('challanId: $challanId, ')
          ..write('revisionNumber: $revisionNumber, ')
          ..write('eventType: $eventType, ')
          ..write('snapshotJson: $snapshotJson, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    challanId,
    revisionNumber,
    eventType,
    snapshotJson,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ChallanRevisionRow &&
          other.id == this.id &&
          other.challanId == this.challanId &&
          other.revisionNumber == this.revisionNumber &&
          other.eventType == this.eventType &&
          other.snapshotJson == this.snapshotJson &&
          other.createdAt == this.createdAt);
}

class ChallanRevisionsCompanion extends UpdateCompanion<ChallanRevisionRow> {
  final Value<int> id;
  final Value<int> challanId;
  final Value<int> revisionNumber;
  final Value<String> eventType;
  final Value<String> snapshotJson;
  final Value<DateTime> createdAt;
  const ChallanRevisionsCompanion({
    this.id = const Value.absent(),
    this.challanId = const Value.absent(),
    this.revisionNumber = const Value.absent(),
    this.eventType = const Value.absent(),
    this.snapshotJson = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  ChallanRevisionsCompanion.insert({
    this.id = const Value.absent(),
    required int challanId,
    required int revisionNumber,
    required String eventType,
    required String snapshotJson,
    required DateTime createdAt,
  }) : challanId = Value(challanId),
       revisionNumber = Value(revisionNumber),
       eventType = Value(eventType),
       snapshotJson = Value(snapshotJson),
       createdAt = Value(createdAt);
  static Insertable<ChallanRevisionRow> custom({
    Expression<int>? id,
    Expression<int>? challanId,
    Expression<int>? revisionNumber,
    Expression<String>? eventType,
    Expression<String>? snapshotJson,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (challanId != null) 'challan_id': challanId,
      if (revisionNumber != null) 'revision_number': revisionNumber,
      if (eventType != null) 'event_type': eventType,
      if (snapshotJson != null) 'snapshot_json': snapshotJson,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  ChallanRevisionsCompanion copyWith({
    Value<int>? id,
    Value<int>? challanId,
    Value<int>? revisionNumber,
    Value<String>? eventType,
    Value<String>? snapshotJson,
    Value<DateTime>? createdAt,
  }) {
    return ChallanRevisionsCompanion(
      id: id ?? this.id,
      challanId: challanId ?? this.challanId,
      revisionNumber: revisionNumber ?? this.revisionNumber,
      eventType: eventType ?? this.eventType,
      snapshotJson: snapshotJson ?? this.snapshotJson,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (challanId.present) {
      map['challan_id'] = Variable<int>(challanId.value);
    }
    if (revisionNumber.present) {
      map['revision_number'] = Variable<int>(revisionNumber.value);
    }
    if (eventType.present) {
      map['event_type'] = Variable<String>(eventType.value);
    }
    if (snapshotJson.present) {
      map['snapshot_json'] = Variable<String>(snapshotJson.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ChallanRevisionsCompanion(')
          ..write('id: $id, ')
          ..write('challanId: $challanId, ')
          ..write('revisionNumber: $revisionNumber, ')
          ..write('eventType: $eventType, ')
          ..write('snapshotJson: $snapshotJson, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

class $GeneratedDocumentsTable extends GeneratedDocuments
    with TableInfo<$GeneratedDocumentsTable, GeneratedDocumentRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $GeneratedDocumentsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _challanIdMeta = const VerificationMeta(
    'challanId',
  );
  @override
  late final GeneratedColumn<int> challanId = GeneratedColumn<int>(
    'challan_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES challans (id) ON DELETE RESTRICT',
    ),
  );
  static const VerificationMeta _revisionNumberMeta = const VerificationMeta(
    'revisionNumber',
  );
  @override
  late final GeneratedColumn<int> revisionNumber = GeneratedColumn<int>(
    'revision_number',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _documentTypeMeta = const VerificationMeta(
    'documentType',
  );
  @override
  late final GeneratedColumn<String> documentType = GeneratedColumn<String>(
    'document_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _filePathMeta = const VerificationMeta(
    'filePath',
  );
  @override
  late final GeneratedColumn<String> filePath = GeneratedColumn<String>(
    'file_path',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _contentSha256Meta = const VerificationMeta(
    'contentSha256',
  );
  @override
  late final GeneratedColumn<String> contentSha256 = GeneratedColumn<String>(
    'content_sha256',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _isCurrentMeta = const VerificationMeta(
    'isCurrent',
  );
  @override
  late final GeneratedColumn<bool> isCurrent = GeneratedColumn<bool>(
    'is_current',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_current" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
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
  @override
  List<GeneratedColumn> get $columns => [
    id,
    challanId,
    revisionNumber,
    documentType,
    filePath,
    contentSha256,
    isCurrent,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'generated_documents';
  @override
  VerificationContext validateIntegrity(
    Insertable<GeneratedDocumentRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('challan_id')) {
      context.handle(
        _challanIdMeta,
        challanId.isAcceptableOrUnknown(data['challan_id']!, _challanIdMeta),
      );
    } else if (isInserting) {
      context.missing(_challanIdMeta);
    }
    if (data.containsKey('revision_number')) {
      context.handle(
        _revisionNumberMeta,
        revisionNumber.isAcceptableOrUnknown(
          data['revision_number']!,
          _revisionNumberMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_revisionNumberMeta);
    }
    if (data.containsKey('document_type')) {
      context.handle(
        _documentTypeMeta,
        documentType.isAcceptableOrUnknown(
          data['document_type']!,
          _documentTypeMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_documentTypeMeta);
    }
    if (data.containsKey('file_path')) {
      context.handle(
        _filePathMeta,
        filePath.isAcceptableOrUnknown(data['file_path']!, _filePathMeta),
      );
    } else if (isInserting) {
      context.missing(_filePathMeta);
    }
    if (data.containsKey('content_sha256')) {
      context.handle(
        _contentSha256Meta,
        contentSha256.isAcceptableOrUnknown(
          data['content_sha256']!,
          _contentSha256Meta,
        ),
      );
    } else if (isInserting) {
      context.missing(_contentSha256Meta);
    }
    if (data.containsKey('is_current')) {
      context.handle(
        _isCurrentMeta,
        isCurrent.isAcceptableOrUnknown(data['is_current']!, _isCurrentMeta),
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
  GeneratedDocumentRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return GeneratedDocumentRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      challanId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}challan_id'],
      )!,
      revisionNumber: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}revision_number'],
      )!,
      documentType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}document_type'],
      )!,
      filePath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}file_path'],
      )!,
      contentSha256: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}content_sha256'],
      )!,
      isCurrent: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_current'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $GeneratedDocumentsTable createAlias(String alias) {
    return $GeneratedDocumentsTable(attachedDatabase, alias);
  }
}

class GeneratedDocumentRow extends DataClass
    implements Insertable<GeneratedDocumentRow> {
  final int id;
  final int challanId;
  final int revisionNumber;
  final String documentType;
  final String filePath;
  final String contentSha256;
  final bool isCurrent;
  final DateTime createdAt;
  const GeneratedDocumentRow({
    required this.id,
    required this.challanId,
    required this.revisionNumber,
    required this.documentType,
    required this.filePath,
    required this.contentSha256,
    required this.isCurrent,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['challan_id'] = Variable<int>(challanId);
    map['revision_number'] = Variable<int>(revisionNumber);
    map['document_type'] = Variable<String>(documentType);
    map['file_path'] = Variable<String>(filePath);
    map['content_sha256'] = Variable<String>(contentSha256);
    map['is_current'] = Variable<bool>(isCurrent);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  GeneratedDocumentsCompanion toCompanion(bool nullToAbsent) {
    return GeneratedDocumentsCompanion(
      id: Value(id),
      challanId: Value(challanId),
      revisionNumber: Value(revisionNumber),
      documentType: Value(documentType),
      filePath: Value(filePath),
      contentSha256: Value(contentSha256),
      isCurrent: Value(isCurrent),
      createdAt: Value(createdAt),
    );
  }

  factory GeneratedDocumentRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return GeneratedDocumentRow(
      id: serializer.fromJson<int>(json['id']),
      challanId: serializer.fromJson<int>(json['challanId']),
      revisionNumber: serializer.fromJson<int>(json['revisionNumber']),
      documentType: serializer.fromJson<String>(json['documentType']),
      filePath: serializer.fromJson<String>(json['filePath']),
      contentSha256: serializer.fromJson<String>(json['contentSha256']),
      isCurrent: serializer.fromJson<bool>(json['isCurrent']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'challanId': serializer.toJson<int>(challanId),
      'revisionNumber': serializer.toJson<int>(revisionNumber),
      'documentType': serializer.toJson<String>(documentType),
      'filePath': serializer.toJson<String>(filePath),
      'contentSha256': serializer.toJson<String>(contentSha256),
      'isCurrent': serializer.toJson<bool>(isCurrent),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  GeneratedDocumentRow copyWith({
    int? id,
    int? challanId,
    int? revisionNumber,
    String? documentType,
    String? filePath,
    String? contentSha256,
    bool? isCurrent,
    DateTime? createdAt,
  }) => GeneratedDocumentRow(
    id: id ?? this.id,
    challanId: challanId ?? this.challanId,
    revisionNumber: revisionNumber ?? this.revisionNumber,
    documentType: documentType ?? this.documentType,
    filePath: filePath ?? this.filePath,
    contentSha256: contentSha256 ?? this.contentSha256,
    isCurrent: isCurrent ?? this.isCurrent,
    createdAt: createdAt ?? this.createdAt,
  );
  GeneratedDocumentRow copyWithCompanion(GeneratedDocumentsCompanion data) {
    return GeneratedDocumentRow(
      id: data.id.present ? data.id.value : this.id,
      challanId: data.challanId.present ? data.challanId.value : this.challanId,
      revisionNumber: data.revisionNumber.present
          ? data.revisionNumber.value
          : this.revisionNumber,
      documentType: data.documentType.present
          ? data.documentType.value
          : this.documentType,
      filePath: data.filePath.present ? data.filePath.value : this.filePath,
      contentSha256: data.contentSha256.present
          ? data.contentSha256.value
          : this.contentSha256,
      isCurrent: data.isCurrent.present ? data.isCurrent.value : this.isCurrent,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('GeneratedDocumentRow(')
          ..write('id: $id, ')
          ..write('challanId: $challanId, ')
          ..write('revisionNumber: $revisionNumber, ')
          ..write('documentType: $documentType, ')
          ..write('filePath: $filePath, ')
          ..write('contentSha256: $contentSha256, ')
          ..write('isCurrent: $isCurrent, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    challanId,
    revisionNumber,
    documentType,
    filePath,
    contentSha256,
    isCurrent,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is GeneratedDocumentRow &&
          other.id == this.id &&
          other.challanId == this.challanId &&
          other.revisionNumber == this.revisionNumber &&
          other.documentType == this.documentType &&
          other.filePath == this.filePath &&
          other.contentSha256 == this.contentSha256 &&
          other.isCurrent == this.isCurrent &&
          other.createdAt == this.createdAt);
}

class GeneratedDocumentsCompanion
    extends UpdateCompanion<GeneratedDocumentRow> {
  final Value<int> id;
  final Value<int> challanId;
  final Value<int> revisionNumber;
  final Value<String> documentType;
  final Value<String> filePath;
  final Value<String> contentSha256;
  final Value<bool> isCurrent;
  final Value<DateTime> createdAt;
  const GeneratedDocumentsCompanion({
    this.id = const Value.absent(),
    this.challanId = const Value.absent(),
    this.revisionNumber = const Value.absent(),
    this.documentType = const Value.absent(),
    this.filePath = const Value.absent(),
    this.contentSha256 = const Value.absent(),
    this.isCurrent = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  GeneratedDocumentsCompanion.insert({
    this.id = const Value.absent(),
    required int challanId,
    required int revisionNumber,
    required String documentType,
    required String filePath,
    required String contentSha256,
    this.isCurrent = const Value.absent(),
    required DateTime createdAt,
  }) : challanId = Value(challanId),
       revisionNumber = Value(revisionNumber),
       documentType = Value(documentType),
       filePath = Value(filePath),
       contentSha256 = Value(contentSha256),
       createdAt = Value(createdAt);
  static Insertable<GeneratedDocumentRow> custom({
    Expression<int>? id,
    Expression<int>? challanId,
    Expression<int>? revisionNumber,
    Expression<String>? documentType,
    Expression<String>? filePath,
    Expression<String>? contentSha256,
    Expression<bool>? isCurrent,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (challanId != null) 'challan_id': challanId,
      if (revisionNumber != null) 'revision_number': revisionNumber,
      if (documentType != null) 'document_type': documentType,
      if (filePath != null) 'file_path': filePath,
      if (contentSha256 != null) 'content_sha256': contentSha256,
      if (isCurrent != null) 'is_current': isCurrent,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  GeneratedDocumentsCompanion copyWith({
    Value<int>? id,
    Value<int>? challanId,
    Value<int>? revisionNumber,
    Value<String>? documentType,
    Value<String>? filePath,
    Value<String>? contentSha256,
    Value<bool>? isCurrent,
    Value<DateTime>? createdAt,
  }) {
    return GeneratedDocumentsCompanion(
      id: id ?? this.id,
      challanId: challanId ?? this.challanId,
      revisionNumber: revisionNumber ?? this.revisionNumber,
      documentType: documentType ?? this.documentType,
      filePath: filePath ?? this.filePath,
      contentSha256: contentSha256 ?? this.contentSha256,
      isCurrent: isCurrent ?? this.isCurrent,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (challanId.present) {
      map['challan_id'] = Variable<int>(challanId.value);
    }
    if (revisionNumber.present) {
      map['revision_number'] = Variable<int>(revisionNumber.value);
    }
    if (documentType.present) {
      map['document_type'] = Variable<String>(documentType.value);
    }
    if (filePath.present) {
      map['file_path'] = Variable<String>(filePath.value);
    }
    if (contentSha256.present) {
      map['content_sha256'] = Variable<String>(contentSha256.value);
    }
    if (isCurrent.present) {
      map['is_current'] = Variable<bool>(isCurrent.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('GeneratedDocumentsCompanion(')
          ..write('id: $id, ')
          ..write('challanId: $challanId, ')
          ..write('revisionNumber: $revisionNumber, ')
          ..write('documentType: $documentType, ')
          ..write('filePath: $filePath, ')
          ..write('contentSha256: $contentSha256, ')
          ..write('isCurrent: $isCurrent, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

class $BillsTable extends Bills with TableInfo<$BillsTable, BillRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $BillsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _challanIdMeta = const VerificationMeta(
    'challanId',
  );
  @override
  late final GeneratedColumn<int> challanId = GeneratedColumn<int>(
    'challan_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'UNIQUE REFERENCES challans (id) ON DELETE RESTRICT',
    ),
  );
  static const VerificationMeta _financialYearMeta = const VerificationMeta(
    'financialYear',
  );
  @override
  late final GeneratedColumn<String> financialYear = GeneratedColumn<String>(
    'financial_year',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _documentNumberMeta = const VerificationMeta(
    'documentNumber',
  );
  @override
  late final GeneratedColumn<int> documentNumber = GeneratedColumn<int>(
    'document_number',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _currentRevisionMeta = const VerificationMeta(
    'currentRevision',
  );
  @override
  late final GeneratedColumn<int> currentRevision = GeneratedColumn<int>(
    'current_revision',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _companyProfileVersionIdMeta =
      const VerificationMeta('companyProfileVersionId');
  @override
  late final GeneratedColumn<int> companyProfileVersionId =
      GeneratedColumn<int>(
        'company_profile_version_id',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _companySnapshotJsonMeta =
      const VerificationMeta('companySnapshotJson');
  @override
  late final GeneratedColumn<String> companySnapshotJson =
      GeneratedColumn<String>(
        'company_snapshot_json',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _partyIdMeta = const VerificationMeta(
    'partyId',
  );
  @override
  late final GeneratedColumn<int> partyId = GeneratedColumn<int>(
    'party_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES parties (id) ON DELETE SET NULL',
    ),
  );
  static const VerificationMeta _normalizedPartyNameMeta =
      const VerificationMeta('normalizedPartyName');
  @override
  late final GeneratedColumn<String> normalizedPartyName =
      GeneratedColumn<String>(
        'normalized_party_name',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _partySnapshotJsonMeta = const VerificationMeta(
    'partySnapshotJson',
  );
  @override
  late final GeneratedColumn<String> partySnapshotJson =
      GeneratedColumn<String>(
        'party_snapshot_json',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _brokerIdMeta = const VerificationMeta(
    'brokerId',
  );
  @override
  late final GeneratedColumn<int> brokerId = GeneratedColumn<int>(
    'broker_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES brokers (id) ON DELETE SET NULL',
    ),
  );
  static const VerificationMeta _brokerNameSnapshotMeta =
      const VerificationMeta('brokerNameSnapshot');
  @override
  late final GeneratedColumn<String> brokerNameSnapshot =
      GeneratedColumn<String>(
        'broker_name_snapshot',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _qualityIdMeta = const VerificationMeta(
    'qualityId',
  );
  @override
  late final GeneratedColumn<int> qualityId = GeneratedColumn<int>(
    'quality_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES qualities (id) ON DELETE SET NULL',
    ),
  );
  static const VerificationMeta _qualitySnapshotJsonMeta =
      const VerificationMeta('qualitySnapshotJson');
  @override
  late final GeneratedColumn<String> qualitySnapshotJson =
      GeneratedColumn<String>(
        'quality_snapshot_json',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _challanDateMeta = const VerificationMeta(
    'challanDate',
  );
  @override
  late final GeneratedColumn<DateTime> challanDate = GeneratedColumn<DateTime>(
    'challan_date',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _totalTakaMeta = const VerificationMeta(
    'totalTaka',
  );
  @override
  late final GeneratedColumn<int> totalTaka = GeneratedColumn<int>(
    'total_taka',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _totalMetresHundredthsMeta =
      const VerificationMeta('totalMetresHundredths');
  @override
  late final GeneratedColumn<int> totalMetresHundredths = GeneratedColumn<int>(
    'total_metres_hundredths',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _billDateMeta = const VerificationMeta(
    'billDate',
  );
  @override
  late final GeneratedColumn<DateTime> billDate = GeneratedColumn<DateTime>(
    'bill_date',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _supplyDateMeta = const VerificationMeta(
    'supplyDate',
  );
  @override
  late final GeneratedColumn<DateTime> supplyDate = GeneratedColumn<DateTime>(
    'supply_date',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dueDaysMeta = const VerificationMeta(
    'dueDays',
  );
  @override
  late final GeneratedColumn<int> dueDays = GeneratedColumn<int>(
    'due_days',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dueDateMeta = const VerificationMeta(
    'dueDate',
  );
  @override
  late final GeneratedColumn<DateTime> dueDate = GeneratedColumn<DateTime>(
    'due_date',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _ratePaisePerMetreMeta = const VerificationMeta(
    'ratePaisePerMetre',
  );
  @override
  late final GeneratedColumn<int> ratePaisePerMetre = GeneratedColumn<int>(
    'rate_paise_per_metre',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _placeOfSupplyStateMeta =
      const VerificationMeta('placeOfSupplyState');
  @override
  late final GeneratedColumn<String> placeOfSupplyState =
      GeneratedColumn<String>(
        'place_of_supply_state',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _placeOfSupplyStateCodeMeta =
      const VerificationMeta('placeOfSupplyStateCode');
  @override
  late final GeneratedColumn<String> placeOfSupplyStateCode =
      GeneratedColumn<String>(
        'place_of_supply_state_code',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _billRemarkMeta = const VerificationMeta(
    'billRemark',
  );
  @override
  late final GeneratedColumn<String> billRemark = GeneratedColumn<String>(
    'bill_remark',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _taxableAmountPaiseMeta =
      const VerificationMeta('taxableAmountPaise');
  @override
  late final GeneratedColumn<int> taxableAmountPaise = GeneratedColumn<int>(
    'taxable_amount_paise',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _cgstPaiseMeta = const VerificationMeta(
    'cgstPaise',
  );
  @override
  late final GeneratedColumn<int> cgstPaise = GeneratedColumn<int>(
    'cgst_paise',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sgstPaiseMeta = const VerificationMeta(
    'sgstPaise',
  );
  @override
  late final GeneratedColumn<int> sgstPaise = GeneratedColumn<int>(
    'sgst_paise',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _igstPaiseMeta = const VerificationMeta(
    'igstPaise',
  );
  @override
  late final GeneratedColumn<int> igstPaise = GeneratedColumn<int>(
    'igst_paise',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _preRoundTotalPaiseMeta =
      const VerificationMeta('preRoundTotalPaise');
  @override
  late final GeneratedColumn<int> preRoundTotalPaise = GeneratedColumn<int>(
    'pre_round_total_paise',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _roundOffPaiseMeta = const VerificationMeta(
    'roundOffPaise',
  );
  @override
  late final GeneratedColumn<int> roundOffPaise = GeneratedColumn<int>(
    'round_off_paise',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _finalAmountPaiseMeta = const VerificationMeta(
    'finalAmountPaise',
  );
  @override
  late final GeneratedColumn<int> finalAmountPaise = GeneratedColumn<int>(
    'final_amount_paise',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _amountInWordsMeta = const VerificationMeta(
    'amountInWords',
  );
  @override
  late final GeneratedColumn<String> amountInWords = GeneratedColumn<String>(
    'amount_in_words',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _saleAverageRateMillisMeta =
      const VerificationMeta('saleAverageRateMillis');
  @override
  late final GeneratedColumn<int> saleAverageRateMillis = GeneratedColumn<int>(
    'sale_average_rate_millis',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _cancellationReasonMeta =
      const VerificationMeta('cancellationReason');
  @override
  late final GeneratedColumn<String> cancellationReason =
      GeneratedColumn<String>(
        'cancellation_reason',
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
    requiredDuringInsert: true,
  );
  static const VerificationMeta _finalisedAtMeta = const VerificationMeta(
    'finalisedAt',
  );
  @override
  late final GeneratedColumn<DateTime> finalisedAt = GeneratedColumn<DateTime>(
    'finalised_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    challanId,
    financialYear,
    documentNumber,
    status,
    currentRevision,
    companyProfileVersionId,
    companySnapshotJson,
    partyId,
    normalizedPartyName,
    partySnapshotJson,
    brokerId,
    brokerNameSnapshot,
    qualityId,
    qualitySnapshotJson,
    challanDate,
    totalTaka,
    totalMetresHundredths,
    billDate,
    supplyDate,
    dueDays,
    dueDate,
    ratePaisePerMetre,
    placeOfSupplyState,
    placeOfSupplyStateCode,
    billRemark,
    taxableAmountPaise,
    cgstPaise,
    sgstPaise,
    igstPaise,
    preRoundTotalPaise,
    roundOffPaise,
    finalAmountPaise,
    amountInWords,
    saleAverageRateMillis,
    cancellationReason,
    createdAt,
    updatedAt,
    finalisedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'bills';
  @override
  VerificationContext validateIntegrity(
    Insertable<BillRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('challan_id')) {
      context.handle(
        _challanIdMeta,
        challanId.isAcceptableOrUnknown(data['challan_id']!, _challanIdMeta),
      );
    } else if (isInserting) {
      context.missing(_challanIdMeta);
    }
    if (data.containsKey('financial_year')) {
      context.handle(
        _financialYearMeta,
        financialYear.isAcceptableOrUnknown(
          data['financial_year']!,
          _financialYearMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_financialYearMeta);
    }
    if (data.containsKey('document_number')) {
      context.handle(
        _documentNumberMeta,
        documentNumber.isAcceptableOrUnknown(
          data['document_number']!,
          _documentNumberMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_documentNumberMeta);
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    } else if (isInserting) {
      context.missing(_statusMeta);
    }
    if (data.containsKey('current_revision')) {
      context.handle(
        _currentRevisionMeta,
        currentRevision.isAcceptableOrUnknown(
          data['current_revision']!,
          _currentRevisionMeta,
        ),
      );
    }
    if (data.containsKey('company_profile_version_id')) {
      context.handle(
        _companyProfileVersionIdMeta,
        companyProfileVersionId.isAcceptableOrUnknown(
          data['company_profile_version_id']!,
          _companyProfileVersionIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_companyProfileVersionIdMeta);
    }
    if (data.containsKey('company_snapshot_json')) {
      context.handle(
        _companySnapshotJsonMeta,
        companySnapshotJson.isAcceptableOrUnknown(
          data['company_snapshot_json']!,
          _companySnapshotJsonMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_companySnapshotJsonMeta);
    }
    if (data.containsKey('party_id')) {
      context.handle(
        _partyIdMeta,
        partyId.isAcceptableOrUnknown(data['party_id']!, _partyIdMeta),
      );
    }
    if (data.containsKey('normalized_party_name')) {
      context.handle(
        _normalizedPartyNameMeta,
        normalizedPartyName.isAcceptableOrUnknown(
          data['normalized_party_name']!,
          _normalizedPartyNameMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_normalizedPartyNameMeta);
    }
    if (data.containsKey('party_snapshot_json')) {
      context.handle(
        _partySnapshotJsonMeta,
        partySnapshotJson.isAcceptableOrUnknown(
          data['party_snapshot_json']!,
          _partySnapshotJsonMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_partySnapshotJsonMeta);
    }
    if (data.containsKey('broker_id')) {
      context.handle(
        _brokerIdMeta,
        brokerId.isAcceptableOrUnknown(data['broker_id']!, _brokerIdMeta),
      );
    }
    if (data.containsKey('broker_name_snapshot')) {
      context.handle(
        _brokerNameSnapshotMeta,
        brokerNameSnapshot.isAcceptableOrUnknown(
          data['broker_name_snapshot']!,
          _brokerNameSnapshotMeta,
        ),
      );
    }
    if (data.containsKey('quality_id')) {
      context.handle(
        _qualityIdMeta,
        qualityId.isAcceptableOrUnknown(data['quality_id']!, _qualityIdMeta),
      );
    }
    if (data.containsKey('quality_snapshot_json')) {
      context.handle(
        _qualitySnapshotJsonMeta,
        qualitySnapshotJson.isAcceptableOrUnknown(
          data['quality_snapshot_json']!,
          _qualitySnapshotJsonMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_qualitySnapshotJsonMeta);
    }
    if (data.containsKey('challan_date')) {
      context.handle(
        _challanDateMeta,
        challanDate.isAcceptableOrUnknown(
          data['challan_date']!,
          _challanDateMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_challanDateMeta);
    }
    if (data.containsKey('total_taka')) {
      context.handle(
        _totalTakaMeta,
        totalTaka.isAcceptableOrUnknown(data['total_taka']!, _totalTakaMeta),
      );
    } else if (isInserting) {
      context.missing(_totalTakaMeta);
    }
    if (data.containsKey('total_metres_hundredths')) {
      context.handle(
        _totalMetresHundredthsMeta,
        totalMetresHundredths.isAcceptableOrUnknown(
          data['total_metres_hundredths']!,
          _totalMetresHundredthsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_totalMetresHundredthsMeta);
    }
    if (data.containsKey('bill_date')) {
      context.handle(
        _billDateMeta,
        billDate.isAcceptableOrUnknown(data['bill_date']!, _billDateMeta),
      );
    } else if (isInserting) {
      context.missing(_billDateMeta);
    }
    if (data.containsKey('supply_date')) {
      context.handle(
        _supplyDateMeta,
        supplyDate.isAcceptableOrUnknown(data['supply_date']!, _supplyDateMeta),
      );
    } else if (isInserting) {
      context.missing(_supplyDateMeta);
    }
    if (data.containsKey('due_days')) {
      context.handle(
        _dueDaysMeta,
        dueDays.isAcceptableOrUnknown(data['due_days']!, _dueDaysMeta),
      );
    } else if (isInserting) {
      context.missing(_dueDaysMeta);
    }
    if (data.containsKey('due_date')) {
      context.handle(
        _dueDateMeta,
        dueDate.isAcceptableOrUnknown(data['due_date']!, _dueDateMeta),
      );
    } else if (isInserting) {
      context.missing(_dueDateMeta);
    }
    if (data.containsKey('rate_paise_per_metre')) {
      context.handle(
        _ratePaisePerMetreMeta,
        ratePaisePerMetre.isAcceptableOrUnknown(
          data['rate_paise_per_metre']!,
          _ratePaisePerMetreMeta,
        ),
      );
    }
    if (data.containsKey('place_of_supply_state')) {
      context.handle(
        _placeOfSupplyStateMeta,
        placeOfSupplyState.isAcceptableOrUnknown(
          data['place_of_supply_state']!,
          _placeOfSupplyStateMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_placeOfSupplyStateMeta);
    }
    if (data.containsKey('place_of_supply_state_code')) {
      context.handle(
        _placeOfSupplyStateCodeMeta,
        placeOfSupplyStateCode.isAcceptableOrUnknown(
          data['place_of_supply_state_code']!,
          _placeOfSupplyStateCodeMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_placeOfSupplyStateCodeMeta);
    }
    if (data.containsKey('bill_remark')) {
      context.handle(
        _billRemarkMeta,
        billRemark.isAcceptableOrUnknown(data['bill_remark']!, _billRemarkMeta),
      );
    }
    if (data.containsKey('taxable_amount_paise')) {
      context.handle(
        _taxableAmountPaiseMeta,
        taxableAmountPaise.isAcceptableOrUnknown(
          data['taxable_amount_paise']!,
          _taxableAmountPaiseMeta,
        ),
      );
    }
    if (data.containsKey('cgst_paise')) {
      context.handle(
        _cgstPaiseMeta,
        cgstPaise.isAcceptableOrUnknown(data['cgst_paise']!, _cgstPaiseMeta),
      );
    }
    if (data.containsKey('sgst_paise')) {
      context.handle(
        _sgstPaiseMeta,
        sgstPaise.isAcceptableOrUnknown(data['sgst_paise']!, _sgstPaiseMeta),
      );
    }
    if (data.containsKey('igst_paise')) {
      context.handle(
        _igstPaiseMeta,
        igstPaise.isAcceptableOrUnknown(data['igst_paise']!, _igstPaiseMeta),
      );
    }
    if (data.containsKey('pre_round_total_paise')) {
      context.handle(
        _preRoundTotalPaiseMeta,
        preRoundTotalPaise.isAcceptableOrUnknown(
          data['pre_round_total_paise']!,
          _preRoundTotalPaiseMeta,
        ),
      );
    }
    if (data.containsKey('round_off_paise')) {
      context.handle(
        _roundOffPaiseMeta,
        roundOffPaise.isAcceptableOrUnknown(
          data['round_off_paise']!,
          _roundOffPaiseMeta,
        ),
      );
    }
    if (data.containsKey('final_amount_paise')) {
      context.handle(
        _finalAmountPaiseMeta,
        finalAmountPaise.isAcceptableOrUnknown(
          data['final_amount_paise']!,
          _finalAmountPaiseMeta,
        ),
      );
    }
    if (data.containsKey('amount_in_words')) {
      context.handle(
        _amountInWordsMeta,
        amountInWords.isAcceptableOrUnknown(
          data['amount_in_words']!,
          _amountInWordsMeta,
        ),
      );
    }
    if (data.containsKey('sale_average_rate_millis')) {
      context.handle(
        _saleAverageRateMillisMeta,
        saleAverageRateMillis.isAcceptableOrUnknown(
          data['sale_average_rate_millis']!,
          _saleAverageRateMillisMeta,
        ),
      );
    }
    if (data.containsKey('cancellation_reason')) {
      context.handle(
        _cancellationReasonMeta,
        cancellationReason.isAcceptableOrUnknown(
          data['cancellation_reason']!,
          _cancellationReasonMeta,
        ),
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
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    if (data.containsKey('finalised_at')) {
      context.handle(
        _finalisedAtMeta,
        finalisedAt.isAcceptableOrUnknown(
          data['finalised_at']!,
          _finalisedAtMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {financialYear, documentNumber},
  ];
  @override
  BillRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return BillRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      challanId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}challan_id'],
      )!,
      financialYear: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}financial_year'],
      )!,
      documentNumber: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}document_number'],
      )!,
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      currentRevision: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}current_revision'],
      )!,
      companyProfileVersionId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}company_profile_version_id'],
      )!,
      companySnapshotJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}company_snapshot_json'],
      )!,
      partyId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}party_id'],
      ),
      normalizedPartyName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}normalized_party_name'],
      )!,
      partySnapshotJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}party_snapshot_json'],
      )!,
      brokerId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}broker_id'],
      ),
      brokerNameSnapshot: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}broker_name_snapshot'],
      ),
      qualityId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}quality_id'],
      ),
      qualitySnapshotJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}quality_snapshot_json'],
      )!,
      challanDate: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}challan_date'],
      )!,
      totalTaka: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}total_taka'],
      )!,
      totalMetresHundredths: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}total_metres_hundredths'],
      )!,
      billDate: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}bill_date'],
      )!,
      supplyDate: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}supply_date'],
      )!,
      dueDays: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}due_days'],
      )!,
      dueDate: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}due_date'],
      )!,
      ratePaisePerMetre: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}rate_paise_per_metre'],
      ),
      placeOfSupplyState: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}place_of_supply_state'],
      )!,
      placeOfSupplyStateCode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}place_of_supply_state_code'],
      )!,
      billRemark: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}bill_remark'],
      ),
      taxableAmountPaise: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}taxable_amount_paise'],
      ),
      cgstPaise: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}cgst_paise'],
      ),
      sgstPaise: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sgst_paise'],
      ),
      igstPaise: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}igst_paise'],
      ),
      preRoundTotalPaise: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}pre_round_total_paise'],
      ),
      roundOffPaise: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}round_off_paise'],
      ),
      finalAmountPaise: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}final_amount_paise'],
      ),
      amountInWords: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}amount_in_words'],
      ),
      saleAverageRateMillis: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sale_average_rate_millis'],
      ),
      cancellationReason: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}cancellation_reason'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      finalisedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}finalised_at'],
      ),
    );
  }

  @override
  $BillsTable createAlias(String alias) {
    return $BillsTable(attachedDatabase, alias);
  }
}

class BillRow extends DataClass implements Insertable<BillRow> {
  final int id;
  final int challanId;
  final String financialYear;
  final int documentNumber;
  final String status;
  final int currentRevision;
  final int companyProfileVersionId;
  final String companySnapshotJson;
  final int? partyId;
  final String normalizedPartyName;
  final String partySnapshotJson;
  final int? brokerId;
  final String? brokerNameSnapshot;
  final int? qualityId;
  final String qualitySnapshotJson;
  final DateTime challanDate;
  final int totalTaka;
  final int totalMetresHundredths;
  final DateTime billDate;
  final DateTime supplyDate;
  final int dueDays;
  final DateTime dueDate;
  final int? ratePaisePerMetre;
  final String placeOfSupplyState;
  final String placeOfSupplyStateCode;
  final String? billRemark;
  final int? taxableAmountPaise;
  final int? cgstPaise;
  final int? sgstPaise;
  final int? igstPaise;
  final int? preRoundTotalPaise;
  final int? roundOffPaise;
  final int? finalAmountPaise;
  final String? amountInWords;
  final int? saleAverageRateMillis;
  final String? cancellationReason;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? finalisedAt;
  const BillRow({
    required this.id,
    required this.challanId,
    required this.financialYear,
    required this.documentNumber,
    required this.status,
    required this.currentRevision,
    required this.companyProfileVersionId,
    required this.companySnapshotJson,
    this.partyId,
    required this.normalizedPartyName,
    required this.partySnapshotJson,
    this.brokerId,
    this.brokerNameSnapshot,
    this.qualityId,
    required this.qualitySnapshotJson,
    required this.challanDate,
    required this.totalTaka,
    required this.totalMetresHundredths,
    required this.billDate,
    required this.supplyDate,
    required this.dueDays,
    required this.dueDate,
    this.ratePaisePerMetre,
    required this.placeOfSupplyState,
    required this.placeOfSupplyStateCode,
    this.billRemark,
    this.taxableAmountPaise,
    this.cgstPaise,
    this.sgstPaise,
    this.igstPaise,
    this.preRoundTotalPaise,
    this.roundOffPaise,
    this.finalAmountPaise,
    this.amountInWords,
    this.saleAverageRateMillis,
    this.cancellationReason,
    required this.createdAt,
    required this.updatedAt,
    this.finalisedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['challan_id'] = Variable<int>(challanId);
    map['financial_year'] = Variable<String>(financialYear);
    map['document_number'] = Variable<int>(documentNumber);
    map['status'] = Variable<String>(status);
    map['current_revision'] = Variable<int>(currentRevision);
    map['company_profile_version_id'] = Variable<int>(companyProfileVersionId);
    map['company_snapshot_json'] = Variable<String>(companySnapshotJson);
    if (!nullToAbsent || partyId != null) {
      map['party_id'] = Variable<int>(partyId);
    }
    map['normalized_party_name'] = Variable<String>(normalizedPartyName);
    map['party_snapshot_json'] = Variable<String>(partySnapshotJson);
    if (!nullToAbsent || brokerId != null) {
      map['broker_id'] = Variable<int>(brokerId);
    }
    if (!nullToAbsent || brokerNameSnapshot != null) {
      map['broker_name_snapshot'] = Variable<String>(brokerNameSnapshot);
    }
    if (!nullToAbsent || qualityId != null) {
      map['quality_id'] = Variable<int>(qualityId);
    }
    map['quality_snapshot_json'] = Variable<String>(qualitySnapshotJson);
    map['challan_date'] = Variable<DateTime>(challanDate);
    map['total_taka'] = Variable<int>(totalTaka);
    map['total_metres_hundredths'] = Variable<int>(totalMetresHundredths);
    map['bill_date'] = Variable<DateTime>(billDate);
    map['supply_date'] = Variable<DateTime>(supplyDate);
    map['due_days'] = Variable<int>(dueDays);
    map['due_date'] = Variable<DateTime>(dueDate);
    if (!nullToAbsent || ratePaisePerMetre != null) {
      map['rate_paise_per_metre'] = Variable<int>(ratePaisePerMetre);
    }
    map['place_of_supply_state'] = Variable<String>(placeOfSupplyState);
    map['place_of_supply_state_code'] = Variable<String>(
      placeOfSupplyStateCode,
    );
    if (!nullToAbsent || billRemark != null) {
      map['bill_remark'] = Variable<String>(billRemark);
    }
    if (!nullToAbsent || taxableAmountPaise != null) {
      map['taxable_amount_paise'] = Variable<int>(taxableAmountPaise);
    }
    if (!nullToAbsent || cgstPaise != null) {
      map['cgst_paise'] = Variable<int>(cgstPaise);
    }
    if (!nullToAbsent || sgstPaise != null) {
      map['sgst_paise'] = Variable<int>(sgstPaise);
    }
    if (!nullToAbsent || igstPaise != null) {
      map['igst_paise'] = Variable<int>(igstPaise);
    }
    if (!nullToAbsent || preRoundTotalPaise != null) {
      map['pre_round_total_paise'] = Variable<int>(preRoundTotalPaise);
    }
    if (!nullToAbsent || roundOffPaise != null) {
      map['round_off_paise'] = Variable<int>(roundOffPaise);
    }
    if (!nullToAbsent || finalAmountPaise != null) {
      map['final_amount_paise'] = Variable<int>(finalAmountPaise);
    }
    if (!nullToAbsent || amountInWords != null) {
      map['amount_in_words'] = Variable<String>(amountInWords);
    }
    if (!nullToAbsent || saleAverageRateMillis != null) {
      map['sale_average_rate_millis'] = Variable<int>(saleAverageRateMillis);
    }
    if (!nullToAbsent || cancellationReason != null) {
      map['cancellation_reason'] = Variable<String>(cancellationReason);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    if (!nullToAbsent || finalisedAt != null) {
      map['finalised_at'] = Variable<DateTime>(finalisedAt);
    }
    return map;
  }

  BillsCompanion toCompanion(bool nullToAbsent) {
    return BillsCompanion(
      id: Value(id),
      challanId: Value(challanId),
      financialYear: Value(financialYear),
      documentNumber: Value(documentNumber),
      status: Value(status),
      currentRevision: Value(currentRevision),
      companyProfileVersionId: Value(companyProfileVersionId),
      companySnapshotJson: Value(companySnapshotJson),
      partyId: partyId == null && nullToAbsent
          ? const Value.absent()
          : Value(partyId),
      normalizedPartyName: Value(normalizedPartyName),
      partySnapshotJson: Value(partySnapshotJson),
      brokerId: brokerId == null && nullToAbsent
          ? const Value.absent()
          : Value(brokerId),
      brokerNameSnapshot: brokerNameSnapshot == null && nullToAbsent
          ? const Value.absent()
          : Value(brokerNameSnapshot),
      qualityId: qualityId == null && nullToAbsent
          ? const Value.absent()
          : Value(qualityId),
      qualitySnapshotJson: Value(qualitySnapshotJson),
      challanDate: Value(challanDate),
      totalTaka: Value(totalTaka),
      totalMetresHundredths: Value(totalMetresHundredths),
      billDate: Value(billDate),
      supplyDate: Value(supplyDate),
      dueDays: Value(dueDays),
      dueDate: Value(dueDate),
      ratePaisePerMetre: ratePaisePerMetre == null && nullToAbsent
          ? const Value.absent()
          : Value(ratePaisePerMetre),
      placeOfSupplyState: Value(placeOfSupplyState),
      placeOfSupplyStateCode: Value(placeOfSupplyStateCode),
      billRemark: billRemark == null && nullToAbsent
          ? const Value.absent()
          : Value(billRemark),
      taxableAmountPaise: taxableAmountPaise == null && nullToAbsent
          ? const Value.absent()
          : Value(taxableAmountPaise),
      cgstPaise: cgstPaise == null && nullToAbsent
          ? const Value.absent()
          : Value(cgstPaise),
      sgstPaise: sgstPaise == null && nullToAbsent
          ? const Value.absent()
          : Value(sgstPaise),
      igstPaise: igstPaise == null && nullToAbsent
          ? const Value.absent()
          : Value(igstPaise),
      preRoundTotalPaise: preRoundTotalPaise == null && nullToAbsent
          ? const Value.absent()
          : Value(preRoundTotalPaise),
      roundOffPaise: roundOffPaise == null && nullToAbsent
          ? const Value.absent()
          : Value(roundOffPaise),
      finalAmountPaise: finalAmountPaise == null && nullToAbsent
          ? const Value.absent()
          : Value(finalAmountPaise),
      amountInWords: amountInWords == null && nullToAbsent
          ? const Value.absent()
          : Value(amountInWords),
      saleAverageRateMillis: saleAverageRateMillis == null && nullToAbsent
          ? const Value.absent()
          : Value(saleAverageRateMillis),
      cancellationReason: cancellationReason == null && nullToAbsent
          ? const Value.absent()
          : Value(cancellationReason),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
      finalisedAt: finalisedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(finalisedAt),
    );
  }

  factory BillRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return BillRow(
      id: serializer.fromJson<int>(json['id']),
      challanId: serializer.fromJson<int>(json['challanId']),
      financialYear: serializer.fromJson<String>(json['financialYear']),
      documentNumber: serializer.fromJson<int>(json['documentNumber']),
      status: serializer.fromJson<String>(json['status']),
      currentRevision: serializer.fromJson<int>(json['currentRevision']),
      companyProfileVersionId: serializer.fromJson<int>(
        json['companyProfileVersionId'],
      ),
      companySnapshotJson: serializer.fromJson<String>(
        json['companySnapshotJson'],
      ),
      partyId: serializer.fromJson<int?>(json['partyId']),
      normalizedPartyName: serializer.fromJson<String>(
        json['normalizedPartyName'],
      ),
      partySnapshotJson: serializer.fromJson<String>(json['partySnapshotJson']),
      brokerId: serializer.fromJson<int?>(json['brokerId']),
      brokerNameSnapshot: serializer.fromJson<String?>(
        json['brokerNameSnapshot'],
      ),
      qualityId: serializer.fromJson<int?>(json['qualityId']),
      qualitySnapshotJson: serializer.fromJson<String>(
        json['qualitySnapshotJson'],
      ),
      challanDate: serializer.fromJson<DateTime>(json['challanDate']),
      totalTaka: serializer.fromJson<int>(json['totalTaka']),
      totalMetresHundredths: serializer.fromJson<int>(
        json['totalMetresHundredths'],
      ),
      billDate: serializer.fromJson<DateTime>(json['billDate']),
      supplyDate: serializer.fromJson<DateTime>(json['supplyDate']),
      dueDays: serializer.fromJson<int>(json['dueDays']),
      dueDate: serializer.fromJson<DateTime>(json['dueDate']),
      ratePaisePerMetre: serializer.fromJson<int?>(json['ratePaisePerMetre']),
      placeOfSupplyState: serializer.fromJson<String>(
        json['placeOfSupplyState'],
      ),
      placeOfSupplyStateCode: serializer.fromJson<String>(
        json['placeOfSupplyStateCode'],
      ),
      billRemark: serializer.fromJson<String?>(json['billRemark']),
      taxableAmountPaise: serializer.fromJson<int?>(json['taxableAmountPaise']),
      cgstPaise: serializer.fromJson<int?>(json['cgstPaise']),
      sgstPaise: serializer.fromJson<int?>(json['sgstPaise']),
      igstPaise: serializer.fromJson<int?>(json['igstPaise']),
      preRoundTotalPaise: serializer.fromJson<int?>(json['preRoundTotalPaise']),
      roundOffPaise: serializer.fromJson<int?>(json['roundOffPaise']),
      finalAmountPaise: serializer.fromJson<int?>(json['finalAmountPaise']),
      amountInWords: serializer.fromJson<String?>(json['amountInWords']),
      saleAverageRateMillis: serializer.fromJson<int?>(
        json['saleAverageRateMillis'],
      ),
      cancellationReason: serializer.fromJson<String?>(
        json['cancellationReason'],
      ),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      finalisedAt: serializer.fromJson<DateTime?>(json['finalisedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'challanId': serializer.toJson<int>(challanId),
      'financialYear': serializer.toJson<String>(financialYear),
      'documentNumber': serializer.toJson<int>(documentNumber),
      'status': serializer.toJson<String>(status),
      'currentRevision': serializer.toJson<int>(currentRevision),
      'companyProfileVersionId': serializer.toJson<int>(
        companyProfileVersionId,
      ),
      'companySnapshotJson': serializer.toJson<String>(companySnapshotJson),
      'partyId': serializer.toJson<int?>(partyId),
      'normalizedPartyName': serializer.toJson<String>(normalizedPartyName),
      'partySnapshotJson': serializer.toJson<String>(partySnapshotJson),
      'brokerId': serializer.toJson<int?>(brokerId),
      'brokerNameSnapshot': serializer.toJson<String?>(brokerNameSnapshot),
      'qualityId': serializer.toJson<int?>(qualityId),
      'qualitySnapshotJson': serializer.toJson<String>(qualitySnapshotJson),
      'challanDate': serializer.toJson<DateTime>(challanDate),
      'totalTaka': serializer.toJson<int>(totalTaka),
      'totalMetresHundredths': serializer.toJson<int>(totalMetresHundredths),
      'billDate': serializer.toJson<DateTime>(billDate),
      'supplyDate': serializer.toJson<DateTime>(supplyDate),
      'dueDays': serializer.toJson<int>(dueDays),
      'dueDate': serializer.toJson<DateTime>(dueDate),
      'ratePaisePerMetre': serializer.toJson<int?>(ratePaisePerMetre),
      'placeOfSupplyState': serializer.toJson<String>(placeOfSupplyState),
      'placeOfSupplyStateCode': serializer.toJson<String>(
        placeOfSupplyStateCode,
      ),
      'billRemark': serializer.toJson<String?>(billRemark),
      'taxableAmountPaise': serializer.toJson<int?>(taxableAmountPaise),
      'cgstPaise': serializer.toJson<int?>(cgstPaise),
      'sgstPaise': serializer.toJson<int?>(sgstPaise),
      'igstPaise': serializer.toJson<int?>(igstPaise),
      'preRoundTotalPaise': serializer.toJson<int?>(preRoundTotalPaise),
      'roundOffPaise': serializer.toJson<int?>(roundOffPaise),
      'finalAmountPaise': serializer.toJson<int?>(finalAmountPaise),
      'amountInWords': serializer.toJson<String?>(amountInWords),
      'saleAverageRateMillis': serializer.toJson<int?>(saleAverageRateMillis),
      'cancellationReason': serializer.toJson<String?>(cancellationReason),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'finalisedAt': serializer.toJson<DateTime?>(finalisedAt),
    };
  }

  BillRow copyWith({
    int? id,
    int? challanId,
    String? financialYear,
    int? documentNumber,
    String? status,
    int? currentRevision,
    int? companyProfileVersionId,
    String? companySnapshotJson,
    Value<int?> partyId = const Value.absent(),
    String? normalizedPartyName,
    String? partySnapshotJson,
    Value<int?> brokerId = const Value.absent(),
    Value<String?> brokerNameSnapshot = const Value.absent(),
    Value<int?> qualityId = const Value.absent(),
    String? qualitySnapshotJson,
    DateTime? challanDate,
    int? totalTaka,
    int? totalMetresHundredths,
    DateTime? billDate,
    DateTime? supplyDate,
    int? dueDays,
    DateTime? dueDate,
    Value<int?> ratePaisePerMetre = const Value.absent(),
    String? placeOfSupplyState,
    String? placeOfSupplyStateCode,
    Value<String?> billRemark = const Value.absent(),
    Value<int?> taxableAmountPaise = const Value.absent(),
    Value<int?> cgstPaise = const Value.absent(),
    Value<int?> sgstPaise = const Value.absent(),
    Value<int?> igstPaise = const Value.absent(),
    Value<int?> preRoundTotalPaise = const Value.absent(),
    Value<int?> roundOffPaise = const Value.absent(),
    Value<int?> finalAmountPaise = const Value.absent(),
    Value<String?> amountInWords = const Value.absent(),
    Value<int?> saleAverageRateMillis = const Value.absent(),
    Value<String?> cancellationReason = const Value.absent(),
    DateTime? createdAt,
    DateTime? updatedAt,
    Value<DateTime?> finalisedAt = const Value.absent(),
  }) => BillRow(
    id: id ?? this.id,
    challanId: challanId ?? this.challanId,
    financialYear: financialYear ?? this.financialYear,
    documentNumber: documentNumber ?? this.documentNumber,
    status: status ?? this.status,
    currentRevision: currentRevision ?? this.currentRevision,
    companyProfileVersionId:
        companyProfileVersionId ?? this.companyProfileVersionId,
    companySnapshotJson: companySnapshotJson ?? this.companySnapshotJson,
    partyId: partyId.present ? partyId.value : this.partyId,
    normalizedPartyName: normalizedPartyName ?? this.normalizedPartyName,
    partySnapshotJson: partySnapshotJson ?? this.partySnapshotJson,
    brokerId: brokerId.present ? brokerId.value : this.brokerId,
    brokerNameSnapshot: brokerNameSnapshot.present
        ? brokerNameSnapshot.value
        : this.brokerNameSnapshot,
    qualityId: qualityId.present ? qualityId.value : this.qualityId,
    qualitySnapshotJson: qualitySnapshotJson ?? this.qualitySnapshotJson,
    challanDate: challanDate ?? this.challanDate,
    totalTaka: totalTaka ?? this.totalTaka,
    totalMetresHundredths: totalMetresHundredths ?? this.totalMetresHundredths,
    billDate: billDate ?? this.billDate,
    supplyDate: supplyDate ?? this.supplyDate,
    dueDays: dueDays ?? this.dueDays,
    dueDate: dueDate ?? this.dueDate,
    ratePaisePerMetre: ratePaisePerMetre.present
        ? ratePaisePerMetre.value
        : this.ratePaisePerMetre,
    placeOfSupplyState: placeOfSupplyState ?? this.placeOfSupplyState,
    placeOfSupplyStateCode:
        placeOfSupplyStateCode ?? this.placeOfSupplyStateCode,
    billRemark: billRemark.present ? billRemark.value : this.billRemark,
    taxableAmountPaise: taxableAmountPaise.present
        ? taxableAmountPaise.value
        : this.taxableAmountPaise,
    cgstPaise: cgstPaise.present ? cgstPaise.value : this.cgstPaise,
    sgstPaise: sgstPaise.present ? sgstPaise.value : this.sgstPaise,
    igstPaise: igstPaise.present ? igstPaise.value : this.igstPaise,
    preRoundTotalPaise: preRoundTotalPaise.present
        ? preRoundTotalPaise.value
        : this.preRoundTotalPaise,
    roundOffPaise: roundOffPaise.present
        ? roundOffPaise.value
        : this.roundOffPaise,
    finalAmountPaise: finalAmountPaise.present
        ? finalAmountPaise.value
        : this.finalAmountPaise,
    amountInWords: amountInWords.present
        ? amountInWords.value
        : this.amountInWords,
    saleAverageRateMillis: saleAverageRateMillis.present
        ? saleAverageRateMillis.value
        : this.saleAverageRateMillis,
    cancellationReason: cancellationReason.present
        ? cancellationReason.value
        : this.cancellationReason,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    finalisedAt: finalisedAt.present ? finalisedAt.value : this.finalisedAt,
  );
  BillRow copyWithCompanion(BillsCompanion data) {
    return BillRow(
      id: data.id.present ? data.id.value : this.id,
      challanId: data.challanId.present ? data.challanId.value : this.challanId,
      financialYear: data.financialYear.present
          ? data.financialYear.value
          : this.financialYear,
      documentNumber: data.documentNumber.present
          ? data.documentNumber.value
          : this.documentNumber,
      status: data.status.present ? data.status.value : this.status,
      currentRevision: data.currentRevision.present
          ? data.currentRevision.value
          : this.currentRevision,
      companyProfileVersionId: data.companyProfileVersionId.present
          ? data.companyProfileVersionId.value
          : this.companyProfileVersionId,
      companySnapshotJson: data.companySnapshotJson.present
          ? data.companySnapshotJson.value
          : this.companySnapshotJson,
      partyId: data.partyId.present ? data.partyId.value : this.partyId,
      normalizedPartyName: data.normalizedPartyName.present
          ? data.normalizedPartyName.value
          : this.normalizedPartyName,
      partySnapshotJson: data.partySnapshotJson.present
          ? data.partySnapshotJson.value
          : this.partySnapshotJson,
      brokerId: data.brokerId.present ? data.brokerId.value : this.brokerId,
      brokerNameSnapshot: data.brokerNameSnapshot.present
          ? data.brokerNameSnapshot.value
          : this.brokerNameSnapshot,
      qualityId: data.qualityId.present ? data.qualityId.value : this.qualityId,
      qualitySnapshotJson: data.qualitySnapshotJson.present
          ? data.qualitySnapshotJson.value
          : this.qualitySnapshotJson,
      challanDate: data.challanDate.present
          ? data.challanDate.value
          : this.challanDate,
      totalTaka: data.totalTaka.present ? data.totalTaka.value : this.totalTaka,
      totalMetresHundredths: data.totalMetresHundredths.present
          ? data.totalMetresHundredths.value
          : this.totalMetresHundredths,
      billDate: data.billDate.present ? data.billDate.value : this.billDate,
      supplyDate: data.supplyDate.present
          ? data.supplyDate.value
          : this.supplyDate,
      dueDays: data.dueDays.present ? data.dueDays.value : this.dueDays,
      dueDate: data.dueDate.present ? data.dueDate.value : this.dueDate,
      ratePaisePerMetre: data.ratePaisePerMetre.present
          ? data.ratePaisePerMetre.value
          : this.ratePaisePerMetre,
      placeOfSupplyState: data.placeOfSupplyState.present
          ? data.placeOfSupplyState.value
          : this.placeOfSupplyState,
      placeOfSupplyStateCode: data.placeOfSupplyStateCode.present
          ? data.placeOfSupplyStateCode.value
          : this.placeOfSupplyStateCode,
      billRemark: data.billRemark.present
          ? data.billRemark.value
          : this.billRemark,
      taxableAmountPaise: data.taxableAmountPaise.present
          ? data.taxableAmountPaise.value
          : this.taxableAmountPaise,
      cgstPaise: data.cgstPaise.present ? data.cgstPaise.value : this.cgstPaise,
      sgstPaise: data.sgstPaise.present ? data.sgstPaise.value : this.sgstPaise,
      igstPaise: data.igstPaise.present ? data.igstPaise.value : this.igstPaise,
      preRoundTotalPaise: data.preRoundTotalPaise.present
          ? data.preRoundTotalPaise.value
          : this.preRoundTotalPaise,
      roundOffPaise: data.roundOffPaise.present
          ? data.roundOffPaise.value
          : this.roundOffPaise,
      finalAmountPaise: data.finalAmountPaise.present
          ? data.finalAmountPaise.value
          : this.finalAmountPaise,
      amountInWords: data.amountInWords.present
          ? data.amountInWords.value
          : this.amountInWords,
      saleAverageRateMillis: data.saleAverageRateMillis.present
          ? data.saleAverageRateMillis.value
          : this.saleAverageRateMillis,
      cancellationReason: data.cancellationReason.present
          ? data.cancellationReason.value
          : this.cancellationReason,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      finalisedAt: data.finalisedAt.present
          ? data.finalisedAt.value
          : this.finalisedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('BillRow(')
          ..write('id: $id, ')
          ..write('challanId: $challanId, ')
          ..write('financialYear: $financialYear, ')
          ..write('documentNumber: $documentNumber, ')
          ..write('status: $status, ')
          ..write('currentRevision: $currentRevision, ')
          ..write('companyProfileVersionId: $companyProfileVersionId, ')
          ..write('companySnapshotJson: $companySnapshotJson, ')
          ..write('partyId: $partyId, ')
          ..write('normalizedPartyName: $normalizedPartyName, ')
          ..write('partySnapshotJson: $partySnapshotJson, ')
          ..write('brokerId: $brokerId, ')
          ..write('brokerNameSnapshot: $brokerNameSnapshot, ')
          ..write('qualityId: $qualityId, ')
          ..write('qualitySnapshotJson: $qualitySnapshotJson, ')
          ..write('challanDate: $challanDate, ')
          ..write('totalTaka: $totalTaka, ')
          ..write('totalMetresHundredths: $totalMetresHundredths, ')
          ..write('billDate: $billDate, ')
          ..write('supplyDate: $supplyDate, ')
          ..write('dueDays: $dueDays, ')
          ..write('dueDate: $dueDate, ')
          ..write('ratePaisePerMetre: $ratePaisePerMetre, ')
          ..write('placeOfSupplyState: $placeOfSupplyState, ')
          ..write('placeOfSupplyStateCode: $placeOfSupplyStateCode, ')
          ..write('billRemark: $billRemark, ')
          ..write('taxableAmountPaise: $taxableAmountPaise, ')
          ..write('cgstPaise: $cgstPaise, ')
          ..write('sgstPaise: $sgstPaise, ')
          ..write('igstPaise: $igstPaise, ')
          ..write('preRoundTotalPaise: $preRoundTotalPaise, ')
          ..write('roundOffPaise: $roundOffPaise, ')
          ..write('finalAmountPaise: $finalAmountPaise, ')
          ..write('amountInWords: $amountInWords, ')
          ..write('saleAverageRateMillis: $saleAverageRateMillis, ')
          ..write('cancellationReason: $cancellationReason, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('finalisedAt: $finalisedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hashAll([
    id,
    challanId,
    financialYear,
    documentNumber,
    status,
    currentRevision,
    companyProfileVersionId,
    companySnapshotJson,
    partyId,
    normalizedPartyName,
    partySnapshotJson,
    brokerId,
    brokerNameSnapshot,
    qualityId,
    qualitySnapshotJson,
    challanDate,
    totalTaka,
    totalMetresHundredths,
    billDate,
    supplyDate,
    dueDays,
    dueDate,
    ratePaisePerMetre,
    placeOfSupplyState,
    placeOfSupplyStateCode,
    billRemark,
    taxableAmountPaise,
    cgstPaise,
    sgstPaise,
    igstPaise,
    preRoundTotalPaise,
    roundOffPaise,
    finalAmountPaise,
    amountInWords,
    saleAverageRateMillis,
    cancellationReason,
    createdAt,
    updatedAt,
    finalisedAt,
  ]);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is BillRow &&
          other.id == this.id &&
          other.challanId == this.challanId &&
          other.financialYear == this.financialYear &&
          other.documentNumber == this.documentNumber &&
          other.status == this.status &&
          other.currentRevision == this.currentRevision &&
          other.companyProfileVersionId == this.companyProfileVersionId &&
          other.companySnapshotJson == this.companySnapshotJson &&
          other.partyId == this.partyId &&
          other.normalizedPartyName == this.normalizedPartyName &&
          other.partySnapshotJson == this.partySnapshotJson &&
          other.brokerId == this.brokerId &&
          other.brokerNameSnapshot == this.brokerNameSnapshot &&
          other.qualityId == this.qualityId &&
          other.qualitySnapshotJson == this.qualitySnapshotJson &&
          other.challanDate == this.challanDate &&
          other.totalTaka == this.totalTaka &&
          other.totalMetresHundredths == this.totalMetresHundredths &&
          other.billDate == this.billDate &&
          other.supplyDate == this.supplyDate &&
          other.dueDays == this.dueDays &&
          other.dueDate == this.dueDate &&
          other.ratePaisePerMetre == this.ratePaisePerMetre &&
          other.placeOfSupplyState == this.placeOfSupplyState &&
          other.placeOfSupplyStateCode == this.placeOfSupplyStateCode &&
          other.billRemark == this.billRemark &&
          other.taxableAmountPaise == this.taxableAmountPaise &&
          other.cgstPaise == this.cgstPaise &&
          other.sgstPaise == this.sgstPaise &&
          other.igstPaise == this.igstPaise &&
          other.preRoundTotalPaise == this.preRoundTotalPaise &&
          other.roundOffPaise == this.roundOffPaise &&
          other.finalAmountPaise == this.finalAmountPaise &&
          other.amountInWords == this.amountInWords &&
          other.saleAverageRateMillis == this.saleAverageRateMillis &&
          other.cancellationReason == this.cancellationReason &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt &&
          other.finalisedAt == this.finalisedAt);
}

class BillsCompanion extends UpdateCompanion<BillRow> {
  final Value<int> id;
  final Value<int> challanId;
  final Value<String> financialYear;
  final Value<int> documentNumber;
  final Value<String> status;
  final Value<int> currentRevision;
  final Value<int> companyProfileVersionId;
  final Value<String> companySnapshotJson;
  final Value<int?> partyId;
  final Value<String> normalizedPartyName;
  final Value<String> partySnapshotJson;
  final Value<int?> brokerId;
  final Value<String?> brokerNameSnapshot;
  final Value<int?> qualityId;
  final Value<String> qualitySnapshotJson;
  final Value<DateTime> challanDate;
  final Value<int> totalTaka;
  final Value<int> totalMetresHundredths;
  final Value<DateTime> billDate;
  final Value<DateTime> supplyDate;
  final Value<int> dueDays;
  final Value<DateTime> dueDate;
  final Value<int?> ratePaisePerMetre;
  final Value<String> placeOfSupplyState;
  final Value<String> placeOfSupplyStateCode;
  final Value<String?> billRemark;
  final Value<int?> taxableAmountPaise;
  final Value<int?> cgstPaise;
  final Value<int?> sgstPaise;
  final Value<int?> igstPaise;
  final Value<int?> preRoundTotalPaise;
  final Value<int?> roundOffPaise;
  final Value<int?> finalAmountPaise;
  final Value<String?> amountInWords;
  final Value<int?> saleAverageRateMillis;
  final Value<String?> cancellationReason;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<DateTime?> finalisedAt;
  const BillsCompanion({
    this.id = const Value.absent(),
    this.challanId = const Value.absent(),
    this.financialYear = const Value.absent(),
    this.documentNumber = const Value.absent(),
    this.status = const Value.absent(),
    this.currentRevision = const Value.absent(),
    this.companyProfileVersionId = const Value.absent(),
    this.companySnapshotJson = const Value.absent(),
    this.partyId = const Value.absent(),
    this.normalizedPartyName = const Value.absent(),
    this.partySnapshotJson = const Value.absent(),
    this.brokerId = const Value.absent(),
    this.brokerNameSnapshot = const Value.absent(),
    this.qualityId = const Value.absent(),
    this.qualitySnapshotJson = const Value.absent(),
    this.challanDate = const Value.absent(),
    this.totalTaka = const Value.absent(),
    this.totalMetresHundredths = const Value.absent(),
    this.billDate = const Value.absent(),
    this.supplyDate = const Value.absent(),
    this.dueDays = const Value.absent(),
    this.dueDate = const Value.absent(),
    this.ratePaisePerMetre = const Value.absent(),
    this.placeOfSupplyState = const Value.absent(),
    this.placeOfSupplyStateCode = const Value.absent(),
    this.billRemark = const Value.absent(),
    this.taxableAmountPaise = const Value.absent(),
    this.cgstPaise = const Value.absent(),
    this.sgstPaise = const Value.absent(),
    this.igstPaise = const Value.absent(),
    this.preRoundTotalPaise = const Value.absent(),
    this.roundOffPaise = const Value.absent(),
    this.finalAmountPaise = const Value.absent(),
    this.amountInWords = const Value.absent(),
    this.saleAverageRateMillis = const Value.absent(),
    this.cancellationReason = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.finalisedAt = const Value.absent(),
  });
  BillsCompanion.insert({
    this.id = const Value.absent(),
    required int challanId,
    required String financialYear,
    required int documentNumber,
    required String status,
    this.currentRevision = const Value.absent(),
    required int companyProfileVersionId,
    required String companySnapshotJson,
    this.partyId = const Value.absent(),
    required String normalizedPartyName,
    required String partySnapshotJson,
    this.brokerId = const Value.absent(),
    this.brokerNameSnapshot = const Value.absent(),
    this.qualityId = const Value.absent(),
    required String qualitySnapshotJson,
    required DateTime challanDate,
    required int totalTaka,
    required int totalMetresHundredths,
    required DateTime billDate,
    required DateTime supplyDate,
    required int dueDays,
    required DateTime dueDate,
    this.ratePaisePerMetre = const Value.absent(),
    required String placeOfSupplyState,
    required String placeOfSupplyStateCode,
    this.billRemark = const Value.absent(),
    this.taxableAmountPaise = const Value.absent(),
    this.cgstPaise = const Value.absent(),
    this.sgstPaise = const Value.absent(),
    this.igstPaise = const Value.absent(),
    this.preRoundTotalPaise = const Value.absent(),
    this.roundOffPaise = const Value.absent(),
    this.finalAmountPaise = const Value.absent(),
    this.amountInWords = const Value.absent(),
    this.saleAverageRateMillis = const Value.absent(),
    this.cancellationReason = const Value.absent(),
    required DateTime createdAt,
    required DateTime updatedAt,
    this.finalisedAt = const Value.absent(),
  }) : challanId = Value(challanId),
       financialYear = Value(financialYear),
       documentNumber = Value(documentNumber),
       status = Value(status),
       companyProfileVersionId = Value(companyProfileVersionId),
       companySnapshotJson = Value(companySnapshotJson),
       normalizedPartyName = Value(normalizedPartyName),
       partySnapshotJson = Value(partySnapshotJson),
       qualitySnapshotJson = Value(qualitySnapshotJson),
       challanDate = Value(challanDate),
       totalTaka = Value(totalTaka),
       totalMetresHundredths = Value(totalMetresHundredths),
       billDate = Value(billDate),
       supplyDate = Value(supplyDate),
       dueDays = Value(dueDays),
       dueDate = Value(dueDate),
       placeOfSupplyState = Value(placeOfSupplyState),
       placeOfSupplyStateCode = Value(placeOfSupplyStateCode),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<BillRow> custom({
    Expression<int>? id,
    Expression<int>? challanId,
    Expression<String>? financialYear,
    Expression<int>? documentNumber,
    Expression<String>? status,
    Expression<int>? currentRevision,
    Expression<int>? companyProfileVersionId,
    Expression<String>? companySnapshotJson,
    Expression<int>? partyId,
    Expression<String>? normalizedPartyName,
    Expression<String>? partySnapshotJson,
    Expression<int>? brokerId,
    Expression<String>? brokerNameSnapshot,
    Expression<int>? qualityId,
    Expression<String>? qualitySnapshotJson,
    Expression<DateTime>? challanDate,
    Expression<int>? totalTaka,
    Expression<int>? totalMetresHundredths,
    Expression<DateTime>? billDate,
    Expression<DateTime>? supplyDate,
    Expression<int>? dueDays,
    Expression<DateTime>? dueDate,
    Expression<int>? ratePaisePerMetre,
    Expression<String>? placeOfSupplyState,
    Expression<String>? placeOfSupplyStateCode,
    Expression<String>? billRemark,
    Expression<int>? taxableAmountPaise,
    Expression<int>? cgstPaise,
    Expression<int>? sgstPaise,
    Expression<int>? igstPaise,
    Expression<int>? preRoundTotalPaise,
    Expression<int>? roundOffPaise,
    Expression<int>? finalAmountPaise,
    Expression<String>? amountInWords,
    Expression<int>? saleAverageRateMillis,
    Expression<String>? cancellationReason,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<DateTime>? finalisedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (challanId != null) 'challan_id': challanId,
      if (financialYear != null) 'financial_year': financialYear,
      if (documentNumber != null) 'document_number': documentNumber,
      if (status != null) 'status': status,
      if (currentRevision != null) 'current_revision': currentRevision,
      if (companyProfileVersionId != null)
        'company_profile_version_id': companyProfileVersionId,
      if (companySnapshotJson != null)
        'company_snapshot_json': companySnapshotJson,
      if (partyId != null) 'party_id': partyId,
      if (normalizedPartyName != null)
        'normalized_party_name': normalizedPartyName,
      if (partySnapshotJson != null) 'party_snapshot_json': partySnapshotJson,
      if (brokerId != null) 'broker_id': brokerId,
      if (brokerNameSnapshot != null)
        'broker_name_snapshot': brokerNameSnapshot,
      if (qualityId != null) 'quality_id': qualityId,
      if (qualitySnapshotJson != null)
        'quality_snapshot_json': qualitySnapshotJson,
      if (challanDate != null) 'challan_date': challanDate,
      if (totalTaka != null) 'total_taka': totalTaka,
      if (totalMetresHundredths != null)
        'total_metres_hundredths': totalMetresHundredths,
      if (billDate != null) 'bill_date': billDate,
      if (supplyDate != null) 'supply_date': supplyDate,
      if (dueDays != null) 'due_days': dueDays,
      if (dueDate != null) 'due_date': dueDate,
      if (ratePaisePerMetre != null) 'rate_paise_per_metre': ratePaisePerMetre,
      if (placeOfSupplyState != null)
        'place_of_supply_state': placeOfSupplyState,
      if (placeOfSupplyStateCode != null)
        'place_of_supply_state_code': placeOfSupplyStateCode,
      if (billRemark != null) 'bill_remark': billRemark,
      if (taxableAmountPaise != null)
        'taxable_amount_paise': taxableAmountPaise,
      if (cgstPaise != null) 'cgst_paise': cgstPaise,
      if (sgstPaise != null) 'sgst_paise': sgstPaise,
      if (igstPaise != null) 'igst_paise': igstPaise,
      if (preRoundTotalPaise != null)
        'pre_round_total_paise': preRoundTotalPaise,
      if (roundOffPaise != null) 'round_off_paise': roundOffPaise,
      if (finalAmountPaise != null) 'final_amount_paise': finalAmountPaise,
      if (amountInWords != null) 'amount_in_words': amountInWords,
      if (saleAverageRateMillis != null)
        'sale_average_rate_millis': saleAverageRateMillis,
      if (cancellationReason != null) 'cancellation_reason': cancellationReason,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (finalisedAt != null) 'finalised_at': finalisedAt,
    });
  }

  BillsCompanion copyWith({
    Value<int>? id,
    Value<int>? challanId,
    Value<String>? financialYear,
    Value<int>? documentNumber,
    Value<String>? status,
    Value<int>? currentRevision,
    Value<int>? companyProfileVersionId,
    Value<String>? companySnapshotJson,
    Value<int?>? partyId,
    Value<String>? normalizedPartyName,
    Value<String>? partySnapshotJson,
    Value<int?>? brokerId,
    Value<String?>? brokerNameSnapshot,
    Value<int?>? qualityId,
    Value<String>? qualitySnapshotJson,
    Value<DateTime>? challanDate,
    Value<int>? totalTaka,
    Value<int>? totalMetresHundredths,
    Value<DateTime>? billDate,
    Value<DateTime>? supplyDate,
    Value<int>? dueDays,
    Value<DateTime>? dueDate,
    Value<int?>? ratePaisePerMetre,
    Value<String>? placeOfSupplyState,
    Value<String>? placeOfSupplyStateCode,
    Value<String?>? billRemark,
    Value<int?>? taxableAmountPaise,
    Value<int?>? cgstPaise,
    Value<int?>? sgstPaise,
    Value<int?>? igstPaise,
    Value<int?>? preRoundTotalPaise,
    Value<int?>? roundOffPaise,
    Value<int?>? finalAmountPaise,
    Value<String?>? amountInWords,
    Value<int?>? saleAverageRateMillis,
    Value<String?>? cancellationReason,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<DateTime?>? finalisedAt,
  }) {
    return BillsCompanion(
      id: id ?? this.id,
      challanId: challanId ?? this.challanId,
      financialYear: financialYear ?? this.financialYear,
      documentNumber: documentNumber ?? this.documentNumber,
      status: status ?? this.status,
      currentRevision: currentRevision ?? this.currentRevision,
      companyProfileVersionId:
          companyProfileVersionId ?? this.companyProfileVersionId,
      companySnapshotJson: companySnapshotJson ?? this.companySnapshotJson,
      partyId: partyId ?? this.partyId,
      normalizedPartyName: normalizedPartyName ?? this.normalizedPartyName,
      partySnapshotJson: partySnapshotJson ?? this.partySnapshotJson,
      brokerId: brokerId ?? this.brokerId,
      brokerNameSnapshot: brokerNameSnapshot ?? this.brokerNameSnapshot,
      qualityId: qualityId ?? this.qualityId,
      qualitySnapshotJson: qualitySnapshotJson ?? this.qualitySnapshotJson,
      challanDate: challanDate ?? this.challanDate,
      totalTaka: totalTaka ?? this.totalTaka,
      totalMetresHundredths:
          totalMetresHundredths ?? this.totalMetresHundredths,
      billDate: billDate ?? this.billDate,
      supplyDate: supplyDate ?? this.supplyDate,
      dueDays: dueDays ?? this.dueDays,
      dueDate: dueDate ?? this.dueDate,
      ratePaisePerMetre: ratePaisePerMetre ?? this.ratePaisePerMetre,
      placeOfSupplyState: placeOfSupplyState ?? this.placeOfSupplyState,
      placeOfSupplyStateCode:
          placeOfSupplyStateCode ?? this.placeOfSupplyStateCode,
      billRemark: billRemark ?? this.billRemark,
      taxableAmountPaise: taxableAmountPaise ?? this.taxableAmountPaise,
      cgstPaise: cgstPaise ?? this.cgstPaise,
      sgstPaise: sgstPaise ?? this.sgstPaise,
      igstPaise: igstPaise ?? this.igstPaise,
      preRoundTotalPaise: preRoundTotalPaise ?? this.preRoundTotalPaise,
      roundOffPaise: roundOffPaise ?? this.roundOffPaise,
      finalAmountPaise: finalAmountPaise ?? this.finalAmountPaise,
      amountInWords: amountInWords ?? this.amountInWords,
      saleAverageRateMillis:
          saleAverageRateMillis ?? this.saleAverageRateMillis,
      cancellationReason: cancellationReason ?? this.cancellationReason,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      finalisedAt: finalisedAt ?? this.finalisedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (challanId.present) {
      map['challan_id'] = Variable<int>(challanId.value);
    }
    if (financialYear.present) {
      map['financial_year'] = Variable<String>(financialYear.value);
    }
    if (documentNumber.present) {
      map['document_number'] = Variable<int>(documentNumber.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (currentRevision.present) {
      map['current_revision'] = Variable<int>(currentRevision.value);
    }
    if (companyProfileVersionId.present) {
      map['company_profile_version_id'] = Variable<int>(
        companyProfileVersionId.value,
      );
    }
    if (companySnapshotJson.present) {
      map['company_snapshot_json'] = Variable<String>(
        companySnapshotJson.value,
      );
    }
    if (partyId.present) {
      map['party_id'] = Variable<int>(partyId.value);
    }
    if (normalizedPartyName.present) {
      map['normalized_party_name'] = Variable<String>(
        normalizedPartyName.value,
      );
    }
    if (partySnapshotJson.present) {
      map['party_snapshot_json'] = Variable<String>(partySnapshotJson.value);
    }
    if (brokerId.present) {
      map['broker_id'] = Variable<int>(brokerId.value);
    }
    if (brokerNameSnapshot.present) {
      map['broker_name_snapshot'] = Variable<String>(brokerNameSnapshot.value);
    }
    if (qualityId.present) {
      map['quality_id'] = Variable<int>(qualityId.value);
    }
    if (qualitySnapshotJson.present) {
      map['quality_snapshot_json'] = Variable<String>(
        qualitySnapshotJson.value,
      );
    }
    if (challanDate.present) {
      map['challan_date'] = Variable<DateTime>(challanDate.value);
    }
    if (totalTaka.present) {
      map['total_taka'] = Variable<int>(totalTaka.value);
    }
    if (totalMetresHundredths.present) {
      map['total_metres_hundredths'] = Variable<int>(
        totalMetresHundredths.value,
      );
    }
    if (billDate.present) {
      map['bill_date'] = Variable<DateTime>(billDate.value);
    }
    if (supplyDate.present) {
      map['supply_date'] = Variable<DateTime>(supplyDate.value);
    }
    if (dueDays.present) {
      map['due_days'] = Variable<int>(dueDays.value);
    }
    if (dueDate.present) {
      map['due_date'] = Variable<DateTime>(dueDate.value);
    }
    if (ratePaisePerMetre.present) {
      map['rate_paise_per_metre'] = Variable<int>(ratePaisePerMetre.value);
    }
    if (placeOfSupplyState.present) {
      map['place_of_supply_state'] = Variable<String>(placeOfSupplyState.value);
    }
    if (placeOfSupplyStateCode.present) {
      map['place_of_supply_state_code'] = Variable<String>(
        placeOfSupplyStateCode.value,
      );
    }
    if (billRemark.present) {
      map['bill_remark'] = Variable<String>(billRemark.value);
    }
    if (taxableAmountPaise.present) {
      map['taxable_amount_paise'] = Variable<int>(taxableAmountPaise.value);
    }
    if (cgstPaise.present) {
      map['cgst_paise'] = Variable<int>(cgstPaise.value);
    }
    if (sgstPaise.present) {
      map['sgst_paise'] = Variable<int>(sgstPaise.value);
    }
    if (igstPaise.present) {
      map['igst_paise'] = Variable<int>(igstPaise.value);
    }
    if (preRoundTotalPaise.present) {
      map['pre_round_total_paise'] = Variable<int>(preRoundTotalPaise.value);
    }
    if (roundOffPaise.present) {
      map['round_off_paise'] = Variable<int>(roundOffPaise.value);
    }
    if (finalAmountPaise.present) {
      map['final_amount_paise'] = Variable<int>(finalAmountPaise.value);
    }
    if (amountInWords.present) {
      map['amount_in_words'] = Variable<String>(amountInWords.value);
    }
    if (saleAverageRateMillis.present) {
      map['sale_average_rate_millis'] = Variable<int>(
        saleAverageRateMillis.value,
      );
    }
    if (cancellationReason.present) {
      map['cancellation_reason'] = Variable<String>(cancellationReason.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (finalisedAt.present) {
      map['finalised_at'] = Variable<DateTime>(finalisedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('BillsCompanion(')
          ..write('id: $id, ')
          ..write('challanId: $challanId, ')
          ..write('financialYear: $financialYear, ')
          ..write('documentNumber: $documentNumber, ')
          ..write('status: $status, ')
          ..write('currentRevision: $currentRevision, ')
          ..write('companyProfileVersionId: $companyProfileVersionId, ')
          ..write('companySnapshotJson: $companySnapshotJson, ')
          ..write('partyId: $partyId, ')
          ..write('normalizedPartyName: $normalizedPartyName, ')
          ..write('partySnapshotJson: $partySnapshotJson, ')
          ..write('brokerId: $brokerId, ')
          ..write('brokerNameSnapshot: $brokerNameSnapshot, ')
          ..write('qualityId: $qualityId, ')
          ..write('qualitySnapshotJson: $qualitySnapshotJson, ')
          ..write('challanDate: $challanDate, ')
          ..write('totalTaka: $totalTaka, ')
          ..write('totalMetresHundredths: $totalMetresHundredths, ')
          ..write('billDate: $billDate, ')
          ..write('supplyDate: $supplyDate, ')
          ..write('dueDays: $dueDays, ')
          ..write('dueDate: $dueDate, ')
          ..write('ratePaisePerMetre: $ratePaisePerMetre, ')
          ..write('placeOfSupplyState: $placeOfSupplyState, ')
          ..write('placeOfSupplyStateCode: $placeOfSupplyStateCode, ')
          ..write('billRemark: $billRemark, ')
          ..write('taxableAmountPaise: $taxableAmountPaise, ')
          ..write('cgstPaise: $cgstPaise, ')
          ..write('sgstPaise: $sgstPaise, ')
          ..write('igstPaise: $igstPaise, ')
          ..write('preRoundTotalPaise: $preRoundTotalPaise, ')
          ..write('roundOffPaise: $roundOffPaise, ')
          ..write('finalAmountPaise: $finalAmountPaise, ')
          ..write('amountInWords: $amountInWords, ')
          ..write('saleAverageRateMillis: $saleAverageRateMillis, ')
          ..write('cancellationReason: $cancellationReason, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('finalisedAt: $finalisedAt')
          ..write(')'))
        .toString();
  }
}

class $BillRevisionsTable extends BillRevisions
    with TableInfo<$BillRevisionsTable, BillRevisionRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $BillRevisionsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _billIdMeta = const VerificationMeta('billId');
  @override
  late final GeneratedColumn<int> billId = GeneratedColumn<int>(
    'bill_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES bills (id) ON DELETE RESTRICT',
    ),
  );
  static const VerificationMeta _revisionNumberMeta = const VerificationMeta(
    'revisionNumber',
  );
  @override
  late final GeneratedColumn<int> revisionNumber = GeneratedColumn<int>(
    'revision_number',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _eventTypeMeta = const VerificationMeta(
    'eventType',
  );
  @override
  late final GeneratedColumn<String> eventType = GeneratedColumn<String>(
    'event_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _snapshotJsonMeta = const VerificationMeta(
    'snapshotJson',
  );
  @override
  late final GeneratedColumn<String> snapshotJson = GeneratedColumn<String>(
    'snapshot_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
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
  @override
  List<GeneratedColumn> get $columns => [
    id,
    billId,
    revisionNumber,
    eventType,
    snapshotJson,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'bill_revisions';
  @override
  VerificationContext validateIntegrity(
    Insertable<BillRevisionRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('bill_id')) {
      context.handle(
        _billIdMeta,
        billId.isAcceptableOrUnknown(data['bill_id']!, _billIdMeta),
      );
    } else if (isInserting) {
      context.missing(_billIdMeta);
    }
    if (data.containsKey('revision_number')) {
      context.handle(
        _revisionNumberMeta,
        revisionNumber.isAcceptableOrUnknown(
          data['revision_number']!,
          _revisionNumberMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_revisionNumberMeta);
    }
    if (data.containsKey('event_type')) {
      context.handle(
        _eventTypeMeta,
        eventType.isAcceptableOrUnknown(data['event_type']!, _eventTypeMeta),
      );
    } else if (isInserting) {
      context.missing(_eventTypeMeta);
    }
    if (data.containsKey('snapshot_json')) {
      context.handle(
        _snapshotJsonMeta,
        snapshotJson.isAcceptableOrUnknown(
          data['snapshot_json']!,
          _snapshotJsonMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_snapshotJsonMeta);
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
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {billId, revisionNumber},
  ];
  @override
  BillRevisionRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return BillRevisionRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      billId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}bill_id'],
      )!,
      revisionNumber: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}revision_number'],
      )!,
      eventType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}event_type'],
      )!,
      snapshotJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}snapshot_json'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $BillRevisionsTable createAlias(String alias) {
    return $BillRevisionsTable(attachedDatabase, alias);
  }
}

class BillRevisionRow extends DataClass implements Insertable<BillRevisionRow> {
  final int id;
  final int billId;
  final int revisionNumber;
  final String eventType;
  final String snapshotJson;
  final DateTime createdAt;
  const BillRevisionRow({
    required this.id,
    required this.billId,
    required this.revisionNumber,
    required this.eventType,
    required this.snapshotJson,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['bill_id'] = Variable<int>(billId);
    map['revision_number'] = Variable<int>(revisionNumber);
    map['event_type'] = Variable<String>(eventType);
    map['snapshot_json'] = Variable<String>(snapshotJson);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  BillRevisionsCompanion toCompanion(bool nullToAbsent) {
    return BillRevisionsCompanion(
      id: Value(id),
      billId: Value(billId),
      revisionNumber: Value(revisionNumber),
      eventType: Value(eventType),
      snapshotJson: Value(snapshotJson),
      createdAt: Value(createdAt),
    );
  }

  factory BillRevisionRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return BillRevisionRow(
      id: serializer.fromJson<int>(json['id']),
      billId: serializer.fromJson<int>(json['billId']),
      revisionNumber: serializer.fromJson<int>(json['revisionNumber']),
      eventType: serializer.fromJson<String>(json['eventType']),
      snapshotJson: serializer.fromJson<String>(json['snapshotJson']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'billId': serializer.toJson<int>(billId),
      'revisionNumber': serializer.toJson<int>(revisionNumber),
      'eventType': serializer.toJson<String>(eventType),
      'snapshotJson': serializer.toJson<String>(snapshotJson),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  BillRevisionRow copyWith({
    int? id,
    int? billId,
    int? revisionNumber,
    String? eventType,
    String? snapshotJson,
    DateTime? createdAt,
  }) => BillRevisionRow(
    id: id ?? this.id,
    billId: billId ?? this.billId,
    revisionNumber: revisionNumber ?? this.revisionNumber,
    eventType: eventType ?? this.eventType,
    snapshotJson: snapshotJson ?? this.snapshotJson,
    createdAt: createdAt ?? this.createdAt,
  );
  BillRevisionRow copyWithCompanion(BillRevisionsCompanion data) {
    return BillRevisionRow(
      id: data.id.present ? data.id.value : this.id,
      billId: data.billId.present ? data.billId.value : this.billId,
      revisionNumber: data.revisionNumber.present
          ? data.revisionNumber.value
          : this.revisionNumber,
      eventType: data.eventType.present ? data.eventType.value : this.eventType,
      snapshotJson: data.snapshotJson.present
          ? data.snapshotJson.value
          : this.snapshotJson,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('BillRevisionRow(')
          ..write('id: $id, ')
          ..write('billId: $billId, ')
          ..write('revisionNumber: $revisionNumber, ')
          ..write('eventType: $eventType, ')
          ..write('snapshotJson: $snapshotJson, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    billId,
    revisionNumber,
    eventType,
    snapshotJson,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is BillRevisionRow &&
          other.id == this.id &&
          other.billId == this.billId &&
          other.revisionNumber == this.revisionNumber &&
          other.eventType == this.eventType &&
          other.snapshotJson == this.snapshotJson &&
          other.createdAt == this.createdAt);
}

class BillRevisionsCompanion extends UpdateCompanion<BillRevisionRow> {
  final Value<int> id;
  final Value<int> billId;
  final Value<int> revisionNumber;
  final Value<String> eventType;
  final Value<String> snapshotJson;
  final Value<DateTime> createdAt;
  const BillRevisionsCompanion({
    this.id = const Value.absent(),
    this.billId = const Value.absent(),
    this.revisionNumber = const Value.absent(),
    this.eventType = const Value.absent(),
    this.snapshotJson = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  BillRevisionsCompanion.insert({
    this.id = const Value.absent(),
    required int billId,
    required int revisionNumber,
    required String eventType,
    required String snapshotJson,
    required DateTime createdAt,
  }) : billId = Value(billId),
       revisionNumber = Value(revisionNumber),
       eventType = Value(eventType),
       snapshotJson = Value(snapshotJson),
       createdAt = Value(createdAt);
  static Insertable<BillRevisionRow> custom({
    Expression<int>? id,
    Expression<int>? billId,
    Expression<int>? revisionNumber,
    Expression<String>? eventType,
    Expression<String>? snapshotJson,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (billId != null) 'bill_id': billId,
      if (revisionNumber != null) 'revision_number': revisionNumber,
      if (eventType != null) 'event_type': eventType,
      if (snapshotJson != null) 'snapshot_json': snapshotJson,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  BillRevisionsCompanion copyWith({
    Value<int>? id,
    Value<int>? billId,
    Value<int>? revisionNumber,
    Value<String>? eventType,
    Value<String>? snapshotJson,
    Value<DateTime>? createdAt,
  }) {
    return BillRevisionsCompanion(
      id: id ?? this.id,
      billId: billId ?? this.billId,
      revisionNumber: revisionNumber ?? this.revisionNumber,
      eventType: eventType ?? this.eventType,
      snapshotJson: snapshotJson ?? this.snapshotJson,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (billId.present) {
      map['bill_id'] = Variable<int>(billId.value);
    }
    if (revisionNumber.present) {
      map['revision_number'] = Variable<int>(revisionNumber.value);
    }
    if (eventType.present) {
      map['event_type'] = Variable<String>(eventType.value);
    }
    if (snapshotJson.present) {
      map['snapshot_json'] = Variable<String>(snapshotJson.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('BillRevisionsCompanion(')
          ..write('id: $id, ')
          ..write('billId: $billId, ')
          ..write('revisionNumber: $revisionNumber, ')
          ..write('eventType: $eventType, ')
          ..write('snapshotJson: $snapshotJson, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $AppUsersTable appUsers = $AppUsersTable(this);
  late final $LicenceCacheTable licenceCache = $LicenceCacheTable(this);
  late final $ManagedAssetsTable managedAssets = $ManagedAssetsTable(this);
  late final $UserProfileRevisionsTable userProfileRevisions =
      $UserProfileRevisionsTable(this);
  late final $BusinessProfileVersionsTable businessProfileVersions =
      $BusinessProfileVersionsTable(this);
  late final $AppSettingsTable appSettings = $AppSettingsTable(this);
  late final $AuditEventsTable auditEvents = $AuditEventsTable(this);
  late final $PartiesTable parties = $PartiesTable(this);
  late final $BrokersTable brokers = $BrokersTable(this);
  late final $QualitiesTable qualities = $QualitiesTable(this);
  late final $FinancialYearDocumentSequencesTable
  financialYearDocumentSequences = $FinancialYearDocumentSequencesTable(this);
  late final $ChallansTable challans = $ChallansTable(this);
  late final $ChallanTakaLinesTable challanTakaLines = $ChallanTakaLinesTable(
    this,
  );
  late final $ChallanRevisionsTable challanRevisions = $ChallanRevisionsTable(
    this,
  );
  late final $GeneratedDocumentsTable generatedDocuments =
      $GeneratedDocumentsTable(this);
  late final $BillsTable bills = $BillsTable(this);
  late final $BillRevisionsTable billRevisions = $BillRevisionsTable(this);
  late final Index managedAssetsTypeIdx = Index(
    'managed_assets_type_idx',
    'CREATE INDEX managed_assets_type_idx ON managed_assets (asset_type)',
  );
  late final Index managedAssetsChecksumIdx = Index(
    'managed_assets_checksum_idx',
    'CREATE INDEX managed_assets_checksum_idx ON managed_assets (sha256)',
  );
  late final Index userProfileRevisionsUserIdx = Index(
    'user_profile_revisions_user_idx',
    'CREATE INDEX user_profile_revisions_user_idx ON user_profile_revisions (user_id)',
  );
  late final Index partiesNormalizedNameIdx = Index(
    'parties_normalized_name_idx',
    'CREATE INDEX parties_normalized_name_idx ON parties (normalized_name)',
  );
  late final Index partiesGstinIdx = Index(
    'parties_gstin_idx',
    'CREATE INDEX parties_gstin_idx ON parties (gstin)',
  );
  late final Index partiesPanIdx = Index(
    'parties_pan_idx',
    'CREATE INDEX parties_pan_idx ON parties (pan)',
  );
  late final Index partiesMobileIdx = Index(
    'parties_mobile_idx',
    'CREATE INDEX parties_mobile_idx ON parties (mobile_number)',
  );
  late final Index brokersNormalizedNameIdx = Index(
    'brokers_normalized_name_idx',
    'CREATE INDEX brokers_normalized_name_idx ON brokers (normalized_name)',
  );
  late final Index brokersMobileIdx = Index(
    'brokers_mobile_idx',
    'CREATE INDEX brokers_mobile_idx ON brokers (mobile_number)',
  );
  late final Index qualitiesNormalizedNameIdx = Index(
    'qualities_normalized_name_idx',
    'CREATE INDEX qualities_normalized_name_idx ON qualities (normalized_name)',
  );
  late final Index challansFinancialYearIdx = Index(
    'challans_financial_year_idx',
    'CREATE INDEX challans_financial_year_idx ON challans (financial_year)',
  );
  late final Index challansPartyIdx = Index(
    'challans_party_idx',
    'CREATE INDEX challans_party_idx ON challans (party_id)',
  );
  late final Index challansStatusIdx = Index(
    'challans_status_idx',
    'CREATE INDEX challans_status_idx ON challans (status)',
  );
  late final Index challansNumberIdx = Index(
    'challans_number_idx',
    'CREATE INDEX challans_number_idx ON challans (document_number)',
  );
  late final Index challansPartyNameIdx = Index(
    'challans_party_name_idx',
    'CREATE INDEX challans_party_name_idx ON challans (normalized_party_name)',
  );
  late final Index challanTakaLinesChallanIdx = Index(
    'challan_taka_lines_challan_idx',
    'CREATE INDEX challan_taka_lines_challan_idx ON challan_taka_lines (challan_id)',
  );
  late final Index challanRevisionsChallanIdx = Index(
    'challan_revisions_challan_idx',
    'CREATE INDEX challan_revisions_challan_idx ON challan_revisions (challan_id)',
  );
  late final Index generatedDocumentsChallanIdx = Index(
    'generated_documents_challan_idx',
    'CREATE INDEX generated_documents_challan_idx ON generated_documents (challan_id)',
  );
  late final Index billsFinancialYearIdx = Index(
    'bills_financial_year_idx',
    'CREATE INDEX bills_financial_year_idx ON bills (financial_year)',
  );
  late final Index billsStatusIdx = Index(
    'bills_status_idx',
    'CREATE INDEX bills_status_idx ON bills (status)',
  );
  late final Index billsNumberIdx = Index(
    'bills_number_idx',
    'CREATE INDEX bills_number_idx ON bills (document_number)',
  );
  late final Index billsPartyNameIdx = Index(
    'bills_party_name_idx',
    'CREATE INDEX bills_party_name_idx ON bills (normalized_party_name)',
  );
  late final Index billRevisionsBillIdx = Index(
    'bill_revisions_bill_idx',
    'CREATE INDEX bill_revisions_bill_idx ON bill_revisions (bill_id)',
  );
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    appUsers,
    licenceCache,
    managedAssets,
    userProfileRevisions,
    businessProfileVersions,
    appSettings,
    auditEvents,
    parties,
    brokers,
    qualities,
    financialYearDocumentSequences,
    challans,
    challanTakaLines,
    challanRevisions,
    generatedDocuments,
    bills,
    billRevisions,
    managedAssetsTypeIdx,
    managedAssetsChecksumIdx,
    userProfileRevisionsUserIdx,
    partiesNormalizedNameIdx,
    partiesGstinIdx,
    partiesPanIdx,
    partiesMobileIdx,
    brokersNormalizedNameIdx,
    brokersMobileIdx,
    qualitiesNormalizedNameIdx,
    challansFinancialYearIdx,
    challansPartyIdx,
    challansStatusIdx,
    challansNumberIdx,
    challansPartyNameIdx,
    challanTakaLinesChallanIdx,
    challanRevisionsChallanIdx,
    generatedDocumentsChallanIdx,
    billsFinancialYearIdx,
    billsStatusIdx,
    billsNumberIdx,
    billsPartyNameIdx,
    billRevisionsBillIdx,
  ];
  @override
  StreamQueryUpdateRules get streamUpdateRules => const StreamQueryUpdateRules([
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'parties',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('challans', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'brokers',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('challans', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'qualities',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('challans', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'parties',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('bills', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'brokers',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('bills', kind: UpdateKind.update)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'qualities',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('bills', kind: UpdateKind.update)],
    ),
  ]);
}

typedef $$AppUsersTableCreateCompanionBuilder =
    AppUsersCompanion Function({
      Value<int> id,
      required String username,
      required String passwordHash,
      Value<int> failedLoginAttempts,
      Value<DateTime?> lockedUntil,
      Value<bool> isActive,
      required DateTime createdAt,
      required DateTime updatedAt,
    });
typedef $$AppUsersTableUpdateCompanionBuilder =
    AppUsersCompanion Function({
      Value<int> id,
      Value<String> username,
      Value<String> passwordHash,
      Value<int> failedLoginAttempts,
      Value<DateTime?> lockedUntil,
      Value<bool> isActive,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
    });

final class $$AppUsersTableReferences
    extends BaseReferences<_$AppDatabase, $AppUsersTable, AppUser> {
  $$AppUsersTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<
    $UserProfileRevisionsTable,
    List<UserProfileRevisionRow>
  >
  _userProfileRevisionsRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.userProfileRevisions,
        aliasName: 'app_users__id__user_profile_revisions__user_id',
      );

  $$UserProfileRevisionsTableProcessedTableManager
  get userProfileRevisionsRefs {
    final manager = $$UserProfileRevisionsTableTableManager(
      $_db,
      $_db.userProfileRevisions,
    ).filter((f) => f.userId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _userProfileRevisionsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$AppUsersTableFilterComposer
    extends Composer<_$AppDatabase, $AppUsersTable> {
  $$AppUsersTableFilterComposer({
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

  ColumnFilters<String> get username => $composableBuilder(
    column: $table.username,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get passwordHash => $composableBuilder(
    column: $table.passwordHash,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get failedLoginAttempts => $composableBuilder(
    column: $table.failedLoginAttempts,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get lockedUntil => $composableBuilder(
    column: $table.lockedUntil,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isActive => $composableBuilder(
    column: $table.isActive,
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

  Expression<bool> userProfileRevisionsRefs(
    Expression<bool> Function($$UserProfileRevisionsTableFilterComposer f) f,
  ) {
    final $$UserProfileRevisionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.userProfileRevisions,
      getReferencedColumn: (t) => t.userId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$UserProfileRevisionsTableFilterComposer(
            $db: $db,
            $table: $db.userProfileRevisions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$AppUsersTableOrderingComposer
    extends Composer<_$AppDatabase, $AppUsersTable> {
  $$AppUsersTableOrderingComposer({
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

  ColumnOrderings<String> get username => $composableBuilder(
    column: $table.username,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get passwordHash => $composableBuilder(
    column: $table.passwordHash,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get failedLoginAttempts => $composableBuilder(
    column: $table.failedLoginAttempts,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get lockedUntil => $composableBuilder(
    column: $table.lockedUntil,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isActive => $composableBuilder(
    column: $table.isActive,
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
}

class $$AppUsersTableAnnotationComposer
    extends Composer<_$AppDatabase, $AppUsersTable> {
  $$AppUsersTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get username =>
      $composableBuilder(column: $table.username, builder: (column) => column);

  GeneratedColumn<String> get passwordHash => $composableBuilder(
    column: $table.passwordHash,
    builder: (column) => column,
  );

  GeneratedColumn<int> get failedLoginAttempts => $composableBuilder(
    column: $table.failedLoginAttempts,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get lockedUntil => $composableBuilder(
    column: $table.lockedUntil,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isActive =>
      $composableBuilder(column: $table.isActive, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  Expression<T> userProfileRevisionsRefs<T extends Object>(
    Expression<T> Function($$UserProfileRevisionsTableAnnotationComposer a) f,
  ) {
    final $$UserProfileRevisionsTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.userProfileRevisions,
          getReferencedColumn: (t) => t.userId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$UserProfileRevisionsTableAnnotationComposer(
                $db: $db,
                $table: $db.userProfileRevisions,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }
}

class $$AppUsersTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AppUsersTable,
          AppUser,
          $$AppUsersTableFilterComposer,
          $$AppUsersTableOrderingComposer,
          $$AppUsersTableAnnotationComposer,
          $$AppUsersTableCreateCompanionBuilder,
          $$AppUsersTableUpdateCompanionBuilder,
          (AppUser, $$AppUsersTableReferences),
          AppUser,
          PrefetchHooks Function({bool userProfileRevisionsRefs})
        > {
  $$AppUsersTableTableManager(_$AppDatabase db, $AppUsersTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AppUsersTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AppUsersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AppUsersTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> username = const Value.absent(),
                Value<String> passwordHash = const Value.absent(),
                Value<int> failedLoginAttempts = const Value.absent(),
                Value<DateTime?> lockedUntil = const Value.absent(),
                Value<bool> isActive = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
              }) => AppUsersCompanion(
                id: id,
                username: username,
                passwordHash: passwordHash,
                failedLoginAttempts: failedLoginAttempts,
                lockedUntil: lockedUntil,
                isActive: isActive,
                createdAt: createdAt,
                updatedAt: updatedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String username,
                required String passwordHash,
                Value<int> failedLoginAttempts = const Value.absent(),
                Value<DateTime?> lockedUntil = const Value.absent(),
                Value<bool> isActive = const Value.absent(),
                required DateTime createdAt,
                required DateTime updatedAt,
              }) => AppUsersCompanion.insert(
                id: id,
                username: username,
                passwordHash: passwordHash,
                failedLoginAttempts: failedLoginAttempts,
                lockedUntil: lockedUntil,
                isActive: isActive,
                createdAt: createdAt,
                updatedAt: updatedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$AppUsersTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({userProfileRevisionsRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (userProfileRevisionsRefs) db.userProfileRevisions,
              ],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (userProfileRevisionsRefs)
                    await $_getPrefetchedData<
                      AppUser,
                      $AppUsersTable,
                      UserProfileRevisionRow
                    >(
                      currentTable: table,
                      referencedTable: $$AppUsersTableReferences
                          ._userProfileRevisionsRefsTable(db),
                      managerFromTypedResult: (p0) => $$AppUsersTableReferences(
                        db,
                        table,
                        p0,
                      ).userProfileRevisionsRefs,
                      referencedItemsForCurrentItem: (item, referencedItems) =>
                          referencedItems.where((e) => e.userId == item.id),
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$AppUsersTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AppUsersTable,
      AppUser,
      $$AppUsersTableFilterComposer,
      $$AppUsersTableOrderingComposer,
      $$AppUsersTableAnnotationComposer,
      $$AppUsersTableCreateCompanionBuilder,
      $$AppUsersTableUpdateCompanionBuilder,
      (AppUser, $$AppUsersTableReferences),
      AppUser,
      PrefetchHooks Function({bool userProfileRevisionsRefs})
    >;
typedef $$LicenceCacheTableCreateCompanionBuilder =
    LicenceCacheCompanion Function({
      Value<int> id,
      required String licenceIdentifier,
      required String status,
      required String registeredDeviceIdentifier,
      required String registeredMobileNumber,
      Value<DateTime?> activationDate,
      Value<DateTime?> lastValidationDate,
      Value<String?> lastErrorCode,
      Value<String?> signedPayload,
      Value<String?> signedSignature,
      Value<String?> signingKeyId,
      Value<DateTime?> offlineValidUntil,
      Value<DateTime?> lastTrustedServerTime,
      Value<DateTime?> lastAcceptedLocalTime,
      Value<int?> tokenVersion,
      Value<String?> minimumSupportedAppVersion,
      Value<String?> tokenId,
      required DateTime updatedAt,
    });
typedef $$LicenceCacheTableUpdateCompanionBuilder =
    LicenceCacheCompanion Function({
      Value<int> id,
      Value<String> licenceIdentifier,
      Value<String> status,
      Value<String> registeredDeviceIdentifier,
      Value<String> registeredMobileNumber,
      Value<DateTime?> activationDate,
      Value<DateTime?> lastValidationDate,
      Value<String?> lastErrorCode,
      Value<String?> signedPayload,
      Value<String?> signedSignature,
      Value<String?> signingKeyId,
      Value<DateTime?> offlineValidUntil,
      Value<DateTime?> lastTrustedServerTime,
      Value<DateTime?> lastAcceptedLocalTime,
      Value<int?> tokenVersion,
      Value<String?> minimumSupportedAppVersion,
      Value<String?> tokenId,
      Value<DateTime> updatedAt,
    });

class $$LicenceCacheTableFilterComposer
    extends Composer<_$AppDatabase, $LicenceCacheTable> {
  $$LicenceCacheTableFilterComposer({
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

  ColumnFilters<String> get licenceIdentifier => $composableBuilder(
    column: $table.licenceIdentifier,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get registeredDeviceIdentifier => $composableBuilder(
    column: $table.registeredDeviceIdentifier,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get registeredMobileNumber => $composableBuilder(
    column: $table.registeredMobileNumber,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get activationDate => $composableBuilder(
    column: $table.activationDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get lastValidationDate => $composableBuilder(
    column: $table.lastValidationDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get lastErrorCode => $composableBuilder(
    column: $table.lastErrorCode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get signedPayload => $composableBuilder(
    column: $table.signedPayload,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get signedSignature => $composableBuilder(
    column: $table.signedSignature,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get signingKeyId => $composableBuilder(
    column: $table.signingKeyId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get offlineValidUntil => $composableBuilder(
    column: $table.offlineValidUntil,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get lastTrustedServerTime => $composableBuilder(
    column: $table.lastTrustedServerTime,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get lastAcceptedLocalTime => $composableBuilder(
    column: $table.lastAcceptedLocalTime,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get tokenVersion => $composableBuilder(
    column: $table.tokenVersion,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get minimumSupportedAppVersion => $composableBuilder(
    column: $table.minimumSupportedAppVersion,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get tokenId => $composableBuilder(
    column: $table.tokenId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$LicenceCacheTableOrderingComposer
    extends Composer<_$AppDatabase, $LicenceCacheTable> {
  $$LicenceCacheTableOrderingComposer({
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

  ColumnOrderings<String> get licenceIdentifier => $composableBuilder(
    column: $table.licenceIdentifier,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get registeredDeviceIdentifier => $composableBuilder(
    column: $table.registeredDeviceIdentifier,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get registeredMobileNumber => $composableBuilder(
    column: $table.registeredMobileNumber,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get activationDate => $composableBuilder(
    column: $table.activationDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get lastValidationDate => $composableBuilder(
    column: $table.lastValidationDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lastErrorCode => $composableBuilder(
    column: $table.lastErrorCode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get signedPayload => $composableBuilder(
    column: $table.signedPayload,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get signedSignature => $composableBuilder(
    column: $table.signedSignature,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get signingKeyId => $composableBuilder(
    column: $table.signingKeyId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get offlineValidUntil => $composableBuilder(
    column: $table.offlineValidUntil,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get lastTrustedServerTime => $composableBuilder(
    column: $table.lastTrustedServerTime,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get lastAcceptedLocalTime => $composableBuilder(
    column: $table.lastAcceptedLocalTime,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get tokenVersion => $composableBuilder(
    column: $table.tokenVersion,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get minimumSupportedAppVersion => $composableBuilder(
    column: $table.minimumSupportedAppVersion,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get tokenId => $composableBuilder(
    column: $table.tokenId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$LicenceCacheTableAnnotationComposer
    extends Composer<_$AppDatabase, $LicenceCacheTable> {
  $$LicenceCacheTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get licenceIdentifier => $composableBuilder(
    column: $table.licenceIdentifier,
    builder: (column) => column,
  );

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<String> get registeredDeviceIdentifier => $composableBuilder(
    column: $table.registeredDeviceIdentifier,
    builder: (column) => column,
  );

  GeneratedColumn<String> get registeredMobileNumber => $composableBuilder(
    column: $table.registeredMobileNumber,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get activationDate => $composableBuilder(
    column: $table.activationDate,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get lastValidationDate => $composableBuilder(
    column: $table.lastValidationDate,
    builder: (column) => column,
  );

  GeneratedColumn<String> get lastErrorCode => $composableBuilder(
    column: $table.lastErrorCode,
    builder: (column) => column,
  );

  GeneratedColumn<String> get signedPayload => $composableBuilder(
    column: $table.signedPayload,
    builder: (column) => column,
  );

  GeneratedColumn<String> get signedSignature => $composableBuilder(
    column: $table.signedSignature,
    builder: (column) => column,
  );

  GeneratedColumn<String> get signingKeyId => $composableBuilder(
    column: $table.signingKeyId,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get offlineValidUntil => $composableBuilder(
    column: $table.offlineValidUntil,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get lastTrustedServerTime => $composableBuilder(
    column: $table.lastTrustedServerTime,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get lastAcceptedLocalTime => $composableBuilder(
    column: $table.lastAcceptedLocalTime,
    builder: (column) => column,
  );

  GeneratedColumn<int> get tokenVersion => $composableBuilder(
    column: $table.tokenVersion,
    builder: (column) => column,
  );

  GeneratedColumn<String> get minimumSupportedAppVersion => $composableBuilder(
    column: $table.minimumSupportedAppVersion,
    builder: (column) => column,
  );

  GeneratedColumn<String> get tokenId =>
      $composableBuilder(column: $table.tokenId, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$LicenceCacheTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $LicenceCacheTable,
          LicenceCacheData,
          $$LicenceCacheTableFilterComposer,
          $$LicenceCacheTableOrderingComposer,
          $$LicenceCacheTableAnnotationComposer,
          $$LicenceCacheTableCreateCompanionBuilder,
          $$LicenceCacheTableUpdateCompanionBuilder,
          (
            LicenceCacheData,
            BaseReferences<_$AppDatabase, $LicenceCacheTable, LicenceCacheData>,
          ),
          LicenceCacheData,
          PrefetchHooks Function()
        > {
  $$LicenceCacheTableTableManager(_$AppDatabase db, $LicenceCacheTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LicenceCacheTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LicenceCacheTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LicenceCacheTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> licenceIdentifier = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<String> registeredDeviceIdentifier = const Value.absent(),
                Value<String> registeredMobileNumber = const Value.absent(),
                Value<DateTime?> activationDate = const Value.absent(),
                Value<DateTime?> lastValidationDate = const Value.absent(),
                Value<String?> lastErrorCode = const Value.absent(),
                Value<String?> signedPayload = const Value.absent(),
                Value<String?> signedSignature = const Value.absent(),
                Value<String?> signingKeyId = const Value.absent(),
                Value<DateTime?> offlineValidUntil = const Value.absent(),
                Value<DateTime?> lastTrustedServerTime = const Value.absent(),
                Value<DateTime?> lastAcceptedLocalTime = const Value.absent(),
                Value<int?> tokenVersion = const Value.absent(),
                Value<String?> minimumSupportedAppVersion =
                    const Value.absent(),
                Value<String?> tokenId = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
              }) => LicenceCacheCompanion(
                id: id,
                licenceIdentifier: licenceIdentifier,
                status: status,
                registeredDeviceIdentifier: registeredDeviceIdentifier,
                registeredMobileNumber: registeredMobileNumber,
                activationDate: activationDate,
                lastValidationDate: lastValidationDate,
                lastErrorCode: lastErrorCode,
                signedPayload: signedPayload,
                signedSignature: signedSignature,
                signingKeyId: signingKeyId,
                offlineValidUntil: offlineValidUntil,
                lastTrustedServerTime: lastTrustedServerTime,
                lastAcceptedLocalTime: lastAcceptedLocalTime,
                tokenVersion: tokenVersion,
                minimumSupportedAppVersion: minimumSupportedAppVersion,
                tokenId: tokenId,
                updatedAt: updatedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String licenceIdentifier,
                required String status,
                required String registeredDeviceIdentifier,
                required String registeredMobileNumber,
                Value<DateTime?> activationDate = const Value.absent(),
                Value<DateTime?> lastValidationDate = const Value.absent(),
                Value<String?> lastErrorCode = const Value.absent(),
                Value<String?> signedPayload = const Value.absent(),
                Value<String?> signedSignature = const Value.absent(),
                Value<String?> signingKeyId = const Value.absent(),
                Value<DateTime?> offlineValidUntil = const Value.absent(),
                Value<DateTime?> lastTrustedServerTime = const Value.absent(),
                Value<DateTime?> lastAcceptedLocalTime = const Value.absent(),
                Value<int?> tokenVersion = const Value.absent(),
                Value<String?> minimumSupportedAppVersion =
                    const Value.absent(),
                Value<String?> tokenId = const Value.absent(),
                required DateTime updatedAt,
              }) => LicenceCacheCompanion.insert(
                id: id,
                licenceIdentifier: licenceIdentifier,
                status: status,
                registeredDeviceIdentifier: registeredDeviceIdentifier,
                registeredMobileNumber: registeredMobileNumber,
                activationDate: activationDate,
                lastValidationDate: lastValidationDate,
                lastErrorCode: lastErrorCode,
                signedPayload: signedPayload,
                signedSignature: signedSignature,
                signingKeyId: signingKeyId,
                offlineValidUntil: offlineValidUntil,
                lastTrustedServerTime: lastTrustedServerTime,
                lastAcceptedLocalTime: lastAcceptedLocalTime,
                tokenVersion: tokenVersion,
                minimumSupportedAppVersion: minimumSupportedAppVersion,
                tokenId: tokenId,
                updatedAt: updatedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$LicenceCacheTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $LicenceCacheTable,
      LicenceCacheData,
      $$LicenceCacheTableFilterComposer,
      $$LicenceCacheTableOrderingComposer,
      $$LicenceCacheTableAnnotationComposer,
      $$LicenceCacheTableCreateCompanionBuilder,
      $$LicenceCacheTableUpdateCompanionBuilder,
      (
        LicenceCacheData,
        BaseReferences<_$AppDatabase, $LicenceCacheTable, LicenceCacheData>,
      ),
      LicenceCacheData,
      PrefetchHooks Function()
    >;
typedef $$ManagedAssetsTableCreateCompanionBuilder =
    ManagedAssetsCompanion Function({
      required String id,
      required String assetType,
      required String mimeType,
      required String originalFilename,
      required Uint8List imageBytes,
      required String sha256,
      required int width,
      required int height,
      required DateTime createdAt,
      Value<bool> isActive,
      Value<int> rowid,
    });
typedef $$ManagedAssetsTableUpdateCompanionBuilder =
    ManagedAssetsCompanion Function({
      Value<String> id,
      Value<String> assetType,
      Value<String> mimeType,
      Value<String> originalFilename,
      Value<Uint8List> imageBytes,
      Value<String> sha256,
      Value<int> width,
      Value<int> height,
      Value<DateTime> createdAt,
      Value<bool> isActive,
      Value<int> rowid,
    });

final class $$ManagedAssetsTableReferences
    extends
        BaseReferences<_$AppDatabase, $ManagedAssetsTable, ManagedAssetRow> {
  $$ManagedAssetsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static MultiTypedResultKey<
    $UserProfileRevisionsTable,
    List<UserProfileRevisionRow>
  >
  _userProfileRevisionsRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.userProfileRevisions,
        aliasName: 'managed_assets__id__user_profile_revisions__photo_asset_id',
      );

  $$UserProfileRevisionsTableProcessedTableManager
  get userProfileRevisionsRefs {
    final manager = $$UserProfileRevisionsTableTableManager(
      $_db,
      $_db.userProfileRevisions,
    ).filter((f) => f.photoAssetId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _userProfileRevisionsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<
    $BusinessProfileVersionsTable,
    List<BusinessProfileVersionRow>
  >
  _businessProfileVersionsRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.businessProfileVersions,
        aliasName:
            'managed_assets__id__business_profile_versions__logo_asset_id',
      );

  $$BusinessProfileVersionsTableProcessedTableManager
  get businessProfileVersionsRefs {
    final manager = $$BusinessProfileVersionsTableTableManager(
      $_db,
      $_db.businessProfileVersions,
    ).filter((f) => f.logoAssetId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _businessProfileVersionsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$ManagedAssetsTableFilterComposer
    extends Composer<_$AppDatabase, $ManagedAssetsTable> {
  $$ManagedAssetsTableFilterComposer({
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

  ColumnFilters<String> get assetType => $composableBuilder(
    column: $table.assetType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get mimeType => $composableBuilder(
    column: $table.mimeType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get originalFilename => $composableBuilder(
    column: $table.originalFilename,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<Uint8List> get imageBytes => $composableBuilder(
    column: $table.imageBytes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sha256 => $composableBuilder(
    column: $table.sha256,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get width => $composableBuilder(
    column: $table.width,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get height => $composableBuilder(
    column: $table.height,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isActive => $composableBuilder(
    column: $table.isActive,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> userProfileRevisionsRefs(
    Expression<bool> Function($$UserProfileRevisionsTableFilterComposer f) f,
  ) {
    final $$UserProfileRevisionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.userProfileRevisions,
      getReferencedColumn: (t) => t.photoAssetId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$UserProfileRevisionsTableFilterComposer(
            $db: $db,
            $table: $db.userProfileRevisions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> businessProfileVersionsRefs(
    Expression<bool> Function($$BusinessProfileVersionsTableFilterComposer f) f,
  ) {
    final $$BusinessProfileVersionsTableFilterComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.businessProfileVersions,
          getReferencedColumn: (t) => t.logoAssetId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$BusinessProfileVersionsTableFilterComposer(
                $db: $db,
                $table: $db.businessProfileVersions,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }
}

class $$ManagedAssetsTableOrderingComposer
    extends Composer<_$AppDatabase, $ManagedAssetsTable> {
  $$ManagedAssetsTableOrderingComposer({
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

  ColumnOrderings<String> get assetType => $composableBuilder(
    column: $table.assetType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get mimeType => $composableBuilder(
    column: $table.mimeType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get originalFilename => $composableBuilder(
    column: $table.originalFilename,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<Uint8List> get imageBytes => $composableBuilder(
    column: $table.imageBytes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sha256 => $composableBuilder(
    column: $table.sha256,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get width => $composableBuilder(
    column: $table.width,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get height => $composableBuilder(
    column: $table.height,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isActive => $composableBuilder(
    column: $table.isActive,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ManagedAssetsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ManagedAssetsTable> {
  $$ManagedAssetsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get assetType =>
      $composableBuilder(column: $table.assetType, builder: (column) => column);

  GeneratedColumn<String> get mimeType =>
      $composableBuilder(column: $table.mimeType, builder: (column) => column);

  GeneratedColumn<String> get originalFilename => $composableBuilder(
    column: $table.originalFilename,
    builder: (column) => column,
  );

  GeneratedColumn<Uint8List> get imageBytes => $composableBuilder(
    column: $table.imageBytes,
    builder: (column) => column,
  );

  GeneratedColumn<String> get sha256 =>
      $composableBuilder(column: $table.sha256, builder: (column) => column);

  GeneratedColumn<int> get width =>
      $composableBuilder(column: $table.width, builder: (column) => column);

  GeneratedColumn<int> get height =>
      $composableBuilder(column: $table.height, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<bool> get isActive =>
      $composableBuilder(column: $table.isActive, builder: (column) => column);

  Expression<T> userProfileRevisionsRefs<T extends Object>(
    Expression<T> Function($$UserProfileRevisionsTableAnnotationComposer a) f,
  ) {
    final $$UserProfileRevisionsTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.userProfileRevisions,
          getReferencedColumn: (t) => t.photoAssetId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$UserProfileRevisionsTableAnnotationComposer(
                $db: $db,
                $table: $db.userProfileRevisions,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<T> businessProfileVersionsRefs<T extends Object>(
    Expression<T> Function($$BusinessProfileVersionsTableAnnotationComposer a)
    f,
  ) {
    final $$BusinessProfileVersionsTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.businessProfileVersions,
          getReferencedColumn: (t) => t.logoAssetId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$BusinessProfileVersionsTableAnnotationComposer(
                $db: $db,
                $table: $db.businessProfileVersions,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }
}

class $$ManagedAssetsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ManagedAssetsTable,
          ManagedAssetRow,
          $$ManagedAssetsTableFilterComposer,
          $$ManagedAssetsTableOrderingComposer,
          $$ManagedAssetsTableAnnotationComposer,
          $$ManagedAssetsTableCreateCompanionBuilder,
          $$ManagedAssetsTableUpdateCompanionBuilder,
          (ManagedAssetRow, $$ManagedAssetsTableReferences),
          ManagedAssetRow,
          PrefetchHooks Function({
            bool userProfileRevisionsRefs,
            bool businessProfileVersionsRefs,
          })
        > {
  $$ManagedAssetsTableTableManager(_$AppDatabase db, $ManagedAssetsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ManagedAssetsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ManagedAssetsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ManagedAssetsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> assetType = const Value.absent(),
                Value<String> mimeType = const Value.absent(),
                Value<String> originalFilename = const Value.absent(),
                Value<Uint8List> imageBytes = const Value.absent(),
                Value<String> sha256 = const Value.absent(),
                Value<int> width = const Value.absent(),
                Value<int> height = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<bool> isActive = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ManagedAssetsCompanion(
                id: id,
                assetType: assetType,
                mimeType: mimeType,
                originalFilename: originalFilename,
                imageBytes: imageBytes,
                sha256: sha256,
                width: width,
                height: height,
                createdAt: createdAt,
                isActive: isActive,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String assetType,
                required String mimeType,
                required String originalFilename,
                required Uint8List imageBytes,
                required String sha256,
                required int width,
                required int height,
                required DateTime createdAt,
                Value<bool> isActive = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ManagedAssetsCompanion.insert(
                id: id,
                assetType: assetType,
                mimeType: mimeType,
                originalFilename: originalFilename,
                imageBytes: imageBytes,
                sha256: sha256,
                width: width,
                height: height,
                createdAt: createdAt,
                isActive: isActive,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$ManagedAssetsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                userProfileRevisionsRefs = false,
                businessProfileVersionsRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (userProfileRevisionsRefs) db.userProfileRevisions,
                    if (businessProfileVersionsRefs) db.businessProfileVersions,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (userProfileRevisionsRefs)
                        await $_getPrefetchedData<
                          ManagedAssetRow,
                          $ManagedAssetsTable,
                          UserProfileRevisionRow
                        >(
                          currentTable: table,
                          referencedTable: $$ManagedAssetsTableReferences
                              ._userProfileRevisionsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ManagedAssetsTableReferences(
                                db,
                                table,
                                p0,
                              ).userProfileRevisionsRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.photoAssetId == item.id,
                              ),
                          typedResults: items,
                        ),
                      if (businessProfileVersionsRefs)
                        await $_getPrefetchedData<
                          ManagedAssetRow,
                          $ManagedAssetsTable,
                          BusinessProfileVersionRow
                        >(
                          currentTable: table,
                          referencedTable: $$ManagedAssetsTableReferences
                              ._businessProfileVersionsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ManagedAssetsTableReferences(
                                db,
                                table,
                                p0,
                              ).businessProfileVersionsRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.logoAssetId == item.id,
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

typedef $$ManagedAssetsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ManagedAssetsTable,
      ManagedAssetRow,
      $$ManagedAssetsTableFilterComposer,
      $$ManagedAssetsTableOrderingComposer,
      $$ManagedAssetsTableAnnotationComposer,
      $$ManagedAssetsTableCreateCompanionBuilder,
      $$ManagedAssetsTableUpdateCompanionBuilder,
      (ManagedAssetRow, $$ManagedAssetsTableReferences),
      ManagedAssetRow,
      PrefetchHooks Function({
        bool userProfileRevisionsRefs,
        bool businessProfileVersionsRefs,
      })
    >;
typedef $$UserProfileRevisionsTableCreateCompanionBuilder =
    UserProfileRevisionsCompanion Function({
      Value<int> id,
      required int userId,
      required int revisionNumber,
      required String displayName,
      Value<String?> phoneNumber,
      Value<String?> email,
      Value<String?> photoAssetId,
      required DateTime createdAt,
      Value<bool> isCurrent,
    });
typedef $$UserProfileRevisionsTableUpdateCompanionBuilder =
    UserProfileRevisionsCompanion Function({
      Value<int> id,
      Value<int> userId,
      Value<int> revisionNumber,
      Value<String> displayName,
      Value<String?> phoneNumber,
      Value<String?> email,
      Value<String?> photoAssetId,
      Value<DateTime> createdAt,
      Value<bool> isCurrent,
    });

final class $$UserProfileRevisionsTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $UserProfileRevisionsTable,
          UserProfileRevisionRow
        > {
  $$UserProfileRevisionsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $AppUsersTable _userIdTable(_$AppDatabase db) =>
      db.appUsers.createAlias('user_profile_revisions__user_id__app_users__id');

  $$AppUsersTableProcessedTableManager get userId {
    final $_column = $_itemColumn<int>('user_id')!;

    final manager = $$AppUsersTableTableManager(
      $_db,
      $_db.appUsers,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_userIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $ManagedAssetsTable _photoAssetIdTable(_$AppDatabase db) =>
      db.managedAssets.createAlias(
        'user_profile_revisions__photo_asset_id__managed_assets__id',
      );

  $$ManagedAssetsTableProcessedTableManager? get photoAssetId {
    final $_column = $_itemColumn<String>('photo_asset_id');
    if ($_column == null) return null;
    final manager = $$ManagedAssetsTableTableManager(
      $_db,
      $_db.managedAssets,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_photoAssetIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$UserProfileRevisionsTableFilterComposer
    extends Composer<_$AppDatabase, $UserProfileRevisionsTable> {
  $$UserProfileRevisionsTableFilterComposer({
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

  ColumnFilters<int> get revisionNumber => $composableBuilder(
    column: $table.revisionNumber,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get displayName => $composableBuilder(
    column: $table.displayName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get phoneNumber => $composableBuilder(
    column: $table.phoneNumber,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get email => $composableBuilder(
    column: $table.email,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isCurrent => $composableBuilder(
    column: $table.isCurrent,
    builder: (column) => ColumnFilters(column),
  );

  $$AppUsersTableFilterComposer get userId {
    final $$AppUsersTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.userId,
      referencedTable: $db.appUsers,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AppUsersTableFilterComposer(
            $db: $db,
            $table: $db.appUsers,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ManagedAssetsTableFilterComposer get photoAssetId {
    final $$ManagedAssetsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.photoAssetId,
      referencedTable: $db.managedAssets,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ManagedAssetsTableFilterComposer(
            $db: $db,
            $table: $db.managedAssets,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$UserProfileRevisionsTableOrderingComposer
    extends Composer<_$AppDatabase, $UserProfileRevisionsTable> {
  $$UserProfileRevisionsTableOrderingComposer({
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

  ColumnOrderings<int> get revisionNumber => $composableBuilder(
    column: $table.revisionNumber,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get displayName => $composableBuilder(
    column: $table.displayName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get phoneNumber => $composableBuilder(
    column: $table.phoneNumber,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get email => $composableBuilder(
    column: $table.email,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isCurrent => $composableBuilder(
    column: $table.isCurrent,
    builder: (column) => ColumnOrderings(column),
  );

  $$AppUsersTableOrderingComposer get userId {
    final $$AppUsersTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.userId,
      referencedTable: $db.appUsers,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AppUsersTableOrderingComposer(
            $db: $db,
            $table: $db.appUsers,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ManagedAssetsTableOrderingComposer get photoAssetId {
    final $$ManagedAssetsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.photoAssetId,
      referencedTable: $db.managedAssets,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ManagedAssetsTableOrderingComposer(
            $db: $db,
            $table: $db.managedAssets,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$UserProfileRevisionsTableAnnotationComposer
    extends Composer<_$AppDatabase, $UserProfileRevisionsTable> {
  $$UserProfileRevisionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get revisionNumber => $composableBuilder(
    column: $table.revisionNumber,
    builder: (column) => column,
  );

  GeneratedColumn<String> get displayName => $composableBuilder(
    column: $table.displayName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get phoneNumber => $composableBuilder(
    column: $table.phoneNumber,
    builder: (column) => column,
  );

  GeneratedColumn<String> get email =>
      $composableBuilder(column: $table.email, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<bool> get isCurrent =>
      $composableBuilder(column: $table.isCurrent, builder: (column) => column);

  $$AppUsersTableAnnotationComposer get userId {
    final $$AppUsersTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.userId,
      referencedTable: $db.appUsers,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AppUsersTableAnnotationComposer(
            $db: $db,
            $table: $db.appUsers,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ManagedAssetsTableAnnotationComposer get photoAssetId {
    final $$ManagedAssetsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.photoAssetId,
      referencedTable: $db.managedAssets,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ManagedAssetsTableAnnotationComposer(
            $db: $db,
            $table: $db.managedAssets,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$UserProfileRevisionsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $UserProfileRevisionsTable,
          UserProfileRevisionRow,
          $$UserProfileRevisionsTableFilterComposer,
          $$UserProfileRevisionsTableOrderingComposer,
          $$UserProfileRevisionsTableAnnotationComposer,
          $$UserProfileRevisionsTableCreateCompanionBuilder,
          $$UserProfileRevisionsTableUpdateCompanionBuilder,
          (UserProfileRevisionRow, $$UserProfileRevisionsTableReferences),
          UserProfileRevisionRow,
          PrefetchHooks Function({bool userId, bool photoAssetId})
        > {
  $$UserProfileRevisionsTableTableManager(
    _$AppDatabase db,
    $UserProfileRevisionsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$UserProfileRevisionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$UserProfileRevisionsTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$UserProfileRevisionsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> userId = const Value.absent(),
                Value<int> revisionNumber = const Value.absent(),
                Value<String> displayName = const Value.absent(),
                Value<String?> phoneNumber = const Value.absent(),
                Value<String?> email = const Value.absent(),
                Value<String?> photoAssetId = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<bool> isCurrent = const Value.absent(),
              }) => UserProfileRevisionsCompanion(
                id: id,
                userId: userId,
                revisionNumber: revisionNumber,
                displayName: displayName,
                phoneNumber: phoneNumber,
                email: email,
                photoAssetId: photoAssetId,
                createdAt: createdAt,
                isCurrent: isCurrent,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int userId,
                required int revisionNumber,
                required String displayName,
                Value<String?> phoneNumber = const Value.absent(),
                Value<String?> email = const Value.absent(),
                Value<String?> photoAssetId = const Value.absent(),
                required DateTime createdAt,
                Value<bool> isCurrent = const Value.absent(),
              }) => UserProfileRevisionsCompanion.insert(
                id: id,
                userId: userId,
                revisionNumber: revisionNumber,
                displayName: displayName,
                phoneNumber: phoneNumber,
                email: email,
                photoAssetId: photoAssetId,
                createdAt: createdAt,
                isCurrent: isCurrent,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$UserProfileRevisionsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({userId = false, photoAssetId = false}) {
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
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.userId,
                                referencedTable:
                                    $$UserProfileRevisionsTableReferences
                                        ._userIdTable(db),
                                referencedColumn:
                                    $$UserProfileRevisionsTableReferences
                                        ._userIdTable(db)
                                        .id,
                              )
                              as T;
                    }
                    if (photoAssetId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.photoAssetId,
                                referencedTable:
                                    $$UserProfileRevisionsTableReferences
                                        ._photoAssetIdTable(db),
                                referencedColumn:
                                    $$UserProfileRevisionsTableReferences
                                        ._photoAssetIdTable(db)
                                        .id,
                              )
                              as T;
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

typedef $$UserProfileRevisionsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $UserProfileRevisionsTable,
      UserProfileRevisionRow,
      $$UserProfileRevisionsTableFilterComposer,
      $$UserProfileRevisionsTableOrderingComposer,
      $$UserProfileRevisionsTableAnnotationComposer,
      $$UserProfileRevisionsTableCreateCompanionBuilder,
      $$UserProfileRevisionsTableUpdateCompanionBuilder,
      (UserProfileRevisionRow, $$UserProfileRevisionsTableReferences),
      UserProfileRevisionRow,
      PrefetchHooks Function({bool userId, bool photoAssetId})
    >;
typedef $$BusinessProfileVersionsTableCreateCompanionBuilder =
    BusinessProfileVersionsCompanion Function({
      Value<int> id,
      required int versionNumber,
      required DateTime effectiveFrom,
      required DateTime createdAt,
      required DateTime updatedAt,
      Value<bool> isActive,
      Value<bool> isDraft,
      required String legalBusinessName,
      required String displayName,
      Value<String?> logoPath,
      Value<String?> logoAssetId,
      required String addressLine1,
      Value<String?> addressLine2,
      required String city,
      required String state,
      required String stateCode,
      required String pinCode,
      required String mobileNumber,
      Value<String?> email,
      required String gstin,
      required String pan,
      required String bankName,
      required String accountHolderName,
      required String accountNumber,
      required String ifscCode,
      required String branch,
      required String authorisedSignatoryName,
      Value<String?> signatureImagePath,
      required String invoiceTerms,
      required String defaultFinancialYear,
    });
typedef $$BusinessProfileVersionsTableUpdateCompanionBuilder =
    BusinessProfileVersionsCompanion Function({
      Value<int> id,
      Value<int> versionNumber,
      Value<DateTime> effectiveFrom,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<bool> isActive,
      Value<bool> isDraft,
      Value<String> legalBusinessName,
      Value<String> displayName,
      Value<String?> logoPath,
      Value<String?> logoAssetId,
      Value<String> addressLine1,
      Value<String?> addressLine2,
      Value<String> city,
      Value<String> state,
      Value<String> stateCode,
      Value<String> pinCode,
      Value<String> mobileNumber,
      Value<String?> email,
      Value<String> gstin,
      Value<String> pan,
      Value<String> bankName,
      Value<String> accountHolderName,
      Value<String> accountNumber,
      Value<String> ifscCode,
      Value<String> branch,
      Value<String> authorisedSignatoryName,
      Value<String?> signatureImagePath,
      Value<String> invoiceTerms,
      Value<String> defaultFinancialYear,
    });

final class $$BusinessProfileVersionsTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $BusinessProfileVersionsTable,
          BusinessProfileVersionRow
        > {
  $$BusinessProfileVersionsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $ManagedAssetsTable _logoAssetIdTable(_$AppDatabase db) =>
      db.managedAssets.createAlias(
        'business_profile_versions__logo_asset_id__managed_assets__id',
      );

  $$ManagedAssetsTableProcessedTableManager? get logoAssetId {
    final $_column = $_itemColumn<String>('logo_asset_id');
    if ($_column == null) return null;
    final manager = $$ManagedAssetsTableTableManager(
      $_db,
      $_db.managedAssets,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_logoAssetIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$BusinessProfileVersionsTableFilterComposer
    extends Composer<_$AppDatabase, $BusinessProfileVersionsTable> {
  $$BusinessProfileVersionsTableFilterComposer({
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

  ColumnFilters<int> get versionNumber => $composableBuilder(
    column: $table.versionNumber,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get effectiveFrom => $composableBuilder(
    column: $table.effectiveFrom,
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

  ColumnFilters<bool> get isActive => $composableBuilder(
    column: $table.isActive,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isDraft => $composableBuilder(
    column: $table.isDraft,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get legalBusinessName => $composableBuilder(
    column: $table.legalBusinessName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get displayName => $composableBuilder(
    column: $table.displayName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get logoPath => $composableBuilder(
    column: $table.logoPath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get addressLine1 => $composableBuilder(
    column: $table.addressLine1,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get addressLine2 => $composableBuilder(
    column: $table.addressLine2,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get city => $composableBuilder(
    column: $table.city,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get state => $composableBuilder(
    column: $table.state,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get stateCode => $composableBuilder(
    column: $table.stateCode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get pinCode => $composableBuilder(
    column: $table.pinCode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get mobileNumber => $composableBuilder(
    column: $table.mobileNumber,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get email => $composableBuilder(
    column: $table.email,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get gstin => $composableBuilder(
    column: $table.gstin,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get pan => $composableBuilder(
    column: $table.pan,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get bankName => $composableBuilder(
    column: $table.bankName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get accountHolderName => $composableBuilder(
    column: $table.accountHolderName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get accountNumber => $composableBuilder(
    column: $table.accountNumber,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get ifscCode => $composableBuilder(
    column: $table.ifscCode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get branch => $composableBuilder(
    column: $table.branch,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get authorisedSignatoryName => $composableBuilder(
    column: $table.authorisedSignatoryName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get signatureImagePath => $composableBuilder(
    column: $table.signatureImagePath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get invoiceTerms => $composableBuilder(
    column: $table.invoiceTerms,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get defaultFinancialYear => $composableBuilder(
    column: $table.defaultFinancialYear,
    builder: (column) => ColumnFilters(column),
  );

  $$ManagedAssetsTableFilterComposer get logoAssetId {
    final $$ManagedAssetsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.logoAssetId,
      referencedTable: $db.managedAssets,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ManagedAssetsTableFilterComposer(
            $db: $db,
            $table: $db.managedAssets,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$BusinessProfileVersionsTableOrderingComposer
    extends Composer<_$AppDatabase, $BusinessProfileVersionsTable> {
  $$BusinessProfileVersionsTableOrderingComposer({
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

  ColumnOrderings<int> get versionNumber => $composableBuilder(
    column: $table.versionNumber,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get effectiveFrom => $composableBuilder(
    column: $table.effectiveFrom,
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

  ColumnOrderings<bool> get isActive => $composableBuilder(
    column: $table.isActive,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isDraft => $composableBuilder(
    column: $table.isDraft,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get legalBusinessName => $composableBuilder(
    column: $table.legalBusinessName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get displayName => $composableBuilder(
    column: $table.displayName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get logoPath => $composableBuilder(
    column: $table.logoPath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get addressLine1 => $composableBuilder(
    column: $table.addressLine1,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get addressLine2 => $composableBuilder(
    column: $table.addressLine2,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get city => $composableBuilder(
    column: $table.city,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get state => $composableBuilder(
    column: $table.state,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get stateCode => $composableBuilder(
    column: $table.stateCode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get pinCode => $composableBuilder(
    column: $table.pinCode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get mobileNumber => $composableBuilder(
    column: $table.mobileNumber,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get email => $composableBuilder(
    column: $table.email,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get gstin => $composableBuilder(
    column: $table.gstin,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get pan => $composableBuilder(
    column: $table.pan,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get bankName => $composableBuilder(
    column: $table.bankName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get accountHolderName => $composableBuilder(
    column: $table.accountHolderName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get accountNumber => $composableBuilder(
    column: $table.accountNumber,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get ifscCode => $composableBuilder(
    column: $table.ifscCode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get branch => $composableBuilder(
    column: $table.branch,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get authorisedSignatoryName => $composableBuilder(
    column: $table.authorisedSignatoryName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get signatureImagePath => $composableBuilder(
    column: $table.signatureImagePath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get invoiceTerms => $composableBuilder(
    column: $table.invoiceTerms,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get defaultFinancialYear => $composableBuilder(
    column: $table.defaultFinancialYear,
    builder: (column) => ColumnOrderings(column),
  );

  $$ManagedAssetsTableOrderingComposer get logoAssetId {
    final $$ManagedAssetsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.logoAssetId,
      referencedTable: $db.managedAssets,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ManagedAssetsTableOrderingComposer(
            $db: $db,
            $table: $db.managedAssets,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$BusinessProfileVersionsTableAnnotationComposer
    extends Composer<_$AppDatabase, $BusinessProfileVersionsTable> {
  $$BusinessProfileVersionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get versionNumber => $composableBuilder(
    column: $table.versionNumber,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get effectiveFrom => $composableBuilder(
    column: $table.effectiveFrom,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<bool> get isActive =>
      $composableBuilder(column: $table.isActive, builder: (column) => column);

  GeneratedColumn<bool> get isDraft =>
      $composableBuilder(column: $table.isDraft, builder: (column) => column);

  GeneratedColumn<String> get legalBusinessName => $composableBuilder(
    column: $table.legalBusinessName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get displayName => $composableBuilder(
    column: $table.displayName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get logoPath =>
      $composableBuilder(column: $table.logoPath, builder: (column) => column);

  GeneratedColumn<String> get addressLine1 => $composableBuilder(
    column: $table.addressLine1,
    builder: (column) => column,
  );

  GeneratedColumn<String> get addressLine2 => $composableBuilder(
    column: $table.addressLine2,
    builder: (column) => column,
  );

  GeneratedColumn<String> get city =>
      $composableBuilder(column: $table.city, builder: (column) => column);

  GeneratedColumn<String> get state =>
      $composableBuilder(column: $table.state, builder: (column) => column);

  GeneratedColumn<String> get stateCode =>
      $composableBuilder(column: $table.stateCode, builder: (column) => column);

  GeneratedColumn<String> get pinCode =>
      $composableBuilder(column: $table.pinCode, builder: (column) => column);

  GeneratedColumn<String> get mobileNumber => $composableBuilder(
    column: $table.mobileNumber,
    builder: (column) => column,
  );

  GeneratedColumn<String> get email =>
      $composableBuilder(column: $table.email, builder: (column) => column);

  GeneratedColumn<String> get gstin =>
      $composableBuilder(column: $table.gstin, builder: (column) => column);

  GeneratedColumn<String> get pan =>
      $composableBuilder(column: $table.pan, builder: (column) => column);

  GeneratedColumn<String> get bankName =>
      $composableBuilder(column: $table.bankName, builder: (column) => column);

  GeneratedColumn<String> get accountHolderName => $composableBuilder(
    column: $table.accountHolderName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get accountNumber => $composableBuilder(
    column: $table.accountNumber,
    builder: (column) => column,
  );

  GeneratedColumn<String> get ifscCode =>
      $composableBuilder(column: $table.ifscCode, builder: (column) => column);

  GeneratedColumn<String> get branch =>
      $composableBuilder(column: $table.branch, builder: (column) => column);

  GeneratedColumn<String> get authorisedSignatoryName => $composableBuilder(
    column: $table.authorisedSignatoryName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get signatureImagePath => $composableBuilder(
    column: $table.signatureImagePath,
    builder: (column) => column,
  );

  GeneratedColumn<String> get invoiceTerms => $composableBuilder(
    column: $table.invoiceTerms,
    builder: (column) => column,
  );

  GeneratedColumn<String> get defaultFinancialYear => $composableBuilder(
    column: $table.defaultFinancialYear,
    builder: (column) => column,
  );

  $$ManagedAssetsTableAnnotationComposer get logoAssetId {
    final $$ManagedAssetsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.logoAssetId,
      referencedTable: $db.managedAssets,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ManagedAssetsTableAnnotationComposer(
            $db: $db,
            $table: $db.managedAssets,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$BusinessProfileVersionsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $BusinessProfileVersionsTable,
          BusinessProfileVersionRow,
          $$BusinessProfileVersionsTableFilterComposer,
          $$BusinessProfileVersionsTableOrderingComposer,
          $$BusinessProfileVersionsTableAnnotationComposer,
          $$BusinessProfileVersionsTableCreateCompanionBuilder,
          $$BusinessProfileVersionsTableUpdateCompanionBuilder,
          (BusinessProfileVersionRow, $$BusinessProfileVersionsTableReferences),
          BusinessProfileVersionRow,
          PrefetchHooks Function({bool logoAssetId})
        > {
  $$BusinessProfileVersionsTableTableManager(
    _$AppDatabase db,
    $BusinessProfileVersionsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$BusinessProfileVersionsTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer: () =>
              $$BusinessProfileVersionsTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$BusinessProfileVersionsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> versionNumber = const Value.absent(),
                Value<DateTime> effectiveFrom = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<bool> isActive = const Value.absent(),
                Value<bool> isDraft = const Value.absent(),
                Value<String> legalBusinessName = const Value.absent(),
                Value<String> displayName = const Value.absent(),
                Value<String?> logoPath = const Value.absent(),
                Value<String?> logoAssetId = const Value.absent(),
                Value<String> addressLine1 = const Value.absent(),
                Value<String?> addressLine2 = const Value.absent(),
                Value<String> city = const Value.absent(),
                Value<String> state = const Value.absent(),
                Value<String> stateCode = const Value.absent(),
                Value<String> pinCode = const Value.absent(),
                Value<String> mobileNumber = const Value.absent(),
                Value<String?> email = const Value.absent(),
                Value<String> gstin = const Value.absent(),
                Value<String> pan = const Value.absent(),
                Value<String> bankName = const Value.absent(),
                Value<String> accountHolderName = const Value.absent(),
                Value<String> accountNumber = const Value.absent(),
                Value<String> ifscCode = const Value.absent(),
                Value<String> branch = const Value.absent(),
                Value<String> authorisedSignatoryName = const Value.absent(),
                Value<String?> signatureImagePath = const Value.absent(),
                Value<String> invoiceTerms = const Value.absent(),
                Value<String> defaultFinancialYear = const Value.absent(),
              }) => BusinessProfileVersionsCompanion(
                id: id,
                versionNumber: versionNumber,
                effectiveFrom: effectiveFrom,
                createdAt: createdAt,
                updatedAt: updatedAt,
                isActive: isActive,
                isDraft: isDraft,
                legalBusinessName: legalBusinessName,
                displayName: displayName,
                logoPath: logoPath,
                logoAssetId: logoAssetId,
                addressLine1: addressLine1,
                addressLine2: addressLine2,
                city: city,
                state: state,
                stateCode: stateCode,
                pinCode: pinCode,
                mobileNumber: mobileNumber,
                email: email,
                gstin: gstin,
                pan: pan,
                bankName: bankName,
                accountHolderName: accountHolderName,
                accountNumber: accountNumber,
                ifscCode: ifscCode,
                branch: branch,
                authorisedSignatoryName: authorisedSignatoryName,
                signatureImagePath: signatureImagePath,
                invoiceTerms: invoiceTerms,
                defaultFinancialYear: defaultFinancialYear,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int versionNumber,
                required DateTime effectiveFrom,
                required DateTime createdAt,
                required DateTime updatedAt,
                Value<bool> isActive = const Value.absent(),
                Value<bool> isDraft = const Value.absent(),
                required String legalBusinessName,
                required String displayName,
                Value<String?> logoPath = const Value.absent(),
                Value<String?> logoAssetId = const Value.absent(),
                required String addressLine1,
                Value<String?> addressLine2 = const Value.absent(),
                required String city,
                required String state,
                required String stateCode,
                required String pinCode,
                required String mobileNumber,
                Value<String?> email = const Value.absent(),
                required String gstin,
                required String pan,
                required String bankName,
                required String accountHolderName,
                required String accountNumber,
                required String ifscCode,
                required String branch,
                required String authorisedSignatoryName,
                Value<String?> signatureImagePath = const Value.absent(),
                required String invoiceTerms,
                required String defaultFinancialYear,
              }) => BusinessProfileVersionsCompanion.insert(
                id: id,
                versionNumber: versionNumber,
                effectiveFrom: effectiveFrom,
                createdAt: createdAt,
                updatedAt: updatedAt,
                isActive: isActive,
                isDraft: isDraft,
                legalBusinessName: legalBusinessName,
                displayName: displayName,
                logoPath: logoPath,
                logoAssetId: logoAssetId,
                addressLine1: addressLine1,
                addressLine2: addressLine2,
                city: city,
                state: state,
                stateCode: stateCode,
                pinCode: pinCode,
                mobileNumber: mobileNumber,
                email: email,
                gstin: gstin,
                pan: pan,
                bankName: bankName,
                accountHolderName: accountHolderName,
                accountNumber: accountNumber,
                ifscCode: ifscCode,
                branch: branch,
                authorisedSignatoryName: authorisedSignatoryName,
                signatureImagePath: signatureImagePath,
                invoiceTerms: invoiceTerms,
                defaultFinancialYear: defaultFinancialYear,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$BusinessProfileVersionsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({logoAssetId = false}) {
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
                    if (logoAssetId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.logoAssetId,
                                referencedTable:
                                    $$BusinessProfileVersionsTableReferences
                                        ._logoAssetIdTable(db),
                                referencedColumn:
                                    $$BusinessProfileVersionsTableReferences
                                        ._logoAssetIdTable(db)
                                        .id,
                              )
                              as T;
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

typedef $$BusinessProfileVersionsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $BusinessProfileVersionsTable,
      BusinessProfileVersionRow,
      $$BusinessProfileVersionsTableFilterComposer,
      $$BusinessProfileVersionsTableOrderingComposer,
      $$BusinessProfileVersionsTableAnnotationComposer,
      $$BusinessProfileVersionsTableCreateCompanionBuilder,
      $$BusinessProfileVersionsTableUpdateCompanionBuilder,
      (BusinessProfileVersionRow, $$BusinessProfileVersionsTableReferences),
      BusinessProfileVersionRow,
      PrefetchHooks Function({bool logoAssetId})
    >;
typedef $$AppSettingsTableCreateCompanionBuilder =
    AppSettingsCompanion Function({
      required String settingKey,
      required String settingValue,
      required DateTime updatedAt,
      Value<int> rowid,
    });
typedef $$AppSettingsTableUpdateCompanionBuilder =
    AppSettingsCompanion Function({
      Value<String> settingKey,
      Value<String> settingValue,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });

class $$AppSettingsTableFilterComposer
    extends Composer<_$AppDatabase, $AppSettingsTable> {
  $$AppSettingsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get settingKey => $composableBuilder(
    column: $table.settingKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get settingValue => $composableBuilder(
    column: $table.settingValue,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$AppSettingsTableOrderingComposer
    extends Composer<_$AppDatabase, $AppSettingsTable> {
  $$AppSettingsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get settingKey => $composableBuilder(
    column: $table.settingKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get settingValue => $composableBuilder(
    column: $table.settingValue,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AppSettingsTableAnnotationComposer
    extends Composer<_$AppDatabase, $AppSettingsTable> {
  $$AppSettingsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get settingKey => $composableBuilder(
    column: $table.settingKey,
    builder: (column) => column,
  );

  GeneratedColumn<String> get settingValue => $composableBuilder(
    column: $table.settingValue,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$AppSettingsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AppSettingsTable,
          AppSetting,
          $$AppSettingsTableFilterComposer,
          $$AppSettingsTableOrderingComposer,
          $$AppSettingsTableAnnotationComposer,
          $$AppSettingsTableCreateCompanionBuilder,
          $$AppSettingsTableUpdateCompanionBuilder,
          (
            AppSetting,
            BaseReferences<_$AppDatabase, $AppSettingsTable, AppSetting>,
          ),
          AppSetting,
          PrefetchHooks Function()
        > {
  $$AppSettingsTableTableManager(_$AppDatabase db, $AppSettingsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AppSettingsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AppSettingsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AppSettingsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> settingKey = const Value.absent(),
                Value<String> settingValue = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AppSettingsCompanion(
                settingKey: settingKey,
                settingValue: settingValue,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String settingKey,
                required String settingValue,
                required DateTime updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => AppSettingsCompanion.insert(
                settingKey: settingKey,
                settingValue: settingValue,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$AppSettingsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AppSettingsTable,
      AppSetting,
      $$AppSettingsTableFilterComposer,
      $$AppSettingsTableOrderingComposer,
      $$AppSettingsTableAnnotationComposer,
      $$AppSettingsTableCreateCompanionBuilder,
      $$AppSettingsTableUpdateCompanionBuilder,
      (
        AppSetting,
        BaseReferences<_$AppDatabase, $AppSettingsTable, AppSetting>,
      ),
      AppSetting,
      PrefetchHooks Function()
    >;
typedef $$AuditEventsTableCreateCompanionBuilder =
    AuditEventsCompanion Function({
      Value<int> id,
      required String eventType,
      Value<int?> actorUserId,
      Value<String?> redactedDetails,
      required DateTime occurredAt,
    });
typedef $$AuditEventsTableUpdateCompanionBuilder =
    AuditEventsCompanion Function({
      Value<int> id,
      Value<String> eventType,
      Value<int?> actorUserId,
      Value<String?> redactedDetails,
      Value<DateTime> occurredAt,
    });

class $$AuditEventsTableFilterComposer
    extends Composer<_$AppDatabase, $AuditEventsTable> {
  $$AuditEventsTableFilterComposer({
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

  ColumnFilters<String> get eventType => $composableBuilder(
    column: $table.eventType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get actorUserId => $composableBuilder(
    column: $table.actorUserId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get redactedDetails => $composableBuilder(
    column: $table.redactedDetails,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get occurredAt => $composableBuilder(
    column: $table.occurredAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$AuditEventsTableOrderingComposer
    extends Composer<_$AppDatabase, $AuditEventsTable> {
  $$AuditEventsTableOrderingComposer({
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

  ColumnOrderings<String> get eventType => $composableBuilder(
    column: $table.eventType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get actorUserId => $composableBuilder(
    column: $table.actorUserId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get redactedDetails => $composableBuilder(
    column: $table.redactedDetails,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get occurredAt => $composableBuilder(
    column: $table.occurredAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AuditEventsTableAnnotationComposer
    extends Composer<_$AppDatabase, $AuditEventsTable> {
  $$AuditEventsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get eventType =>
      $composableBuilder(column: $table.eventType, builder: (column) => column);

  GeneratedColumn<int> get actorUserId => $composableBuilder(
    column: $table.actorUserId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get redactedDetails => $composableBuilder(
    column: $table.redactedDetails,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get occurredAt => $composableBuilder(
    column: $table.occurredAt,
    builder: (column) => column,
  );
}

class $$AuditEventsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AuditEventsTable,
          AuditEvent,
          $$AuditEventsTableFilterComposer,
          $$AuditEventsTableOrderingComposer,
          $$AuditEventsTableAnnotationComposer,
          $$AuditEventsTableCreateCompanionBuilder,
          $$AuditEventsTableUpdateCompanionBuilder,
          (
            AuditEvent,
            BaseReferences<_$AppDatabase, $AuditEventsTable, AuditEvent>,
          ),
          AuditEvent,
          PrefetchHooks Function()
        > {
  $$AuditEventsTableTableManager(_$AppDatabase db, $AuditEventsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AuditEventsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AuditEventsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AuditEventsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> eventType = const Value.absent(),
                Value<int?> actorUserId = const Value.absent(),
                Value<String?> redactedDetails = const Value.absent(),
                Value<DateTime> occurredAt = const Value.absent(),
              }) => AuditEventsCompanion(
                id: id,
                eventType: eventType,
                actorUserId: actorUserId,
                redactedDetails: redactedDetails,
                occurredAt: occurredAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String eventType,
                Value<int?> actorUserId = const Value.absent(),
                Value<String?> redactedDetails = const Value.absent(),
                required DateTime occurredAt,
              }) => AuditEventsCompanion.insert(
                id: id,
                eventType: eventType,
                actorUserId: actorUserId,
                redactedDetails: redactedDetails,
                occurredAt: occurredAt,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$AuditEventsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AuditEventsTable,
      AuditEvent,
      $$AuditEventsTableFilterComposer,
      $$AuditEventsTableOrderingComposer,
      $$AuditEventsTableAnnotationComposer,
      $$AuditEventsTableCreateCompanionBuilder,
      $$AuditEventsTableUpdateCompanionBuilder,
      (
        AuditEvent,
        BaseReferences<_$AppDatabase, $AuditEventsTable, AuditEvent>,
      ),
      AuditEvent,
      PrefetchHooks Function()
    >;
typedef $$PartiesTableCreateCompanionBuilder =
    PartiesCompanion Function({
      Value<int> id,
      required String partyName,
      required String normalizedName,
      Value<String?> contactPersonName,
      Value<String?> normalizedContactName,
      Value<String?> mobileNumber,
      Value<String?> alternateMobileNumber,
      Value<String?> email,
      Value<String?> billingAddressLine1,
      Value<String?> billingAddressLine2,
      Value<String?> billingCity,
      Value<String?> billingState,
      Value<String?> billingStateCode,
      Value<String?> billingPinCode,
      Value<bool> shippingSameAsBilling,
      Value<String?> shippingAddressLine1,
      Value<String?> shippingAddressLine2,
      Value<String?> shippingCity,
      Value<String?> shippingState,
      Value<String?> shippingStateCode,
      Value<String?> shippingPinCode,
      Value<bool> gstRegistered,
      Value<String?> gstin,
      Value<String?> pan,
      Value<String?> notes,
      Value<bool> isActive,
      required DateTime createdAt,
      required DateTime updatedAt,
    });
typedef $$PartiesTableUpdateCompanionBuilder =
    PartiesCompanion Function({
      Value<int> id,
      Value<String> partyName,
      Value<String> normalizedName,
      Value<String?> contactPersonName,
      Value<String?> normalizedContactName,
      Value<String?> mobileNumber,
      Value<String?> alternateMobileNumber,
      Value<String?> email,
      Value<String?> billingAddressLine1,
      Value<String?> billingAddressLine2,
      Value<String?> billingCity,
      Value<String?> billingState,
      Value<String?> billingStateCode,
      Value<String?> billingPinCode,
      Value<bool> shippingSameAsBilling,
      Value<String?> shippingAddressLine1,
      Value<String?> shippingAddressLine2,
      Value<String?> shippingCity,
      Value<String?> shippingState,
      Value<String?> shippingStateCode,
      Value<String?> shippingPinCode,
      Value<bool> gstRegistered,
      Value<String?> gstin,
      Value<String?> pan,
      Value<String?> notes,
      Value<bool> isActive,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
    });

final class $$PartiesTableReferences
    extends BaseReferences<_$AppDatabase, $PartiesTable, PartyRow> {
  $$PartiesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$ChallansTable, List<ChallanRow>>
  _challansRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.challans,
    aliasName: 'parties__id__challans__party_id',
  );

  $$ChallansTableProcessedTableManager get challansRefs {
    final manager = $$ChallansTableTableManager(
      $_db,
      $_db.challans,
    ).filter((f) => f.partyId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_challansRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$BillsTable, List<BillRow>> _billsRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.bills,
    aliasName: 'parties__id__bills__party_id',
  );

  $$BillsTableProcessedTableManager get billsRefs {
    final manager = $$BillsTableTableManager(
      $_db,
      $_db.bills,
    ).filter((f) => f.partyId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_billsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$PartiesTableFilterComposer
    extends Composer<_$AppDatabase, $PartiesTable> {
  $$PartiesTableFilterComposer({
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

  ColumnFilters<String> get partyName => $composableBuilder(
    column: $table.partyName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get normalizedName => $composableBuilder(
    column: $table.normalizedName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get contactPersonName => $composableBuilder(
    column: $table.contactPersonName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get normalizedContactName => $composableBuilder(
    column: $table.normalizedContactName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get mobileNumber => $composableBuilder(
    column: $table.mobileNumber,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get alternateMobileNumber => $composableBuilder(
    column: $table.alternateMobileNumber,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get email => $composableBuilder(
    column: $table.email,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get billingAddressLine1 => $composableBuilder(
    column: $table.billingAddressLine1,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get billingAddressLine2 => $composableBuilder(
    column: $table.billingAddressLine2,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get billingCity => $composableBuilder(
    column: $table.billingCity,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get billingState => $composableBuilder(
    column: $table.billingState,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get billingStateCode => $composableBuilder(
    column: $table.billingStateCode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get billingPinCode => $composableBuilder(
    column: $table.billingPinCode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get shippingSameAsBilling => $composableBuilder(
    column: $table.shippingSameAsBilling,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get shippingAddressLine1 => $composableBuilder(
    column: $table.shippingAddressLine1,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get shippingAddressLine2 => $composableBuilder(
    column: $table.shippingAddressLine2,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get shippingCity => $composableBuilder(
    column: $table.shippingCity,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get shippingState => $composableBuilder(
    column: $table.shippingState,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get shippingStateCode => $composableBuilder(
    column: $table.shippingStateCode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get shippingPinCode => $composableBuilder(
    column: $table.shippingPinCode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get gstRegistered => $composableBuilder(
    column: $table.gstRegistered,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get gstin => $composableBuilder(
    column: $table.gstin,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get pan => $composableBuilder(
    column: $table.pan,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isActive => $composableBuilder(
    column: $table.isActive,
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

  Expression<bool> challansRefs(
    Expression<bool> Function($$ChallansTableFilterComposer f) f,
  ) {
    final $$ChallansTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.challans,
      getReferencedColumn: (t) => t.partyId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ChallansTableFilterComposer(
            $db: $db,
            $table: $db.challans,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> billsRefs(
    Expression<bool> Function($$BillsTableFilterComposer f) f,
  ) {
    final $$BillsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.bills,
      getReferencedColumn: (t) => t.partyId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BillsTableFilterComposer(
            $db: $db,
            $table: $db.bills,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$PartiesTableOrderingComposer
    extends Composer<_$AppDatabase, $PartiesTable> {
  $$PartiesTableOrderingComposer({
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

  ColumnOrderings<String> get partyName => $composableBuilder(
    column: $table.partyName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get normalizedName => $composableBuilder(
    column: $table.normalizedName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get contactPersonName => $composableBuilder(
    column: $table.contactPersonName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get normalizedContactName => $composableBuilder(
    column: $table.normalizedContactName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get mobileNumber => $composableBuilder(
    column: $table.mobileNumber,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get alternateMobileNumber => $composableBuilder(
    column: $table.alternateMobileNumber,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get email => $composableBuilder(
    column: $table.email,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get billingAddressLine1 => $composableBuilder(
    column: $table.billingAddressLine1,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get billingAddressLine2 => $composableBuilder(
    column: $table.billingAddressLine2,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get billingCity => $composableBuilder(
    column: $table.billingCity,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get billingState => $composableBuilder(
    column: $table.billingState,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get billingStateCode => $composableBuilder(
    column: $table.billingStateCode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get billingPinCode => $composableBuilder(
    column: $table.billingPinCode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get shippingSameAsBilling => $composableBuilder(
    column: $table.shippingSameAsBilling,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get shippingAddressLine1 => $composableBuilder(
    column: $table.shippingAddressLine1,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get shippingAddressLine2 => $composableBuilder(
    column: $table.shippingAddressLine2,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get shippingCity => $composableBuilder(
    column: $table.shippingCity,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get shippingState => $composableBuilder(
    column: $table.shippingState,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get shippingStateCode => $composableBuilder(
    column: $table.shippingStateCode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get shippingPinCode => $composableBuilder(
    column: $table.shippingPinCode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get gstRegistered => $composableBuilder(
    column: $table.gstRegistered,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get gstin => $composableBuilder(
    column: $table.gstin,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get pan => $composableBuilder(
    column: $table.pan,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isActive => $composableBuilder(
    column: $table.isActive,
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
}

class $$PartiesTableAnnotationComposer
    extends Composer<_$AppDatabase, $PartiesTable> {
  $$PartiesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get partyName =>
      $composableBuilder(column: $table.partyName, builder: (column) => column);

  GeneratedColumn<String> get normalizedName => $composableBuilder(
    column: $table.normalizedName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get contactPersonName => $composableBuilder(
    column: $table.contactPersonName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get normalizedContactName => $composableBuilder(
    column: $table.normalizedContactName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get mobileNumber => $composableBuilder(
    column: $table.mobileNumber,
    builder: (column) => column,
  );

  GeneratedColumn<String> get alternateMobileNumber => $composableBuilder(
    column: $table.alternateMobileNumber,
    builder: (column) => column,
  );

  GeneratedColumn<String> get email =>
      $composableBuilder(column: $table.email, builder: (column) => column);

  GeneratedColumn<String> get billingAddressLine1 => $composableBuilder(
    column: $table.billingAddressLine1,
    builder: (column) => column,
  );

  GeneratedColumn<String> get billingAddressLine2 => $composableBuilder(
    column: $table.billingAddressLine2,
    builder: (column) => column,
  );

  GeneratedColumn<String> get billingCity => $composableBuilder(
    column: $table.billingCity,
    builder: (column) => column,
  );

  GeneratedColumn<String> get billingState => $composableBuilder(
    column: $table.billingState,
    builder: (column) => column,
  );

  GeneratedColumn<String> get billingStateCode => $composableBuilder(
    column: $table.billingStateCode,
    builder: (column) => column,
  );

  GeneratedColumn<String> get billingPinCode => $composableBuilder(
    column: $table.billingPinCode,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get shippingSameAsBilling => $composableBuilder(
    column: $table.shippingSameAsBilling,
    builder: (column) => column,
  );

  GeneratedColumn<String> get shippingAddressLine1 => $composableBuilder(
    column: $table.shippingAddressLine1,
    builder: (column) => column,
  );

  GeneratedColumn<String> get shippingAddressLine2 => $composableBuilder(
    column: $table.shippingAddressLine2,
    builder: (column) => column,
  );

  GeneratedColumn<String> get shippingCity => $composableBuilder(
    column: $table.shippingCity,
    builder: (column) => column,
  );

  GeneratedColumn<String> get shippingState => $composableBuilder(
    column: $table.shippingState,
    builder: (column) => column,
  );

  GeneratedColumn<String> get shippingStateCode => $composableBuilder(
    column: $table.shippingStateCode,
    builder: (column) => column,
  );

  GeneratedColumn<String> get shippingPinCode => $composableBuilder(
    column: $table.shippingPinCode,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get gstRegistered => $composableBuilder(
    column: $table.gstRegistered,
    builder: (column) => column,
  );

  GeneratedColumn<String> get gstin =>
      $composableBuilder(column: $table.gstin, builder: (column) => column);

  GeneratedColumn<String> get pan =>
      $composableBuilder(column: $table.pan, builder: (column) => column);

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumn<bool> get isActive =>
      $composableBuilder(column: $table.isActive, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  Expression<T> challansRefs<T extends Object>(
    Expression<T> Function($$ChallansTableAnnotationComposer a) f,
  ) {
    final $$ChallansTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.challans,
      getReferencedColumn: (t) => t.partyId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ChallansTableAnnotationComposer(
            $db: $db,
            $table: $db.challans,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> billsRefs<T extends Object>(
    Expression<T> Function($$BillsTableAnnotationComposer a) f,
  ) {
    final $$BillsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.bills,
      getReferencedColumn: (t) => t.partyId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BillsTableAnnotationComposer(
            $db: $db,
            $table: $db.bills,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$PartiesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PartiesTable,
          PartyRow,
          $$PartiesTableFilterComposer,
          $$PartiesTableOrderingComposer,
          $$PartiesTableAnnotationComposer,
          $$PartiesTableCreateCompanionBuilder,
          $$PartiesTableUpdateCompanionBuilder,
          (PartyRow, $$PartiesTableReferences),
          PartyRow,
          PrefetchHooks Function({bool challansRefs, bool billsRefs})
        > {
  $$PartiesTableTableManager(_$AppDatabase db, $PartiesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PartiesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PartiesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PartiesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> partyName = const Value.absent(),
                Value<String> normalizedName = const Value.absent(),
                Value<String?> contactPersonName = const Value.absent(),
                Value<String?> normalizedContactName = const Value.absent(),
                Value<String?> mobileNumber = const Value.absent(),
                Value<String?> alternateMobileNumber = const Value.absent(),
                Value<String?> email = const Value.absent(),
                Value<String?> billingAddressLine1 = const Value.absent(),
                Value<String?> billingAddressLine2 = const Value.absent(),
                Value<String?> billingCity = const Value.absent(),
                Value<String?> billingState = const Value.absent(),
                Value<String?> billingStateCode = const Value.absent(),
                Value<String?> billingPinCode = const Value.absent(),
                Value<bool> shippingSameAsBilling = const Value.absent(),
                Value<String?> shippingAddressLine1 = const Value.absent(),
                Value<String?> shippingAddressLine2 = const Value.absent(),
                Value<String?> shippingCity = const Value.absent(),
                Value<String?> shippingState = const Value.absent(),
                Value<String?> shippingStateCode = const Value.absent(),
                Value<String?> shippingPinCode = const Value.absent(),
                Value<bool> gstRegistered = const Value.absent(),
                Value<String?> gstin = const Value.absent(),
                Value<String?> pan = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<bool> isActive = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
              }) => PartiesCompanion(
                id: id,
                partyName: partyName,
                normalizedName: normalizedName,
                contactPersonName: contactPersonName,
                normalizedContactName: normalizedContactName,
                mobileNumber: mobileNumber,
                alternateMobileNumber: alternateMobileNumber,
                email: email,
                billingAddressLine1: billingAddressLine1,
                billingAddressLine2: billingAddressLine2,
                billingCity: billingCity,
                billingState: billingState,
                billingStateCode: billingStateCode,
                billingPinCode: billingPinCode,
                shippingSameAsBilling: shippingSameAsBilling,
                shippingAddressLine1: shippingAddressLine1,
                shippingAddressLine2: shippingAddressLine2,
                shippingCity: shippingCity,
                shippingState: shippingState,
                shippingStateCode: shippingStateCode,
                shippingPinCode: shippingPinCode,
                gstRegistered: gstRegistered,
                gstin: gstin,
                pan: pan,
                notes: notes,
                isActive: isActive,
                createdAt: createdAt,
                updatedAt: updatedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String partyName,
                required String normalizedName,
                Value<String?> contactPersonName = const Value.absent(),
                Value<String?> normalizedContactName = const Value.absent(),
                Value<String?> mobileNumber = const Value.absent(),
                Value<String?> alternateMobileNumber = const Value.absent(),
                Value<String?> email = const Value.absent(),
                Value<String?> billingAddressLine1 = const Value.absent(),
                Value<String?> billingAddressLine2 = const Value.absent(),
                Value<String?> billingCity = const Value.absent(),
                Value<String?> billingState = const Value.absent(),
                Value<String?> billingStateCode = const Value.absent(),
                Value<String?> billingPinCode = const Value.absent(),
                Value<bool> shippingSameAsBilling = const Value.absent(),
                Value<String?> shippingAddressLine1 = const Value.absent(),
                Value<String?> shippingAddressLine2 = const Value.absent(),
                Value<String?> shippingCity = const Value.absent(),
                Value<String?> shippingState = const Value.absent(),
                Value<String?> shippingStateCode = const Value.absent(),
                Value<String?> shippingPinCode = const Value.absent(),
                Value<bool> gstRegistered = const Value.absent(),
                Value<String?> gstin = const Value.absent(),
                Value<String?> pan = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<bool> isActive = const Value.absent(),
                required DateTime createdAt,
                required DateTime updatedAt,
              }) => PartiesCompanion.insert(
                id: id,
                partyName: partyName,
                normalizedName: normalizedName,
                contactPersonName: contactPersonName,
                normalizedContactName: normalizedContactName,
                mobileNumber: mobileNumber,
                alternateMobileNumber: alternateMobileNumber,
                email: email,
                billingAddressLine1: billingAddressLine1,
                billingAddressLine2: billingAddressLine2,
                billingCity: billingCity,
                billingState: billingState,
                billingStateCode: billingStateCode,
                billingPinCode: billingPinCode,
                shippingSameAsBilling: shippingSameAsBilling,
                shippingAddressLine1: shippingAddressLine1,
                shippingAddressLine2: shippingAddressLine2,
                shippingCity: shippingCity,
                shippingState: shippingState,
                shippingStateCode: shippingStateCode,
                shippingPinCode: shippingPinCode,
                gstRegistered: gstRegistered,
                gstin: gstin,
                pan: pan,
                notes: notes,
                isActive: isActive,
                createdAt: createdAt,
                updatedAt: updatedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$PartiesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({challansRefs = false, billsRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (challansRefs) db.challans,
                if (billsRefs) db.bills,
              ],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (challansRefs)
                    await $_getPrefetchedData<
                      PartyRow,
                      $PartiesTable,
                      ChallanRow
                    >(
                      currentTable: table,
                      referencedTable: $$PartiesTableReferences
                          ._challansRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$PartiesTableReferences(db, table, p0).challansRefs,
                      referencedItemsForCurrentItem: (item, referencedItems) =>
                          referencedItems.where((e) => e.partyId == item.id),
                      typedResults: items,
                    ),
                  if (billsRefs)
                    await $_getPrefetchedData<PartyRow, $PartiesTable, BillRow>(
                      currentTable: table,
                      referencedTable: $$PartiesTableReferences._billsRefsTable(
                        db,
                      ),
                      managerFromTypedResult: (p0) =>
                          $$PartiesTableReferences(db, table, p0).billsRefs,
                      referencedItemsForCurrentItem: (item, referencedItems) =>
                          referencedItems.where((e) => e.partyId == item.id),
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$PartiesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PartiesTable,
      PartyRow,
      $$PartiesTableFilterComposer,
      $$PartiesTableOrderingComposer,
      $$PartiesTableAnnotationComposer,
      $$PartiesTableCreateCompanionBuilder,
      $$PartiesTableUpdateCompanionBuilder,
      (PartyRow, $$PartiesTableReferences),
      PartyRow,
      PrefetchHooks Function({bool challansRefs, bool billsRefs})
    >;
typedef $$BrokersTableCreateCompanionBuilder =
    BrokersCompanion Function({
      Value<int> id,
      required String brokerName,
      required String normalizedName,
      Value<String?> contactPersonName,
      Value<String?> normalizedContactName,
      Value<String?> mobileNumber,
      Value<String?> alternateMobileNumber,
      Value<String?> email,
      Value<String?> addressLine1,
      Value<String?> addressLine2,
      Value<String?> city,
      Value<String?> state,
      Value<String?> pinCode,
      Value<String?> notes,
      Value<bool> isActive,
      required DateTime createdAt,
      required DateTime updatedAt,
    });
typedef $$BrokersTableUpdateCompanionBuilder =
    BrokersCompanion Function({
      Value<int> id,
      Value<String> brokerName,
      Value<String> normalizedName,
      Value<String?> contactPersonName,
      Value<String?> normalizedContactName,
      Value<String?> mobileNumber,
      Value<String?> alternateMobileNumber,
      Value<String?> email,
      Value<String?> addressLine1,
      Value<String?> addressLine2,
      Value<String?> city,
      Value<String?> state,
      Value<String?> pinCode,
      Value<String?> notes,
      Value<bool> isActive,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
    });

final class $$BrokersTableReferences
    extends BaseReferences<_$AppDatabase, $BrokersTable, BrokerRow> {
  $$BrokersTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$ChallansTable, List<ChallanRow>>
  _challansRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.challans,
    aliasName: 'brokers__id__challans__broker_id',
  );

  $$ChallansTableProcessedTableManager get challansRefs {
    final manager = $$ChallansTableTableManager(
      $_db,
      $_db.challans,
    ).filter((f) => f.brokerId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_challansRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$BillsTable, List<BillRow>> _billsRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.bills,
    aliasName: 'brokers__id__bills__broker_id',
  );

  $$BillsTableProcessedTableManager get billsRefs {
    final manager = $$BillsTableTableManager(
      $_db,
      $_db.bills,
    ).filter((f) => f.brokerId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_billsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$BrokersTableFilterComposer
    extends Composer<_$AppDatabase, $BrokersTable> {
  $$BrokersTableFilterComposer({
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

  ColumnFilters<String> get brokerName => $composableBuilder(
    column: $table.brokerName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get normalizedName => $composableBuilder(
    column: $table.normalizedName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get contactPersonName => $composableBuilder(
    column: $table.contactPersonName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get normalizedContactName => $composableBuilder(
    column: $table.normalizedContactName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get mobileNumber => $composableBuilder(
    column: $table.mobileNumber,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get alternateMobileNumber => $composableBuilder(
    column: $table.alternateMobileNumber,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get email => $composableBuilder(
    column: $table.email,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get addressLine1 => $composableBuilder(
    column: $table.addressLine1,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get addressLine2 => $composableBuilder(
    column: $table.addressLine2,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get city => $composableBuilder(
    column: $table.city,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get state => $composableBuilder(
    column: $table.state,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get pinCode => $composableBuilder(
    column: $table.pinCode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isActive => $composableBuilder(
    column: $table.isActive,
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

  Expression<bool> challansRefs(
    Expression<bool> Function($$ChallansTableFilterComposer f) f,
  ) {
    final $$ChallansTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.challans,
      getReferencedColumn: (t) => t.brokerId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ChallansTableFilterComposer(
            $db: $db,
            $table: $db.challans,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> billsRefs(
    Expression<bool> Function($$BillsTableFilterComposer f) f,
  ) {
    final $$BillsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.bills,
      getReferencedColumn: (t) => t.brokerId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BillsTableFilterComposer(
            $db: $db,
            $table: $db.bills,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$BrokersTableOrderingComposer
    extends Composer<_$AppDatabase, $BrokersTable> {
  $$BrokersTableOrderingComposer({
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

  ColumnOrderings<String> get brokerName => $composableBuilder(
    column: $table.brokerName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get normalizedName => $composableBuilder(
    column: $table.normalizedName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get contactPersonName => $composableBuilder(
    column: $table.contactPersonName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get normalizedContactName => $composableBuilder(
    column: $table.normalizedContactName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get mobileNumber => $composableBuilder(
    column: $table.mobileNumber,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get alternateMobileNumber => $composableBuilder(
    column: $table.alternateMobileNumber,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get email => $composableBuilder(
    column: $table.email,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get addressLine1 => $composableBuilder(
    column: $table.addressLine1,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get addressLine2 => $composableBuilder(
    column: $table.addressLine2,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get city => $composableBuilder(
    column: $table.city,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get state => $composableBuilder(
    column: $table.state,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get pinCode => $composableBuilder(
    column: $table.pinCode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isActive => $composableBuilder(
    column: $table.isActive,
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
}

class $$BrokersTableAnnotationComposer
    extends Composer<_$AppDatabase, $BrokersTable> {
  $$BrokersTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get brokerName => $composableBuilder(
    column: $table.brokerName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get normalizedName => $composableBuilder(
    column: $table.normalizedName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get contactPersonName => $composableBuilder(
    column: $table.contactPersonName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get normalizedContactName => $composableBuilder(
    column: $table.normalizedContactName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get mobileNumber => $composableBuilder(
    column: $table.mobileNumber,
    builder: (column) => column,
  );

  GeneratedColumn<String> get alternateMobileNumber => $composableBuilder(
    column: $table.alternateMobileNumber,
    builder: (column) => column,
  );

  GeneratedColumn<String> get email =>
      $composableBuilder(column: $table.email, builder: (column) => column);

  GeneratedColumn<String> get addressLine1 => $composableBuilder(
    column: $table.addressLine1,
    builder: (column) => column,
  );

  GeneratedColumn<String> get addressLine2 => $composableBuilder(
    column: $table.addressLine2,
    builder: (column) => column,
  );

  GeneratedColumn<String> get city =>
      $composableBuilder(column: $table.city, builder: (column) => column);

  GeneratedColumn<String> get state =>
      $composableBuilder(column: $table.state, builder: (column) => column);

  GeneratedColumn<String> get pinCode =>
      $composableBuilder(column: $table.pinCode, builder: (column) => column);

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumn<bool> get isActive =>
      $composableBuilder(column: $table.isActive, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  Expression<T> challansRefs<T extends Object>(
    Expression<T> Function($$ChallansTableAnnotationComposer a) f,
  ) {
    final $$ChallansTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.challans,
      getReferencedColumn: (t) => t.brokerId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ChallansTableAnnotationComposer(
            $db: $db,
            $table: $db.challans,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> billsRefs<T extends Object>(
    Expression<T> Function($$BillsTableAnnotationComposer a) f,
  ) {
    final $$BillsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.bills,
      getReferencedColumn: (t) => t.brokerId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BillsTableAnnotationComposer(
            $db: $db,
            $table: $db.bills,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$BrokersTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $BrokersTable,
          BrokerRow,
          $$BrokersTableFilterComposer,
          $$BrokersTableOrderingComposer,
          $$BrokersTableAnnotationComposer,
          $$BrokersTableCreateCompanionBuilder,
          $$BrokersTableUpdateCompanionBuilder,
          (BrokerRow, $$BrokersTableReferences),
          BrokerRow,
          PrefetchHooks Function({bool challansRefs, bool billsRefs})
        > {
  $$BrokersTableTableManager(_$AppDatabase db, $BrokersTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$BrokersTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$BrokersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$BrokersTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> brokerName = const Value.absent(),
                Value<String> normalizedName = const Value.absent(),
                Value<String?> contactPersonName = const Value.absent(),
                Value<String?> normalizedContactName = const Value.absent(),
                Value<String?> mobileNumber = const Value.absent(),
                Value<String?> alternateMobileNumber = const Value.absent(),
                Value<String?> email = const Value.absent(),
                Value<String?> addressLine1 = const Value.absent(),
                Value<String?> addressLine2 = const Value.absent(),
                Value<String?> city = const Value.absent(),
                Value<String?> state = const Value.absent(),
                Value<String?> pinCode = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<bool> isActive = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
              }) => BrokersCompanion(
                id: id,
                brokerName: brokerName,
                normalizedName: normalizedName,
                contactPersonName: contactPersonName,
                normalizedContactName: normalizedContactName,
                mobileNumber: mobileNumber,
                alternateMobileNumber: alternateMobileNumber,
                email: email,
                addressLine1: addressLine1,
                addressLine2: addressLine2,
                city: city,
                state: state,
                pinCode: pinCode,
                notes: notes,
                isActive: isActive,
                createdAt: createdAt,
                updatedAt: updatedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String brokerName,
                required String normalizedName,
                Value<String?> contactPersonName = const Value.absent(),
                Value<String?> normalizedContactName = const Value.absent(),
                Value<String?> mobileNumber = const Value.absent(),
                Value<String?> alternateMobileNumber = const Value.absent(),
                Value<String?> email = const Value.absent(),
                Value<String?> addressLine1 = const Value.absent(),
                Value<String?> addressLine2 = const Value.absent(),
                Value<String?> city = const Value.absent(),
                Value<String?> state = const Value.absent(),
                Value<String?> pinCode = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<bool> isActive = const Value.absent(),
                required DateTime createdAt,
                required DateTime updatedAt,
              }) => BrokersCompanion.insert(
                id: id,
                brokerName: brokerName,
                normalizedName: normalizedName,
                contactPersonName: contactPersonName,
                normalizedContactName: normalizedContactName,
                mobileNumber: mobileNumber,
                alternateMobileNumber: alternateMobileNumber,
                email: email,
                addressLine1: addressLine1,
                addressLine2: addressLine2,
                city: city,
                state: state,
                pinCode: pinCode,
                notes: notes,
                isActive: isActive,
                createdAt: createdAt,
                updatedAt: updatedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$BrokersTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({challansRefs = false, billsRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (challansRefs) db.challans,
                if (billsRefs) db.bills,
              ],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (challansRefs)
                    await $_getPrefetchedData<
                      BrokerRow,
                      $BrokersTable,
                      ChallanRow
                    >(
                      currentTable: table,
                      referencedTable: $$BrokersTableReferences
                          ._challansRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$BrokersTableReferences(db, table, p0).challansRefs,
                      referencedItemsForCurrentItem: (item, referencedItems) =>
                          referencedItems.where((e) => e.brokerId == item.id),
                      typedResults: items,
                    ),
                  if (billsRefs)
                    await $_getPrefetchedData<
                      BrokerRow,
                      $BrokersTable,
                      BillRow
                    >(
                      currentTable: table,
                      referencedTable: $$BrokersTableReferences._billsRefsTable(
                        db,
                      ),
                      managerFromTypedResult: (p0) =>
                          $$BrokersTableReferences(db, table, p0).billsRefs,
                      referencedItemsForCurrentItem: (item, referencedItems) =>
                          referencedItems.where((e) => e.brokerId == item.id),
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$BrokersTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $BrokersTable,
      BrokerRow,
      $$BrokersTableFilterComposer,
      $$BrokersTableOrderingComposer,
      $$BrokersTableAnnotationComposer,
      $$BrokersTableCreateCompanionBuilder,
      $$BrokersTableUpdateCompanionBuilder,
      (BrokerRow, $$BrokersTableReferences),
      BrokerRow,
      PrefetchHooks Function({bool challansRefs, bool billsRefs})
    >;
typedef $$QualitiesTableCreateCompanionBuilder =
    QualitiesCompanion Function({
      Value<int> id,
      required String qualityName,
      required String normalizedName,
      required String hsnSac,
      required String unit,
      required int gstRateBasisPoints,
      Value<bool> isActive,
      required DateTime createdAt,
      required DateTime updatedAt,
    });
typedef $$QualitiesTableUpdateCompanionBuilder =
    QualitiesCompanion Function({
      Value<int> id,
      Value<String> qualityName,
      Value<String> normalizedName,
      Value<String> hsnSac,
      Value<String> unit,
      Value<int> gstRateBasisPoints,
      Value<bool> isActive,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
    });

final class $$QualitiesTableReferences
    extends BaseReferences<_$AppDatabase, $QualitiesTable, QualityRow> {
  $$QualitiesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$ChallansTable, List<ChallanRow>>
  _challansRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.challans,
    aliasName: 'qualities__id__challans__quality_id',
  );

  $$ChallansTableProcessedTableManager get challansRefs {
    final manager = $$ChallansTableTableManager(
      $_db,
      $_db.challans,
    ).filter((f) => f.qualityId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_challansRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$BillsTable, List<BillRow>> _billsRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.bills,
    aliasName: 'qualities__id__bills__quality_id',
  );

  $$BillsTableProcessedTableManager get billsRefs {
    final manager = $$BillsTableTableManager(
      $_db,
      $_db.bills,
    ).filter((f) => f.qualityId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_billsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$QualitiesTableFilterComposer
    extends Composer<_$AppDatabase, $QualitiesTable> {
  $$QualitiesTableFilterComposer({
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

  ColumnFilters<String> get qualityName => $composableBuilder(
    column: $table.qualityName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get normalizedName => $composableBuilder(
    column: $table.normalizedName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get hsnSac => $composableBuilder(
    column: $table.hsnSac,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get unit => $composableBuilder(
    column: $table.unit,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get gstRateBasisPoints => $composableBuilder(
    column: $table.gstRateBasisPoints,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isActive => $composableBuilder(
    column: $table.isActive,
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

  Expression<bool> challansRefs(
    Expression<bool> Function($$ChallansTableFilterComposer f) f,
  ) {
    final $$ChallansTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.challans,
      getReferencedColumn: (t) => t.qualityId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ChallansTableFilterComposer(
            $db: $db,
            $table: $db.challans,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> billsRefs(
    Expression<bool> Function($$BillsTableFilterComposer f) f,
  ) {
    final $$BillsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.bills,
      getReferencedColumn: (t) => t.qualityId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BillsTableFilterComposer(
            $db: $db,
            $table: $db.bills,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$QualitiesTableOrderingComposer
    extends Composer<_$AppDatabase, $QualitiesTable> {
  $$QualitiesTableOrderingComposer({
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

  ColumnOrderings<String> get qualityName => $composableBuilder(
    column: $table.qualityName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get normalizedName => $composableBuilder(
    column: $table.normalizedName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get hsnSac => $composableBuilder(
    column: $table.hsnSac,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get unit => $composableBuilder(
    column: $table.unit,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get gstRateBasisPoints => $composableBuilder(
    column: $table.gstRateBasisPoints,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isActive => $composableBuilder(
    column: $table.isActive,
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
}

class $$QualitiesTableAnnotationComposer
    extends Composer<_$AppDatabase, $QualitiesTable> {
  $$QualitiesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get qualityName => $composableBuilder(
    column: $table.qualityName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get normalizedName => $composableBuilder(
    column: $table.normalizedName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get hsnSac =>
      $composableBuilder(column: $table.hsnSac, builder: (column) => column);

  GeneratedColumn<String> get unit =>
      $composableBuilder(column: $table.unit, builder: (column) => column);

  GeneratedColumn<int> get gstRateBasisPoints => $composableBuilder(
    column: $table.gstRateBasisPoints,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isActive =>
      $composableBuilder(column: $table.isActive, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  Expression<T> challansRefs<T extends Object>(
    Expression<T> Function($$ChallansTableAnnotationComposer a) f,
  ) {
    final $$ChallansTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.challans,
      getReferencedColumn: (t) => t.qualityId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ChallansTableAnnotationComposer(
            $db: $db,
            $table: $db.challans,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> billsRefs<T extends Object>(
    Expression<T> Function($$BillsTableAnnotationComposer a) f,
  ) {
    final $$BillsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.bills,
      getReferencedColumn: (t) => t.qualityId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BillsTableAnnotationComposer(
            $db: $db,
            $table: $db.bills,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$QualitiesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $QualitiesTable,
          QualityRow,
          $$QualitiesTableFilterComposer,
          $$QualitiesTableOrderingComposer,
          $$QualitiesTableAnnotationComposer,
          $$QualitiesTableCreateCompanionBuilder,
          $$QualitiesTableUpdateCompanionBuilder,
          (QualityRow, $$QualitiesTableReferences),
          QualityRow,
          PrefetchHooks Function({bool challansRefs, bool billsRefs})
        > {
  $$QualitiesTableTableManager(_$AppDatabase db, $QualitiesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$QualitiesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$QualitiesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$QualitiesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> qualityName = const Value.absent(),
                Value<String> normalizedName = const Value.absent(),
                Value<String> hsnSac = const Value.absent(),
                Value<String> unit = const Value.absent(),
                Value<int> gstRateBasisPoints = const Value.absent(),
                Value<bool> isActive = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
              }) => QualitiesCompanion(
                id: id,
                qualityName: qualityName,
                normalizedName: normalizedName,
                hsnSac: hsnSac,
                unit: unit,
                gstRateBasisPoints: gstRateBasisPoints,
                isActive: isActive,
                createdAt: createdAt,
                updatedAt: updatedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String qualityName,
                required String normalizedName,
                required String hsnSac,
                required String unit,
                required int gstRateBasisPoints,
                Value<bool> isActive = const Value.absent(),
                required DateTime createdAt,
                required DateTime updatedAt,
              }) => QualitiesCompanion.insert(
                id: id,
                qualityName: qualityName,
                normalizedName: normalizedName,
                hsnSac: hsnSac,
                unit: unit,
                gstRateBasisPoints: gstRateBasisPoints,
                isActive: isActive,
                createdAt: createdAt,
                updatedAt: updatedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$QualitiesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({challansRefs = false, billsRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (challansRefs) db.challans,
                if (billsRefs) db.bills,
              ],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (challansRefs)
                    await $_getPrefetchedData<
                      QualityRow,
                      $QualitiesTable,
                      ChallanRow
                    >(
                      currentTable: table,
                      referencedTable: $$QualitiesTableReferences
                          ._challansRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$QualitiesTableReferences(
                            db,
                            table,
                            p0,
                          ).challansRefs,
                      referencedItemsForCurrentItem: (item, referencedItems) =>
                          referencedItems.where((e) => e.qualityId == item.id),
                      typedResults: items,
                    ),
                  if (billsRefs)
                    await $_getPrefetchedData<
                      QualityRow,
                      $QualitiesTable,
                      BillRow
                    >(
                      currentTable: table,
                      referencedTable: $$QualitiesTableReferences
                          ._billsRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$QualitiesTableReferences(db, table, p0).billsRefs,
                      referencedItemsForCurrentItem: (item, referencedItems) =>
                          referencedItems.where((e) => e.qualityId == item.id),
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$QualitiesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $QualitiesTable,
      QualityRow,
      $$QualitiesTableFilterComposer,
      $$QualitiesTableOrderingComposer,
      $$QualitiesTableAnnotationComposer,
      $$QualitiesTableCreateCompanionBuilder,
      $$QualitiesTableUpdateCompanionBuilder,
      (QualityRow, $$QualitiesTableReferences),
      QualityRow,
      PrefetchHooks Function({bool challansRefs, bool billsRefs})
    >;
typedef $$FinancialYearDocumentSequencesTableCreateCompanionBuilder =
    FinancialYearDocumentSequencesCompanion Function({
      required String financialYear,
      Value<int> nextNumber,
      required DateTime updatedAt,
      Value<int> rowid,
    });
typedef $$FinancialYearDocumentSequencesTableUpdateCompanionBuilder =
    FinancialYearDocumentSequencesCompanion Function({
      Value<String> financialYear,
      Value<int> nextNumber,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });

class $$FinancialYearDocumentSequencesTableFilterComposer
    extends Composer<_$AppDatabase, $FinancialYearDocumentSequencesTable> {
  $$FinancialYearDocumentSequencesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get financialYear => $composableBuilder(
    column: $table.financialYear,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get nextNumber => $composableBuilder(
    column: $table.nextNumber,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$FinancialYearDocumentSequencesTableOrderingComposer
    extends Composer<_$AppDatabase, $FinancialYearDocumentSequencesTable> {
  $$FinancialYearDocumentSequencesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get financialYear => $composableBuilder(
    column: $table.financialYear,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get nextNumber => $composableBuilder(
    column: $table.nextNumber,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$FinancialYearDocumentSequencesTableAnnotationComposer
    extends Composer<_$AppDatabase, $FinancialYearDocumentSequencesTable> {
  $$FinancialYearDocumentSequencesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get financialYear => $composableBuilder(
    column: $table.financialYear,
    builder: (column) => column,
  );

  GeneratedColumn<int> get nextNumber => $composableBuilder(
    column: $table.nextNumber,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$FinancialYearDocumentSequencesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $FinancialYearDocumentSequencesTable,
          FinancialYearDocumentSequence,
          $$FinancialYearDocumentSequencesTableFilterComposer,
          $$FinancialYearDocumentSequencesTableOrderingComposer,
          $$FinancialYearDocumentSequencesTableAnnotationComposer,
          $$FinancialYearDocumentSequencesTableCreateCompanionBuilder,
          $$FinancialYearDocumentSequencesTableUpdateCompanionBuilder,
          (
            FinancialYearDocumentSequence,
            BaseReferences<
              _$AppDatabase,
              $FinancialYearDocumentSequencesTable,
              FinancialYearDocumentSequence
            >,
          ),
          FinancialYearDocumentSequence,
          PrefetchHooks Function()
        > {
  $$FinancialYearDocumentSequencesTableTableManager(
    _$AppDatabase db,
    $FinancialYearDocumentSequencesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$FinancialYearDocumentSequencesTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer: () =>
              $$FinancialYearDocumentSequencesTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$FinancialYearDocumentSequencesTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> financialYear = const Value.absent(),
                Value<int> nextNumber = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => FinancialYearDocumentSequencesCompanion(
                financialYear: financialYear,
                nextNumber: nextNumber,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String financialYear,
                Value<int> nextNumber = const Value.absent(),
                required DateTime updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => FinancialYearDocumentSequencesCompanion.insert(
                financialYear: financialYear,
                nextNumber: nextNumber,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$FinancialYearDocumentSequencesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $FinancialYearDocumentSequencesTable,
      FinancialYearDocumentSequence,
      $$FinancialYearDocumentSequencesTableFilterComposer,
      $$FinancialYearDocumentSequencesTableOrderingComposer,
      $$FinancialYearDocumentSequencesTableAnnotationComposer,
      $$FinancialYearDocumentSequencesTableCreateCompanionBuilder,
      $$FinancialYearDocumentSequencesTableUpdateCompanionBuilder,
      (
        FinancialYearDocumentSequence,
        BaseReferences<
          _$AppDatabase,
          $FinancialYearDocumentSequencesTable,
          FinancialYearDocumentSequence
        >,
      ),
      FinancialYearDocumentSequence,
      PrefetchHooks Function()
    >;
typedef $$ChallansTableCreateCompanionBuilder =
    ChallansCompanion Function({
      Value<int> id,
      required String clientSaveToken,
      required String financialYear,
      required int documentNumber,
      required DateTime challanDate,
      required String status,
      Value<int> currentRevision,
      required int companyProfileVersionId,
      required String companySnapshotJson,
      Value<int?> partyId,
      required String normalizedPartyName,
      required String partySnapshotJson,
      Value<int?> brokerId,
      Value<String?> brokerNameSnapshot,
      Value<int?> qualityId,
      required String qualitySnapshotJson,
      Value<String> declaration,
      Value<String?> remarks,
      required int totalTaka,
      required int totalMetresHundredths,
      Value<String?> cancellationReason,
      required DateTime createdAt,
      required DateTime updatedAt,
    });
typedef $$ChallansTableUpdateCompanionBuilder =
    ChallansCompanion Function({
      Value<int> id,
      Value<String> clientSaveToken,
      Value<String> financialYear,
      Value<int> documentNumber,
      Value<DateTime> challanDate,
      Value<String> status,
      Value<int> currentRevision,
      Value<int> companyProfileVersionId,
      Value<String> companySnapshotJson,
      Value<int?> partyId,
      Value<String> normalizedPartyName,
      Value<String> partySnapshotJson,
      Value<int?> brokerId,
      Value<String?> brokerNameSnapshot,
      Value<int?> qualityId,
      Value<String> qualitySnapshotJson,
      Value<String> declaration,
      Value<String?> remarks,
      Value<int> totalTaka,
      Value<int> totalMetresHundredths,
      Value<String?> cancellationReason,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
    });

final class $$ChallansTableReferences
    extends BaseReferences<_$AppDatabase, $ChallansTable, ChallanRow> {
  $$ChallansTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $PartiesTable _partyIdTable(_$AppDatabase db) =>
      db.parties.createAlias('challans__party_id__parties__id');

  $$PartiesTableProcessedTableManager? get partyId {
    final $_column = $_itemColumn<int>('party_id');
    if ($_column == null) return null;
    final manager = $$PartiesTableTableManager(
      $_db,
      $_db.parties,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_partyIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $BrokersTable _brokerIdTable(_$AppDatabase db) =>
      db.brokers.createAlias('challans__broker_id__brokers__id');

  $$BrokersTableProcessedTableManager? get brokerId {
    final $_column = $_itemColumn<int>('broker_id');
    if ($_column == null) return null;
    final manager = $$BrokersTableTableManager(
      $_db,
      $_db.brokers,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_brokerIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $QualitiesTable _qualityIdTable(_$AppDatabase db) =>
      db.qualities.createAlias('challans__quality_id__qualities__id');

  $$QualitiesTableProcessedTableManager? get qualityId {
    final $_column = $_itemColumn<int>('quality_id');
    if ($_column == null) return null;
    final manager = $$QualitiesTableTableManager(
      $_db,
      $_db.qualities,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_qualityIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$ChallanTakaLinesTable, List<ChallanTakaLineRow>>
  _challanTakaLinesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.challanTakaLines,
    aliasName: 'challans__id__challan_taka_lines__challan_id',
  );

  $$ChallanTakaLinesTableProcessedTableManager get challanTakaLinesRefs {
    final manager = $$ChallanTakaLinesTableTableManager(
      $_db,
      $_db.challanTakaLines,
    ).filter((f) => f.challanId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _challanTakaLinesRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$ChallanRevisionsTable, List<ChallanRevisionRow>>
  _challanRevisionsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.challanRevisions,
    aliasName: 'challans__id__challan_revisions__challan_id',
  );

  $$ChallanRevisionsTableProcessedTableManager get challanRevisionsRefs {
    final manager = $$ChallanRevisionsTableTableManager(
      $_db,
      $_db.challanRevisions,
    ).filter((f) => f.challanId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _challanRevisionsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<
    $GeneratedDocumentsTable,
    List<GeneratedDocumentRow>
  >
  _generatedDocumentsRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.generatedDocuments,
        aliasName: 'challans__id__generated_documents__challan_id',
      );

  $$GeneratedDocumentsTableProcessedTableManager get generatedDocumentsRefs {
    final manager = $$GeneratedDocumentsTableTableManager(
      $_db,
      $_db.generatedDocuments,
    ).filter((f) => f.challanId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _generatedDocumentsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$BillsTable, List<BillRow>> _billsRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.bills,
    aliasName: 'challans__id__bills__challan_id',
  );

  $$BillsTableProcessedTableManager get billsRefs {
    final manager = $$BillsTableTableManager(
      $_db,
      $_db.bills,
    ).filter((f) => f.challanId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_billsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$ChallansTableFilterComposer
    extends Composer<_$AppDatabase, $ChallansTable> {
  $$ChallansTableFilterComposer({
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

  ColumnFilters<String> get clientSaveToken => $composableBuilder(
    column: $table.clientSaveToken,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get financialYear => $composableBuilder(
    column: $table.financialYear,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get documentNumber => $composableBuilder(
    column: $table.documentNumber,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get challanDate => $composableBuilder(
    column: $table.challanDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get currentRevision => $composableBuilder(
    column: $table.currentRevision,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get companyProfileVersionId => $composableBuilder(
    column: $table.companyProfileVersionId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get companySnapshotJson => $composableBuilder(
    column: $table.companySnapshotJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get normalizedPartyName => $composableBuilder(
    column: $table.normalizedPartyName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get partySnapshotJson => $composableBuilder(
    column: $table.partySnapshotJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get brokerNameSnapshot => $composableBuilder(
    column: $table.brokerNameSnapshot,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get qualitySnapshotJson => $composableBuilder(
    column: $table.qualitySnapshotJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get declaration => $composableBuilder(
    column: $table.declaration,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get remarks => $composableBuilder(
    column: $table.remarks,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get totalTaka => $composableBuilder(
    column: $table.totalTaka,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get totalMetresHundredths => $composableBuilder(
    column: $table.totalMetresHundredths,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get cancellationReason => $composableBuilder(
    column: $table.cancellationReason,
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

  $$PartiesTableFilterComposer get partyId {
    final $$PartiesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.partyId,
      referencedTable: $db.parties,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PartiesTableFilterComposer(
            $db: $db,
            $table: $db.parties,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$BrokersTableFilterComposer get brokerId {
    final $$BrokersTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.brokerId,
      referencedTable: $db.brokers,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BrokersTableFilterComposer(
            $db: $db,
            $table: $db.brokers,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$QualitiesTableFilterComposer get qualityId {
    final $$QualitiesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.qualityId,
      referencedTable: $db.qualities,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$QualitiesTableFilterComposer(
            $db: $db,
            $table: $db.qualities,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> challanTakaLinesRefs(
    Expression<bool> Function($$ChallanTakaLinesTableFilterComposer f) f,
  ) {
    final $$ChallanTakaLinesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.challanTakaLines,
      getReferencedColumn: (t) => t.challanId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ChallanTakaLinesTableFilterComposer(
            $db: $db,
            $table: $db.challanTakaLines,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> challanRevisionsRefs(
    Expression<bool> Function($$ChallanRevisionsTableFilterComposer f) f,
  ) {
    final $$ChallanRevisionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.challanRevisions,
      getReferencedColumn: (t) => t.challanId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ChallanRevisionsTableFilterComposer(
            $db: $db,
            $table: $db.challanRevisions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> generatedDocumentsRefs(
    Expression<bool> Function($$GeneratedDocumentsTableFilterComposer f) f,
  ) {
    final $$GeneratedDocumentsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.generatedDocuments,
      getReferencedColumn: (t) => t.challanId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$GeneratedDocumentsTableFilterComposer(
            $db: $db,
            $table: $db.generatedDocuments,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> billsRefs(
    Expression<bool> Function($$BillsTableFilterComposer f) f,
  ) {
    final $$BillsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.bills,
      getReferencedColumn: (t) => t.challanId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BillsTableFilterComposer(
            $db: $db,
            $table: $db.bills,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ChallansTableOrderingComposer
    extends Composer<_$AppDatabase, $ChallansTable> {
  $$ChallansTableOrderingComposer({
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

  ColumnOrderings<String> get clientSaveToken => $composableBuilder(
    column: $table.clientSaveToken,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get financialYear => $composableBuilder(
    column: $table.financialYear,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get documentNumber => $composableBuilder(
    column: $table.documentNumber,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get challanDate => $composableBuilder(
    column: $table.challanDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get currentRevision => $composableBuilder(
    column: $table.currentRevision,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get companyProfileVersionId => $composableBuilder(
    column: $table.companyProfileVersionId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get companySnapshotJson => $composableBuilder(
    column: $table.companySnapshotJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get normalizedPartyName => $composableBuilder(
    column: $table.normalizedPartyName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get partySnapshotJson => $composableBuilder(
    column: $table.partySnapshotJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get brokerNameSnapshot => $composableBuilder(
    column: $table.brokerNameSnapshot,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get qualitySnapshotJson => $composableBuilder(
    column: $table.qualitySnapshotJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get declaration => $composableBuilder(
    column: $table.declaration,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get remarks => $composableBuilder(
    column: $table.remarks,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get totalTaka => $composableBuilder(
    column: $table.totalTaka,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get totalMetresHundredths => $composableBuilder(
    column: $table.totalMetresHundredths,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get cancellationReason => $composableBuilder(
    column: $table.cancellationReason,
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

  $$PartiesTableOrderingComposer get partyId {
    final $$PartiesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.partyId,
      referencedTable: $db.parties,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PartiesTableOrderingComposer(
            $db: $db,
            $table: $db.parties,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$BrokersTableOrderingComposer get brokerId {
    final $$BrokersTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.brokerId,
      referencedTable: $db.brokers,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BrokersTableOrderingComposer(
            $db: $db,
            $table: $db.brokers,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$QualitiesTableOrderingComposer get qualityId {
    final $$QualitiesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.qualityId,
      referencedTable: $db.qualities,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$QualitiesTableOrderingComposer(
            $db: $db,
            $table: $db.qualities,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ChallansTableAnnotationComposer
    extends Composer<_$AppDatabase, $ChallansTable> {
  $$ChallansTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get clientSaveToken => $composableBuilder(
    column: $table.clientSaveToken,
    builder: (column) => column,
  );

  GeneratedColumn<String> get financialYear => $composableBuilder(
    column: $table.financialYear,
    builder: (column) => column,
  );

  GeneratedColumn<int> get documentNumber => $composableBuilder(
    column: $table.documentNumber,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get challanDate => $composableBuilder(
    column: $table.challanDate,
    builder: (column) => column,
  );

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<int> get currentRevision => $composableBuilder(
    column: $table.currentRevision,
    builder: (column) => column,
  );

  GeneratedColumn<int> get companyProfileVersionId => $composableBuilder(
    column: $table.companyProfileVersionId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get companySnapshotJson => $composableBuilder(
    column: $table.companySnapshotJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get normalizedPartyName => $composableBuilder(
    column: $table.normalizedPartyName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get partySnapshotJson => $composableBuilder(
    column: $table.partySnapshotJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get brokerNameSnapshot => $composableBuilder(
    column: $table.brokerNameSnapshot,
    builder: (column) => column,
  );

  GeneratedColumn<String> get qualitySnapshotJson => $composableBuilder(
    column: $table.qualitySnapshotJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get declaration => $composableBuilder(
    column: $table.declaration,
    builder: (column) => column,
  );

  GeneratedColumn<String> get remarks =>
      $composableBuilder(column: $table.remarks, builder: (column) => column);

  GeneratedColumn<int> get totalTaka =>
      $composableBuilder(column: $table.totalTaka, builder: (column) => column);

  GeneratedColumn<int> get totalMetresHundredths => $composableBuilder(
    column: $table.totalMetresHundredths,
    builder: (column) => column,
  );

  GeneratedColumn<String> get cancellationReason => $composableBuilder(
    column: $table.cancellationReason,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  $$PartiesTableAnnotationComposer get partyId {
    final $$PartiesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.partyId,
      referencedTable: $db.parties,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PartiesTableAnnotationComposer(
            $db: $db,
            $table: $db.parties,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$BrokersTableAnnotationComposer get brokerId {
    final $$BrokersTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.brokerId,
      referencedTable: $db.brokers,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BrokersTableAnnotationComposer(
            $db: $db,
            $table: $db.brokers,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$QualitiesTableAnnotationComposer get qualityId {
    final $$QualitiesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.qualityId,
      referencedTable: $db.qualities,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$QualitiesTableAnnotationComposer(
            $db: $db,
            $table: $db.qualities,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> challanTakaLinesRefs<T extends Object>(
    Expression<T> Function($$ChallanTakaLinesTableAnnotationComposer a) f,
  ) {
    final $$ChallanTakaLinesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.challanTakaLines,
      getReferencedColumn: (t) => t.challanId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ChallanTakaLinesTableAnnotationComposer(
            $db: $db,
            $table: $db.challanTakaLines,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> challanRevisionsRefs<T extends Object>(
    Expression<T> Function($$ChallanRevisionsTableAnnotationComposer a) f,
  ) {
    final $$ChallanRevisionsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.challanRevisions,
      getReferencedColumn: (t) => t.challanId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ChallanRevisionsTableAnnotationComposer(
            $db: $db,
            $table: $db.challanRevisions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> generatedDocumentsRefs<T extends Object>(
    Expression<T> Function($$GeneratedDocumentsTableAnnotationComposer a) f,
  ) {
    final $$GeneratedDocumentsTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.generatedDocuments,
          getReferencedColumn: (t) => t.challanId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$GeneratedDocumentsTableAnnotationComposer(
                $db: $db,
                $table: $db.generatedDocuments,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<T> billsRefs<T extends Object>(
    Expression<T> Function($$BillsTableAnnotationComposer a) f,
  ) {
    final $$BillsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.bills,
      getReferencedColumn: (t) => t.challanId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BillsTableAnnotationComposer(
            $db: $db,
            $table: $db.bills,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ChallansTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ChallansTable,
          ChallanRow,
          $$ChallansTableFilterComposer,
          $$ChallansTableOrderingComposer,
          $$ChallansTableAnnotationComposer,
          $$ChallansTableCreateCompanionBuilder,
          $$ChallansTableUpdateCompanionBuilder,
          (ChallanRow, $$ChallansTableReferences),
          ChallanRow,
          PrefetchHooks Function({
            bool partyId,
            bool brokerId,
            bool qualityId,
            bool challanTakaLinesRefs,
            bool challanRevisionsRefs,
            bool generatedDocumentsRefs,
            bool billsRefs,
          })
        > {
  $$ChallansTableTableManager(_$AppDatabase db, $ChallansTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ChallansTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ChallansTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ChallansTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> clientSaveToken = const Value.absent(),
                Value<String> financialYear = const Value.absent(),
                Value<int> documentNumber = const Value.absent(),
                Value<DateTime> challanDate = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<int> currentRevision = const Value.absent(),
                Value<int> companyProfileVersionId = const Value.absent(),
                Value<String> companySnapshotJson = const Value.absent(),
                Value<int?> partyId = const Value.absent(),
                Value<String> normalizedPartyName = const Value.absent(),
                Value<String> partySnapshotJson = const Value.absent(),
                Value<int?> brokerId = const Value.absent(),
                Value<String?> brokerNameSnapshot = const Value.absent(),
                Value<int?> qualityId = const Value.absent(),
                Value<String> qualitySnapshotJson = const Value.absent(),
                Value<String> declaration = const Value.absent(),
                Value<String?> remarks = const Value.absent(),
                Value<int> totalTaka = const Value.absent(),
                Value<int> totalMetresHundredths = const Value.absent(),
                Value<String?> cancellationReason = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
              }) => ChallansCompanion(
                id: id,
                clientSaveToken: clientSaveToken,
                financialYear: financialYear,
                documentNumber: documentNumber,
                challanDate: challanDate,
                status: status,
                currentRevision: currentRevision,
                companyProfileVersionId: companyProfileVersionId,
                companySnapshotJson: companySnapshotJson,
                partyId: partyId,
                normalizedPartyName: normalizedPartyName,
                partySnapshotJson: partySnapshotJson,
                brokerId: brokerId,
                brokerNameSnapshot: brokerNameSnapshot,
                qualityId: qualityId,
                qualitySnapshotJson: qualitySnapshotJson,
                declaration: declaration,
                remarks: remarks,
                totalTaka: totalTaka,
                totalMetresHundredths: totalMetresHundredths,
                cancellationReason: cancellationReason,
                createdAt: createdAt,
                updatedAt: updatedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String clientSaveToken,
                required String financialYear,
                required int documentNumber,
                required DateTime challanDate,
                required String status,
                Value<int> currentRevision = const Value.absent(),
                required int companyProfileVersionId,
                required String companySnapshotJson,
                Value<int?> partyId = const Value.absent(),
                required String normalizedPartyName,
                required String partySnapshotJson,
                Value<int?> brokerId = const Value.absent(),
                Value<String?> brokerNameSnapshot = const Value.absent(),
                Value<int?> qualityId = const Value.absent(),
                required String qualitySnapshotJson,
                Value<String> declaration = const Value.absent(),
                Value<String?> remarks = const Value.absent(),
                required int totalTaka,
                required int totalMetresHundredths,
                Value<String?> cancellationReason = const Value.absent(),
                required DateTime createdAt,
                required DateTime updatedAt,
              }) => ChallansCompanion.insert(
                id: id,
                clientSaveToken: clientSaveToken,
                financialYear: financialYear,
                documentNumber: documentNumber,
                challanDate: challanDate,
                status: status,
                currentRevision: currentRevision,
                companyProfileVersionId: companyProfileVersionId,
                companySnapshotJson: companySnapshotJson,
                partyId: partyId,
                normalizedPartyName: normalizedPartyName,
                partySnapshotJson: partySnapshotJson,
                brokerId: brokerId,
                brokerNameSnapshot: brokerNameSnapshot,
                qualityId: qualityId,
                qualitySnapshotJson: qualitySnapshotJson,
                declaration: declaration,
                remarks: remarks,
                totalTaka: totalTaka,
                totalMetresHundredths: totalMetresHundredths,
                cancellationReason: cancellationReason,
                createdAt: createdAt,
                updatedAt: updatedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$ChallansTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                partyId = false,
                brokerId = false,
                qualityId = false,
                challanTakaLinesRefs = false,
                challanRevisionsRefs = false,
                generatedDocumentsRefs = false,
                billsRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (challanTakaLinesRefs) db.challanTakaLines,
                    if (challanRevisionsRefs) db.challanRevisions,
                    if (generatedDocumentsRefs) db.generatedDocuments,
                    if (billsRefs) db.bills,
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
                        if (partyId) {
                          state =
                              state.withJoin(
                                    currentTable: table,
                                    currentColumn: table.partyId,
                                    referencedTable: $$ChallansTableReferences
                                        ._partyIdTable(db),
                                    referencedColumn: $$ChallansTableReferences
                                        ._partyIdTable(db)
                                        .id,
                                  )
                                  as T;
                        }
                        if (brokerId) {
                          state =
                              state.withJoin(
                                    currentTable: table,
                                    currentColumn: table.brokerId,
                                    referencedTable: $$ChallansTableReferences
                                        ._brokerIdTable(db),
                                    referencedColumn: $$ChallansTableReferences
                                        ._brokerIdTable(db)
                                        .id,
                                  )
                                  as T;
                        }
                        if (qualityId) {
                          state =
                              state.withJoin(
                                    currentTable: table,
                                    currentColumn: table.qualityId,
                                    referencedTable: $$ChallansTableReferences
                                        ._qualityIdTable(db),
                                    referencedColumn: $$ChallansTableReferences
                                        ._qualityIdTable(db)
                                        .id,
                                  )
                                  as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (challanTakaLinesRefs)
                        await $_getPrefetchedData<
                          ChallanRow,
                          $ChallansTable,
                          ChallanTakaLineRow
                        >(
                          currentTable: table,
                          referencedTable: $$ChallansTableReferences
                              ._challanTakaLinesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ChallansTableReferences(
                                db,
                                table,
                                p0,
                              ).challanTakaLinesRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.challanId == item.id,
                              ),
                          typedResults: items,
                        ),
                      if (challanRevisionsRefs)
                        await $_getPrefetchedData<
                          ChallanRow,
                          $ChallansTable,
                          ChallanRevisionRow
                        >(
                          currentTable: table,
                          referencedTable: $$ChallansTableReferences
                              ._challanRevisionsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ChallansTableReferences(
                                db,
                                table,
                                p0,
                              ).challanRevisionsRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.challanId == item.id,
                              ),
                          typedResults: items,
                        ),
                      if (generatedDocumentsRefs)
                        await $_getPrefetchedData<
                          ChallanRow,
                          $ChallansTable,
                          GeneratedDocumentRow
                        >(
                          currentTable: table,
                          referencedTable: $$ChallansTableReferences
                              ._generatedDocumentsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ChallansTableReferences(
                                db,
                                table,
                                p0,
                              ).generatedDocumentsRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.challanId == item.id,
                              ),
                          typedResults: items,
                        ),
                      if (billsRefs)
                        await $_getPrefetchedData<
                          ChallanRow,
                          $ChallansTable,
                          BillRow
                        >(
                          currentTable: table,
                          referencedTable: $$ChallansTableReferences
                              ._billsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ChallansTableReferences(
                                db,
                                table,
                                p0,
                              ).billsRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.challanId == item.id,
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

typedef $$ChallansTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ChallansTable,
      ChallanRow,
      $$ChallansTableFilterComposer,
      $$ChallansTableOrderingComposer,
      $$ChallansTableAnnotationComposer,
      $$ChallansTableCreateCompanionBuilder,
      $$ChallansTableUpdateCompanionBuilder,
      (ChallanRow, $$ChallansTableReferences),
      ChallanRow,
      PrefetchHooks Function({
        bool partyId,
        bool brokerId,
        bool qualityId,
        bool challanTakaLinesRefs,
        bool challanRevisionsRefs,
        bool generatedDocumentsRefs,
        bool billsRefs,
      })
    >;
typedef $$ChallanTakaLinesTableCreateCompanionBuilder =
    ChallanTakaLinesCompanion Function({
      Value<int> id,
      required int challanId,
      required int revisionNumber,
      required int serialNumber,
      required String takaNumber,
      required String normalizedTakaNumber,
      required int metresHundredths,
    });
typedef $$ChallanTakaLinesTableUpdateCompanionBuilder =
    ChallanTakaLinesCompanion Function({
      Value<int> id,
      Value<int> challanId,
      Value<int> revisionNumber,
      Value<int> serialNumber,
      Value<String> takaNumber,
      Value<String> normalizedTakaNumber,
      Value<int> metresHundredths,
    });

final class $$ChallanTakaLinesTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $ChallanTakaLinesTable,
          ChallanTakaLineRow
        > {
  $$ChallanTakaLinesTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $ChallansTable _challanIdTable(_$AppDatabase db) =>
      db.challans.createAlias('challan_taka_lines__challan_id__challans__id');

  $$ChallansTableProcessedTableManager get challanId {
    final $_column = $_itemColumn<int>('challan_id')!;

    final manager = $$ChallansTableTableManager(
      $_db,
      $_db.challans,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_challanIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$ChallanTakaLinesTableFilterComposer
    extends Composer<_$AppDatabase, $ChallanTakaLinesTable> {
  $$ChallanTakaLinesTableFilterComposer({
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

  ColumnFilters<int> get revisionNumber => $composableBuilder(
    column: $table.revisionNumber,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get serialNumber => $composableBuilder(
    column: $table.serialNumber,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get takaNumber => $composableBuilder(
    column: $table.takaNumber,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get normalizedTakaNumber => $composableBuilder(
    column: $table.normalizedTakaNumber,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get metresHundredths => $composableBuilder(
    column: $table.metresHundredths,
    builder: (column) => ColumnFilters(column),
  );

  $$ChallansTableFilterComposer get challanId {
    final $$ChallansTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.challanId,
      referencedTable: $db.challans,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ChallansTableFilterComposer(
            $db: $db,
            $table: $db.challans,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ChallanTakaLinesTableOrderingComposer
    extends Composer<_$AppDatabase, $ChallanTakaLinesTable> {
  $$ChallanTakaLinesTableOrderingComposer({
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

  ColumnOrderings<int> get revisionNumber => $composableBuilder(
    column: $table.revisionNumber,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get serialNumber => $composableBuilder(
    column: $table.serialNumber,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get takaNumber => $composableBuilder(
    column: $table.takaNumber,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get normalizedTakaNumber => $composableBuilder(
    column: $table.normalizedTakaNumber,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get metresHundredths => $composableBuilder(
    column: $table.metresHundredths,
    builder: (column) => ColumnOrderings(column),
  );

  $$ChallansTableOrderingComposer get challanId {
    final $$ChallansTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.challanId,
      referencedTable: $db.challans,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ChallansTableOrderingComposer(
            $db: $db,
            $table: $db.challans,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ChallanTakaLinesTableAnnotationComposer
    extends Composer<_$AppDatabase, $ChallanTakaLinesTable> {
  $$ChallanTakaLinesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get revisionNumber => $composableBuilder(
    column: $table.revisionNumber,
    builder: (column) => column,
  );

  GeneratedColumn<int> get serialNumber => $composableBuilder(
    column: $table.serialNumber,
    builder: (column) => column,
  );

  GeneratedColumn<String> get takaNumber => $composableBuilder(
    column: $table.takaNumber,
    builder: (column) => column,
  );

  GeneratedColumn<String> get normalizedTakaNumber => $composableBuilder(
    column: $table.normalizedTakaNumber,
    builder: (column) => column,
  );

  GeneratedColumn<int> get metresHundredths => $composableBuilder(
    column: $table.metresHundredths,
    builder: (column) => column,
  );

  $$ChallansTableAnnotationComposer get challanId {
    final $$ChallansTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.challanId,
      referencedTable: $db.challans,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ChallansTableAnnotationComposer(
            $db: $db,
            $table: $db.challans,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ChallanTakaLinesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ChallanTakaLinesTable,
          ChallanTakaLineRow,
          $$ChallanTakaLinesTableFilterComposer,
          $$ChallanTakaLinesTableOrderingComposer,
          $$ChallanTakaLinesTableAnnotationComposer,
          $$ChallanTakaLinesTableCreateCompanionBuilder,
          $$ChallanTakaLinesTableUpdateCompanionBuilder,
          (ChallanTakaLineRow, $$ChallanTakaLinesTableReferences),
          ChallanTakaLineRow,
          PrefetchHooks Function({bool challanId})
        > {
  $$ChallanTakaLinesTableTableManager(
    _$AppDatabase db,
    $ChallanTakaLinesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ChallanTakaLinesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ChallanTakaLinesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ChallanTakaLinesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> challanId = const Value.absent(),
                Value<int> revisionNumber = const Value.absent(),
                Value<int> serialNumber = const Value.absent(),
                Value<String> takaNumber = const Value.absent(),
                Value<String> normalizedTakaNumber = const Value.absent(),
                Value<int> metresHundredths = const Value.absent(),
              }) => ChallanTakaLinesCompanion(
                id: id,
                challanId: challanId,
                revisionNumber: revisionNumber,
                serialNumber: serialNumber,
                takaNumber: takaNumber,
                normalizedTakaNumber: normalizedTakaNumber,
                metresHundredths: metresHundredths,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int challanId,
                required int revisionNumber,
                required int serialNumber,
                required String takaNumber,
                required String normalizedTakaNumber,
                required int metresHundredths,
              }) => ChallanTakaLinesCompanion.insert(
                id: id,
                challanId: challanId,
                revisionNumber: revisionNumber,
                serialNumber: serialNumber,
                takaNumber: takaNumber,
                normalizedTakaNumber: normalizedTakaNumber,
                metresHundredths: metresHundredths,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$ChallanTakaLinesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({challanId = false}) {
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
                    if (challanId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.challanId,
                                referencedTable:
                                    $$ChallanTakaLinesTableReferences
                                        ._challanIdTable(db),
                                referencedColumn:
                                    $$ChallanTakaLinesTableReferences
                                        ._challanIdTable(db)
                                        .id,
                              )
                              as T;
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

typedef $$ChallanTakaLinesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ChallanTakaLinesTable,
      ChallanTakaLineRow,
      $$ChallanTakaLinesTableFilterComposer,
      $$ChallanTakaLinesTableOrderingComposer,
      $$ChallanTakaLinesTableAnnotationComposer,
      $$ChallanTakaLinesTableCreateCompanionBuilder,
      $$ChallanTakaLinesTableUpdateCompanionBuilder,
      (ChallanTakaLineRow, $$ChallanTakaLinesTableReferences),
      ChallanTakaLineRow,
      PrefetchHooks Function({bool challanId})
    >;
typedef $$ChallanRevisionsTableCreateCompanionBuilder =
    ChallanRevisionsCompanion Function({
      Value<int> id,
      required int challanId,
      required int revisionNumber,
      required String eventType,
      required String snapshotJson,
      required DateTime createdAt,
    });
typedef $$ChallanRevisionsTableUpdateCompanionBuilder =
    ChallanRevisionsCompanion Function({
      Value<int> id,
      Value<int> challanId,
      Value<int> revisionNumber,
      Value<String> eventType,
      Value<String> snapshotJson,
      Value<DateTime> createdAt,
    });

final class $$ChallanRevisionsTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $ChallanRevisionsTable,
          ChallanRevisionRow
        > {
  $$ChallanRevisionsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $ChallansTable _challanIdTable(_$AppDatabase db) =>
      db.challans.createAlias('challan_revisions__challan_id__challans__id');

  $$ChallansTableProcessedTableManager get challanId {
    final $_column = $_itemColumn<int>('challan_id')!;

    final manager = $$ChallansTableTableManager(
      $_db,
      $_db.challans,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_challanIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$ChallanRevisionsTableFilterComposer
    extends Composer<_$AppDatabase, $ChallanRevisionsTable> {
  $$ChallanRevisionsTableFilterComposer({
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

  ColumnFilters<int> get revisionNumber => $composableBuilder(
    column: $table.revisionNumber,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get eventType => $composableBuilder(
    column: $table.eventType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get snapshotJson => $composableBuilder(
    column: $table.snapshotJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  $$ChallansTableFilterComposer get challanId {
    final $$ChallansTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.challanId,
      referencedTable: $db.challans,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ChallansTableFilterComposer(
            $db: $db,
            $table: $db.challans,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ChallanRevisionsTableOrderingComposer
    extends Composer<_$AppDatabase, $ChallanRevisionsTable> {
  $$ChallanRevisionsTableOrderingComposer({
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

  ColumnOrderings<int> get revisionNumber => $composableBuilder(
    column: $table.revisionNumber,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get eventType => $composableBuilder(
    column: $table.eventType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get snapshotJson => $composableBuilder(
    column: $table.snapshotJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$ChallansTableOrderingComposer get challanId {
    final $$ChallansTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.challanId,
      referencedTable: $db.challans,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ChallansTableOrderingComposer(
            $db: $db,
            $table: $db.challans,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ChallanRevisionsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ChallanRevisionsTable> {
  $$ChallanRevisionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get revisionNumber => $composableBuilder(
    column: $table.revisionNumber,
    builder: (column) => column,
  );

  GeneratedColumn<String> get eventType =>
      $composableBuilder(column: $table.eventType, builder: (column) => column);

  GeneratedColumn<String> get snapshotJson => $composableBuilder(
    column: $table.snapshotJson,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  $$ChallansTableAnnotationComposer get challanId {
    final $$ChallansTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.challanId,
      referencedTable: $db.challans,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ChallansTableAnnotationComposer(
            $db: $db,
            $table: $db.challans,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ChallanRevisionsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ChallanRevisionsTable,
          ChallanRevisionRow,
          $$ChallanRevisionsTableFilterComposer,
          $$ChallanRevisionsTableOrderingComposer,
          $$ChallanRevisionsTableAnnotationComposer,
          $$ChallanRevisionsTableCreateCompanionBuilder,
          $$ChallanRevisionsTableUpdateCompanionBuilder,
          (ChallanRevisionRow, $$ChallanRevisionsTableReferences),
          ChallanRevisionRow,
          PrefetchHooks Function({bool challanId})
        > {
  $$ChallanRevisionsTableTableManager(
    _$AppDatabase db,
    $ChallanRevisionsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ChallanRevisionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ChallanRevisionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ChallanRevisionsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> challanId = const Value.absent(),
                Value<int> revisionNumber = const Value.absent(),
                Value<String> eventType = const Value.absent(),
                Value<String> snapshotJson = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => ChallanRevisionsCompanion(
                id: id,
                challanId: challanId,
                revisionNumber: revisionNumber,
                eventType: eventType,
                snapshotJson: snapshotJson,
                createdAt: createdAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int challanId,
                required int revisionNumber,
                required String eventType,
                required String snapshotJson,
                required DateTime createdAt,
              }) => ChallanRevisionsCompanion.insert(
                id: id,
                challanId: challanId,
                revisionNumber: revisionNumber,
                eventType: eventType,
                snapshotJson: snapshotJson,
                createdAt: createdAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$ChallanRevisionsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({challanId = false}) {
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
                    if (challanId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.challanId,
                                referencedTable:
                                    $$ChallanRevisionsTableReferences
                                        ._challanIdTable(db),
                                referencedColumn:
                                    $$ChallanRevisionsTableReferences
                                        ._challanIdTable(db)
                                        .id,
                              )
                              as T;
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

typedef $$ChallanRevisionsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ChallanRevisionsTable,
      ChallanRevisionRow,
      $$ChallanRevisionsTableFilterComposer,
      $$ChallanRevisionsTableOrderingComposer,
      $$ChallanRevisionsTableAnnotationComposer,
      $$ChallanRevisionsTableCreateCompanionBuilder,
      $$ChallanRevisionsTableUpdateCompanionBuilder,
      (ChallanRevisionRow, $$ChallanRevisionsTableReferences),
      ChallanRevisionRow,
      PrefetchHooks Function({bool challanId})
    >;
typedef $$GeneratedDocumentsTableCreateCompanionBuilder =
    GeneratedDocumentsCompanion Function({
      Value<int> id,
      required int challanId,
      required int revisionNumber,
      required String documentType,
      required String filePath,
      required String contentSha256,
      Value<bool> isCurrent,
      required DateTime createdAt,
    });
typedef $$GeneratedDocumentsTableUpdateCompanionBuilder =
    GeneratedDocumentsCompanion Function({
      Value<int> id,
      Value<int> challanId,
      Value<int> revisionNumber,
      Value<String> documentType,
      Value<String> filePath,
      Value<String> contentSha256,
      Value<bool> isCurrent,
      Value<DateTime> createdAt,
    });

final class $$GeneratedDocumentsTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $GeneratedDocumentsTable,
          GeneratedDocumentRow
        > {
  $$GeneratedDocumentsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $ChallansTable _challanIdTable(_$AppDatabase db) =>
      db.challans.createAlias('generated_documents__challan_id__challans__id');

  $$ChallansTableProcessedTableManager get challanId {
    final $_column = $_itemColumn<int>('challan_id')!;

    final manager = $$ChallansTableTableManager(
      $_db,
      $_db.challans,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_challanIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$GeneratedDocumentsTableFilterComposer
    extends Composer<_$AppDatabase, $GeneratedDocumentsTable> {
  $$GeneratedDocumentsTableFilterComposer({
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

  ColumnFilters<int> get revisionNumber => $composableBuilder(
    column: $table.revisionNumber,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get documentType => $composableBuilder(
    column: $table.documentType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get filePath => $composableBuilder(
    column: $table.filePath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get contentSha256 => $composableBuilder(
    column: $table.contentSha256,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isCurrent => $composableBuilder(
    column: $table.isCurrent,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  $$ChallansTableFilterComposer get challanId {
    final $$ChallansTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.challanId,
      referencedTable: $db.challans,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ChallansTableFilterComposer(
            $db: $db,
            $table: $db.challans,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$GeneratedDocumentsTableOrderingComposer
    extends Composer<_$AppDatabase, $GeneratedDocumentsTable> {
  $$GeneratedDocumentsTableOrderingComposer({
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

  ColumnOrderings<int> get revisionNumber => $composableBuilder(
    column: $table.revisionNumber,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get documentType => $composableBuilder(
    column: $table.documentType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get filePath => $composableBuilder(
    column: $table.filePath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get contentSha256 => $composableBuilder(
    column: $table.contentSha256,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isCurrent => $composableBuilder(
    column: $table.isCurrent,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$ChallansTableOrderingComposer get challanId {
    final $$ChallansTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.challanId,
      referencedTable: $db.challans,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ChallansTableOrderingComposer(
            $db: $db,
            $table: $db.challans,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$GeneratedDocumentsTableAnnotationComposer
    extends Composer<_$AppDatabase, $GeneratedDocumentsTable> {
  $$GeneratedDocumentsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get revisionNumber => $composableBuilder(
    column: $table.revisionNumber,
    builder: (column) => column,
  );

  GeneratedColumn<String> get documentType => $composableBuilder(
    column: $table.documentType,
    builder: (column) => column,
  );

  GeneratedColumn<String> get filePath =>
      $composableBuilder(column: $table.filePath, builder: (column) => column);

  GeneratedColumn<String> get contentSha256 => $composableBuilder(
    column: $table.contentSha256,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isCurrent =>
      $composableBuilder(column: $table.isCurrent, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  $$ChallansTableAnnotationComposer get challanId {
    final $$ChallansTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.challanId,
      referencedTable: $db.challans,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ChallansTableAnnotationComposer(
            $db: $db,
            $table: $db.challans,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$GeneratedDocumentsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $GeneratedDocumentsTable,
          GeneratedDocumentRow,
          $$GeneratedDocumentsTableFilterComposer,
          $$GeneratedDocumentsTableOrderingComposer,
          $$GeneratedDocumentsTableAnnotationComposer,
          $$GeneratedDocumentsTableCreateCompanionBuilder,
          $$GeneratedDocumentsTableUpdateCompanionBuilder,
          (GeneratedDocumentRow, $$GeneratedDocumentsTableReferences),
          GeneratedDocumentRow,
          PrefetchHooks Function({bool challanId})
        > {
  $$GeneratedDocumentsTableTableManager(
    _$AppDatabase db,
    $GeneratedDocumentsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$GeneratedDocumentsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$GeneratedDocumentsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$GeneratedDocumentsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> challanId = const Value.absent(),
                Value<int> revisionNumber = const Value.absent(),
                Value<String> documentType = const Value.absent(),
                Value<String> filePath = const Value.absent(),
                Value<String> contentSha256 = const Value.absent(),
                Value<bool> isCurrent = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => GeneratedDocumentsCompanion(
                id: id,
                challanId: challanId,
                revisionNumber: revisionNumber,
                documentType: documentType,
                filePath: filePath,
                contentSha256: contentSha256,
                isCurrent: isCurrent,
                createdAt: createdAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int challanId,
                required int revisionNumber,
                required String documentType,
                required String filePath,
                required String contentSha256,
                Value<bool> isCurrent = const Value.absent(),
                required DateTime createdAt,
              }) => GeneratedDocumentsCompanion.insert(
                id: id,
                challanId: challanId,
                revisionNumber: revisionNumber,
                documentType: documentType,
                filePath: filePath,
                contentSha256: contentSha256,
                isCurrent: isCurrent,
                createdAt: createdAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$GeneratedDocumentsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({challanId = false}) {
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
                    if (challanId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.challanId,
                                referencedTable:
                                    $$GeneratedDocumentsTableReferences
                                        ._challanIdTable(db),
                                referencedColumn:
                                    $$GeneratedDocumentsTableReferences
                                        ._challanIdTable(db)
                                        .id,
                              )
                              as T;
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

typedef $$GeneratedDocumentsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $GeneratedDocumentsTable,
      GeneratedDocumentRow,
      $$GeneratedDocumentsTableFilterComposer,
      $$GeneratedDocumentsTableOrderingComposer,
      $$GeneratedDocumentsTableAnnotationComposer,
      $$GeneratedDocumentsTableCreateCompanionBuilder,
      $$GeneratedDocumentsTableUpdateCompanionBuilder,
      (GeneratedDocumentRow, $$GeneratedDocumentsTableReferences),
      GeneratedDocumentRow,
      PrefetchHooks Function({bool challanId})
    >;
typedef $$BillsTableCreateCompanionBuilder =
    BillsCompanion Function({
      Value<int> id,
      required int challanId,
      required String financialYear,
      required int documentNumber,
      required String status,
      Value<int> currentRevision,
      required int companyProfileVersionId,
      required String companySnapshotJson,
      Value<int?> partyId,
      required String normalizedPartyName,
      required String partySnapshotJson,
      Value<int?> brokerId,
      Value<String?> brokerNameSnapshot,
      Value<int?> qualityId,
      required String qualitySnapshotJson,
      required DateTime challanDate,
      required int totalTaka,
      required int totalMetresHundredths,
      required DateTime billDate,
      required DateTime supplyDate,
      required int dueDays,
      required DateTime dueDate,
      Value<int?> ratePaisePerMetre,
      required String placeOfSupplyState,
      required String placeOfSupplyStateCode,
      Value<String?> billRemark,
      Value<int?> taxableAmountPaise,
      Value<int?> cgstPaise,
      Value<int?> sgstPaise,
      Value<int?> igstPaise,
      Value<int?> preRoundTotalPaise,
      Value<int?> roundOffPaise,
      Value<int?> finalAmountPaise,
      Value<String?> amountInWords,
      Value<int?> saleAverageRateMillis,
      Value<String?> cancellationReason,
      required DateTime createdAt,
      required DateTime updatedAt,
      Value<DateTime?> finalisedAt,
    });
typedef $$BillsTableUpdateCompanionBuilder =
    BillsCompanion Function({
      Value<int> id,
      Value<int> challanId,
      Value<String> financialYear,
      Value<int> documentNumber,
      Value<String> status,
      Value<int> currentRevision,
      Value<int> companyProfileVersionId,
      Value<String> companySnapshotJson,
      Value<int?> partyId,
      Value<String> normalizedPartyName,
      Value<String> partySnapshotJson,
      Value<int?> brokerId,
      Value<String?> brokerNameSnapshot,
      Value<int?> qualityId,
      Value<String> qualitySnapshotJson,
      Value<DateTime> challanDate,
      Value<int> totalTaka,
      Value<int> totalMetresHundredths,
      Value<DateTime> billDate,
      Value<DateTime> supplyDate,
      Value<int> dueDays,
      Value<DateTime> dueDate,
      Value<int?> ratePaisePerMetre,
      Value<String> placeOfSupplyState,
      Value<String> placeOfSupplyStateCode,
      Value<String?> billRemark,
      Value<int?> taxableAmountPaise,
      Value<int?> cgstPaise,
      Value<int?> sgstPaise,
      Value<int?> igstPaise,
      Value<int?> preRoundTotalPaise,
      Value<int?> roundOffPaise,
      Value<int?> finalAmountPaise,
      Value<String?> amountInWords,
      Value<int?> saleAverageRateMillis,
      Value<String?> cancellationReason,
      Value<DateTime> createdAt,
      Value<DateTime> updatedAt,
      Value<DateTime?> finalisedAt,
    });

final class $$BillsTableReferences
    extends BaseReferences<_$AppDatabase, $BillsTable, BillRow> {
  $$BillsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $ChallansTable _challanIdTable(_$AppDatabase db) =>
      db.challans.createAlias('bills__challan_id__challans__id');

  $$ChallansTableProcessedTableManager get challanId {
    final $_column = $_itemColumn<int>('challan_id')!;

    final manager = $$ChallansTableTableManager(
      $_db,
      $_db.challans,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_challanIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $PartiesTable _partyIdTable(_$AppDatabase db) =>
      db.parties.createAlias('bills__party_id__parties__id');

  $$PartiesTableProcessedTableManager? get partyId {
    final $_column = $_itemColumn<int>('party_id');
    if ($_column == null) return null;
    final manager = $$PartiesTableTableManager(
      $_db,
      $_db.parties,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_partyIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $BrokersTable _brokerIdTable(_$AppDatabase db) =>
      db.brokers.createAlias('bills__broker_id__brokers__id');

  $$BrokersTableProcessedTableManager? get brokerId {
    final $_column = $_itemColumn<int>('broker_id');
    if ($_column == null) return null;
    final manager = $$BrokersTableTableManager(
      $_db,
      $_db.brokers,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_brokerIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $QualitiesTable _qualityIdTable(_$AppDatabase db) =>
      db.qualities.createAlias('bills__quality_id__qualities__id');

  $$QualitiesTableProcessedTableManager? get qualityId {
    final $_column = $_itemColumn<int>('quality_id');
    if ($_column == null) return null;
    final manager = $$QualitiesTableTableManager(
      $_db,
      $_db.qualities,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_qualityIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$BillRevisionsTable, List<BillRevisionRow>>
  _billRevisionsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.billRevisions,
    aliasName: 'bills__id__bill_revisions__bill_id',
  );

  $$BillRevisionsTableProcessedTableManager get billRevisionsRefs {
    final manager = $$BillRevisionsTableTableManager(
      $_db,
      $_db.billRevisions,
    ).filter((f) => f.billId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_billRevisionsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$BillsTableFilterComposer extends Composer<_$AppDatabase, $BillsTable> {
  $$BillsTableFilterComposer({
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

  ColumnFilters<String> get financialYear => $composableBuilder(
    column: $table.financialYear,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get documentNumber => $composableBuilder(
    column: $table.documentNumber,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get currentRevision => $composableBuilder(
    column: $table.currentRevision,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get companyProfileVersionId => $composableBuilder(
    column: $table.companyProfileVersionId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get companySnapshotJson => $composableBuilder(
    column: $table.companySnapshotJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get normalizedPartyName => $composableBuilder(
    column: $table.normalizedPartyName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get partySnapshotJson => $composableBuilder(
    column: $table.partySnapshotJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get brokerNameSnapshot => $composableBuilder(
    column: $table.brokerNameSnapshot,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get qualitySnapshotJson => $composableBuilder(
    column: $table.qualitySnapshotJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get challanDate => $composableBuilder(
    column: $table.challanDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get totalTaka => $composableBuilder(
    column: $table.totalTaka,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get totalMetresHundredths => $composableBuilder(
    column: $table.totalMetresHundredths,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get billDate => $composableBuilder(
    column: $table.billDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get supplyDate => $composableBuilder(
    column: $table.supplyDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get dueDays => $composableBuilder(
    column: $table.dueDays,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get dueDate => $composableBuilder(
    column: $table.dueDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get ratePaisePerMetre => $composableBuilder(
    column: $table.ratePaisePerMetre,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get placeOfSupplyState => $composableBuilder(
    column: $table.placeOfSupplyState,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get placeOfSupplyStateCode => $composableBuilder(
    column: $table.placeOfSupplyStateCode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get billRemark => $composableBuilder(
    column: $table.billRemark,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get taxableAmountPaise => $composableBuilder(
    column: $table.taxableAmountPaise,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get cgstPaise => $composableBuilder(
    column: $table.cgstPaise,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sgstPaise => $composableBuilder(
    column: $table.sgstPaise,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get igstPaise => $composableBuilder(
    column: $table.igstPaise,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get preRoundTotalPaise => $composableBuilder(
    column: $table.preRoundTotalPaise,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get roundOffPaise => $composableBuilder(
    column: $table.roundOffPaise,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get finalAmountPaise => $composableBuilder(
    column: $table.finalAmountPaise,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get amountInWords => $composableBuilder(
    column: $table.amountInWords,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get saleAverageRateMillis => $composableBuilder(
    column: $table.saleAverageRateMillis,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get cancellationReason => $composableBuilder(
    column: $table.cancellationReason,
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

  ColumnFilters<DateTime> get finalisedAt => $composableBuilder(
    column: $table.finalisedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$ChallansTableFilterComposer get challanId {
    final $$ChallansTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.challanId,
      referencedTable: $db.challans,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ChallansTableFilterComposer(
            $db: $db,
            $table: $db.challans,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$PartiesTableFilterComposer get partyId {
    final $$PartiesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.partyId,
      referencedTable: $db.parties,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PartiesTableFilterComposer(
            $db: $db,
            $table: $db.parties,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$BrokersTableFilterComposer get brokerId {
    final $$BrokersTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.brokerId,
      referencedTable: $db.brokers,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BrokersTableFilterComposer(
            $db: $db,
            $table: $db.brokers,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$QualitiesTableFilterComposer get qualityId {
    final $$QualitiesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.qualityId,
      referencedTable: $db.qualities,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$QualitiesTableFilterComposer(
            $db: $db,
            $table: $db.qualities,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> billRevisionsRefs(
    Expression<bool> Function($$BillRevisionsTableFilterComposer f) f,
  ) {
    final $$BillRevisionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.billRevisions,
      getReferencedColumn: (t) => t.billId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BillRevisionsTableFilterComposer(
            $db: $db,
            $table: $db.billRevisions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$BillsTableOrderingComposer
    extends Composer<_$AppDatabase, $BillsTable> {
  $$BillsTableOrderingComposer({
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

  ColumnOrderings<String> get financialYear => $composableBuilder(
    column: $table.financialYear,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get documentNumber => $composableBuilder(
    column: $table.documentNumber,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get currentRevision => $composableBuilder(
    column: $table.currentRevision,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get companyProfileVersionId => $composableBuilder(
    column: $table.companyProfileVersionId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get companySnapshotJson => $composableBuilder(
    column: $table.companySnapshotJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get normalizedPartyName => $composableBuilder(
    column: $table.normalizedPartyName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get partySnapshotJson => $composableBuilder(
    column: $table.partySnapshotJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get brokerNameSnapshot => $composableBuilder(
    column: $table.brokerNameSnapshot,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get qualitySnapshotJson => $composableBuilder(
    column: $table.qualitySnapshotJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get challanDate => $composableBuilder(
    column: $table.challanDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get totalTaka => $composableBuilder(
    column: $table.totalTaka,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get totalMetresHundredths => $composableBuilder(
    column: $table.totalMetresHundredths,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get billDate => $composableBuilder(
    column: $table.billDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get supplyDate => $composableBuilder(
    column: $table.supplyDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get dueDays => $composableBuilder(
    column: $table.dueDays,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get dueDate => $composableBuilder(
    column: $table.dueDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get ratePaisePerMetre => $composableBuilder(
    column: $table.ratePaisePerMetre,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get placeOfSupplyState => $composableBuilder(
    column: $table.placeOfSupplyState,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get placeOfSupplyStateCode => $composableBuilder(
    column: $table.placeOfSupplyStateCode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get billRemark => $composableBuilder(
    column: $table.billRemark,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get taxableAmountPaise => $composableBuilder(
    column: $table.taxableAmountPaise,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get cgstPaise => $composableBuilder(
    column: $table.cgstPaise,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sgstPaise => $composableBuilder(
    column: $table.sgstPaise,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get igstPaise => $composableBuilder(
    column: $table.igstPaise,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get preRoundTotalPaise => $composableBuilder(
    column: $table.preRoundTotalPaise,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get roundOffPaise => $composableBuilder(
    column: $table.roundOffPaise,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get finalAmountPaise => $composableBuilder(
    column: $table.finalAmountPaise,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get amountInWords => $composableBuilder(
    column: $table.amountInWords,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get saleAverageRateMillis => $composableBuilder(
    column: $table.saleAverageRateMillis,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get cancellationReason => $composableBuilder(
    column: $table.cancellationReason,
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

  ColumnOrderings<DateTime> get finalisedAt => $composableBuilder(
    column: $table.finalisedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$ChallansTableOrderingComposer get challanId {
    final $$ChallansTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.challanId,
      referencedTable: $db.challans,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ChallansTableOrderingComposer(
            $db: $db,
            $table: $db.challans,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$PartiesTableOrderingComposer get partyId {
    final $$PartiesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.partyId,
      referencedTable: $db.parties,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PartiesTableOrderingComposer(
            $db: $db,
            $table: $db.parties,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$BrokersTableOrderingComposer get brokerId {
    final $$BrokersTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.brokerId,
      referencedTable: $db.brokers,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BrokersTableOrderingComposer(
            $db: $db,
            $table: $db.brokers,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$QualitiesTableOrderingComposer get qualityId {
    final $$QualitiesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.qualityId,
      referencedTable: $db.qualities,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$QualitiesTableOrderingComposer(
            $db: $db,
            $table: $db.qualities,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$BillsTableAnnotationComposer
    extends Composer<_$AppDatabase, $BillsTable> {
  $$BillsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get financialYear => $composableBuilder(
    column: $table.financialYear,
    builder: (column) => column,
  );

  GeneratedColumn<int> get documentNumber => $composableBuilder(
    column: $table.documentNumber,
    builder: (column) => column,
  );

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<int> get currentRevision => $composableBuilder(
    column: $table.currentRevision,
    builder: (column) => column,
  );

  GeneratedColumn<int> get companyProfileVersionId => $composableBuilder(
    column: $table.companyProfileVersionId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get companySnapshotJson => $composableBuilder(
    column: $table.companySnapshotJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get normalizedPartyName => $composableBuilder(
    column: $table.normalizedPartyName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get partySnapshotJson => $composableBuilder(
    column: $table.partySnapshotJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get brokerNameSnapshot => $composableBuilder(
    column: $table.brokerNameSnapshot,
    builder: (column) => column,
  );

  GeneratedColumn<String> get qualitySnapshotJson => $composableBuilder(
    column: $table.qualitySnapshotJson,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get challanDate => $composableBuilder(
    column: $table.challanDate,
    builder: (column) => column,
  );

  GeneratedColumn<int> get totalTaka =>
      $composableBuilder(column: $table.totalTaka, builder: (column) => column);

  GeneratedColumn<int> get totalMetresHundredths => $composableBuilder(
    column: $table.totalMetresHundredths,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get billDate =>
      $composableBuilder(column: $table.billDate, builder: (column) => column);

  GeneratedColumn<DateTime> get supplyDate => $composableBuilder(
    column: $table.supplyDate,
    builder: (column) => column,
  );

  GeneratedColumn<int> get dueDays =>
      $composableBuilder(column: $table.dueDays, builder: (column) => column);

  GeneratedColumn<DateTime> get dueDate =>
      $composableBuilder(column: $table.dueDate, builder: (column) => column);

  GeneratedColumn<int> get ratePaisePerMetre => $composableBuilder(
    column: $table.ratePaisePerMetre,
    builder: (column) => column,
  );

  GeneratedColumn<String> get placeOfSupplyState => $composableBuilder(
    column: $table.placeOfSupplyState,
    builder: (column) => column,
  );

  GeneratedColumn<String> get placeOfSupplyStateCode => $composableBuilder(
    column: $table.placeOfSupplyStateCode,
    builder: (column) => column,
  );

  GeneratedColumn<String> get billRemark => $composableBuilder(
    column: $table.billRemark,
    builder: (column) => column,
  );

  GeneratedColumn<int> get taxableAmountPaise => $composableBuilder(
    column: $table.taxableAmountPaise,
    builder: (column) => column,
  );

  GeneratedColumn<int> get cgstPaise =>
      $composableBuilder(column: $table.cgstPaise, builder: (column) => column);

  GeneratedColumn<int> get sgstPaise =>
      $composableBuilder(column: $table.sgstPaise, builder: (column) => column);

  GeneratedColumn<int> get igstPaise =>
      $composableBuilder(column: $table.igstPaise, builder: (column) => column);

  GeneratedColumn<int> get preRoundTotalPaise => $composableBuilder(
    column: $table.preRoundTotalPaise,
    builder: (column) => column,
  );

  GeneratedColumn<int> get roundOffPaise => $composableBuilder(
    column: $table.roundOffPaise,
    builder: (column) => column,
  );

  GeneratedColumn<int> get finalAmountPaise => $composableBuilder(
    column: $table.finalAmountPaise,
    builder: (column) => column,
  );

  GeneratedColumn<String> get amountInWords => $composableBuilder(
    column: $table.amountInWords,
    builder: (column) => column,
  );

  GeneratedColumn<int> get saleAverageRateMillis => $composableBuilder(
    column: $table.saleAverageRateMillis,
    builder: (column) => column,
  );

  GeneratedColumn<String> get cancellationReason => $composableBuilder(
    column: $table.cancellationReason,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get finalisedAt => $composableBuilder(
    column: $table.finalisedAt,
    builder: (column) => column,
  );

  $$ChallansTableAnnotationComposer get challanId {
    final $$ChallansTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.challanId,
      referencedTable: $db.challans,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ChallansTableAnnotationComposer(
            $db: $db,
            $table: $db.challans,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$PartiesTableAnnotationComposer get partyId {
    final $$PartiesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.partyId,
      referencedTable: $db.parties,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PartiesTableAnnotationComposer(
            $db: $db,
            $table: $db.parties,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$BrokersTableAnnotationComposer get brokerId {
    final $$BrokersTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.brokerId,
      referencedTable: $db.brokers,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BrokersTableAnnotationComposer(
            $db: $db,
            $table: $db.brokers,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$QualitiesTableAnnotationComposer get qualityId {
    final $$QualitiesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.qualityId,
      referencedTable: $db.qualities,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$QualitiesTableAnnotationComposer(
            $db: $db,
            $table: $db.qualities,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> billRevisionsRefs<T extends Object>(
    Expression<T> Function($$BillRevisionsTableAnnotationComposer a) f,
  ) {
    final $$BillRevisionsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.billRevisions,
      getReferencedColumn: (t) => t.billId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BillRevisionsTableAnnotationComposer(
            $db: $db,
            $table: $db.billRevisions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$BillsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $BillsTable,
          BillRow,
          $$BillsTableFilterComposer,
          $$BillsTableOrderingComposer,
          $$BillsTableAnnotationComposer,
          $$BillsTableCreateCompanionBuilder,
          $$BillsTableUpdateCompanionBuilder,
          (BillRow, $$BillsTableReferences),
          BillRow,
          PrefetchHooks Function({
            bool challanId,
            bool partyId,
            bool brokerId,
            bool qualityId,
            bool billRevisionsRefs,
          })
        > {
  $$BillsTableTableManager(_$AppDatabase db, $BillsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$BillsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$BillsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$BillsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> challanId = const Value.absent(),
                Value<String> financialYear = const Value.absent(),
                Value<int> documentNumber = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<int> currentRevision = const Value.absent(),
                Value<int> companyProfileVersionId = const Value.absent(),
                Value<String> companySnapshotJson = const Value.absent(),
                Value<int?> partyId = const Value.absent(),
                Value<String> normalizedPartyName = const Value.absent(),
                Value<String> partySnapshotJson = const Value.absent(),
                Value<int?> brokerId = const Value.absent(),
                Value<String?> brokerNameSnapshot = const Value.absent(),
                Value<int?> qualityId = const Value.absent(),
                Value<String> qualitySnapshotJson = const Value.absent(),
                Value<DateTime> challanDate = const Value.absent(),
                Value<int> totalTaka = const Value.absent(),
                Value<int> totalMetresHundredths = const Value.absent(),
                Value<DateTime> billDate = const Value.absent(),
                Value<DateTime> supplyDate = const Value.absent(),
                Value<int> dueDays = const Value.absent(),
                Value<DateTime> dueDate = const Value.absent(),
                Value<int?> ratePaisePerMetre = const Value.absent(),
                Value<String> placeOfSupplyState = const Value.absent(),
                Value<String> placeOfSupplyStateCode = const Value.absent(),
                Value<String?> billRemark = const Value.absent(),
                Value<int?> taxableAmountPaise = const Value.absent(),
                Value<int?> cgstPaise = const Value.absent(),
                Value<int?> sgstPaise = const Value.absent(),
                Value<int?> igstPaise = const Value.absent(),
                Value<int?> preRoundTotalPaise = const Value.absent(),
                Value<int?> roundOffPaise = const Value.absent(),
                Value<int?> finalAmountPaise = const Value.absent(),
                Value<String?> amountInWords = const Value.absent(),
                Value<int?> saleAverageRateMillis = const Value.absent(),
                Value<String?> cancellationReason = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<DateTime?> finalisedAt = const Value.absent(),
              }) => BillsCompanion(
                id: id,
                challanId: challanId,
                financialYear: financialYear,
                documentNumber: documentNumber,
                status: status,
                currentRevision: currentRevision,
                companyProfileVersionId: companyProfileVersionId,
                companySnapshotJson: companySnapshotJson,
                partyId: partyId,
                normalizedPartyName: normalizedPartyName,
                partySnapshotJson: partySnapshotJson,
                brokerId: brokerId,
                brokerNameSnapshot: brokerNameSnapshot,
                qualityId: qualityId,
                qualitySnapshotJson: qualitySnapshotJson,
                challanDate: challanDate,
                totalTaka: totalTaka,
                totalMetresHundredths: totalMetresHundredths,
                billDate: billDate,
                supplyDate: supplyDate,
                dueDays: dueDays,
                dueDate: dueDate,
                ratePaisePerMetre: ratePaisePerMetre,
                placeOfSupplyState: placeOfSupplyState,
                placeOfSupplyStateCode: placeOfSupplyStateCode,
                billRemark: billRemark,
                taxableAmountPaise: taxableAmountPaise,
                cgstPaise: cgstPaise,
                sgstPaise: sgstPaise,
                igstPaise: igstPaise,
                preRoundTotalPaise: preRoundTotalPaise,
                roundOffPaise: roundOffPaise,
                finalAmountPaise: finalAmountPaise,
                amountInWords: amountInWords,
                saleAverageRateMillis: saleAverageRateMillis,
                cancellationReason: cancellationReason,
                createdAt: createdAt,
                updatedAt: updatedAt,
                finalisedAt: finalisedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int challanId,
                required String financialYear,
                required int documentNumber,
                required String status,
                Value<int> currentRevision = const Value.absent(),
                required int companyProfileVersionId,
                required String companySnapshotJson,
                Value<int?> partyId = const Value.absent(),
                required String normalizedPartyName,
                required String partySnapshotJson,
                Value<int?> brokerId = const Value.absent(),
                Value<String?> brokerNameSnapshot = const Value.absent(),
                Value<int?> qualityId = const Value.absent(),
                required String qualitySnapshotJson,
                required DateTime challanDate,
                required int totalTaka,
                required int totalMetresHundredths,
                required DateTime billDate,
                required DateTime supplyDate,
                required int dueDays,
                required DateTime dueDate,
                Value<int?> ratePaisePerMetre = const Value.absent(),
                required String placeOfSupplyState,
                required String placeOfSupplyStateCode,
                Value<String?> billRemark = const Value.absent(),
                Value<int?> taxableAmountPaise = const Value.absent(),
                Value<int?> cgstPaise = const Value.absent(),
                Value<int?> sgstPaise = const Value.absent(),
                Value<int?> igstPaise = const Value.absent(),
                Value<int?> preRoundTotalPaise = const Value.absent(),
                Value<int?> roundOffPaise = const Value.absent(),
                Value<int?> finalAmountPaise = const Value.absent(),
                Value<String?> amountInWords = const Value.absent(),
                Value<int?> saleAverageRateMillis = const Value.absent(),
                Value<String?> cancellationReason = const Value.absent(),
                required DateTime createdAt,
                required DateTime updatedAt,
                Value<DateTime?> finalisedAt = const Value.absent(),
              }) => BillsCompanion.insert(
                id: id,
                challanId: challanId,
                financialYear: financialYear,
                documentNumber: documentNumber,
                status: status,
                currentRevision: currentRevision,
                companyProfileVersionId: companyProfileVersionId,
                companySnapshotJson: companySnapshotJson,
                partyId: partyId,
                normalizedPartyName: normalizedPartyName,
                partySnapshotJson: partySnapshotJson,
                brokerId: brokerId,
                brokerNameSnapshot: brokerNameSnapshot,
                qualityId: qualityId,
                qualitySnapshotJson: qualitySnapshotJson,
                challanDate: challanDate,
                totalTaka: totalTaka,
                totalMetresHundredths: totalMetresHundredths,
                billDate: billDate,
                supplyDate: supplyDate,
                dueDays: dueDays,
                dueDate: dueDate,
                ratePaisePerMetre: ratePaisePerMetre,
                placeOfSupplyState: placeOfSupplyState,
                placeOfSupplyStateCode: placeOfSupplyStateCode,
                billRemark: billRemark,
                taxableAmountPaise: taxableAmountPaise,
                cgstPaise: cgstPaise,
                sgstPaise: sgstPaise,
                igstPaise: igstPaise,
                preRoundTotalPaise: preRoundTotalPaise,
                roundOffPaise: roundOffPaise,
                finalAmountPaise: finalAmountPaise,
                amountInWords: amountInWords,
                saleAverageRateMillis: saleAverageRateMillis,
                cancellationReason: cancellationReason,
                createdAt: createdAt,
                updatedAt: updatedAt,
                finalisedAt: finalisedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) =>
                    (e.readTable(table), $$BillsTableReferences(db, table, e)),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                challanId = false,
                partyId = false,
                brokerId = false,
                qualityId = false,
                billRevisionsRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (billRevisionsRefs) db.billRevisions,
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
                        if (challanId) {
                          state =
                              state.withJoin(
                                    currentTable: table,
                                    currentColumn: table.challanId,
                                    referencedTable: $$BillsTableReferences
                                        ._challanIdTable(db),
                                    referencedColumn: $$BillsTableReferences
                                        ._challanIdTable(db)
                                        .id,
                                  )
                                  as T;
                        }
                        if (partyId) {
                          state =
                              state.withJoin(
                                    currentTable: table,
                                    currentColumn: table.partyId,
                                    referencedTable: $$BillsTableReferences
                                        ._partyIdTable(db),
                                    referencedColumn: $$BillsTableReferences
                                        ._partyIdTable(db)
                                        .id,
                                  )
                                  as T;
                        }
                        if (brokerId) {
                          state =
                              state.withJoin(
                                    currentTable: table,
                                    currentColumn: table.brokerId,
                                    referencedTable: $$BillsTableReferences
                                        ._brokerIdTable(db),
                                    referencedColumn: $$BillsTableReferences
                                        ._brokerIdTable(db)
                                        .id,
                                  )
                                  as T;
                        }
                        if (qualityId) {
                          state =
                              state.withJoin(
                                    currentTable: table,
                                    currentColumn: table.qualityId,
                                    referencedTable: $$BillsTableReferences
                                        ._qualityIdTable(db),
                                    referencedColumn: $$BillsTableReferences
                                        ._qualityIdTable(db)
                                        .id,
                                  )
                                  as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (billRevisionsRefs)
                        await $_getPrefetchedData<
                          BillRow,
                          $BillsTable,
                          BillRevisionRow
                        >(
                          currentTable: table,
                          referencedTable: $$BillsTableReferences
                              ._billRevisionsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$BillsTableReferences(
                                db,
                                table,
                                p0,
                              ).billRevisionsRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.billId == item.id,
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

typedef $$BillsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $BillsTable,
      BillRow,
      $$BillsTableFilterComposer,
      $$BillsTableOrderingComposer,
      $$BillsTableAnnotationComposer,
      $$BillsTableCreateCompanionBuilder,
      $$BillsTableUpdateCompanionBuilder,
      (BillRow, $$BillsTableReferences),
      BillRow,
      PrefetchHooks Function({
        bool challanId,
        bool partyId,
        bool brokerId,
        bool qualityId,
        bool billRevisionsRefs,
      })
    >;
typedef $$BillRevisionsTableCreateCompanionBuilder =
    BillRevisionsCompanion Function({
      Value<int> id,
      required int billId,
      required int revisionNumber,
      required String eventType,
      required String snapshotJson,
      required DateTime createdAt,
    });
typedef $$BillRevisionsTableUpdateCompanionBuilder =
    BillRevisionsCompanion Function({
      Value<int> id,
      Value<int> billId,
      Value<int> revisionNumber,
      Value<String> eventType,
      Value<String> snapshotJson,
      Value<DateTime> createdAt,
    });

final class $$BillRevisionsTableReferences
    extends
        BaseReferences<_$AppDatabase, $BillRevisionsTable, BillRevisionRow> {
  $$BillRevisionsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $BillsTable _billIdTable(_$AppDatabase db) =>
      db.bills.createAlias('bill_revisions__bill_id__bills__id');

  $$BillsTableProcessedTableManager get billId {
    final $_column = $_itemColumn<int>('bill_id')!;

    final manager = $$BillsTableTableManager(
      $_db,
      $_db.bills,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_billIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$BillRevisionsTableFilterComposer
    extends Composer<_$AppDatabase, $BillRevisionsTable> {
  $$BillRevisionsTableFilterComposer({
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

  ColumnFilters<int> get revisionNumber => $composableBuilder(
    column: $table.revisionNumber,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get eventType => $composableBuilder(
    column: $table.eventType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get snapshotJson => $composableBuilder(
    column: $table.snapshotJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  $$BillsTableFilterComposer get billId {
    final $$BillsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.billId,
      referencedTable: $db.bills,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BillsTableFilterComposer(
            $db: $db,
            $table: $db.bills,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$BillRevisionsTableOrderingComposer
    extends Composer<_$AppDatabase, $BillRevisionsTable> {
  $$BillRevisionsTableOrderingComposer({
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

  ColumnOrderings<int> get revisionNumber => $composableBuilder(
    column: $table.revisionNumber,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get eventType => $composableBuilder(
    column: $table.eventType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get snapshotJson => $composableBuilder(
    column: $table.snapshotJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$BillsTableOrderingComposer get billId {
    final $$BillsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.billId,
      referencedTable: $db.bills,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BillsTableOrderingComposer(
            $db: $db,
            $table: $db.bills,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$BillRevisionsTableAnnotationComposer
    extends Composer<_$AppDatabase, $BillRevisionsTable> {
  $$BillRevisionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get revisionNumber => $composableBuilder(
    column: $table.revisionNumber,
    builder: (column) => column,
  );

  GeneratedColumn<String> get eventType =>
      $composableBuilder(column: $table.eventType, builder: (column) => column);

  GeneratedColumn<String> get snapshotJson => $composableBuilder(
    column: $table.snapshotJson,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  $$BillsTableAnnotationComposer get billId {
    final $$BillsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.billId,
      referencedTable: $db.bills,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BillsTableAnnotationComposer(
            $db: $db,
            $table: $db.bills,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$BillRevisionsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $BillRevisionsTable,
          BillRevisionRow,
          $$BillRevisionsTableFilterComposer,
          $$BillRevisionsTableOrderingComposer,
          $$BillRevisionsTableAnnotationComposer,
          $$BillRevisionsTableCreateCompanionBuilder,
          $$BillRevisionsTableUpdateCompanionBuilder,
          (BillRevisionRow, $$BillRevisionsTableReferences),
          BillRevisionRow,
          PrefetchHooks Function({bool billId})
        > {
  $$BillRevisionsTableTableManager(_$AppDatabase db, $BillRevisionsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$BillRevisionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$BillRevisionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$BillRevisionsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> billId = const Value.absent(),
                Value<int> revisionNumber = const Value.absent(),
                Value<String> eventType = const Value.absent(),
                Value<String> snapshotJson = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => BillRevisionsCompanion(
                id: id,
                billId: billId,
                revisionNumber: revisionNumber,
                eventType: eventType,
                snapshotJson: snapshotJson,
                createdAt: createdAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int billId,
                required int revisionNumber,
                required String eventType,
                required String snapshotJson,
                required DateTime createdAt,
              }) => BillRevisionsCompanion.insert(
                id: id,
                billId: billId,
                revisionNumber: revisionNumber,
                eventType: eventType,
                snapshotJson: snapshotJson,
                createdAt: createdAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$BillRevisionsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({billId = false}) {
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
                    if (billId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.billId,
                                referencedTable: $$BillRevisionsTableReferences
                                    ._billIdTable(db),
                                referencedColumn: $$BillRevisionsTableReferences
                                    ._billIdTable(db)
                                    .id,
                              )
                              as T;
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

typedef $$BillRevisionsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $BillRevisionsTable,
      BillRevisionRow,
      $$BillRevisionsTableFilterComposer,
      $$BillRevisionsTableOrderingComposer,
      $$BillRevisionsTableAnnotationComposer,
      $$BillRevisionsTableCreateCompanionBuilder,
      $$BillRevisionsTableUpdateCompanionBuilder,
      (BillRevisionRow, $$BillRevisionsTableReferences),
      BillRevisionRow,
      PrefetchHooks Function({bool billId})
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$AppUsersTableTableManager get appUsers =>
      $$AppUsersTableTableManager(_db, _db.appUsers);
  $$LicenceCacheTableTableManager get licenceCache =>
      $$LicenceCacheTableTableManager(_db, _db.licenceCache);
  $$ManagedAssetsTableTableManager get managedAssets =>
      $$ManagedAssetsTableTableManager(_db, _db.managedAssets);
  $$UserProfileRevisionsTableTableManager get userProfileRevisions =>
      $$UserProfileRevisionsTableTableManager(_db, _db.userProfileRevisions);
  $$BusinessProfileVersionsTableTableManager get businessProfileVersions =>
      $$BusinessProfileVersionsTableTableManager(
        _db,
        _db.businessProfileVersions,
      );
  $$AppSettingsTableTableManager get appSettings =>
      $$AppSettingsTableTableManager(_db, _db.appSettings);
  $$AuditEventsTableTableManager get auditEvents =>
      $$AuditEventsTableTableManager(_db, _db.auditEvents);
  $$PartiesTableTableManager get parties =>
      $$PartiesTableTableManager(_db, _db.parties);
  $$BrokersTableTableManager get brokers =>
      $$BrokersTableTableManager(_db, _db.brokers);
  $$QualitiesTableTableManager get qualities =>
      $$QualitiesTableTableManager(_db, _db.qualities);
  $$FinancialYearDocumentSequencesTableTableManager
  get financialYearDocumentSequences =>
      $$FinancialYearDocumentSequencesTableTableManager(
        _db,
        _db.financialYearDocumentSequences,
      );
  $$ChallansTableTableManager get challans =>
      $$ChallansTableTableManager(_db, _db.challans);
  $$ChallanTakaLinesTableTableManager get challanTakaLines =>
      $$ChallanTakaLinesTableTableManager(_db, _db.challanTakaLines);
  $$ChallanRevisionsTableTableManager get challanRevisions =>
      $$ChallanRevisionsTableTableManager(_db, _db.challanRevisions);
  $$GeneratedDocumentsTableTableManager get generatedDocuments =>
      $$GeneratedDocumentsTableTableManager(_db, _db.generatedDocuments);
  $$BillsTableTableManager get bills =>
      $$BillsTableTableManager(_db, _db.bills);
  $$BillRevisionsTableTableManager get billRevisions =>
      $$BillRevisionsTableTableManager(_db, _db.billRevisions);
}
