// GENERATED CODE - DO NOT MODIFY BY HAND

part of '../usage.dart';

// ignore_for_file: type=lint
class $UsageHoursTable extends UsageHours
    with TableInfo<$UsageHoursTable, UsageHourRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $UsageHoursTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _dayMeta = const VerificationMeta('day');
  @override
  late final GeneratedColumn<int> day = GeneratedColumn<int>(
    'day',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _hourMeta = const VerificationMeta('hour');
  @override
  late final GeneratedColumn<int> hour = GeneratedColumn<int>(
    'hour',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _directMeta = const VerificationMeta('direct');
  @override
  late final GeneratedColumn<bool> direct = GeneratedColumn<bool>(
    'direct',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("direct" IN (0, 1))',
    ),
  );
  static const VerificationMeta _upMeta = const VerificationMeta('up');
  @override
  late final GeneratedColumn<int> up = GeneratedColumn<int>(
    'up',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _downMeta = const VerificationMeta('down');
  @override
  late final GeneratedColumn<int> down = GeneratedColumn<int>(
    'down',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [day, hour, direct, up, down];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'usage_hours';
  @override
  VerificationContext validateIntegrity(
    Insertable<UsageHourRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('day')) {
      context.handle(
        _dayMeta,
        day.isAcceptableOrUnknown(data['day']!, _dayMeta),
      );
    } else if (isInserting) {
      context.missing(_dayMeta);
    }
    if (data.containsKey('hour')) {
      context.handle(
        _hourMeta,
        hour.isAcceptableOrUnknown(data['hour']!, _hourMeta),
      );
    } else if (isInserting) {
      context.missing(_hourMeta);
    }
    if (data.containsKey('direct')) {
      context.handle(
        _directMeta,
        direct.isAcceptableOrUnknown(data['direct']!, _directMeta),
      );
    } else if (isInserting) {
      context.missing(_directMeta);
    }
    if (data.containsKey('up')) {
      context.handle(_upMeta, up.isAcceptableOrUnknown(data['up']!, _upMeta));
    } else if (isInserting) {
      context.missing(_upMeta);
    }
    if (data.containsKey('down')) {
      context.handle(
        _downMeta,
        down.isAcceptableOrUnknown(data['down']!, _downMeta),
      );
    } else if (isInserting) {
      context.missing(_downMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {day, hour, direct};
  @override
  UsageHourRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return UsageHourRow(
      day: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}day'],
      )!,
      hour: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}hour'],
      )!,
      direct: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}direct'],
      )!,
      up: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}up'],
      )!,
      down: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}down'],
      )!,
    );
  }

  @override
  $UsageHoursTable createAlias(String alias) {
    return $UsageHoursTable(attachedDatabase, alias);
  }
}

