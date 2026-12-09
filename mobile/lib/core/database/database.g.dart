part of 'database.dart';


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
  static const VerificationMeta _emailMeta = const VerificationMeta('email');
  @override
  late final GeneratedColumn<String> email = GeneratedColumn<String>(
    'email',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _fullNameMeta = const VerificationMeta(
    'fullName',
  );
  @override
  late final GeneratedColumn<String> fullName = GeneratedColumn<String>(
    'full_name',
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
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [id, email, fullName, createdAt];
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
    if (data.containsKey('email')) {
      context.handle(
        _emailMeta,
        email.isAcceptableOrUnknown(data['email']!, _emailMeta),
      );
    } else if (isInserting) {
      context.missing(_emailMeta);
    }
    if (data.containsKey('full_name')) {
      context.handle(
        _fullNameMeta,
        fullName.isAcceptableOrUnknown(data['full_name']!, _fullNameMeta),
      );
    } else if (isInserting) {
      context.missing(_fullNameMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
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
      email: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}email'],
      )!,
      fullName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}full_name'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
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
  final String email;
  final String fullName;
  final DateTime createdAt;
  const User({
    required this.id,
    required this.email,
    required this.fullName,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['email'] = Variable<String>(email);
    map['full_name'] = Variable<String>(fullName);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  UsersCompanion toCompanion(bool nullToAbsent) {
    return UsersCompanion(
      id: Value(id),
      email: Value(email),
      fullName: Value(fullName),
      createdAt: Value(createdAt),
    );
  }

  factory User.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return User(
      id: serializer.fromJson<String>(json['id']),
      email: serializer.fromJson<String>(json['email']),
      fullName: serializer.fromJson<String>(json['fullName']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'email': serializer.toJson<String>(email),
      'fullName': serializer.toJson<String>(fullName),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  User copyWith({
    String? id,
    String? email,
    String? fullName,
    DateTime? createdAt,
  }) => User(
    id: id ?? this.id,
    email: email ?? this.email,
    fullName: fullName ?? this.fullName,
    createdAt: createdAt ?? this.createdAt,
  );
  User copyWithCompanion(UsersCompanion data) {
    return User(
      id: data.id.present ? data.id.value : this.id,
      email: data.email.present ? data.email.value : this.email,
      fullName: data.fullName.present ? data.fullName.value : this.fullName,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('User(')
          ..write('id: $id, ')
          ..write('email: $email, ')
          ..write('fullName: $fullName, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, email, fullName, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is User &&
          other.id == this.id &&
          other.email == this.email &&
          other.fullName == this.fullName &&
          other.createdAt == this.createdAt);
}

class UsersCompanion extends UpdateCompanion<User> {
  final Value<String> id;
  final Value<String> email;
  final Value<String> fullName;
  final Value<DateTime> createdAt;
  final Value<int> rowid;
  const UsersCompanion({
    this.id = const Value.absent(),
    this.email = const Value.absent(),
    this.fullName = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  UsersCompanion.insert({
    required String id,
    required String email,
    required String fullName,
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       email = Value(email),
       fullName = Value(fullName);
  static Insertable<User> custom({
    Expression<String>? id,
    Expression<String>? email,
    Expression<String>? fullName,
    Expression<DateTime>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (email != null) 'email': email,
      if (fullName != null) 'full_name': fullName,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  UsersCompanion copyWith({
    Value<String>? id,
    Value<String>? email,
    Value<String>? fullName,
    Value<DateTime>? createdAt,
    Value<int>? rowid,
  }) {
    return UsersCompanion(
      id: id ?? this.id,
      email: email ?? this.email,
      fullName: fullName ?? this.fullName,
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
    if (email.present) {
      map['email'] = Variable<String>(email.value);
    }
    if (fullName.present) {
      map['full_name'] = Variable<String>(fullName.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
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
          ..write('email: $email, ')
          ..write('fullName: $fullName, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ProfilesTable extends Profiles with TableInfo<$ProfilesTable, Profile> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ProfilesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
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
      'REFERENCES users (id)',
    ),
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
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  @override
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
    'kind',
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
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [id, userId, name, kind, createdAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'profiles';
  @override
  VerificationContext validateIntegrity(
    Insertable<Profile> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('user_id')) {
      context.handle(
        _userIdMeta,
        userId.isAcceptableOrUnknown(data['user_id']!, _userIdMeta),
      );
    } else if (isInserting) {
      context.missing(_userIdMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    } else if (isInserting) {
      context.missing(_kindMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Profile map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Profile(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      userId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}user_id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $ProfilesTable createAlias(String alias) {
    return $ProfilesTable(attachedDatabase, alias);
  }
}

class Profile extends DataClass implements Insertable<Profile> {
  final String id;
  final String userId;
  final String name;
  final String kind;
  final DateTime createdAt;
  const Profile({
    required this.id,
    required this.userId,
    required this.name,
    required this.kind,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['user_id'] = Variable<String>(userId);
    map['name'] = Variable<String>(name);
    map['kind'] = Variable<String>(kind);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  ProfilesCompanion toCompanion(bool nullToAbsent) {
    return ProfilesCompanion(
      id: Value(id),
      userId: Value(userId),
      name: Value(name),
      kind: Value(kind),
      createdAt: Value(createdAt),
    );
  }

  factory Profile.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Profile(
      id: serializer.fromJson<String>(json['id']),
      userId: serializer.fromJson<String>(json['userId']),
      name: serializer.fromJson<String>(json['name']),
      kind: serializer.fromJson<String>(json['kind']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'userId': serializer.toJson<String>(userId),
      'name': serializer.toJson<String>(name),
      'kind': serializer.toJson<String>(kind),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  Profile copyWith({
    String? id,
    String? userId,
    String? name,
    String? kind,
    DateTime? createdAt,
  }) => Profile(
    id: id ?? this.id,
    userId: userId ?? this.userId,
    name: name ?? this.name,
    kind: kind ?? this.kind,
    createdAt: createdAt ?? this.createdAt,
  );
  Profile copyWithCompanion(ProfilesCompanion data) {
    return Profile(
      id: data.id.present ? data.id.value : this.id,
      userId: data.userId.present ? data.userId.value : this.userId,
      name: data.name.present ? data.name.value : this.name,
      kind: data.kind.present ? data.kind.value : this.kind,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Profile(')
          ..write('id: $id, ')
          ..write('userId: $userId, ')
          ..write('name: $name, ')
          ..write('kind: $kind, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, userId, name, kind, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Profile &&
          other.id == this.id &&
          other.userId == this.userId &&
          other.name == this.name &&
          other.kind == this.kind &&
          other.createdAt == this.createdAt);
}

class ProfilesCompanion extends UpdateCompanion<Profile> {
  final Value<String> id;
  final Value<String> userId;
  final Value<String> name;
  final Value<String> kind;
  final Value<DateTime> createdAt;
  final Value<int> rowid;
  const ProfilesCompanion({
    this.id = const Value.absent(),
    this.userId = const Value.absent(),
    this.name = const Value.absent(),
    this.kind = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ProfilesCompanion.insert({
    required String id,
    required String userId,
    required String name,
    required String kind,
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       userId = Value(userId),
       name = Value(name),
       kind = Value(kind);
  static Insertable<Profile> custom({
    Expression<String>? id,
    Expression<String>? userId,
    Expression<String>? name,
    Expression<String>? kind,
    Expression<DateTime>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (userId != null) 'user_id': userId,
      if (name != null) 'name': name,
      if (kind != null) 'kind': kind,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ProfilesCompanion copyWith({
    Value<String>? id,
    Value<String>? userId,
    Value<String>? name,
    Value<String>? kind,
    Value<DateTime>? createdAt,
    Value<int>? rowid,
  }) {
    return ProfilesCompanion(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      name: name ?? this.name,
      kind: kind ?? this.kind,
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
    if (userId.present) {
      map['user_id'] = Variable<String>(userId.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ProfilesCompanion(')
          ..write('id: $id, ')
          ..write('userId: $userId, ')
          ..write('name: $name, ')
          ..write('kind: $kind, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AccountsTable extends Accounts with TableInfo<$AccountsTable, Account> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AccountsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _profileIdMeta = const VerificationMeta(
    'profileId',
  );
  @override
  late final GeneratedColumn<String> profileId = GeneratedColumn<String>(
    'profile_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES profiles (id)',
    ),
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
  static const VerificationMeta _institutionMeta = const VerificationMeta(
    'institution',
  );
  @override
  late final GeneratedColumn<String> institution = GeneratedColumn<String>(
    'institution',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _typeMeta = const VerificationMeta('type');
  @override
  late final GeneratedColumn<String> type = GeneratedColumn<String>(
    'type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _currencyMeta = const VerificationMeta(
    'currency',
  );
  @override
  late final GeneratedColumn<String> currency = GeneratedColumn<String>(
    'currency',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('INR'),
  );
  static const VerificationMeta _balanceMinorMeta = const VerificationMeta(
    'balanceMinor',
  );
  @override
  late final GeneratedColumn<int> balanceMinor = GeneratedColumn<int>(
    'balance_minor',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _lastFourMeta = const VerificationMeta(
    'lastFour',
  );
  @override
  late final GeneratedColumn<String> lastFour = GeneratedColumn<String>(
    'last_four',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _isArchivedMeta = const VerificationMeta(
    'isArchived',
  );
  @override
  late final GeneratedColumn<bool> isArchived = GeneratedColumn<bool>(
    'is_archived',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_archived" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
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
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    profileId,
    name,
    institution,
    type,
    currency,
    balanceMinor,
    lastFour,
    isArchived,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'accounts';
  @override
  VerificationContext validateIntegrity(
    Insertable<Account> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('profile_id')) {
      context.handle(
        _profileIdMeta,
        profileId.isAcceptableOrUnknown(data['profile_id']!, _profileIdMeta),
      );
    } else if (isInserting) {
      context.missing(_profileIdMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('institution')) {
      context.handle(
        _institutionMeta,
        institution.isAcceptableOrUnknown(
          data['institution']!,
          _institutionMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_institutionMeta);
    }
    if (data.containsKey('type')) {
      context.handle(
        _typeMeta,
        type.isAcceptableOrUnknown(data['type']!, _typeMeta),
      );
    } else if (isInserting) {
      context.missing(_typeMeta);
    }
    if (data.containsKey('currency')) {
      context.handle(
        _currencyMeta,
        currency.isAcceptableOrUnknown(data['currency']!, _currencyMeta),
      );
    }
    if (data.containsKey('balance_minor')) {
      context.handle(
        _balanceMinorMeta,
        balanceMinor.isAcceptableOrUnknown(
          data['balance_minor']!,
          _balanceMinorMeta,
        ),
      );
    }
    if (data.containsKey('last_four')) {
      context.handle(
        _lastFourMeta,
        lastFour.isAcceptableOrUnknown(data['last_four']!, _lastFourMeta),
      );
    }
    if (data.containsKey('is_archived')) {
      context.handle(
        _isArchivedMeta,
        isArchived.isAcceptableOrUnknown(data['is_archived']!, _isArchivedMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Account map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Account(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      profileId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}profile_id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      institution: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}institution'],
      )!,
      type: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}type'],
      )!,
      currency: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}currency'],
      )!,
      balanceMinor: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}balance_minor'],
      )!,
      lastFour: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}last_four'],
      ),
      isArchived: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_archived'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $AccountsTable createAlias(String alias) {
    return $AccountsTable(attachedDatabase, alias);
  }
}

class Account extends DataClass implements Insertable<Account> {
  final String id;
  final String profileId;
  final String name;
  final String institution;
  final String type;
  final String currency;
  final int balanceMinor;
  final String? lastFour;
  final bool isArchived;
  final DateTime createdAt;
  const Account({
    required this.id,
    required this.profileId,
    required this.name,
    required this.institution,
    required this.type,
    required this.currency,
    required this.balanceMinor,
    this.lastFour,
    required this.isArchived,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['profile_id'] = Variable<String>(profileId);
    map['name'] = Variable<String>(name);
    map['institution'] = Variable<String>(institution);
    map['type'] = Variable<String>(type);
    map['currency'] = Variable<String>(currency);
    map['balance_minor'] = Variable<int>(balanceMinor);
    if (!nullToAbsent || lastFour != null) {
      map['last_four'] = Variable<String>(lastFour);
    }
    map['is_archived'] = Variable<bool>(isArchived);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  AccountsCompanion toCompanion(bool nullToAbsent) {
    return AccountsCompanion(
      id: Value(id),
      profileId: Value(profileId),
      name: Value(name),
      institution: Value(institution),
      type: Value(type),
      currency: Value(currency),
      balanceMinor: Value(balanceMinor),
      lastFour: lastFour == null && nullToAbsent
          ? const Value.absent()
          : Value(lastFour),
      isArchived: Value(isArchived),
      createdAt: Value(createdAt),
    );
  }

  factory Account.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Account(
      id: serializer.fromJson<String>(json['id']),
      profileId: serializer.fromJson<String>(json['profileId']),
      name: serializer.fromJson<String>(json['name']),
      institution: serializer.fromJson<String>(json['institution']),
      type: serializer.fromJson<String>(json['type']),
      currency: serializer.fromJson<String>(json['currency']),
      balanceMinor: serializer.fromJson<int>(json['balanceMinor']),
      lastFour: serializer.fromJson<String?>(json['lastFour']),
      isArchived: serializer.fromJson<bool>(json['isArchived']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'profileId': serializer.toJson<String>(profileId),
      'name': serializer.toJson<String>(name),
      'institution': serializer.toJson<String>(institution),
      'type': serializer.toJson<String>(type),
      'currency': serializer.toJson<String>(currency),
      'balanceMinor': serializer.toJson<int>(balanceMinor),
      'lastFour': serializer.toJson<String?>(lastFour),
      'isArchived': serializer.toJson<bool>(isArchived),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  Account copyWith({
    String? id,
    String? profileId,
    String? name,
    String? institution,
    String? type,
    String? currency,
    int? balanceMinor,
    Value<String?> lastFour = const Value.absent(),
    bool? isArchived,
    DateTime? createdAt,
  }) => Account(
    id: id ?? this.id,
    profileId: profileId ?? this.profileId,
    name: name ?? this.name,
    institution: institution ?? this.institution,
    type: type ?? this.type,
    currency: currency ?? this.currency,
    balanceMinor: balanceMinor ?? this.balanceMinor,
    lastFour: lastFour.present ? lastFour.value : this.lastFour,
    isArchived: isArchived ?? this.isArchived,
    createdAt: createdAt ?? this.createdAt,
  );
  Account copyWithCompanion(AccountsCompanion data) {
    return Account(
      id: data.id.present ? data.id.value : this.id,
      profileId: data.profileId.present ? data.profileId.value : this.profileId,
      name: data.name.present ? data.name.value : this.name,
      institution: data.institution.present
          ? data.institution.value
          : this.institution,
      type: data.type.present ? data.type.value : this.type,
      currency: data.currency.present ? data.currency.value : this.currency,
      balanceMinor: data.balanceMinor.present
          ? data.balanceMinor.value
          : this.balanceMinor,
      lastFour: data.lastFour.present ? data.lastFour.value : this.lastFour,
      isArchived: data.isArchived.present
          ? data.isArchived.value
          : this.isArchived,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Account(')
          ..write('id: $id, ')
          ..write('profileId: $profileId, ')
          ..write('name: $name, ')
          ..write('institution: $institution, ')
          ..write('type: $type, ')
          ..write('currency: $currency, ')
          ..write('balanceMinor: $balanceMinor, ')
          ..write('lastFour: $lastFour, ')
          ..write('isArchived: $isArchived, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    profileId,
    name,
    institution,
    type,
    currency,
    balanceMinor,
    lastFour,
    isArchived,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Account &&
          other.id == this.id &&
          other.profileId == this.profileId &&
          other.name == this.name &&
          other.institution == this.institution &&
          other.type == this.type &&
          other.currency == this.currency &&
          other.balanceMinor == this.balanceMinor &&
          other.lastFour == this.lastFour &&
          other.isArchived == this.isArchived &&
          other.createdAt == this.createdAt);
}

class AccountsCompanion extends UpdateCompanion<Account> {
  final Value<String> id;
  final Value<String> profileId;
  final Value<String> name;
  final Value<String> institution;
  final Value<String> type;
  final Value<String> currency;
  final Value<int> balanceMinor;
  final Value<String?> lastFour;
  final Value<bool> isArchived;
  final Value<DateTime> createdAt;
  final Value<int> rowid;
  const AccountsCompanion({
    this.id = const Value.absent(),
    this.profileId = const Value.absent(),
    this.name = const Value.absent(),
    this.institution = const Value.absent(),
    this.type = const Value.absent(),
    this.currency = const Value.absent(),
    this.balanceMinor = const Value.absent(),
    this.lastFour = const Value.absent(),
    this.isArchived = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AccountsCompanion.insert({
    required String id,
    required String profileId,
    required String name,
    required String institution,
    required String type,
    this.currency = const Value.absent(),
    this.balanceMinor = const Value.absent(),
    this.lastFour = const Value.absent(),
    this.isArchived = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       profileId = Value(profileId),
       name = Value(name),
       institution = Value(institution),
       type = Value(type);
  static Insertable<Account> custom({
    Expression<String>? id,
    Expression<String>? profileId,
    Expression<String>? name,
    Expression<String>? institution,
    Expression<String>? type,
    Expression<String>? currency,
    Expression<int>? balanceMinor,
    Expression<String>? lastFour,
    Expression<bool>? isArchived,
    Expression<DateTime>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (profileId != null) 'profile_id': profileId,
      if (name != null) 'name': name,
      if (institution != null) 'institution': institution,
      if (type != null) 'type': type,
      if (currency != null) 'currency': currency,
      if (balanceMinor != null) 'balance_minor': balanceMinor,
      if (lastFour != null) 'last_four': lastFour,
      if (isArchived != null) 'is_archived': isArchived,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AccountsCompanion copyWith({
    Value<String>? id,
    Value<String>? profileId,
    Value<String>? name,
    Value<String>? institution,
    Value<String>? type,
    Value<String>? currency,
    Value<int>? balanceMinor,
    Value<String?>? lastFour,
    Value<bool>? isArchived,
    Value<DateTime>? createdAt,
    Value<int>? rowid,
  }) {
    return AccountsCompanion(
      id: id ?? this.id,
      profileId: profileId ?? this.profileId,
      name: name ?? this.name,
      institution: institution ?? this.institution,
      type: type ?? this.type,
      currency: currency ?? this.currency,
      balanceMinor: balanceMinor ?? this.balanceMinor,
      lastFour: lastFour ?? this.lastFour,
      isArchived: isArchived ?? this.isArchived,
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
    if (profileId.present) {
      map['profile_id'] = Variable<String>(profileId.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (institution.present) {
      map['institution'] = Variable<String>(institution.value);
    }
    if (type.present) {
      map['type'] = Variable<String>(type.value);
    }
    if (currency.present) {
      map['currency'] = Variable<String>(currency.value);
    }
    if (balanceMinor.present) {
      map['balance_minor'] = Variable<int>(balanceMinor.value);
    }
    if (lastFour.present) {
      map['last_four'] = Variable<String>(lastFour.value);
    }
    if (isArchived.present) {
      map['is_archived'] = Variable<bool>(isArchived.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AccountsCompanion(')
          ..write('id: $id, ')
          ..write('profileId: $profileId, ')
          ..write('name: $name, ')
          ..write('institution: $institution, ')
          ..write('type: $type, ')
          ..write('currency: $currency, ')
          ..write('balanceMinor: $balanceMinor, ')
          ..write('lastFour: $lastFour, ')
          ..write('isArchived: $isArchived, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CardsTable extends Cards with TableInfo<$CardsTable, Card> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CardsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _profileIdMeta = const VerificationMeta(
    'profileId',
  );
  @override
  late final GeneratedColumn<String> profileId = GeneratedColumn<String>(
    'profile_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES profiles (id)',
    ),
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
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  @override
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
    'kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _lastFourMeta = const VerificationMeta(
    'lastFour',
  );
  @override
  late final GeneratedColumn<String> lastFour = GeneratedColumn<String>(
    'last_four',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _limitMinorMeta = const VerificationMeta(
    'limitMinor',
  );
  @override
  late final GeneratedColumn<int> limitMinor = GeneratedColumn<int>(
    'limit_minor',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _outstandingMinorMeta = const VerificationMeta(
    'outstandingMinor',
  );
  @override
  late final GeneratedColumn<int> outstandingMinor = GeneratedColumn<int>(
    'outstanding_minor',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _paymentDueAtMeta = const VerificationMeta(
    'paymentDueAt',
  );
  @override
  late final GeneratedColumn<DateTime> paymentDueAt = GeneratedColumn<DateTime>(
    'payment_due_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _colorHexMeta = const VerificationMeta(
    'colorHex',
  );
  @override
  late final GeneratedColumn<String> colorHex = GeneratedColumn<String>(
    'color_hex',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('#1262F5'),
  );
  static const VerificationMeta _cardNetworkMeta = const VerificationMeta(
    'cardNetwork',
  );
  @override
  late final GeneratedColumn<String> cardNetwork = GeneratedColumn<String>(
    'card_network',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('VISA'),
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
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    profileId,
    name,
    kind,
    lastFour,
    limitMinor,
    outstandingMinor,
    paymentDueAt,
    colorHex,
    cardNetwork,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'cards';
  @override
  VerificationContext validateIntegrity(
    Insertable<Card> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('profile_id')) {
      context.handle(
        _profileIdMeta,
        profileId.isAcceptableOrUnknown(data['profile_id']!, _profileIdMeta),
      );
    } else if (isInserting) {
      context.missing(_profileIdMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    } else if (isInserting) {
      context.missing(_kindMeta);
    }
    if (data.containsKey('last_four')) {
      context.handle(
        _lastFourMeta,
        lastFour.isAcceptableOrUnknown(data['last_four']!, _lastFourMeta),
      );
    }
    if (data.containsKey('limit_minor')) {
      context.handle(
        _limitMinorMeta,
        limitMinor.isAcceptableOrUnknown(data['limit_minor']!, _limitMinorMeta),
      );
    }
    if (data.containsKey('outstanding_minor')) {
      context.handle(
        _outstandingMinorMeta,
        outstandingMinor.isAcceptableOrUnknown(
          data['outstanding_minor']!,
          _outstandingMinorMeta,
        ),
      );
    }
    if (data.containsKey('payment_due_at')) {
      context.handle(
        _paymentDueAtMeta,
        paymentDueAt.isAcceptableOrUnknown(
          data['payment_due_at']!,
          _paymentDueAtMeta,
        ),
      );
    }
    if (data.containsKey('color_hex')) {
      context.handle(
        _colorHexMeta,
        colorHex.isAcceptableOrUnknown(data['color_hex']!, _colorHexMeta),
      );
    }
    if (data.containsKey('card_network')) {
      context.handle(
        _cardNetworkMeta,
        cardNetwork.isAcceptableOrUnknown(
          data['card_network']!,
          _cardNetworkMeta,
        ),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Card map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Card(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      profileId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}profile_id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      )!,
      lastFour: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}last_four'],
      ),
      limitMinor: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}limit_minor'],
      )!,
      outstandingMinor: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}outstanding_minor'],
      )!,
      paymentDueAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}payment_due_at'],
      ),
      colorHex: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}color_hex'],
      )!,
      cardNetwork: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}card_network'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $CardsTable createAlias(String alias) {
    return $CardsTable(attachedDatabase, alias);
  }
}

class Card extends DataClass implements Insertable<Card> {
  final String id;
  final String profileId;
  final String name;
  final String kind;
  final String? lastFour;
  final int limitMinor;
  final int outstandingMinor;
  final DateTime? paymentDueAt;
  final String colorHex;
  final String cardNetwork;
  final DateTime createdAt;
  const Card({
    required this.id,
    required this.profileId,
    required this.name,
    required this.kind,
    this.lastFour,
    required this.limitMinor,
    required this.outstandingMinor,
    this.paymentDueAt,
    required this.colorHex,
    required this.cardNetwork,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['profile_id'] = Variable<String>(profileId);
    map['name'] = Variable<String>(name);
    map['kind'] = Variable<String>(kind);
    if (!nullToAbsent || lastFour != null) {
      map['last_four'] = Variable<String>(lastFour);
    }
    map['limit_minor'] = Variable<int>(limitMinor);
    map['outstanding_minor'] = Variable<int>(outstandingMinor);
    if (!nullToAbsent || paymentDueAt != null) {
      map['payment_due_at'] = Variable<DateTime>(paymentDueAt);
    }
    map['color_hex'] = Variable<String>(colorHex);
    map['card_network'] = Variable<String>(cardNetwork);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  CardsCompanion toCompanion(bool nullToAbsent) {
    return CardsCompanion(
      id: Value(id),
      profileId: Value(profileId),
      name: Value(name),
      kind: Value(kind),
      lastFour: lastFour == null && nullToAbsent
          ? const Value.absent()
          : Value(lastFour),
      limitMinor: Value(limitMinor),
      outstandingMinor: Value(outstandingMinor),
      paymentDueAt: paymentDueAt == null && nullToAbsent
          ? const Value.absent()
          : Value(paymentDueAt),
      colorHex: Value(colorHex),
      cardNetwork: Value(cardNetwork),
      createdAt: Value(createdAt),
    );
  }

  factory Card.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Card(
      id: serializer.fromJson<String>(json['id']),
      profileId: serializer.fromJson<String>(json['profileId']),
      name: serializer.fromJson<String>(json['name']),
      kind: serializer.fromJson<String>(json['kind']),
      lastFour: serializer.fromJson<String?>(json['lastFour']),
      limitMinor: serializer.fromJson<int>(json['limitMinor']),
      outstandingMinor: serializer.fromJson<int>(json['outstandingMinor']),
      paymentDueAt: serializer.fromJson<DateTime?>(json['paymentDueAt']),
      colorHex: serializer.fromJson<String>(json['colorHex']),
      cardNetwork: serializer.fromJson<String>(json['cardNetwork']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'profileId': serializer.toJson<String>(profileId),
      'name': serializer.toJson<String>(name),
      'kind': serializer.toJson<String>(kind),
      'lastFour': serializer.toJson<String?>(lastFour),
      'limitMinor': serializer.toJson<int>(limitMinor),
      'outstandingMinor': serializer.toJson<int>(outstandingMinor),
      'paymentDueAt': serializer.toJson<DateTime?>(paymentDueAt),
      'colorHex': serializer.toJson<String>(colorHex),
      'cardNetwork': serializer.toJson<String>(cardNetwork),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  Card copyWith({
    String? id,
    String? profileId,
    String? name,
    String? kind,
    Value<String?> lastFour = const Value.absent(),
    int? limitMinor,
    int? outstandingMinor,
    Value<DateTime?> paymentDueAt = const Value.absent(),
    String? colorHex,
    String? cardNetwork,
    DateTime? createdAt,
  }) => Card(
    id: id ?? this.id,
    profileId: profileId ?? this.profileId,
    name: name ?? this.name,
    kind: kind ?? this.kind,
    lastFour: lastFour.present ? lastFour.value : this.lastFour,
    limitMinor: limitMinor ?? this.limitMinor,
    outstandingMinor: outstandingMinor ?? this.outstandingMinor,
    paymentDueAt: paymentDueAt.present ? paymentDueAt.value : this.paymentDueAt,
    colorHex: colorHex ?? this.colorHex,
    cardNetwork: cardNetwork ?? this.cardNetwork,
    createdAt: createdAt ?? this.createdAt,
  );
  Card copyWithCompanion(CardsCompanion data) {
    return Card(
      id: data.id.present ? data.id.value : this.id,
      profileId: data.profileId.present ? data.profileId.value : this.profileId,
      name: data.name.present ? data.name.value : this.name,
      kind: data.kind.present ? data.kind.value : this.kind,
      lastFour: data.lastFour.present ? data.lastFour.value : this.lastFour,
      limitMinor: data.limitMinor.present
          ? data.limitMinor.value
          : this.limitMinor,
      outstandingMinor: data.outstandingMinor.present
          ? data.outstandingMinor.value
          : this.outstandingMinor,
      paymentDueAt: data.paymentDueAt.present
          ? data.paymentDueAt.value
          : this.paymentDueAt,
      colorHex: data.colorHex.present ? data.colorHex.value : this.colorHex,
      cardNetwork: data.cardNetwork.present
          ? data.cardNetwork.value
          : this.cardNetwork,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Card(')
          ..write('id: $id, ')
          ..write('profileId: $profileId, ')
          ..write('name: $name, ')
          ..write('kind: $kind, ')
          ..write('lastFour: $lastFour, ')
          ..write('limitMinor: $limitMinor, ')
          ..write('outstandingMinor: $outstandingMinor, ')
          ..write('paymentDueAt: $paymentDueAt, ')
          ..write('colorHex: $colorHex, ')
          ..write('cardNetwork: $cardNetwork, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    profileId,
    name,
    kind,
    lastFour,
    limitMinor,
    outstandingMinor,
    paymentDueAt,
    colorHex,
    cardNetwork,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Card &&
          other.id == this.id &&
          other.profileId == this.profileId &&
          other.name == this.name &&
          other.kind == this.kind &&
          other.lastFour == this.lastFour &&
          other.limitMinor == this.limitMinor &&
          other.outstandingMinor == this.outstandingMinor &&
          other.paymentDueAt == this.paymentDueAt &&
          other.colorHex == this.colorHex &&
          other.cardNetwork == this.cardNetwork &&
          other.createdAt == this.createdAt);
}

class CardsCompanion extends UpdateCompanion<Card> {
  final Value<String> id;
  final Value<String> profileId;
  final Value<String> name;
  final Value<String> kind;
  final Value<String?> lastFour;
  final Value<int> limitMinor;
  final Value<int> outstandingMinor;
  final Value<DateTime?> paymentDueAt;
  final Value<String> colorHex;
  final Value<String> cardNetwork;
  final Value<DateTime> createdAt;
  final Value<int> rowid;
  const CardsCompanion({
    this.id = const Value.absent(),
    this.profileId = const Value.absent(),
    this.name = const Value.absent(),
    this.kind = const Value.absent(),
    this.lastFour = const Value.absent(),
    this.limitMinor = const Value.absent(),
    this.outstandingMinor = const Value.absent(),
    this.paymentDueAt = const Value.absent(),
    this.colorHex = const Value.absent(),
    this.cardNetwork = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CardsCompanion.insert({
    required String id,
    required String profileId,
    required String name,
    required String kind,
    this.lastFour = const Value.absent(),
    this.limitMinor = const Value.absent(),
    this.outstandingMinor = const Value.absent(),
    this.paymentDueAt = const Value.absent(),
    this.colorHex = const Value.absent(),
    this.cardNetwork = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       profileId = Value(profileId),
       name = Value(name),
       kind = Value(kind);
  static Insertable<Card> custom({
    Expression<String>? id,
    Expression<String>? profileId,
    Expression<String>? name,
    Expression<String>? kind,
    Expression<String>? lastFour,
    Expression<int>? limitMinor,
    Expression<int>? outstandingMinor,
    Expression<DateTime>? paymentDueAt,
    Expression<String>? colorHex,
    Expression<String>? cardNetwork,
    Expression<DateTime>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (profileId != null) 'profile_id': profileId,
      if (name != null) 'name': name,
      if (kind != null) 'kind': kind,
      if (lastFour != null) 'last_four': lastFour,
      if (limitMinor != null) 'limit_minor': limitMinor,
      if (outstandingMinor != null) 'outstanding_minor': outstandingMinor,
      if (paymentDueAt != null) 'payment_due_at': paymentDueAt,
      if (colorHex != null) 'color_hex': colorHex,
      if (cardNetwork != null) 'card_network': cardNetwork,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CardsCompanion copyWith({
    Value<String>? id,
    Value<String>? profileId,
    Value<String>? name,
    Value<String>? kind,
    Value<String?>? lastFour,
    Value<int>? limitMinor,
    Value<int>? outstandingMinor,
    Value<DateTime?>? paymentDueAt,
    Value<String>? colorHex,
    Value<String>? cardNetwork,
    Value<DateTime>? createdAt,
    Value<int>? rowid,
  }) {
    return CardsCompanion(
      id: id ?? this.id,
      profileId: profileId ?? this.profileId,
      name: name ?? this.name,
      kind: kind ?? this.kind,
      lastFour: lastFour ?? this.lastFour,
      limitMinor: limitMinor ?? this.limitMinor,
      outstandingMinor: outstandingMinor ?? this.outstandingMinor,
      paymentDueAt: paymentDueAt ?? this.paymentDueAt,
      colorHex: colorHex ?? this.colorHex,
      cardNetwork: cardNetwork ?? this.cardNetwork,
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
    if (profileId.present) {
      map['profile_id'] = Variable<String>(profileId.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (lastFour.present) {
      map['last_four'] = Variable<String>(lastFour.value);
    }
    if (limitMinor.present) {
      map['limit_minor'] = Variable<int>(limitMinor.value);
    }
    if (outstandingMinor.present) {
      map['outstanding_minor'] = Variable<int>(outstandingMinor.value);
    }
    if (paymentDueAt.present) {
      map['payment_due_at'] = Variable<DateTime>(paymentDueAt.value);
    }
    if (colorHex.present) {
      map['color_hex'] = Variable<String>(colorHex.value);
    }
    if (cardNetwork.present) {
      map['card_network'] = Variable<String>(cardNetwork.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CardsCompanion(')
          ..write('id: $id, ')
          ..write('profileId: $profileId, ')
          ..write('name: $name, ')
          ..write('kind: $kind, ')
          ..write('lastFour: $lastFour, ')
          ..write('limitMinor: $limitMinor, ')
          ..write('outstandingMinor: $outstandingMinor, ')
          ..write('paymentDueAt: $paymentDueAt, ')
          ..write('colorHex: $colorHex, ')
          ..write('cardNetwork: $cardNetwork, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $TransactionsTable extends Transactions
    with TableInfo<$TransactionsTable, Transaction> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TransactionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _profileIdMeta = const VerificationMeta(
    'profileId',
  );
  @override
  late final GeneratedColumn<String> profileId = GeneratedColumn<String>(
    'profile_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES profiles (id)',
    ),
  );
  static const VerificationMeta _accountIdMeta = const VerificationMeta(
    'accountId',
  );
  @override
  late final GeneratedColumn<String> accountId = GeneratedColumn<String>(
    'account_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES accounts (id)',
    ),
  );
  static const VerificationMeta _destinationAccountIdMeta =
      const VerificationMeta('destinationAccountId');
  @override
  late final GeneratedColumn<String> destinationAccountId =
      GeneratedColumn<String>(
        'destination_account_id',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultConstraints: GeneratedColumn.constraintIsAlways(
          'REFERENCES accounts (id)',
        ),
      );
  static const VerificationMeta _typeMeta = const VerificationMeta('type');
  @override
  late final GeneratedColumn<String> type = GeneratedColumn<String>(
    'type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _amountMinorMeta = const VerificationMeta(
    'amountMinor',
  );
  @override
  late final GeneratedColumn<int> amountMinor = GeneratedColumn<int>(
    'amount_minor',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _categoryMeta = const VerificationMeta(
    'category',
  );
  @override
  late final GeneratedColumn<String> category = GeneratedColumn<String>(
    'category',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _subcategoryMeta = const VerificationMeta(
    'subcategory',
  );
  @override
  late final GeneratedColumn<String> subcategory = GeneratedColumn<String>(
    'subcategory',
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
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
    'notes',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _merchantMeta = const VerificationMeta(
    'merchant',
  );
  @override
  late final GeneratedColumn<String> merchant = GeneratedColumn<String>(
    'merchant',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sourceMeta = const VerificationMeta('source');
  @override
  late final GeneratedColumn<String> source = GeneratedColumn<String>(
    'source',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('manual'),
  );
  static const VerificationMeta _reviewStatusMeta = const VerificationMeta(
    'reviewStatus',
  );
  @override
  late final GeneratedColumn<String> reviewStatus = GeneratedColumn<String>(
    'review_status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('confirmed'),
  );
  static const VerificationMeta _paymentRefMeta = const VerificationMeta(
    'paymentRef',
  );
  @override
  late final GeneratedColumn<String> paymentRef = GeneratedColumn<String>(
    'payment_ref',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _isDuplicateCandidateMeta =
      const VerificationMeta('isDuplicateCandidate');
  @override
  late final GeneratedColumn<bool> isDuplicateCandidate = GeneratedColumn<bool>(
    'is_duplicate_candidate',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_duplicate_candidate" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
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
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    profileId,
    accountId,
    destinationAccountId,
    type,
    amountMinor,
    category,
    subcategory,
    occurredAt,
    notes,
    merchant,
    source,
    reviewStatus,
    paymentRef,
    isDuplicateCandidate,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'transactions';
  @override
  VerificationContext validateIntegrity(
    Insertable<Transaction> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('profile_id')) {
      context.handle(
        _profileIdMeta,
        profileId.isAcceptableOrUnknown(data['profile_id']!, _profileIdMeta),
      );
    } else if (isInserting) {
      context.missing(_profileIdMeta);
    }
    if (data.containsKey('account_id')) {
      context.handle(
        _accountIdMeta,
        accountId.isAcceptableOrUnknown(data['account_id']!, _accountIdMeta),
      );
    } else if (isInserting) {
      context.missing(_accountIdMeta);
    }
    if (data.containsKey('destination_account_id')) {
      context.handle(
        _destinationAccountIdMeta,
        destinationAccountId.isAcceptableOrUnknown(
          data['destination_account_id']!,
          _destinationAccountIdMeta,
        ),
      );
    }
    if (data.containsKey('type')) {
      context.handle(
        _typeMeta,
        type.isAcceptableOrUnknown(data['type']!, _typeMeta),
      );
    } else if (isInserting) {
      context.missing(_typeMeta);
    }
    if (data.containsKey('amount_minor')) {
      context.handle(
        _amountMinorMeta,
        amountMinor.isAcceptableOrUnknown(
          data['amount_minor']!,
          _amountMinorMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_amountMinorMeta);
    }
    if (data.containsKey('category')) {
      context.handle(
        _categoryMeta,
        category.isAcceptableOrUnknown(data['category']!, _categoryMeta),
      );
    } else if (isInserting) {
      context.missing(_categoryMeta);
    }
    if (data.containsKey('subcategory')) {
      context.handle(
        _subcategoryMeta,
        subcategory.isAcceptableOrUnknown(
          data['subcategory']!,
          _subcategoryMeta,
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
    if (data.containsKey('notes')) {
      context.handle(
        _notesMeta,
        notes.isAcceptableOrUnknown(data['notes']!, _notesMeta),
      );
    }
    if (data.containsKey('merchant')) {
      context.handle(
        _merchantMeta,
        merchant.isAcceptableOrUnknown(data['merchant']!, _merchantMeta),
      );
    }
    if (data.containsKey('source')) {
      context.handle(
        _sourceMeta,
        source.isAcceptableOrUnknown(data['source']!, _sourceMeta),
      );
    }
    if (data.containsKey('review_status')) {
      context.handle(
        _reviewStatusMeta,
        reviewStatus.isAcceptableOrUnknown(
          data['review_status']!,
          _reviewStatusMeta,
        ),
      );
    }
    if (data.containsKey('payment_ref')) {
      context.handle(
        _paymentRefMeta,
        paymentRef.isAcceptableOrUnknown(data['payment_ref']!, _paymentRefMeta),
      );
    }
    if (data.containsKey('is_duplicate_candidate')) {
      context.handle(
        _isDuplicateCandidateMeta,
        isDuplicateCandidate.isAcceptableOrUnknown(
          data['is_duplicate_candidate']!,
          _isDuplicateCandidateMeta,
        ),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Transaction map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Transaction(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      profileId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}profile_id'],
      )!,
      accountId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}account_id'],
      )!,
      destinationAccountId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}destination_account_id'],
      ),
      type: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}type'],
      )!,
      amountMinor: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}amount_minor'],
      )!,
      category: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}category'],
      )!,
      subcategory: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}subcategory'],
      ),
      occurredAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}occurred_at'],
      )!,
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      ),
      merchant: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}merchant'],
      ),
      source: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source'],
      )!,
      reviewStatus: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}review_status'],
      )!,
      paymentRef: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}payment_ref'],
      ),
      isDuplicateCandidate: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_duplicate_candidate'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $TransactionsTable createAlias(String alias) {
    return $TransactionsTable(attachedDatabase, alias);
  }
}

class Transaction extends DataClass implements Insertable<Transaction> {
  final String id;
  final String profileId;
  final String accountId;
  final String? destinationAccountId;
  final String type;
  final int amountMinor;
  final String category;
  final String? subcategory;
  final DateTime occurredAt;
  final String? notes;
  final String? merchant;
  final String source;
  final String reviewStatus;
  final String? paymentRef;
  final bool isDuplicateCandidate;
  final DateTime createdAt;
  const Transaction({
    required this.id,
    required this.profileId,
    required this.accountId,
    this.destinationAccountId,
    required this.type,
    required this.amountMinor,
    required this.category,
    this.subcategory,
    required this.occurredAt,
    this.notes,
    this.merchant,
    required this.source,
    required this.reviewStatus,
    this.paymentRef,
    required this.isDuplicateCandidate,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['profile_id'] = Variable<String>(profileId);
    map['account_id'] = Variable<String>(accountId);
    if (!nullToAbsent || destinationAccountId != null) {
      map['destination_account_id'] = Variable<String>(destinationAccountId);
    }
    map['type'] = Variable<String>(type);
    map['amount_minor'] = Variable<int>(amountMinor);
    map['category'] = Variable<String>(category);
    if (!nullToAbsent || subcategory != null) {
      map['subcategory'] = Variable<String>(subcategory);
    }
    map['occurred_at'] = Variable<DateTime>(occurredAt);
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    if (!nullToAbsent || merchant != null) {
      map['merchant'] = Variable<String>(merchant);
    }
    map['source'] = Variable<String>(source);
    map['review_status'] = Variable<String>(reviewStatus);
    if (!nullToAbsent || paymentRef != null) {
      map['payment_ref'] = Variable<String>(paymentRef);
    }
    map['is_duplicate_candidate'] = Variable<bool>(isDuplicateCandidate);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  TransactionsCompanion toCompanion(bool nullToAbsent) {
    return TransactionsCompanion(
      id: Value(id),
      profileId: Value(profileId),
      accountId: Value(accountId),
      destinationAccountId: destinationAccountId == null && nullToAbsent
          ? const Value.absent()
          : Value(destinationAccountId),
      type: Value(type),
      amountMinor: Value(amountMinor),
      category: Value(category),
      subcategory: subcategory == null && nullToAbsent
          ? const Value.absent()
          : Value(subcategory),
      occurredAt: Value(occurredAt),
      notes: notes == null && nullToAbsent
          ? const Value.absent()
          : Value(notes),
      merchant: merchant == null && nullToAbsent
          ? const Value.absent()
          : Value(merchant),
      source: Value(source),
      reviewStatus: Value(reviewStatus),
      paymentRef: paymentRef == null && nullToAbsent
          ? const Value.absent()
          : Value(paymentRef),
      isDuplicateCandidate: Value(isDuplicateCandidate),
      createdAt: Value(createdAt),
    );
  }

  factory Transaction.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Transaction(
      id: serializer.fromJson<String>(json['id']),
      profileId: serializer.fromJson<String>(json['profileId']),
      accountId: serializer.fromJson<String>(json['accountId']),
      destinationAccountId: serializer.fromJson<String?>(
        json['destinationAccountId'],
      ),
      type: serializer.fromJson<String>(json['type']),
      amountMinor: serializer.fromJson<int>(json['amountMinor']),
      category: serializer.fromJson<String>(json['category']),
      subcategory: serializer.fromJson<String?>(json['subcategory']),
      occurredAt: serializer.fromJson<DateTime>(json['occurredAt']),
      notes: serializer.fromJson<String?>(json['notes']),
      merchant: serializer.fromJson<String?>(json['merchant']),
      source: serializer.fromJson<String>(json['source']),
      reviewStatus: serializer.fromJson<String>(json['reviewStatus']),
      paymentRef: serializer.fromJson<String?>(json['paymentRef']),
      isDuplicateCandidate: serializer.fromJson<bool>(
        json['isDuplicateCandidate'],
      ),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'profileId': serializer.toJson<String>(profileId),
      'accountId': serializer.toJson<String>(accountId),
      'destinationAccountId': serializer.toJson<String?>(destinationAccountId),
      'type': serializer.toJson<String>(type),
      'amountMinor': serializer.toJson<int>(amountMinor),
      'category': serializer.toJson<String>(category),
      'subcategory': serializer.toJson<String?>(subcategory),
      'occurredAt': serializer.toJson<DateTime>(occurredAt),
      'notes': serializer.toJson<String?>(notes),
      'merchant': serializer.toJson<String?>(merchant),
      'source': serializer.toJson<String>(source),
      'reviewStatus': serializer.toJson<String>(reviewStatus),
      'paymentRef': serializer.toJson<String?>(paymentRef),
      'isDuplicateCandidate': serializer.toJson<bool>(isDuplicateCandidate),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  Transaction copyWith({
    String? id,
    String? profileId,
    String? accountId,
    Value<String?> destinationAccountId = const Value.absent(),
    String? type,
    int? amountMinor,
    String? category,
    Value<String?> subcategory = const Value.absent(),
    DateTime? occurredAt,
    Value<String?> notes = const Value.absent(),
    Value<String?> merchant = const Value.absent(),
    String? source,
    String? reviewStatus,
    Value<String?> paymentRef = const Value.absent(),
    bool? isDuplicateCandidate,
    DateTime? createdAt,
  }) => Transaction(
    id: id ?? this.id,
    profileId: profileId ?? this.profileId,
    accountId: accountId ?? this.accountId,
    destinationAccountId: destinationAccountId.present
        ? destinationAccountId.value
        : this.destinationAccountId,
    type: type ?? this.type,
    amountMinor: amountMinor ?? this.amountMinor,
    category: category ?? this.category,
    subcategory: subcategory.present ? subcategory.value : this.subcategory,
    occurredAt: occurredAt ?? this.occurredAt,
    notes: notes.present ? notes.value : this.notes,
    merchant: merchant.present ? merchant.value : this.merchant,
    source: source ?? this.source,
    reviewStatus: reviewStatus ?? this.reviewStatus,
    paymentRef: paymentRef.present ? paymentRef.value : this.paymentRef,
    isDuplicateCandidate: isDuplicateCandidate ?? this.isDuplicateCandidate,
    createdAt: createdAt ?? this.createdAt,
  );
  Transaction copyWithCompanion(TransactionsCompanion data) {
    return Transaction(
      id: data.id.present ? data.id.value : this.id,
      profileId: data.profileId.present ? data.profileId.value : this.profileId,
      accountId: data.accountId.present ? data.accountId.value : this.accountId,
      destinationAccountId: data.destinationAccountId.present
          ? data.destinationAccountId.value
          : this.destinationAccountId,
      type: data.type.present ? data.type.value : this.type,
      amountMinor: data.amountMinor.present
          ? data.amountMinor.value
          : this.amountMinor,
      category: data.category.present ? data.category.value : this.category,
      subcategory: data.subcategory.present
          ? data.subcategory.value
          : this.subcategory,
      occurredAt: data.occurredAt.present
          ? data.occurredAt.value
          : this.occurredAt,
      notes: data.notes.present ? data.notes.value : this.notes,
      merchant: data.merchant.present ? data.merchant.value : this.merchant,
      source: data.source.present ? data.source.value : this.source,
      reviewStatus: data.reviewStatus.present
          ? data.reviewStatus.value
          : this.reviewStatus,
      paymentRef: data.paymentRef.present
          ? data.paymentRef.value
          : this.paymentRef,
      isDuplicateCandidate: data.isDuplicateCandidate.present
          ? data.isDuplicateCandidate.value
          : this.isDuplicateCandidate,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Transaction(')
          ..write('id: $id, ')
          ..write('profileId: $profileId, ')
          ..write('accountId: $accountId, ')
          ..write('destinationAccountId: $destinationAccountId, ')
          ..write('type: $type, ')
          ..write('amountMinor: $amountMinor, ')
          ..write('category: $category, ')
          ..write('subcategory: $subcategory, ')
          ..write('occurredAt: $occurredAt, ')
          ..write('notes: $notes, ')
          ..write('merchant: $merchant, ')
          ..write('source: $source, ')
          ..write('reviewStatus: $reviewStatus, ')
          ..write('paymentRef: $paymentRef, ')
          ..write('isDuplicateCandidate: $isDuplicateCandidate, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    profileId,
    accountId,
    destinationAccountId,
    type,
    amountMinor,
    category,
    subcategory,
    occurredAt,
    notes,
    merchant,
    source,
    reviewStatus,
    paymentRef,
    isDuplicateCandidate,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Transaction &&
          other.id == this.id &&
          other.profileId == this.profileId &&
          other.accountId == this.accountId &&
          other.destinationAccountId == this.destinationAccountId &&
          other.type == this.type &&
          other.amountMinor == this.amountMinor &&
          other.category == this.category &&
          other.subcategory == this.subcategory &&
          other.occurredAt == this.occurredAt &&
          other.notes == this.notes &&
          other.merchant == this.merchant &&
          other.source == this.source &&
          other.reviewStatus == this.reviewStatus &&
          other.paymentRef == this.paymentRef &&
          other.isDuplicateCandidate == this.isDuplicateCandidate &&
          other.createdAt == this.createdAt);
}

class TransactionsCompanion extends UpdateCompanion<Transaction> {
  final Value<String> id;
  final Value<String> profileId;
  final Value<String> accountId;
  final Value<String?> destinationAccountId;
  final Value<String> type;
  final Value<int> amountMinor;
  final Value<String> category;
  final Value<String?> subcategory;
  final Value<DateTime> occurredAt;
  final Value<String?> notes;
  final Value<String?> merchant;
  final Value<String> source;
  final Value<String> reviewStatus;
  final Value<String?> paymentRef;
  final Value<bool> isDuplicateCandidate;
  final Value<DateTime> createdAt;
  final Value<int> rowid;
  const TransactionsCompanion({
    this.id = const Value.absent(),
    this.profileId = const Value.absent(),
    this.accountId = const Value.absent(),
    this.destinationAccountId = const Value.absent(),
    this.type = const Value.absent(),
    this.amountMinor = const Value.absent(),
    this.category = const Value.absent(),
    this.subcategory = const Value.absent(),
    this.occurredAt = const Value.absent(),
    this.notes = const Value.absent(),
    this.merchant = const Value.absent(),
    this.source = const Value.absent(),
    this.reviewStatus = const Value.absent(),
    this.paymentRef = const Value.absent(),
    this.isDuplicateCandidate = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  TransactionsCompanion.insert({
    required String id,
    required String profileId,
    required String accountId,
    this.destinationAccountId = const Value.absent(),
    required String type,
    required int amountMinor,
    required String category,
    this.subcategory = const Value.absent(),
    required DateTime occurredAt,
    this.notes = const Value.absent(),
    this.merchant = const Value.absent(),
    this.source = const Value.absent(),
    this.reviewStatus = const Value.absent(),
    this.paymentRef = const Value.absent(),
    this.isDuplicateCandidate = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       profileId = Value(profileId),
       accountId = Value(accountId),
       type = Value(type),
       amountMinor = Value(amountMinor),
       category = Value(category),
       occurredAt = Value(occurredAt);
  static Insertable<Transaction> custom({
    Expression<String>? id,
    Expression<String>? profileId,
    Expression<String>? accountId,
    Expression<String>? destinationAccountId,
    Expression<String>? type,
    Expression<int>? amountMinor,
    Expression<String>? category,
    Expression<String>? subcategory,
    Expression<DateTime>? occurredAt,
    Expression<String>? notes,
    Expression<String>? merchant,
    Expression<String>? source,
    Expression<String>? reviewStatus,
    Expression<String>? paymentRef,
    Expression<bool>? isDuplicateCandidate,
    Expression<DateTime>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (profileId != null) 'profile_id': profileId,
      if (accountId != null) 'account_id': accountId,
      if (destinationAccountId != null)
        'destination_account_id': destinationAccountId,
      if (type != null) 'type': type,
      if (amountMinor != null) 'amount_minor': amountMinor,
      if (category != null) 'category': category,
      if (subcategory != null) 'subcategory': subcategory,
      if (occurredAt != null) 'occurred_at': occurredAt,
      if (notes != null) 'notes': notes,
      if (merchant != null) 'merchant': merchant,
      if (source != null) 'source': source,
      if (reviewStatus != null) 'review_status': reviewStatus,
      if (paymentRef != null) 'payment_ref': paymentRef,
      if (isDuplicateCandidate != null)
        'is_duplicate_candidate': isDuplicateCandidate,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  TransactionsCompanion copyWith({
    Value<String>? id,
    Value<String>? profileId,
    Value<String>? accountId,
    Value<String?>? destinationAccountId,
    Value<String>? type,
    Value<int>? amountMinor,
    Value<String>? category,
    Value<String?>? subcategory,
    Value<DateTime>? occurredAt,
    Value<String?>? notes,
    Value<String?>? merchant,
    Value<String>? source,
    Value<String>? reviewStatus,
    Value<String?>? paymentRef,
    Value<bool>? isDuplicateCandidate,
    Value<DateTime>? createdAt,
    Value<int>? rowid,
  }) {
    return TransactionsCompanion(
      id: id ?? this.id,
      profileId: profileId ?? this.profileId,
      accountId: accountId ?? this.accountId,
      destinationAccountId: destinationAccountId ?? this.destinationAccountId,
      type: type ?? this.type,
      amountMinor: amountMinor ?? this.amountMinor,
      category: category ?? this.category,
      subcategory: subcategory ?? this.subcategory,
      occurredAt: occurredAt ?? this.occurredAt,
      notes: notes ?? this.notes,
      merchant: merchant ?? this.merchant,
      source: source ?? this.source,
      reviewStatus: reviewStatus ?? this.reviewStatus,
      paymentRef: paymentRef ?? this.paymentRef,
      isDuplicateCandidate: isDuplicateCandidate ?? this.isDuplicateCandidate,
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
    if (profileId.present) {
      map['profile_id'] = Variable<String>(profileId.value);
    }
    if (accountId.present) {
      map['account_id'] = Variable<String>(accountId.value);
    }
    if (destinationAccountId.present) {
      map['destination_account_id'] = Variable<String>(
        destinationAccountId.value,
      );
    }
    if (type.present) {
      map['type'] = Variable<String>(type.value);
    }
    if (amountMinor.present) {
      map['amount_minor'] = Variable<int>(amountMinor.value);
    }
    if (category.present) {
      map['category'] = Variable<String>(category.value);
    }
    if (subcategory.present) {
      map['subcategory'] = Variable<String>(subcategory.value);
    }
    if (occurredAt.present) {
      map['occurred_at'] = Variable<DateTime>(occurredAt.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (merchant.present) {
      map['merchant'] = Variable<String>(merchant.value);
    }
    if (source.present) {
      map['source'] = Variable<String>(source.value);
    }
    if (reviewStatus.present) {
      map['review_status'] = Variable<String>(reviewStatus.value);
    }
    if (paymentRef.present) {
      map['payment_ref'] = Variable<String>(paymentRef.value);
    }
    if (isDuplicateCandidate.present) {
      map['is_duplicate_candidate'] = Variable<bool>(
        isDuplicateCandidate.value,
      );
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TransactionsCompanion(')
          ..write('id: $id, ')
          ..write('profileId: $profileId, ')
          ..write('accountId: $accountId, ')
          ..write('destinationAccountId: $destinationAccountId, ')
          ..write('type: $type, ')
          ..write('amountMinor: $amountMinor, ')
          ..write('category: $category, ')
          ..write('subcategory: $subcategory, ')
          ..write('occurredAt: $occurredAt, ')
          ..write('notes: $notes, ')
          ..write('merchant: $merchant, ')
          ..write('source: $source, ')
          ..write('reviewStatus: $reviewStatus, ')
          ..write('paymentRef: $paymentRef, ')
          ..write('isDuplicateCandidate: $isDuplicateCandidate, ')
          ..write('createdAt: $createdAt, ')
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
  static const VerificationMeta _profileIdMeta = const VerificationMeta(
    'profileId',
  );
  @override
  late final GeneratedColumn<String> profileId = GeneratedColumn<String>(
    'profile_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES profiles (id)',
    ),
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('Freedom Plan'),
  );
  static const VerificationMeta _currentAgeMeta = const VerificationMeta(
    'currentAge',
  );
  @override
  late final GeneratedColumn<int> currentAge = GeneratedColumn<int>(
    'current_age',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(30),
  );
  static const VerificationMeta _retirementAgeMeta = const VerificationMeta(
    'retirementAge',
  );
  @override
  late final GeneratedColumn<int> retirementAge = GeneratedColumn<int>(
    'retirement_age',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(50),
  );
  static const VerificationMeta _currentInvestmentMinorMeta =
      const VerificationMeta('currentInvestmentMinor');
  @override
  late final GeneratedColumn<int> currentInvestmentMinor = GeneratedColumn<int>(
    'current_investment_minor',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _monthlyInvestmentMinorMeta =
      const VerificationMeta('monthlyInvestmentMinor');
  @override
  late final GeneratedColumn<int> monthlyInvestmentMinor = GeneratedColumn<int>(
    'monthly_investment_minor',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _monthlyExpenseMinorMeta =
      const VerificationMeta('monthlyExpenseMinor');
  @override
  late final GeneratedColumn<int> monthlyExpenseMinor = GeneratedColumn<int>(
    'monthly_expense_minor',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _annualReturnRateMeta = const VerificationMeta(
    'annualReturnRate',
  );
  @override
  late final GeneratedColumn<double> annualReturnRate = GeneratedColumn<double>(
    'annual_return_rate',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(12.0),
  );
  static const VerificationMeta _inflationRateMeta = const VerificationMeta(
    'inflationRate',
  );
  @override
  late final GeneratedColumn<double> inflationRate = GeneratedColumn<double>(
    'inflation_rate',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(6.0),
  );
  static const VerificationMeta _withdrawalRateMeta = const VerificationMeta(
    'withdrawalRate',
  );
  @override
  late final GeneratedColumn<double> withdrawalRate = GeneratedColumn<double>(
    'withdrawal_rate',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(4.0),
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
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    profileId,
    name,
    currentAge,
    retirementAge,
    currentInvestmentMinor,
    monthlyInvestmentMinor,
    monthlyExpenseMinor,
    annualReturnRate,
    inflationRate,
    withdrawalRate,
    createdAt,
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
    if (data.containsKey('profile_id')) {
      context.handle(
        _profileIdMeta,
        profileId.isAcceptableOrUnknown(data['profile_id']!, _profileIdMeta),
      );
    } else if (isInserting) {
      context.missing(_profileIdMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    }
    if (data.containsKey('current_age')) {
      context.handle(
        _currentAgeMeta,
        currentAge.isAcceptableOrUnknown(data['current_age']!, _currentAgeMeta),
      );
    }
    if (data.containsKey('retirement_age')) {
      context.handle(
        _retirementAgeMeta,
        retirementAge.isAcceptableOrUnknown(
          data['retirement_age']!,
          _retirementAgeMeta,
        ),
      );
    }
    if (data.containsKey('current_investment_minor')) {
      context.handle(
        _currentInvestmentMinorMeta,
        currentInvestmentMinor.isAcceptableOrUnknown(
          data['current_investment_minor']!,
          _currentInvestmentMinorMeta,
        ),
      );
    }
    if (data.containsKey('monthly_investment_minor')) {
      context.handle(
        _monthlyInvestmentMinorMeta,
        monthlyInvestmentMinor.isAcceptableOrUnknown(
          data['monthly_investment_minor']!,
          _monthlyInvestmentMinorMeta,
        ),
      );
    }
    if (data.containsKey('monthly_expense_minor')) {
      context.handle(
        _monthlyExpenseMinorMeta,
        monthlyExpenseMinor.isAcceptableOrUnknown(
          data['monthly_expense_minor']!,
          _monthlyExpenseMinorMeta,
        ),
      );
    }
    if (data.containsKey('annual_return_rate')) {
      context.handle(
        _annualReturnRateMeta,
        annualReturnRate.isAcceptableOrUnknown(
          data['annual_return_rate']!,
          _annualReturnRateMeta,
        ),
      );
    }
    if (data.containsKey('inflation_rate')) {
      context.handle(
        _inflationRateMeta,
        inflationRate.isAcceptableOrUnknown(
          data['inflation_rate']!,
          _inflationRateMeta,
        ),
      );
    }
    if (data.containsKey('withdrawal_rate')) {
      context.handle(
        _withdrawalRateMeta,
        withdrawalRate.isAcceptableOrUnknown(
          data['withdrawal_rate']!,
          _withdrawalRateMeta,
        ),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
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
      profileId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}profile_id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      currentAge: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}current_age'],
      )!,
      retirementAge: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}retirement_age'],
      )!,
      currentInvestmentMinor: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}current_investment_minor'],
      )!,
      monthlyInvestmentMinor: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}monthly_investment_minor'],
      )!,
      monthlyExpenseMinor: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}monthly_expense_minor'],
      )!,
      annualReturnRate: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}annual_return_rate'],
      )!,
      inflationRate: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}inflation_rate'],
      )!,
      withdrawalRate: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}withdrawal_rate'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $PlansTable createAlias(String alias) {
    return $PlansTable(attachedDatabase, alias);
  }
}

class Plan extends DataClass implements Insertable<Plan> {
  final String id;
  final String profileId;
  final String name;
  final int currentAge;
  final int retirementAge;
  final int currentInvestmentMinor;
  final int monthlyInvestmentMinor;
  final int monthlyExpenseMinor;
  final double annualReturnRate;
  final double inflationRate;
  final double withdrawalRate;
  final DateTime createdAt;
  const Plan({
    required this.id,
    required this.profileId,
    required this.name,
    required this.currentAge,
    required this.retirementAge,
    required this.currentInvestmentMinor,
    required this.monthlyInvestmentMinor,
    required this.monthlyExpenseMinor,
    required this.annualReturnRate,
    required this.inflationRate,
    required this.withdrawalRate,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['profile_id'] = Variable<String>(profileId);
    map['name'] = Variable<String>(name);
    map['current_age'] = Variable<int>(currentAge);
    map['retirement_age'] = Variable<int>(retirementAge);
    map['current_investment_minor'] = Variable<int>(currentInvestmentMinor);
    map['monthly_investment_minor'] = Variable<int>(monthlyInvestmentMinor);
    map['monthly_expense_minor'] = Variable<int>(monthlyExpenseMinor);
    map['annual_return_rate'] = Variable<double>(annualReturnRate);
    map['inflation_rate'] = Variable<double>(inflationRate);
    map['withdrawal_rate'] = Variable<double>(withdrawalRate);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  PlansCompanion toCompanion(bool nullToAbsent) {
    return PlansCompanion(
      id: Value(id),
      profileId: Value(profileId),
      name: Value(name),
      currentAge: Value(currentAge),
      retirementAge: Value(retirementAge),
      currentInvestmentMinor: Value(currentInvestmentMinor),
      monthlyInvestmentMinor: Value(monthlyInvestmentMinor),
      monthlyExpenseMinor: Value(monthlyExpenseMinor),
      annualReturnRate: Value(annualReturnRate),
      inflationRate: Value(inflationRate),
      withdrawalRate: Value(withdrawalRate),
      createdAt: Value(createdAt),
    );
  }

  factory Plan.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Plan(
      id: serializer.fromJson<String>(json['id']),
      profileId: serializer.fromJson<String>(json['profileId']),
      name: serializer.fromJson<String>(json['name']),
      currentAge: serializer.fromJson<int>(json['currentAge']),
      retirementAge: serializer.fromJson<int>(json['retirementAge']),
      currentInvestmentMinor: serializer.fromJson<int>(
        json['currentInvestmentMinor'],
      ),
      monthlyInvestmentMinor: serializer.fromJson<int>(
        json['monthlyInvestmentMinor'],
      ),
      monthlyExpenseMinor: serializer.fromJson<int>(
        json['monthlyExpenseMinor'],
      ),
      annualReturnRate: serializer.fromJson<double>(json['annualReturnRate']),
      inflationRate: serializer.fromJson<double>(json['inflationRate']),
      withdrawalRate: serializer.fromJson<double>(json['withdrawalRate']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'profileId': serializer.toJson<String>(profileId),
      'name': serializer.toJson<String>(name),
      'currentAge': serializer.toJson<int>(currentAge),
      'retirementAge': serializer.toJson<int>(retirementAge),
      'currentInvestmentMinor': serializer.toJson<int>(currentInvestmentMinor),
      'monthlyInvestmentMinor': serializer.toJson<int>(monthlyInvestmentMinor),
      'monthlyExpenseMinor': serializer.toJson<int>(monthlyExpenseMinor),
      'annualReturnRate': serializer.toJson<double>(annualReturnRate),
      'inflationRate': serializer.toJson<double>(inflationRate),
      'withdrawalRate': serializer.toJson<double>(withdrawalRate),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  Plan copyWith({
    String? id,
    String? profileId,
    String? name,
    int? currentAge,
    int? retirementAge,
    int? currentInvestmentMinor,
    int? monthlyInvestmentMinor,
    int? monthlyExpenseMinor,
    double? annualReturnRate,
    double? inflationRate,
    double? withdrawalRate,
    DateTime? createdAt,
  }) => Plan(
    id: id ?? this.id,
    profileId: profileId ?? this.profileId,
    name: name ?? this.name,
    currentAge: currentAge ?? this.currentAge,
    retirementAge: retirementAge ?? this.retirementAge,
    currentInvestmentMinor:
        currentInvestmentMinor ?? this.currentInvestmentMinor,
    monthlyInvestmentMinor:
        monthlyInvestmentMinor ?? this.monthlyInvestmentMinor,
    monthlyExpenseMinor: monthlyExpenseMinor ?? this.monthlyExpenseMinor,
    annualReturnRate: annualReturnRate ?? this.annualReturnRate,
    inflationRate: inflationRate ?? this.inflationRate,
    withdrawalRate: withdrawalRate ?? this.withdrawalRate,
    createdAt: createdAt ?? this.createdAt,
  );
  Plan copyWithCompanion(PlansCompanion data) {
    return Plan(
      id: data.id.present ? data.id.value : this.id,
      profileId: data.profileId.present ? data.profileId.value : this.profileId,
      name: data.name.present ? data.name.value : this.name,
      currentAge: data.currentAge.present
          ? data.currentAge.value
          : this.currentAge,
      retirementAge: data.retirementAge.present
          ? data.retirementAge.value
          : this.retirementAge,
      currentInvestmentMinor: data.currentInvestmentMinor.present
          ? data.currentInvestmentMinor.value
          : this.currentInvestmentMinor,
      monthlyInvestmentMinor: data.monthlyInvestmentMinor.present
          ? data.monthlyInvestmentMinor.value
          : this.monthlyInvestmentMinor,
      monthlyExpenseMinor: data.monthlyExpenseMinor.present
          ? data.monthlyExpenseMinor.value
          : this.monthlyExpenseMinor,
      annualReturnRate: data.annualReturnRate.present
          ? data.annualReturnRate.value
          : this.annualReturnRate,
      inflationRate: data.inflationRate.present
          ? data.inflationRate.value
          : this.inflationRate,
      withdrawalRate: data.withdrawalRate.present
          ? data.withdrawalRate.value
          : this.withdrawalRate,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Plan(')
          ..write('id: $id, ')
          ..write('profileId: $profileId, ')
          ..write('name: $name, ')
          ..write('currentAge: $currentAge, ')
          ..write('retirementAge: $retirementAge, ')
          ..write('currentInvestmentMinor: $currentInvestmentMinor, ')
          ..write('monthlyInvestmentMinor: $monthlyInvestmentMinor, ')
          ..write('monthlyExpenseMinor: $monthlyExpenseMinor, ')
          ..write('annualReturnRate: $annualReturnRate, ')
          ..write('inflationRate: $inflationRate, ')
          ..write('withdrawalRate: $withdrawalRate, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    profileId,
    name,
    currentAge,
    retirementAge,
    currentInvestmentMinor,
    monthlyInvestmentMinor,
    monthlyExpenseMinor,
    annualReturnRate,
    inflationRate,
    withdrawalRate,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Plan &&
          other.id == this.id &&
          other.profileId == this.profileId &&
          other.name == this.name &&
          other.currentAge == this.currentAge &&
          other.retirementAge == this.retirementAge &&
          other.currentInvestmentMinor == this.currentInvestmentMinor &&
          other.monthlyInvestmentMinor == this.monthlyInvestmentMinor &&
          other.monthlyExpenseMinor == this.monthlyExpenseMinor &&
          other.annualReturnRate == this.annualReturnRate &&
          other.inflationRate == this.inflationRate &&
          other.withdrawalRate == this.withdrawalRate &&
          other.createdAt == this.createdAt);
}

class PlansCompanion extends UpdateCompanion<Plan> {
  final Value<String> id;
  final Value<String> profileId;
  final Value<String> name;
  final Value<int> currentAge;
  final Value<int> retirementAge;
  final Value<int> currentInvestmentMinor;
  final Value<int> monthlyInvestmentMinor;
  final Value<int> monthlyExpenseMinor;
  final Value<double> annualReturnRate;
  final Value<double> inflationRate;
  final Value<double> withdrawalRate;
  final Value<DateTime> createdAt;
  final Value<int> rowid;
  const PlansCompanion({
    this.id = const Value.absent(),
    this.profileId = const Value.absent(),
    this.name = const Value.absent(),
    this.currentAge = const Value.absent(),
    this.retirementAge = const Value.absent(),
    this.currentInvestmentMinor = const Value.absent(),
    this.monthlyInvestmentMinor = const Value.absent(),
    this.monthlyExpenseMinor = const Value.absent(),
    this.annualReturnRate = const Value.absent(),
    this.inflationRate = const Value.absent(),
    this.withdrawalRate = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PlansCompanion.insert({
    required String id,
    required String profileId,
    this.name = const Value.absent(),
    this.currentAge = const Value.absent(),
    this.retirementAge = const Value.absent(),
    this.currentInvestmentMinor = const Value.absent(),
    this.monthlyInvestmentMinor = const Value.absent(),
    this.monthlyExpenseMinor = const Value.absent(),
    this.annualReturnRate = const Value.absent(),
    this.inflationRate = const Value.absent(),
    this.withdrawalRate = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       profileId = Value(profileId);
  static Insertable<Plan> custom({
    Expression<String>? id,
    Expression<String>? profileId,
    Expression<String>? name,
    Expression<int>? currentAge,
    Expression<int>? retirementAge,
    Expression<int>? currentInvestmentMinor,
    Expression<int>? monthlyInvestmentMinor,
    Expression<int>? monthlyExpenseMinor,
    Expression<double>? annualReturnRate,
    Expression<double>? inflationRate,
    Expression<double>? withdrawalRate,
    Expression<DateTime>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (profileId != null) 'profile_id': profileId,
      if (name != null) 'name': name,
      if (currentAge != null) 'current_age': currentAge,
      if (retirementAge != null) 'retirement_age': retirementAge,
      if (currentInvestmentMinor != null)
        'current_investment_minor': currentInvestmentMinor,
      if (monthlyInvestmentMinor != null)
        'monthly_investment_minor': monthlyInvestmentMinor,
      if (monthlyExpenseMinor != null)
        'monthly_expense_minor': monthlyExpenseMinor,
      if (annualReturnRate != null) 'annual_return_rate': annualReturnRate,
      if (inflationRate != null) 'inflation_rate': inflationRate,
      if (withdrawalRate != null) 'withdrawal_rate': withdrawalRate,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PlansCompanion copyWith({
    Value<String>? id,
    Value<String>? profileId,
    Value<String>? name,
    Value<int>? currentAge,
    Value<int>? retirementAge,
    Value<int>? currentInvestmentMinor,
    Value<int>? monthlyInvestmentMinor,
    Value<int>? monthlyExpenseMinor,
    Value<double>? annualReturnRate,
    Value<double>? inflationRate,
    Value<double>? withdrawalRate,
    Value<DateTime>? createdAt,
    Value<int>? rowid,
  }) {
    return PlansCompanion(
      id: id ?? this.id,
      profileId: profileId ?? this.profileId,
      name: name ?? this.name,
      currentAge: currentAge ?? this.currentAge,
      retirementAge: retirementAge ?? this.retirementAge,
      currentInvestmentMinor:
          currentInvestmentMinor ?? this.currentInvestmentMinor,
      monthlyInvestmentMinor:
          monthlyInvestmentMinor ?? this.monthlyInvestmentMinor,
      monthlyExpenseMinor: monthlyExpenseMinor ?? this.monthlyExpenseMinor,
      annualReturnRate: annualReturnRate ?? this.annualReturnRate,
      inflationRate: inflationRate ?? this.inflationRate,
      withdrawalRate: withdrawalRate ?? this.withdrawalRate,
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
    if (profileId.present) {
      map['profile_id'] = Variable<String>(profileId.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (currentAge.present) {
      map['current_age'] = Variable<int>(currentAge.value);
    }
    if (retirementAge.present) {
      map['retirement_age'] = Variable<int>(retirementAge.value);
    }
    if (currentInvestmentMinor.present) {
      map['current_investment_minor'] = Variable<int>(
        currentInvestmentMinor.value,
      );
    }
    if (monthlyInvestmentMinor.present) {
      map['monthly_investment_minor'] = Variable<int>(
        monthlyInvestmentMinor.value,
      );
    }
    if (monthlyExpenseMinor.present) {
      map['monthly_expense_minor'] = Variable<int>(monthlyExpenseMinor.value);
    }
    if (annualReturnRate.present) {
      map['annual_return_rate'] = Variable<double>(annualReturnRate.value);
    }
    if (inflationRate.present) {
      map['inflation_rate'] = Variable<double>(inflationRate.value);
    }
    if (withdrawalRate.present) {
      map['withdrawal_rate'] = Variable<double>(withdrawalRate.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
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
          ..write('profileId: $profileId, ')
          ..write('name: $name, ')
          ..write('currentAge: $currentAge, ')
          ..write('retirementAge: $retirementAge, ')
          ..write('currentInvestmentMinor: $currentInvestmentMinor, ')
          ..write('monthlyInvestmentMinor: $monthlyInvestmentMinor, ')
          ..write('monthlyExpenseMinor: $monthlyExpenseMinor, ')
          ..write('annualReturnRate: $annualReturnRate, ')
          ..write('inflationRate: $inflationRate, ')
          ..write('withdrawalRate: $withdrawalRate, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $GoalsTable extends Goals with TableInfo<$GoalsTable, Goal> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $GoalsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _profileIdMeta = const VerificationMeta(
    'profileId',
  );
  @override
  late final GeneratedColumn<String> profileId = GeneratedColumn<String>(
    'profile_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES profiles (id)',
    ),
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _targetAmountMinorMeta = const VerificationMeta(
    'targetAmountMinor',
  );
  @override
  late final GeneratedColumn<int> targetAmountMinor = GeneratedColumn<int>(
    'target_amount_minor',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _currentSavedMinorMeta = const VerificationMeta(
    'currentSavedMinor',
  );
  @override
  late final GeneratedColumn<int> currentSavedMinor = GeneratedColumn<int>(
    'current_saved_minor',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _targetDateMeta = const VerificationMeta(
    'targetDate',
  );
  @override
  late final GeneratedColumn<DateTime> targetDate = GeneratedColumn<DateTime>(
    'target_date',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _monthlyContributionMinorMeta =
      const VerificationMeta('monthlyContributionMinor');
  @override
  late final GeneratedColumn<int> monthlyContributionMinor =
      GeneratedColumn<int>(
        'monthly_contribution_minor',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: false,
        defaultValue: const Constant(0),
      );
  static const VerificationMeta _iconNameMeta = const VerificationMeta(
    'iconName',
  );
  @override
  late final GeneratedColumn<String> iconName = GeneratedColumn<String>(
    'icon_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('flag'),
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
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    profileId,
    title,
    targetAmountMinor,
    currentSavedMinor,
    targetDate,
    monthlyContributionMinor,
    iconName,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'goals';
  @override
  VerificationContext validateIntegrity(
    Insertable<Goal> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('profile_id')) {
      context.handle(
        _profileIdMeta,
        profileId.isAcceptableOrUnknown(data['profile_id']!, _profileIdMeta),
      );
    } else if (isInserting) {
      context.missing(_profileIdMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('target_amount_minor')) {
      context.handle(
        _targetAmountMinorMeta,
        targetAmountMinor.isAcceptableOrUnknown(
          data['target_amount_minor']!,
          _targetAmountMinorMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_targetAmountMinorMeta);
    }
    if (data.containsKey('current_saved_minor')) {
      context.handle(
        _currentSavedMinorMeta,
        currentSavedMinor.isAcceptableOrUnknown(
          data['current_saved_minor']!,
          _currentSavedMinorMeta,
        ),
      );
    }
    if (data.containsKey('target_date')) {
      context.handle(
        _targetDateMeta,
        targetDate.isAcceptableOrUnknown(data['target_date']!, _targetDateMeta),
      );
    } else if (isInserting) {
      context.missing(_targetDateMeta);
    }
    if (data.containsKey('monthly_contribution_minor')) {
      context.handle(
        _monthlyContributionMinorMeta,
        monthlyContributionMinor.isAcceptableOrUnknown(
          data['monthly_contribution_minor']!,
          _monthlyContributionMinorMeta,
        ),
      );
    }
    if (data.containsKey('icon_name')) {
      context.handle(
        _iconNameMeta,
        iconName.isAcceptableOrUnknown(data['icon_name']!, _iconNameMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Goal map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Goal(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      profileId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}profile_id'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      targetAmountMinor: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}target_amount_minor'],
      )!,
      currentSavedMinor: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}current_saved_minor'],
      )!,
      targetDate: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}target_date'],
      )!,
      monthlyContributionMinor: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}monthly_contribution_minor'],
      )!,
      iconName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}icon_name'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $GoalsTable createAlias(String alias) {
    return $GoalsTable(attachedDatabase, alias);
  }
}

class Goal extends DataClass implements Insertable<Goal> {
  final String id;
  final String profileId;
  final String title;
  final int targetAmountMinor;
  final int currentSavedMinor;
  final DateTime targetDate;
  final int monthlyContributionMinor;
  final String iconName;
  final DateTime createdAt;
  const Goal({
    required this.id,
    required this.profileId,
    required this.title,
    required this.targetAmountMinor,
    required this.currentSavedMinor,
    required this.targetDate,
    required this.monthlyContributionMinor,
    required this.iconName,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['profile_id'] = Variable<String>(profileId);
    map['title'] = Variable<String>(title);
    map['target_amount_minor'] = Variable<int>(targetAmountMinor);
    map['current_saved_minor'] = Variable<int>(currentSavedMinor);
    map['target_date'] = Variable<DateTime>(targetDate);
    map['monthly_contribution_minor'] = Variable<int>(monthlyContributionMinor);
    map['icon_name'] = Variable<String>(iconName);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  GoalsCompanion toCompanion(bool nullToAbsent) {
    return GoalsCompanion(
      id: Value(id),
      profileId: Value(profileId),
      title: Value(title),
      targetAmountMinor: Value(targetAmountMinor),
      currentSavedMinor: Value(currentSavedMinor),
      targetDate: Value(targetDate),
      monthlyContributionMinor: Value(monthlyContributionMinor),
      iconName: Value(iconName),
      createdAt: Value(createdAt),
    );
  }

  factory Goal.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Goal(
      id: serializer.fromJson<String>(json['id']),
      profileId: serializer.fromJson<String>(json['profileId']),
      title: serializer.fromJson<String>(json['title']),
      targetAmountMinor: serializer.fromJson<int>(json['targetAmountMinor']),
      currentSavedMinor: serializer.fromJson<int>(json['currentSavedMinor']),
      targetDate: serializer.fromJson<DateTime>(json['targetDate']),
      monthlyContributionMinor: serializer.fromJson<int>(
        json['monthlyContributionMinor'],
      ),
      iconName: serializer.fromJson<String>(json['iconName']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'profileId': serializer.toJson<String>(profileId),
      'title': serializer.toJson<String>(title),
      'targetAmountMinor': serializer.toJson<int>(targetAmountMinor),
      'currentSavedMinor': serializer.toJson<int>(currentSavedMinor),
      'targetDate': serializer.toJson<DateTime>(targetDate),
      'monthlyContributionMinor': serializer.toJson<int>(
        monthlyContributionMinor,
      ),
      'iconName': serializer.toJson<String>(iconName),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  Goal copyWith({
    String? id,
    String? profileId,
    String? title,
    int? targetAmountMinor,
    int? currentSavedMinor,
    DateTime? targetDate,
    int? monthlyContributionMinor,
    String? iconName,
    DateTime? createdAt,
  }) => Goal(
    id: id ?? this.id,
    profileId: profileId ?? this.profileId,
    title: title ?? this.title,
    targetAmountMinor: targetAmountMinor ?? this.targetAmountMinor,
    currentSavedMinor: currentSavedMinor ?? this.currentSavedMinor,
    targetDate: targetDate ?? this.targetDate,
    monthlyContributionMinor:
        monthlyContributionMinor ?? this.monthlyContributionMinor,
    iconName: iconName ?? this.iconName,
    createdAt: createdAt ?? this.createdAt,
  );
  Goal copyWithCompanion(GoalsCompanion data) {
    return Goal(
      id: data.id.present ? data.id.value : this.id,
      profileId: data.profileId.present ? data.profileId.value : this.profileId,
      title: data.title.present ? data.title.value : this.title,
      targetAmountMinor: data.targetAmountMinor.present
          ? data.targetAmountMinor.value
          : this.targetAmountMinor,
      currentSavedMinor: data.currentSavedMinor.present
          ? data.currentSavedMinor.value
          : this.currentSavedMinor,
      targetDate: data.targetDate.present
          ? data.targetDate.value
          : this.targetDate,
      monthlyContributionMinor: data.monthlyContributionMinor.present
          ? data.monthlyContributionMinor.value
          : this.monthlyContributionMinor,
      iconName: data.iconName.present ? data.iconName.value : this.iconName,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Goal(')
          ..write('id: $id, ')
          ..write('profileId: $profileId, ')
          ..write('title: $title, ')
          ..write('targetAmountMinor: $targetAmountMinor, ')
          ..write('currentSavedMinor: $currentSavedMinor, ')
          ..write('targetDate: $targetDate, ')
          ..write('monthlyContributionMinor: $monthlyContributionMinor, ')
          ..write('iconName: $iconName, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    profileId,
    title,
    targetAmountMinor,
    currentSavedMinor,
    targetDate,
    monthlyContributionMinor,
    iconName,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Goal &&
          other.id == this.id &&
          other.profileId == this.profileId &&
          other.title == this.title &&
          other.targetAmountMinor == this.targetAmountMinor &&
          other.currentSavedMinor == this.currentSavedMinor &&
          other.targetDate == this.targetDate &&
          other.monthlyContributionMinor == this.monthlyContributionMinor &&
          other.iconName == this.iconName &&
          other.createdAt == this.createdAt);
}

class GoalsCompanion extends UpdateCompanion<Goal> {
  final Value<String> id;
  final Value<String> profileId;
  final Value<String> title;
  final Value<int> targetAmountMinor;
  final Value<int> currentSavedMinor;
  final Value<DateTime> targetDate;
  final Value<int> monthlyContributionMinor;
  final Value<String> iconName;
  final Value<DateTime> createdAt;
  final Value<int> rowid;
  const GoalsCompanion({
    this.id = const Value.absent(),
    this.profileId = const Value.absent(),
    this.title = const Value.absent(),
    this.targetAmountMinor = const Value.absent(),
    this.currentSavedMinor = const Value.absent(),
    this.targetDate = const Value.absent(),
    this.monthlyContributionMinor = const Value.absent(),
    this.iconName = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  GoalsCompanion.insert({
    required String id,
    required String profileId,
    required String title,
    required int targetAmountMinor,
    this.currentSavedMinor = const Value.absent(),
    required DateTime targetDate,
    this.monthlyContributionMinor = const Value.absent(),
    this.iconName = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       profileId = Value(profileId),
       title = Value(title),
       targetAmountMinor = Value(targetAmountMinor),
       targetDate = Value(targetDate);
  static Insertable<Goal> custom({
    Expression<String>? id,
    Expression<String>? profileId,
    Expression<String>? title,
    Expression<int>? targetAmountMinor,
    Expression<int>? currentSavedMinor,
    Expression<DateTime>? targetDate,
    Expression<int>? monthlyContributionMinor,
    Expression<String>? iconName,
    Expression<DateTime>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (profileId != null) 'profile_id': profileId,
      if (title != null) 'title': title,
      if (targetAmountMinor != null) 'target_amount_minor': targetAmountMinor,
      if (currentSavedMinor != null) 'current_saved_minor': currentSavedMinor,
      if (targetDate != null) 'target_date': targetDate,
      if (monthlyContributionMinor != null)
        'monthly_contribution_minor': monthlyContributionMinor,
      if (iconName != null) 'icon_name': iconName,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  GoalsCompanion copyWith({
    Value<String>? id,
    Value<String>? profileId,
    Value<String>? title,
    Value<int>? targetAmountMinor,
    Value<int>? currentSavedMinor,
    Value<DateTime>? targetDate,
    Value<int>? monthlyContributionMinor,
    Value<String>? iconName,
    Value<DateTime>? createdAt,
    Value<int>? rowid,
  }) {
    return GoalsCompanion(
      id: id ?? this.id,
      profileId: profileId ?? this.profileId,
      title: title ?? this.title,
      targetAmountMinor: targetAmountMinor ?? this.targetAmountMinor,
      currentSavedMinor: currentSavedMinor ?? this.currentSavedMinor,
      targetDate: targetDate ?? this.targetDate,
      monthlyContributionMinor:
          monthlyContributionMinor ?? this.monthlyContributionMinor,
      iconName: iconName ?? this.iconName,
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
    if (profileId.present) {
      map['profile_id'] = Variable<String>(profileId.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (targetAmountMinor.present) {
      map['target_amount_minor'] = Variable<int>(targetAmountMinor.value);
    }
    if (currentSavedMinor.present) {
      map['current_saved_minor'] = Variable<int>(currentSavedMinor.value);
    }
    if (targetDate.present) {
      map['target_date'] = Variable<DateTime>(targetDate.value);
    }
    if (monthlyContributionMinor.present) {
      map['monthly_contribution_minor'] = Variable<int>(
        monthlyContributionMinor.value,
      );
    }
    if (iconName.present) {
      map['icon_name'] = Variable<String>(iconName.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('GoalsCompanion(')
          ..write('id: $id, ')
          ..write('profileId: $profileId, ')
          ..write('title: $title, ')
          ..write('targetAmountMinor: $targetAmountMinor, ')
          ..write('currentSavedMinor: $currentSavedMinor, ')
          ..write('targetDate: $targetDate, ')
          ..write('monthlyContributionMinor: $monthlyContributionMinor, ')
          ..write('iconName: $iconName, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SplitGroupsTable extends SplitGroups
    with TableInfo<$SplitGroupsTable, SplitGroup> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SplitGroupsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _profileIdMeta = const VerificationMeta(
    'profileId',
  );
  @override
  late final GeneratedColumn<String> profileId = GeneratedColumn<String>(
    'profile_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES profiles (id)',
    ),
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
  static const VerificationMeta _membersJsonMeta = const VerificationMeta(
    'membersJson',
  );
  @override
  late final GeneratedColumn<String> membersJson = GeneratedColumn<String>(
    'members_json',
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
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    profileId,
    name,
    membersJson,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'split_groups';
  @override
  VerificationContext validateIntegrity(
    Insertable<SplitGroup> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('profile_id')) {
      context.handle(
        _profileIdMeta,
        profileId.isAcceptableOrUnknown(data['profile_id']!, _profileIdMeta),
      );
    } else if (isInserting) {
      context.missing(_profileIdMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('members_json')) {
      context.handle(
        _membersJsonMeta,
        membersJson.isAcceptableOrUnknown(
          data['members_json']!,
          _membersJsonMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_membersJsonMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SplitGroup map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SplitGroup(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      profileId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}profile_id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      membersJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}members_json'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $SplitGroupsTable createAlias(String alias) {
    return $SplitGroupsTable(attachedDatabase, alias);
  }
}

class SplitGroup extends DataClass implements Insertable<SplitGroup> {
  final String id;
  final String profileId;
  final String name;
  final String membersJson;
  final DateTime createdAt;
  const SplitGroup({
    required this.id,
    required this.profileId,
    required this.name,
    required this.membersJson,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['profile_id'] = Variable<String>(profileId);
    map['name'] = Variable<String>(name);
    map['members_json'] = Variable<String>(membersJson);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  SplitGroupsCompanion toCompanion(bool nullToAbsent) {
    return SplitGroupsCompanion(
      id: Value(id),
      profileId: Value(profileId),
      name: Value(name),
      membersJson: Value(membersJson),
      createdAt: Value(createdAt),
    );
  }

  factory SplitGroup.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SplitGroup(
      id: serializer.fromJson<String>(json['id']),
      profileId: serializer.fromJson<String>(json['profileId']),
      name: serializer.fromJson<String>(json['name']),
      membersJson: serializer.fromJson<String>(json['membersJson']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'profileId': serializer.toJson<String>(profileId),
      'name': serializer.toJson<String>(name),
      'membersJson': serializer.toJson<String>(membersJson),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  SplitGroup copyWith({
    String? id,
    String? profileId,
    String? name,
    String? membersJson,
    DateTime? createdAt,
  }) => SplitGroup(
    id: id ?? this.id,
    profileId: profileId ?? this.profileId,
    name: name ?? this.name,
    membersJson: membersJson ?? this.membersJson,
    createdAt: createdAt ?? this.createdAt,
  );
  SplitGroup copyWithCompanion(SplitGroupsCompanion data) {
    return SplitGroup(
      id: data.id.present ? data.id.value : this.id,
      profileId: data.profileId.present ? data.profileId.value : this.profileId,
      name: data.name.present ? data.name.value : this.name,
      membersJson: data.membersJson.present
          ? data.membersJson.value
          : this.membersJson,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SplitGroup(')
          ..write('id: $id, ')
          ..write('profileId: $profileId, ')
          ..write('name: $name, ')
          ..write('membersJson: $membersJson, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, profileId, name, membersJson, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SplitGroup &&
          other.id == this.id &&
          other.profileId == this.profileId &&
          other.name == this.name &&
          other.membersJson == this.membersJson &&
          other.createdAt == this.createdAt);
}

class SplitGroupsCompanion extends UpdateCompanion<SplitGroup> {
  final Value<String> id;
  final Value<String> profileId;
  final Value<String> name;
  final Value<String> membersJson;
  final Value<DateTime> createdAt;
  final Value<int> rowid;
  const SplitGroupsCompanion({
    this.id = const Value.absent(),
    this.profileId = const Value.absent(),
    this.name = const Value.absent(),
    this.membersJson = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SplitGroupsCompanion.insert({
    required String id,
    required String profileId,
    required String name,
    required String membersJson,
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       profileId = Value(profileId),
       name = Value(name),
       membersJson = Value(membersJson);
  static Insertable<SplitGroup> custom({
    Expression<String>? id,
    Expression<String>? profileId,
    Expression<String>? name,
    Expression<String>? membersJson,
    Expression<DateTime>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (profileId != null) 'profile_id': profileId,
      if (name != null) 'name': name,
      if (membersJson != null) 'members_json': membersJson,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SplitGroupsCompanion copyWith({
    Value<String>? id,
    Value<String>? profileId,
    Value<String>? name,
    Value<String>? membersJson,
    Value<DateTime>? createdAt,
    Value<int>? rowid,
  }) {
    return SplitGroupsCompanion(
      id: id ?? this.id,
      profileId: profileId ?? this.profileId,
      name: name ?? this.name,
      membersJson: membersJson ?? this.membersJson,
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
    if (profileId.present) {
      map['profile_id'] = Variable<String>(profileId.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (membersJson.present) {
      map['members_json'] = Variable<String>(membersJson.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SplitGroupsCompanion(')
          ..write('id: $id, ')
          ..write('profileId: $profileId, ')
          ..write('name: $name, ')
          ..write('membersJson: $membersJson, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SplitExpensesTable extends SplitExpenses
    with TableInfo<$SplitExpensesTable, SplitExpense> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SplitExpensesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _groupIdMeta = const VerificationMeta(
    'groupId',
  );
  @override
  late final GeneratedColumn<String> groupId = GeneratedColumn<String>(
    'group_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES split_groups (id)',
    ),
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _amountMinorMeta = const VerificationMeta(
    'amountMinor',
  );
  @override
  late final GeneratedColumn<int> amountMinor = GeneratedColumn<int>(
    'amount_minor',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _categoryMeta = const VerificationMeta(
    'category',
  );
  @override
  late final GeneratedColumn<String> category = GeneratedColumn<String>(
    'category',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('other'),
  );
  static const VerificationMeta _paidByNameMeta = const VerificationMeta(
    'paidByName',
  );
  @override
  late final GeneratedColumn<String> paidByName = GeneratedColumn<String>(
    'paid_by_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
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
  static const VerificationMeta _settledAtMeta = const VerificationMeta(
    'settledAt',
  );
  @override
  late final GeneratedColumn<DateTime> settledAt = GeneratedColumn<DateTime>(
    'settled_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sharesJsonMeta = const VerificationMeta(
    'sharesJson',
  );
  @override
  late final GeneratedColumn<String> sharesJson = GeneratedColumn<String>(
    'shares_json',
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
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    groupId,
    title,
    amountMinor,
    category,
    paidByName,
    occurredAt,
    settledAt,
    sharesJson,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'split_expenses';
  @override
  VerificationContext validateIntegrity(
    Insertable<SplitExpense> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('group_id')) {
      context.handle(
        _groupIdMeta,
        groupId.isAcceptableOrUnknown(data['group_id']!, _groupIdMeta),
      );
    } else if (isInserting) {
      context.missing(_groupIdMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('amount_minor')) {
      context.handle(
        _amountMinorMeta,
        amountMinor.isAcceptableOrUnknown(
          data['amount_minor']!,
          _amountMinorMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_amountMinorMeta);
    }
    if (data.containsKey('category')) {
      context.handle(
        _categoryMeta,
        category.isAcceptableOrUnknown(data['category']!, _categoryMeta),
      );
    }
    if (data.containsKey('paid_by_name')) {
      context.handle(
        _paidByNameMeta,
        paidByName.isAcceptableOrUnknown(
          data['paid_by_name']!,
          _paidByNameMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_paidByNameMeta);
    }
    if (data.containsKey('occurred_at')) {
      context.handle(
        _occurredAtMeta,
        occurredAt.isAcceptableOrUnknown(data['occurred_at']!, _occurredAtMeta),
      );
    } else if (isInserting) {
      context.missing(_occurredAtMeta);
    }
    if (data.containsKey('settled_at')) {
      context.handle(
        _settledAtMeta,
        settledAt.isAcceptableOrUnknown(data['settled_at']!, _settledAtMeta),
      );
    }
    if (data.containsKey('shares_json')) {
      context.handle(
        _sharesJsonMeta,
        sharesJson.isAcceptableOrUnknown(data['shares_json']!, _sharesJsonMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SplitExpense map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SplitExpense(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      groupId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}group_id'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      amountMinor: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}amount_minor'],
      )!,
      category: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}category'],
      )!,
      paidByName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}paid_by_name'],
      )!,
      occurredAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}occurred_at'],
      )!,
      settledAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}settled_at'],
      ),
      sharesJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}shares_json'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $SplitExpensesTable createAlias(String alias) {
    return $SplitExpensesTable(attachedDatabase, alias);
  }
}

class SplitExpense extends DataClass implements Insertable<SplitExpense> {
  final String id;
  final String groupId;
  final String title;
  final int amountMinor;
  final String category;
  final String paidByName;
  final DateTime occurredAt;
  final DateTime? settledAt;
  final String? sharesJson;
  final DateTime createdAt;
  const SplitExpense({
    required this.id,
    required this.groupId,
    required this.title,
    required this.amountMinor,
    required this.category,
    required this.paidByName,
    required this.occurredAt,
    this.settledAt,
    this.sharesJson,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['group_id'] = Variable<String>(groupId);
    map['title'] = Variable<String>(title);
    map['amount_minor'] = Variable<int>(amountMinor);
    map['category'] = Variable<String>(category);
    map['paid_by_name'] = Variable<String>(paidByName);
    map['occurred_at'] = Variable<DateTime>(occurredAt);
    if (!nullToAbsent || settledAt != null) {
      map['settled_at'] = Variable<DateTime>(settledAt);
    }
    if (!nullToAbsent || sharesJson != null) {
      map['shares_json'] = Variable<String>(sharesJson);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  SplitExpensesCompanion toCompanion(bool nullToAbsent) {
    return SplitExpensesCompanion(
      id: Value(id),
      groupId: Value(groupId),
      title: Value(title),
      amountMinor: Value(amountMinor),
      category: Value(category),
      paidByName: Value(paidByName),
      occurredAt: Value(occurredAt),
      settledAt: settledAt == null && nullToAbsent
          ? const Value.absent()
          : Value(settledAt),
      sharesJson: sharesJson == null && nullToAbsent
          ? const Value.absent()
          : Value(sharesJson),
      createdAt: Value(createdAt),
    );
  }

  factory SplitExpense.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SplitExpense(
      id: serializer.fromJson<String>(json['id']),
      groupId: serializer.fromJson<String>(json['groupId']),
      title: serializer.fromJson<String>(json['title']),
      amountMinor: serializer.fromJson<int>(json['amountMinor']),
      category: serializer.fromJson<String>(json['category']),
      paidByName: serializer.fromJson<String>(json['paidByName']),
      occurredAt: serializer.fromJson<DateTime>(json['occurredAt']),
      settledAt: serializer.fromJson<DateTime?>(json['settledAt']),
      sharesJson: serializer.fromJson<String?>(json['sharesJson']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'groupId': serializer.toJson<String>(groupId),
      'title': serializer.toJson<String>(title),
      'amountMinor': serializer.toJson<int>(amountMinor),
      'category': serializer.toJson<String>(category),
      'paidByName': serializer.toJson<String>(paidByName),
      'occurredAt': serializer.toJson<DateTime>(occurredAt),
      'settledAt': serializer.toJson<DateTime?>(settledAt),
      'sharesJson': serializer.toJson<String?>(sharesJson),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  SplitExpense copyWith({
    String? id,
    String? groupId,
    String? title,
    int? amountMinor,
    String? category,
    String? paidByName,
    DateTime? occurredAt,
    Value<DateTime?> settledAt = const Value.absent(),
    Value<String?> sharesJson = const Value.absent(),
    DateTime? createdAt,
  }) => SplitExpense(
    id: id ?? this.id,
    groupId: groupId ?? this.groupId,
    title: title ?? this.title,
    amountMinor: amountMinor ?? this.amountMinor,
    category: category ?? this.category,
    paidByName: paidByName ?? this.paidByName,
    occurredAt: occurredAt ?? this.occurredAt,
    settledAt: settledAt.present ? settledAt.value : this.settledAt,
    sharesJson: sharesJson.present ? sharesJson.value : this.sharesJson,
    createdAt: createdAt ?? this.createdAt,
  );
  SplitExpense copyWithCompanion(SplitExpensesCompanion data) {
    return SplitExpense(
      id: data.id.present ? data.id.value : this.id,
      groupId: data.groupId.present ? data.groupId.value : this.groupId,
      title: data.title.present ? data.title.value : this.title,
      amountMinor: data.amountMinor.present
          ? data.amountMinor.value
          : this.amountMinor,
      category: data.category.present ? data.category.value : this.category,
      paidByName: data.paidByName.present
          ? data.paidByName.value
          : this.paidByName,
      occurredAt: data.occurredAt.present
          ? data.occurredAt.value
          : this.occurredAt,
      settledAt: data.settledAt.present ? data.settledAt.value : this.settledAt,
      sharesJson: data.sharesJson.present
          ? data.sharesJson.value
          : this.sharesJson,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SplitExpense(')
          ..write('id: $id, ')
          ..write('groupId: $groupId, ')
          ..write('title: $title, ')
          ..write('amountMinor: $amountMinor, ')
          ..write('category: $category, ')
          ..write('paidByName: $paidByName, ')
          ..write('occurredAt: $occurredAt, ')
          ..write('settledAt: $settledAt, ')
          ..write('sharesJson: $sharesJson, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    groupId,
    title,
    amountMinor,
    category,
    paidByName,
    occurredAt,
    settledAt,
    sharesJson,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SplitExpense &&
          other.id == this.id &&
          other.groupId == this.groupId &&
          other.title == this.title &&
          other.amountMinor == this.amountMinor &&
          other.category == this.category &&
          other.paidByName == this.paidByName &&
          other.occurredAt == this.occurredAt &&
          other.settledAt == this.settledAt &&
          other.sharesJson == this.sharesJson &&
          other.createdAt == this.createdAt);
}

class SplitExpensesCompanion extends UpdateCompanion<SplitExpense> {
  final Value<String> id;
  final Value<String> groupId;
  final Value<String> title;
  final Value<int> amountMinor;
  final Value<String> category;
  final Value<String> paidByName;
  final Value<DateTime> occurredAt;
  final Value<DateTime?> settledAt;
  final Value<String?> sharesJson;
  final Value<DateTime> createdAt;
  final Value<int> rowid;
  const SplitExpensesCompanion({
    this.id = const Value.absent(),
    this.groupId = const Value.absent(),
    this.title = const Value.absent(),
    this.amountMinor = const Value.absent(),
    this.category = const Value.absent(),
    this.paidByName = const Value.absent(),
    this.occurredAt = const Value.absent(),
    this.settledAt = const Value.absent(),
    this.sharesJson = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SplitExpensesCompanion.insert({
    required String id,
    required String groupId,
    required String title,
    required int amountMinor,
    this.category = const Value.absent(),
    required String paidByName,
    required DateTime occurredAt,
    this.settledAt = const Value.absent(),
    this.sharesJson = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       groupId = Value(groupId),
       title = Value(title),
       amountMinor = Value(amountMinor),
       paidByName = Value(paidByName),
       occurredAt = Value(occurredAt);
  static Insertable<SplitExpense> custom({
    Expression<String>? id,
    Expression<String>? groupId,
    Expression<String>? title,
    Expression<int>? amountMinor,
    Expression<String>? category,
    Expression<String>? paidByName,
    Expression<DateTime>? occurredAt,
    Expression<DateTime>? settledAt,
    Expression<String>? sharesJson,
    Expression<DateTime>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (groupId != null) 'group_id': groupId,
      if (title != null) 'title': title,
      if (amountMinor != null) 'amount_minor': amountMinor,
      if (category != null) 'category': category,
      if (paidByName != null) 'paid_by_name': paidByName,
      if (occurredAt != null) 'occurred_at': occurredAt,
      if (settledAt != null) 'settled_at': settledAt,
      if (sharesJson != null) 'shares_json': sharesJson,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SplitExpensesCompanion copyWith({
    Value<String>? id,
    Value<String>? groupId,
    Value<String>? title,
    Value<int>? amountMinor,
    Value<String>? category,
    Value<String>? paidByName,
    Value<DateTime>? occurredAt,
    Value<DateTime?>? settledAt,
    Value<String?>? sharesJson,
    Value<DateTime>? createdAt,
    Value<int>? rowid,
  }) {
    return SplitExpensesCompanion(
      id: id ?? this.id,
      groupId: groupId ?? this.groupId,
      title: title ?? this.title,
      amountMinor: amountMinor ?? this.amountMinor,
      category: category ?? this.category,
      paidByName: paidByName ?? this.paidByName,
      occurredAt: occurredAt ?? this.occurredAt,
      settledAt: settledAt ?? this.settledAt,
      sharesJson: sharesJson ?? this.sharesJson,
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
    if (groupId.present) {
      map['group_id'] = Variable<String>(groupId.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (amountMinor.present) {
      map['amount_minor'] = Variable<int>(amountMinor.value);
    }
    if (category.present) {
      map['category'] = Variable<String>(category.value);
    }
    if (paidByName.present) {
      map['paid_by_name'] = Variable<String>(paidByName.value);
    }
    if (occurredAt.present) {
      map['occurred_at'] = Variable<DateTime>(occurredAt.value);
    }
    if (settledAt.present) {
      map['settled_at'] = Variable<DateTime>(settledAt.value);
    }
    if (sharesJson.present) {
      map['shares_json'] = Variable<String>(sharesJson.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SplitExpensesCompanion(')
          ..write('id: $id, ')
          ..write('groupId: $groupId, ')
          ..write('title: $title, ')
          ..write('amountMinor: $amountMinor, ')
          ..write('category: $category, ')
          ..write('paidByName: $paidByName, ')
          ..write('occurredAt: $occurredAt, ')
          ..write('settledAt: $settledAt, ')
          ..write('sharesJson: $sharesJson, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $DocumentsTable extends Documents
    with TableInfo<$DocumentsTable, Document> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DocumentsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _profileIdMeta = const VerificationMeta(
    'profileId',
  );
  @override
  late final GeneratedColumn<String> profileId = GeneratedColumn<String>(
    'profile_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES profiles (id)',
    ),
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _categoryMeta = const VerificationMeta(
    'category',
  );
  @override
  late final GeneratedColumn<String> category = GeneratedColumn<String>(
    'category',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _fileNameMeta = const VerificationMeta(
    'fileName',
  );
  @override
  late final GeneratedColumn<String> fileName = GeneratedColumn<String>(
    'file_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _fileSizeMeta = const VerificationMeta(
    'fileSize',
  );
  @override
  late final GeneratedColumn<int> fileSize = GeneratedColumn<int>(
    'file_size',
    aliasedName,
    false,
    type: DriftSqlType.int,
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
  static const VerificationMeta _renewalAtMeta = const VerificationMeta(
    'renewalAt',
  );
  @override
  late final GeneratedColumn<DateTime> renewalAt = GeneratedColumn<DateTime>(
    'renewal_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _encryptedFilePathMeta = const VerificationMeta(
    'encryptedFilePath',
  );
  @override
  late final GeneratedColumn<String> encryptedFilePath =
      GeneratedColumn<String>(
        'encrypted_file_path',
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
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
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
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    profileId,
    title,
    category,
    fileName,
    fileSize,
    mimeType,
    renewalAt,
    encryptedFilePath,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'documents';
  @override
  VerificationContext validateIntegrity(
    Insertable<Document> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('profile_id')) {
      context.handle(
        _profileIdMeta,
        profileId.isAcceptableOrUnknown(data['profile_id']!, _profileIdMeta),
      );
    } else if (isInserting) {
      context.missing(_profileIdMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('category')) {
      context.handle(
        _categoryMeta,
        category.isAcceptableOrUnknown(data['category']!, _categoryMeta),
      );
    } else if (isInserting) {
      context.missing(_categoryMeta);
    }
    if (data.containsKey('file_name')) {
      context.handle(
        _fileNameMeta,
        fileName.isAcceptableOrUnknown(data['file_name']!, _fileNameMeta),
      );
    } else if (isInserting) {
      context.missing(_fileNameMeta);
    }
    if (data.containsKey('file_size')) {
      context.handle(
        _fileSizeMeta,
        fileSize.isAcceptableOrUnknown(data['file_size']!, _fileSizeMeta),
      );
    } else if (isInserting) {
      context.missing(_fileSizeMeta);
    }
    if (data.containsKey('mime_type')) {
      context.handle(
        _mimeTypeMeta,
        mimeType.isAcceptableOrUnknown(data['mime_type']!, _mimeTypeMeta),
      );
    } else if (isInserting) {
      context.missing(_mimeTypeMeta);
    }
    if (data.containsKey('renewal_at')) {
      context.handle(
        _renewalAtMeta,
        renewalAt.isAcceptableOrUnknown(data['renewal_at']!, _renewalAtMeta),
      );
    }
    if (data.containsKey('encrypted_file_path')) {
      context.handle(
        _encryptedFilePathMeta,
        encryptedFilePath.isAcceptableOrUnknown(
          data['encrypted_file_path']!,
          _encryptedFilePathMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_encryptedFilePathMeta);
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
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Document map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Document(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      profileId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}profile_id'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      category: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}category'],
      )!,
      fileName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}file_name'],
      )!,
      fileSize: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}file_size'],
      )!,
      mimeType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}mime_type'],
      )!,
      renewalAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}renewal_at'],
      ),
      encryptedFilePath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}encrypted_file_path'],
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
  $DocumentsTable createAlias(String alias) {
    return $DocumentsTable(attachedDatabase, alias);
  }
}

class Document extends DataClass implements Insertable<Document> {
  final String id;
  final String profileId;
  final String title;
  final String category;
  final String fileName;
  final int fileSize;
  final String mimeType;
  final DateTime? renewalAt;
  final String encryptedFilePath;
  final DateTime createdAt;
  final DateTime updatedAt;
  const Document({
    required this.id,
    required this.profileId,
    required this.title,
    required this.category,
    required this.fileName,
    required this.fileSize,
    required this.mimeType,
    this.renewalAt,
    required this.encryptedFilePath,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['profile_id'] = Variable<String>(profileId);
    map['title'] = Variable<String>(title);
    map['category'] = Variable<String>(category);
    map['file_name'] = Variable<String>(fileName);
    map['file_size'] = Variable<int>(fileSize);
    map['mime_type'] = Variable<String>(mimeType);
    if (!nullToAbsent || renewalAt != null) {
      map['renewal_at'] = Variable<DateTime>(renewalAt);
    }
    map['encrypted_file_path'] = Variable<String>(encryptedFilePath);
    map['created_at'] = Variable<DateTime>(createdAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  DocumentsCompanion toCompanion(bool nullToAbsent) {
    return DocumentsCompanion(
      id: Value(id),
      profileId: Value(profileId),
      title: Value(title),
      category: Value(category),
      fileName: Value(fileName),
      fileSize: Value(fileSize),
      mimeType: Value(mimeType),
      renewalAt: renewalAt == null && nullToAbsent
          ? const Value.absent()
          : Value(renewalAt),
      encryptedFilePath: Value(encryptedFilePath),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory Document.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Document(
      id: serializer.fromJson<String>(json['id']),
      profileId: serializer.fromJson<String>(json['profileId']),
      title: serializer.fromJson<String>(json['title']),
      category: serializer.fromJson<String>(json['category']),
      fileName: serializer.fromJson<String>(json['fileName']),
      fileSize: serializer.fromJson<int>(json['fileSize']),
      mimeType: serializer.fromJson<String>(json['mimeType']),
      renewalAt: serializer.fromJson<DateTime?>(json['renewalAt']),
      encryptedFilePath: serializer.fromJson<String>(json['encryptedFilePath']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'profileId': serializer.toJson<String>(profileId),
      'title': serializer.toJson<String>(title),
      'category': serializer.toJson<String>(category),
      'fileName': serializer.toJson<String>(fileName),
      'fileSize': serializer.toJson<int>(fileSize),
      'mimeType': serializer.toJson<String>(mimeType),
      'renewalAt': serializer.toJson<DateTime?>(renewalAt),
      'encryptedFilePath': serializer.toJson<String>(encryptedFilePath),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  Document copyWith({
    String? id,
    String? profileId,
    String? title,
    String? category,
    String? fileName,
    int? fileSize,
    String? mimeType,
    Value<DateTime?> renewalAt = const Value.absent(),
    String? encryptedFilePath,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) => Document(
    id: id ?? this.id,
    profileId: profileId ?? this.profileId,
    title: title ?? this.title,
    category: category ?? this.category,
    fileName: fileName ?? this.fileName,
    fileSize: fileSize ?? this.fileSize,
    mimeType: mimeType ?? this.mimeType,
    renewalAt: renewalAt.present ? renewalAt.value : this.renewalAt,
    encryptedFilePath: encryptedFilePath ?? this.encryptedFilePath,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  Document copyWithCompanion(DocumentsCompanion data) {
    return Document(
      id: data.id.present ? data.id.value : this.id,
      profileId: data.profileId.present ? data.profileId.value : this.profileId,
      title: data.title.present ? data.title.value : this.title,
      category: data.category.present ? data.category.value : this.category,
      fileName: data.fileName.present ? data.fileName.value : this.fileName,
      fileSize: data.fileSize.present ? data.fileSize.value : this.fileSize,
      mimeType: data.mimeType.present ? data.mimeType.value : this.mimeType,
      renewalAt: data.renewalAt.present ? data.renewalAt.value : this.renewalAt,
      encryptedFilePath: data.encryptedFilePath.present
          ? data.encryptedFilePath.value
          : this.encryptedFilePath,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Document(')
          ..write('id: $id, ')
          ..write('profileId: $profileId, ')
          ..write('title: $title, ')
          ..write('category: $category, ')
          ..write('fileName: $fileName, ')
          ..write('fileSize: $fileSize, ')
          ..write('mimeType: $mimeType, ')
          ..write('renewalAt: $renewalAt, ')
          ..write('encryptedFilePath: $encryptedFilePath, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    profileId,
    title,
    category,
    fileName,
    fileSize,
    mimeType,
    renewalAt,
    encryptedFilePath,
    createdAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Document &&
          other.id == this.id &&
          other.profileId == this.profileId &&
          other.title == this.title &&
          other.category == this.category &&
          other.fileName == this.fileName &&
          other.fileSize == this.fileSize &&
          other.mimeType == this.mimeType &&
          other.renewalAt == this.renewalAt &&
          other.encryptedFilePath == this.encryptedFilePath &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class DocumentsCompanion extends UpdateCompanion<Document> {
  final Value<String> id;
  final Value<String> profileId;
  final Value<String> title;
  final Value<String> category;
  final Value<String> fileName;
  final Value<int> fileSize;
  final Value<String> mimeType;
  final Value<DateTime?> renewalAt;
  final Value<String> encryptedFilePath;
  final Value<DateTime> createdAt;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const DocumentsCompanion({
    this.id = const Value.absent(),
    this.profileId = const Value.absent(),
    this.title = const Value.absent(),
    this.category = const Value.absent(),
    this.fileName = const Value.absent(),
    this.fileSize = const Value.absent(),
    this.mimeType = const Value.absent(),
    this.renewalAt = const Value.absent(),
    this.encryptedFilePath = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  DocumentsCompanion.insert({
    required String id,
    required String profileId,
    required String title,
    required String category,
    required String fileName,
    required int fileSize,
    required String mimeType,
    this.renewalAt = const Value.absent(),
    required String encryptedFilePath,
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       profileId = Value(profileId),
       title = Value(title),
       category = Value(category),
       fileName = Value(fileName),
       fileSize = Value(fileSize),
       mimeType = Value(mimeType),
       encryptedFilePath = Value(encryptedFilePath);
  static Insertable<Document> custom({
    Expression<String>? id,
    Expression<String>? profileId,
    Expression<String>? title,
    Expression<String>? category,
    Expression<String>? fileName,
    Expression<int>? fileSize,
    Expression<String>? mimeType,
    Expression<DateTime>? renewalAt,
    Expression<String>? encryptedFilePath,
    Expression<DateTime>? createdAt,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (profileId != null) 'profile_id': profileId,
      if (title != null) 'title': title,
      if (category != null) 'category': category,
      if (fileName != null) 'file_name': fileName,
      if (fileSize != null) 'file_size': fileSize,
      if (mimeType != null) 'mime_type': mimeType,
      if (renewalAt != null) 'renewal_at': renewalAt,
      if (encryptedFilePath != null) 'encrypted_file_path': encryptedFilePath,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  DocumentsCompanion copyWith({
    Value<String>? id,
    Value<String>? profileId,
    Value<String>? title,
    Value<String>? category,
    Value<String>? fileName,
    Value<int>? fileSize,
    Value<String>? mimeType,
    Value<DateTime?>? renewalAt,
    Value<String>? encryptedFilePath,
    Value<DateTime>? createdAt,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return DocumentsCompanion(
      id: id ?? this.id,
      profileId: profileId ?? this.profileId,
      title: title ?? this.title,
      category: category ?? this.category,
      fileName: fileName ?? this.fileName,
      fileSize: fileSize ?? this.fileSize,
      mimeType: mimeType ?? this.mimeType,
      renewalAt: renewalAt ?? this.renewalAt,
      encryptedFilePath: encryptedFilePath ?? this.encryptedFilePath,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (profileId.present) {
      map['profile_id'] = Variable<String>(profileId.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (category.present) {
      map['category'] = Variable<String>(category.value);
    }
    if (fileName.present) {
      map['file_name'] = Variable<String>(fileName.value);
    }
    if (fileSize.present) {
      map['file_size'] = Variable<int>(fileSize.value);
    }
    if (mimeType.present) {
      map['mime_type'] = Variable<String>(mimeType.value);
    }
    if (renewalAt.present) {
      map['renewal_at'] = Variable<DateTime>(renewalAt.value);
    }
    if (encryptedFilePath.present) {
      map['encrypted_file_path'] = Variable<String>(encryptedFilePath.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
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
    return (StringBuffer('DocumentsCompanion(')
          ..write('id: $id, ')
          ..write('profileId: $profileId, ')
          ..write('title: $title, ')
          ..write('category: $category, ')
          ..write('fileName: $fileName, ')
          ..write('fileSize: $fileSize, ')
          ..write('mimeType: $mimeType, ')
          ..write('renewalAt: $renewalAt, ')
          ..write('encryptedFilePath: $encryptedFilePath, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SubscriptionsTable extends Subscriptions
    with TableInfo<$SubscriptionsTable, Subscription> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SubscriptionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _profileIdMeta = const VerificationMeta(
    'profileId',
  );
  @override
  late final GeneratedColumn<String> profileId = GeneratedColumn<String>(
    'profile_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES profiles (id)',
    ),
  );
  static const VerificationMeta _cardIdMeta = const VerificationMeta('cardId');
  @override
  late final GeneratedColumn<String> cardId = GeneratedColumn<String>(
    'card_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES cards (id)',
    ),
  );
  static const VerificationMeta _accountIdMeta = const VerificationMeta(
    'accountId',
  );
  @override
  late final GeneratedColumn<String> accountId = GeneratedColumn<String>(
    'account_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES accounts (id)',
    ),
  );
  static const VerificationMeta _merchantMeta = const VerificationMeta(
    'merchant',
  );
  @override
  late final GeneratedColumn<String> merchant = GeneratedColumn<String>(
    'merchant',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _amountMinorMeta = const VerificationMeta(
    'amountMinor',
  );
  @override
  late final GeneratedColumn<int> amountMinor = GeneratedColumn<int>(
    'amount_minor',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _frequencyMeta = const VerificationMeta(
    'frequency',
  );
  @override
  late final GeneratedColumn<String> frequency = GeneratedColumn<String>(
    'frequency',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('monthly'),
  );
  static const VerificationMeta _nextRenewalAtMeta = const VerificationMeta(
    'nextRenewalAt',
  );
  @override
  late final GeneratedColumn<DateTime> nextRenewalAt =
      GeneratedColumn<DateTime>(
        'next_renewal_at',
        aliasedName,
        true,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _previousChargeMinorMeta =
      const VerificationMeta('previousChargeMinor');
  @override
  late final GeneratedColumn<int> previousChargeMinor = GeneratedColumn<int>(
    'previous_charge_minor',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _isPriceHikeMeta = const VerificationMeta(
    'isPriceHike',
  );
  @override
  late final GeneratedColumn<bool> isPriceHike = GeneratedColumn<bool>(
    'is_price_hike',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_price_hike" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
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
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    profileId,
    cardId,
    accountId,
    merchant,
    amountMinor,
    frequency,
    nextRenewalAt,
    previousChargeMinor,
    isPriceHike,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'subscriptions';
  @override
  VerificationContext validateIntegrity(
    Insertable<Subscription> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('profile_id')) {
      context.handle(
        _profileIdMeta,
        profileId.isAcceptableOrUnknown(data['profile_id']!, _profileIdMeta),
      );
    } else if (isInserting) {
      context.missing(_profileIdMeta);
    }
    if (data.containsKey('card_id')) {
      context.handle(
        _cardIdMeta,
        cardId.isAcceptableOrUnknown(data['card_id']!, _cardIdMeta),
      );
    }
    if (data.containsKey('account_id')) {
      context.handle(
        _accountIdMeta,
        accountId.isAcceptableOrUnknown(data['account_id']!, _accountIdMeta),
      );
    }
    if (data.containsKey('merchant')) {
      context.handle(
        _merchantMeta,
        merchant.isAcceptableOrUnknown(data['merchant']!, _merchantMeta),
      );
    } else if (isInserting) {
      context.missing(_merchantMeta);
    }
    if (data.containsKey('amount_minor')) {
      context.handle(
        _amountMinorMeta,
        amountMinor.isAcceptableOrUnknown(
          data['amount_minor']!,
          _amountMinorMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_amountMinorMeta);
    }
    if (data.containsKey('frequency')) {
      context.handle(
        _frequencyMeta,
        frequency.isAcceptableOrUnknown(data['frequency']!, _frequencyMeta),
      );
    }
    if (data.containsKey('next_renewal_at')) {
      context.handle(
        _nextRenewalAtMeta,
        nextRenewalAt.isAcceptableOrUnknown(
          data['next_renewal_at']!,
          _nextRenewalAtMeta,
        ),
      );
    }
    if (data.containsKey('previous_charge_minor')) {
      context.handle(
        _previousChargeMinorMeta,
        previousChargeMinor.isAcceptableOrUnknown(
          data['previous_charge_minor']!,
          _previousChargeMinorMeta,
        ),
      );
    }
    if (data.containsKey('is_price_hike')) {
      context.handle(
        _isPriceHikeMeta,
        isPriceHike.isAcceptableOrUnknown(
          data['is_price_hike']!,
          _isPriceHikeMeta,
        ),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Subscription map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Subscription(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      profileId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}profile_id'],
      )!,
      cardId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}card_id'],
      ),
      accountId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}account_id'],
      ),
      merchant: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}merchant'],
      )!,
      amountMinor: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}amount_minor'],
      )!,
      frequency: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}frequency'],
      )!,
      nextRenewalAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}next_renewal_at'],
      ),
      previousChargeMinor: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}previous_charge_minor'],
      ),
      isPriceHike: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_price_hike'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $SubscriptionsTable createAlias(String alias) {
    return $SubscriptionsTable(attachedDatabase, alias);
  }
}

class Subscription extends DataClass implements Insertable<Subscription> {
  final String id;
  final String profileId;
  final String? cardId;
  final String? accountId;
  final String merchant;
  final int amountMinor;
  final String frequency;
  final DateTime? nextRenewalAt;
  final int? previousChargeMinor;
  final bool isPriceHike;
  final DateTime createdAt;
  const Subscription({
    required this.id,
    required this.profileId,
    this.cardId,
    this.accountId,
    required this.merchant,
    required this.amountMinor,
    required this.frequency,
    this.nextRenewalAt,
    this.previousChargeMinor,
    required this.isPriceHike,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['profile_id'] = Variable<String>(profileId);
    if (!nullToAbsent || cardId != null) {
      map['card_id'] = Variable<String>(cardId);
    }
    if (!nullToAbsent || accountId != null) {
      map['account_id'] = Variable<String>(accountId);
    }
    map['merchant'] = Variable<String>(merchant);
    map['amount_minor'] = Variable<int>(amountMinor);
    map['frequency'] = Variable<String>(frequency);
    if (!nullToAbsent || nextRenewalAt != null) {
      map['next_renewal_at'] = Variable<DateTime>(nextRenewalAt);
    }
    if (!nullToAbsent || previousChargeMinor != null) {
      map['previous_charge_minor'] = Variable<int>(previousChargeMinor);
    }
    map['is_price_hike'] = Variable<bool>(isPriceHike);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  SubscriptionsCompanion toCompanion(bool nullToAbsent) {
    return SubscriptionsCompanion(
      id: Value(id),
      profileId: Value(profileId),
      cardId: cardId == null && nullToAbsent
          ? const Value.absent()
          : Value(cardId),
      accountId: accountId == null && nullToAbsent
          ? const Value.absent()
          : Value(accountId),
      merchant: Value(merchant),
      amountMinor: Value(amountMinor),
      frequency: Value(frequency),
      nextRenewalAt: nextRenewalAt == null && nullToAbsent
          ? const Value.absent()
          : Value(nextRenewalAt),
      previousChargeMinor: previousChargeMinor == null && nullToAbsent
          ? const Value.absent()
          : Value(previousChargeMinor),
      isPriceHike: Value(isPriceHike),
      createdAt: Value(createdAt),
    );
  }

  factory Subscription.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Subscription(
      id: serializer.fromJson<String>(json['id']),
      profileId: serializer.fromJson<String>(json['profileId']),
      cardId: serializer.fromJson<String?>(json['cardId']),
      accountId: serializer.fromJson<String?>(json['accountId']),
      merchant: serializer.fromJson<String>(json['merchant']),
      amountMinor: serializer.fromJson<int>(json['amountMinor']),
      frequency: serializer.fromJson<String>(json['frequency']),
      nextRenewalAt: serializer.fromJson<DateTime?>(json['nextRenewalAt']),
      previousChargeMinor: serializer.fromJson<int?>(
        json['previousChargeMinor'],
      ),
      isPriceHike: serializer.fromJson<bool>(json['isPriceHike']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'profileId': serializer.toJson<String>(profileId),
      'cardId': serializer.toJson<String?>(cardId),
      'accountId': serializer.toJson<String?>(accountId),
      'merchant': serializer.toJson<String>(merchant),
      'amountMinor': serializer.toJson<int>(amountMinor),
      'frequency': serializer.toJson<String>(frequency),
      'nextRenewalAt': serializer.toJson<DateTime?>(nextRenewalAt),
      'previousChargeMinor': serializer.toJson<int?>(previousChargeMinor),
      'isPriceHike': serializer.toJson<bool>(isPriceHike),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  Subscription copyWith({
    String? id,
    String? profileId,
    Value<String?> cardId = const Value.absent(),
    Value<String?> accountId = const Value.absent(),
    String? merchant,
    int? amountMinor,
    String? frequency,
    Value<DateTime?> nextRenewalAt = const Value.absent(),
    Value<int?> previousChargeMinor = const Value.absent(),
    bool? isPriceHike,
    DateTime? createdAt,
  }) => Subscription(
    id: id ?? this.id,
    profileId: profileId ?? this.profileId,
    cardId: cardId.present ? cardId.value : this.cardId,
    accountId: accountId.present ? accountId.value : this.accountId,
    merchant: merchant ?? this.merchant,
    amountMinor: amountMinor ?? this.amountMinor,
    frequency: frequency ?? this.frequency,
    nextRenewalAt: nextRenewalAt.present
        ? nextRenewalAt.value
        : this.nextRenewalAt,
    previousChargeMinor: previousChargeMinor.present
        ? previousChargeMinor.value
        : this.previousChargeMinor,
    isPriceHike: isPriceHike ?? this.isPriceHike,
    createdAt: createdAt ?? this.createdAt,
  );
  Subscription copyWithCompanion(SubscriptionsCompanion data) {
    return Subscription(
      id: data.id.present ? data.id.value : this.id,
      profileId: data.profileId.present ? data.profileId.value : this.profileId,
      cardId: data.cardId.present ? data.cardId.value : this.cardId,
      accountId: data.accountId.present ? data.accountId.value : this.accountId,
      merchant: data.merchant.present ? data.merchant.value : this.merchant,
      amountMinor: data.amountMinor.present
          ? data.amountMinor.value
          : this.amountMinor,
      frequency: data.frequency.present ? data.frequency.value : this.frequency,
      nextRenewalAt: data.nextRenewalAt.present
          ? data.nextRenewalAt.value
          : this.nextRenewalAt,
      previousChargeMinor: data.previousChargeMinor.present
          ? data.previousChargeMinor.value
          : this.previousChargeMinor,
      isPriceHike: data.isPriceHike.present
          ? data.isPriceHike.value
          : this.isPriceHike,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Subscription(')
          ..write('id: $id, ')
          ..write('profileId: $profileId, ')
          ..write('cardId: $cardId, ')
          ..write('accountId: $accountId, ')
          ..write('merchant: $merchant, ')
          ..write('amountMinor: $amountMinor, ')
          ..write('frequency: $frequency, ')
          ..write('nextRenewalAt: $nextRenewalAt, ')
          ..write('previousChargeMinor: $previousChargeMinor, ')
          ..write('isPriceHike: $isPriceHike, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    profileId,
    cardId,
    accountId,
    merchant,
    amountMinor,
    frequency,
    nextRenewalAt,
    previousChargeMinor,
    isPriceHike,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Subscription &&
          other.id == this.id &&
          other.profileId == this.profileId &&
          other.cardId == this.cardId &&
          other.accountId == this.accountId &&
          other.merchant == this.merchant &&
          other.amountMinor == this.amountMinor &&
          other.frequency == this.frequency &&
          other.nextRenewalAt == this.nextRenewalAt &&
          other.previousChargeMinor == this.previousChargeMinor &&
          other.isPriceHike == this.isPriceHike &&
          other.createdAt == this.createdAt);
}

class SubscriptionsCompanion extends UpdateCompanion<Subscription> {
  final Value<String> id;
  final Value<String> profileId;
  final Value<String?> cardId;
  final Value<String?> accountId;
  final Value<String> merchant;
  final Value<int> amountMinor;
  final Value<String> frequency;
  final Value<DateTime?> nextRenewalAt;
  final Value<int?> previousChargeMinor;
  final Value<bool> isPriceHike;
  final Value<DateTime> createdAt;
  final Value<int> rowid;
  const SubscriptionsCompanion({
    this.id = const Value.absent(),
    this.profileId = const Value.absent(),
    this.cardId = const Value.absent(),
    this.accountId = const Value.absent(),
    this.merchant = const Value.absent(),
    this.amountMinor = const Value.absent(),
    this.frequency = const Value.absent(),
    this.nextRenewalAt = const Value.absent(),
    this.previousChargeMinor = const Value.absent(),
    this.isPriceHike = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SubscriptionsCompanion.insert({
    required String id,
    required String profileId,
    this.cardId = const Value.absent(),
    this.accountId = const Value.absent(),
    required String merchant,
    required int amountMinor,
    this.frequency = const Value.absent(),
    this.nextRenewalAt = const Value.absent(),
    this.previousChargeMinor = const Value.absent(),
    this.isPriceHike = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       profileId = Value(profileId),
       merchant = Value(merchant),
       amountMinor = Value(amountMinor);
  static Insertable<Subscription> custom({
    Expression<String>? id,
    Expression<String>? profileId,
    Expression<String>? cardId,
    Expression<String>? accountId,
    Expression<String>? merchant,
    Expression<int>? amountMinor,
    Expression<String>? frequency,
    Expression<DateTime>? nextRenewalAt,
    Expression<int>? previousChargeMinor,
    Expression<bool>? isPriceHike,
    Expression<DateTime>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (profileId != null) 'profile_id': profileId,
      if (cardId != null) 'card_id': cardId,
      if (accountId != null) 'account_id': accountId,
      if (merchant != null) 'merchant': merchant,
      if (amountMinor != null) 'amount_minor': amountMinor,
      if (frequency != null) 'frequency': frequency,
      if (nextRenewalAt != null) 'next_renewal_at': nextRenewalAt,
      if (previousChargeMinor != null)
        'previous_charge_minor': previousChargeMinor,
      if (isPriceHike != null) 'is_price_hike': isPriceHike,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SubscriptionsCompanion copyWith({
    Value<String>? id,
    Value<String>? profileId,
    Value<String?>? cardId,
    Value<String?>? accountId,
    Value<String>? merchant,
    Value<int>? amountMinor,
    Value<String>? frequency,
    Value<DateTime?>? nextRenewalAt,
    Value<int?>? previousChargeMinor,
    Value<bool>? isPriceHike,
    Value<DateTime>? createdAt,
    Value<int>? rowid,
  }) {
    return SubscriptionsCompanion(
      id: id ?? this.id,
      profileId: profileId ?? this.profileId,
      cardId: cardId ?? this.cardId,
      accountId: accountId ?? this.accountId,
      merchant: merchant ?? this.merchant,
      amountMinor: amountMinor ?? this.amountMinor,
      frequency: frequency ?? this.frequency,
      nextRenewalAt: nextRenewalAt ?? this.nextRenewalAt,
      previousChargeMinor: previousChargeMinor ?? this.previousChargeMinor,
      isPriceHike: isPriceHike ?? this.isPriceHike,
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
    if (profileId.present) {
      map['profile_id'] = Variable<String>(profileId.value);
    }
    if (cardId.present) {
      map['card_id'] = Variable<String>(cardId.value);
    }
    if (accountId.present) {
      map['account_id'] = Variable<String>(accountId.value);
    }
    if (merchant.present) {
      map['merchant'] = Variable<String>(merchant.value);
    }
    if (amountMinor.present) {
      map['amount_minor'] = Variable<int>(amountMinor.value);
    }
    if (frequency.present) {
      map['frequency'] = Variable<String>(frequency.value);
    }
    if (nextRenewalAt.present) {
      map['next_renewal_at'] = Variable<DateTime>(nextRenewalAt.value);
    }
    if (previousChargeMinor.present) {
      map['previous_charge_minor'] = Variable<int>(previousChargeMinor.value);
    }
    if (isPriceHike.present) {
      map['is_price_hike'] = Variable<bool>(isPriceHike.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SubscriptionsCompanion(')
          ..write('id: $id, ')
          ..write('profileId: $profileId, ')
          ..write('cardId: $cardId, ')
          ..write('accountId: $accountId, ')
          ..write('merchant: $merchant, ')
          ..write('amountMinor: $amountMinor, ')
          ..write('frequency: $frequency, ')
          ..write('nextRenewalAt: $nextRenewalAt, ')
          ..write('previousChargeMinor: $previousChargeMinor, ')
          ..write('isPriceHike: $isPriceHike, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $EmisTable extends Emis with TableInfo<$EmisTable, Emi> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $EmisTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _profileIdMeta = const VerificationMeta(
    'profileId',
  );
  @override
  late final GeneratedColumn<String> profileId = GeneratedColumn<String>(
    'profile_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES profiles (id)',
    ),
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
  static const VerificationMeta _principalMinorMeta = const VerificationMeta(
    'principalMinor',
  );
  @override
  late final GeneratedColumn<int> principalMinor = GeneratedColumn<int>(
    'principal_minor',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _outstandingMinorMeta = const VerificationMeta(
    'outstandingMinor',
  );
  @override
  late final GeneratedColumn<int> outstandingMinor = GeneratedColumn<int>(
    'outstanding_minor',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _annualInterestBpsMeta = const VerificationMeta(
    'annualInterestBps',
  );
  @override
  late final GeneratedColumn<int> annualInterestBps = GeneratedColumn<int>(
    'annual_interest_bps',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _monthlyEmiMinorMeta = const VerificationMeta(
    'monthlyEmiMinor',
  );
  @override
  late final GeneratedColumn<int> monthlyEmiMinor = GeneratedColumn<int>(
    'monthly_emi_minor',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nextDueAtMeta = const VerificationMeta(
    'nextDueAt',
  );
  @override
  late final GeneratedColumn<DateTime> nextDueAt = GeneratedColumn<DateTime>(
    'next_due_at',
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
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    profileId,
    name,
    principalMinor,
    outstandingMinor,
    annualInterestBps,
    monthlyEmiMinor,
    nextDueAt,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'emis';
  @override
  VerificationContext validateIntegrity(
    Insertable<Emi> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('profile_id')) {
      context.handle(
        _profileIdMeta,
        profileId.isAcceptableOrUnknown(data['profile_id']!, _profileIdMeta),
      );
    } else if (isInserting) {
      context.missing(_profileIdMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('principal_minor')) {
      context.handle(
        _principalMinorMeta,
        principalMinor.isAcceptableOrUnknown(
          data['principal_minor']!,
          _principalMinorMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_principalMinorMeta);
    }
    if (data.containsKey('outstanding_minor')) {
      context.handle(
        _outstandingMinorMeta,
        outstandingMinor.isAcceptableOrUnknown(
          data['outstanding_minor']!,
          _outstandingMinorMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_outstandingMinorMeta);
    }
    if (data.containsKey('annual_interest_bps')) {
      context.handle(
        _annualInterestBpsMeta,
        annualInterestBps.isAcceptableOrUnknown(
          data['annual_interest_bps']!,
          _annualInterestBpsMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_annualInterestBpsMeta);
    }
    if (data.containsKey('monthly_emi_minor')) {
      context.handle(
        _monthlyEmiMinorMeta,
        monthlyEmiMinor.isAcceptableOrUnknown(
          data['monthly_emi_minor']!,
          _monthlyEmiMinorMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_monthlyEmiMinorMeta);
    }
    if (data.containsKey('next_due_at')) {
      context.handle(
        _nextDueAtMeta,
        nextDueAt.isAcceptableOrUnknown(data['next_due_at']!, _nextDueAtMeta),
      );
    } else if (isInserting) {
      context.missing(_nextDueAtMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Emi map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Emi(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      profileId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}profile_id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      principalMinor: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}principal_minor'],
      )!,
      outstandingMinor: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}outstanding_minor'],
      )!,
      annualInterestBps: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}annual_interest_bps'],
      )!,
      monthlyEmiMinor: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}monthly_emi_minor'],
      )!,
      nextDueAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}next_due_at'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $EmisTable createAlias(String alias) {
    return $EmisTable(attachedDatabase, alias);
  }
}

class Emi extends DataClass implements Insertable<Emi> {
  final String id;
  final String profileId;
  final String name;
  final int principalMinor;
  final int outstandingMinor;
  final int annualInterestBps;
  final int monthlyEmiMinor;
  final DateTime nextDueAt;
  final DateTime createdAt;
  const Emi({
    required this.id,
    required this.profileId,
    required this.name,
    required this.principalMinor,
    required this.outstandingMinor,
    required this.annualInterestBps,
    required this.monthlyEmiMinor,
    required this.nextDueAt,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['profile_id'] = Variable<String>(profileId);
    map['name'] = Variable<String>(name);
    map['principal_minor'] = Variable<int>(principalMinor);
    map['outstanding_minor'] = Variable<int>(outstandingMinor);
    map['annual_interest_bps'] = Variable<int>(annualInterestBps);
    map['monthly_emi_minor'] = Variable<int>(monthlyEmiMinor);
    map['next_due_at'] = Variable<DateTime>(nextDueAt);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  EmisCompanion toCompanion(bool nullToAbsent) {
    return EmisCompanion(
      id: Value(id),
      profileId: Value(profileId),
      name: Value(name),
      principalMinor: Value(principalMinor),
      outstandingMinor: Value(outstandingMinor),
      annualInterestBps: Value(annualInterestBps),
      monthlyEmiMinor: Value(monthlyEmiMinor),
      nextDueAt: Value(nextDueAt),
      createdAt: Value(createdAt),
    );
  }

  factory Emi.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Emi(
      id: serializer.fromJson<String>(json['id']),
      profileId: serializer.fromJson<String>(json['profileId']),
      name: serializer.fromJson<String>(json['name']),
      principalMinor: serializer.fromJson<int>(json['principalMinor']),
      outstandingMinor: serializer.fromJson<int>(json['outstandingMinor']),
      annualInterestBps: serializer.fromJson<int>(json['annualInterestBps']),
      monthlyEmiMinor: serializer.fromJson<int>(json['monthlyEmiMinor']),
      nextDueAt: serializer.fromJson<DateTime>(json['nextDueAt']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'profileId': serializer.toJson<String>(profileId),
      'name': serializer.toJson<String>(name),
      'principalMinor': serializer.toJson<int>(principalMinor),
      'outstandingMinor': serializer.toJson<int>(outstandingMinor),
      'annualInterestBps': serializer.toJson<int>(annualInterestBps),
      'monthlyEmiMinor': serializer.toJson<int>(monthlyEmiMinor),
      'nextDueAt': serializer.toJson<DateTime>(nextDueAt),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  Emi copyWith({
    String? id,
    String? profileId,
    String? name,
    int? principalMinor,
    int? outstandingMinor,
    int? annualInterestBps,
    int? monthlyEmiMinor,
    DateTime? nextDueAt,
    DateTime? createdAt,
  }) => Emi(
    id: id ?? this.id,
    profileId: profileId ?? this.profileId,
    name: name ?? this.name,
    principalMinor: principalMinor ?? this.principalMinor,
    outstandingMinor: outstandingMinor ?? this.outstandingMinor,
    annualInterestBps: annualInterestBps ?? this.annualInterestBps,
    monthlyEmiMinor: monthlyEmiMinor ?? this.monthlyEmiMinor,
    nextDueAt: nextDueAt ?? this.nextDueAt,
    createdAt: createdAt ?? this.createdAt,
  );
  Emi copyWithCompanion(EmisCompanion data) {
    return Emi(
      id: data.id.present ? data.id.value : this.id,
      profileId: data.profileId.present ? data.profileId.value : this.profileId,
      name: data.name.present ? data.name.value : this.name,
      principalMinor: data.principalMinor.present
          ? data.principalMinor.value
          : this.principalMinor,
      outstandingMinor: data.outstandingMinor.present
          ? data.outstandingMinor.value
          : this.outstandingMinor,
      annualInterestBps: data.annualInterestBps.present
          ? data.annualInterestBps.value
          : this.annualInterestBps,
      monthlyEmiMinor: data.monthlyEmiMinor.present
          ? data.monthlyEmiMinor.value
          : this.monthlyEmiMinor,
      nextDueAt: data.nextDueAt.present ? data.nextDueAt.value : this.nextDueAt,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Emi(')
          ..write('id: $id, ')
          ..write('profileId: $profileId, ')
          ..write('name: $name, ')
          ..write('principalMinor: $principalMinor, ')
          ..write('outstandingMinor: $outstandingMinor, ')
          ..write('annualInterestBps: $annualInterestBps, ')
          ..write('monthlyEmiMinor: $monthlyEmiMinor, ')
          ..write('nextDueAt: $nextDueAt, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    profileId,
    name,
    principalMinor,
    outstandingMinor,
    annualInterestBps,
    monthlyEmiMinor,
    nextDueAt,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Emi &&
          other.id == this.id &&
          other.profileId == this.profileId &&
          other.name == this.name &&
          other.principalMinor == this.principalMinor &&
          other.outstandingMinor == this.outstandingMinor &&
          other.annualInterestBps == this.annualInterestBps &&
          other.monthlyEmiMinor == this.monthlyEmiMinor &&
          other.nextDueAt == this.nextDueAt &&
          other.createdAt == this.createdAt);
}

class EmisCompanion extends UpdateCompanion<Emi> {
  final Value<String> id;
  final Value<String> profileId;
  final Value<String> name;
  final Value<int> principalMinor;
  final Value<int> outstandingMinor;
  final Value<int> annualInterestBps;
  final Value<int> monthlyEmiMinor;
  final Value<DateTime> nextDueAt;
  final Value<DateTime> createdAt;
  final Value<int> rowid;
  const EmisCompanion({
    this.id = const Value.absent(),
    this.profileId = const Value.absent(),
    this.name = const Value.absent(),
    this.principalMinor = const Value.absent(),
    this.outstandingMinor = const Value.absent(),
    this.annualInterestBps = const Value.absent(),
    this.monthlyEmiMinor = const Value.absent(),
    this.nextDueAt = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  EmisCompanion.insert({
    required String id,
    required String profileId,
    required String name,
    required int principalMinor,
    required int outstandingMinor,
    required int annualInterestBps,
    required int monthlyEmiMinor,
    required DateTime nextDueAt,
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       profileId = Value(profileId),
       name = Value(name),
       principalMinor = Value(principalMinor),
       outstandingMinor = Value(outstandingMinor),
       annualInterestBps = Value(annualInterestBps),
       monthlyEmiMinor = Value(monthlyEmiMinor),
       nextDueAt = Value(nextDueAt);
  static Insertable<Emi> custom({
    Expression<String>? id,
    Expression<String>? profileId,
    Expression<String>? name,
    Expression<int>? principalMinor,
    Expression<int>? outstandingMinor,
    Expression<int>? annualInterestBps,
    Expression<int>? monthlyEmiMinor,
    Expression<DateTime>? nextDueAt,
    Expression<DateTime>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (profileId != null) 'profile_id': profileId,
      if (name != null) 'name': name,
      if (principalMinor != null) 'principal_minor': principalMinor,
      if (outstandingMinor != null) 'outstanding_minor': outstandingMinor,
      if (annualInterestBps != null) 'annual_interest_bps': annualInterestBps,
      if (monthlyEmiMinor != null) 'monthly_emi_minor': monthlyEmiMinor,
      if (nextDueAt != null) 'next_due_at': nextDueAt,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  EmisCompanion copyWith({
    Value<String>? id,
    Value<String>? profileId,
    Value<String>? name,
    Value<int>? principalMinor,
    Value<int>? outstandingMinor,
    Value<int>? annualInterestBps,
    Value<int>? monthlyEmiMinor,
    Value<DateTime>? nextDueAt,
    Value<DateTime>? createdAt,
    Value<int>? rowid,
  }) {
    return EmisCompanion(
      id: id ?? this.id,
      profileId: profileId ?? this.profileId,
      name: name ?? this.name,
      principalMinor: principalMinor ?? this.principalMinor,
      outstandingMinor: outstandingMinor ?? this.outstandingMinor,
      annualInterestBps: annualInterestBps ?? this.annualInterestBps,
      monthlyEmiMinor: monthlyEmiMinor ?? this.monthlyEmiMinor,
      nextDueAt: nextDueAt ?? this.nextDueAt,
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
    if (profileId.present) {
      map['profile_id'] = Variable<String>(profileId.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (principalMinor.present) {
      map['principal_minor'] = Variable<int>(principalMinor.value);
    }
    if (outstandingMinor.present) {
      map['outstanding_minor'] = Variable<int>(outstandingMinor.value);
    }
    if (annualInterestBps.present) {
      map['annual_interest_bps'] = Variable<int>(annualInterestBps.value);
    }
    if (monthlyEmiMinor.present) {
      map['monthly_emi_minor'] = Variable<int>(monthlyEmiMinor.value);
    }
    if (nextDueAt.present) {
      map['next_due_at'] = Variable<DateTime>(nextDueAt.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('EmisCompanion(')
          ..write('id: $id, ')
          ..write('profileId: $profileId, ')
          ..write('name: $name, ')
          ..write('principalMinor: $principalMinor, ')
          ..write('outstandingMinor: $outstandingMinor, ')
          ..write('annualInterestBps: $annualInterestBps, ')
          ..write('monthlyEmiMinor: $monthlyEmiMinor, ')
          ..write('nextDueAt: $nextDueAt, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PreferencesTableTable extends PreferencesTable
    with TableInfo<$PreferencesTableTable, PreferencesTableData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PreferencesTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _activeProfileIdMeta = const VerificationMeta(
    'activeProfileId',
  );
  @override
  late final GeneratedColumn<String> activeProfileId = GeneratedColumn<String>(
    'active_profile_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _autoLockMinutesMeta = const VerificationMeta(
    'autoLockMinutes',
  );
  @override
  late final GeneratedColumn<String> autoLockMinutes = GeneratedColumn<String>(
    'auto_lock_minutes',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('3'),
  );
  static const VerificationMeta _privacyModeMeta = const VerificationMeta(
    'privacyMode',
  );
  @override
  late final GeneratedColumn<bool> privacyMode = GeneratedColumn<bool>(
    'privacy_mode',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("privacy_mode" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _notificationsEnabledMeta =
      const VerificationMeta('notificationsEnabled');
  @override
  late final GeneratedColumn<bool> notificationsEnabled = GeneratedColumn<bool>(
    'notifications_enabled',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("notifications_enabled" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _densityMeta = const VerificationMeta(
    'density',
  );
  @override
  late final GeneratedColumn<String> density = GeneratedColumn<String>(
    'density',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('comfortable'),
  );
  static const VerificationMeta _currencyMeta = const VerificationMeta(
    'currency',
  );
  @override
  late final GeneratedColumn<String> currency = GeneratedColumn<String>(
    'currency',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('INR'),
  );
  static const VerificationMeta _localInsightsMeta = const VerificationMeta(
    'localInsights',
  );
  @override
  late final GeneratedColumn<bool> localInsights = GeneratedColumn<bool>(
    'local_insights',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("local_insights" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _ambientLightMeta = const VerificationMeta(
    'ambientLight',
  );
  @override
  late final GeneratedColumn<bool> ambientLight = GeneratedColumn<bool>(
    'ambient_light',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("ambient_light" IN (0, 1))',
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
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    activeProfileId,
    autoLockMinutes,
    privacyMode,
    notificationsEnabled,
    density,
    currency,
    localInsights,
    ambientLight,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'preferences_table';
  @override
  VerificationContext validateIntegrity(
    Insertable<PreferencesTableData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('active_profile_id')) {
      context.handle(
        _activeProfileIdMeta,
        activeProfileId.isAcceptableOrUnknown(
          data['active_profile_id']!,
          _activeProfileIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_activeProfileIdMeta);
    }
    if (data.containsKey('auto_lock_minutes')) {
      context.handle(
        _autoLockMinutesMeta,
        autoLockMinutes.isAcceptableOrUnknown(
          data['auto_lock_minutes']!,
          _autoLockMinutesMeta,
        ),
      );
    }
    if (data.containsKey('privacy_mode')) {
      context.handle(
        _privacyModeMeta,
        privacyMode.isAcceptableOrUnknown(
          data['privacy_mode']!,
          _privacyModeMeta,
        ),
      );
    }
    if (data.containsKey('notifications_enabled')) {
      context.handle(
        _notificationsEnabledMeta,
        notificationsEnabled.isAcceptableOrUnknown(
          data['notifications_enabled']!,
          _notificationsEnabledMeta,
        ),
      );
    }
    if (data.containsKey('density')) {
      context.handle(
        _densityMeta,
        density.isAcceptableOrUnknown(data['density']!, _densityMeta),
      );
    }
    if (data.containsKey('currency')) {
      context.handle(
        _currencyMeta,
        currency.isAcceptableOrUnknown(data['currency']!, _currencyMeta),
      );
    }
    if (data.containsKey('local_insights')) {
      context.handle(
        _localInsightsMeta,
        localInsights.isAcceptableOrUnknown(
          data['local_insights']!,
          _localInsightsMeta,
        ),
      );
    }
    if (data.containsKey('ambient_light')) {
      context.handle(
        _ambientLightMeta,
        ambientLight.isAcceptableOrUnknown(
          data['ambient_light']!,
          _ambientLightMeta,
        ),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PreferencesTableData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PreferencesTableData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      activeProfileId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}active_profile_id'],
      )!,
      autoLockMinutes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}auto_lock_minutes'],
      )!,
      privacyMode: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}privacy_mode'],
      )!,
      notificationsEnabled: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}notifications_enabled'],
      )!,
      density: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}density'],
      )!,
      currency: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}currency'],
      )!,
      localInsights: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}local_insights'],
      )!,
      ambientLight: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}ambient_light'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $PreferencesTableTable createAlias(String alias) {
    return $PreferencesTableTable(attachedDatabase, alias);
  }
}

class PreferencesTableData extends DataClass
    implements Insertable<PreferencesTableData> {
  final String id;
  final String activeProfileId;
  final String autoLockMinutes;
  final bool privacyMode;
  final bool notificationsEnabled;
  final String density;
  final String currency;
  final bool localInsights;
  final bool ambientLight;
  final DateTime createdAt;
  const PreferencesTableData({
    required this.id,
    required this.activeProfileId,
    required this.autoLockMinutes,
    required this.privacyMode,
    required this.notificationsEnabled,
    required this.density,
    required this.currency,
    required this.localInsights,
    required this.ambientLight,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['active_profile_id'] = Variable<String>(activeProfileId);
    map['auto_lock_minutes'] = Variable<String>(autoLockMinutes);
    map['privacy_mode'] = Variable<bool>(privacyMode);
    map['notifications_enabled'] = Variable<bool>(notificationsEnabled);
    map['density'] = Variable<String>(density);
    map['currency'] = Variable<String>(currency);
    map['local_insights'] = Variable<bool>(localInsights);
    map['ambient_light'] = Variable<bool>(ambientLight);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  PreferencesTableCompanion toCompanion(bool nullToAbsent) {
    return PreferencesTableCompanion(
      id: Value(id),
      activeProfileId: Value(activeProfileId),
      autoLockMinutes: Value(autoLockMinutes),
      privacyMode: Value(privacyMode),
      notificationsEnabled: Value(notificationsEnabled),
      density: Value(density),
      currency: Value(currency),
      localInsights: Value(localInsights),
      ambientLight: Value(ambientLight),
      createdAt: Value(createdAt),
    );
  }

  factory PreferencesTableData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PreferencesTableData(
      id: serializer.fromJson<String>(json['id']),
      activeProfileId: serializer.fromJson<String>(json['activeProfileId']),
      autoLockMinutes: serializer.fromJson<String>(json['autoLockMinutes']),
      privacyMode: serializer.fromJson<bool>(json['privacyMode']),
      notificationsEnabled: serializer.fromJson<bool>(
        json['notificationsEnabled'],
      ),
      density: serializer.fromJson<String>(json['density']),
      currency: serializer.fromJson<String>(json['currency']),
      localInsights: serializer.fromJson<bool>(json['localInsights']),
      ambientLight: serializer.fromJson<bool>(json['ambientLight']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'activeProfileId': serializer.toJson<String>(activeProfileId),
      'autoLockMinutes': serializer.toJson<String>(autoLockMinutes),
      'privacyMode': serializer.toJson<bool>(privacyMode),
      'notificationsEnabled': serializer.toJson<bool>(notificationsEnabled),
      'density': serializer.toJson<String>(density),
      'currency': serializer.toJson<String>(currency),
      'localInsights': serializer.toJson<bool>(localInsights),
      'ambientLight': serializer.toJson<bool>(ambientLight),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  PreferencesTableData copyWith({
    String? id,
    String? activeProfileId,
    String? autoLockMinutes,
    bool? privacyMode,
    bool? notificationsEnabled,
    String? density,
    String? currency,
    bool? localInsights,
    bool? ambientLight,
    DateTime? createdAt,
  }) => PreferencesTableData(
    id: id ?? this.id,
    activeProfileId: activeProfileId ?? this.activeProfileId,
    autoLockMinutes: autoLockMinutes ?? this.autoLockMinutes,
    privacyMode: privacyMode ?? this.privacyMode,
    notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
    density: density ?? this.density,
    currency: currency ?? this.currency,
    localInsights: localInsights ?? this.localInsights,
    ambientLight: ambientLight ?? this.ambientLight,
    createdAt: createdAt ?? this.createdAt,
  );
  PreferencesTableData copyWithCompanion(PreferencesTableCompanion data) {
    return PreferencesTableData(
      id: data.id.present ? data.id.value : this.id,
      activeProfileId: data.activeProfileId.present
          ? data.activeProfileId.value
          : this.activeProfileId,
      autoLockMinutes: data.autoLockMinutes.present
          ? data.autoLockMinutes.value
          : this.autoLockMinutes,
      privacyMode: data.privacyMode.present
          ? data.privacyMode.value
          : this.privacyMode,
      notificationsEnabled: data.notificationsEnabled.present
          ? data.notificationsEnabled.value
          : this.notificationsEnabled,
      density: data.density.present ? data.density.value : this.density,
      currency: data.currency.present ? data.currency.value : this.currency,
      localInsights: data.localInsights.present
          ? data.localInsights.value
          : this.localInsights,
      ambientLight: data.ambientLight.present
          ? data.ambientLight.value
          : this.ambientLight,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PreferencesTableData(')
          ..write('id: $id, ')
          ..write('activeProfileId: $activeProfileId, ')
          ..write('autoLockMinutes: $autoLockMinutes, ')
          ..write('privacyMode: $privacyMode, ')
          ..write('notificationsEnabled: $notificationsEnabled, ')
          ..write('density: $density, ')
          ..write('currency: $currency, ')
          ..write('localInsights: $localInsights, ')
          ..write('ambientLight: $ambientLight, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    activeProfileId,
    autoLockMinutes,
    privacyMode,
    notificationsEnabled,
    density,
    currency,
    localInsights,
    ambientLight,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PreferencesTableData &&
          other.id == this.id &&
          other.activeProfileId == this.activeProfileId &&
          other.autoLockMinutes == this.autoLockMinutes &&
          other.privacyMode == this.privacyMode &&
          other.notificationsEnabled == this.notificationsEnabled &&
          other.density == this.density &&
          other.currency == this.currency &&
          other.localInsights == this.localInsights &&
          other.ambientLight == this.ambientLight &&
          other.createdAt == this.createdAt);
}

class PreferencesTableCompanion extends UpdateCompanion<PreferencesTableData> {
  final Value<String> id;
  final Value<String> activeProfileId;
  final Value<String> autoLockMinutes;
  final Value<bool> privacyMode;
  final Value<bool> notificationsEnabled;
  final Value<String> density;
  final Value<String> currency;
  final Value<bool> localInsights;
  final Value<bool> ambientLight;
  final Value<DateTime> createdAt;
  final Value<int> rowid;
  const PreferencesTableCompanion({
    this.id = const Value.absent(),
    this.activeProfileId = const Value.absent(),
    this.autoLockMinutes = const Value.absent(),
    this.privacyMode = const Value.absent(),
    this.notificationsEnabled = const Value.absent(),
    this.density = const Value.absent(),
    this.currency = const Value.absent(),
    this.localInsights = const Value.absent(),
    this.ambientLight = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PreferencesTableCompanion.insert({
    required String id,
    required String activeProfileId,
    this.autoLockMinutes = const Value.absent(),
    this.privacyMode = const Value.absent(),
    this.notificationsEnabled = const Value.absent(),
    this.density = const Value.absent(),
    this.currency = const Value.absent(),
    this.localInsights = const Value.absent(),
    this.ambientLight = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       activeProfileId = Value(activeProfileId);
  static Insertable<PreferencesTableData> custom({
    Expression<String>? id,
    Expression<String>? activeProfileId,
    Expression<String>? autoLockMinutes,
    Expression<bool>? privacyMode,
    Expression<bool>? notificationsEnabled,
    Expression<String>? density,
    Expression<String>? currency,
    Expression<bool>? localInsights,
    Expression<bool>? ambientLight,
    Expression<DateTime>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (activeProfileId != null) 'active_profile_id': activeProfileId,
      if (autoLockMinutes != null) 'auto_lock_minutes': autoLockMinutes,
      if (privacyMode != null) 'privacy_mode': privacyMode,
      if (notificationsEnabled != null)
        'notifications_enabled': notificationsEnabled,
      if (density != null) 'density': density,
      if (currency != null) 'currency': currency,
      if (localInsights != null) 'local_insights': localInsights,
      if (ambientLight != null) 'ambient_light': ambientLight,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PreferencesTableCompanion copyWith({
    Value<String>? id,
    Value<String>? activeProfileId,
    Value<String>? autoLockMinutes,
    Value<bool>? privacyMode,
    Value<bool>? notificationsEnabled,
    Value<String>? density,
    Value<String>? currency,
    Value<bool>? localInsights,
    Value<bool>? ambientLight,
    Value<DateTime>? createdAt,
    Value<int>? rowid,
  }) {
    return PreferencesTableCompanion(
      id: id ?? this.id,
      activeProfileId: activeProfileId ?? this.activeProfileId,
      autoLockMinutes: autoLockMinutes ?? this.autoLockMinutes,
      privacyMode: privacyMode ?? this.privacyMode,
      notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
      density: density ?? this.density,
      currency: currency ?? this.currency,
      localInsights: localInsights ?? this.localInsights,
      ambientLight: ambientLight ?? this.ambientLight,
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
    if (activeProfileId.present) {
      map['active_profile_id'] = Variable<String>(activeProfileId.value);
    }
    if (autoLockMinutes.present) {
      map['auto_lock_minutes'] = Variable<String>(autoLockMinutes.value);
    }
    if (privacyMode.present) {
      map['privacy_mode'] = Variable<bool>(privacyMode.value);
    }
    if (notificationsEnabled.present) {
      map['notifications_enabled'] = Variable<bool>(notificationsEnabled.value);
    }
    if (density.present) {
      map['density'] = Variable<String>(density.value);
    }
    if (currency.present) {
      map['currency'] = Variable<String>(currency.value);
    }
    if (localInsights.present) {
      map['local_insights'] = Variable<bool>(localInsights.value);
    }
    if (ambientLight.present) {
      map['ambient_light'] = Variable<bool>(ambientLight.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PreferencesTableCompanion(')
          ..write('id: $id, ')
          ..write('activeProfileId: $activeProfileId, ')
          ..write('autoLockMinutes: $autoLockMinutes, ')
          ..write('privacyMode: $privacyMode, ')
          ..write('notificationsEnabled: $notificationsEnabled, ')
          ..write('density: $density, ')
          ..write('currency: $currency, ')
          ..write('localInsights: $localInsights, ')
          ..write('ambientLight: $ambientLight, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $NotificationCandidatesTable extends NotificationCandidates
    with TableInfo<$NotificationCandidatesTable, NotificationCandidate> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $NotificationCandidatesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _packageNameMeta = const VerificationMeta(
    'packageName',
  );
  @override
  late final GeneratedColumn<String> packageName = GeneratedColumn<String>(
    'package_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _bodyMeta = const VerificationMeta('body');
  @override
  late final GeneratedColumn<String> body = GeneratedColumn<String>(
    'body',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _postTimeMeta = const VerificationMeta(
    'postTime',
  );
  @override
  late final GeneratedColumn<DateTime> postTime = GeneratedColumn<DateTime>(
    'post_time',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _extractedAmountMinorMeta =
      const VerificationMeta('extractedAmountMinor');
  @override
  late final GeneratedColumn<int> extractedAmountMinor = GeneratedColumn<int>(
    'extracted_amount_minor',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _extractedMerchantMeta = const VerificationMeta(
    'extractedMerchant',
  );
  @override
  late final GeneratedColumn<String> extractedMerchant =
      GeneratedColumn<String>(
        'extracted_merchant',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _extractedDirectionMeta =
      const VerificationMeta('extractedDirection');
  @override
  late final GeneratedColumn<String> extractedDirection =
      GeneratedColumn<String>(
        'extracted_direction',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _extractedAccountSuffixMeta =
      const VerificationMeta('extractedAccountSuffix');
  @override
  late final GeneratedColumn<String> extractedAccountSuffix =
      GeneratedColumn<String>(
        'extracted_account_suffix',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _refIdMeta = const VerificationMeta('refId');
  @override
  late final GeneratedColumn<String> refId = GeneratedColumn<String>(
    'ref_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('pending'),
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
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    packageName,
    title,
    body,
    postTime,
    extractedAmountMinor,
    extractedMerchant,
    extractedDirection,
    extractedAccountSuffix,
    refId,
    status,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'notification_candidates';
  @override
  VerificationContext validateIntegrity(
    Insertable<NotificationCandidate> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('package_name')) {
      context.handle(
        _packageNameMeta,
        packageName.isAcceptableOrUnknown(
          data['package_name']!,
          _packageNameMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_packageNameMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('body')) {
      context.handle(
        _bodyMeta,
        body.isAcceptableOrUnknown(data['body']!, _bodyMeta),
      );
    } else if (isInserting) {
      context.missing(_bodyMeta);
    }
    if (data.containsKey('post_time')) {
      context.handle(
        _postTimeMeta,
        postTime.isAcceptableOrUnknown(data['post_time']!, _postTimeMeta),
      );
    } else if (isInserting) {
      context.missing(_postTimeMeta);
    }
    if (data.containsKey('extracted_amount_minor')) {
      context.handle(
        _extractedAmountMinorMeta,
        extractedAmountMinor.isAcceptableOrUnknown(
          data['extracted_amount_minor']!,
          _extractedAmountMinorMeta,
        ),
      );
    }
    if (data.containsKey('extracted_merchant')) {
      context.handle(
        _extractedMerchantMeta,
        extractedMerchant.isAcceptableOrUnknown(
          data['extracted_merchant']!,
          _extractedMerchantMeta,
        ),
      );
    }
    if (data.containsKey('extracted_direction')) {
      context.handle(
        _extractedDirectionMeta,
        extractedDirection.isAcceptableOrUnknown(
          data['extracted_direction']!,
          _extractedDirectionMeta,
        ),
      );
    }
    if (data.containsKey('extracted_account_suffix')) {
      context.handle(
        _extractedAccountSuffixMeta,
        extractedAccountSuffix.isAcceptableOrUnknown(
          data['extracted_account_suffix']!,
          _extractedAccountSuffixMeta,
        ),
      );
    }
    if (data.containsKey('ref_id')) {
      context.handle(
        _refIdMeta,
        refId.isAcceptableOrUnknown(data['ref_id']!, _refIdMeta),
      );
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  NotificationCandidate map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return NotificationCandidate(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      packageName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}package_name'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      body: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}body'],
      )!,
      postTime: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}post_time'],
      )!,
      extractedAmountMinor: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}extracted_amount_minor'],
      ),
      extractedMerchant: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}extracted_merchant'],
      ),
      extractedDirection: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}extracted_direction'],
      ),
      extractedAccountSuffix: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}extracted_account_suffix'],
      ),
      refId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}ref_id'],
      ),
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $NotificationCandidatesTable createAlias(String alias) {
    return $NotificationCandidatesTable(attachedDatabase, alias);
  }
}

class NotificationCandidate extends DataClass
    implements Insertable<NotificationCandidate> {
  final String id;
  final String packageName;
  final String title;
  final String body;
  final DateTime postTime;
  final int? extractedAmountMinor;
  final String? extractedMerchant;
  final String? extractedDirection;
  final String? extractedAccountSuffix;
  final String? refId;
  final String status;
  final DateTime createdAt;
  const NotificationCandidate({
    required this.id,
    required this.packageName,
    required this.title,
    required this.body,
    required this.postTime,
    this.extractedAmountMinor,
    this.extractedMerchant,
    this.extractedDirection,
    this.extractedAccountSuffix,
    this.refId,
    required this.status,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['package_name'] = Variable<String>(packageName);
    map['title'] = Variable<String>(title);
    map['body'] = Variable<String>(body);
    map['post_time'] = Variable<DateTime>(postTime);
    if (!nullToAbsent || extractedAmountMinor != null) {
      map['extracted_amount_minor'] = Variable<int>(extractedAmountMinor);
    }
    if (!nullToAbsent || extractedMerchant != null) {
      map['extracted_merchant'] = Variable<String>(extractedMerchant);
    }
    if (!nullToAbsent || extractedDirection != null) {
      map['extracted_direction'] = Variable<String>(extractedDirection);
    }
    if (!nullToAbsent || extractedAccountSuffix != null) {
      map['extracted_account_suffix'] = Variable<String>(
        extractedAccountSuffix,
      );
    }
    if (!nullToAbsent || refId != null) {
      map['ref_id'] = Variable<String>(refId);
    }
    map['status'] = Variable<String>(status);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  NotificationCandidatesCompanion toCompanion(bool nullToAbsent) {
    return NotificationCandidatesCompanion(
      id: Value(id),
      packageName: Value(packageName),
      title: Value(title),
      body: Value(body),
      postTime: Value(postTime),
      extractedAmountMinor: extractedAmountMinor == null && nullToAbsent
          ? const Value.absent()
          : Value(extractedAmountMinor),
      extractedMerchant: extractedMerchant == null && nullToAbsent
          ? const Value.absent()
          : Value(extractedMerchant),
      extractedDirection: extractedDirection == null && nullToAbsent
          ? const Value.absent()
          : Value(extractedDirection),
      extractedAccountSuffix: extractedAccountSuffix == null && nullToAbsent
          ? const Value.absent()
          : Value(extractedAccountSuffix),
      refId: refId == null && nullToAbsent
          ? const Value.absent()
          : Value(refId),
      status: Value(status),
      createdAt: Value(createdAt),
    );
  }

  factory NotificationCandidate.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return NotificationCandidate(
      id: serializer.fromJson<String>(json['id']),
      packageName: serializer.fromJson<String>(json['packageName']),
      title: serializer.fromJson<String>(json['title']),
      body: serializer.fromJson<String>(json['body']),
      postTime: serializer.fromJson<DateTime>(json['postTime']),
      extractedAmountMinor: serializer.fromJson<int?>(
        json['extractedAmountMinor'],
      ),
      extractedMerchant: serializer.fromJson<String?>(
        json['extractedMerchant'],
      ),
      extractedDirection: serializer.fromJson<String?>(
        json['extractedDirection'],
      ),
      extractedAccountSuffix: serializer.fromJson<String?>(
        json['extractedAccountSuffix'],
      ),
      refId: serializer.fromJson<String?>(json['refId']),
      status: serializer.fromJson<String>(json['status']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'packageName': serializer.toJson<String>(packageName),
      'title': serializer.toJson<String>(title),
      'body': serializer.toJson<String>(body),
      'postTime': serializer.toJson<DateTime>(postTime),
      'extractedAmountMinor': serializer.toJson<int?>(extractedAmountMinor),
      'extractedMerchant': serializer.toJson<String?>(extractedMerchant),
      'extractedDirection': serializer.toJson<String?>(extractedDirection),
      'extractedAccountSuffix': serializer.toJson<String?>(
        extractedAccountSuffix,
      ),
      'refId': serializer.toJson<String?>(refId),
      'status': serializer.toJson<String>(status),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  NotificationCandidate copyWith({
    String? id,
    String? packageName,
    String? title,
    String? body,
    DateTime? postTime,
    Value<int?> extractedAmountMinor = const Value.absent(),
    Value<String?> extractedMerchant = const Value.absent(),
    Value<String?> extractedDirection = const Value.absent(),
    Value<String?> extractedAccountSuffix = const Value.absent(),
    Value<String?> refId = const Value.absent(),
    String? status,
    DateTime? createdAt,
  }) => NotificationCandidate(
    id: id ?? this.id,
    packageName: packageName ?? this.packageName,
    title: title ?? this.title,
    body: body ?? this.body,
    postTime: postTime ?? this.postTime,
    extractedAmountMinor: extractedAmountMinor.present
        ? extractedAmountMinor.value
        : this.extractedAmountMinor,
    extractedMerchant: extractedMerchant.present
        ? extractedMerchant.value
        : this.extractedMerchant,
    extractedDirection: extractedDirection.present
        ? extractedDirection.value
        : this.extractedDirection,
    extractedAccountSuffix: extractedAccountSuffix.present
        ? extractedAccountSuffix.value
        : this.extractedAccountSuffix,
    refId: refId.present ? refId.value : this.refId,
    status: status ?? this.status,
    createdAt: createdAt ?? this.createdAt,
  );
  NotificationCandidate copyWithCompanion(
    NotificationCandidatesCompanion data,
  ) {
    return NotificationCandidate(
      id: data.id.present ? data.id.value : this.id,
      packageName: data.packageName.present
          ? data.packageName.value
          : this.packageName,
      title: data.title.present ? data.title.value : this.title,
      body: data.body.present ? data.body.value : this.body,
      postTime: data.postTime.present ? data.postTime.value : this.postTime,
      extractedAmountMinor: data.extractedAmountMinor.present
          ? data.extractedAmountMinor.value
          : this.extractedAmountMinor,
      extractedMerchant: data.extractedMerchant.present
          ? data.extractedMerchant.value
          : this.extractedMerchant,
      extractedDirection: data.extractedDirection.present
          ? data.extractedDirection.value
          : this.extractedDirection,
      extractedAccountSuffix: data.extractedAccountSuffix.present
          ? data.extractedAccountSuffix.value
          : this.extractedAccountSuffix,
      refId: data.refId.present ? data.refId.value : this.refId,
      status: data.status.present ? data.status.value : this.status,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('NotificationCandidate(')
          ..write('id: $id, ')
          ..write('packageName: $packageName, ')
          ..write('title: $title, ')
          ..write('body: $body, ')
          ..write('postTime: $postTime, ')
          ..write('extractedAmountMinor: $extractedAmountMinor, ')
          ..write('extractedMerchant: $extractedMerchant, ')
          ..write('extractedDirection: $extractedDirection, ')
          ..write('extractedAccountSuffix: $extractedAccountSuffix, ')
          ..write('refId: $refId, ')
          ..write('status: $status, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    packageName,
    title,
    body,
    postTime,
    extractedAmountMinor,
    extractedMerchant,
    extractedDirection,
    extractedAccountSuffix,
    refId,
    status,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is NotificationCandidate &&
          other.id == this.id &&
          other.packageName == this.packageName &&
          other.title == this.title &&
          other.body == this.body &&
          other.postTime == this.postTime &&
          other.extractedAmountMinor == this.extractedAmountMinor &&
          other.extractedMerchant == this.extractedMerchant &&
          other.extractedDirection == this.extractedDirection &&
          other.extractedAccountSuffix == this.extractedAccountSuffix &&
          other.refId == this.refId &&
          other.status == this.status &&
          other.createdAt == this.createdAt);
}

class NotificationCandidatesCompanion
    extends UpdateCompanion<NotificationCandidate> {
  final Value<String> id;
  final Value<String> packageName;
  final Value<String> title;
  final Value<String> body;
  final Value<DateTime> postTime;
  final Value<int?> extractedAmountMinor;
  final Value<String?> extractedMerchant;
  final Value<String?> extractedDirection;
  final Value<String?> extractedAccountSuffix;
  final Value<String?> refId;
  final Value<String> status;
  final Value<DateTime> createdAt;
  final Value<int> rowid;
  const NotificationCandidatesCompanion({
    this.id = const Value.absent(),
    this.packageName = const Value.absent(),
    this.title = const Value.absent(),
    this.body = const Value.absent(),
    this.postTime = const Value.absent(),
    this.extractedAmountMinor = const Value.absent(),
    this.extractedMerchant = const Value.absent(),
    this.extractedDirection = const Value.absent(),
    this.extractedAccountSuffix = const Value.absent(),
    this.refId = const Value.absent(),
    this.status = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  NotificationCandidatesCompanion.insert({
    required String id,
    required String packageName,
    required String title,
    required String body,
    required DateTime postTime,
    this.extractedAmountMinor = const Value.absent(),
    this.extractedMerchant = const Value.absent(),
    this.extractedDirection = const Value.absent(),
    this.extractedAccountSuffix = const Value.absent(),
    this.refId = const Value.absent(),
    this.status = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       packageName = Value(packageName),
       title = Value(title),
       body = Value(body),
       postTime = Value(postTime);
  static Insertable<NotificationCandidate> custom({
    Expression<String>? id,
    Expression<String>? packageName,
    Expression<String>? title,
    Expression<String>? body,
    Expression<DateTime>? postTime,
    Expression<int>? extractedAmountMinor,
    Expression<String>? extractedMerchant,
    Expression<String>? extractedDirection,
    Expression<String>? extractedAccountSuffix,
    Expression<String>? refId,
    Expression<String>? status,
    Expression<DateTime>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (packageName != null) 'package_name': packageName,
      if (title != null) 'title': title,
      if (body != null) 'body': body,
      if (postTime != null) 'post_time': postTime,
      if (extractedAmountMinor != null)
        'extracted_amount_minor': extractedAmountMinor,
      if (extractedMerchant != null) 'extracted_merchant': extractedMerchant,
      if (extractedDirection != null) 'extracted_direction': extractedDirection,
      if (extractedAccountSuffix != null)
        'extracted_account_suffix': extractedAccountSuffix,
      if (refId != null) 'ref_id': refId,
      if (status != null) 'status': status,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  NotificationCandidatesCompanion copyWith({
    Value<String>? id,
    Value<String>? packageName,
    Value<String>? title,
    Value<String>? body,
    Value<DateTime>? postTime,
    Value<int?>? extractedAmountMinor,
    Value<String?>? extractedMerchant,
    Value<String?>? extractedDirection,
    Value<String?>? extractedAccountSuffix,
    Value<String?>? refId,
    Value<String>? status,
    Value<DateTime>? createdAt,
    Value<int>? rowid,
  }) {
    return NotificationCandidatesCompanion(
      id: id ?? this.id,
      packageName: packageName ?? this.packageName,
      title: title ?? this.title,
      body: body ?? this.body,
      postTime: postTime ?? this.postTime,
      extractedAmountMinor: extractedAmountMinor ?? this.extractedAmountMinor,
      extractedMerchant: extractedMerchant ?? this.extractedMerchant,
      extractedDirection: extractedDirection ?? this.extractedDirection,
      extractedAccountSuffix:
          extractedAccountSuffix ?? this.extractedAccountSuffix,
      refId: refId ?? this.refId,
      status: status ?? this.status,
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
    if (packageName.present) {
      map['package_name'] = Variable<String>(packageName.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (body.present) {
      map['body'] = Variable<String>(body.value);
    }
    if (postTime.present) {
      map['post_time'] = Variable<DateTime>(postTime.value);
    }
    if (extractedAmountMinor.present) {
      map['extracted_amount_minor'] = Variable<int>(extractedAmountMinor.value);
    }
    if (extractedMerchant.present) {
      map['extracted_merchant'] = Variable<String>(extractedMerchant.value);
    }
    if (extractedDirection.present) {
      map['extracted_direction'] = Variable<String>(extractedDirection.value);
    }
    if (extractedAccountSuffix.present) {
      map['extracted_account_suffix'] = Variable<String>(
        extractedAccountSuffix.value,
      );
    }
    if (refId.present) {
      map['ref_id'] = Variable<String>(refId.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('NotificationCandidatesCompanion(')
          ..write('id: $id, ')
          ..write('packageName: $packageName, ')
          ..write('title: $title, ')
          ..write('body: $body, ')
          ..write('postTime: $postTime, ')
          ..write('extractedAmountMinor: $extractedAmountMinor, ')
          ..write('extractedMerchant: $extractedMerchant, ')
          ..write('extractedDirection: $extractedDirection, ')
          ..write('extractedAccountSuffix: $extractedAccountSuffix, ')
          ..write('refId: $refId, ')
          ..write('status: $status, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ValuationSnapshotsTable extends ValuationSnapshots
    with TableInfo<$ValuationSnapshotsTable, ValuationSnapshot> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ValuationSnapshotsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _profileIdMeta = const VerificationMeta(
    'profileId',
  );
  @override
  late final GeneratedColumn<String> profileId = GeneratedColumn<String>(
    'profile_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES profiles (id)',
    ),
  );
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<DateTime> date = GeneratedColumn<DateTime>(
    'date',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _portfolioValueMinorMeta =
      const VerificationMeta('portfolioValueMinor');
  @override
  late final GeneratedColumn<int> portfolioValueMinor = GeneratedColumn<int>(
    'portfolio_value_minor',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _netFlowMinorMeta = const VerificationMeta(
    'netFlowMinor',
  );
  @override
  late final GeneratedColumn<int> netFlowMinor = GeneratedColumn<int>(
    'net_flow_minor',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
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
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    profileId,
    date,
    portfolioValueMinor,
    netFlowMinor,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'valuation_snapshots';
  @override
  VerificationContext validateIntegrity(
    Insertable<ValuationSnapshot> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('profile_id')) {
      context.handle(
        _profileIdMeta,
        profileId.isAcceptableOrUnknown(data['profile_id']!, _profileIdMeta),
      );
    } else if (isInserting) {
      context.missing(_profileIdMeta);
    }
    if (data.containsKey('date')) {
      context.handle(
        _dateMeta,
        date.isAcceptableOrUnknown(data['date']!, _dateMeta),
      );
    } else if (isInserting) {
      context.missing(_dateMeta);
    }
    if (data.containsKey('portfolio_value_minor')) {
      context.handle(
        _portfolioValueMinorMeta,
        portfolioValueMinor.isAcceptableOrUnknown(
          data['portfolio_value_minor']!,
          _portfolioValueMinorMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_portfolioValueMinorMeta);
    }
    if (data.containsKey('net_flow_minor')) {
      context.handle(
        _netFlowMinorMeta,
        netFlowMinor.isAcceptableOrUnknown(
          data['net_flow_minor']!,
          _netFlowMinorMeta,
        ),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ValuationSnapshot map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ValuationSnapshot(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      profileId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}profile_id'],
      )!,
      date: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}date'],
      )!,
      portfolioValueMinor: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}portfolio_value_minor'],
      )!,
      netFlowMinor: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}net_flow_minor'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $ValuationSnapshotsTable createAlias(String alias) {
    return $ValuationSnapshotsTable(attachedDatabase, alias);
  }
}

class ValuationSnapshot extends DataClass
    implements Insertable<ValuationSnapshot> {
  final String id;
  final String profileId;
  final DateTime date;
  final int portfolioValueMinor;
  final int netFlowMinor;
  final DateTime createdAt;
  const ValuationSnapshot({
    required this.id,
    required this.profileId,
    required this.date,
    required this.portfolioValueMinor,
    required this.netFlowMinor,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['profile_id'] = Variable<String>(profileId);
    map['date'] = Variable<DateTime>(date);
    map['portfolio_value_minor'] = Variable<int>(portfolioValueMinor);
    map['net_flow_minor'] = Variable<int>(netFlowMinor);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  ValuationSnapshotsCompanion toCompanion(bool nullToAbsent) {
    return ValuationSnapshotsCompanion(
      id: Value(id),
      profileId: Value(profileId),
      date: Value(date),
      portfolioValueMinor: Value(portfolioValueMinor),
      netFlowMinor: Value(netFlowMinor),
      createdAt: Value(createdAt),
    );
  }

  factory ValuationSnapshot.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ValuationSnapshot(
      id: serializer.fromJson<String>(json['id']),
      profileId: serializer.fromJson<String>(json['profileId']),
      date: serializer.fromJson<DateTime>(json['date']),
      portfolioValueMinor: serializer.fromJson<int>(
        json['portfolioValueMinor'],
      ),
      netFlowMinor: serializer.fromJson<int>(json['netFlowMinor']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'profileId': serializer.toJson<String>(profileId),
      'date': serializer.toJson<DateTime>(date),
      'portfolioValueMinor': serializer.toJson<int>(portfolioValueMinor),
      'netFlowMinor': serializer.toJson<int>(netFlowMinor),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  ValuationSnapshot copyWith({
    String? id,
    String? profileId,
    DateTime? date,
    int? portfolioValueMinor,
    int? netFlowMinor,
    DateTime? createdAt,
  }) => ValuationSnapshot(
    id: id ?? this.id,
    profileId: profileId ?? this.profileId,
    date: date ?? this.date,
    portfolioValueMinor: portfolioValueMinor ?? this.portfolioValueMinor,
    netFlowMinor: netFlowMinor ?? this.netFlowMinor,
    createdAt: createdAt ?? this.createdAt,
  );
  ValuationSnapshot copyWithCompanion(ValuationSnapshotsCompanion data) {
    return ValuationSnapshot(
      id: data.id.present ? data.id.value : this.id,
      profileId: data.profileId.present ? data.profileId.value : this.profileId,
      date: data.date.present ? data.date.value : this.date,
      portfolioValueMinor: data.portfolioValueMinor.present
          ? data.portfolioValueMinor.value
          : this.portfolioValueMinor,
      netFlowMinor: data.netFlowMinor.present
          ? data.netFlowMinor.value
          : this.netFlowMinor,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ValuationSnapshot(')
          ..write('id: $id, ')
          ..write('profileId: $profileId, ')
          ..write('date: $date, ')
          ..write('portfolioValueMinor: $portfolioValueMinor, ')
          ..write('netFlowMinor: $netFlowMinor, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    profileId,
    date,
    portfolioValueMinor,
    netFlowMinor,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ValuationSnapshot &&
          other.id == this.id &&
          other.profileId == this.profileId &&
          other.date == this.date &&
          other.portfolioValueMinor == this.portfolioValueMinor &&
          other.netFlowMinor == this.netFlowMinor &&
          other.createdAt == this.createdAt);
}

class ValuationSnapshotsCompanion extends UpdateCompanion<ValuationSnapshot> {
  final Value<String> id;
  final Value<String> profileId;
  final Value<DateTime> date;
  final Value<int> portfolioValueMinor;
  final Value<int> netFlowMinor;
  final Value<DateTime> createdAt;
  final Value<int> rowid;
  const ValuationSnapshotsCompanion({
    this.id = const Value.absent(),
    this.profileId = const Value.absent(),
    this.date = const Value.absent(),
    this.portfolioValueMinor = const Value.absent(),
    this.netFlowMinor = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ValuationSnapshotsCompanion.insert({
    required String id,
    required String profileId,
    required DateTime date,
    required int portfolioValueMinor,
    this.netFlowMinor = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       profileId = Value(profileId),
       date = Value(date),
       portfolioValueMinor = Value(portfolioValueMinor);
  static Insertable<ValuationSnapshot> custom({
    Expression<String>? id,
    Expression<String>? profileId,
    Expression<DateTime>? date,
    Expression<int>? portfolioValueMinor,
    Expression<int>? netFlowMinor,
    Expression<DateTime>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (profileId != null) 'profile_id': profileId,
      if (date != null) 'date': date,
      if (portfolioValueMinor != null)
        'portfolio_value_minor': portfolioValueMinor,
      if (netFlowMinor != null) 'net_flow_minor': netFlowMinor,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ValuationSnapshotsCompanion copyWith({
    Value<String>? id,
    Value<String>? profileId,
    Value<DateTime>? date,
    Value<int>? portfolioValueMinor,
    Value<int>? netFlowMinor,
    Value<DateTime>? createdAt,
    Value<int>? rowid,
  }) {
    return ValuationSnapshotsCompanion(
      id: id ?? this.id,
      profileId: profileId ?? this.profileId,
      date: date ?? this.date,
      portfolioValueMinor: portfolioValueMinor ?? this.portfolioValueMinor,
      netFlowMinor: netFlowMinor ?? this.netFlowMinor,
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
    if (profileId.present) {
      map['profile_id'] = Variable<String>(profileId.value);
    }
    if (date.present) {
      map['date'] = Variable<DateTime>(date.value);
    }
    if (portfolioValueMinor.present) {
      map['portfolio_value_minor'] = Variable<int>(portfolioValueMinor.value);
    }
    if (netFlowMinor.present) {
      map['net_flow_minor'] = Variable<int>(netFlowMinor.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ValuationSnapshotsCompanion(')
          ..write('id: $id, ')
          ..write('profileId: $profileId, ')
          ..write('date: $date, ')
          ..write('portfolioValueMinor: $portfolioValueMinor, ')
          ..write('netFlowMinor: $netFlowMinor, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $InvestmentHoldingsTable extends InvestmentHoldings
    with TableInfo<$InvestmentHoldingsTable, InvestmentHolding> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $InvestmentHoldingsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _profileIdMeta = const VerificationMeta(
    'profileId',
  );
  @override
  late final GeneratedColumn<String> profileId = GeneratedColumn<String>(
    'profile_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES profiles (id)',
    ),
  );
  static const VerificationMeta _symbolMeta = const VerificationMeta('symbol');
  @override
  late final GeneratedColumn<String> symbol = GeneratedColumn<String>(
    'symbol',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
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
  static const VerificationMeta _exchangeMeta = const VerificationMeta(
    'exchange',
  );
  @override
  late final GeneratedColumn<String> exchange = GeneratedColumn<String>(
    'exchange',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('NSE'),
  );
  static const VerificationMeta _currencyMeta = const VerificationMeta(
    'currency',
  );
  @override
  late final GeneratedColumn<String> currency = GeneratedColumn<String>(
    'currency',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('INR'),
  );
  static const VerificationMeta _quantityMeta = const VerificationMeta(
    'quantity',
  );
  @override
  late final GeneratedColumn<double> quantity = GeneratedColumn<double>(
    'quantity',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _averagePriceMinorMeta = const VerificationMeta(
    'averagePriceMinor',
  );
  @override
  late final GeneratedColumn<int> averagePriceMinor = GeneratedColumn<int>(
    'average_price_minor',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _currentPriceMinorMeta = const VerificationMeta(
    'currentPriceMinor',
  );
  @override
  late final GeneratedColumn<int> currentPriceMinor = GeneratedColumn<int>(
    'current_price_minor',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _folioNumberMeta = const VerificationMeta(
    'folioNumber',
  );
  @override
  late final GeneratedColumn<String> folioNumber = GeneratedColumn<String>(
    'folio_number',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _schemeCodeMeta = const VerificationMeta(
    'schemeCode',
  );
  @override
  late final GeneratedColumn<String> schemeCode = GeneratedColumn<String>(
    'scheme_code',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _priceSourceMeta = const VerificationMeta(
    'priceSource',
  );
  @override
  late final GeneratedColumn<String> priceSource = GeneratedColumn<String>(
    'price_source',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('manual'),
  );
  static const VerificationMeta _investmentModeMeta = const VerificationMeta(
    'investmentMode',
  );
  @override
  late final GeneratedColumn<String> investmentMode = GeneratedColumn<String>(
    'investment_mode',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('onetime'),
  );
  static const VerificationMeta _sipAmountMinorMeta = const VerificationMeta(
    'sipAmountMinor',
  );
  @override
  late final GeneratedColumn<int> sipAmountMinor = GeneratedColumn<int>(
    'sip_amount_minor',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _stepUpPctMeta = const VerificationMeta(
    'stepUpPct',
  );
  @override
  late final GeneratedColumn<double> stepUpPct = GeneratedColumn<double>(
    'step_up_pct',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sipDayMeta = const VerificationMeta('sipDay');
  @override
  late final GeneratedColumn<int> sipDay = GeneratedColumn<int>(
    'sip_day',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sipStartDateMeta = const VerificationMeta(
    'sipStartDate',
  );
  @override
  late final GeneratedColumn<DateTime> sipStartDate = GeneratedColumn<DateTime>(
    'sip_start_date',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _purchaseDateMeta = const VerificationMeta(
    'purchaseDate',
  );
  @override
  late final GeneratedColumn<DateTime> purchaseDate = GeneratedColumn<DateTime>(
    'purchase_date',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _goldPurityMeta = const VerificationMeta(
    'goldPurity',
  );
  @override
  late final GeneratedColumn<String> goldPurity = GeneratedColumn<String>(
    'gold_purity',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _hiddenMeta = const VerificationMeta('hidden');
  @override
  late final GeneratedColumn<bool> hidden = GeneratedColumn<bool>(
    'hidden',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("hidden" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _couponRatePctMeta = const VerificationMeta(
    'couponRatePct',
  );
  @override
  late final GeneratedColumn<double> couponRatePct = GeneratedColumn<double>(
    'coupon_rate_pct',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _payoutModeMeta = const VerificationMeta(
    'payoutMode',
  );
  @override
  late final GeneratedColumn<String> payoutMode = GeneratedColumn<String>(
    'payout_mode',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _maturityAtMeta = const VerificationMeta(
    'maturityAt',
  );
  @override
  late final GeneratedColumn<DateTime> maturityAt = GeneratedColumn<DateTime>(
    'maturity_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    profileId,
    symbol,
    name,
    assetType,
    exchange,
    currency,
    quantity,
    averagePriceMinor,
    currentPriceMinor,
    folioNumber,
    schemeCode,
    priceSource,
    investmentMode,
    sipAmountMinor,
    stepUpPct,
    sipDay,
    sipStartDate,
    purchaseDate,
    goldPurity,
    hidden,
    couponRatePct,
    payoutMode,
    maturityAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'investment_holdings';
  @override
  VerificationContext validateIntegrity(
    Insertable<InvestmentHolding> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('profile_id')) {
      context.handle(
        _profileIdMeta,
        profileId.isAcceptableOrUnknown(data['profile_id']!, _profileIdMeta),
      );
    } else if (isInserting) {
      context.missing(_profileIdMeta);
    }
    if (data.containsKey('symbol')) {
      context.handle(
        _symbolMeta,
        symbol.isAcceptableOrUnknown(data['symbol']!, _symbolMeta),
      );
    } else if (isInserting) {
      context.missing(_symbolMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    }
    if (data.containsKey('asset_type')) {
      context.handle(
        _assetTypeMeta,
        assetType.isAcceptableOrUnknown(data['asset_type']!, _assetTypeMeta),
      );
    } else if (isInserting) {
      context.missing(_assetTypeMeta);
    }
    if (data.containsKey('exchange')) {
      context.handle(
        _exchangeMeta,
        exchange.isAcceptableOrUnknown(data['exchange']!, _exchangeMeta),
      );
    }
    if (data.containsKey('currency')) {
      context.handle(
        _currencyMeta,
        currency.isAcceptableOrUnknown(data['currency']!, _currencyMeta),
      );
    }
    if (data.containsKey('quantity')) {
      context.handle(
        _quantityMeta,
        quantity.isAcceptableOrUnknown(data['quantity']!, _quantityMeta),
      );
    } else if (isInserting) {
      context.missing(_quantityMeta);
    }
    if (data.containsKey('average_price_minor')) {
      context.handle(
        _averagePriceMinorMeta,
        averagePriceMinor.isAcceptableOrUnknown(
          data['average_price_minor']!,
          _averagePriceMinorMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_averagePriceMinorMeta);
    }
    if (data.containsKey('current_price_minor')) {
      context.handle(
        _currentPriceMinorMeta,
        currentPriceMinor.isAcceptableOrUnknown(
          data['current_price_minor']!,
          _currentPriceMinorMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_currentPriceMinorMeta);
    }
    if (data.containsKey('folio_number')) {
      context.handle(
        _folioNumberMeta,
        folioNumber.isAcceptableOrUnknown(
          data['folio_number']!,
          _folioNumberMeta,
        ),
      );
    }
    if (data.containsKey('scheme_code')) {
      context.handle(
        _schemeCodeMeta,
        schemeCode.isAcceptableOrUnknown(data['scheme_code']!, _schemeCodeMeta),
      );
    }
    if (data.containsKey('price_source')) {
      context.handle(
        _priceSourceMeta,
        priceSource.isAcceptableOrUnknown(
          data['price_source']!,
          _priceSourceMeta,
        ),
      );
    }
    if (data.containsKey('investment_mode')) {
      context.handle(
        _investmentModeMeta,
        investmentMode.isAcceptableOrUnknown(
          data['investment_mode']!,
          _investmentModeMeta,
        ),
      );
    }
    if (data.containsKey('sip_amount_minor')) {
      context.handle(
        _sipAmountMinorMeta,
        sipAmountMinor.isAcceptableOrUnknown(
          data['sip_amount_minor']!,
          _sipAmountMinorMeta,
        ),
      );
    }
    if (data.containsKey('step_up_pct')) {
      context.handle(
        _stepUpPctMeta,
        stepUpPct.isAcceptableOrUnknown(data['step_up_pct']!, _stepUpPctMeta),
      );
    }
    if (data.containsKey('sip_day')) {
      context.handle(
        _sipDayMeta,
        sipDay.isAcceptableOrUnknown(data['sip_day']!, _sipDayMeta),
      );
    }
    if (data.containsKey('sip_start_date')) {
      context.handle(
        _sipStartDateMeta,
        sipStartDate.isAcceptableOrUnknown(
          data['sip_start_date']!,
          _sipStartDateMeta,
        ),
      );
    }
    if (data.containsKey('purchase_date')) {
      context.handle(
        _purchaseDateMeta,
        purchaseDate.isAcceptableOrUnknown(
          data['purchase_date']!,
          _purchaseDateMeta,
        ),
      );
    }
    if (data.containsKey('gold_purity')) {
      context.handle(
        _goldPurityMeta,
        goldPurity.isAcceptableOrUnknown(data['gold_purity']!, _goldPurityMeta),
      );
    }
    if (data.containsKey('hidden')) {
      context.handle(
        _hiddenMeta,
        hidden.isAcceptableOrUnknown(data['hidden']!, _hiddenMeta),
      );
    }
    if (data.containsKey('coupon_rate_pct')) {
      context.handle(
        _couponRatePctMeta,
        couponRatePct.isAcceptableOrUnknown(
          data['coupon_rate_pct']!,
          _couponRatePctMeta,
        ),
      );
    }
    if (data.containsKey('payout_mode')) {
      context.handle(
        _payoutModeMeta,
        payoutMode.isAcceptableOrUnknown(data['payout_mode']!, _payoutModeMeta),
      );
    }
    if (data.containsKey('maturity_at')) {
      context.handle(
        _maturityAtMeta,
        maturityAt.isAcceptableOrUnknown(data['maturity_at']!, _maturityAtMeta),
      );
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
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  InvestmentHolding map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return InvestmentHolding(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      profileId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}profile_id'],
      )!,
      symbol: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}symbol'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      assetType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}asset_type'],
      )!,
      exchange: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}exchange'],
      )!,
      currency: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}currency'],
      )!,
      quantity: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}quantity'],
      )!,
      averagePriceMinor: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}average_price_minor'],
      )!,
      currentPriceMinor: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}current_price_minor'],
      )!,
      folioNumber: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}folio_number'],
      ),
      schemeCode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}scheme_code'],
      ),
      priceSource: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}price_source'],
      )!,
      investmentMode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}investment_mode'],
      )!,
      sipAmountMinor: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sip_amount_minor'],
      ),
      stepUpPct: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}step_up_pct'],
      ),
      sipDay: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sip_day'],
      ),
      sipStartDate: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}sip_start_date'],
      ),
      purchaseDate: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}purchase_date'],
      ),
      goldPurity: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}gold_purity'],
      ),
      hidden: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}hidden'],
      )!,
      couponRatePct: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}coupon_rate_pct'],
      ),
      payoutMode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}payout_mode'],
      ),
      maturityAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}maturity_at'],
      ),
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      ),
    );
  }

  @override
  $InvestmentHoldingsTable createAlias(String alias) {
    return $InvestmentHoldingsTable(attachedDatabase, alias);
  }
}

class InvestmentHolding extends DataClass
    implements Insertable<InvestmentHolding> {
  final String id;
  final String profileId;
  final String symbol;
  final String name;
  final String assetType;
  final String exchange;
  final String currency;
  final double quantity;
  final int averagePriceMinor;
  final int currentPriceMinor;
  final String? folioNumber;
  final String? schemeCode;
  final String priceSource;
  final String investmentMode;
  final int? sipAmountMinor;
  final double? stepUpPct;
  final int? sipDay;
  final DateTime? sipStartDate;
  final DateTime? purchaseDate;
  final String? goldPurity;
  final bool hidden;
  final double? couponRatePct;
  final String? payoutMode;
  final DateTime? maturityAt;
  final DateTime? updatedAt;
  const InvestmentHolding({
    required this.id,
    required this.profileId,
    required this.symbol,
    required this.name,
    required this.assetType,
    required this.exchange,
    required this.currency,
    required this.quantity,
    required this.averagePriceMinor,
    required this.currentPriceMinor,
    this.folioNumber,
    this.schemeCode,
    required this.priceSource,
    required this.investmentMode,
    this.sipAmountMinor,
    this.stepUpPct,
    this.sipDay,
    this.sipStartDate,
    this.purchaseDate,
    this.goldPurity,
    required this.hidden,
    this.couponRatePct,
    this.payoutMode,
    this.maturityAt,
    this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['profile_id'] = Variable<String>(profileId);
    map['symbol'] = Variable<String>(symbol);
    map['name'] = Variable<String>(name);
    map['asset_type'] = Variable<String>(assetType);
    map['exchange'] = Variable<String>(exchange);
    map['currency'] = Variable<String>(currency);
    map['quantity'] = Variable<double>(quantity);
    map['average_price_minor'] = Variable<int>(averagePriceMinor);
    map['current_price_minor'] = Variable<int>(currentPriceMinor);
    if (!nullToAbsent || folioNumber != null) {
      map['folio_number'] = Variable<String>(folioNumber);
    }
    if (!nullToAbsent || schemeCode != null) {
      map['scheme_code'] = Variable<String>(schemeCode);
    }
    map['price_source'] = Variable<String>(priceSource);
    map['investment_mode'] = Variable<String>(investmentMode);
    if (!nullToAbsent || sipAmountMinor != null) {
      map['sip_amount_minor'] = Variable<int>(sipAmountMinor);
    }
    if (!nullToAbsent || stepUpPct != null) {
      map['step_up_pct'] = Variable<double>(stepUpPct);
    }
    if (!nullToAbsent || sipDay != null) {
      map['sip_day'] = Variable<int>(sipDay);
    }
    if (!nullToAbsent || sipStartDate != null) {
      map['sip_start_date'] = Variable<DateTime>(sipStartDate);
    }
    if (!nullToAbsent || purchaseDate != null) {
      map['purchase_date'] = Variable<DateTime>(purchaseDate);
    }
    if (!nullToAbsent || goldPurity != null) {
      map['gold_purity'] = Variable<String>(goldPurity);
    }
    map['hidden'] = Variable<bool>(hidden);
    if (!nullToAbsent || couponRatePct != null) {
      map['coupon_rate_pct'] = Variable<double>(couponRatePct);
    }
    if (!nullToAbsent || payoutMode != null) {
      map['payout_mode'] = Variable<String>(payoutMode);
    }
    if (!nullToAbsent || maturityAt != null) {
      map['maturity_at'] = Variable<DateTime>(maturityAt);
    }
    if (!nullToAbsent || updatedAt != null) {
      map['updated_at'] = Variable<DateTime>(updatedAt);
    }
    return map;
  }

  InvestmentHoldingsCompanion toCompanion(bool nullToAbsent) {
    return InvestmentHoldingsCompanion(
      id: Value(id),
      profileId: Value(profileId),
      symbol: Value(symbol),
      name: Value(name),
      assetType: Value(assetType),
      exchange: Value(exchange),
      currency: Value(currency),
      quantity: Value(quantity),
      averagePriceMinor: Value(averagePriceMinor),
      currentPriceMinor: Value(currentPriceMinor),
      folioNumber: folioNumber == null && nullToAbsent
          ? const Value.absent()
          : Value(folioNumber),
      schemeCode: schemeCode == null && nullToAbsent
          ? const Value.absent()
          : Value(schemeCode),
      priceSource: Value(priceSource),
      investmentMode: Value(investmentMode),
      sipAmountMinor: sipAmountMinor == null && nullToAbsent
          ? const Value.absent()
          : Value(sipAmountMinor),
      stepUpPct: stepUpPct == null && nullToAbsent
          ? const Value.absent()
          : Value(stepUpPct),
      sipDay: sipDay == null && nullToAbsent
          ? const Value.absent()
          : Value(sipDay),
      sipStartDate: sipStartDate == null && nullToAbsent
          ? const Value.absent()
          : Value(sipStartDate),
      purchaseDate: purchaseDate == null && nullToAbsent
          ? const Value.absent()
          : Value(purchaseDate),
      goldPurity: goldPurity == null && nullToAbsent
          ? const Value.absent()
          : Value(goldPurity),
      hidden: Value(hidden),
      couponRatePct: couponRatePct == null && nullToAbsent
          ? const Value.absent()
          : Value(couponRatePct),
      payoutMode: payoutMode == null && nullToAbsent
          ? const Value.absent()
          : Value(payoutMode),
      maturityAt: maturityAt == null && nullToAbsent
          ? const Value.absent()
          : Value(maturityAt),
      updatedAt: updatedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(updatedAt),
    );
  }

  factory InvestmentHolding.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return InvestmentHolding(
      id: serializer.fromJson<String>(json['id']),
      profileId: serializer.fromJson<String>(json['profileId']),
      symbol: serializer.fromJson<String>(json['symbol']),
      name: serializer.fromJson<String>(json['name']),
      assetType: serializer.fromJson<String>(json['assetType']),
      exchange: serializer.fromJson<String>(json['exchange']),
      currency: serializer.fromJson<String>(json['currency']),
      quantity: serializer.fromJson<double>(json['quantity']),
      averagePriceMinor: serializer.fromJson<int>(json['averagePriceMinor']),
      currentPriceMinor: serializer.fromJson<int>(json['currentPriceMinor']),
      folioNumber: serializer.fromJson<String?>(json['folioNumber']),
      schemeCode: serializer.fromJson<String?>(json['schemeCode']),
      priceSource: serializer.fromJson<String>(json['priceSource']),
      investmentMode: serializer.fromJson<String>(json['investmentMode']),
      sipAmountMinor: serializer.fromJson<int?>(json['sipAmountMinor']),
      stepUpPct: serializer.fromJson<double?>(json['stepUpPct']),
      sipDay: serializer.fromJson<int?>(json['sipDay']),
      sipStartDate: serializer.fromJson<DateTime?>(json['sipStartDate']),
      purchaseDate: serializer.fromJson<DateTime?>(json['purchaseDate']),
      goldPurity: serializer.fromJson<String?>(json['goldPurity']),
      hidden: serializer.fromJson<bool>(json['hidden']),
      couponRatePct: serializer.fromJson<double?>(json['couponRatePct']),
      payoutMode: serializer.fromJson<String?>(json['payoutMode']),
      maturityAt: serializer.fromJson<DateTime?>(json['maturityAt']),
      updatedAt: serializer.fromJson<DateTime?>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'profileId': serializer.toJson<String>(profileId),
      'symbol': serializer.toJson<String>(symbol),
      'name': serializer.toJson<String>(name),
      'assetType': serializer.toJson<String>(assetType),
      'exchange': serializer.toJson<String>(exchange),
      'currency': serializer.toJson<String>(currency),
      'quantity': serializer.toJson<double>(quantity),
      'averagePriceMinor': serializer.toJson<int>(averagePriceMinor),
      'currentPriceMinor': serializer.toJson<int>(currentPriceMinor),
      'folioNumber': serializer.toJson<String?>(folioNumber),
      'schemeCode': serializer.toJson<String?>(schemeCode),
      'priceSource': serializer.toJson<String>(priceSource),
      'investmentMode': serializer.toJson<String>(investmentMode),
      'sipAmountMinor': serializer.toJson<int?>(sipAmountMinor),
      'stepUpPct': serializer.toJson<double?>(stepUpPct),
      'sipDay': serializer.toJson<int?>(sipDay),
      'sipStartDate': serializer.toJson<DateTime?>(sipStartDate),
      'purchaseDate': serializer.toJson<DateTime?>(purchaseDate),
      'goldPurity': serializer.toJson<String?>(goldPurity),
      'hidden': serializer.toJson<bool>(hidden),
      'couponRatePct': serializer.toJson<double?>(couponRatePct),
      'payoutMode': serializer.toJson<String?>(payoutMode),
      'maturityAt': serializer.toJson<DateTime?>(maturityAt),
      'updatedAt': serializer.toJson<DateTime?>(updatedAt),
    };
  }

  InvestmentHolding copyWith({
    String? id,
    String? profileId,
    String? symbol,
    String? name,
    String? assetType,
    String? exchange,
    String? currency,
    double? quantity,
    int? averagePriceMinor,
    int? currentPriceMinor,
    Value<String?> folioNumber = const Value.absent(),
    Value<String?> schemeCode = const Value.absent(),
    String? priceSource,
    String? investmentMode,
    Value<int?> sipAmountMinor = const Value.absent(),
    Value<double?> stepUpPct = const Value.absent(),
    Value<int?> sipDay = const Value.absent(),
    Value<DateTime?> sipStartDate = const Value.absent(),
    Value<DateTime?> purchaseDate = const Value.absent(),
    Value<String?> goldPurity = const Value.absent(),
    bool? hidden,
    Value<double?> couponRatePct = const Value.absent(),
    Value<String?> payoutMode = const Value.absent(),
    Value<DateTime?> maturityAt = const Value.absent(),
    Value<DateTime?> updatedAt = const Value.absent(),
  }) => InvestmentHolding(
    id: id ?? this.id,
    profileId: profileId ?? this.profileId,
    symbol: symbol ?? this.symbol,
    name: name ?? this.name,
    assetType: assetType ?? this.assetType,
    exchange: exchange ?? this.exchange,
    currency: currency ?? this.currency,
    quantity: quantity ?? this.quantity,
    averagePriceMinor: averagePriceMinor ?? this.averagePriceMinor,
    currentPriceMinor: currentPriceMinor ?? this.currentPriceMinor,
    folioNumber: folioNumber.present ? folioNumber.value : this.folioNumber,
    schemeCode: schemeCode.present ? schemeCode.value : this.schemeCode,
    priceSource: priceSource ?? this.priceSource,
    investmentMode: investmentMode ?? this.investmentMode,
    sipAmountMinor: sipAmountMinor.present
        ? sipAmountMinor.value
        : this.sipAmountMinor,
    stepUpPct: stepUpPct.present ? stepUpPct.value : this.stepUpPct,
    sipDay: sipDay.present ? sipDay.value : this.sipDay,
    sipStartDate: sipStartDate.present ? sipStartDate.value : this.sipStartDate,
    purchaseDate: purchaseDate.present ? purchaseDate.value : this.purchaseDate,
    goldPurity: goldPurity.present ? goldPurity.value : this.goldPurity,
    hidden: hidden ?? this.hidden,
    couponRatePct: couponRatePct.present
        ? couponRatePct.value
        : this.couponRatePct,
    payoutMode: payoutMode.present ? payoutMode.value : this.payoutMode,
    maturityAt: maturityAt.present ? maturityAt.value : this.maturityAt,
    updatedAt: updatedAt.present ? updatedAt.value : this.updatedAt,
  );
  InvestmentHolding copyWithCompanion(InvestmentHoldingsCompanion data) {
    return InvestmentHolding(
      id: data.id.present ? data.id.value : this.id,
      profileId: data.profileId.present ? data.profileId.value : this.profileId,
      symbol: data.symbol.present ? data.symbol.value : this.symbol,
      name: data.name.present ? data.name.value : this.name,
      assetType: data.assetType.present ? data.assetType.value : this.assetType,
      exchange: data.exchange.present ? data.exchange.value : this.exchange,
      currency: data.currency.present ? data.currency.value : this.currency,
      quantity: data.quantity.present ? data.quantity.value : this.quantity,
      averagePriceMinor: data.averagePriceMinor.present
          ? data.averagePriceMinor.value
          : this.averagePriceMinor,
      currentPriceMinor: data.currentPriceMinor.present
          ? data.currentPriceMinor.value
          : this.currentPriceMinor,
      folioNumber: data.folioNumber.present
          ? data.folioNumber.value
          : this.folioNumber,
      schemeCode: data.schemeCode.present
          ? data.schemeCode.value
          : this.schemeCode,
      priceSource: data.priceSource.present
          ? data.priceSource.value
          : this.priceSource,
      investmentMode: data.investmentMode.present
          ? data.investmentMode.value
          : this.investmentMode,
      sipAmountMinor: data.sipAmountMinor.present
          ? data.sipAmountMinor.value
          : this.sipAmountMinor,
      stepUpPct: data.stepUpPct.present ? data.stepUpPct.value : this.stepUpPct,
      sipDay: data.sipDay.present ? data.sipDay.value : this.sipDay,
      sipStartDate: data.sipStartDate.present
          ? data.sipStartDate.value
          : this.sipStartDate,
      purchaseDate: data.purchaseDate.present
          ? data.purchaseDate.value
          : this.purchaseDate,
      goldPurity: data.goldPurity.present
          ? data.goldPurity.value
          : this.goldPurity,
      hidden: data.hidden.present ? data.hidden.value : this.hidden,
      couponRatePct: data.couponRatePct.present
          ? data.couponRatePct.value
          : this.couponRatePct,
      payoutMode: data.payoutMode.present
          ? data.payoutMode.value
          : this.payoutMode,
      maturityAt: data.maturityAt.present
          ? data.maturityAt.value
          : this.maturityAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('InvestmentHolding(')
          ..write('id: $id, ')
          ..write('profileId: $profileId, ')
          ..write('symbol: $symbol, ')
          ..write('name: $name, ')
          ..write('assetType: $assetType, ')
          ..write('exchange: $exchange, ')
          ..write('currency: $currency, ')
          ..write('quantity: $quantity, ')
          ..write('averagePriceMinor: $averagePriceMinor, ')
          ..write('currentPriceMinor: $currentPriceMinor, ')
          ..write('folioNumber: $folioNumber, ')
          ..write('schemeCode: $schemeCode, ')
          ..write('priceSource: $priceSource, ')
          ..write('investmentMode: $investmentMode, ')
          ..write('sipAmountMinor: $sipAmountMinor, ')
          ..write('stepUpPct: $stepUpPct, ')
          ..write('sipDay: $sipDay, ')
          ..write('sipStartDate: $sipStartDate, ')
          ..write('purchaseDate: $purchaseDate, ')
          ..write('goldPurity: $goldPurity, ')
          ..write('hidden: $hidden, ')
          ..write('couponRatePct: $couponRatePct, ')
          ..write('payoutMode: $payoutMode, ')
          ..write('maturityAt: $maturityAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hashAll([
    id,
    profileId,
    symbol,
    name,
    assetType,
    exchange,
    currency,
    quantity,
    averagePriceMinor,
    currentPriceMinor,
    folioNumber,
    schemeCode,
    priceSource,
    investmentMode,
    sipAmountMinor,
    stepUpPct,
    sipDay,
    sipStartDate,
    purchaseDate,
    goldPurity,
    hidden,
    couponRatePct,
    payoutMode,
    maturityAt,
    updatedAt,
  ]);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is InvestmentHolding &&
          other.id == this.id &&
          other.profileId == this.profileId &&
          other.symbol == this.symbol &&
          other.name == this.name &&
          other.assetType == this.assetType &&
          other.exchange == this.exchange &&
          other.currency == this.currency &&
          other.quantity == this.quantity &&
          other.averagePriceMinor == this.averagePriceMinor &&
          other.currentPriceMinor == this.currentPriceMinor &&
          other.folioNumber == this.folioNumber &&
          other.schemeCode == this.schemeCode &&
          other.priceSource == this.priceSource &&
          other.investmentMode == this.investmentMode &&
          other.sipAmountMinor == this.sipAmountMinor &&
          other.stepUpPct == this.stepUpPct &&
          other.sipDay == this.sipDay &&
          other.sipStartDate == this.sipStartDate &&
          other.purchaseDate == this.purchaseDate &&
          other.goldPurity == this.goldPurity &&
          other.hidden == this.hidden &&
          other.couponRatePct == this.couponRatePct &&
          other.payoutMode == this.payoutMode &&
          other.maturityAt == this.maturityAt &&
          other.updatedAt == this.updatedAt);
}

class InvestmentHoldingsCompanion extends UpdateCompanion<InvestmentHolding> {
  final Value<String> id;
  final Value<String> profileId;
  final Value<String> symbol;
  final Value<String> name;
  final Value<String> assetType;
  final Value<String> exchange;
  final Value<String> currency;
  final Value<double> quantity;
  final Value<int> averagePriceMinor;
  final Value<int> currentPriceMinor;
  final Value<String?> folioNumber;
  final Value<String?> schemeCode;
  final Value<String> priceSource;
  final Value<String> investmentMode;
  final Value<int?> sipAmountMinor;
  final Value<double?> stepUpPct;
  final Value<int?> sipDay;
  final Value<DateTime?> sipStartDate;
  final Value<DateTime?> purchaseDate;
  final Value<String?> goldPurity;
  final Value<bool> hidden;
  final Value<double?> couponRatePct;
  final Value<String?> payoutMode;
  final Value<DateTime?> maturityAt;
  final Value<DateTime?> updatedAt;
  final Value<int> rowid;
  const InvestmentHoldingsCompanion({
    this.id = const Value.absent(),
    this.profileId = const Value.absent(),
    this.symbol = const Value.absent(),
    this.name = const Value.absent(),
    this.assetType = const Value.absent(),
    this.exchange = const Value.absent(),
    this.currency = const Value.absent(),
    this.quantity = const Value.absent(),
    this.averagePriceMinor = const Value.absent(),
    this.currentPriceMinor = const Value.absent(),
    this.folioNumber = const Value.absent(),
    this.schemeCode = const Value.absent(),
    this.priceSource = const Value.absent(),
    this.investmentMode = const Value.absent(),
    this.sipAmountMinor = const Value.absent(),
    this.stepUpPct = const Value.absent(),
    this.sipDay = const Value.absent(),
    this.sipStartDate = const Value.absent(),
    this.purchaseDate = const Value.absent(),
    this.goldPurity = const Value.absent(),
    this.hidden = const Value.absent(),
    this.couponRatePct = const Value.absent(),
    this.payoutMode = const Value.absent(),
    this.maturityAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  InvestmentHoldingsCompanion.insert({
    required String id,
    required String profileId,
    required String symbol,
    this.name = const Value.absent(),
    required String assetType,
    this.exchange = const Value.absent(),
    this.currency = const Value.absent(),
    required double quantity,
    required int averagePriceMinor,
    required int currentPriceMinor,
    this.folioNumber = const Value.absent(),
    this.schemeCode = const Value.absent(),
    this.priceSource = const Value.absent(),
    this.investmentMode = const Value.absent(),
    this.sipAmountMinor = const Value.absent(),
    this.stepUpPct = const Value.absent(),
    this.sipDay = const Value.absent(),
    this.sipStartDate = const Value.absent(),
    this.purchaseDate = const Value.absent(),
    this.goldPurity = const Value.absent(),
    this.hidden = const Value.absent(),
    this.couponRatePct = const Value.absent(),
    this.payoutMode = const Value.absent(),
    this.maturityAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       profileId = Value(profileId),
       symbol = Value(symbol),
       assetType = Value(assetType),
       quantity = Value(quantity),
       averagePriceMinor = Value(averagePriceMinor),
       currentPriceMinor = Value(currentPriceMinor);
  static Insertable<InvestmentHolding> custom({
    Expression<String>? id,
    Expression<String>? profileId,
    Expression<String>? symbol,
    Expression<String>? name,
    Expression<String>? assetType,
    Expression<String>? exchange,
    Expression<String>? currency,
    Expression<double>? quantity,
    Expression<int>? averagePriceMinor,
    Expression<int>? currentPriceMinor,
    Expression<String>? folioNumber,
    Expression<String>? schemeCode,
    Expression<String>? priceSource,
    Expression<String>? investmentMode,
    Expression<int>? sipAmountMinor,
    Expression<double>? stepUpPct,
    Expression<int>? sipDay,
    Expression<DateTime>? sipStartDate,
    Expression<DateTime>? purchaseDate,
    Expression<String>? goldPurity,
    Expression<bool>? hidden,
    Expression<double>? couponRatePct,
    Expression<String>? payoutMode,
    Expression<DateTime>? maturityAt,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (profileId != null) 'profile_id': profileId,
      if (symbol != null) 'symbol': symbol,
      if (name != null) 'name': name,
      if (assetType != null) 'asset_type': assetType,
      if (exchange != null) 'exchange': exchange,
      if (currency != null) 'currency': currency,
      if (quantity != null) 'quantity': quantity,
      if (averagePriceMinor != null) 'average_price_minor': averagePriceMinor,
      if (currentPriceMinor != null) 'current_price_minor': currentPriceMinor,
      if (folioNumber != null) 'folio_number': folioNumber,
      if (schemeCode != null) 'scheme_code': schemeCode,
      if (priceSource != null) 'price_source': priceSource,
      if (investmentMode != null) 'investment_mode': investmentMode,
      if (sipAmountMinor != null) 'sip_amount_minor': sipAmountMinor,
      if (stepUpPct != null) 'step_up_pct': stepUpPct,
      if (sipDay != null) 'sip_day': sipDay,
      if (sipStartDate != null) 'sip_start_date': sipStartDate,
      if (purchaseDate != null) 'purchase_date': purchaseDate,
      if (goldPurity != null) 'gold_purity': goldPurity,
      if (hidden != null) 'hidden': hidden,
      if (couponRatePct != null) 'coupon_rate_pct': couponRatePct,
      if (payoutMode != null) 'payout_mode': payoutMode,
      if (maturityAt != null) 'maturity_at': maturityAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  InvestmentHoldingsCompanion copyWith({
    Value<String>? id,
    Value<String>? profileId,
    Value<String>? symbol,
    Value<String>? name,
    Value<String>? assetType,
    Value<String>? exchange,
    Value<String>? currency,
    Value<double>? quantity,
    Value<int>? averagePriceMinor,
    Value<int>? currentPriceMinor,
    Value<String?>? folioNumber,
    Value<String?>? schemeCode,
    Value<String>? priceSource,
    Value<String>? investmentMode,
    Value<int?>? sipAmountMinor,
    Value<double?>? stepUpPct,
    Value<int?>? sipDay,
    Value<DateTime?>? sipStartDate,
    Value<DateTime?>? purchaseDate,
    Value<String?>? goldPurity,
    Value<bool>? hidden,
    Value<double?>? couponRatePct,
    Value<String?>? payoutMode,
    Value<DateTime?>? maturityAt,
    Value<DateTime?>? updatedAt,
    Value<int>? rowid,
  }) {
    return InvestmentHoldingsCompanion(
      id: id ?? this.id,
      profileId: profileId ?? this.profileId,
      symbol: symbol ?? this.symbol,
      name: name ?? this.name,
      assetType: assetType ?? this.assetType,
      exchange: exchange ?? this.exchange,
      currency: currency ?? this.currency,
      quantity: quantity ?? this.quantity,
      averagePriceMinor: averagePriceMinor ?? this.averagePriceMinor,
      currentPriceMinor: currentPriceMinor ?? this.currentPriceMinor,
      folioNumber: folioNumber ?? this.folioNumber,
      schemeCode: schemeCode ?? this.schemeCode,
      priceSource: priceSource ?? this.priceSource,
      investmentMode: investmentMode ?? this.investmentMode,
      sipAmountMinor: sipAmountMinor ?? this.sipAmountMinor,
      stepUpPct: stepUpPct ?? this.stepUpPct,
      sipDay: sipDay ?? this.sipDay,
      sipStartDate: sipStartDate ?? this.sipStartDate,
      purchaseDate: purchaseDate ?? this.purchaseDate,
      goldPurity: goldPurity ?? this.goldPurity,
      hidden: hidden ?? this.hidden,
      couponRatePct: couponRatePct ?? this.couponRatePct,
      payoutMode: payoutMode ?? this.payoutMode,
      maturityAt: maturityAt ?? this.maturityAt,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (profileId.present) {
      map['profile_id'] = Variable<String>(profileId.value);
    }
    if (symbol.present) {
      map['symbol'] = Variable<String>(symbol.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (assetType.present) {
      map['asset_type'] = Variable<String>(assetType.value);
    }
    if (exchange.present) {
      map['exchange'] = Variable<String>(exchange.value);
    }
    if (currency.present) {
      map['currency'] = Variable<String>(currency.value);
    }
    if (quantity.present) {
      map['quantity'] = Variable<double>(quantity.value);
    }
    if (averagePriceMinor.present) {
      map['average_price_minor'] = Variable<int>(averagePriceMinor.value);
    }
    if (currentPriceMinor.present) {
      map['current_price_minor'] = Variable<int>(currentPriceMinor.value);
    }
    if (folioNumber.present) {
      map['folio_number'] = Variable<String>(folioNumber.value);
    }
    if (schemeCode.present) {
      map['scheme_code'] = Variable<String>(schemeCode.value);
    }
    if (priceSource.present) {
      map['price_source'] = Variable<String>(priceSource.value);
    }
    if (investmentMode.present) {
      map['investment_mode'] = Variable<String>(investmentMode.value);
    }
    if (sipAmountMinor.present) {
      map['sip_amount_minor'] = Variable<int>(sipAmountMinor.value);
    }
    if (stepUpPct.present) {
      map['step_up_pct'] = Variable<double>(stepUpPct.value);
    }
    if (sipDay.present) {
      map['sip_day'] = Variable<int>(sipDay.value);
    }
    if (sipStartDate.present) {
      map['sip_start_date'] = Variable<DateTime>(sipStartDate.value);
    }
    if (purchaseDate.present) {
      map['purchase_date'] = Variable<DateTime>(purchaseDate.value);
    }
    if (goldPurity.present) {
      map['gold_purity'] = Variable<String>(goldPurity.value);
    }
    if (hidden.present) {
      map['hidden'] = Variable<bool>(hidden.value);
    }
    if (couponRatePct.present) {
      map['coupon_rate_pct'] = Variable<double>(couponRatePct.value);
    }
    if (payoutMode.present) {
      map['payout_mode'] = Variable<String>(payoutMode.value);
    }
    if (maturityAt.present) {
      map['maturity_at'] = Variable<DateTime>(maturityAt.value);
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
    return (StringBuffer('InvestmentHoldingsCompanion(')
          ..write('id: $id, ')
          ..write('profileId: $profileId, ')
          ..write('symbol: $symbol, ')
          ..write('name: $name, ')
          ..write('assetType: $assetType, ')
          ..write('exchange: $exchange, ')
          ..write('currency: $currency, ')
          ..write('quantity: $quantity, ')
          ..write('averagePriceMinor: $averagePriceMinor, ')
          ..write('currentPriceMinor: $currentPriceMinor, ')
          ..write('folioNumber: $folioNumber, ')
          ..write('schemeCode: $schemeCode, ')
          ..write('priceSource: $priceSource, ')
          ..write('investmentMode: $investmentMode, ')
          ..write('sipAmountMinor: $sipAmountMinor, ')
          ..write('stepUpPct: $stepUpPct, ')
          ..write('sipDay: $sipDay, ')
          ..write('sipStartDate: $sipStartDate, ')
          ..write('purchaseDate: $purchaseDate, ')
          ..write('goldPurity: $goldPurity, ')
          ..write('hidden: $hidden, ')
          ..write('couponRatePct: $couponRatePct, ')
          ..write('payoutMode: $payoutMode, ')
          ..write('maturityAt: $maturityAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $InvestmentTransactionsTable extends InvestmentTransactions
    with TableInfo<$InvestmentTransactionsTable, InvestmentTransaction> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $InvestmentTransactionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _profileIdMeta = const VerificationMeta(
    'profileId',
  );
  @override
  late final GeneratedColumn<String> profileId = GeneratedColumn<String>(
    'profile_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES profiles (id)',
    ),
  );
  static const VerificationMeta _holdingIdMeta = const VerificationMeta(
    'holdingId',
  );
  @override
  late final GeneratedColumn<String> holdingId = GeneratedColumn<String>(
    'holding_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _symbolMeta = const VerificationMeta('symbol');
  @override
  late final GeneratedColumn<String> symbol = GeneratedColumn<String>(
    'symbol',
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
  static const VerificationMeta _actionMeta = const VerificationMeta('action');
  @override
  late final GeneratedColumn<String> action = GeneratedColumn<String>(
    'action',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _quantityMeta = const VerificationMeta(
    'quantity',
  );
  @override
  late final GeneratedColumn<double> quantity = GeneratedColumn<double>(
    'quantity',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _priceMinorMeta = const VerificationMeta(
    'priceMinor',
  );
  @override
  late final GeneratedColumn<int> priceMinor = GeneratedColumn<int>(
    'price_minor',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _currencyMeta = const VerificationMeta(
    'currency',
  );
  @override
  late final GeneratedColumn<String> currency = GeneratedColumn<String>(
    'currency',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _feesMinorMeta = const VerificationMeta(
    'feesMinor',
  );
  @override
  late final GeneratedColumn<int> feesMinor = GeneratedColumn<int>(
    'fees_minor',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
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
  static const VerificationMeta _sourceMeta = const VerificationMeta('source');
  @override
  late final GeneratedColumn<String> source = GeneratedColumn<String>(
    'source',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('manual'),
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
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    profileId,
    holdingId,
    symbol,
    assetType,
    action,
    quantity,
    priceMinor,
    currency,
    feesMinor,
    occurredAt,
    source,
    notes,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'investment_transactions';
  @override
  VerificationContext validateIntegrity(
    Insertable<InvestmentTransaction> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('profile_id')) {
      context.handle(
        _profileIdMeta,
        profileId.isAcceptableOrUnknown(data['profile_id']!, _profileIdMeta),
      );
    } else if (isInserting) {
      context.missing(_profileIdMeta);
    }
    if (data.containsKey('holding_id')) {
      context.handle(
        _holdingIdMeta,
        holdingId.isAcceptableOrUnknown(data['holding_id']!, _holdingIdMeta),
      );
    }
    if (data.containsKey('symbol')) {
      context.handle(
        _symbolMeta,
        symbol.isAcceptableOrUnknown(data['symbol']!, _symbolMeta),
      );
    } else if (isInserting) {
      context.missing(_symbolMeta);
    }
    if (data.containsKey('asset_type')) {
      context.handle(
        _assetTypeMeta,
        assetType.isAcceptableOrUnknown(data['asset_type']!, _assetTypeMeta),
      );
    } else if (isInserting) {
      context.missing(_assetTypeMeta);
    }
    if (data.containsKey('action')) {
      context.handle(
        _actionMeta,
        action.isAcceptableOrUnknown(data['action']!, _actionMeta),
      );
    } else if (isInserting) {
      context.missing(_actionMeta);
    }
    if (data.containsKey('quantity')) {
      context.handle(
        _quantityMeta,
        quantity.isAcceptableOrUnknown(data['quantity']!, _quantityMeta),
      );
    } else if (isInserting) {
      context.missing(_quantityMeta);
    }
    if (data.containsKey('price_minor')) {
      context.handle(
        _priceMinorMeta,
        priceMinor.isAcceptableOrUnknown(data['price_minor']!, _priceMinorMeta),
      );
    } else if (isInserting) {
      context.missing(_priceMinorMeta);
    }
    if (data.containsKey('currency')) {
      context.handle(
        _currencyMeta,
        currency.isAcceptableOrUnknown(data['currency']!, _currencyMeta),
      );
    }
    if (data.containsKey('fees_minor')) {
      context.handle(
        _feesMinorMeta,
        feesMinor.isAcceptableOrUnknown(data['fees_minor']!, _feesMinorMeta),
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
    if (data.containsKey('source')) {
      context.handle(
        _sourceMeta,
        source.isAcceptableOrUnknown(data['source']!, _sourceMeta),
      );
    }
    if (data.containsKey('notes')) {
      context.handle(
        _notesMeta,
        notes.isAcceptableOrUnknown(data['notes']!, _notesMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  InvestmentTransaction map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return InvestmentTransaction(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      profileId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}profile_id'],
      )!,
      holdingId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}holding_id'],
      ),
      symbol: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}symbol'],
      )!,
      assetType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}asset_type'],
      )!,
      action: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}action'],
      )!,
      quantity: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}quantity'],
      )!,
      priceMinor: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}price_minor'],
      )!,
      currency: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}currency'],
      ),
      feesMinor: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}fees_minor'],
      )!,
      occurredAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}occurred_at'],
      )!,
      source: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source'],
      )!,
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $InvestmentTransactionsTable createAlias(String alias) {
    return $InvestmentTransactionsTable(attachedDatabase, alias);
  }
}

class InvestmentTransaction extends DataClass
    implements Insertable<InvestmentTransaction> {
  final String id;
  final String profileId;
  final String? holdingId;
  final String symbol;
  final String assetType;
  final String action;
  final double quantity;
  final int priceMinor;
  final String? currency;
  final int feesMinor;
  final DateTime occurredAt;
  final String source;
  final String? notes;
  final DateTime createdAt;
  const InvestmentTransaction({
    required this.id,
    required this.profileId,
    this.holdingId,
    required this.symbol,
    required this.assetType,
    required this.action,
    required this.quantity,
    required this.priceMinor,
    this.currency,
    required this.feesMinor,
    required this.occurredAt,
    required this.source,
    this.notes,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['profile_id'] = Variable<String>(profileId);
    if (!nullToAbsent || holdingId != null) {
      map['holding_id'] = Variable<String>(holdingId);
    }
    map['symbol'] = Variable<String>(symbol);
    map['asset_type'] = Variable<String>(assetType);
    map['action'] = Variable<String>(action);
    map['quantity'] = Variable<double>(quantity);
    map['price_minor'] = Variable<int>(priceMinor);
    if (!nullToAbsent || currency != null) {
      map['currency'] = Variable<String>(currency);
    }
    map['fees_minor'] = Variable<int>(feesMinor);
    map['occurred_at'] = Variable<DateTime>(occurredAt);
    map['source'] = Variable<String>(source);
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  InvestmentTransactionsCompanion toCompanion(bool nullToAbsent) {
    return InvestmentTransactionsCompanion(
      id: Value(id),
      profileId: Value(profileId),
      holdingId: holdingId == null && nullToAbsent
          ? const Value.absent()
          : Value(holdingId),
      symbol: Value(symbol),
      assetType: Value(assetType),
      action: Value(action),
      quantity: Value(quantity),
      priceMinor: Value(priceMinor),
      currency: currency == null && nullToAbsent
          ? const Value.absent()
          : Value(currency),
      feesMinor: Value(feesMinor),
      occurredAt: Value(occurredAt),
      source: Value(source),
      notes: notes == null && nullToAbsent
          ? const Value.absent()
          : Value(notes),
      createdAt: Value(createdAt),
    );
  }

  factory InvestmentTransaction.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return InvestmentTransaction(
      id: serializer.fromJson<String>(json['id']),
      profileId: serializer.fromJson<String>(json['profileId']),
      holdingId: serializer.fromJson<String?>(json['holdingId']),
      symbol: serializer.fromJson<String>(json['symbol']),
      assetType: serializer.fromJson<String>(json['assetType']),
      action: serializer.fromJson<String>(json['action']),
      quantity: serializer.fromJson<double>(json['quantity']),
      priceMinor: serializer.fromJson<int>(json['priceMinor']),
      currency: serializer.fromJson<String?>(json['currency']),
      feesMinor: serializer.fromJson<int>(json['feesMinor']),
      occurredAt: serializer.fromJson<DateTime>(json['occurredAt']),
      source: serializer.fromJson<String>(json['source']),
      notes: serializer.fromJson<String?>(json['notes']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'profileId': serializer.toJson<String>(profileId),
      'holdingId': serializer.toJson<String?>(holdingId),
      'symbol': serializer.toJson<String>(symbol),
      'assetType': serializer.toJson<String>(assetType),
      'action': serializer.toJson<String>(action),
      'quantity': serializer.toJson<double>(quantity),
      'priceMinor': serializer.toJson<int>(priceMinor),
      'currency': serializer.toJson<String?>(currency),
      'feesMinor': serializer.toJson<int>(feesMinor),
      'occurredAt': serializer.toJson<DateTime>(occurredAt),
      'source': serializer.toJson<String>(source),
      'notes': serializer.toJson<String?>(notes),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  InvestmentTransaction copyWith({
    String? id,
    String? profileId,
    Value<String?> holdingId = const Value.absent(),
    String? symbol,
    String? assetType,
    String? action,
    double? quantity,
    int? priceMinor,
    Value<String?> currency = const Value.absent(),
    int? feesMinor,
    DateTime? occurredAt,
    String? source,
    Value<String?> notes = const Value.absent(),
    DateTime? createdAt,
  }) => InvestmentTransaction(
    id: id ?? this.id,
    profileId: profileId ?? this.profileId,
    holdingId: holdingId.present ? holdingId.value : this.holdingId,
    symbol: symbol ?? this.symbol,
    assetType: assetType ?? this.assetType,
    action: action ?? this.action,
    quantity: quantity ?? this.quantity,
    priceMinor: priceMinor ?? this.priceMinor,
    currency: currency.present ? currency.value : this.currency,
    feesMinor: feesMinor ?? this.feesMinor,
    occurredAt: occurredAt ?? this.occurredAt,
    source: source ?? this.source,
    notes: notes.present ? notes.value : this.notes,
    createdAt: createdAt ?? this.createdAt,
  );
  InvestmentTransaction copyWithCompanion(
    InvestmentTransactionsCompanion data,
  ) {
    return InvestmentTransaction(
      id: data.id.present ? data.id.value : this.id,
      profileId: data.profileId.present ? data.profileId.value : this.profileId,
      holdingId: data.holdingId.present ? data.holdingId.value : this.holdingId,
      symbol: data.symbol.present ? data.symbol.value : this.symbol,
      assetType: data.assetType.present ? data.assetType.value : this.assetType,
      action: data.action.present ? data.action.value : this.action,
      quantity: data.quantity.present ? data.quantity.value : this.quantity,
      priceMinor: data.priceMinor.present
          ? data.priceMinor.value
          : this.priceMinor,
      currency: data.currency.present ? data.currency.value : this.currency,
      feesMinor: data.feesMinor.present ? data.feesMinor.value : this.feesMinor,
      occurredAt: data.occurredAt.present
          ? data.occurredAt.value
          : this.occurredAt,
      source: data.source.present ? data.source.value : this.source,
      notes: data.notes.present ? data.notes.value : this.notes,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('InvestmentTransaction(')
          ..write('id: $id, ')
          ..write('profileId: $profileId, ')
          ..write('holdingId: $holdingId, ')
          ..write('symbol: $symbol, ')
          ..write('assetType: $assetType, ')
          ..write('action: $action, ')
          ..write('quantity: $quantity, ')
          ..write('priceMinor: $priceMinor, ')
          ..write('currency: $currency, ')
          ..write('feesMinor: $feesMinor, ')
          ..write('occurredAt: $occurredAt, ')
          ..write('source: $source, ')
          ..write('notes: $notes, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    profileId,
    holdingId,
    symbol,
    assetType,
    action,
    quantity,
    priceMinor,
    currency,
    feesMinor,
    occurredAt,
    source,
    notes,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is InvestmentTransaction &&
          other.id == this.id &&
          other.profileId == this.profileId &&
          other.holdingId == this.holdingId &&
          other.symbol == this.symbol &&
          other.assetType == this.assetType &&
          other.action == this.action &&
          other.quantity == this.quantity &&
          other.priceMinor == this.priceMinor &&
          other.currency == this.currency &&
          other.feesMinor == this.feesMinor &&
          other.occurredAt == this.occurredAt &&
          other.source == this.source &&
          other.notes == this.notes &&
          other.createdAt == this.createdAt);
}

class InvestmentTransactionsCompanion
    extends UpdateCompanion<InvestmentTransaction> {
  final Value<String> id;
  final Value<String> profileId;
  final Value<String?> holdingId;
  final Value<String> symbol;
  final Value<String> assetType;
  final Value<String> action;
  final Value<double> quantity;
  final Value<int> priceMinor;
  final Value<String?> currency;
  final Value<int> feesMinor;
  final Value<DateTime> occurredAt;
  final Value<String> source;
  final Value<String?> notes;
  final Value<DateTime> createdAt;
  final Value<int> rowid;
  const InvestmentTransactionsCompanion({
    this.id = const Value.absent(),
    this.profileId = const Value.absent(),
    this.holdingId = const Value.absent(),
    this.symbol = const Value.absent(),
    this.assetType = const Value.absent(),
    this.action = const Value.absent(),
    this.quantity = const Value.absent(),
    this.priceMinor = const Value.absent(),
    this.currency = const Value.absent(),
    this.feesMinor = const Value.absent(),
    this.occurredAt = const Value.absent(),
    this.source = const Value.absent(),
    this.notes = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  InvestmentTransactionsCompanion.insert({
    required String id,
    required String profileId,
    this.holdingId = const Value.absent(),
    required String symbol,
    required String assetType,
    required String action,
    required double quantity,
    required int priceMinor,
    this.currency = const Value.absent(),
    this.feesMinor = const Value.absent(),
    required DateTime occurredAt,
    this.source = const Value.absent(),
    this.notes = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       profileId = Value(profileId),
       symbol = Value(symbol),
       assetType = Value(assetType),
       action = Value(action),
       quantity = Value(quantity),
       priceMinor = Value(priceMinor),
       occurredAt = Value(occurredAt);
  static Insertable<InvestmentTransaction> custom({
    Expression<String>? id,
    Expression<String>? profileId,
    Expression<String>? holdingId,
    Expression<String>? symbol,
    Expression<String>? assetType,
    Expression<String>? action,
    Expression<double>? quantity,
    Expression<int>? priceMinor,
    Expression<String>? currency,
    Expression<int>? feesMinor,
    Expression<DateTime>? occurredAt,
    Expression<String>? source,
    Expression<String>? notes,
    Expression<DateTime>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (profileId != null) 'profile_id': profileId,
      if (holdingId != null) 'holding_id': holdingId,
      if (symbol != null) 'symbol': symbol,
      if (assetType != null) 'asset_type': assetType,
      if (action != null) 'action': action,
      if (quantity != null) 'quantity': quantity,
      if (priceMinor != null) 'price_minor': priceMinor,
      if (currency != null) 'currency': currency,
      if (feesMinor != null) 'fees_minor': feesMinor,
      if (occurredAt != null) 'occurred_at': occurredAt,
      if (source != null) 'source': source,
      if (notes != null) 'notes': notes,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  InvestmentTransactionsCompanion copyWith({
    Value<String>? id,
    Value<String>? profileId,
    Value<String?>? holdingId,
    Value<String>? symbol,
    Value<String>? assetType,
    Value<String>? action,
    Value<double>? quantity,
    Value<int>? priceMinor,
    Value<String?>? currency,
    Value<int>? feesMinor,
    Value<DateTime>? occurredAt,
    Value<String>? source,
    Value<String?>? notes,
    Value<DateTime>? createdAt,
    Value<int>? rowid,
  }) {
    return InvestmentTransactionsCompanion(
      id: id ?? this.id,
      profileId: profileId ?? this.profileId,
      holdingId: holdingId ?? this.holdingId,
      symbol: symbol ?? this.symbol,
      assetType: assetType ?? this.assetType,
      action: action ?? this.action,
      quantity: quantity ?? this.quantity,
      priceMinor: priceMinor ?? this.priceMinor,
      currency: currency ?? this.currency,
      feesMinor: feesMinor ?? this.feesMinor,
      occurredAt: occurredAt ?? this.occurredAt,
      source: source ?? this.source,
      notes: notes ?? this.notes,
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
    if (profileId.present) {
      map['profile_id'] = Variable<String>(profileId.value);
    }
    if (holdingId.present) {
      map['holding_id'] = Variable<String>(holdingId.value);
    }
    if (symbol.present) {
      map['symbol'] = Variable<String>(symbol.value);
    }
    if (assetType.present) {
      map['asset_type'] = Variable<String>(assetType.value);
    }
    if (action.present) {
      map['action'] = Variable<String>(action.value);
    }
    if (quantity.present) {
      map['quantity'] = Variable<double>(quantity.value);
    }
    if (priceMinor.present) {
      map['price_minor'] = Variable<int>(priceMinor.value);
    }
    if (currency.present) {
      map['currency'] = Variable<String>(currency.value);
    }
    if (feesMinor.present) {
      map['fees_minor'] = Variable<int>(feesMinor.value);
    }
    if (occurredAt.present) {
      map['occurred_at'] = Variable<DateTime>(occurredAt.value);
    }
    if (source.present) {
      map['source'] = Variable<String>(source.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('InvestmentTransactionsCompanion(')
          ..write('id: $id, ')
          ..write('profileId: $profileId, ')
          ..write('holdingId: $holdingId, ')
          ..write('symbol: $symbol, ')
          ..write('assetType: $assetType, ')
          ..write('action: $action, ')
          ..write('quantity: $quantity, ')
          ..write('priceMinor: $priceMinor, ')
          ..write('currency: $currency, ')
          ..write('feesMinor: $feesMinor, ')
          ..write('occurredAt: $occurredAt, ')
          ..write('source: $source, ')
          ..write('notes: $notes, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SyncTombstonesTable extends SyncTombstones
    with TableInfo<$SyncTombstonesTable, SyncTombstone> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SyncTombstonesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _profileIdMeta = const VerificationMeta(
    'profileId',
  );
  @override
  late final GeneratedColumn<String> profileId = GeneratedColumn<String>(
    'profile_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _collectionNameMeta = const VerificationMeta(
    'collectionName',
  );
  @override
  late final GeneratedColumn<String> collectionName = GeneratedColumn<String>(
    'collection_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _recordIdMeta = const VerificationMeta(
    'recordId',
  );
  @override
  late final GeneratedColumn<String> recordId = GeneratedColumn<String>(
    'record_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deletedAtMeta = const VerificationMeta(
    'deletedAt',
  );
  @override
  late final GeneratedColumn<DateTime> deletedAt = GeneratedColumn<DateTime>(
    'deleted_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    profileId,
    collectionName,
    recordId,
    deletedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sync_tombstones';
  @override
  VerificationContext validateIntegrity(
    Insertable<SyncTombstone> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('profile_id')) {
      context.handle(
        _profileIdMeta,
        profileId.isAcceptableOrUnknown(data['profile_id']!, _profileIdMeta),
      );
    } else if (isInserting) {
      context.missing(_profileIdMeta);
    }
    if (data.containsKey('collection_name')) {
      context.handle(
        _collectionNameMeta,
        collectionName.isAcceptableOrUnknown(
          data['collection_name']!,
          _collectionNameMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_collectionNameMeta);
    }
    if (data.containsKey('record_id')) {
      context.handle(
        _recordIdMeta,
        recordId.isAcceptableOrUnknown(data['record_id']!, _recordIdMeta),
      );
    } else if (isInserting) {
      context.missing(_recordIdMeta);
    }
    if (data.containsKey('deleted_at')) {
      context.handle(
        _deletedAtMeta,
        deletedAt.isAcceptableOrUnknown(data['deleted_at']!, _deletedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SyncTombstone map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SyncTombstone(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      profileId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}profile_id'],
      )!,
      collectionName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}collection_name'],
      )!,
      recordId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}record_id'],
      )!,
      deletedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}deleted_at'],
      )!,
    );
  }

  @override
  $SyncTombstonesTable createAlias(String alias) {
    return $SyncTombstonesTable(attachedDatabase, alias);
  }
}

class SyncTombstone extends DataClass implements Insertable<SyncTombstone> {
  final String id;
  final String profileId;
  final String collectionName;
  final String recordId;
  final DateTime deletedAt;
  const SyncTombstone({
    required this.id,
    required this.profileId,
    required this.collectionName,
    required this.recordId,
    required this.deletedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['profile_id'] = Variable<String>(profileId);
    map['collection_name'] = Variable<String>(collectionName);
    map['record_id'] = Variable<String>(recordId);
    map['deleted_at'] = Variable<DateTime>(deletedAt);
    return map;
  }

  SyncTombstonesCompanion toCompanion(bool nullToAbsent) {
    return SyncTombstonesCompanion(
      id: Value(id),
      profileId: Value(profileId),
      collectionName: Value(collectionName),
      recordId: Value(recordId),
      deletedAt: Value(deletedAt),
    );
  }

  factory SyncTombstone.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SyncTombstone(
      id: serializer.fromJson<String>(json['id']),
      profileId: serializer.fromJson<String>(json['profileId']),
      collectionName: serializer.fromJson<String>(json['collectionName']),
      recordId: serializer.fromJson<String>(json['recordId']),
      deletedAt: serializer.fromJson<DateTime>(json['deletedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'profileId': serializer.toJson<String>(profileId),
      'collectionName': serializer.toJson<String>(collectionName),
      'recordId': serializer.toJson<String>(recordId),
      'deletedAt': serializer.toJson<DateTime>(deletedAt),
    };
  }

  SyncTombstone copyWith({
    String? id,
    String? profileId,
    String? collectionName,
    String? recordId,
    DateTime? deletedAt,
  }) => SyncTombstone(
    id: id ?? this.id,
    profileId: profileId ?? this.profileId,
    collectionName: collectionName ?? this.collectionName,
    recordId: recordId ?? this.recordId,
    deletedAt: deletedAt ?? this.deletedAt,
  );
  SyncTombstone copyWithCompanion(SyncTombstonesCompanion data) {
    return SyncTombstone(
      id: data.id.present ? data.id.value : this.id,
      profileId: data.profileId.present ? data.profileId.value : this.profileId,
      collectionName: data.collectionName.present
          ? data.collectionName.value
          : this.collectionName,
      recordId: data.recordId.present ? data.recordId.value : this.recordId,
      deletedAt: data.deletedAt.present ? data.deletedAt.value : this.deletedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SyncTombstone(')
          ..write('id: $id, ')
          ..write('profileId: $profileId, ')
          ..write('collectionName: $collectionName, ')
          ..write('recordId: $recordId, ')
          ..write('deletedAt: $deletedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, profileId, collectionName, recordId, deletedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SyncTombstone &&
          other.id == this.id &&
          other.profileId == this.profileId &&
          other.collectionName == this.collectionName &&
          other.recordId == this.recordId &&
          other.deletedAt == this.deletedAt);
}

class SyncTombstonesCompanion extends UpdateCompanion<SyncTombstone> {
  final Value<String> id;
  final Value<String> profileId;
  final Value<String> collectionName;
  final Value<String> recordId;
  final Value<DateTime> deletedAt;
  final Value<int> rowid;
  const SyncTombstonesCompanion({
    this.id = const Value.absent(),
    this.profileId = const Value.absent(),
    this.collectionName = const Value.absent(),
    this.recordId = const Value.absent(),
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SyncTombstonesCompanion.insert({
    required String id,
    required String profileId,
    required String collectionName,
    required String recordId,
    this.deletedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       profileId = Value(profileId),
       collectionName = Value(collectionName),
       recordId = Value(recordId);
  static Insertable<SyncTombstone> custom({
    Expression<String>? id,
    Expression<String>? profileId,
    Expression<String>? collectionName,
    Expression<String>? recordId,
    Expression<DateTime>? deletedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (profileId != null) 'profile_id': profileId,
      if (collectionName != null) 'collection_name': collectionName,
      if (recordId != null) 'record_id': recordId,
      if (deletedAt != null) 'deleted_at': deletedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SyncTombstonesCompanion copyWith({
    Value<String>? id,
    Value<String>? profileId,
    Value<String>? collectionName,
    Value<String>? recordId,
    Value<DateTime>? deletedAt,
    Value<int>? rowid,
  }) {
    return SyncTombstonesCompanion(
      id: id ?? this.id,
      profileId: profileId ?? this.profileId,
      collectionName: collectionName ?? this.collectionName,
      recordId: recordId ?? this.recordId,
      deletedAt: deletedAt ?? this.deletedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (profileId.present) {
      map['profile_id'] = Variable<String>(profileId.value);
    }
    if (collectionName.present) {
      map['collection_name'] = Variable<String>(collectionName.value);
    }
    if (recordId.present) {
      map['record_id'] = Variable<String>(recordId.value);
    }
    if (deletedAt.present) {
      map['deleted_at'] = Variable<DateTime>(deletedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SyncTombstonesCompanion(')
          ..write('id: $id, ')
          ..write('profileId: $profileId, ')
          ..write('collectionName: $collectionName, ')
          ..write('recordId: $recordId, ')
          ..write('deletedAt: $deletedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $UsersTable users = $UsersTable(this);
  late final $ProfilesTable profiles = $ProfilesTable(this);
  late final $AccountsTable accounts = $AccountsTable(this);
  late final $CardsTable cards = $CardsTable(this);
  late final $TransactionsTable transactions = $TransactionsTable(this);
  late final $PlansTable plans = $PlansTable(this);
  late final $GoalsTable goals = $GoalsTable(this);
  late final $SplitGroupsTable splitGroups = $SplitGroupsTable(this);
  late final $SplitExpensesTable splitExpenses = $SplitExpensesTable(this);
  late final $DocumentsTable documents = $DocumentsTable(this);
  late final $SubscriptionsTable subscriptions = $SubscriptionsTable(this);
  late final $EmisTable emis = $EmisTable(this);
  late final $PreferencesTableTable preferencesTable = $PreferencesTableTable(
    this,
  );
  late final $NotificationCandidatesTable notificationCandidates =
      $NotificationCandidatesTable(this);
  late final $ValuationSnapshotsTable valuationSnapshots =
      $ValuationSnapshotsTable(this);
  late final $InvestmentHoldingsTable investmentHoldings =
      $InvestmentHoldingsTable(this);
  late final $InvestmentTransactionsTable investmentTransactions =
      $InvestmentTransactionsTable(this);
  late final $SyncTombstonesTable syncTombstones = $SyncTombstonesTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    users,
    profiles,
    accounts,
    cards,
    transactions,
    plans,
    goals,
    splitGroups,
    splitExpenses,
    documents,
    subscriptions,
    emis,
    preferencesTable,
    notificationCandidates,
    valuationSnapshots,
    investmentHoldings,
    investmentTransactions,
    syncTombstones,
  ];
}

typedef $$UsersTableCreateCompanionBuilder = UsersCompanion Function({
  required String id,
  required String email,
  required String fullName,
  Value<DateTime> createdAt,
  Value<int> rowid,
});
typedef $$UsersTableUpdateCompanionBuilder = UsersCompanion Function({
  Value<String> id,
  Value<String> email,
  Value<String> fullName,
  Value<DateTime> createdAt,
  Value<int> rowid,
});

final class $$UsersTableReferences
    extends BaseReferences<_$AppDatabase, $UsersTable, User> {
  $$UsersTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$ProfilesTable, List<Profile>> _profilesRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.profiles,
    aliasName: 'users__id__profiles__user_id',
  );

  $$ProfilesTableProcessedTableManager get profilesRefs {
    final manager = $$ProfilesTableTableManager(
      $_db,
      $_db.profiles,
    ).filter((f) => f.userId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_profilesRefsTable($_db));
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

  ColumnFilters<String> get email => $composableBuilder(
    column: $table.email,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get fullName => $composableBuilder(
    column: $table.fullName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> profilesRefs(
    Expression<bool> Function($$ProfilesTableFilterComposer f) f,
  ) {
    final $$ProfilesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.profiles,
      getReferencedColumn: (t) => t.userId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProfilesTableFilterComposer(
            $db: $db,
            $table: $db.profiles,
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

  ColumnOrderings<String> get email => $composableBuilder(
    column: $table.email,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get fullName => $composableBuilder(
    column: $table.fullName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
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

  GeneratedColumn<String> get email =>
      $composableBuilder(column: $table.email, builder: (column) => column);

  GeneratedColumn<String> get fullName =>
      $composableBuilder(column: $table.fullName, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  Expression<T> profilesRefs<T extends Object>(
    Expression<T> Function($$ProfilesTableAnnotationComposer a) f,
  ) {
    final $$ProfilesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.profiles,
      getReferencedColumn: (t) => t.userId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProfilesTableAnnotationComposer(
            $db: $db,
            $table: $db.profiles,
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
          PrefetchHooks Function({bool profilesRefs})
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
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> email = const Value.absent(),
                Value<String> fullName = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => UsersCompanion(
                id: id,
                email: email,
                fullName: fullName,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String email,
                required String fullName,
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => UsersCompanion.insert(
                id: id,
                email: email,
                fullName: fullName,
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
          prefetchHooksCallback: ({profilesRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [if (profilesRefs) db.profiles],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (profilesRefs)
                    await $_getPrefetchedDataByColumns<
                      User,
                      $UsersTable,
                      Profile,
                      $ProfilesTable
                    >(
                      currentTable: table,
                      referencedTable: $$UsersTableReferences
                          ._profilesRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$UsersTableReferences(db, table, p0).profilesRefs,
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
      PrefetchHooks Function({bool profilesRefs})
    >;
typedef $$ProfilesTableCreateCompanionBuilder = ProfilesCompanion Function({
  required String id,
  required String userId,
  required String name,
  required String kind,
  Value<DateTime> createdAt,
  Value<int> rowid,
});
typedef $$ProfilesTableUpdateCompanionBuilder = ProfilesCompanion Function({
  Value<String> id,
  Value<String> userId,
  Value<String> name,
  Value<String> kind,
  Value<DateTime> createdAt,
  Value<int> rowid,
});

final class $$ProfilesTableReferences
    extends BaseReferences<_$AppDatabase, $ProfilesTable, Profile> {
  $$ProfilesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $UsersTable _userIdTable(_$AppDatabase db) =>
      db.users.createAlias('profiles__user_id__users__id');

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

  static MultiTypedResultKey<$AccountsTable, List<Account>> _accountsRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.accounts,
    aliasName: 'profiles__id__accounts__profile_id',
  );

  $$AccountsTableProcessedTableManager get accountsRefs {
    final manager = $$AccountsTableTableManager(
      $_db,
      $_db.accounts,
    ).filter((f) => f.profileId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_accountsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$CardsTable, List<Card>> _cardsRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.cards,
    aliasName: 'profiles__id__cards__profile_id',
  );

  $$CardsTableProcessedTableManager get cardsRefs {
    final manager = $$CardsTableTableManager(
      $_db,
      $_db.cards,
    ).filter((f) => f.profileId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_cardsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$TransactionsTable, List<Transaction>>
  _transactionsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.transactions,
    aliasName: 'profiles__id__transactions__profile_id',
  );

  $$TransactionsTableProcessedTableManager get transactionsRefs {
    final manager = $$TransactionsTableTableManager(
      $_db,
      $_db.transactions,
    ).filter((f) => f.profileId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_transactionsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$PlansTable, List<Plan>> _plansRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.plans,
    aliasName: 'profiles__id__plans__profile_id',
  );

  $$PlansTableProcessedTableManager get plansRefs {
    final manager = $$PlansTableTableManager(
      $_db,
      $_db.plans,
    ).filter((f) => f.profileId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_plansRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$GoalsTable, List<Goal>> _goalsRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.goals,
    aliasName: 'profiles__id__goals__profile_id',
  );

  $$GoalsTableProcessedTableManager get goalsRefs {
    final manager = $$GoalsTableTableManager(
      $_db,
      $_db.goals,
    ).filter((f) => f.profileId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_goalsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$SplitGroupsTable, List<SplitGroup>>
  _splitGroupsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.splitGroups,
    aliasName: 'profiles__id__split_groups__profile_id',
  );

  $$SplitGroupsTableProcessedTableManager get splitGroupsRefs {
    final manager = $$SplitGroupsTableTableManager(
      $_db,
      $_db.splitGroups,
    ).filter((f) => f.profileId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_splitGroupsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$DocumentsTable, List<Document>>
  _documentsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.documents,
    aliasName: 'profiles__id__documents__profile_id',
  );

  $$DocumentsTableProcessedTableManager get documentsRefs {
    final manager = $$DocumentsTableTableManager(
      $_db,
      $_db.documents,
    ).filter((f) => f.profileId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_documentsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$SubscriptionsTable, List<Subscription>>
  _subscriptionsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.subscriptions,
    aliasName: 'profiles__id__subscriptions__profile_id',
  );

  $$SubscriptionsTableProcessedTableManager get subscriptionsRefs {
    final manager = $$SubscriptionsTableTableManager(
      $_db,
      $_db.subscriptions,
    ).filter((f) => f.profileId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_subscriptionsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$EmisTable, List<Emi>> _emisRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.emis,
    aliasName: 'profiles__id__emis__profile_id',
  );

  $$EmisTableProcessedTableManager get emisRefs {
    final manager = $$EmisTableTableManager(
      $_db,
      $_db.emis,
    ).filter((f) => f.profileId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_emisRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$ValuationSnapshotsTable, List<ValuationSnapshot>>
  _valuationSnapshotsRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.valuationSnapshots,
        aliasName: 'profiles__id__valuation_snapshots__profile_id',
      );

  $$ValuationSnapshotsTableProcessedTableManager get valuationSnapshotsRefs {
    final manager = $$ValuationSnapshotsTableTableManager(
      $_db,
      $_db.valuationSnapshots,
    ).filter((f) => f.profileId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _valuationSnapshotsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$InvestmentHoldingsTable, List<InvestmentHolding>>
  _investmentHoldingsRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.investmentHoldings,
        aliasName: 'profiles__id__investment_holdings__profile_id',
      );

  $$InvestmentHoldingsTableProcessedTableManager get investmentHoldingsRefs {
    final manager = $$InvestmentHoldingsTableTableManager(
      $_db,
      $_db.investmentHoldings,
    ).filter((f) => f.profileId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _investmentHoldingsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<
    $InvestmentTransactionsTable,
    List<InvestmentTransaction>
  >
  _investmentTransactionsRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.investmentTransactions,
        aliasName: 'profiles__id__investment_transactions__profile_id',
      );

  $$InvestmentTransactionsTableProcessedTableManager
  get investmentTransactionsRefs {
    final manager = $$InvestmentTransactionsTableTableManager(
      $_db,
      $_db.investmentTransactions,
    ).filter((f) => f.profileId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _investmentTransactionsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$ProfilesTableFilterComposer
    extends Composer<_$AppDatabase, $ProfilesTable> {
  $$ProfilesTableFilterComposer({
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

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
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

  Expression<bool> accountsRefs(
    Expression<bool> Function($$AccountsTableFilterComposer f) f,
  ) {
    final $$AccountsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.accounts,
      getReferencedColumn: (t) => t.profileId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AccountsTableFilterComposer(
            $db: $db,
            $table: $db.accounts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> cardsRefs(
    Expression<bool> Function($$CardsTableFilterComposer f) f,
  ) {
    final $$CardsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.cards,
      getReferencedColumn: (t) => t.profileId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CardsTableFilterComposer(
            $db: $db,
            $table: $db.cards,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> transactionsRefs(
    Expression<bool> Function($$TransactionsTableFilterComposer f) f,
  ) {
    final $$TransactionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.transactions,
      getReferencedColumn: (t) => t.profileId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TransactionsTableFilterComposer(
            $db: $db,
            $table: $db.transactions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> plansRefs(
    Expression<bool> Function($$PlansTableFilterComposer f) f,
  ) {
    final $$PlansTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.plans,
      getReferencedColumn: (t) => t.profileId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PlansTableFilterComposer(
            $db: $db,
            $table: $db.plans,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> goalsRefs(
    Expression<bool> Function($$GoalsTableFilterComposer f) f,
  ) {
    final $$GoalsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.goals,
      getReferencedColumn: (t) => t.profileId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$GoalsTableFilterComposer(
            $db: $db,
            $table: $db.goals,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> splitGroupsRefs(
    Expression<bool> Function($$SplitGroupsTableFilterComposer f) f,
  ) {
    final $$SplitGroupsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.splitGroups,
      getReferencedColumn: (t) => t.profileId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SplitGroupsTableFilterComposer(
            $db: $db,
            $table: $db.splitGroups,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> documentsRefs(
    Expression<bool> Function($$DocumentsTableFilterComposer f) f,
  ) {
    final $$DocumentsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.documents,
      getReferencedColumn: (t) => t.profileId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DocumentsTableFilterComposer(
            $db: $db,
            $table: $db.documents,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> subscriptionsRefs(
    Expression<bool> Function($$SubscriptionsTableFilterComposer f) f,
  ) {
    final $$SubscriptionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.subscriptions,
      getReferencedColumn: (t) => t.profileId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SubscriptionsTableFilterComposer(
            $db: $db,
            $table: $db.subscriptions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> emisRefs(
    Expression<bool> Function($$EmisTableFilterComposer f) f,
  ) {
    final $$EmisTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.emis,
      getReferencedColumn: (t) => t.profileId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$EmisTableFilterComposer(
            $db: $db,
            $table: $db.emis,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> valuationSnapshotsRefs(
    Expression<bool> Function($$ValuationSnapshotsTableFilterComposer f) f,
  ) {
    final $$ValuationSnapshotsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.valuationSnapshots,
      getReferencedColumn: (t) => t.profileId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ValuationSnapshotsTableFilterComposer(
            $db: $db,
            $table: $db.valuationSnapshots,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> investmentHoldingsRefs(
    Expression<bool> Function($$InvestmentHoldingsTableFilterComposer f) f,
  ) {
    final $$InvestmentHoldingsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.investmentHoldings,
      getReferencedColumn: (t) => t.profileId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$InvestmentHoldingsTableFilterComposer(
            $db: $db,
            $table: $db.investmentHoldings,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> investmentTransactionsRefs(
    Expression<bool> Function($$InvestmentTransactionsTableFilterComposer f) f,
  ) {
    final $$InvestmentTransactionsTableFilterComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.investmentTransactions,
          getReferencedColumn: (t) => t.profileId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$InvestmentTransactionsTableFilterComposer(
                $db: $db,
                $table: $db.investmentTransactions,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }
}

class $$ProfilesTableOrderingComposer
    extends Composer<_$AppDatabase, $ProfilesTable> {
  $$ProfilesTableOrderingComposer({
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

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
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

class $$ProfilesTableAnnotationComposer
    extends Composer<_$AppDatabase, $ProfilesTable> {
  $$ProfilesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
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

  Expression<T> accountsRefs<T extends Object>(
    Expression<T> Function($$AccountsTableAnnotationComposer a) f,
  ) {
    final $$AccountsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.accounts,
      getReferencedColumn: (t) => t.profileId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AccountsTableAnnotationComposer(
            $db: $db,
            $table: $db.accounts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> cardsRefs<T extends Object>(
    Expression<T> Function($$CardsTableAnnotationComposer a) f,
  ) {
    final $$CardsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.cards,
      getReferencedColumn: (t) => t.profileId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CardsTableAnnotationComposer(
            $db: $db,
            $table: $db.cards,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> transactionsRefs<T extends Object>(
    Expression<T> Function($$TransactionsTableAnnotationComposer a) f,
  ) {
    final $$TransactionsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.transactions,
      getReferencedColumn: (t) => t.profileId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TransactionsTableAnnotationComposer(
            $db: $db,
            $table: $db.transactions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> plansRefs<T extends Object>(
    Expression<T> Function($$PlansTableAnnotationComposer a) f,
  ) {
    final $$PlansTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.plans,
      getReferencedColumn: (t) => t.profileId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PlansTableAnnotationComposer(
            $db: $db,
            $table: $db.plans,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> goalsRefs<T extends Object>(
    Expression<T> Function($$GoalsTableAnnotationComposer a) f,
  ) {
    final $$GoalsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.goals,
      getReferencedColumn: (t) => t.profileId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$GoalsTableAnnotationComposer(
            $db: $db,
            $table: $db.goals,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> splitGroupsRefs<T extends Object>(
    Expression<T> Function($$SplitGroupsTableAnnotationComposer a) f,
  ) {
    final $$SplitGroupsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.splitGroups,
      getReferencedColumn: (t) => t.profileId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SplitGroupsTableAnnotationComposer(
            $db: $db,
            $table: $db.splitGroups,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> documentsRefs<T extends Object>(
    Expression<T> Function($$DocumentsTableAnnotationComposer a) f,
  ) {
    final $$DocumentsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.documents,
      getReferencedColumn: (t) => t.profileId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DocumentsTableAnnotationComposer(
            $db: $db,
            $table: $db.documents,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> subscriptionsRefs<T extends Object>(
    Expression<T> Function($$SubscriptionsTableAnnotationComposer a) f,
  ) {
    final $$SubscriptionsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.subscriptions,
      getReferencedColumn: (t) => t.profileId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SubscriptionsTableAnnotationComposer(
            $db: $db,
            $table: $db.subscriptions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> emisRefs<T extends Object>(
    Expression<T> Function($$EmisTableAnnotationComposer a) f,
  ) {
    final $$EmisTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.emis,
      getReferencedColumn: (t) => t.profileId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$EmisTableAnnotationComposer(
            $db: $db,
            $table: $db.emis,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> valuationSnapshotsRefs<T extends Object>(
    Expression<T> Function($$ValuationSnapshotsTableAnnotationComposer a) f,
  ) {
    final $$ValuationSnapshotsTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.valuationSnapshots,
          getReferencedColumn: (t) => t.profileId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$ValuationSnapshotsTableAnnotationComposer(
                $db: $db,
                $table: $db.valuationSnapshots,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<T> investmentHoldingsRefs<T extends Object>(
    Expression<T> Function($$InvestmentHoldingsTableAnnotationComposer a) f,
  ) {
    final $$InvestmentHoldingsTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.investmentHoldings,
          getReferencedColumn: (t) => t.profileId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$InvestmentHoldingsTableAnnotationComposer(
                $db: $db,
                $table: $db.investmentHoldings,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<T> investmentTransactionsRefs<T extends Object>(
    Expression<T> Function($$InvestmentTransactionsTableAnnotationComposer a) f,
  ) {
    final $$InvestmentTransactionsTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.investmentTransactions,
          getReferencedColumn: (t) => t.profileId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$InvestmentTransactionsTableAnnotationComposer(
                $db: $db,
                $table: $db.investmentTransactions,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }
}

class $$ProfilesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ProfilesTable,
          Profile,
          $$ProfilesTableFilterComposer,
          $$ProfilesTableOrderingComposer,
          $$ProfilesTableAnnotationComposer,
          $$ProfilesTableCreateCompanionBuilder,
          $$ProfilesTableUpdateCompanionBuilder,
          (Profile, $$ProfilesTableReferences),
          Profile,
          PrefetchHooks Function({
            bool userId,
            bool accountsRefs,
            bool cardsRefs,
            bool transactionsRefs,
            bool plansRefs,
            bool goalsRefs,
            bool splitGroupsRefs,
            bool documentsRefs,
            bool subscriptionsRefs,
            bool emisRefs,
            bool valuationSnapshotsRefs,
            bool investmentHoldingsRefs,
            bool investmentTransactionsRefs,
          })
        > {
  $$ProfilesTableTableManager(_$AppDatabase db, $ProfilesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ProfilesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ProfilesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ProfilesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> userId = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> kind = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ProfilesCompanion(
                id: id,
                userId: userId,
                name: name,
                kind: kind,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String userId,
                required String name,
                required String kind,
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ProfilesCompanion.insert(
                id: id,
                userId: userId,
                name: name,
                kind: kind,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ProfilesTable, Profile>(table),
                  $$ProfilesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                userId = false,
                accountsRefs = false,
                cardsRefs = false,
                transactionsRefs = false,
                plansRefs = false,
                goalsRefs = false,
                splitGroupsRefs = false,
                documentsRefs = false,
                subscriptionsRefs = false,
                emisRefs = false,
                valuationSnapshotsRefs = false,
                investmentHoldingsRefs = false,
                investmentTransactionsRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (accountsRefs) db.accounts,
                    if (cardsRefs) db.cards,
                    if (transactionsRefs) db.transactions,
                    if (plansRefs) db.plans,
                    if (goalsRefs) db.goals,
                    if (splitGroupsRefs) db.splitGroups,
                    if (documentsRefs) db.documents,
                    if (subscriptionsRefs) db.subscriptions,
                    if (emisRefs) db.emis,
                    if (valuationSnapshotsRefs) db.valuationSnapshots,
                    if (investmentHoldingsRefs) db.investmentHoldings,
                    if (investmentTransactionsRefs) db.investmentTransactions,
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
                            referencedTable: $$ProfilesTableReferences
                                ._userIdTable(db),
                            referencedColumn: $$ProfilesTableReferences
                                ._userIdTable(db)
                                .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (accountsRefs)
                        await $_getPrefetchedDataByColumns<
                          Profile,
                          $ProfilesTable,
                          Account,
                          $AccountsTable
                        >(
                          currentTable: table,
                          referencedTable: $$ProfilesTableReferences
                              ._accountsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ProfilesTableReferences(
                                db,
                                table,
                                p0,
                              ).accountsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'profile_id',
                          typedResults: items,
                        ),
                      if (cardsRefs)
                        await $_getPrefetchedDataByColumns<
                          Profile,
                          $ProfilesTable,
                          Card,
                          $CardsTable
                        >(
                          currentTable: table,
                          referencedTable: $$ProfilesTableReferences
                              ._cardsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ProfilesTableReferences(
                                db,
                                table,
                                p0,
                              ).cardsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'profile_id',
                          typedResults: items,
                        ),
                      if (transactionsRefs)
                        await $_getPrefetchedDataByColumns<
                          Profile,
                          $ProfilesTable,
                          Transaction,
                          $TransactionsTable
                        >(
                          currentTable: table,
                          referencedTable: $$ProfilesTableReferences
                              ._transactionsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ProfilesTableReferences(
                                db,
                                table,
                                p0,
                              ).transactionsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'profile_id',
                          typedResults: items,
                        ),
                      if (plansRefs)
                        await $_getPrefetchedDataByColumns<
                          Profile,
                          $ProfilesTable,
                          Plan,
                          $PlansTable
                        >(
                          currentTable: table,
                          referencedTable: $$ProfilesTableReferences
                              ._plansRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ProfilesTableReferences(
                                db,
                                table,
                                p0,
                              ).plansRefs,
                          currentColumn: 'id',
                          referencedColumn: 'profile_id',
                          typedResults: items,
                        ),
                      if (goalsRefs)
                        await $_getPrefetchedDataByColumns<
                          Profile,
                          $ProfilesTable,
                          Goal,
                          $GoalsTable
                        >(
                          currentTable: table,
                          referencedTable: $$ProfilesTableReferences
                              ._goalsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ProfilesTableReferences(
                                db,
                                table,
                                p0,
                              ).goalsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'profile_id',
                          typedResults: items,
                        ),
                      if (splitGroupsRefs)
                        await $_getPrefetchedDataByColumns<
                          Profile,
                          $ProfilesTable,
                          SplitGroup,
                          $SplitGroupsTable
                        >(
                          currentTable: table,
                          referencedTable: $$ProfilesTableReferences
                              ._splitGroupsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ProfilesTableReferences(
                                db,
                                table,
                                p0,
                              ).splitGroupsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'profile_id',
                          typedResults: items,
                        ),
                      if (documentsRefs)
                        await $_getPrefetchedDataByColumns<
                          Profile,
                          $ProfilesTable,
                          Document,
                          $DocumentsTable
                        >(
                          currentTable: table,
                          referencedTable: $$ProfilesTableReferences
                              ._documentsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ProfilesTableReferences(
                                db,
                                table,
                                p0,
                              ).documentsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'profile_id',
                          typedResults: items,
                        ),
                      if (subscriptionsRefs)
                        await $_getPrefetchedDataByColumns<
                          Profile,
                          $ProfilesTable,
                          Subscription,
                          $SubscriptionsTable
                        >(
                          currentTable: table,
                          referencedTable: $$ProfilesTableReferences
                              ._subscriptionsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ProfilesTableReferences(
                                db,
                                table,
                                p0,
                              ).subscriptionsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'profile_id',
                          typedResults: items,
                        ),
                      if (emisRefs)
                        await $_getPrefetchedDataByColumns<
                          Profile,
                          $ProfilesTable,
                          Emi,
                          $EmisTable
                        >(
                          currentTable: table,
                          referencedTable: $$ProfilesTableReferences
                              ._emisRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ProfilesTableReferences(db, table, p0).emisRefs,
                          currentColumn: 'id',
                          referencedColumn: 'profile_id',
                          typedResults: items,
                        ),
                      if (valuationSnapshotsRefs)
                        await $_getPrefetchedDataByColumns<
                          Profile,
                          $ProfilesTable,
                          ValuationSnapshot,
                          $ValuationSnapshotsTable
                        >(
                          currentTable: table,
                          referencedTable: $$ProfilesTableReferences
                              ._valuationSnapshotsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ProfilesTableReferences(
                                db,
                                table,
                                p0,
                              ).valuationSnapshotsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'profile_id',
                          typedResults: items,
                        ),
                      if (investmentHoldingsRefs)
                        await $_getPrefetchedDataByColumns<
                          Profile,
                          $ProfilesTable,
                          InvestmentHolding,
                          $InvestmentHoldingsTable
                        >(
                          currentTable: table,
                          referencedTable: $$ProfilesTableReferences
                              ._investmentHoldingsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ProfilesTableReferences(
                                db,
                                table,
                                p0,
                              ).investmentHoldingsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'profile_id',
                          typedResults: items,
                        ),
                      if (investmentTransactionsRefs)
                        await $_getPrefetchedDataByColumns<
                          Profile,
                          $ProfilesTable,
                          InvestmentTransaction,
                          $InvestmentTransactionsTable
                        >(
                          currentTable: table,
                          referencedTable: $$ProfilesTableReferences
                              ._investmentTransactionsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ProfilesTableReferences(
                                db,
                                table,
                                p0,
                              ).investmentTransactionsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'profile_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$ProfilesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ProfilesTable,
      Profile,
      $$ProfilesTableFilterComposer,
      $$ProfilesTableOrderingComposer,
      $$ProfilesTableAnnotationComposer,
      $$ProfilesTableCreateCompanionBuilder,
      $$ProfilesTableUpdateCompanionBuilder,
      (Profile, $$ProfilesTableReferences),
      Profile,
      PrefetchHooks Function({
        bool userId,
        bool accountsRefs,
        bool cardsRefs,
        bool transactionsRefs,
        bool plansRefs,
        bool goalsRefs,
        bool splitGroupsRefs,
        bool documentsRefs,
        bool subscriptionsRefs,
        bool emisRefs,
        bool valuationSnapshotsRefs,
        bool investmentHoldingsRefs,
        bool investmentTransactionsRefs,
      })
    >;
typedef $$AccountsTableCreateCompanionBuilder = AccountsCompanion Function({
  required String id,
  required String profileId,
  required String name,
  required String institution,
  required String type,
  Value<String> currency,
  Value<int> balanceMinor,
  Value<String?> lastFour,
  Value<bool> isArchived,
  Value<DateTime> createdAt,
  Value<int> rowid,
});
typedef $$AccountsTableUpdateCompanionBuilder = AccountsCompanion Function({
  Value<String> id,
  Value<String> profileId,
  Value<String> name,
  Value<String> institution,
  Value<String> type,
  Value<String> currency,
  Value<int> balanceMinor,
  Value<String?> lastFour,
  Value<bool> isArchived,
  Value<DateTime> createdAt,
  Value<int> rowid,
});

final class $$AccountsTableReferences
    extends BaseReferences<_$AppDatabase, $AccountsTable, Account> {
  $$AccountsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $ProfilesTable _profileIdTable(_$AppDatabase db) =>
      db.profiles.createAlias('accounts__profile_id__profiles__id');

  $$ProfilesTableProcessedTableManager get profileId {
    final $_column = $_itemColumn<String>('profile_id')!;

    final manager = $$ProfilesTableTableManager(
      $_db,
      $_db.profiles,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_profileIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$SubscriptionsTable, List<Subscription>>
  _subscriptionsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.subscriptions,
    aliasName: 'accounts__id__subscriptions__account_id',
  );

  $$SubscriptionsTableProcessedTableManager get subscriptionsRefs {
    final manager = $$SubscriptionsTableTableManager(
      $_db,
      $_db.subscriptions,
    ).filter((f) => f.accountId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_subscriptionsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$AccountsTableFilterComposer
    extends Composer<_$AppDatabase, $AccountsTable> {
  $$AccountsTableFilterComposer({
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

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get institution => $composableBuilder(
    column: $table.institution,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get currency => $composableBuilder(
    column: $table.currency,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get balanceMinor => $composableBuilder(
    column: $table.balanceMinor,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get lastFour => $composableBuilder(
    column: $table.lastFour,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isArchived => $composableBuilder(
    column: $table.isArchived,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  $$ProfilesTableFilterComposer get profileId {
    final $$ProfilesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.profileId,
      referencedTable: $db.profiles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProfilesTableFilterComposer(
            $db: $db,
            $table: $db.profiles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> subscriptionsRefs(
    Expression<bool> Function($$SubscriptionsTableFilterComposer f) f,
  ) {
    final $$SubscriptionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.subscriptions,
      getReferencedColumn: (t) => t.accountId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SubscriptionsTableFilterComposer(
            $db: $db,
            $table: $db.subscriptions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$AccountsTableOrderingComposer
    extends Composer<_$AppDatabase, $AccountsTable> {
  $$AccountsTableOrderingComposer({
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

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get institution => $composableBuilder(
    column: $table.institution,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get currency => $composableBuilder(
    column: $table.currency,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get balanceMinor => $composableBuilder(
    column: $table.balanceMinor,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lastFour => $composableBuilder(
    column: $table.lastFour,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isArchived => $composableBuilder(
    column: $table.isArchived,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$ProfilesTableOrderingComposer get profileId {
    final $$ProfilesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.profileId,
      referencedTable: $db.profiles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProfilesTableOrderingComposer(
            $db: $db,
            $table: $db.profiles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$AccountsTableAnnotationComposer
    extends Composer<_$AppDatabase, $AccountsTable> {
  $$AccountsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get institution => $composableBuilder(
    column: $table.institution,
    builder: (column) => column,
  );

  GeneratedColumn<String> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumn<String> get currency =>
      $composableBuilder(column: $table.currency, builder: (column) => column);

  GeneratedColumn<int> get balanceMinor => $composableBuilder(
    column: $table.balanceMinor,
    builder: (column) => column,
  );

  GeneratedColumn<String> get lastFour =>
      $composableBuilder(column: $table.lastFour, builder: (column) => column);

  GeneratedColumn<bool> get isArchived => $composableBuilder(
    column: $table.isArchived,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  $$ProfilesTableAnnotationComposer get profileId {
    final $$ProfilesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.profileId,
      referencedTable: $db.profiles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProfilesTableAnnotationComposer(
            $db: $db,
            $table: $db.profiles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> subscriptionsRefs<T extends Object>(
    Expression<T> Function($$SubscriptionsTableAnnotationComposer a) f,
  ) {
    final $$SubscriptionsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.subscriptions,
      getReferencedColumn: (t) => t.accountId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SubscriptionsTableAnnotationComposer(
            $db: $db,
            $table: $db.subscriptions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$AccountsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AccountsTable,
          Account,
          $$AccountsTableFilterComposer,
          $$AccountsTableOrderingComposer,
          $$AccountsTableAnnotationComposer,
          $$AccountsTableCreateCompanionBuilder,
          $$AccountsTableUpdateCompanionBuilder,
          (Account, $$AccountsTableReferences),
          Account,
          PrefetchHooks Function({bool profileId, bool subscriptionsRefs})
        > {
  $$AccountsTableTableManager(_$AppDatabase db, $AccountsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AccountsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AccountsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AccountsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> profileId = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> institution = const Value.absent(),
                Value<String> type = const Value.absent(),
                Value<String> currency = const Value.absent(),
                Value<int> balanceMinor = const Value.absent(),
                Value<String?> lastFour = const Value.absent(),
                Value<bool> isArchived = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AccountsCompanion(
                id: id,
                profileId: profileId,
                name: name,
                institution: institution,
                type: type,
                currency: currency,
                balanceMinor: balanceMinor,
                lastFour: lastFour,
                isArchived: isArchived,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String profileId,
                required String name,
                required String institution,
                required String type,
                Value<String> currency = const Value.absent(),
                Value<int> balanceMinor = const Value.absent(),
                Value<String?> lastFour = const Value.absent(),
                Value<bool> isArchived = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AccountsCompanion.insert(
                id: id,
                profileId: profileId,
                name: name,
                institution: institution,
                type: type,
                currency: currency,
                balanceMinor: balanceMinor,
                lastFour: lastFour,
                isArchived: isArchived,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AccountsTable, Account>(table),
                  $$AccountsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({profileId = false, subscriptionsRefs = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (subscriptionsRefs) db.subscriptions,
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
                        if (profileId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.profileId,
                            referencedTable: $$AccountsTableReferences
                                ._profileIdTable(db),
                            referencedColumn: $$AccountsTableReferences
                                ._profileIdTable(db)
                                .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (subscriptionsRefs)
                        await $_getPrefetchedDataByColumns<
                          Account,
                          $AccountsTable,
                          Subscription,
                          $SubscriptionsTable
                        >(
                          currentTable: table,
                          referencedTable: $$AccountsTableReferences
                              ._subscriptionsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$AccountsTableReferences(
                                db,
                                table,
                                p0,
                              ).subscriptionsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'account_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$AccountsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AccountsTable,
      Account,
      $$AccountsTableFilterComposer,
      $$AccountsTableOrderingComposer,
      $$AccountsTableAnnotationComposer,
      $$AccountsTableCreateCompanionBuilder,
      $$AccountsTableUpdateCompanionBuilder,
      (Account, $$AccountsTableReferences),
      Account,
      PrefetchHooks Function({bool profileId, bool subscriptionsRefs})
    >;
typedef $$CardsTableCreateCompanionBuilder = CardsCompanion Function({
  required String id,
  required String profileId,
  required String name,
  required String kind,
  Value<String?> lastFour,
  Value<int> limitMinor,
  Value<int> outstandingMinor,
  Value<DateTime?> paymentDueAt,
  Value<String> colorHex,
  Value<String> cardNetwork,
  Value<DateTime> createdAt,
  Value<int> rowid,
});
typedef $$CardsTableUpdateCompanionBuilder = CardsCompanion Function({
  Value<String> id,
  Value<String> profileId,
  Value<String> name,
  Value<String> kind,
  Value<String?> lastFour,
  Value<int> limitMinor,
  Value<int> outstandingMinor,
  Value<DateTime?> paymentDueAt,
  Value<String> colorHex,
  Value<String> cardNetwork,
  Value<DateTime> createdAt,
  Value<int> rowid,
});

final class $$CardsTableReferences
    extends BaseReferences<_$AppDatabase, $CardsTable, Card> {
  $$CardsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $ProfilesTable _profileIdTable(_$AppDatabase db) =>
      db.profiles.createAlias('cards__profile_id__profiles__id');

  $$ProfilesTableProcessedTableManager get profileId {
    final $_column = $_itemColumn<String>('profile_id')!;

    final manager = $$ProfilesTableTableManager(
      $_db,
      $_db.profiles,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_profileIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$SubscriptionsTable, List<Subscription>>
  _subscriptionsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.subscriptions,
    aliasName: 'cards__id__subscriptions__card_id',
  );

  $$SubscriptionsTableProcessedTableManager get subscriptionsRefs {
    final manager = $$SubscriptionsTableTableManager(
      $_db,
      $_db.subscriptions,
    ).filter((f) => f.cardId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_subscriptionsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$CardsTableFilterComposer extends Composer<_$AppDatabase, $CardsTable> {
  $$CardsTableFilterComposer({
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

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get lastFour => $composableBuilder(
    column: $table.lastFour,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get limitMinor => $composableBuilder(
    column: $table.limitMinor,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get outstandingMinor => $composableBuilder(
    column: $table.outstandingMinor,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get paymentDueAt => $composableBuilder(
    column: $table.paymentDueAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get colorHex => $composableBuilder(
    column: $table.colorHex,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get cardNetwork => $composableBuilder(
    column: $table.cardNetwork,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  $$ProfilesTableFilterComposer get profileId {
    final $$ProfilesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.profileId,
      referencedTable: $db.profiles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProfilesTableFilterComposer(
            $db: $db,
            $table: $db.profiles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> subscriptionsRefs(
    Expression<bool> Function($$SubscriptionsTableFilterComposer f) f,
  ) {
    final $$SubscriptionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.subscriptions,
      getReferencedColumn: (t) => t.cardId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SubscriptionsTableFilterComposer(
            $db: $db,
            $table: $db.subscriptions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$CardsTableOrderingComposer
    extends Composer<_$AppDatabase, $CardsTable> {
  $$CardsTableOrderingComposer({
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

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lastFour => $composableBuilder(
    column: $table.lastFour,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get limitMinor => $composableBuilder(
    column: $table.limitMinor,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get outstandingMinor => $composableBuilder(
    column: $table.outstandingMinor,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get paymentDueAt => $composableBuilder(
    column: $table.paymentDueAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get colorHex => $composableBuilder(
    column: $table.colorHex,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get cardNetwork => $composableBuilder(
    column: $table.cardNetwork,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$ProfilesTableOrderingComposer get profileId {
    final $$ProfilesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.profileId,
      referencedTable: $db.profiles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProfilesTableOrderingComposer(
            $db: $db,
            $table: $db.profiles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$CardsTableAnnotationComposer
    extends Composer<_$AppDatabase, $CardsTable> {
  $$CardsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<String> get lastFour =>
      $composableBuilder(column: $table.lastFour, builder: (column) => column);

  GeneratedColumn<int> get limitMinor => $composableBuilder(
    column: $table.limitMinor,
    builder: (column) => column,
  );

  GeneratedColumn<int> get outstandingMinor => $composableBuilder(
    column: $table.outstandingMinor,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get paymentDueAt => $composableBuilder(
    column: $table.paymentDueAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get colorHex =>
      $composableBuilder(column: $table.colorHex, builder: (column) => column);

  GeneratedColumn<String> get cardNetwork => $composableBuilder(
    column: $table.cardNetwork,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  $$ProfilesTableAnnotationComposer get profileId {
    final $$ProfilesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.profileId,
      referencedTable: $db.profiles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProfilesTableAnnotationComposer(
            $db: $db,
            $table: $db.profiles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> subscriptionsRefs<T extends Object>(
    Expression<T> Function($$SubscriptionsTableAnnotationComposer a) f,
  ) {
    final $$SubscriptionsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.subscriptions,
      getReferencedColumn: (t) => t.cardId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SubscriptionsTableAnnotationComposer(
            $db: $db,
            $table: $db.subscriptions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$CardsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CardsTable,
          Card,
          $$CardsTableFilterComposer,
          $$CardsTableOrderingComposer,
          $$CardsTableAnnotationComposer,
          $$CardsTableCreateCompanionBuilder,
          $$CardsTableUpdateCompanionBuilder,
          (Card, $$CardsTableReferences),
          Card,
          PrefetchHooks Function({bool profileId, bool subscriptionsRefs})
        > {
  $$CardsTableTableManager(_$AppDatabase db, $CardsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CardsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CardsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CardsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> profileId = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> kind = const Value.absent(),
                Value<String?> lastFour = const Value.absent(),
                Value<int> limitMinor = const Value.absent(),
                Value<int> outstandingMinor = const Value.absent(),
                Value<DateTime?> paymentDueAt = const Value.absent(),
                Value<String> colorHex = const Value.absent(),
                Value<String> cardNetwork = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CardsCompanion(
                id: id,
                profileId: profileId,
                name: name,
                kind: kind,
                lastFour: lastFour,
                limitMinor: limitMinor,
                outstandingMinor: outstandingMinor,
                paymentDueAt: paymentDueAt,
                colorHex: colorHex,
                cardNetwork: cardNetwork,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String profileId,
                required String name,
                required String kind,
                Value<String?> lastFour = const Value.absent(),
                Value<int> limitMinor = const Value.absent(),
                Value<int> outstandingMinor = const Value.absent(),
                Value<DateTime?> paymentDueAt = const Value.absent(),
                Value<String> colorHex = const Value.absent(),
                Value<String> cardNetwork = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CardsCompanion.insert(
                id: id,
                profileId: profileId,
                name: name,
                kind: kind,
                lastFour: lastFour,
                limitMinor: limitMinor,
                outstandingMinor: outstandingMinor,
                paymentDueAt: paymentDueAt,
                colorHex: colorHex,
                cardNetwork: cardNetwork,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CardsTable, Card>(table),
                  $$CardsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({profileId = false, subscriptionsRefs = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (subscriptionsRefs) db.subscriptions,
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
                        if (profileId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.profileId,
                            referencedTable: $$CardsTableReferences
                                ._profileIdTable(db),
                            referencedColumn: $$CardsTableReferences
                                ._profileIdTable(db)
                                .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (subscriptionsRefs)
                        await $_getPrefetchedDataByColumns<
                          Card,
                          $CardsTable,
                          Subscription,
                          $SubscriptionsTable
                        >(
                          currentTable: table,
                          referencedTable: $$CardsTableReferences
                              ._subscriptionsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$CardsTableReferences(
                                db,
                                table,
                                p0,
                              ).subscriptionsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'card_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$CardsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CardsTable,
      Card,
      $$CardsTableFilterComposer,
      $$CardsTableOrderingComposer,
      $$CardsTableAnnotationComposer,
      $$CardsTableCreateCompanionBuilder,
      $$CardsTableUpdateCompanionBuilder,
      (Card, $$CardsTableReferences),
      Card,
      PrefetchHooks Function({bool profileId, bool subscriptionsRefs})
    >;
typedef $$TransactionsTableCreateCompanionBuilder =
    TransactionsCompanion Function({
      required String id,
      required String profileId,
      required String accountId,
      Value<String?> destinationAccountId,
      required String type,
      required int amountMinor,
      required String category,
      Value<String?> subcategory,
      required DateTime occurredAt,
      Value<String?> notes,
      Value<String?> merchant,
      Value<String> source,
      Value<String> reviewStatus,
      Value<String?> paymentRef,
      Value<bool> isDuplicateCandidate,
      Value<DateTime> createdAt,
      Value<int> rowid,
    });
typedef $$TransactionsTableUpdateCompanionBuilder =
    TransactionsCompanion Function({
      Value<String> id,
      Value<String> profileId,
      Value<String> accountId,
      Value<String?> destinationAccountId,
      Value<String> type,
      Value<int> amountMinor,
      Value<String> category,
      Value<String?> subcategory,
      Value<DateTime> occurredAt,
      Value<String?> notes,
      Value<String?> merchant,
      Value<String> source,
      Value<String> reviewStatus,
      Value<String?> paymentRef,
      Value<bool> isDuplicateCandidate,
      Value<DateTime> createdAt,
      Value<int> rowid,
    });

final class $$TransactionsTableReferences
    extends BaseReferences<_$AppDatabase, $TransactionsTable, Transaction> {
  $$TransactionsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $ProfilesTable _profileIdTable(_$AppDatabase db) =>
      db.profiles.createAlias('transactions__profile_id__profiles__id');

  $$ProfilesTableProcessedTableManager get profileId {
    final $_column = $_itemColumn<String>('profile_id')!;

    final manager = $$ProfilesTableTableManager(
      $_db,
      $_db.profiles,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_profileIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $AccountsTable _accountIdTable(_$AppDatabase db) =>
      db.accounts.createAlias('transactions__account_id__accounts__id');

  $$AccountsTableProcessedTableManager get accountId {
    final $_column = $_itemColumn<String>('account_id')!;

    final manager = $$AccountsTableTableManager(
      $_db,
      $_db.accounts,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_accountIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $AccountsTable _destinationAccountIdTable(_$AppDatabase db) => db
      .accounts
      .createAlias('transactions__destination_account_id__accounts__id');

  $$AccountsTableProcessedTableManager? get destinationAccountId {
    final $_column = $_itemColumn<String>('destination_account_id');
    if ($_column == null) return null;
    final manager = $$AccountsTableTableManager(
      $_db,
      $_db.accounts,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(
      _destinationAccountIdTable($_db),
    );
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$TransactionsTableFilterComposer
    extends Composer<_$AppDatabase, $TransactionsTable> {
  $$TransactionsTableFilterComposer({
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

  ColumnFilters<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get amountMinor => $composableBuilder(
    column: $table.amountMinor,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get subcategory => $composableBuilder(
    column: $table.subcategory,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get occurredAt => $composableBuilder(
    column: $table.occurredAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get merchant => $composableBuilder(
    column: $table.merchant,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get reviewStatus => $composableBuilder(
    column: $table.reviewStatus,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get paymentRef => $composableBuilder(
    column: $table.paymentRef,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isDuplicateCandidate => $composableBuilder(
    column: $table.isDuplicateCandidate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  $$ProfilesTableFilterComposer get profileId {
    final $$ProfilesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.profileId,
      referencedTable: $db.profiles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProfilesTableFilterComposer(
            $db: $db,
            $table: $db.profiles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$AccountsTableFilterComposer get accountId {
    final $$AccountsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.accountId,
      referencedTable: $db.accounts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AccountsTableFilterComposer(
            $db: $db,
            $table: $db.accounts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$AccountsTableFilterComposer get destinationAccountId {
    final $$AccountsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.destinationAccountId,
      referencedTable: $db.accounts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AccountsTableFilterComposer(
            $db: $db,
            $table: $db.accounts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$TransactionsTableOrderingComposer
    extends Composer<_$AppDatabase, $TransactionsTable> {
  $$TransactionsTableOrderingComposer({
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

  ColumnOrderings<String> get type => $composableBuilder(
    column: $table.type,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get amountMinor => $composableBuilder(
    column: $table.amountMinor,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get subcategory => $composableBuilder(
    column: $table.subcategory,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get occurredAt => $composableBuilder(
    column: $table.occurredAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get merchant => $composableBuilder(
    column: $table.merchant,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get reviewStatus => $composableBuilder(
    column: $table.reviewStatus,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get paymentRef => $composableBuilder(
    column: $table.paymentRef,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isDuplicateCandidate => $composableBuilder(
    column: $table.isDuplicateCandidate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$ProfilesTableOrderingComposer get profileId {
    final $$ProfilesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.profileId,
      referencedTable: $db.profiles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProfilesTableOrderingComposer(
            $db: $db,
            $table: $db.profiles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$AccountsTableOrderingComposer get accountId {
    final $$AccountsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.accountId,
      referencedTable: $db.accounts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AccountsTableOrderingComposer(
            $db: $db,
            $table: $db.accounts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$AccountsTableOrderingComposer get destinationAccountId {
    final $$AccountsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.destinationAccountId,
      referencedTable: $db.accounts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AccountsTableOrderingComposer(
            $db: $db,
            $table: $db.accounts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$TransactionsTableAnnotationComposer
    extends Composer<_$AppDatabase, $TransactionsTable> {
  $$TransactionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumn<int> get amountMinor => $composableBuilder(
    column: $table.amountMinor,
    builder: (column) => column,
  );

  GeneratedColumn<String> get category =>
      $composableBuilder(column: $table.category, builder: (column) => column);

  GeneratedColumn<String> get subcategory => $composableBuilder(
    column: $table.subcategory,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get occurredAt => $composableBuilder(
    column: $table.occurredAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumn<String> get merchant =>
      $composableBuilder(column: $table.merchant, builder: (column) => column);

  GeneratedColumn<String> get source =>
      $composableBuilder(column: $table.source, builder: (column) => column);

  GeneratedColumn<String> get reviewStatus => $composableBuilder(
    column: $table.reviewStatus,
    builder: (column) => column,
  );

  GeneratedColumn<String> get paymentRef => $composableBuilder(
    column: $table.paymentRef,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isDuplicateCandidate => $composableBuilder(
    column: $table.isDuplicateCandidate,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  $$ProfilesTableAnnotationComposer get profileId {
    final $$ProfilesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.profileId,
      referencedTable: $db.profiles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProfilesTableAnnotationComposer(
            $db: $db,
            $table: $db.profiles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$AccountsTableAnnotationComposer get accountId {
    final $$AccountsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.accountId,
      referencedTable: $db.accounts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AccountsTableAnnotationComposer(
            $db: $db,
            $table: $db.accounts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$AccountsTableAnnotationComposer get destinationAccountId {
    final $$AccountsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.destinationAccountId,
      referencedTable: $db.accounts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AccountsTableAnnotationComposer(
            $db: $db,
            $table: $db.accounts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$TransactionsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $TransactionsTable,
          Transaction,
          $$TransactionsTableFilterComposer,
          $$TransactionsTableOrderingComposer,
          $$TransactionsTableAnnotationComposer,
          $$TransactionsTableCreateCompanionBuilder,
          $$TransactionsTableUpdateCompanionBuilder,
          (Transaction, $$TransactionsTableReferences),
          Transaction,
          PrefetchHooks Function({
            bool profileId,
            bool accountId,
            bool destinationAccountId,
          })
        > {
  $$TransactionsTableTableManager(_$AppDatabase db, $TransactionsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TransactionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TransactionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TransactionsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> profileId = const Value.absent(),
                Value<String> accountId = const Value.absent(),
                Value<String?> destinationAccountId = const Value.absent(),
                Value<String> type = const Value.absent(),
                Value<int> amountMinor = const Value.absent(),
                Value<String> category = const Value.absent(),
                Value<String?> subcategory = const Value.absent(),
                Value<DateTime> occurredAt = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<String?> merchant = const Value.absent(),
                Value<String> source = const Value.absent(),
                Value<String> reviewStatus = const Value.absent(),
                Value<String?> paymentRef = const Value.absent(),
                Value<bool> isDuplicateCandidate = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TransactionsCompanion(
                id: id,
                profileId: profileId,
                accountId: accountId,
                destinationAccountId: destinationAccountId,
                type: type,
                amountMinor: amountMinor,
                category: category,
                subcategory: subcategory,
                occurredAt: occurredAt,
                notes: notes,
                merchant: merchant,
                source: source,
                reviewStatus: reviewStatus,
                paymentRef: paymentRef,
                isDuplicateCandidate: isDuplicateCandidate,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String profileId,
                required String accountId,
                Value<String?> destinationAccountId = const Value.absent(),
                required String type,
                required int amountMinor,
                required String category,
                Value<String?> subcategory = const Value.absent(),
                required DateTime occurredAt,
                Value<String?> notes = const Value.absent(),
                Value<String?> merchant = const Value.absent(),
                Value<String> source = const Value.absent(),
                Value<String> reviewStatus = const Value.absent(),
                Value<String?> paymentRef = const Value.absent(),
                Value<bool> isDuplicateCandidate = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => TransactionsCompanion.insert(
                id: id,
                profileId: profileId,
                accountId: accountId,
                destinationAccountId: destinationAccountId,
                type: type,
                amountMinor: amountMinor,
                category: category,
                subcategory: subcategory,
                occurredAt: occurredAt,
                notes: notes,
                merchant: merchant,
                source: source,
                reviewStatus: reviewStatus,
                paymentRef: paymentRef,
                isDuplicateCandidate: isDuplicateCandidate,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$TransactionsTable, Transaction>(table),
                  $$TransactionsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                profileId = false,
                accountId = false,
                destinationAccountId = false,
              }) {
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
                        if (profileId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.profileId,
                            referencedTable: $$TransactionsTableReferences
                                ._profileIdTable(db),
                            referencedColumn: $$TransactionsTableReferences
                                ._profileIdTable(db)
                                .id,
                          ) as T;
                        }
                        if (accountId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.accountId,
                            referencedTable: $$TransactionsTableReferences
                                ._accountIdTable(db),
                            referencedColumn: $$TransactionsTableReferences
                                ._accountIdTable(db)
                                .id,
                          ) as T;
                        }
                        if (destinationAccountId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.destinationAccountId,
                            referencedTable: $$TransactionsTableReferences
                                ._destinationAccountIdTable(db),
                            referencedColumn: $$TransactionsTableReferences
                                ._destinationAccountIdTable(db)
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

typedef $$TransactionsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $TransactionsTable,
      Transaction,
      $$TransactionsTableFilterComposer,
      $$TransactionsTableOrderingComposer,
      $$TransactionsTableAnnotationComposer,
      $$TransactionsTableCreateCompanionBuilder,
      $$TransactionsTableUpdateCompanionBuilder,
      (Transaction, $$TransactionsTableReferences),
      Transaction,
      PrefetchHooks Function({
        bool profileId,
        bool accountId,
        bool destinationAccountId,
      })
    >;
typedef $$PlansTableCreateCompanionBuilder = PlansCompanion Function({
  required String id,
  required String profileId,
  Value<String> name,
  Value<int> currentAge,
  Value<int> retirementAge,
  Value<int> currentInvestmentMinor,
  Value<int> monthlyInvestmentMinor,
  Value<int> monthlyExpenseMinor,
  Value<double> annualReturnRate,
  Value<double> inflationRate,
  Value<double> withdrawalRate,
  Value<DateTime> createdAt,
  Value<int> rowid,
});
typedef $$PlansTableUpdateCompanionBuilder = PlansCompanion Function({
  Value<String> id,
  Value<String> profileId,
  Value<String> name,
  Value<int> currentAge,
  Value<int> retirementAge,
  Value<int> currentInvestmentMinor,
  Value<int> monthlyInvestmentMinor,
  Value<int> monthlyExpenseMinor,
  Value<double> annualReturnRate,
  Value<double> inflationRate,
  Value<double> withdrawalRate,
  Value<DateTime> createdAt,
  Value<int> rowid,
});

final class $$PlansTableReferences
    extends BaseReferences<_$AppDatabase, $PlansTable, Plan> {
  $$PlansTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $ProfilesTable _profileIdTable(_$AppDatabase db) =>
      db.profiles.createAlias('plans__profile_id__profiles__id');

  $$ProfilesTableProcessedTableManager get profileId {
    final $_column = $_itemColumn<String>('profile_id')!;

    final manager = $$ProfilesTableTableManager(
      $_db,
      $_db.profiles,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_profileIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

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

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get currentAge => $composableBuilder(
    column: $table.currentAge,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get retirementAge => $composableBuilder(
    column: $table.retirementAge,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get currentInvestmentMinor => $composableBuilder(
    column: $table.currentInvestmentMinor,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get monthlyInvestmentMinor => $composableBuilder(
    column: $table.monthlyInvestmentMinor,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get monthlyExpenseMinor => $composableBuilder(
    column: $table.monthlyExpenseMinor,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get annualReturnRate => $composableBuilder(
    column: $table.annualReturnRate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get inflationRate => $composableBuilder(
    column: $table.inflationRate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get withdrawalRate => $composableBuilder(
    column: $table.withdrawalRate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  $$ProfilesTableFilterComposer get profileId {
    final $$ProfilesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.profileId,
      referencedTable: $db.profiles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProfilesTableFilterComposer(
            $db: $db,
            $table: $db.profiles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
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

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get currentAge => $composableBuilder(
    column: $table.currentAge,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get retirementAge => $composableBuilder(
    column: $table.retirementAge,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get currentInvestmentMinor => $composableBuilder(
    column: $table.currentInvestmentMinor,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get monthlyInvestmentMinor => $composableBuilder(
    column: $table.monthlyInvestmentMinor,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get monthlyExpenseMinor => $composableBuilder(
    column: $table.monthlyExpenseMinor,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get annualReturnRate => $composableBuilder(
    column: $table.annualReturnRate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get inflationRate => $composableBuilder(
    column: $table.inflationRate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get withdrawalRate => $composableBuilder(
    column: $table.withdrawalRate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$ProfilesTableOrderingComposer get profileId {
    final $$ProfilesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.profileId,
      referencedTable: $db.profiles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProfilesTableOrderingComposer(
            $db: $db,
            $table: $db.profiles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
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

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<int> get currentAge => $composableBuilder(
    column: $table.currentAge,
    builder: (column) => column,
  );

  GeneratedColumn<int> get retirementAge => $composableBuilder(
    column: $table.retirementAge,
    builder: (column) => column,
  );

  GeneratedColumn<int> get currentInvestmentMinor => $composableBuilder(
    column: $table.currentInvestmentMinor,
    builder: (column) => column,
  );

  GeneratedColumn<int> get monthlyInvestmentMinor => $composableBuilder(
    column: $table.monthlyInvestmentMinor,
    builder: (column) => column,
  );

  GeneratedColumn<int> get monthlyExpenseMinor => $composableBuilder(
    column: $table.monthlyExpenseMinor,
    builder: (column) => column,
  );

  GeneratedColumn<double> get annualReturnRate => $composableBuilder(
    column: $table.annualReturnRate,
    builder: (column) => column,
  );

  GeneratedColumn<double> get inflationRate => $composableBuilder(
    column: $table.inflationRate,
    builder: (column) => column,
  );

  GeneratedColumn<double> get withdrawalRate => $composableBuilder(
    column: $table.withdrawalRate,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  $$ProfilesTableAnnotationComposer get profileId {
    final $$ProfilesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.profileId,
      referencedTable: $db.profiles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProfilesTableAnnotationComposer(
            $db: $db,
            $table: $db.profiles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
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
          (Plan, $$PlansTableReferences),
          Plan,
          PrefetchHooks Function({bool profileId})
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
                Value<String> profileId = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<int> currentAge = const Value.absent(),
                Value<int> retirementAge = const Value.absent(),
                Value<int> currentInvestmentMinor = const Value.absent(),
                Value<int> monthlyInvestmentMinor = const Value.absent(),
                Value<int> monthlyExpenseMinor = const Value.absent(),
                Value<double> annualReturnRate = const Value.absent(),
                Value<double> inflationRate = const Value.absent(),
                Value<double> withdrawalRate = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PlansCompanion(
                id: id,
                profileId: profileId,
                name: name,
                currentAge: currentAge,
                retirementAge: retirementAge,
                currentInvestmentMinor: currentInvestmentMinor,
                monthlyInvestmentMinor: monthlyInvestmentMinor,
                monthlyExpenseMinor: monthlyExpenseMinor,
                annualReturnRate: annualReturnRate,
                inflationRate: inflationRate,
                withdrawalRate: withdrawalRate,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String profileId,
                Value<String> name = const Value.absent(),
                Value<int> currentAge = const Value.absent(),
                Value<int> retirementAge = const Value.absent(),
                Value<int> currentInvestmentMinor = const Value.absent(),
                Value<int> monthlyInvestmentMinor = const Value.absent(),
                Value<int> monthlyExpenseMinor = const Value.absent(),
                Value<double> annualReturnRate = const Value.absent(),
                Value<double> inflationRate = const Value.absent(),
                Value<double> withdrawalRate = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PlansCompanion.insert(
                id: id,
                profileId: profileId,
                name: name,
                currentAge: currentAge,
                retirementAge: retirementAge,
                currentInvestmentMinor: currentInvestmentMinor,
                monthlyInvestmentMinor: monthlyInvestmentMinor,
                monthlyExpenseMinor: monthlyExpenseMinor,
                annualReturnRate: annualReturnRate,
                inflationRate: inflationRate,
                withdrawalRate: withdrawalRate,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PlansTable, Plan>(table),
                  $$PlansTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({profileId = false}) {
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
                    if (profileId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.profileId,
                        referencedTable: $$PlansTableReferences._profileIdTable(
                          db,
                        ),
                        referencedColumn: $$PlansTableReferences
                            ._profileIdTable(db)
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
      (Plan, $$PlansTableReferences),
      Plan,
      PrefetchHooks Function({bool profileId})
    >;
typedef $$GoalsTableCreateCompanionBuilder = GoalsCompanion Function({
  required String id,
  required String profileId,
  required String title,
  required int targetAmountMinor,
  Value<int> currentSavedMinor,
  required DateTime targetDate,
  Value<int> monthlyContributionMinor,
  Value<String> iconName,
  Value<DateTime> createdAt,
  Value<int> rowid,
});
typedef $$GoalsTableUpdateCompanionBuilder = GoalsCompanion Function({
  Value<String> id,
  Value<String> profileId,
  Value<String> title,
  Value<int> targetAmountMinor,
  Value<int> currentSavedMinor,
  Value<DateTime> targetDate,
  Value<int> monthlyContributionMinor,
  Value<String> iconName,
  Value<DateTime> createdAt,
  Value<int> rowid,
});

final class $$GoalsTableReferences
    extends BaseReferences<_$AppDatabase, $GoalsTable, Goal> {
  $$GoalsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $ProfilesTable _profileIdTable(_$AppDatabase db) =>
      db.profiles.createAlias('goals__profile_id__profiles__id');

  $$ProfilesTableProcessedTableManager get profileId {
    final $_column = $_itemColumn<String>('profile_id')!;

    final manager = $$ProfilesTableTableManager(
      $_db,
      $_db.profiles,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_profileIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$GoalsTableFilterComposer extends Composer<_$AppDatabase, $GoalsTable> {
  $$GoalsTableFilterComposer({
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

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get targetAmountMinor => $composableBuilder(
    column: $table.targetAmountMinor,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get currentSavedMinor => $composableBuilder(
    column: $table.currentSavedMinor,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get targetDate => $composableBuilder(
    column: $table.targetDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get monthlyContributionMinor => $composableBuilder(
    column: $table.monthlyContributionMinor,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get iconName => $composableBuilder(
    column: $table.iconName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  $$ProfilesTableFilterComposer get profileId {
    final $$ProfilesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.profileId,
      referencedTable: $db.profiles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProfilesTableFilterComposer(
            $db: $db,
            $table: $db.profiles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$GoalsTableOrderingComposer
    extends Composer<_$AppDatabase, $GoalsTable> {
  $$GoalsTableOrderingComposer({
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

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get targetAmountMinor => $composableBuilder(
    column: $table.targetAmountMinor,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get currentSavedMinor => $composableBuilder(
    column: $table.currentSavedMinor,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get targetDate => $composableBuilder(
    column: $table.targetDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get monthlyContributionMinor => $composableBuilder(
    column: $table.monthlyContributionMinor,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get iconName => $composableBuilder(
    column: $table.iconName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$ProfilesTableOrderingComposer get profileId {
    final $$ProfilesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.profileId,
      referencedTable: $db.profiles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProfilesTableOrderingComposer(
            $db: $db,
            $table: $db.profiles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$GoalsTableAnnotationComposer
    extends Composer<_$AppDatabase, $GoalsTable> {
  $$GoalsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<int> get targetAmountMinor => $composableBuilder(
    column: $table.targetAmountMinor,
    builder: (column) => column,
  );

  GeneratedColumn<int> get currentSavedMinor => $composableBuilder(
    column: $table.currentSavedMinor,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get targetDate => $composableBuilder(
    column: $table.targetDate,
    builder: (column) => column,
  );

  GeneratedColumn<int> get monthlyContributionMinor => $composableBuilder(
    column: $table.monthlyContributionMinor,
    builder: (column) => column,
  );

  GeneratedColumn<String> get iconName =>
      $composableBuilder(column: $table.iconName, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  $$ProfilesTableAnnotationComposer get profileId {
    final $$ProfilesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.profileId,
      referencedTable: $db.profiles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProfilesTableAnnotationComposer(
            $db: $db,
            $table: $db.profiles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$GoalsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $GoalsTable,
          Goal,
          $$GoalsTableFilterComposer,
          $$GoalsTableOrderingComposer,
          $$GoalsTableAnnotationComposer,
          $$GoalsTableCreateCompanionBuilder,
          $$GoalsTableUpdateCompanionBuilder,
          (Goal, $$GoalsTableReferences),
          Goal,
          PrefetchHooks Function({bool profileId})
        > {
  $$GoalsTableTableManager(_$AppDatabase db, $GoalsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$GoalsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$GoalsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$GoalsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> profileId = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<int> targetAmountMinor = const Value.absent(),
                Value<int> currentSavedMinor = const Value.absent(),
                Value<DateTime> targetDate = const Value.absent(),
                Value<int> monthlyContributionMinor = const Value.absent(),
                Value<String> iconName = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => GoalsCompanion(
                id: id,
                profileId: profileId,
                title: title,
                targetAmountMinor: targetAmountMinor,
                currentSavedMinor: currentSavedMinor,
                targetDate: targetDate,
                monthlyContributionMinor: monthlyContributionMinor,
                iconName: iconName,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String profileId,
                required String title,
                required int targetAmountMinor,
                Value<int> currentSavedMinor = const Value.absent(),
                required DateTime targetDate,
                Value<int> monthlyContributionMinor = const Value.absent(),
                Value<String> iconName = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => GoalsCompanion.insert(
                id: id,
                profileId: profileId,
                title: title,
                targetAmountMinor: targetAmountMinor,
                currentSavedMinor: currentSavedMinor,
                targetDate: targetDate,
                monthlyContributionMinor: monthlyContributionMinor,
                iconName: iconName,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$GoalsTable, Goal>(table),
                  $$GoalsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({profileId = false}) {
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
                    if (profileId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.profileId,
                        referencedTable: $$GoalsTableReferences._profileIdTable(
                          db,
                        ),
                        referencedColumn: $$GoalsTableReferences
                            ._profileIdTable(db)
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

typedef $$GoalsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $GoalsTable,
      Goal,
      $$GoalsTableFilterComposer,
      $$GoalsTableOrderingComposer,
      $$GoalsTableAnnotationComposer,
      $$GoalsTableCreateCompanionBuilder,
      $$GoalsTableUpdateCompanionBuilder,
      (Goal, $$GoalsTableReferences),
      Goal,
      PrefetchHooks Function({bool profileId})
    >;
typedef $$SplitGroupsTableCreateCompanionBuilder =
    SplitGroupsCompanion Function({
      required String id,
      required String profileId,
      required String name,
      required String membersJson,
      Value<DateTime> createdAt,
      Value<int> rowid,
    });
typedef $$SplitGroupsTableUpdateCompanionBuilder =
    SplitGroupsCompanion Function({
      Value<String> id,
      Value<String> profileId,
      Value<String> name,
      Value<String> membersJson,
      Value<DateTime> createdAt,
      Value<int> rowid,
    });

final class $$SplitGroupsTableReferences
    extends BaseReferences<_$AppDatabase, $SplitGroupsTable, SplitGroup> {
  $$SplitGroupsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $ProfilesTable _profileIdTable(_$AppDatabase db) =>
      db.profiles.createAlias('split_groups__profile_id__profiles__id');

  $$ProfilesTableProcessedTableManager get profileId {
    final $_column = $_itemColumn<String>('profile_id')!;

    final manager = $$ProfilesTableTableManager(
      $_db,
      $_db.profiles,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_profileIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$SplitExpensesTable, List<SplitExpense>>
  _splitExpensesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.splitExpenses,
    aliasName: 'split_groups__id__split_expenses__group_id',
  );

  $$SplitExpensesTableProcessedTableManager get splitExpensesRefs {
    final manager = $$SplitExpensesTableTableManager(
      $_db,
      $_db.splitExpenses,
    ).filter((f) => f.groupId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_splitExpensesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$SplitGroupsTableFilterComposer
    extends Composer<_$AppDatabase, $SplitGroupsTable> {
  $$SplitGroupsTableFilterComposer({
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

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get membersJson => $composableBuilder(
    column: $table.membersJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  $$ProfilesTableFilterComposer get profileId {
    final $$ProfilesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.profileId,
      referencedTable: $db.profiles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProfilesTableFilterComposer(
            $db: $db,
            $table: $db.profiles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> splitExpensesRefs(
    Expression<bool> Function($$SplitExpensesTableFilterComposer f) f,
  ) {
    final $$SplitExpensesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.splitExpenses,
      getReferencedColumn: (t) => t.groupId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SplitExpensesTableFilterComposer(
            $db: $db,
            $table: $db.splitExpenses,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$SplitGroupsTableOrderingComposer
    extends Composer<_$AppDatabase, $SplitGroupsTable> {
  $$SplitGroupsTableOrderingComposer({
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

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get membersJson => $composableBuilder(
    column: $table.membersJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$ProfilesTableOrderingComposer get profileId {
    final $$ProfilesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.profileId,
      referencedTable: $db.profiles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProfilesTableOrderingComposer(
            $db: $db,
            $table: $db.profiles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SplitGroupsTableAnnotationComposer
    extends Composer<_$AppDatabase, $SplitGroupsTable> {
  $$SplitGroupsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get membersJson => $composableBuilder(
    column: $table.membersJson,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  $$ProfilesTableAnnotationComposer get profileId {
    final $$ProfilesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.profileId,
      referencedTable: $db.profiles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProfilesTableAnnotationComposer(
            $db: $db,
            $table: $db.profiles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> splitExpensesRefs<T extends Object>(
    Expression<T> Function($$SplitExpensesTableAnnotationComposer a) f,
  ) {
    final $$SplitExpensesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.splitExpenses,
      getReferencedColumn: (t) => t.groupId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SplitExpensesTableAnnotationComposer(
            $db: $db,
            $table: $db.splitExpenses,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$SplitGroupsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SplitGroupsTable,
          SplitGroup,
          $$SplitGroupsTableFilterComposer,
          $$SplitGroupsTableOrderingComposer,
          $$SplitGroupsTableAnnotationComposer,
          $$SplitGroupsTableCreateCompanionBuilder,
          $$SplitGroupsTableUpdateCompanionBuilder,
          (SplitGroup, $$SplitGroupsTableReferences),
          SplitGroup,
          PrefetchHooks Function({bool profileId, bool splitExpensesRefs})
        > {
  $$SplitGroupsTableTableManager(_$AppDatabase db, $SplitGroupsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SplitGroupsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SplitGroupsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SplitGroupsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> profileId = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> membersJson = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SplitGroupsCompanion(
                id: id,
                profileId: profileId,
                name: name,
                membersJson: membersJson,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String profileId,
                required String name,
                required String membersJson,
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SplitGroupsCompanion.insert(
                id: id,
                profileId: profileId,
                name: name,
                membersJson: membersJson,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SplitGroupsTable, SplitGroup>(table),
                  $$SplitGroupsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({profileId = false, splitExpensesRefs = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (splitExpensesRefs) db.splitExpenses,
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
                        if (profileId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.profileId,
                            referencedTable: $$SplitGroupsTableReferences
                                ._profileIdTable(db),
                            referencedColumn: $$SplitGroupsTableReferences
                                ._profileIdTable(db)
                                .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (splitExpensesRefs)
                        await $_getPrefetchedDataByColumns<
                          SplitGroup,
                          $SplitGroupsTable,
                          SplitExpense,
                          $SplitExpensesTable
                        >(
                          currentTable: table,
                          referencedTable: $$SplitGroupsTableReferences
                              ._splitExpensesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$SplitGroupsTableReferences(
                                db,
                                table,
                                p0,
                              ).splitExpensesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'group_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$SplitGroupsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SplitGroupsTable,
      SplitGroup,
      $$SplitGroupsTableFilterComposer,
      $$SplitGroupsTableOrderingComposer,
      $$SplitGroupsTableAnnotationComposer,
      $$SplitGroupsTableCreateCompanionBuilder,
      $$SplitGroupsTableUpdateCompanionBuilder,
      (SplitGroup, $$SplitGroupsTableReferences),
      SplitGroup,
      PrefetchHooks Function({bool profileId, bool splitExpensesRefs})
    >;
typedef $$SplitExpensesTableCreateCompanionBuilder =
    SplitExpensesCompanion Function({
      required String id,
      required String groupId,
      required String title,
      required int amountMinor,
      Value<String> category,
      required String paidByName,
      required DateTime occurredAt,
      Value<DateTime?> settledAt,
      Value<String?> sharesJson,
      Value<DateTime> createdAt,
      Value<int> rowid,
    });
typedef $$SplitExpensesTableUpdateCompanionBuilder =
    SplitExpensesCompanion Function({
      Value<String> id,
      Value<String> groupId,
      Value<String> title,
      Value<int> amountMinor,
      Value<String> category,
      Value<String> paidByName,
      Value<DateTime> occurredAt,
      Value<DateTime?> settledAt,
      Value<String?> sharesJson,
      Value<DateTime> createdAt,
      Value<int> rowid,
    });

final class $$SplitExpensesTableReferences
    extends BaseReferences<_$AppDatabase, $SplitExpensesTable, SplitExpense> {
  $$SplitExpensesTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $SplitGroupsTable _groupIdTable(_$AppDatabase db) =>
      db.splitGroups.createAlias('split_expenses__group_id__split_groups__id');

  $$SplitGroupsTableProcessedTableManager get groupId {
    final $_column = $_itemColumn<String>('group_id')!;

    final manager = $$SplitGroupsTableTableManager(
      $_db,
      $_db.splitGroups,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_groupIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$SplitExpensesTableFilterComposer
    extends Composer<_$AppDatabase, $SplitExpensesTable> {
  $$SplitExpensesTableFilterComposer({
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

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get amountMinor => $composableBuilder(
    column: $table.amountMinor,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get paidByName => $composableBuilder(
    column: $table.paidByName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get occurredAt => $composableBuilder(
    column: $table.occurredAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get settledAt => $composableBuilder(
    column: $table.settledAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sharesJson => $composableBuilder(
    column: $table.sharesJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  $$SplitGroupsTableFilterComposer get groupId {
    final $$SplitGroupsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.groupId,
      referencedTable: $db.splitGroups,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SplitGroupsTableFilterComposer(
            $db: $db,
            $table: $db.splitGroups,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SplitExpensesTableOrderingComposer
    extends Composer<_$AppDatabase, $SplitExpensesTable> {
  $$SplitExpensesTableOrderingComposer({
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

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get amountMinor => $composableBuilder(
    column: $table.amountMinor,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get paidByName => $composableBuilder(
    column: $table.paidByName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get occurredAt => $composableBuilder(
    column: $table.occurredAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get settledAt => $composableBuilder(
    column: $table.settledAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sharesJson => $composableBuilder(
    column: $table.sharesJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$SplitGroupsTableOrderingComposer get groupId {
    final $$SplitGroupsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.groupId,
      referencedTable: $db.splitGroups,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SplitGroupsTableOrderingComposer(
            $db: $db,
            $table: $db.splitGroups,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SplitExpensesTableAnnotationComposer
    extends Composer<_$AppDatabase, $SplitExpensesTable> {
  $$SplitExpensesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<int> get amountMinor => $composableBuilder(
    column: $table.amountMinor,
    builder: (column) => column,
  );

  GeneratedColumn<String> get category =>
      $composableBuilder(column: $table.category, builder: (column) => column);

  GeneratedColumn<String> get paidByName => $composableBuilder(
    column: $table.paidByName,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get occurredAt => $composableBuilder(
    column: $table.occurredAt,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get settledAt =>
      $composableBuilder(column: $table.settledAt, builder: (column) => column);

  GeneratedColumn<String> get sharesJson => $composableBuilder(
    column: $table.sharesJson,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  $$SplitGroupsTableAnnotationComposer get groupId {
    final $$SplitGroupsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.groupId,
      referencedTable: $db.splitGroups,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SplitGroupsTableAnnotationComposer(
            $db: $db,
            $table: $db.splitGroups,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SplitExpensesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SplitExpensesTable,
          SplitExpense,
          $$SplitExpensesTableFilterComposer,
          $$SplitExpensesTableOrderingComposer,
          $$SplitExpensesTableAnnotationComposer,
          $$SplitExpensesTableCreateCompanionBuilder,
          $$SplitExpensesTableUpdateCompanionBuilder,
          (SplitExpense, $$SplitExpensesTableReferences),
          SplitExpense,
          PrefetchHooks Function({bool groupId})
        > {
  $$SplitExpensesTableTableManager(_$AppDatabase db, $SplitExpensesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SplitExpensesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SplitExpensesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SplitExpensesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> groupId = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<int> amountMinor = const Value.absent(),
                Value<String> category = const Value.absent(),
                Value<String> paidByName = const Value.absent(),
                Value<DateTime> occurredAt = const Value.absent(),
                Value<DateTime?> settledAt = const Value.absent(),
                Value<String?> sharesJson = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SplitExpensesCompanion(
                id: id,
                groupId: groupId,
                title: title,
                amountMinor: amountMinor,
                category: category,
                paidByName: paidByName,
                occurredAt: occurredAt,
                settledAt: settledAt,
                sharesJson: sharesJson,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String groupId,
                required String title,
                required int amountMinor,
                Value<String> category = const Value.absent(),
                required String paidByName,
                required DateTime occurredAt,
                Value<DateTime?> settledAt = const Value.absent(),
                Value<String?> sharesJson = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SplitExpensesCompanion.insert(
                id: id,
                groupId: groupId,
                title: title,
                amountMinor: amountMinor,
                category: category,
                paidByName: paidByName,
                occurredAt: occurredAt,
                settledAt: settledAt,
                sharesJson: sharesJson,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SplitExpensesTable, SplitExpense>(table),
                  $$SplitExpensesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({groupId = false}) {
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
                    if (groupId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.groupId,
                        referencedTable: $$SplitExpensesTableReferences
                            ._groupIdTable(db),
                        referencedColumn: $$SplitExpensesTableReferences
                            ._groupIdTable(db)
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

typedef $$SplitExpensesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SplitExpensesTable,
      SplitExpense,
      $$SplitExpensesTableFilterComposer,
      $$SplitExpensesTableOrderingComposer,
      $$SplitExpensesTableAnnotationComposer,
      $$SplitExpensesTableCreateCompanionBuilder,
      $$SplitExpensesTableUpdateCompanionBuilder,
      (SplitExpense, $$SplitExpensesTableReferences),
      SplitExpense,
      PrefetchHooks Function({bool groupId})
    >;
typedef $$DocumentsTableCreateCompanionBuilder = DocumentsCompanion Function({
  required String id,
  required String profileId,
  required String title,
  required String category,
  required String fileName,
  required int fileSize,
  required String mimeType,
  Value<DateTime?> renewalAt,
  required String encryptedFilePath,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  Value<int> rowid,
});
typedef $$DocumentsTableUpdateCompanionBuilder = DocumentsCompanion Function({
  Value<String> id,
  Value<String> profileId,
  Value<String> title,
  Value<String> category,
  Value<String> fileName,
  Value<int> fileSize,
  Value<String> mimeType,
  Value<DateTime?> renewalAt,
  Value<String> encryptedFilePath,
  Value<DateTime> createdAt,
  Value<DateTime> updatedAt,
  Value<int> rowid,
});

final class $$DocumentsTableReferences
    extends BaseReferences<_$AppDatabase, $DocumentsTable, Document> {
  $$DocumentsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $ProfilesTable _profileIdTable(_$AppDatabase db) =>
      db.profiles.createAlias('documents__profile_id__profiles__id');

  $$ProfilesTableProcessedTableManager get profileId {
    final $_column = $_itemColumn<String>('profile_id')!;

    final manager = $$ProfilesTableTableManager(
      $_db,
      $_db.profiles,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_profileIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$DocumentsTableFilterComposer
    extends Composer<_$AppDatabase, $DocumentsTable> {
  $$DocumentsTableFilterComposer({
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

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get fileName => $composableBuilder(
    column: $table.fileName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get fileSize => $composableBuilder(
    column: $table.fileSize,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get mimeType => $composableBuilder(
    column: $table.mimeType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get renewalAt => $composableBuilder(
    column: $table.renewalAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get encryptedFilePath => $composableBuilder(
    column: $table.encryptedFilePath,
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

  $$ProfilesTableFilterComposer get profileId {
    final $$ProfilesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.profileId,
      referencedTable: $db.profiles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProfilesTableFilterComposer(
            $db: $db,
            $table: $db.profiles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$DocumentsTableOrderingComposer
    extends Composer<_$AppDatabase, $DocumentsTable> {
  $$DocumentsTableOrderingComposer({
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

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get fileName => $composableBuilder(
    column: $table.fileName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get fileSize => $composableBuilder(
    column: $table.fileSize,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get mimeType => $composableBuilder(
    column: $table.mimeType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get renewalAt => $composableBuilder(
    column: $table.renewalAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get encryptedFilePath => $composableBuilder(
    column: $table.encryptedFilePath,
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

  $$ProfilesTableOrderingComposer get profileId {
    final $$ProfilesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.profileId,
      referencedTable: $db.profiles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProfilesTableOrderingComposer(
            $db: $db,
            $table: $db.profiles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$DocumentsTableAnnotationComposer
    extends Composer<_$AppDatabase, $DocumentsTable> {
  $$DocumentsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get category =>
      $composableBuilder(column: $table.category, builder: (column) => column);

  GeneratedColumn<String> get fileName =>
      $composableBuilder(column: $table.fileName, builder: (column) => column);

  GeneratedColumn<int> get fileSize =>
      $composableBuilder(column: $table.fileSize, builder: (column) => column);

  GeneratedColumn<String> get mimeType =>
      $composableBuilder(column: $table.mimeType, builder: (column) => column);

  GeneratedColumn<DateTime> get renewalAt =>
      $composableBuilder(column: $table.renewalAt, builder: (column) => column);

  GeneratedColumn<String> get encryptedFilePath => $composableBuilder(
    column: $table.encryptedFilePath,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  $$ProfilesTableAnnotationComposer get profileId {
    final $$ProfilesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.profileId,
      referencedTable: $db.profiles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProfilesTableAnnotationComposer(
            $db: $db,
            $table: $db.profiles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$DocumentsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $DocumentsTable,
          Document,
          $$DocumentsTableFilterComposer,
          $$DocumentsTableOrderingComposer,
          $$DocumentsTableAnnotationComposer,
          $$DocumentsTableCreateCompanionBuilder,
          $$DocumentsTableUpdateCompanionBuilder,
          (Document, $$DocumentsTableReferences),
          Document,
          PrefetchHooks Function({bool profileId})
        > {
  $$DocumentsTableTableManager(_$AppDatabase db, $DocumentsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DocumentsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DocumentsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DocumentsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> profileId = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String> category = const Value.absent(),
                Value<String> fileName = const Value.absent(),
                Value<int> fileSize = const Value.absent(),
                Value<String> mimeType = const Value.absent(),
                Value<DateTime?> renewalAt = const Value.absent(),
                Value<String> encryptedFilePath = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DocumentsCompanion(
                id: id,
                profileId: profileId,
                title: title,
                category: category,
                fileName: fileName,
                fileSize: fileSize,
                mimeType: mimeType,
                renewalAt: renewalAt,
                encryptedFilePath: encryptedFilePath,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String profileId,
                required String title,
                required String category,
                required String fileName,
                required int fileSize,
                required String mimeType,
                Value<DateTime?> renewalAt = const Value.absent(),
                required String encryptedFilePath,
                Value<DateTime> createdAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DocumentsCompanion.insert(
                id: id,
                profileId: profileId,
                title: title,
                category: category,
                fileName: fileName,
                fileSize: fileSize,
                mimeType: mimeType,
                renewalAt: renewalAt,
                encryptedFilePath: encryptedFilePath,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$DocumentsTable, Document>(table),
                  $$DocumentsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({profileId = false}) {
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
                    if (profileId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.profileId,
                        referencedTable: $$DocumentsTableReferences
                            ._profileIdTable(db),
                        referencedColumn: $$DocumentsTableReferences
                            ._profileIdTable(db)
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

typedef $$DocumentsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $DocumentsTable,
      Document,
      $$DocumentsTableFilterComposer,
      $$DocumentsTableOrderingComposer,
      $$DocumentsTableAnnotationComposer,
      $$DocumentsTableCreateCompanionBuilder,
      $$DocumentsTableUpdateCompanionBuilder,
      (Document, $$DocumentsTableReferences),
      Document,
      PrefetchHooks Function({bool profileId})
    >;
typedef $$SubscriptionsTableCreateCompanionBuilder =
    SubscriptionsCompanion Function({
      required String id,
      required String profileId,
      Value<String?> cardId,
      Value<String?> accountId,
      required String merchant,
      required int amountMinor,
      Value<String> frequency,
      Value<DateTime?> nextRenewalAt,
      Value<int?> previousChargeMinor,
      Value<bool> isPriceHike,
      Value<DateTime> createdAt,
      Value<int> rowid,
    });
typedef $$SubscriptionsTableUpdateCompanionBuilder =
    SubscriptionsCompanion Function({
      Value<String> id,
      Value<String> profileId,
      Value<String?> cardId,
      Value<String?> accountId,
      Value<String> merchant,
      Value<int> amountMinor,
      Value<String> frequency,
      Value<DateTime?> nextRenewalAt,
      Value<int?> previousChargeMinor,
      Value<bool> isPriceHike,
      Value<DateTime> createdAt,
      Value<int> rowid,
    });

final class $$SubscriptionsTableReferences
    extends BaseReferences<_$AppDatabase, $SubscriptionsTable, Subscription> {
  $$SubscriptionsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $ProfilesTable _profileIdTable(_$AppDatabase db) =>
      db.profiles.createAlias('subscriptions__profile_id__profiles__id');

  $$ProfilesTableProcessedTableManager get profileId {
    final $_column = $_itemColumn<String>('profile_id')!;

    final manager = $$ProfilesTableTableManager(
      $_db,
      $_db.profiles,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_profileIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $CardsTable _cardIdTable(_$AppDatabase db) =>
      db.cards.createAlias('subscriptions__card_id__cards__id');

  $$CardsTableProcessedTableManager? get cardId {
    final $_column = $_itemColumn<String>('card_id');
    if ($_column == null) return null;
    final manager = $$CardsTableTableManager(
      $_db,
      $_db.cards,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_cardIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $AccountsTable _accountIdTable(_$AppDatabase db) =>
      db.accounts.createAlias('subscriptions__account_id__accounts__id');

  $$AccountsTableProcessedTableManager? get accountId {
    final $_column = $_itemColumn<String>('account_id');
    if ($_column == null) return null;
    final manager = $$AccountsTableTableManager(
      $_db,
      $_db.accounts,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_accountIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$SubscriptionsTableFilterComposer
    extends Composer<_$AppDatabase, $SubscriptionsTable> {
  $$SubscriptionsTableFilterComposer({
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

  ColumnFilters<String> get merchant => $composableBuilder(
    column: $table.merchant,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get amountMinor => $composableBuilder(
    column: $table.amountMinor,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get frequency => $composableBuilder(
    column: $table.frequency,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get nextRenewalAt => $composableBuilder(
    column: $table.nextRenewalAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get previousChargeMinor => $composableBuilder(
    column: $table.previousChargeMinor,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isPriceHike => $composableBuilder(
    column: $table.isPriceHike,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  $$ProfilesTableFilterComposer get profileId {
    final $$ProfilesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.profileId,
      referencedTable: $db.profiles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProfilesTableFilterComposer(
            $db: $db,
            $table: $db.profiles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$CardsTableFilterComposer get cardId {
    final $$CardsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.cardId,
      referencedTable: $db.cards,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CardsTableFilterComposer(
            $db: $db,
            $table: $db.cards,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$AccountsTableFilterComposer get accountId {
    final $$AccountsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.accountId,
      referencedTable: $db.accounts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AccountsTableFilterComposer(
            $db: $db,
            $table: $db.accounts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SubscriptionsTableOrderingComposer
    extends Composer<_$AppDatabase, $SubscriptionsTable> {
  $$SubscriptionsTableOrderingComposer({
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

  ColumnOrderings<String> get merchant => $composableBuilder(
    column: $table.merchant,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get amountMinor => $composableBuilder(
    column: $table.amountMinor,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get frequency => $composableBuilder(
    column: $table.frequency,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get nextRenewalAt => $composableBuilder(
    column: $table.nextRenewalAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get previousChargeMinor => $composableBuilder(
    column: $table.previousChargeMinor,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isPriceHike => $composableBuilder(
    column: $table.isPriceHike,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$ProfilesTableOrderingComposer get profileId {
    final $$ProfilesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.profileId,
      referencedTable: $db.profiles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProfilesTableOrderingComposer(
            $db: $db,
            $table: $db.profiles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$CardsTableOrderingComposer get cardId {
    final $$CardsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.cardId,
      referencedTable: $db.cards,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CardsTableOrderingComposer(
            $db: $db,
            $table: $db.cards,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$AccountsTableOrderingComposer get accountId {
    final $$AccountsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.accountId,
      referencedTable: $db.accounts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AccountsTableOrderingComposer(
            $db: $db,
            $table: $db.accounts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SubscriptionsTableAnnotationComposer
    extends Composer<_$AppDatabase, $SubscriptionsTable> {
  $$SubscriptionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get merchant =>
      $composableBuilder(column: $table.merchant, builder: (column) => column);

  GeneratedColumn<int> get amountMinor => $composableBuilder(
    column: $table.amountMinor,
    builder: (column) => column,
  );

  GeneratedColumn<String> get frequency =>
      $composableBuilder(column: $table.frequency, builder: (column) => column);

  GeneratedColumn<DateTime> get nextRenewalAt => $composableBuilder(
    column: $table.nextRenewalAt,
    builder: (column) => column,
  );

  GeneratedColumn<int> get previousChargeMinor => $composableBuilder(
    column: $table.previousChargeMinor,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isPriceHike => $composableBuilder(
    column: $table.isPriceHike,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  $$ProfilesTableAnnotationComposer get profileId {
    final $$ProfilesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.profileId,
      referencedTable: $db.profiles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProfilesTableAnnotationComposer(
            $db: $db,
            $table: $db.profiles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$CardsTableAnnotationComposer get cardId {
    final $$CardsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.cardId,
      referencedTable: $db.cards,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CardsTableAnnotationComposer(
            $db: $db,
            $table: $db.cards,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$AccountsTableAnnotationComposer get accountId {
    final $$AccountsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.accountId,
      referencedTable: $db.accounts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AccountsTableAnnotationComposer(
            $db: $db,
            $table: $db.accounts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SubscriptionsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SubscriptionsTable,
          Subscription,
          $$SubscriptionsTableFilterComposer,
          $$SubscriptionsTableOrderingComposer,
          $$SubscriptionsTableAnnotationComposer,
          $$SubscriptionsTableCreateCompanionBuilder,
          $$SubscriptionsTableUpdateCompanionBuilder,
          (Subscription, $$SubscriptionsTableReferences),
          Subscription,
          PrefetchHooks Function({bool profileId, bool cardId, bool accountId})
        > {
  $$SubscriptionsTableTableManager(_$AppDatabase db, $SubscriptionsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SubscriptionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SubscriptionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SubscriptionsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> profileId = const Value.absent(),
                Value<String?> cardId = const Value.absent(),
                Value<String?> accountId = const Value.absent(),
                Value<String> merchant = const Value.absent(),
                Value<int> amountMinor = const Value.absent(),
                Value<String> frequency = const Value.absent(),
                Value<DateTime?> nextRenewalAt = const Value.absent(),
                Value<int?> previousChargeMinor = const Value.absent(),
                Value<bool> isPriceHike = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SubscriptionsCompanion(
                id: id,
                profileId: profileId,
                cardId: cardId,
                accountId: accountId,
                merchant: merchant,
                amountMinor: amountMinor,
                frequency: frequency,
                nextRenewalAt: nextRenewalAt,
                previousChargeMinor: previousChargeMinor,
                isPriceHike: isPriceHike,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String profileId,
                Value<String?> cardId = const Value.absent(),
                Value<String?> accountId = const Value.absent(),
                required String merchant,
                required int amountMinor,
                Value<String> frequency = const Value.absent(),
                Value<DateTime?> nextRenewalAt = const Value.absent(),
                Value<int?> previousChargeMinor = const Value.absent(),
                Value<bool> isPriceHike = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SubscriptionsCompanion.insert(
                id: id,
                profileId: profileId,
                cardId: cardId,
                accountId: accountId,
                merchant: merchant,
                amountMinor: amountMinor,
                frequency: frequency,
                nextRenewalAt: nextRenewalAt,
                previousChargeMinor: previousChargeMinor,
                isPriceHike: isPriceHike,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SubscriptionsTable, Subscription>(table),
                  $$SubscriptionsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({profileId = false, cardId = false, accountId = false}) {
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
                        if (profileId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.profileId,
                            referencedTable: $$SubscriptionsTableReferences
                                ._profileIdTable(db),
                            referencedColumn: $$SubscriptionsTableReferences
                                ._profileIdTable(db)
                                .id,
                          ) as T;
                        }
                        if (cardId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.cardId,
                            referencedTable: $$SubscriptionsTableReferences
                                ._cardIdTable(db),
                            referencedColumn: $$SubscriptionsTableReferences
                                ._cardIdTable(db)
                                .id,
                          ) as T;
                        }
                        if (accountId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.accountId,
                            referencedTable: $$SubscriptionsTableReferences
                                ._accountIdTable(db),
                            referencedColumn: $$SubscriptionsTableReferences
                                ._accountIdTable(db)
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

typedef $$SubscriptionsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SubscriptionsTable,
      Subscription,
      $$SubscriptionsTableFilterComposer,
      $$SubscriptionsTableOrderingComposer,
      $$SubscriptionsTableAnnotationComposer,
      $$SubscriptionsTableCreateCompanionBuilder,
      $$SubscriptionsTableUpdateCompanionBuilder,
      (Subscription, $$SubscriptionsTableReferences),
      Subscription,
      PrefetchHooks Function({bool profileId, bool cardId, bool accountId})
    >;
typedef $$EmisTableCreateCompanionBuilder = EmisCompanion Function({
  required String id,
  required String profileId,
  required String name,
  required int principalMinor,
  required int outstandingMinor,
  required int annualInterestBps,
  required int monthlyEmiMinor,
  required DateTime nextDueAt,
  Value<DateTime> createdAt,
  Value<int> rowid,
});
typedef $$EmisTableUpdateCompanionBuilder = EmisCompanion Function({
  Value<String> id,
  Value<String> profileId,
  Value<String> name,
  Value<int> principalMinor,
  Value<int> outstandingMinor,
  Value<int> annualInterestBps,
  Value<int> monthlyEmiMinor,
  Value<DateTime> nextDueAt,
  Value<DateTime> createdAt,
  Value<int> rowid,
});

final class $$EmisTableReferences
    extends BaseReferences<_$AppDatabase, $EmisTable, Emi> {
  $$EmisTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $ProfilesTable _profileIdTable(_$AppDatabase db) =>
      db.profiles.createAlias('emis__profile_id__profiles__id');

  $$ProfilesTableProcessedTableManager get profileId {
    final $_column = $_itemColumn<String>('profile_id')!;

    final manager = $$ProfilesTableTableManager(
      $_db,
      $_db.profiles,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_profileIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$EmisTableFilterComposer extends Composer<_$AppDatabase, $EmisTable> {
  $$EmisTableFilterComposer({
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

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get principalMinor => $composableBuilder(
    column: $table.principalMinor,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get outstandingMinor => $composableBuilder(
    column: $table.outstandingMinor,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get annualInterestBps => $composableBuilder(
    column: $table.annualInterestBps,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get monthlyEmiMinor => $composableBuilder(
    column: $table.monthlyEmiMinor,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get nextDueAt => $composableBuilder(
    column: $table.nextDueAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  $$ProfilesTableFilterComposer get profileId {
    final $$ProfilesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.profileId,
      referencedTable: $db.profiles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProfilesTableFilterComposer(
            $db: $db,
            $table: $db.profiles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$EmisTableOrderingComposer extends Composer<_$AppDatabase, $EmisTable> {
  $$EmisTableOrderingComposer({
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

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get principalMinor => $composableBuilder(
    column: $table.principalMinor,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get outstandingMinor => $composableBuilder(
    column: $table.outstandingMinor,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get annualInterestBps => $composableBuilder(
    column: $table.annualInterestBps,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get monthlyEmiMinor => $composableBuilder(
    column: $table.monthlyEmiMinor,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get nextDueAt => $composableBuilder(
    column: $table.nextDueAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$ProfilesTableOrderingComposer get profileId {
    final $$ProfilesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.profileId,
      referencedTable: $db.profiles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProfilesTableOrderingComposer(
            $db: $db,
            $table: $db.profiles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$EmisTableAnnotationComposer
    extends Composer<_$AppDatabase, $EmisTable> {
  $$EmisTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<int> get principalMinor => $composableBuilder(
    column: $table.principalMinor,
    builder: (column) => column,
  );

  GeneratedColumn<int> get outstandingMinor => $composableBuilder(
    column: $table.outstandingMinor,
    builder: (column) => column,
  );

  GeneratedColumn<int> get annualInterestBps => $composableBuilder(
    column: $table.annualInterestBps,
    builder: (column) => column,
  );

  GeneratedColumn<int> get monthlyEmiMinor => $composableBuilder(
    column: $table.monthlyEmiMinor,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get nextDueAt =>
      $composableBuilder(column: $table.nextDueAt, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  $$ProfilesTableAnnotationComposer get profileId {
    final $$ProfilesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.profileId,
      referencedTable: $db.profiles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProfilesTableAnnotationComposer(
            $db: $db,
            $table: $db.profiles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$EmisTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $EmisTable,
          Emi,
          $$EmisTableFilterComposer,
          $$EmisTableOrderingComposer,
          $$EmisTableAnnotationComposer,
          $$EmisTableCreateCompanionBuilder,
          $$EmisTableUpdateCompanionBuilder,
          (Emi, $$EmisTableReferences),
          Emi,
          PrefetchHooks Function({bool profileId})
        > {
  $$EmisTableTableManager(_$AppDatabase db, $EmisTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$EmisTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$EmisTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$EmisTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> profileId = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<int> principalMinor = const Value.absent(),
                Value<int> outstandingMinor = const Value.absent(),
                Value<int> annualInterestBps = const Value.absent(),
                Value<int> monthlyEmiMinor = const Value.absent(),
                Value<DateTime> nextDueAt = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => EmisCompanion(
                id: id,
                profileId: profileId,
                name: name,
                principalMinor: principalMinor,
                outstandingMinor: outstandingMinor,
                annualInterestBps: annualInterestBps,
                monthlyEmiMinor: monthlyEmiMinor,
                nextDueAt: nextDueAt,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String profileId,
                required String name,
                required int principalMinor,
                required int outstandingMinor,
                required int annualInterestBps,
                required int monthlyEmiMinor,
                required DateTime nextDueAt,
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => EmisCompanion.insert(
                id: id,
                profileId: profileId,
                name: name,
                principalMinor: principalMinor,
                outstandingMinor: outstandingMinor,
                annualInterestBps: annualInterestBps,
                monthlyEmiMinor: monthlyEmiMinor,
                nextDueAt: nextDueAt,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$EmisTable, Emi>(table),
                  $$EmisTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({profileId = false}) {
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
                    if (profileId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.profileId,
                        referencedTable: $$EmisTableReferences._profileIdTable(
                          db,
                        ),
                        referencedColumn: $$EmisTableReferences
                            ._profileIdTable(db)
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

typedef $$EmisTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $EmisTable,
      Emi,
      $$EmisTableFilterComposer,
      $$EmisTableOrderingComposer,
      $$EmisTableAnnotationComposer,
      $$EmisTableCreateCompanionBuilder,
      $$EmisTableUpdateCompanionBuilder,
      (Emi, $$EmisTableReferences),
      Emi,
      PrefetchHooks Function({bool profileId})
    >;
typedef $$PreferencesTableTableCreateCompanionBuilder =
    PreferencesTableCompanion Function({
      required String id,
      required String activeProfileId,
      Value<String> autoLockMinutes,
      Value<bool> privacyMode,
      Value<bool> notificationsEnabled,
      Value<String> density,
      Value<String> currency,
      Value<bool> localInsights,
      Value<bool> ambientLight,
      Value<DateTime> createdAt,
      Value<int> rowid,
    });
typedef $$PreferencesTableTableUpdateCompanionBuilder =
    PreferencesTableCompanion Function({
      Value<String> id,
      Value<String> activeProfileId,
      Value<String> autoLockMinutes,
      Value<bool> privacyMode,
      Value<bool> notificationsEnabled,
      Value<String> density,
      Value<String> currency,
      Value<bool> localInsights,
      Value<bool> ambientLight,
      Value<DateTime> createdAt,
      Value<int> rowid,
    });

class $$PreferencesTableTableFilterComposer
    extends Composer<_$AppDatabase, $PreferencesTableTable> {
  $$PreferencesTableTableFilterComposer({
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

  ColumnFilters<String> get activeProfileId => $composableBuilder(
    column: $table.activeProfileId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get autoLockMinutes => $composableBuilder(
    column: $table.autoLockMinutes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get privacyMode => $composableBuilder(
    column: $table.privacyMode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get notificationsEnabled => $composableBuilder(
    column: $table.notificationsEnabled,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get density => $composableBuilder(
    column: $table.density,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get currency => $composableBuilder(
    column: $table.currency,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get localInsights => $composableBuilder(
    column: $table.localInsights,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get ambientLight => $composableBuilder(
    column: $table.ambientLight,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$PreferencesTableTableOrderingComposer
    extends Composer<_$AppDatabase, $PreferencesTableTable> {
  $$PreferencesTableTableOrderingComposer({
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

  ColumnOrderings<String> get activeProfileId => $composableBuilder(
    column: $table.activeProfileId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get autoLockMinutes => $composableBuilder(
    column: $table.autoLockMinutes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get privacyMode => $composableBuilder(
    column: $table.privacyMode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get notificationsEnabled => $composableBuilder(
    column: $table.notificationsEnabled,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get density => $composableBuilder(
    column: $table.density,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get currency => $composableBuilder(
    column: $table.currency,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get localInsights => $composableBuilder(
    column: $table.localInsights,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get ambientLight => $composableBuilder(
    column: $table.ambientLight,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PreferencesTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $PreferencesTableTable> {
  $$PreferencesTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get activeProfileId => $composableBuilder(
    column: $table.activeProfileId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get autoLockMinutes => $composableBuilder(
    column: $table.autoLockMinutes,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get privacyMode => $composableBuilder(
    column: $table.privacyMode,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get notificationsEnabled => $composableBuilder(
    column: $table.notificationsEnabled,
    builder: (column) => column,
  );

  GeneratedColumn<String> get density =>
      $composableBuilder(column: $table.density, builder: (column) => column);

  GeneratedColumn<String> get currency =>
      $composableBuilder(column: $table.currency, builder: (column) => column);

  GeneratedColumn<bool> get localInsights => $composableBuilder(
    column: $table.localInsights,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get ambientLight => $composableBuilder(
    column: $table.ambientLight,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$PreferencesTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $PreferencesTableTable,
          PreferencesTableData,
          $$PreferencesTableTableFilterComposer,
          $$PreferencesTableTableOrderingComposer,
          $$PreferencesTableTableAnnotationComposer,
          $$PreferencesTableTableCreateCompanionBuilder,
          $$PreferencesTableTableUpdateCompanionBuilder,
          (
            PreferencesTableData,
            BaseReferences<
              _$AppDatabase,
              $PreferencesTableTable,
              PreferencesTableData
            >,
          ),
          PreferencesTableData,
          PrefetchHooks Function()
        > {
  $$PreferencesTableTableTableManager(
    _$AppDatabase db,
    $PreferencesTableTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PreferencesTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PreferencesTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PreferencesTableTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> activeProfileId = const Value.absent(),
                Value<String> autoLockMinutes = const Value.absent(),
                Value<bool> privacyMode = const Value.absent(),
                Value<bool> notificationsEnabled = const Value.absent(),
                Value<String> density = const Value.absent(),
                Value<String> currency = const Value.absent(),
                Value<bool> localInsights = const Value.absent(),
                Value<bool> ambientLight = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PreferencesTableCompanion(
                id: id,
                activeProfileId: activeProfileId,
                autoLockMinutes: autoLockMinutes,
                privacyMode: privacyMode,
                notificationsEnabled: notificationsEnabled,
                density: density,
                currency: currency,
                localInsights: localInsights,
                ambientLight: ambientLight,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String activeProfileId,
                Value<String> autoLockMinutes = const Value.absent(),
                Value<bool> privacyMode = const Value.absent(),
                Value<bool> notificationsEnabled = const Value.absent(),
                Value<String> density = const Value.absent(),
                Value<String> currency = const Value.absent(),
                Value<bool> localInsights = const Value.absent(),
                Value<bool> ambientLight = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PreferencesTableCompanion.insert(
                id: id,
                activeProfileId: activeProfileId,
                autoLockMinutes: autoLockMinutes,
                privacyMode: privacyMode,
                notificationsEnabled: notificationsEnabled,
                density: density,
                currency: currency,
                localInsights: localInsights,
                ambientLight: ambientLight,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PreferencesTableTable, PreferencesTableData>(
                    table,
                  ),
                  BaseReferences<
                    _$AppDatabase,
                    $PreferencesTableTable,
                    PreferencesTableData
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$PreferencesTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $PreferencesTableTable,
      PreferencesTableData,
      $$PreferencesTableTableFilterComposer,
      $$PreferencesTableTableOrderingComposer,
      $$PreferencesTableTableAnnotationComposer,
      $$PreferencesTableTableCreateCompanionBuilder,
      $$PreferencesTableTableUpdateCompanionBuilder,
      (
        PreferencesTableData,
        BaseReferences<
          _$AppDatabase,
          $PreferencesTableTable,
          PreferencesTableData
        >,
      ),
      PreferencesTableData,
      PrefetchHooks Function()
    >;
typedef $$NotificationCandidatesTableCreateCompanionBuilder =
    NotificationCandidatesCompanion Function({
      required String id,
      required String packageName,
      required String title,
      required String body,
      required DateTime postTime,
      Value<int?> extractedAmountMinor,
      Value<String?> extractedMerchant,
      Value<String?> extractedDirection,
      Value<String?> extractedAccountSuffix,
      Value<String?> refId,
      Value<String> status,
      Value<DateTime> createdAt,
      Value<int> rowid,
    });
typedef $$NotificationCandidatesTableUpdateCompanionBuilder =
    NotificationCandidatesCompanion Function({
      Value<String> id,
      Value<String> packageName,
      Value<String> title,
      Value<String> body,
      Value<DateTime> postTime,
      Value<int?> extractedAmountMinor,
      Value<String?> extractedMerchant,
      Value<String?> extractedDirection,
      Value<String?> extractedAccountSuffix,
      Value<String?> refId,
      Value<String> status,
      Value<DateTime> createdAt,
      Value<int> rowid,
    });

class $$NotificationCandidatesTableFilterComposer
    extends Composer<_$AppDatabase, $NotificationCandidatesTable> {
  $$NotificationCandidatesTableFilterComposer({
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

  ColumnFilters<String> get packageName => $composableBuilder(
    column: $table.packageName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get body => $composableBuilder(
    column: $table.body,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get postTime => $composableBuilder(
    column: $table.postTime,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get extractedAmountMinor => $composableBuilder(
    column: $table.extractedAmountMinor,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get extractedMerchant => $composableBuilder(
    column: $table.extractedMerchant,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get extractedDirection => $composableBuilder(
    column: $table.extractedDirection,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get extractedAccountSuffix => $composableBuilder(
    column: $table.extractedAccountSuffix,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get refId => $composableBuilder(
    column: $table.refId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$NotificationCandidatesTableOrderingComposer
    extends Composer<_$AppDatabase, $NotificationCandidatesTable> {
  $$NotificationCandidatesTableOrderingComposer({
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

  ColumnOrderings<String> get packageName => $composableBuilder(
    column: $table.packageName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get body => $composableBuilder(
    column: $table.body,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get postTime => $composableBuilder(
    column: $table.postTime,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get extractedAmountMinor => $composableBuilder(
    column: $table.extractedAmountMinor,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get extractedMerchant => $composableBuilder(
    column: $table.extractedMerchant,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get extractedDirection => $composableBuilder(
    column: $table.extractedDirection,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get extractedAccountSuffix => $composableBuilder(
    column: $table.extractedAccountSuffix,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get refId => $composableBuilder(
    column: $table.refId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$NotificationCandidatesTableAnnotationComposer
    extends Composer<_$AppDatabase, $NotificationCandidatesTable> {
  $$NotificationCandidatesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get packageName => $composableBuilder(
    column: $table.packageName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get body =>
      $composableBuilder(column: $table.body, builder: (column) => column);

  GeneratedColumn<DateTime> get postTime =>
      $composableBuilder(column: $table.postTime, builder: (column) => column);

  GeneratedColumn<int> get extractedAmountMinor => $composableBuilder(
    column: $table.extractedAmountMinor,
    builder: (column) => column,
  );

  GeneratedColumn<String> get extractedMerchant => $composableBuilder(
    column: $table.extractedMerchant,
    builder: (column) => column,
  );

  GeneratedColumn<String> get extractedDirection => $composableBuilder(
    column: $table.extractedDirection,
    builder: (column) => column,
  );

  GeneratedColumn<String> get extractedAccountSuffix => $composableBuilder(
    column: $table.extractedAccountSuffix,
    builder: (column) => column,
  );

  GeneratedColumn<String> get refId =>
      $composableBuilder(column: $table.refId, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$NotificationCandidatesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $NotificationCandidatesTable,
          NotificationCandidate,
          $$NotificationCandidatesTableFilterComposer,
          $$NotificationCandidatesTableOrderingComposer,
          $$NotificationCandidatesTableAnnotationComposer,
          $$NotificationCandidatesTableCreateCompanionBuilder,
          $$NotificationCandidatesTableUpdateCompanionBuilder,
          (
            NotificationCandidate,
            BaseReferences<
              _$AppDatabase,
              $NotificationCandidatesTable,
              NotificationCandidate
            >,
          ),
          NotificationCandidate,
          PrefetchHooks Function()
        > {
  $$NotificationCandidatesTableTableManager(
    _$AppDatabase db,
    $NotificationCandidatesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$NotificationCandidatesTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer: () =>
              $$NotificationCandidatesTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$NotificationCandidatesTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> packageName = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String> body = const Value.absent(),
                Value<DateTime> postTime = const Value.absent(),
                Value<int?> extractedAmountMinor = const Value.absent(),
                Value<String?> extractedMerchant = const Value.absent(),
                Value<String?> extractedDirection = const Value.absent(),
                Value<String?> extractedAccountSuffix = const Value.absent(),
                Value<String?> refId = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => NotificationCandidatesCompanion(
                id: id,
                packageName: packageName,
                title: title,
                body: body,
                postTime: postTime,
                extractedAmountMinor: extractedAmountMinor,
                extractedMerchant: extractedMerchant,
                extractedDirection: extractedDirection,
                extractedAccountSuffix: extractedAccountSuffix,
                refId: refId,
                status: status,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String packageName,
                required String title,
                required String body,
                required DateTime postTime,
                Value<int?> extractedAmountMinor = const Value.absent(),
                Value<String?> extractedMerchant = const Value.absent(),
                Value<String?> extractedDirection = const Value.absent(),
                Value<String?> extractedAccountSuffix = const Value.absent(),
                Value<String?> refId = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => NotificationCandidatesCompanion.insert(
                id: id,
                packageName: packageName,
                title: title,
                body: body,
                postTime: postTime,
                extractedAmountMinor: extractedAmountMinor,
                extractedMerchant: extractedMerchant,
                extractedDirection: extractedDirection,
                extractedAccountSuffix: extractedAccountSuffix,
                refId: refId,
                status: status,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<
                    $NotificationCandidatesTable,
                    NotificationCandidate
                  >(table),
                  BaseReferences<
                    _$AppDatabase,
                    $NotificationCandidatesTable,
                    NotificationCandidate
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$NotificationCandidatesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $NotificationCandidatesTable,
      NotificationCandidate,
      $$NotificationCandidatesTableFilterComposer,
      $$NotificationCandidatesTableOrderingComposer,
      $$NotificationCandidatesTableAnnotationComposer,
      $$NotificationCandidatesTableCreateCompanionBuilder,
      $$NotificationCandidatesTableUpdateCompanionBuilder,
      (
        NotificationCandidate,
        BaseReferences<
          _$AppDatabase,
          $NotificationCandidatesTable,
          NotificationCandidate
        >,
      ),
      NotificationCandidate,
      PrefetchHooks Function()
    >;
typedef $$ValuationSnapshotsTableCreateCompanionBuilder =
    ValuationSnapshotsCompanion Function({
      required String id,
      required String profileId,
      required DateTime date,
      required int portfolioValueMinor,
      Value<int> netFlowMinor,
      Value<DateTime> createdAt,
      Value<int> rowid,
    });
typedef $$ValuationSnapshotsTableUpdateCompanionBuilder =
    ValuationSnapshotsCompanion Function({
      Value<String> id,
      Value<String> profileId,
      Value<DateTime> date,
      Value<int> portfolioValueMinor,
      Value<int> netFlowMinor,
      Value<DateTime> createdAt,
      Value<int> rowid,
    });

final class $$ValuationSnapshotsTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $ValuationSnapshotsTable,
          ValuationSnapshot
        > {
  $$ValuationSnapshotsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $ProfilesTable _profileIdTable(_$AppDatabase db) =>
      db.profiles.createAlias('valuation_snapshots__profile_id__profiles__id');

  $$ProfilesTableProcessedTableManager get profileId {
    final $_column = $_itemColumn<String>('profile_id')!;

    final manager = $$ProfilesTableTableManager(
      $_db,
      $_db.profiles,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_profileIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$ValuationSnapshotsTableFilterComposer
    extends Composer<_$AppDatabase, $ValuationSnapshotsTable> {
  $$ValuationSnapshotsTableFilterComposer({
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

  ColumnFilters<DateTime> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get portfolioValueMinor => $composableBuilder(
    column: $table.portfolioValueMinor,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get netFlowMinor => $composableBuilder(
    column: $table.netFlowMinor,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  $$ProfilesTableFilterComposer get profileId {
    final $$ProfilesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.profileId,
      referencedTable: $db.profiles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProfilesTableFilterComposer(
            $db: $db,
            $table: $db.profiles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ValuationSnapshotsTableOrderingComposer
    extends Composer<_$AppDatabase, $ValuationSnapshotsTable> {
  $$ValuationSnapshotsTableOrderingComposer({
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

  ColumnOrderings<DateTime> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get portfolioValueMinor => $composableBuilder(
    column: $table.portfolioValueMinor,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get netFlowMinor => $composableBuilder(
    column: $table.netFlowMinor,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$ProfilesTableOrderingComposer get profileId {
    final $$ProfilesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.profileId,
      referencedTable: $db.profiles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProfilesTableOrderingComposer(
            $db: $db,
            $table: $db.profiles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ValuationSnapshotsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ValuationSnapshotsTable> {
  $$ValuationSnapshotsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

  GeneratedColumn<int> get portfolioValueMinor => $composableBuilder(
    column: $table.portfolioValueMinor,
    builder: (column) => column,
  );

  GeneratedColumn<int> get netFlowMinor => $composableBuilder(
    column: $table.netFlowMinor,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  $$ProfilesTableAnnotationComposer get profileId {
    final $$ProfilesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.profileId,
      referencedTable: $db.profiles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProfilesTableAnnotationComposer(
            $db: $db,
            $table: $db.profiles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ValuationSnapshotsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ValuationSnapshotsTable,
          ValuationSnapshot,
          $$ValuationSnapshotsTableFilterComposer,
          $$ValuationSnapshotsTableOrderingComposer,
          $$ValuationSnapshotsTableAnnotationComposer,
          $$ValuationSnapshotsTableCreateCompanionBuilder,
          $$ValuationSnapshotsTableUpdateCompanionBuilder,
          (ValuationSnapshot, $$ValuationSnapshotsTableReferences),
          ValuationSnapshot,
          PrefetchHooks Function({bool profileId})
        > {
  $$ValuationSnapshotsTableTableManager(
    _$AppDatabase db,
    $ValuationSnapshotsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ValuationSnapshotsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ValuationSnapshotsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ValuationSnapshotsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> profileId = const Value.absent(),
                Value<DateTime> date = const Value.absent(),
                Value<int> portfolioValueMinor = const Value.absent(),
                Value<int> netFlowMinor = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ValuationSnapshotsCompanion(
                id: id,
                profileId: profileId,
                date: date,
                portfolioValueMinor: portfolioValueMinor,
                netFlowMinor: netFlowMinor,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String profileId,
                required DateTime date,
                required int portfolioValueMinor,
                Value<int> netFlowMinor = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ValuationSnapshotsCompanion.insert(
                id: id,
                profileId: profileId,
                date: date,
                portfolioValueMinor: portfolioValueMinor,
                netFlowMinor: netFlowMinor,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ValuationSnapshotsTable, ValuationSnapshot>(
                    table,
                  ),
                  $$ValuationSnapshotsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({profileId = false}) {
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
                    if (profileId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.profileId,
                        referencedTable: $$ValuationSnapshotsTableReferences
                            ._profileIdTable(db),
                        referencedColumn: $$ValuationSnapshotsTableReferences
                            ._profileIdTable(db)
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

typedef $$ValuationSnapshotsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ValuationSnapshotsTable,
      ValuationSnapshot,
      $$ValuationSnapshotsTableFilterComposer,
      $$ValuationSnapshotsTableOrderingComposer,
      $$ValuationSnapshotsTableAnnotationComposer,
      $$ValuationSnapshotsTableCreateCompanionBuilder,
      $$ValuationSnapshotsTableUpdateCompanionBuilder,
      (ValuationSnapshot, $$ValuationSnapshotsTableReferences),
      ValuationSnapshot,
      PrefetchHooks Function({bool profileId})
    >;
typedef $$InvestmentHoldingsTableCreateCompanionBuilder =
    InvestmentHoldingsCompanion Function({
      required String id,
      required String profileId,
      required String symbol,
      Value<String> name,
      required String assetType,
      Value<String> exchange,
      Value<String> currency,
      required double quantity,
      required int averagePriceMinor,
      required int currentPriceMinor,
      Value<String?> folioNumber,
      Value<String?> schemeCode,
      Value<String> priceSource,
      Value<String> investmentMode,
      Value<int?> sipAmountMinor,
      Value<double?> stepUpPct,
      Value<int?> sipDay,
      Value<DateTime?> sipStartDate,
      Value<DateTime?> purchaseDate,
      Value<String?> goldPurity,
      Value<bool> hidden,
      Value<double?> couponRatePct,
      Value<String?> payoutMode,
      Value<DateTime?> maturityAt,
      Value<DateTime?> updatedAt,
      Value<int> rowid,
    });
typedef $$InvestmentHoldingsTableUpdateCompanionBuilder =
    InvestmentHoldingsCompanion Function({
      Value<String> id,
      Value<String> profileId,
      Value<String> symbol,
      Value<String> name,
      Value<String> assetType,
      Value<String> exchange,
      Value<String> currency,
      Value<double> quantity,
      Value<int> averagePriceMinor,
      Value<int> currentPriceMinor,
      Value<String?> folioNumber,
      Value<String?> schemeCode,
      Value<String> priceSource,
      Value<String> investmentMode,
      Value<int?> sipAmountMinor,
      Value<double?> stepUpPct,
      Value<int?> sipDay,
      Value<DateTime?> sipStartDate,
      Value<DateTime?> purchaseDate,
      Value<String?> goldPurity,
      Value<bool> hidden,
      Value<double?> couponRatePct,
      Value<String?> payoutMode,
      Value<DateTime?> maturityAt,
      Value<DateTime?> updatedAt,
      Value<int> rowid,
    });

final class $$InvestmentHoldingsTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $InvestmentHoldingsTable,
          InvestmentHolding
        > {
  $$InvestmentHoldingsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $ProfilesTable _profileIdTable(_$AppDatabase db) =>
      db.profiles.createAlias('investment_holdings__profile_id__profiles__id');

  $$ProfilesTableProcessedTableManager get profileId {
    final $_column = $_itemColumn<String>('profile_id')!;

    final manager = $$ProfilesTableTableManager(
      $_db,
      $_db.profiles,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_profileIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$InvestmentHoldingsTableFilterComposer
    extends Composer<_$AppDatabase, $InvestmentHoldingsTable> {
  $$InvestmentHoldingsTableFilterComposer({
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

  ColumnFilters<String> get symbol => $composableBuilder(
    column: $table.symbol,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get assetType => $composableBuilder(
    column: $table.assetType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get exchange => $composableBuilder(
    column: $table.exchange,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get currency => $composableBuilder(
    column: $table.currency,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get quantity => $composableBuilder(
    column: $table.quantity,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get averagePriceMinor => $composableBuilder(
    column: $table.averagePriceMinor,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get currentPriceMinor => $composableBuilder(
    column: $table.currentPriceMinor,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get folioNumber => $composableBuilder(
    column: $table.folioNumber,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get schemeCode => $composableBuilder(
    column: $table.schemeCode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get priceSource => $composableBuilder(
    column: $table.priceSource,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get investmentMode => $composableBuilder(
    column: $table.investmentMode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sipAmountMinor => $composableBuilder(
    column: $table.sipAmountMinor,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get stepUpPct => $composableBuilder(
    column: $table.stepUpPct,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sipDay => $composableBuilder(
    column: $table.sipDay,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get sipStartDate => $composableBuilder(
    column: $table.sipStartDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get purchaseDate => $composableBuilder(
    column: $table.purchaseDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get goldPurity => $composableBuilder(
    column: $table.goldPurity,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get hidden => $composableBuilder(
    column: $table.hidden,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get couponRatePct => $composableBuilder(
    column: $table.couponRatePct,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get payoutMode => $composableBuilder(
    column: $table.payoutMode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get maturityAt => $composableBuilder(
    column: $table.maturityAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$ProfilesTableFilterComposer get profileId {
    final $$ProfilesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.profileId,
      referencedTable: $db.profiles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProfilesTableFilterComposer(
            $db: $db,
            $table: $db.profiles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$InvestmentHoldingsTableOrderingComposer
    extends Composer<_$AppDatabase, $InvestmentHoldingsTable> {
  $$InvestmentHoldingsTableOrderingComposer({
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

  ColumnOrderings<String> get symbol => $composableBuilder(
    column: $table.symbol,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get assetType => $composableBuilder(
    column: $table.assetType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get exchange => $composableBuilder(
    column: $table.exchange,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get currency => $composableBuilder(
    column: $table.currency,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get quantity => $composableBuilder(
    column: $table.quantity,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get averagePriceMinor => $composableBuilder(
    column: $table.averagePriceMinor,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get currentPriceMinor => $composableBuilder(
    column: $table.currentPriceMinor,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get folioNumber => $composableBuilder(
    column: $table.folioNumber,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get schemeCode => $composableBuilder(
    column: $table.schemeCode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get priceSource => $composableBuilder(
    column: $table.priceSource,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get investmentMode => $composableBuilder(
    column: $table.investmentMode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sipAmountMinor => $composableBuilder(
    column: $table.sipAmountMinor,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get stepUpPct => $composableBuilder(
    column: $table.stepUpPct,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sipDay => $composableBuilder(
    column: $table.sipDay,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get sipStartDate => $composableBuilder(
    column: $table.sipStartDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get purchaseDate => $composableBuilder(
    column: $table.purchaseDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get goldPurity => $composableBuilder(
    column: $table.goldPurity,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get hidden => $composableBuilder(
    column: $table.hidden,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get couponRatePct => $composableBuilder(
    column: $table.couponRatePct,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get payoutMode => $composableBuilder(
    column: $table.payoutMode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get maturityAt => $composableBuilder(
    column: $table.maturityAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$ProfilesTableOrderingComposer get profileId {
    final $$ProfilesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.profileId,
      referencedTable: $db.profiles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProfilesTableOrderingComposer(
            $db: $db,
            $table: $db.profiles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$InvestmentHoldingsTableAnnotationComposer
    extends Composer<_$AppDatabase, $InvestmentHoldingsTable> {
  $$InvestmentHoldingsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get symbol =>
      $composableBuilder(column: $table.symbol, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get assetType =>
      $composableBuilder(column: $table.assetType, builder: (column) => column);

  GeneratedColumn<String> get exchange =>
      $composableBuilder(column: $table.exchange, builder: (column) => column);

  GeneratedColumn<String> get currency =>
      $composableBuilder(column: $table.currency, builder: (column) => column);

  GeneratedColumn<double> get quantity =>
      $composableBuilder(column: $table.quantity, builder: (column) => column);

  GeneratedColumn<int> get averagePriceMinor => $composableBuilder(
    column: $table.averagePriceMinor,
    builder: (column) => column,
  );

  GeneratedColumn<int> get currentPriceMinor => $composableBuilder(
    column: $table.currentPriceMinor,
    builder: (column) => column,
  );

  GeneratedColumn<String> get folioNumber => $composableBuilder(
    column: $table.folioNumber,
    builder: (column) => column,
  );

  GeneratedColumn<String> get schemeCode => $composableBuilder(
    column: $table.schemeCode,
    builder: (column) => column,
  );

  GeneratedColumn<String> get priceSource => $composableBuilder(
    column: $table.priceSource,
    builder: (column) => column,
  );

  GeneratedColumn<String> get investmentMode => $composableBuilder(
    column: $table.investmentMode,
    builder: (column) => column,
  );

  GeneratedColumn<int> get sipAmountMinor => $composableBuilder(
    column: $table.sipAmountMinor,
    builder: (column) => column,
  );

  GeneratedColumn<double> get stepUpPct =>
      $composableBuilder(column: $table.stepUpPct, builder: (column) => column);

  GeneratedColumn<int> get sipDay =>
      $composableBuilder(column: $table.sipDay, builder: (column) => column);

  GeneratedColumn<DateTime> get sipStartDate => $composableBuilder(
    column: $table.sipStartDate,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get purchaseDate => $composableBuilder(
    column: $table.purchaseDate,
    builder: (column) => column,
  );

  GeneratedColumn<String> get goldPurity => $composableBuilder(
    column: $table.goldPurity,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get hidden =>
      $composableBuilder(column: $table.hidden, builder: (column) => column);

  GeneratedColumn<double> get couponRatePct => $composableBuilder(
    column: $table.couponRatePct,
    builder: (column) => column,
  );

  GeneratedColumn<String> get payoutMode => $composableBuilder(
    column: $table.payoutMode,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get maturityAt => $composableBuilder(
    column: $table.maturityAt,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  $$ProfilesTableAnnotationComposer get profileId {
    final $$ProfilesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.profileId,
      referencedTable: $db.profiles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProfilesTableAnnotationComposer(
            $db: $db,
            $table: $db.profiles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$InvestmentHoldingsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $InvestmentHoldingsTable,
          InvestmentHolding,
          $$InvestmentHoldingsTableFilterComposer,
          $$InvestmentHoldingsTableOrderingComposer,
          $$InvestmentHoldingsTableAnnotationComposer,
          $$InvestmentHoldingsTableCreateCompanionBuilder,
          $$InvestmentHoldingsTableUpdateCompanionBuilder,
          (InvestmentHolding, $$InvestmentHoldingsTableReferences),
          InvestmentHolding,
          PrefetchHooks Function({bool profileId})
        > {
  $$InvestmentHoldingsTableTableManager(
    _$AppDatabase db,
    $InvestmentHoldingsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$InvestmentHoldingsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$InvestmentHoldingsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$InvestmentHoldingsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> profileId = const Value.absent(),
                Value<String> symbol = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> assetType = const Value.absent(),
                Value<String> exchange = const Value.absent(),
                Value<String> currency = const Value.absent(),
                Value<double> quantity = const Value.absent(),
                Value<int> averagePriceMinor = const Value.absent(),
                Value<int> currentPriceMinor = const Value.absent(),
                Value<String?> folioNumber = const Value.absent(),
                Value<String?> schemeCode = const Value.absent(),
                Value<String> priceSource = const Value.absent(),
                Value<String> investmentMode = const Value.absent(),
                Value<int?> sipAmountMinor = const Value.absent(),
                Value<double?> stepUpPct = const Value.absent(),
                Value<int?> sipDay = const Value.absent(),
                Value<DateTime?> sipStartDate = const Value.absent(),
                Value<DateTime?> purchaseDate = const Value.absent(),
                Value<String?> goldPurity = const Value.absent(),
                Value<bool> hidden = const Value.absent(),
                Value<double?> couponRatePct = const Value.absent(),
                Value<String?> payoutMode = const Value.absent(),
                Value<DateTime?> maturityAt = const Value.absent(),
                Value<DateTime?> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => InvestmentHoldingsCompanion(
                id: id,
                profileId: profileId,
                symbol: symbol,
                name: name,
                assetType: assetType,
                exchange: exchange,
                currency: currency,
                quantity: quantity,
                averagePriceMinor: averagePriceMinor,
                currentPriceMinor: currentPriceMinor,
                folioNumber: folioNumber,
                schemeCode: schemeCode,
                priceSource: priceSource,
                investmentMode: investmentMode,
                sipAmountMinor: sipAmountMinor,
                stepUpPct: stepUpPct,
                sipDay: sipDay,
                sipStartDate: sipStartDate,
                purchaseDate: purchaseDate,
                goldPurity: goldPurity,
                hidden: hidden,
                couponRatePct: couponRatePct,
                payoutMode: payoutMode,
                maturityAt: maturityAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String profileId,
                required String symbol,
                Value<String> name = const Value.absent(),
                required String assetType,
                Value<String> exchange = const Value.absent(),
                Value<String> currency = const Value.absent(),
                required double quantity,
                required int averagePriceMinor,
                required int currentPriceMinor,
                Value<String?> folioNumber = const Value.absent(),
                Value<String?> schemeCode = const Value.absent(),
                Value<String> priceSource = const Value.absent(),
                Value<String> investmentMode = const Value.absent(),
                Value<int?> sipAmountMinor = const Value.absent(),
                Value<double?> stepUpPct = const Value.absent(),
                Value<int?> sipDay = const Value.absent(),
                Value<DateTime?> sipStartDate = const Value.absent(),
                Value<DateTime?> purchaseDate = const Value.absent(),
                Value<String?> goldPurity = const Value.absent(),
                Value<bool> hidden = const Value.absent(),
                Value<double?> couponRatePct = const Value.absent(),
                Value<String?> payoutMode = const Value.absent(),
                Value<DateTime?> maturityAt = const Value.absent(),
                Value<DateTime?> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => InvestmentHoldingsCompanion.insert(
                id: id,
                profileId: profileId,
                symbol: symbol,
                name: name,
                assetType: assetType,
                exchange: exchange,
                currency: currency,
                quantity: quantity,
                averagePriceMinor: averagePriceMinor,
                currentPriceMinor: currentPriceMinor,
                folioNumber: folioNumber,
                schemeCode: schemeCode,
                priceSource: priceSource,
                investmentMode: investmentMode,
                sipAmountMinor: sipAmountMinor,
                stepUpPct: stepUpPct,
                sipDay: sipDay,
                sipStartDate: sipStartDate,
                purchaseDate: purchaseDate,
                goldPurity: goldPurity,
                hidden: hidden,
                couponRatePct: couponRatePct,
                payoutMode: payoutMode,
                maturityAt: maturityAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$InvestmentHoldingsTable, InvestmentHolding>(
                    table,
                  ),
                  $$InvestmentHoldingsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({profileId = false}) {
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
                    if (profileId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.profileId,
                        referencedTable: $$InvestmentHoldingsTableReferences
                            ._profileIdTable(db),
                        referencedColumn: $$InvestmentHoldingsTableReferences
                            ._profileIdTable(db)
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

typedef $$InvestmentHoldingsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $InvestmentHoldingsTable,
      InvestmentHolding,
      $$InvestmentHoldingsTableFilterComposer,
      $$InvestmentHoldingsTableOrderingComposer,
      $$InvestmentHoldingsTableAnnotationComposer,
      $$InvestmentHoldingsTableCreateCompanionBuilder,
      $$InvestmentHoldingsTableUpdateCompanionBuilder,
      (InvestmentHolding, $$InvestmentHoldingsTableReferences),
      InvestmentHolding,
      PrefetchHooks Function({bool profileId})
    >;
typedef $$InvestmentTransactionsTableCreateCompanionBuilder =
    InvestmentTransactionsCompanion Function({
      required String id,
      required String profileId,
      Value<String?> holdingId,
      required String symbol,
      required String assetType,
      required String action,
      required double quantity,
      required int priceMinor,
      Value<String?> currency,
      Value<int> feesMinor,
      required DateTime occurredAt,
      Value<String> source,
      Value<String?> notes,
      Value<DateTime> createdAt,
      Value<int> rowid,
    });
typedef $$InvestmentTransactionsTableUpdateCompanionBuilder =
    InvestmentTransactionsCompanion Function({
      Value<String> id,
      Value<String> profileId,
      Value<String?> holdingId,
      Value<String> symbol,
      Value<String> assetType,
      Value<String> action,
      Value<double> quantity,
      Value<int> priceMinor,
      Value<String?> currency,
      Value<int> feesMinor,
      Value<DateTime> occurredAt,
      Value<String> source,
      Value<String?> notes,
      Value<DateTime> createdAt,
      Value<int> rowid,
    });

final class $$InvestmentTransactionsTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $InvestmentTransactionsTable,
          InvestmentTransaction
        > {
  $$InvestmentTransactionsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $ProfilesTable _profileIdTable(_$AppDatabase db) => db.profiles
      .createAlias('investment_transactions__profile_id__profiles__id');

  $$ProfilesTableProcessedTableManager get profileId {
    final $_column = $_itemColumn<String>('profile_id')!;

    final manager = $$ProfilesTableTableManager(
      $_db,
      $_db.profiles,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_profileIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$InvestmentTransactionsTableFilterComposer
    extends Composer<_$AppDatabase, $InvestmentTransactionsTable> {
  $$InvestmentTransactionsTableFilterComposer({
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

  ColumnFilters<String> get holdingId => $composableBuilder(
    column: $table.holdingId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get symbol => $composableBuilder(
    column: $table.symbol,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get assetType => $composableBuilder(
    column: $table.assetType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get action => $composableBuilder(
    column: $table.action,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get quantity => $composableBuilder(
    column: $table.quantity,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get priceMinor => $composableBuilder(
    column: $table.priceMinor,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get currency => $composableBuilder(
    column: $table.currency,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get feesMinor => $composableBuilder(
    column: $table.feesMinor,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get occurredAt => $composableBuilder(
    column: $table.occurredAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  $$ProfilesTableFilterComposer get profileId {
    final $$ProfilesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.profileId,
      referencedTable: $db.profiles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProfilesTableFilterComposer(
            $db: $db,
            $table: $db.profiles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$InvestmentTransactionsTableOrderingComposer
    extends Composer<_$AppDatabase, $InvestmentTransactionsTable> {
  $$InvestmentTransactionsTableOrderingComposer({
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

  ColumnOrderings<String> get holdingId => $composableBuilder(
    column: $table.holdingId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get symbol => $composableBuilder(
    column: $table.symbol,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get assetType => $composableBuilder(
    column: $table.assetType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get action => $composableBuilder(
    column: $table.action,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get quantity => $composableBuilder(
    column: $table.quantity,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get priceMinor => $composableBuilder(
    column: $table.priceMinor,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get currency => $composableBuilder(
    column: $table.currency,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get feesMinor => $composableBuilder(
    column: $table.feesMinor,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get occurredAt => $composableBuilder(
    column: $table.occurredAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$ProfilesTableOrderingComposer get profileId {
    final $$ProfilesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.profileId,
      referencedTable: $db.profiles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProfilesTableOrderingComposer(
            $db: $db,
            $table: $db.profiles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$InvestmentTransactionsTableAnnotationComposer
    extends Composer<_$AppDatabase, $InvestmentTransactionsTable> {
  $$InvestmentTransactionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get holdingId =>
      $composableBuilder(column: $table.holdingId, builder: (column) => column);

  GeneratedColumn<String> get symbol =>
      $composableBuilder(column: $table.symbol, builder: (column) => column);

  GeneratedColumn<String> get assetType =>
      $composableBuilder(column: $table.assetType, builder: (column) => column);

  GeneratedColumn<String> get action =>
      $composableBuilder(column: $table.action, builder: (column) => column);

  GeneratedColumn<double> get quantity =>
      $composableBuilder(column: $table.quantity, builder: (column) => column);

  GeneratedColumn<int> get priceMinor => $composableBuilder(
    column: $table.priceMinor,
    builder: (column) => column,
  );

  GeneratedColumn<String> get currency =>
      $composableBuilder(column: $table.currency, builder: (column) => column);

  GeneratedColumn<int> get feesMinor =>
      $composableBuilder(column: $table.feesMinor, builder: (column) => column);

  GeneratedColumn<DateTime> get occurredAt => $composableBuilder(
    column: $table.occurredAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get source =>
      $composableBuilder(column: $table.source, builder: (column) => column);

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  $$ProfilesTableAnnotationComposer get profileId {
    final $$ProfilesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.profileId,
      referencedTable: $db.profiles,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProfilesTableAnnotationComposer(
            $db: $db,
            $table: $db.profiles,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$InvestmentTransactionsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $InvestmentTransactionsTable,
          InvestmentTransaction,
          $$InvestmentTransactionsTableFilterComposer,
          $$InvestmentTransactionsTableOrderingComposer,
          $$InvestmentTransactionsTableAnnotationComposer,
          $$InvestmentTransactionsTableCreateCompanionBuilder,
          $$InvestmentTransactionsTableUpdateCompanionBuilder,
          (InvestmentTransaction, $$InvestmentTransactionsTableReferences),
          InvestmentTransaction,
          PrefetchHooks Function({bool profileId})
        > {
  $$InvestmentTransactionsTableTableManager(
    _$AppDatabase db,
    $InvestmentTransactionsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$InvestmentTransactionsTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer: () =>
              $$InvestmentTransactionsTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$InvestmentTransactionsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> profileId = const Value.absent(),
                Value<String?> holdingId = const Value.absent(),
                Value<String> symbol = const Value.absent(),
                Value<String> assetType = const Value.absent(),
                Value<String> action = const Value.absent(),
                Value<double> quantity = const Value.absent(),
                Value<int> priceMinor = const Value.absent(),
                Value<String?> currency = const Value.absent(),
                Value<int> feesMinor = const Value.absent(),
                Value<DateTime> occurredAt = const Value.absent(),
                Value<String> source = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => InvestmentTransactionsCompanion(
                id: id,
                profileId: profileId,
                holdingId: holdingId,
                symbol: symbol,
                assetType: assetType,
                action: action,
                quantity: quantity,
                priceMinor: priceMinor,
                currency: currency,
                feesMinor: feesMinor,
                occurredAt: occurredAt,
                source: source,
                notes: notes,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String profileId,
                Value<String?> holdingId = const Value.absent(),
                required String symbol,
                required String assetType,
                required String action,
                required double quantity,
                required int priceMinor,
                Value<String?> currency = const Value.absent(),
                Value<int> feesMinor = const Value.absent(),
                required DateTime occurredAt,
                Value<String> source = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => InvestmentTransactionsCompanion.insert(
                id: id,
                profileId: profileId,
                holdingId: holdingId,
                symbol: symbol,
                assetType: assetType,
                action: action,
                quantity: quantity,
                priceMinor: priceMinor,
                currency: currency,
                feesMinor: feesMinor,
                occurredAt: occurredAt,
                source: source,
                notes: notes,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<
                    $InvestmentTransactionsTable,
                    InvestmentTransaction
                  >(table),
                  $$InvestmentTransactionsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({profileId = false}) {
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
                    if (profileId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.profileId,
                        referencedTable: $$InvestmentTransactionsTableReferences
                            ._profileIdTable(db),
                        referencedColumn:
                            $$InvestmentTransactionsTableReferences
                                ._profileIdTable(db)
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

typedef $$InvestmentTransactionsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $InvestmentTransactionsTable,
      InvestmentTransaction,
      $$InvestmentTransactionsTableFilterComposer,
      $$InvestmentTransactionsTableOrderingComposer,
      $$InvestmentTransactionsTableAnnotationComposer,
      $$InvestmentTransactionsTableCreateCompanionBuilder,
      $$InvestmentTransactionsTableUpdateCompanionBuilder,
      (InvestmentTransaction, $$InvestmentTransactionsTableReferences),
      InvestmentTransaction,
      PrefetchHooks Function({bool profileId})
    >;
typedef $$SyncTombstonesTableCreateCompanionBuilder =
    SyncTombstonesCompanion Function({
      required String id,
      required String profileId,
      required String collectionName,
      required String recordId,
      Value<DateTime> deletedAt,
      Value<int> rowid,
    });
typedef $$SyncTombstonesTableUpdateCompanionBuilder =
    SyncTombstonesCompanion Function({
      Value<String> id,
      Value<String> profileId,
      Value<String> collectionName,
      Value<String> recordId,
      Value<DateTime> deletedAt,
      Value<int> rowid,
    });

class $$SyncTombstonesTableFilterComposer
    extends Composer<_$AppDatabase, $SyncTombstonesTable> {
  $$SyncTombstonesTableFilterComposer({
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

  ColumnFilters<String> get profileId => $composableBuilder(
    column: $table.profileId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get collectionName => $composableBuilder(
    column: $table.collectionName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get recordId => $composableBuilder(
    column: $table.recordId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SyncTombstonesTableOrderingComposer
    extends Composer<_$AppDatabase, $SyncTombstonesTable> {
  $$SyncTombstonesTableOrderingComposer({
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

  ColumnOrderings<String> get profileId => $composableBuilder(
    column: $table.profileId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get collectionName => $composableBuilder(
    column: $table.collectionName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get recordId => $composableBuilder(
    column: $table.recordId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get deletedAt => $composableBuilder(
    column: $table.deletedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SyncTombstonesTableAnnotationComposer
    extends Composer<_$AppDatabase, $SyncTombstonesTable> {
  $$SyncTombstonesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get profileId =>
      $composableBuilder(column: $table.profileId, builder: (column) => column);

  GeneratedColumn<String> get collectionName => $composableBuilder(
    column: $table.collectionName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get recordId =>
      $composableBuilder(column: $table.recordId, builder: (column) => column);

  GeneratedColumn<DateTime> get deletedAt =>
      $composableBuilder(column: $table.deletedAt, builder: (column) => column);
}

class $$SyncTombstonesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SyncTombstonesTable,
          SyncTombstone,
          $$SyncTombstonesTableFilterComposer,
          $$SyncTombstonesTableOrderingComposer,
          $$SyncTombstonesTableAnnotationComposer,
          $$SyncTombstonesTableCreateCompanionBuilder,
          $$SyncTombstonesTableUpdateCompanionBuilder,
          (
            SyncTombstone,
            BaseReferences<_$AppDatabase, $SyncTombstonesTable, SyncTombstone>,
          ),
          SyncTombstone,
          PrefetchHooks Function()
        > {
  $$SyncTombstonesTableTableManager(
    _$AppDatabase db,
    $SyncTombstonesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SyncTombstonesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SyncTombstonesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SyncTombstonesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> profileId = const Value.absent(),
                Value<String> collectionName = const Value.absent(),
                Value<String> recordId = const Value.absent(),
                Value<DateTime> deletedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SyncTombstonesCompanion(
                id: id,
                profileId: profileId,
                collectionName: collectionName,
                recordId: recordId,
                deletedAt: deletedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String profileId,
                required String collectionName,
                required String recordId,
                Value<DateTime> deletedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SyncTombstonesCompanion.insert(
                id: id,
                profileId: profileId,
                collectionName: collectionName,
                recordId: recordId,
                deletedAt: deletedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SyncTombstonesTable, SyncTombstone>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $SyncTombstonesTable,
                    SyncTombstone
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SyncTombstonesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SyncTombstonesTable,
      SyncTombstone,
      $$SyncTombstonesTableFilterComposer,
      $$SyncTombstonesTableOrderingComposer,
      $$SyncTombstonesTableAnnotationComposer,
      $$SyncTombstonesTableCreateCompanionBuilder,
      $$SyncTombstonesTableUpdateCompanionBuilder,
      (
        SyncTombstone,
        BaseReferences<_$AppDatabase, $SyncTombstonesTable, SyncTombstone>,
      ),
      SyncTombstone,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$UsersTableTableManager get users =>
      $$UsersTableTableManager(_db, _db.users);
  $$ProfilesTableTableManager get profiles =>
      $$ProfilesTableTableManager(_db, _db.profiles);
  $$AccountsTableTableManager get accounts =>
      $$AccountsTableTableManager(_db, _db.accounts);
  $$CardsTableTableManager get cards =>
      $$CardsTableTableManager(_db, _db.cards);
  $$TransactionsTableTableManager get transactions =>
      $$TransactionsTableTableManager(_db, _db.transactions);
  $$PlansTableTableManager get plans =>
      $$PlansTableTableManager(_db, _db.plans);
  $$GoalsTableTableManager get goals =>
      $$GoalsTableTableManager(_db, _db.goals);
  $$SplitGroupsTableTableManager get splitGroups =>
      $$SplitGroupsTableTableManager(_db, _db.splitGroups);
  $$SplitExpensesTableTableManager get splitExpenses =>
      $$SplitExpensesTableTableManager(_db, _db.splitExpenses);
  $$DocumentsTableTableManager get documents =>
      $$DocumentsTableTableManager(_db, _db.documents);
  $$SubscriptionsTableTableManager get subscriptions =>
      $$SubscriptionsTableTableManager(_db, _db.subscriptions);
  $$EmisTableTableManager get emis => $$EmisTableTableManager(_db, _db.emis);
  $$PreferencesTableTableTableManager get preferencesTable =>
      $$PreferencesTableTableTableManager(_db, _db.preferencesTable);
  $$NotificationCandidatesTableTableManager get notificationCandidates =>
      $$NotificationCandidatesTableTableManager(
        _db,
        _db.notificationCandidates,
      );
  $$ValuationSnapshotsTableTableManager get valuationSnapshots =>
      $$ValuationSnapshotsTableTableManager(_db, _db.valuationSnapshots);
  $$InvestmentHoldingsTableTableManager get investmentHoldings =>
      $$InvestmentHoldingsTableTableManager(_db, _db.investmentHoldings);
  $$InvestmentTransactionsTableTableManager get investmentTransactions =>
      $$InvestmentTransactionsTableTableManager(
        _db,
        _db.investmentTransactions,
      );
  $$SyncTombstonesTableTableManager get syncTombstones =>
      $$SyncTombstonesTableTableManager(_db, _db.syncTombstones);
}