class UsageHourRow extends DataClass implements Insertable<UsageHourRow> {
  final int day;
  final int hour;
  final bool direct;
  final int up;
  final int down;
  const UsageHourRow({
    required this.day,
    required this.hour,
    required this.direct,
    required this.up,
    required this.down,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['day'] = Variable<int>(day);
    map['hour'] = Variable<int>(hour);
    map['direct'] = Variable<bool>(direct);
    map['up'] = Variable<int>(up);
    map['down'] = Variable<int>(down);
    return map;
  }

  UsageHoursCompanion toCompanion(bool nullToAbsent) {
    return UsageHoursCompanion(
      day: Value(day),
      hour: Value(hour),
      direct: Value(direct),
      up: Value(up),
      down: Value(down),
    );
  }

  factory UsageHourRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return UsageHourRow(
      day: serializer.fromJson<int>(json['day']),
      hour: serializer.fromJson<int>(json['hour']),
      direct: serializer.fromJson<bool>(json['direct']),
      up: serializer.fromJson<int>(json['up']),
      down: serializer.fromJson<int>(json['down']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'day': serializer.toJson<int>(day),
      'hour': serializer.toJson<int>(hour),
      'direct': serializer.toJson<bool>(direct),
      'up': serializer.toJson<int>(up),
      'down': serializer.toJson<int>(down),
    };
  }

  UsageHourRow copyWith({
    int? day,
    int? hour,
    bool? direct,
    int? up,
    int? down,
  }) => UsageHourRow(
    day: day ?? this.day,
    hour: hour ?? this.hour,
    direct: direct ?? this.direct,
    up: up ?? this.up,
    down: down ?? this.down,
  );
  UsageHourRow copyWithCompanion(UsageHoursCompanion data) {
    return UsageHourRow(
      day: data.day.present ? data.day.value : this.day,
      hour: data.hour.present ? data.hour.value : this.hour,
      direct: data.direct.present ? data.direct.value : this.direct,
      up: data.up.present ? data.up.value : this.up,
      down: data.down.present ? data.down.value : this.down,
    );
  }

  @override
  String toString() {
    return (StringBuffer('UsageHourRow(')
          ..write('day: $day, ')
          ..write('hour: $hour, ')
          ..write('direct: $direct, ')
          ..write('up: $up, ')
          ..write('down: $down')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(day, hour, direct, up, down);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is UsageHourRow &&
          other.day == this.day &&
          other.hour == this.hour &&
          other.direct == this.direct &&
          other.up == this.up &&
          other.down == this.down);
}

class UsageHoursCompanion extends UpdateCompanion<UsageHourRow> {
  final Value<int> day;
  final Value<int> hour;
  final Value<bool> direct;
  final Value<int> up;
  final Value<int> down;
  final Value<int> rowid;
  const UsageHoursCompanion({
    this.day = const Value.absent(),
    this.hour = const Value.absent(),
    this.direct = const Value.absent(),
    this.up = const Value.absent(),
    this.down = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  UsageHoursCompanion.insert({
    required int day,
    required int hour,
    required bool direct,
    required int up,
    required int down,
    this.rowid = const Value.absent(),
  }) : day = Value(day),
       hour = Value(hour),
       direct = Value(direct),
       up = Value(up),
       down = Value(down);
  static Insertable<UsageHourRow> custom({
    Expression<int>? day,
    Expression<int>? hour,
    Expression<bool>? direct,
    Expression<int>? up,
    Expression<int>? down,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (day != null) 'day': day,
      if (hour != null) 'hour': hour,
      if (direct != null) 'direct': direct,
      if (up != null) 'up': up,
      if (down != null) 'down': down,
      if (rowid != null) 'rowid': rowid,
    });
  }

  UsageHoursCompanion copyWith({
    Value<int>? day,
    Value<int>? hour,
    Value<bool>? direct,
    Value<int>? up,
    Value<int>? down,
    Value<int>? rowid,
  }) {
    return UsageHoursCompanion(
      day: day ?? this.day,
      hour: hour ?? this.hour,
      direct: direct ?? this.direct,
      up: up ?? this.up,
      down: down ?? this.down,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (day.present) {
      map['day'] = Variable<int>(day.value);
    }
    if (hour.present) {
      map['hour'] = Variable<int>(hour.value);
    }
    if (direct.present) {
      map['direct'] = Variable<bool>(direct.value);
    }
    if (up.present) {
      map['up'] = Variable<int>(up.value);
    }
    if (down.present) {
      map['down'] = Variable<int>(down.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('UsageHoursCompanion(')
          ..write('day: $day, ')
          ..write('hour: $hour, ')
          ..write('direct: $direct, ')
          ..write('up: $up, ')
          ..write('down: $down, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $UsageRecordsTable extends UsageRecords
    with TableInfo<$UsageRecordsTable, UsageRecordRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $UsageRecordsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _dayMeta = const VerificationMeta('day');
  @override
  late final GeneratedColumn<int> day = GeneratedColumn<int>(
    'day',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _appMeta = const VerificationMeta('app');
  @override
  late final GeneratedColumn<String> app = GeneratedColumn<String>(
    'app',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _domainMeta = const VerificationMeta('domain');
  @override
  late final GeneratedColumn<String> domain = GeneratedColumn<String>(
    'domain',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _hostMeta = const VerificationMeta('host');
  @override
  late final GeneratedColumn<String> host = GeneratedColumn<String>(
    'host',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nodeMeta = const VerificationMeta('node');
  @override
  late final GeneratedColumn<String> node = GeneratedColumn<String>(
    'node',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _policyMeta = const VerificationMeta('policy');
  @override
  late final GeneratedColumn<String> policy = GeneratedColumn<String>(
    'policy',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _ruleMeta = const VerificationMeta('rule');
  @override
  late final GeneratedColumn<String> rule = GeneratedColumn<String>(
    'rule',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _rulePayloadMeta = const VerificationMeta(
    'rulePayload',
  );
  @override
  late final GeneratedColumn<String> rulePayload = GeneratedColumn<String>(
    'rule_payload',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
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
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _directMeta = const VerificationMeta('direct');
  @override
  late final GeneratedColumn<bool> direct = GeneratedColumn<bool>(
    'direct',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("direct" IN (0, 1))',
    ),
  );
  static const VerificationMeta _upMeta = const VerificationMeta('up');
  @override
  late final GeneratedColumn<int> up = GeneratedColumn<int>(
    'up',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _downMeta = const VerificationMeta('down');
  @override
  late final GeneratedColumn<int> down = GeneratedColumn<int>(
    'down',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _hitsMeta = const VerificationMeta('hits');
  @override
  late final GeneratedColumn<int> hits = GeneratedColumn<int>(
    'hits',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [
    day,
    app,
    domain,
    host,
    node,
    policy,
    rule,
    rulePayload,
    profile,
    direct,
    up,
    down,
    hits,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'usage_records';
  @override
  VerificationContext validateIntegrity(
    Insertable<UsageRecordRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('day')) {
      context.handle(
        _dayMeta,
        day.isAcceptableOrUnknown(data['day']!, _dayMeta),
      );
    } else if (isInserting) {
      context.missing(_dayMeta);
    }
    if (data.containsKey('app')) {
      context.handle(
        _appMeta,
        app.isAcceptableOrUnknown(data['app']!, _appMeta),
      );
    } else if (isInserting) {
      context.missing(_appMeta);
    }
    if (data.containsKey('domain')) {
      context.handle(
        _domainMeta,
        domain.isAcceptableOrUnknown(data['domain']!, _domainMeta),
      );
    } else if (isInserting) {
      context.missing(_domainMeta);
    }
    if (data.containsKey('host')) {
      context.handle(
        _hostMeta,
        host.isAcceptableOrUnknown(data['host']!, _hostMeta),
      );
    } else if (isInserting) {
      context.missing(_hostMeta);
    }
    if (data.containsKey('node')) {
      context.handle(
        _nodeMeta,
        node.isAcceptableOrUnknown(data['node']!, _nodeMeta),
      );
    } else if (isInserting) {
      context.missing(_nodeMeta);
    }
    if (data.containsKey('policy')) {
      context.handle(
        _policyMeta,
        policy.isAcceptableOrUnknown(data['policy']!, _policyMeta),
      );
    }
    if (data.containsKey('rule')) {
      context.handle(
        _ruleMeta,
        rule.isAcceptableOrUnknown(data['rule']!, _ruleMeta),
      );
    }
    if (data.containsKey('rule_payload')) {
      context.handle(
        _rulePayloadMeta,
        rulePayload.isAcceptableOrUnknown(
          data['rule_payload']!,
          _rulePayloadMeta,
        ),
      );
    }
    if (data.containsKey('profile')) {
      context.handle(
        _profileMeta,
        profile.isAcceptableOrUnknown(data['profile']!, _profileMeta),
      );
    }
    if (data.containsKey('direct')) {
      context.handle(
        _directMeta,
        direct.isAcceptableOrUnknown(data['direct']!, _directMeta),
      );
    } else if (isInserting) {
      context.missing(_directMeta);
    }
    if (data.containsKey('up')) {
      context.handle(_upMeta, up.isAcceptableOrUnknown(data['up']!, _upMeta));
    } else if (isInserting) {
      context.missing(_upMeta);
    }
    if (data.containsKey('down')) {
      context.handle(
        _downMeta,
        down.isAcceptableOrUnknown(data['down']!, _downMeta),
      );
    } else if (isInserting) {
      context.missing(_downMeta);
    }
    if (data.containsKey('hits')) {
      context.handle(
        _hitsMeta,
        hits.isAcceptableOrUnknown(data['hits']!, _hitsMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {
    day,
    app,
    domain,
    host,
    node,
    policy,
    rule,
    rulePayload,
    profile,
    direct,
  };
  @override
  UsageRecordRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return UsageRecordRow(
      day: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}day'],
      )!,
      app: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}app'],
      )!,
      domain: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}domain'],
      )!,
      host: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}host'],
      )!,
      node: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}node'],
      )!,
      policy: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}policy'],
      )!,
      rule: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}rule'],
      )!,
      rulePayload: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}rule_payload'],
      )!,
      profile: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}profile'],
      )!,
      direct: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}direct'],
      )!,
      up: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}up'],
      )!,
      down: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}down'],
      )!,
      hits: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}hits'],
      )!,
    );
  }

  @override
  $UsageRecordsTable createAlias(String alias) {
    return $UsageRecordsTable(attachedDatabase, alias);
  }
}

class UsageRecordRow extends DataClass implements Insertable<UsageRecordRow> {
  final int day;
  final String app;
  final String domain;
  final String host;
  final String node;
  final String policy;
  final String rule;
  final String rulePayload;
  final String profile;
  final bool direct;
  final int up;
  final int down;
  final int hits;
  const UsageRecordRow({
    required this.day,
    required this.app,
    required this.domain,
    required this.host,
    required this.node,
    required this.policy,
    required this.rule,
    required this.rulePayload,
    required this.profile,
    required this.direct,
    required this.up,
    required this.down,
    required this.hits,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['day'] = Variable<int>(day);
    map['app'] = Variable<String>(app);
    map['domain'] = Variable<String>(domain);
    map['host'] = Variable<String>(host);
    map['node'] = Variable<String>(node);
    map['policy'] = Variable<String>(policy);
    map['rule'] = Variable<String>(rule);
    map['rule_payload'] = Variable<String>(rulePayload);
    map['profile'] = Variable<String>(profile);
    map['direct'] = Variable<bool>(direct);
    map['up'] = Variable<int>(up);
    map['down'] = Variable<int>(down);
    map['hits'] = Variable<int>(hits);
    return map;
  }

  UsageRecordsCompanion toCompanion(bool nullToAbsent) {
    return UsageRecordsCompanion(
      day: Value(day),
      app: Value(app),
      domain: Value(domain),
      host: Value(host),
      node: Value(node),
      policy: Value(policy),
      rule: Value(rule),
      rulePayload: Value(rulePayload),
      profile: Value(profile),
      direct: Value(direct),
      up: Value(up),
      down: Value(down),
      hits: Value(hits),
    );
  }

  factory UsageRecordRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return UsageRecordRow(
      day: serializer.fromJson<int>(json['day']),
      app: serializer.fromJson<String>(json['app']),
      domain: serializer.fromJson<String>(json['domain']),
      host: serializer.fromJson<String>(json['host']),
      node: serializer.fromJson<String>(json['node']),
      policy: serializer.fromJson<String>(json['policy']),
      rule: serializer.fromJson<String>(json['rule']),
      rulePayload: serializer.fromJson<String>(json['rulePayload']),
      profile: serializer.fromJson<String>(json['profile']),
      direct: serializer.fromJson<bool>(json['direct']),
      up: serializer.fromJson<int>(json['up']),
      down: serializer.fromJson<int>(json['down']),
      hits: serializer.fromJson<int>(json['hits']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'day': serializer.toJson<int>(day),
      'app': serializer.toJson<String>(app),
      'domain': serializer.toJson<String>(domain),
      'host': serializer.toJson<String>(host),
      'node': serializer.toJson<String>(node),
      'policy': serializer.toJson<String>(policy),
      'rule': serializer.toJson<String>(rule),
      'rulePayload': serializer.toJson<String>(rulePayload),
      'profile': serializer.toJson<String>(profile),
      'direct': serializer.toJson<bool>(direct),
      'up': serializer.toJson<int>(up),
      'down': serializer.toJson<int>(down),
      'hits': serializer.toJson<int>(hits),
    };
  }

  UsageRecordRow copyWith({
    int? day,
    String? app,
    String? domain,
    String? host,
    String? node,
    String? policy,
    String? rule,
    String? rulePayload,
    String? profile,
    bool? direct,
    int? up,
    int? down,
    int? hits,
  }) => UsageRecordRow(
    day: day ?? this.day,
    app: app ?? this.app,
    domain: domain ?? this.domain,
    host: host ?? this.host,
    node: node ?? this.node,
    policy: policy ?? this.policy,
    rule: rule ?? this.rule,
    rulePayload: rulePayload ?? this.rulePayload,
    profile: profile ?? this.profile,
    direct: direct ?? this.direct,
    up: up ?? this.up,
    down: down ?? this.down,
    hits: hits ?? this.hits,
  );
  UsageRecordRow copyWithCompanion(UsageRecordsCompanion data) {
    return UsageRecordRow(
      day: data.day.present ? data.day.value : this.day,
      app: data.app.present ? data.app.value : this.app,
      domain: data.domain.present ? data.domain.value : this.domain,
      host: data.host.present ? data.host.value : this.host,
      node: data.node.present ? data.node.value : this.node,
      policy: data.policy.present ? data.policy.value : this.policy,
      rule: data.rule.present ? data.rule.value : this.rule,
      rulePayload: data.rulePayload.present
          ? data.rulePayload.value
          : this.rulePayload,
      profile: data.profile.present ? data.profile.value : this.profile,
      direct: data.direct.present ? data.direct.value : this.direct,
      up: data.up.present ? data.up.value : this.up,
      down: data.down.present ? data.down.value : this.down,
      hits: data.hits.present ? data.hits.value : this.hits,
    );
  }

  @override
  String toString() {
    return (StringBuffer('UsageRecordRow(')
          ..write('day: $day, ')
          ..write('app: $app, ')
          ..write('domain: $domain, ')
          ..write('host: $host, ')
          ..write('node: $node, ')
          ..write('policy: $policy, ')
          ..write('rule: $rule, ')
          ..write('rulePayload: $rulePayload, ')
          ..write('profile: $profile, ')
          ..write('direct: $direct, ')
          ..write('up: $up, ')
          ..write('down: $down, ')
          ..write('hits: $hits')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    day,
    app,
    domain,
    host,
    node,
    policy,
    rule,
    rulePayload,
    profile,
    direct,
    up,
    down,
    hits,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is UsageRecordRow &&
          other.day == this.day &&
          other.app == this.app &&
          other.domain == this.domain &&
          other.host == this.host &&
          other.node == this.node &&
          other.policy == this.policy &&
          other.rule == this.rule &&
          other.rulePayload == this.rulePayload &&
          other.profile == this.profile &&
          other.direct == this.direct &&
          other.up == this.up &&
          other.down == this.down &&
          other.hits == this.hits);
}

class UsageRecordsCompanion extends UpdateCompanion<UsageRecordRow> {
  final Value<int> day;
  final Value<String> app;
  final Value<String> domain;
  final Value<String> host;
  final Value<String> node;
  final Value<String> policy;
  final Value<String> rule;
  final Value<String> rulePayload;
  final Value<String> profile;
  final Value<bool> direct;
  final Value<int> up;
  final Value<int> down;
  final Value<int> hits;
  final Value<int> rowid;
  const UsageRecordsCompanion({
    this.day = const Value.absent(),
    this.app = const Value.absent(),
    this.domain = const Value.absent(),
    this.host = const Value.absent(),
    this.node = const Value.absent(),
    this.policy = const Value.absent(),
    this.rule = const Value.absent(),
    this.rulePayload = const Value.absent(),
    this.profile = const Value.absent(),
    this.direct = const Value.absent(),
    this.up = const Value.absent(),
    this.down = const Value.absent(),
    this.hits = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  UsageRecordsCompanion.insert({
    required int day,
    required String app,
    required String domain,
    required String host,
    required String node,
    this.policy = const Value.absent(),
    this.rule = const Value.absent(),
    this.rulePayload = const Value.absent(),
    this.profile = const Value.absent(),
    required bool direct,
    required int up,
    required int down,
    this.hits = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : day = Value(day),
       app = Value(app),
       domain = Value(domain),
       host = Value(host),
       node = Value(node),
       direct = Value(direct),
       up = Value(up),
       down = Value(down);
  static Insertable<UsageRecordRow> custom({
    Expression<int>? day,
    Expression<String>? app,
    Expression<String>? domain,
    Expression<String>? host,
    Expression<String>? node,
    Expression<String>? policy,
    Expression<String>? rule,
    Expression<String>? rulePayload,
    Expression<String>? profile,
    Expression<bool>? direct,
    Expression<int>? up,
    Expression<int>? down,
    Expression<int>? hits,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (day != null) 'day': day,
      if (app != null) 'app': app,
      if (domain != null) 'domain': domain,
      if (host != null) 'host': host,
      if (node != null) 'node': node,
      if (policy != null) 'policy': policy,
      if (rule != null) 'rule': rule,
      if (rulePayload != null) 'rule_payload': rulePayload,
      if (profile != null) 'profile': profile,
      if (direct != null) 'direct': direct,
      if (up != null) 'up': up,
      if (down != null) 'down': down,
      if (hits != null) 'hits': hits,
      if (rowid != null) 'rowid': rowid,
    });
  }

  UsageRecordsCompanion copyWith({
    Value<int>? day,
    Value<String>? app,
    Value<String>? domain,
    Value<String>? host,
    Value<String>? node,
    Value<String>? policy,
    Value<String>? rule,
    Value<String>? rulePayload,
    Value<String>? profile,
    Value<bool>? direct,
    Value<int>? up,
    Value<int>? down,
    Value<int>? hits,
    Value<int>? rowid,
  }) {
    return UsageRecordsCompanion(
      day: day ?? this.day,
      app: app ?? this.app,
      domain: domain ?? this.domain,
      host: host ?? this.host,
      node: node ?? this.node,
      policy: policy ?? this.policy,
      rule: rule ?? this.rule,
      rulePayload: rulePayload ?? this.rulePayload,
      profile: profile ?? this.profile,
      direct: direct ?? this.direct,
      up: up ?? this.up,
      down: down ?? this.down,
      hits: hits ?? this.hits,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (day.present) {
      map['day'] = Variable<int>(day.value);
    }
    if (app.present) {
      map['app'] = Variable<String>(app.value);
    }
    if (domain.present) {
      map['domain'] = Variable<String>(domain.value);
    }
    if (host.present) {
      map['host'] = Variable<String>(host.value);
    }
    if (node.present) {
      map['node'] = Variable<String>(node.value);
    }
    if (policy.present) {
      map['policy'] = Variable<String>(policy.value);
    }
    if (rule.present) {
      map['rule'] = Variable<String>(rule.value);
    }
    if (rulePayload.present) {
      map['rule_payload'] = Variable<String>(rulePayload.value);
    }
    if (profile.present) {
      map['profile'] = Variable<String>(profile.value);
    }
    if (direct.present) {
      map['direct'] = Variable<bool>(direct.value);
    }
    if (up.present) {
      map['up'] = Variable<int>(up.value);
    }
    if (down.present) {
      map['down'] = Variable<int>(down.value);
    }
    if (hits.present) {
      map['hits'] = Variable<int>(hits.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('UsageRecordsCompanion(')
          ..write('day: $day, ')
          ..write('app: $app, ')
          ..write('domain: $domain, ')
          ..write('host: $host, ')
          ..write('node: $node, ')
          ..write('policy: $policy, ')
          ..write('rule: $rule, ')
          ..write('rulePayload: $rulePayload, ')
          ..write('profile: $profile, ')
          ..write('direct: $direct, ')
          ..write('up: $up, ')
          ..write('down: $down, ')
          ..write('hits: $hits, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $UsageMarksTable extends UsageMarks
    with TableInfo<$UsageMarksTable, UsageMarkRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $UsageMarksTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _valueMeta = const VerificationMeta('value');
  @override
  late final GeneratedColumn<int> value = GeneratedColumn<int>(
    'value',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [name, value];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'usage_marks';
  @override
  VerificationContext validateIntegrity(
    Insertable<UsageMarkRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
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
  Set<GeneratedColumn> get $primaryKey => {name};
  @override
  UsageMarkRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return UsageMarkRow(
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      value: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}value'],
      )!,
    );
  }

  @override
  $UsageMarksTable createAlias(String alias) {
    return $UsageMarksTable(attachedDatabase, alias);
  }
}

class UsageMarkRow extends DataClass implements Insertable<UsageMarkRow> {
  final String name;
  final int value;
  const UsageMarkRow({required this.name, required this.value});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['name'] = Variable<String>(name);
    map['value'] = Variable<int>(value);
    return map;
  }

  UsageMarksCompanion toCompanion(bool nullToAbsent) {
    return UsageMarksCompanion(name: Value(name), value: Value(value));
  }

  factory UsageMarkRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return UsageMarkRow(
      name: serializer.fromJson<String>(json['name']),
      value: serializer.fromJson<int>(json['value']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'name': serializer.toJson<String>(name),
      'value': serializer.toJson<int>(value),
    };
  }

  UsageMarkRow copyWith({String? name, int? value}) =>
      UsageMarkRow(name: name ?? this.name, value: value ?? this.value);
  UsageMarkRow copyWithCompanion(UsageMarksCompanion data) {
    return UsageMarkRow(
      name: data.name.present ? data.name.value : this.name,
      value: data.value.present ? data.value.value : this.value,
    );
  }

  @override
  String toString() {
    return (StringBuffer('UsageMarkRow(')
          ..write('name: $name, ')
          ..write('value: $value')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(name, value);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is UsageMarkRow &&
          other.name == this.name &&
          other.value == this.value);
}

class UsageMarksCompanion extends UpdateCompanion<UsageMarkRow> {
  final Value<String> name;
  final Value<int> value;
  final Value<int> rowid;
  const UsageMarksCompanion({
    this.name = const Value.absent(),
    this.value = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  UsageMarksCompanion.insert({
    required String name,
    required int value,
    this.rowid = const Value.absent(),
  }) : name = Value(name),
       value = Value(value);
  static Insertable<UsageMarkRow> custom({
    Expression<String>? name,
    Expression<int>? value,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (name != null) 'name': name,
      if (value != null) 'value': value,
      if (rowid != null) 'rowid': rowid,
    });
  }

  UsageMarksCompanion copyWith({
    Value<String>? name,
    Value<int>? value,
    Value<int>? rowid,
  }) {
    return UsageMarksCompanion(
      name: name ?? this.name,
      value: value ?? this.value,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (value.present) {
      map['value'] = Variable<int>(value.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('UsageMarksCompanion(')
          ..write('name: $name, ')
          ..write('value: $value, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$UsageDatabase extends GeneratedDatabase {
  _$UsageDatabase(QueryExecutor e) : super(e);
  $UsageDatabaseManager get managers => $UsageDatabaseManager(this);
  late final $UsageHoursTable usageHours = $UsageHoursTable(this);
  late final $UsageRecordsTable usageRecords = $UsageRecordsTable(this);
  late final $UsageMarksTable usageMarks = $UsageMarksTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    usageHours,
    usageRecords,
    usageMarks,
  ];
}

typedef $$UsageHoursTableCreateCompanionBuilder =
    UsageHoursCompanion Function({
      required int day,
      required int hour,
      required bool direct,
      required int up,
      required int down,
      Value<int> rowid,
    });
typedef $$UsageHoursTableUpdateCompanionBuilder =
    UsageHoursCompanion Function({
      Value<int> day,
      Value<int> hour,
      Value<bool> direct,
      Value<int> up,
      Value<int> down,
      Value<int> rowid,
    });

class $$UsageHoursTableFilterComposer
    extends Composer<_$UsageDatabase, $UsageHoursTable> {
  $$UsageHoursTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get day => $composableBuilder(
    column: $table.day,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get hour => $composableBuilder(
    column: $table.hour,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get direct => $composableBuilder(
    column: $table.direct,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get up => $composableBuilder(
    column: $table.up,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get down => $composableBuilder(
    column: $table.down,
    builder: (column) => ColumnFilters(column),
  );
}

class $$UsageHoursTableOrderingComposer
    extends Composer<_$UsageDatabase, $UsageHoursTable> {
  $$UsageHoursTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get day => $composableBuilder(
    column: $table.day,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get hour => $composableBuilder(
    column: $table.hour,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get direct => $composableBuilder(
    column: $table.direct,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get up => $composableBuilder(
    column: $table.up,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get down => $composableBuilder(
    column: $table.down,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$UsageHoursTableAnnotationComposer
    extends Composer<_$UsageDatabase, $UsageHoursTable> {
  $$UsageHoursTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get day =>
      $composableBuilder(column: $table.day, builder: (column) => column);

  GeneratedColumn<int> get hour =>
      $composableBuilder(column: $table.hour, builder: (column) => column);

  GeneratedColumn<bool> get direct =>
      $composableBuilder(column: $table.direct, builder: (column) => column);

  GeneratedColumn<int> get up =>
      $composableBuilder(column: $table.up, builder: (column) => column);

  GeneratedColumn<int> get down =>
      $composableBuilder(column: $table.down, builder: (column) => column);
}

class $$UsageHoursTableTableManager
    extends
        RootTableManager<
          _$UsageDatabase,
          $UsageHoursTable,
          UsageHourRow,
          $$UsageHoursTableFilterComposer,
          $$UsageHoursTableOrderingComposer,
          $$UsageHoursTableAnnotationComposer,
          $$UsageHoursTableCreateCompanionBuilder,
          $$UsageHoursTableUpdateCompanionBuilder,
          (
            UsageHourRow,
            BaseReferences<_$UsageDatabase, $UsageHoursTable, UsageHourRow>,
          ),
          UsageHourRow,
          PrefetchHooks Function()
        > {
  $$UsageHoursTableTableManager(_$UsageDatabase db, $UsageHoursTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$UsageHoursTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$UsageHoursTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$UsageHoursTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> day = const Value.absent(),
                Value<int> hour = const Value.absent(),
                Value<bool> direct = const Value.absent(),
                Value<int> up = const Value.absent(),
                Value<int> down = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => UsageHoursCompanion(
                day: day,
                hour: hour,
                direct: direct,
                up: up,
                down: down,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required int day,
                required int hour,
                required bool direct,
                required int up,
                required int down,
                Value<int> rowid = const Value.absent(),
              }) => UsageHoursCompanion.insert(
                day: day,
                hour: hour,
                direct: direct,
                up: up,
                down: down,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$UsageHoursTable, UsageHourRow>(table),
                  BaseReferences<
                    _$UsageDatabase,
                    $UsageHoursTable,
                    UsageHourRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$UsageHoursTableProcessedTableManager =
    ProcessedTableManager<
      _$UsageDatabase,
      $UsageHoursTable,
      UsageHourRow,
      $$UsageHoursTableFilterComposer,
      $$UsageHoursTableOrderingComposer,
      $$UsageHoursTableAnnotationComposer,
      $$UsageHoursTableCreateCompanionBuilder,
      $$UsageHoursTableUpdateCompanionBuilder,
      (
        UsageHourRow,
        BaseReferences<_$UsageDatabase, $UsageHoursTable, UsageHourRow>,
      ),
      UsageHourRow,
      PrefetchHooks Function()
    >;
typedef $$UsageRecordsTableCreateCompanionBuilder =
    UsageRecordsCompanion Function({
      required int day,
      required String app,
      required String domain,
      required String host,
      required String node,
      Value<String> policy,
      Value<String> rule,
      Value<String> rulePayload,
      Value<String> profile,
      required bool direct,
      required int up,
      required int down,
      Value<int> hits,
      Value<int> rowid,
    });
typedef $$UsageRecordsTableUpdateCompanionBuilder =
    UsageRecordsCompanion Function({
      Value<int> day,
      Value<String> app,
      Value<String> domain,
      Value<String> host,
      Value<String> node,
      Value<String> policy,
      Value<String> rule,
      Value<String> rulePayload,
      Value<String> profile,
      Value<bool> direct,
      Value<int> up,
      Value<int> down,
      Value<int> hits,
      Value<int> rowid,
    });

class $$UsageRecordsTableFilterComposer
    extends Composer<_$UsageDatabase, $UsageRecordsTable> {
  $$UsageRecordsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get day => $composableBuilder(
    column: $table.day,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get app => $composableBuilder(
    column: $table.app,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get domain => $composableBuilder(
    column: $table.domain,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get host => $composableBuilder(
    column: $table.host,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get node => $composableBuilder(
    column: $table.node,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get policy => $composableBuilder(
    column: $table.policy,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get rule => $composableBuilder(
    column: $table.rule,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get rulePayload => $composableBuilder(
    column: $table.rulePayload,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get profile => $composableBuilder(
    column: $table.profile,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get direct => $composableBuilder(
    column: $table.direct,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get up => $composableBuilder(
    column: $table.up,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get down => $composableBuilder(
    column: $table.down,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get hits => $composableBuilder(
    column: $table.hits,
    builder: (column) => ColumnFilters(column),
  );
}

class $$UsageRecordsTableOrderingComposer
    extends Composer<_$UsageDatabase, $UsageRecordsTable> {
  $$UsageRecordsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get day => $composableBuilder(
    column: $table.day,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get app => $composableBuilder(
    column: $table.app,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get domain => $composableBuilder(
    column: $table.domain,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get host => $composableBuilder(
    column: $table.host,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get node => $composableBuilder(
    column: $table.node,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get policy => $composableBuilder(
    column: $table.policy,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get rule => $composableBuilder(
    column: $table.rule,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get rulePayload => $composableBuilder(
    column: $table.rulePayload,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get profile => $composableBuilder(
    column: $table.profile,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get direct => $composableBuilder(
    column: $table.direct,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get up => $composableBuilder(
    column: $table.up,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get down => $composableBuilder(
    column: $table.down,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get hits => $composableBuilder(
    column: $table.hits,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$UsageRecordsTableAnnotationComposer
    extends Composer<_$UsageDatabase, $UsageRecordsTable> {
  $$UsageRecordsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get day =>
      $composableBuilder(column: $table.day, builder: (column) => column);

  GeneratedColumn<String> get app =>
      $composableBuilder(column: $table.app, builder: (column) => column);

  GeneratedColumn<String> get domain =>
      $composableBuilder(column: $table.domain, builder: (column) => column);

  GeneratedColumn<String> get host =>
      $composableBuilder(column: $table.host, builder: (column) => column);

  GeneratedColumn<String> get node =>
      $composableBuilder(column: $table.node, builder: (column) => column);

  GeneratedColumn<String> get policy =>
      $composableBuilder(column: $table.policy, builder: (column) => column);

  GeneratedColumn<String> get rule =>
      $composableBuilder(column: $table.rule, builder: (column) => column);

  GeneratedColumn<String> get rulePayload => $composableBuilder(
    column: $table.rulePayload,
    builder: (column) => column,
  );

  GeneratedColumn<String> get profile =>
      $composableBuilder(column: $table.profile, builder: (column) => column);

  GeneratedColumn<bool> get direct =>
      $composableBuilder(column: $table.direct, builder: (column) => column);

  GeneratedColumn<int> get up =>
      $composableBuilder(column: $table.up, builder: (column) => column);

  GeneratedColumn<int> get down =>
      $composableBuilder(column: $table.down, builder: (column) => column);

  GeneratedColumn<int> get hits =>
      $composableBuilder(column: $table.hits, builder: (column) => column);
}

class $$UsageRecordsTableTableManager
    extends
        RootTableManager<
          _$UsageDatabase,
          $UsageRecordsTable,
          UsageRecordRow,
          $$UsageRecordsTableFilterComposer,
          $$UsageRecordsTableOrderingComposer,
          $$UsageRecordsTableAnnotationComposer,
          $$UsageRecordsTableCreateCompanionBuilder,
          $$UsageRecordsTableUpdateCompanionBuilder,
          (
            UsageRecordRow,
            BaseReferences<_$UsageDatabase, $UsageRecordsTable, UsageRecordRow>,
          ),
          UsageRecordRow,
          PrefetchHooks Function()
        > {
  $$UsageRecordsTableTableManager(_$UsageDatabase db, $UsageRecordsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$UsageRecordsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$UsageRecordsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$UsageRecordsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> day = const Value.absent(),
                Value<String> app = const Value.absent(),
                Value<String> domain = const Value.absent(),
                Value<String> host = const Value.absent(),
                Value<String> node = const Value.absent(),
                Value<String> policy = const Value.absent(),
                Value<String> rule = const Value.absent(),
                Value<String> rulePayload = const Value.absent(),
                Value<String> profile = const Value.absent(),
                Value<bool> direct = const Value.absent(),
                Value<int> up = const Value.absent(),
                Value<int> down = const Value.absent(),
                Value<int> hits = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => UsageRecordsCompanion(
                day: day,
                app: app,
                domain: domain,
                host: host,
                node: node,
                policy: policy,
                rule: rule,
                rulePayload: rulePayload,
                profile: profile,
                direct: direct,
                up: up,
                down: down,
                hits: hits,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required int day,
                required String app,
                required String domain,
                required String host,
                required String node,
                Value<String> policy = const Value.absent(),
                Value<String> rule = const Value.absent(),
                Value<String> rulePayload = const Value.absent(),
                Value<String> profile = const Value.absent(),
                required bool direct,
                required int up,
                required int down,
                Value<int> hits = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => UsageRecordsCompanion.insert(
                day: day,
                app: app,
                domain: domain,
                host: host,
                node: node,
                policy: policy,
                rule: rule,
                rulePayload: rulePayload,
                profile: profile,
                direct: direct,
                up: up,
                down: down,
                hits: hits,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$UsageRecordsTable, UsageRecordRow>(table),
                  BaseReferences<
                    _$UsageDatabase,
                    $UsageRecordsTable,
                    UsageRecordRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$UsageRecordsTableProcessedTableManager =
    ProcessedTableManager<
      _$UsageDatabase,
      $UsageRecordsTable,
      UsageRecordRow,
      $$UsageRecordsTableFilterComposer,
      $$UsageRecordsTableOrderingComposer,
      $$UsageRecordsTableAnnotationComposer,
      $$UsageRecordsTableCreateCompanionBuilder,
      $$UsageRecordsTableUpdateCompanionBuilder,
      (
        UsageRecordRow,
        BaseReferences<_$UsageDatabase, $UsageRecordsTable, UsageRecordRow>,
      ),
      UsageRecordRow,
      PrefetchHooks Function()
    >;
typedef $$UsageMarksTableCreateCompanionBuilder =
    UsageMarksCompanion Function({
      required String name,
      required int value,
      Value<int> rowid,
    });
typedef $$UsageMarksTableUpdateCompanionBuilder =
    UsageMarksCompanion Function({
      Value<String> name,
      Value<int> value,
      Value<int> rowid,
    });

class $$UsageMarksTableFilterComposer
    extends Composer<_$UsageDatabase, $UsageMarksTable> {
  $$UsageMarksTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnFilters(column),
  );
}

class $$UsageMarksTableOrderingComposer
    extends Composer<_$UsageDatabase, $UsageMarksTable> {
  $$UsageMarksTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$UsageMarksTableAnnotationComposer
    extends Composer<_$UsageDatabase, $UsageMarksTable> {
  $$UsageMarksTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<int> get value =>
      $composableBuilder(column: $table.value, builder: (column) => column);
}

class $$UsageMarksTableTableManager
    extends
        RootTableManager<
          _$UsageDatabase,
          $UsageMarksTable,
          UsageMarkRow,
          $$UsageMarksTableFilterComposer,
          $$UsageMarksTableOrderingComposer,
          $$UsageMarksTableAnnotationComposer,
          $$UsageMarksTableCreateCompanionBuilder,
          $$UsageMarksTableUpdateCompanionBuilder,
          (
            UsageMarkRow,
            BaseReferences<_$UsageDatabase, $UsageMarksTable, UsageMarkRow>,
          ),
          UsageMarkRow,
          PrefetchHooks Function()
        > {
  $$UsageMarksTableTableManager(_$UsageDatabase db, $UsageMarksTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$UsageMarksTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$UsageMarksTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$UsageMarksTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> name = const Value.absent(),
                Value<int> value = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => UsageMarksCompanion(name: name, value: value, rowid: rowid),
          createCompanionCallback:
              ({
                required String name,
                required int value,
                Value<int> rowid = const Value.absent(),
              }) => UsageMarksCompanion.insert(
                name: name,
                value: value,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$UsageMarksTable, UsageMarkRow>(table),
                  BaseReferences<
                    _$UsageDatabase,
                    $UsageMarksTable,
                    UsageMarkRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$UsageMarksTableProcessedTableManager =
    ProcessedTableManager<
      _$UsageDatabase,
      $UsageMarksTable,
      UsageMarkRow,
      $$UsageMarksTableFilterComposer,
      $$UsageMarksTableOrderingComposer,
      $$UsageMarksTableAnnotationComposer,
      $$UsageMarksTableCreateCompanionBuilder,
      $$UsageMarksTableUpdateCompanionBuilder,
      (
        UsageMarkRow,
        BaseReferences<_$UsageDatabase, $UsageMarksTable, UsageMarkRow>,
      ),
      UsageMarkRow,
      PrefetchHooks Function()
    >;

class $UsageDatabaseManager {
  final _$UsageDatabase _db;
  $UsageDatabaseManager(this._db);
  $$UsageHoursTableTableManager get usageHours =>
      $$UsageHoursTableTableManager(_db, _db.usageHours);
  $$UsageRecordsTableTableManager get usageRecords =>
      $$UsageRecordsTableTableManager(_db, _db.usageRecords);
  $$UsageMarksTableTableManager get usageMarks =>
      $$UsageMarksTableTableManager(_db, _db.usageMarks);
}
