// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'chat_database.dart';

// ignore_for_file: type=lint
class $CachedInboxTable extends CachedInbox
    with TableInfo<$CachedInboxTable, CachedInboxData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CachedInboxTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _payloadMeta = const VerificationMeta(
    'payload',
  );
  @override
  late final GeneratedColumn<String> payload = GeneratedColumn<String>(
    'payload',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, payload];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'cached_inbox';
  @override
  VerificationContext validateIntegrity(
    Insertable<CachedInboxData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('payload')) {
      context.handle(
        _payloadMeta,
        payload.isAcceptableOrUnknown(data['payload']!, _payloadMeta),
      );
    } else if (isInserting) {
      context.missing(_payloadMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  CachedInboxData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CachedInboxData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      payload: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}payload'],
      )!,
    );
  }

  @override
  $CachedInboxTable createAlias(String alias) {
    return $CachedInboxTable(attachedDatabase, alias);
  }
}

class CachedInboxData extends DataClass implements Insertable<CachedInboxData> {
  final String id;
  final String payload;
  const CachedInboxData({required this.id, required this.payload});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['payload'] = Variable<String>(payload);
    return map;
  }

  CachedInboxCompanion toCompanion(bool nullToAbsent) {
    return CachedInboxCompanion(id: Value(id), payload: Value(payload));
  }

  factory CachedInboxData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CachedInboxData(
      id: serializer.fromJson<String>(json['id']),
      payload: serializer.fromJson<String>(json['payload']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'payload': serializer.toJson<String>(payload),
    };
  }

  CachedInboxData copyWith({String? id, String? payload}) =>
      CachedInboxData(id: id ?? this.id, payload: payload ?? this.payload);
  CachedInboxData copyWithCompanion(CachedInboxCompanion data) {
    return CachedInboxData(
      id: data.id.present ? data.id.value : this.id,
      payload: data.payload.present ? data.payload.value : this.payload,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CachedInboxData(')
          ..write('id: $id, ')
          ..write('payload: $payload')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, payload);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CachedInboxData &&
          other.id == this.id &&
          other.payload == this.payload);
}

class CachedInboxCompanion extends UpdateCompanion<CachedInboxData> {
  final Value<String> id;
  final Value<String> payload;
  final Value<int> rowid;
  const CachedInboxCompanion({
    this.id = const Value.absent(),
    this.payload = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CachedInboxCompanion.insert({
    required String id,
    required String payload,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       payload = Value(payload);
  static Insertable<CachedInboxData> custom({
    Expression<String>? id,
    Expression<String>? payload,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (payload != null) 'payload': payload,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CachedInboxCompanion copyWith({
    Value<String>? id,
    Value<String>? payload,
    Value<int>? rowid,
  }) {
    return CachedInboxCompanion(
      id: id ?? this.id,
      payload: payload ?? this.payload,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (payload.present) {
      map['payload'] = Variable<String>(payload.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CachedInboxCompanion(')
          ..write('id: $id, ')
          ..write('payload: $payload, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CachedMessagesTable extends CachedMessages
    with TableInfo<$CachedMessagesTable, CachedMessage> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CachedMessagesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _conversationMeta = const VerificationMeta(
    'conversation',
  );
  @override
  late final GeneratedColumn<String> conversation = GeneratedColumn<String>(
    'conversation',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sequenceMeta = const VerificationMeta(
    'sequence',
  );
  @override
  late final GeneratedColumn<int> sequence = GeneratedColumn<int>(
    'sequence',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _olderSequenceMeta = const VerificationMeta(
    'olderSequence',
  );
  @override
  late final GeneratedColumn<int> olderSequence = GeneratedColumn<int>(
    'older_sequence',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _touchedMeta = const VerificationMeta(
    'touched',
  );
  @override
  late final GeneratedColumn<int> touched = GeneratedColumn<int>(
    'touched',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _recentMeta = const VerificationMeta('recent');
  @override
  late final GeneratedColumn<bool> recent = GeneratedColumn<bool>(
    'recent',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("recent" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _payloadMeta = const VerificationMeta(
    'payload',
  );
  @override
  late final GeneratedColumn<String> payload = GeneratedColumn<String>(
    'payload',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    conversation,
    sequence,
    olderSequence,
    touched,
    recent,
    payload,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'cached_messages';
  @override
  VerificationContext validateIntegrity(
    Insertable<CachedMessage> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('conversation')) {
      context.handle(
        _conversationMeta,
        conversation.isAcceptableOrUnknown(
          data['conversation']!,
          _conversationMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_conversationMeta);
    }
    if (data.containsKey('sequence')) {
      context.handle(
        _sequenceMeta,
        sequence.isAcceptableOrUnknown(data['sequence']!, _sequenceMeta),
      );
    } else if (isInserting) {
      context.missing(_sequenceMeta);
    }
    if (data.containsKey('older_sequence')) {
      context.handle(
        _olderSequenceMeta,
        olderSequence.isAcceptableOrUnknown(
          data['older_sequence']!,
          _olderSequenceMeta,
        ),
      );
    }
    if (data.containsKey('touched')) {
      context.handle(
        _touchedMeta,
        touched.isAcceptableOrUnknown(data['touched']!, _touchedMeta),
      );
    }
    if (data.containsKey('recent')) {
      context.handle(
        _recentMeta,
        recent.isAcceptableOrUnknown(data['recent']!, _recentMeta),
      );
    }
    if (data.containsKey('payload')) {
      context.handle(
        _payloadMeta,
        payload.isAcceptableOrUnknown(data['payload']!, _payloadMeta),
      );
    } else if (isInserting) {
      context.missing(_payloadMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  CachedMessage map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CachedMessage(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      conversation: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}conversation'],
      )!,
      sequence: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sequence'],
      )!,
      olderSequence: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}older_sequence'],
      ),
      touched: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}touched'],
      )!,
      recent: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}recent'],
      )!,
      payload: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}payload'],
      )!,
    );
  }

  @override
  $CachedMessagesTable createAlias(String alias) {
    return $CachedMessagesTable(attachedDatabase, alias);
  }
}

class CachedMessage extends DataClass implements Insertable<CachedMessage> {
  final String id;
  final String conversation;
  final int sequence;
  final int? olderSequence;
  final int touched;
  final bool recent;
  final String payload;
  const CachedMessage({
    required this.id,
    required this.conversation,
    required this.sequence,
    this.olderSequence,
    required this.touched,
    required this.recent,
    required this.payload,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['conversation'] = Variable<String>(conversation);
    map['sequence'] = Variable<int>(sequence);
    if (!nullToAbsent || olderSequence != null) {
      map['older_sequence'] = Variable<int>(olderSequence);
    }
    map['touched'] = Variable<int>(touched);
    map['recent'] = Variable<bool>(recent);
    map['payload'] = Variable<String>(payload);
    return map;
  }

  CachedMessagesCompanion toCompanion(bool nullToAbsent) {
    return CachedMessagesCompanion(
      id: Value(id),
      conversation: Value(conversation),
      sequence: Value(sequence),
      olderSequence: olderSequence == null && nullToAbsent
          ? const Value.absent()
          : Value(olderSequence),
      touched: Value(touched),
      recent: Value(recent),
      payload: Value(payload),
    );
  }

  factory CachedMessage.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CachedMessage(
      id: serializer.fromJson<String>(json['id']),
      conversation: serializer.fromJson<String>(json['conversation']),
      sequence: serializer.fromJson<int>(json['sequence']),
      olderSequence: serializer.fromJson<int?>(json['olderSequence']),
      touched: serializer.fromJson<int>(json['touched']),
      recent: serializer.fromJson<bool>(json['recent']),
      payload: serializer.fromJson<String>(json['payload']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'conversation': serializer.toJson<String>(conversation),
      'sequence': serializer.toJson<int>(sequence),
      'olderSequence': serializer.toJson<int?>(olderSequence),
      'touched': serializer.toJson<int>(touched),
      'recent': serializer.toJson<bool>(recent),
      'payload': serializer.toJson<String>(payload),
    };
  }

  CachedMessage copyWith({
    String? id,
    String? conversation,
    int? sequence,
    Value<int?> olderSequence = const Value.absent(),
    int? touched,
    bool? recent,
    String? payload,
  }) => CachedMessage(
    id: id ?? this.id,
    conversation: conversation ?? this.conversation,
    sequence: sequence ?? this.sequence,
    olderSequence: olderSequence.present
        ? olderSequence.value
        : this.olderSequence,
    touched: touched ?? this.touched,
    recent: recent ?? this.recent,
    payload: payload ?? this.payload,
  );
  CachedMessage copyWithCompanion(CachedMessagesCompanion data) {
    return CachedMessage(
      id: data.id.present ? data.id.value : this.id,
      conversation: data.conversation.present
          ? data.conversation.value
          : this.conversation,
      sequence: data.sequence.present ? data.sequence.value : this.sequence,
      olderSequence: data.olderSequence.present
          ? data.olderSequence.value
          : this.olderSequence,
      touched: data.touched.present ? data.touched.value : this.touched,
      recent: data.recent.present ? data.recent.value : this.recent,
      payload: data.payload.present ? data.payload.value : this.payload,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CachedMessage(')
          ..write('id: $id, ')
          ..write('conversation: $conversation, ')
          ..write('sequence: $sequence, ')
          ..write('olderSequence: $olderSequence, ')
          ..write('touched: $touched, ')
          ..write('recent: $recent, ')
          ..write('payload: $payload')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    conversation,
    sequence,
    olderSequence,
    touched,
    recent,
    payload,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CachedMessage &&
          other.id == this.id &&
          other.conversation == this.conversation &&
          other.sequence == this.sequence &&
          other.olderSequence == this.olderSequence &&
          other.touched == this.touched &&
          other.recent == this.recent &&
          other.payload == this.payload);
}

class CachedMessagesCompanion extends UpdateCompanion<CachedMessage> {
  final Value<String> id;
  final Value<String> conversation;
  final Value<int> sequence;
  final Value<int?> olderSequence;
  final Value<int> touched;
  final Value<bool> recent;
  final Value<String> payload;
  final Value<int> rowid;
  const CachedMessagesCompanion({
    this.id = const Value.absent(),
    this.conversation = const Value.absent(),
    this.sequence = const Value.absent(),
    this.olderSequence = const Value.absent(),
    this.touched = const Value.absent(),
    this.recent = const Value.absent(),
    this.payload = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CachedMessagesCompanion.insert({
    required String id,
    required String conversation,
    required int sequence,
    this.olderSequence = const Value.absent(),
    this.touched = const Value.absent(),
    this.recent = const Value.absent(),
    required String payload,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       conversation = Value(conversation),
       sequence = Value(sequence),
       payload = Value(payload);
  static Insertable<CachedMessage> custom({
    Expression<String>? id,
    Expression<String>? conversation,
    Expression<int>? sequence,
    Expression<int>? olderSequence,
    Expression<int>? touched,
    Expression<bool>? recent,
    Expression<String>? payload,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (conversation != null) 'conversation': conversation,
      if (sequence != null) 'sequence': sequence,
      if (olderSequence != null) 'older_sequence': olderSequence,
      if (touched != null) 'touched': touched,
      if (recent != null) 'recent': recent,
      if (payload != null) 'payload': payload,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CachedMessagesCompanion copyWith({
    Value<String>? id,
    Value<String>? conversation,
    Value<int>? sequence,
    Value<int?>? olderSequence,
    Value<int>? touched,
    Value<bool>? recent,
    Value<String>? payload,
    Value<int>? rowid,
  }) {
    return CachedMessagesCompanion(
      id: id ?? this.id,
      conversation: conversation ?? this.conversation,
      sequence: sequence ?? this.sequence,
      olderSequence: olderSequence ?? this.olderSequence,
      touched: touched ?? this.touched,
      recent: recent ?? this.recent,
      payload: payload ?? this.payload,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (conversation.present) {
      map['conversation'] = Variable<String>(conversation.value);
    }
    if (sequence.present) {
      map['sequence'] = Variable<int>(sequence.value);
    }
    if (olderSequence.present) {
      map['older_sequence'] = Variable<int>(olderSequence.value);
    }
    if (touched.present) {
      map['touched'] = Variable<int>(touched.value);
    }
    if (recent.present) {
      map['recent'] = Variable<bool>(recent.value);
    }
    if (payload.present) {
      map['payload'] = Variable<String>(payload.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CachedMessagesCompanion(')
          ..write('id: $id, ')
          ..write('conversation: $conversation, ')
          ..write('sequence: $sequence, ')
          ..write('olderSequence: $olderSequence, ')
          ..write('touched: $touched, ')
          ..write('recent: $recent, ')
          ..write('payload: $payload, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CachedAvatarsTable extends CachedAvatars
    with TableInfo<$CachedAvatarsTable, CachedAvatar> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CachedAvatarsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _bytesMeta = const VerificationMeta('bytes');
  @override
  late final GeneratedColumn<Uint8List> bytes = GeneratedColumn<Uint8List>(
    'bytes',
    aliasedName,
    false,
    type: DriftSqlType.blob,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _savedAtMeta = const VerificationMeta(
    'savedAt',
  );
  @override
  late final GeneratedColumn<DateTime> savedAt = GeneratedColumn<DateTime>(
    'saved_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, bytes, savedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'cached_avatars';
  @override
  VerificationContext validateIntegrity(
    Insertable<CachedAvatar> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('bytes')) {
      context.handle(
        _bytesMeta,
        bytes.isAcceptableOrUnknown(data['bytes']!, _bytesMeta),
      );
    } else if (isInserting) {
      context.missing(_bytesMeta);
    }
    if (data.containsKey('saved_at')) {
      context.handle(
        _savedAtMeta,
        savedAt.isAcceptableOrUnknown(data['saved_at']!, _savedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_savedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  CachedAvatar map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CachedAvatar(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      bytes: attachedDatabase.typeMapping.read(
        DriftSqlType.blob,
        data['${effectivePrefix}bytes'],
      )!,
      savedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}saved_at'],
      )!,
    );
  }

  @override
  $CachedAvatarsTable createAlias(String alias) {
    return $CachedAvatarsTable(attachedDatabase, alias);
  }
}

class CachedAvatar extends DataClass implements Insertable<CachedAvatar> {
  final String id;
  final Uint8List bytes;
  final DateTime savedAt;
  const CachedAvatar({
    required this.id,
    required this.bytes,
    required this.savedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['bytes'] = Variable<Uint8List>(bytes);
    map['saved_at'] = Variable<DateTime>(savedAt);
    return map;
  }

  CachedAvatarsCompanion toCompanion(bool nullToAbsent) {
    return CachedAvatarsCompanion(
      id: Value(id),
      bytes: Value(bytes),
      savedAt: Value(savedAt),
    );
  }

  factory CachedAvatar.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CachedAvatar(
      id: serializer.fromJson<String>(json['id']),
      bytes: serializer.fromJson<Uint8List>(json['bytes']),
      savedAt: serializer.fromJson<DateTime>(json['savedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'bytes': serializer.toJson<Uint8List>(bytes),
      'savedAt': serializer.toJson<DateTime>(savedAt),
    };
  }

  CachedAvatar copyWith({String? id, Uint8List? bytes, DateTime? savedAt}) =>
      CachedAvatar(
        id: id ?? this.id,
        bytes: bytes ?? this.bytes,
        savedAt: savedAt ?? this.savedAt,
      );
  CachedAvatar copyWithCompanion(CachedAvatarsCompanion data) {
    return CachedAvatar(
      id: data.id.present ? data.id.value : this.id,
      bytes: data.bytes.present ? data.bytes.value : this.bytes,
      savedAt: data.savedAt.present ? data.savedAt.value : this.savedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CachedAvatar(')
          ..write('id: $id, ')
          ..write('bytes: $bytes, ')
          ..write('savedAt: $savedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, $driftBlobEquality.hash(bytes), savedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CachedAvatar &&
          other.id == this.id &&
          $driftBlobEquality.equals(other.bytes, this.bytes) &&
          other.savedAt == this.savedAt);
}

class CachedAvatarsCompanion extends UpdateCompanion<CachedAvatar> {
  final Value<String> id;
  final Value<Uint8List> bytes;
  final Value<DateTime> savedAt;
  final Value<int> rowid;
  const CachedAvatarsCompanion({
    this.id = const Value.absent(),
    this.bytes = const Value.absent(),
    this.savedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CachedAvatarsCompanion.insert({
    required String id,
    required Uint8List bytes,
    required DateTime savedAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       bytes = Value(bytes),
       savedAt = Value(savedAt);
  static Insertable<CachedAvatar> custom({
    Expression<String>? id,
    Expression<Uint8List>? bytes,
    Expression<DateTime>? savedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (bytes != null) 'bytes': bytes,
      if (savedAt != null) 'saved_at': savedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CachedAvatarsCompanion copyWith({
    Value<String>? id,
    Value<Uint8List>? bytes,
    Value<DateTime>? savedAt,
    Value<int>? rowid,
  }) {
    return CachedAvatarsCompanion(
      id: id ?? this.id,
      bytes: bytes ?? this.bytes,
      savedAt: savedAt ?? this.savedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (bytes.present) {
      map['bytes'] = Variable<Uint8List>(bytes.value);
    }
    if (savedAt.present) {
      map['saved_at'] = Variable<DateTime>(savedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CachedAvatarsCompanion(')
          ..write('id: $id, ')
          ..write('bytes: $bytes, ')
          ..write('savedAt: $savedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CachedContactsTable extends CachedContacts
    with TableInfo<$CachedContactsTable, CachedContact> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CachedContactsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _payloadMeta = const VerificationMeta(
    'payload',
  );
  @override
  late final GeneratedColumn<String> payload = GeneratedColumn<String>(
    'payload',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, payload];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'cached_contacts';
  @override
  VerificationContext validateIntegrity(
    Insertable<CachedContact> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('payload')) {
      context.handle(
        _payloadMeta,
        payload.isAcceptableOrUnknown(data['payload']!, _payloadMeta),
      );
    } else if (isInserting) {
      context.missing(_payloadMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  CachedContact map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CachedContact(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      payload: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}payload'],
      )!,
    );
  }

  @override
  $CachedContactsTable createAlias(String alias) {
    return $CachedContactsTable(attachedDatabase, alias);
  }
}

class CachedContact extends DataClass implements Insertable<CachedContact> {
  final String id;
  final String payload;
  const CachedContact({required this.id, required this.payload});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['payload'] = Variable<String>(payload);
    return map;
  }

  CachedContactsCompanion toCompanion(bool nullToAbsent) {
    return CachedContactsCompanion(id: Value(id), payload: Value(payload));
  }

  factory CachedContact.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CachedContact(
      id: serializer.fromJson<String>(json['id']),
      payload: serializer.fromJson<String>(json['payload']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'payload': serializer.toJson<String>(payload),
    };
  }

  CachedContact copyWith({String? id, String? payload}) =>
      CachedContact(id: id ?? this.id, payload: payload ?? this.payload);
  CachedContact copyWithCompanion(CachedContactsCompanion data) {
    return CachedContact(
      id: data.id.present ? data.id.value : this.id,
      payload: data.payload.present ? data.payload.value : this.payload,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CachedContact(')
          ..write('id: $id, ')
          ..write('payload: $payload')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, payload);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CachedContact &&
          other.id == this.id &&
          other.payload == this.payload);
}

class CachedContactsCompanion extends UpdateCompanion<CachedContact> {
  final Value<String> id;
  final Value<String> payload;
  final Value<int> rowid;
  const CachedContactsCompanion({
    this.id = const Value.absent(),
    this.payload = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CachedContactsCompanion.insert({
    required String id,
    required String payload,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       payload = Value(payload);
  static Insertable<CachedContact> custom({
    Expression<String>? id,
    Expression<String>? payload,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (payload != null) 'payload': payload,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CachedContactsCompanion copyWith({
    Value<String>? id,
    Value<String>? payload,
    Value<int>? rowid,
  }) {
    return CachedContactsCompanion(
      id: id ?? this.id,
      payload: payload ?? this.payload,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (payload.present) {
      map['payload'] = Variable<String>(payload.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CachedContactsCompanion(')
          ..write('id: $id, ')
          ..write('payload: $payload, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $LocalChatsTable extends LocalChats
    with TableInfo<$LocalChatsTable, LocalChat> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LocalChatsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _payloadMeta = const VerificationMeta(
    'payload',
  );
  @override
  late final GeneratedColumn<String> payload = GeneratedColumn<String>(
    'payload',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, payload];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'local_chats';
  @override
  VerificationContext validateIntegrity(
    Insertable<LocalChat> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('payload')) {
      context.handle(
        _payloadMeta,
        payload.isAcceptableOrUnknown(data['payload']!, _payloadMeta),
      );
    } else if (isInserting) {
      context.missing(_payloadMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  LocalChat map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LocalChat(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      payload: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}payload'],
      )!,
    );
  }

  @override
  $LocalChatsTable createAlias(String alias) {
    return $LocalChatsTable(attachedDatabase, alias);
  }
}

class LocalChat extends DataClass implements Insertable<LocalChat> {
  final String id;
  final String payload;
  const LocalChat({required this.id, required this.payload});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['payload'] = Variable<String>(payload);
    return map;
  }

  LocalChatsCompanion toCompanion(bool nullToAbsent) {
    return LocalChatsCompanion(id: Value(id), payload: Value(payload));
  }

  factory LocalChat.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LocalChat(
      id: serializer.fromJson<String>(json['id']),
      payload: serializer.fromJson<String>(json['payload']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'payload': serializer.toJson<String>(payload),
    };
  }

  LocalChat copyWith({String? id, String? payload}) =>
      LocalChat(id: id ?? this.id, payload: payload ?? this.payload);
  LocalChat copyWithCompanion(LocalChatsCompanion data) {
    return LocalChat(
      id: data.id.present ? data.id.value : this.id,
      payload: data.payload.present ? data.payload.value : this.payload,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LocalChat(')
          ..write('id: $id, ')
          ..write('payload: $payload')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, payload);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LocalChat &&
          other.id == this.id &&
          other.payload == this.payload);
}

class LocalChatsCompanion extends UpdateCompanion<LocalChat> {
  final Value<String> id;
  final Value<String> payload;
  final Value<int> rowid;
  const LocalChatsCompanion({
    this.id = const Value.absent(),
    this.payload = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  LocalChatsCompanion.insert({
    required String id,
    required String payload,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       payload = Value(payload);
  static Insertable<LocalChat> custom({
    Expression<String>? id,
    Expression<String>? payload,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (payload != null) 'payload': payload,
      if (rowid != null) 'rowid': rowid,
    });
  }

  LocalChatsCompanion copyWith({
    Value<String>? id,
    Value<String>? payload,
    Value<int>? rowid,
  }) {
    return LocalChatsCompanion(
      id: id ?? this.id,
      payload: payload ?? this.payload,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (payload.present) {
      map['payload'] = Variable<String>(payload.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LocalChatsCompanion(')
          ..write('id: $id, ')
          ..write('payload: $payload, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $OutgoingTextsTable extends OutgoingTexts
    with TableInfo<$OutgoingTextsTable, OutgoingText> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $OutgoingTextsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _conversationMeta = const VerificationMeta(
    'conversation',
  );
  @override
  late final GeneratedColumn<String> conversation = GeneratedColumn<String>(
    'conversation',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _payloadMeta = const VerificationMeta(
    'payload',
  );
  @override
  late final GeneratedColumn<String> payload = GeneratedColumn<String>(
    'payload',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, conversation, payload];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'outgoing_texts';
  @override
  VerificationContext validateIntegrity(
    Insertable<OutgoingText> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('conversation')) {
      context.handle(
        _conversationMeta,
        conversation.isAcceptableOrUnknown(
          data['conversation']!,
          _conversationMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_conversationMeta);
    }
    if (data.containsKey('payload')) {
      context.handle(
        _payloadMeta,
        payload.isAcceptableOrUnknown(data['payload']!, _payloadMeta),
      );
    } else if (isInserting) {
      context.missing(_payloadMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  OutgoingText map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return OutgoingText(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      conversation: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}conversation'],
      )!,
      payload: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}payload'],
      )!,
    );
  }

  @override
  $OutgoingTextsTable createAlias(String alias) {
    return $OutgoingTextsTable(attachedDatabase, alias);
  }
}

class OutgoingText extends DataClass implements Insertable<OutgoingText> {
  final String id;
  final String conversation;
  final String payload;
  const OutgoingText({
    required this.id,
    required this.conversation,
    required this.payload,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['conversation'] = Variable<String>(conversation);
    map['payload'] = Variable<String>(payload);
    return map;
  }

  OutgoingTextsCompanion toCompanion(bool nullToAbsent) {
    return OutgoingTextsCompanion(
      id: Value(id),
      conversation: Value(conversation),
      payload: Value(payload),
    );
  }

  factory OutgoingText.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return OutgoingText(
      id: serializer.fromJson<String>(json['id']),
      conversation: serializer.fromJson<String>(json['conversation']),
      payload: serializer.fromJson<String>(json['payload']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'conversation': serializer.toJson<String>(conversation),
      'payload': serializer.toJson<String>(payload),
    };
  }

  OutgoingText copyWith({String? id, String? conversation, String? payload}) =>
      OutgoingText(
        id: id ?? this.id,
        conversation: conversation ?? this.conversation,
        payload: payload ?? this.payload,
      );
  OutgoingText copyWithCompanion(OutgoingTextsCompanion data) {
    return OutgoingText(
      id: data.id.present ? data.id.value : this.id,
      conversation: data.conversation.present
          ? data.conversation.value
          : this.conversation,
      payload: data.payload.present ? data.payload.value : this.payload,
    );
  }

  @override
  String toString() {
    return (StringBuffer('OutgoingText(')
          ..write('id: $id, ')
          ..write('conversation: $conversation, ')
          ..write('payload: $payload')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, conversation, payload);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is OutgoingText &&
          other.id == this.id &&
          other.conversation == this.conversation &&
          other.payload == this.payload);
}

class OutgoingTextsCompanion extends UpdateCompanion<OutgoingText> {
  final Value<String> id;
  final Value<String> conversation;
  final Value<String> payload;
  final Value<int> rowid;
  const OutgoingTextsCompanion({
    this.id = const Value.absent(),
    this.conversation = const Value.absent(),
    this.payload = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  OutgoingTextsCompanion.insert({
    required String id,
    required String conversation,
    required String payload,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       conversation = Value(conversation),
       payload = Value(payload);
  static Insertable<OutgoingText> custom({
    Expression<String>? id,
    Expression<String>? conversation,
    Expression<String>? payload,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (conversation != null) 'conversation': conversation,
      if (payload != null) 'payload': payload,
      if (rowid != null) 'rowid': rowid,
    });
  }

  OutgoingTextsCompanion copyWith({
    Value<String>? id,
    Value<String>? conversation,
    Value<String>? payload,
    Value<int>? rowid,
  }) {
    return OutgoingTextsCompanion(
      id: id ?? this.id,
      conversation: conversation ?? this.conversation,
      payload: payload ?? this.payload,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (conversation.present) {
      map['conversation'] = Variable<String>(conversation.value);
    }
    if (payload.present) {
      map['payload'] = Variable<String>(payload.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('OutgoingTextsCompanion(')
          ..write('id: $id, ')
          ..write('conversation: $conversation, ')
          ..write('payload: $payload, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$ChatDatabase extends GeneratedDatabase {
  _$ChatDatabase(QueryExecutor e) : super(e);
  $ChatDatabaseManager get managers => $ChatDatabaseManager(this);
  late final $CachedInboxTable cachedInbox = $CachedInboxTable(this);
  late final $CachedMessagesTable cachedMessages = $CachedMessagesTable(this);
  late final $CachedAvatarsTable cachedAvatars = $CachedAvatarsTable(this);
  late final $CachedContactsTable cachedContacts = $CachedContactsTable(this);
  late final $LocalChatsTable localChats = $LocalChatsTable(this);
  late final $OutgoingTextsTable outgoingTexts = $OutgoingTextsTable(this);
  late final Index cachedMessageSequence = Index(
    'cached_message_sequence',
    'CREATE INDEX cached_message_sequence ON cached_messages (conversation, sequence)',
  );
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    cachedInbox,
    cachedMessages,
    cachedAvatars,
    cachedContacts,
    localChats,
    outgoingTexts,
    cachedMessageSequence,
  ];
}

typedef $$CachedInboxTableCreateCompanionBuilder =
    CachedInboxCompanion Function({
      required String id,
      required String payload,
      Value<int> rowid,
    });
typedef $$CachedInboxTableUpdateCompanionBuilder =
    CachedInboxCompanion Function({
      Value<String> id,
      Value<String> payload,
      Value<int> rowid,
    });

class $$CachedInboxTableFilterComposer
    extends Composer<_$ChatDatabase, $CachedInboxTable> {
  $$CachedInboxTableFilterComposer({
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

  ColumnFilters<String> get payload => $composableBuilder(
    column: $table.payload,
    builder: (column) => ColumnFilters(column),
  );
}

class $$CachedInboxTableOrderingComposer
    extends Composer<_$ChatDatabase, $CachedInboxTable> {
  $$CachedInboxTableOrderingComposer({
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

  ColumnOrderings<String> get payload => $composableBuilder(
    column: $table.payload,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CachedInboxTableAnnotationComposer
    extends Composer<_$ChatDatabase, $CachedInboxTable> {
  $$CachedInboxTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get payload =>
      $composableBuilder(column: $table.payload, builder: (column) => column);
}

class $$CachedInboxTableTableManager
    extends
        RootTableManager<
          _$ChatDatabase,
          $CachedInboxTable,
          CachedInboxData,
          $$CachedInboxTableFilterComposer,
          $$CachedInboxTableOrderingComposer,
          $$CachedInboxTableAnnotationComposer,
          $$CachedInboxTableCreateCompanionBuilder,
          $$CachedInboxTableUpdateCompanionBuilder,
          (
            CachedInboxData,
            BaseReferences<_$ChatDatabase, $CachedInboxTable, CachedInboxData>,
          ),
          CachedInboxData,
          PrefetchHooks Function()
        > {
  $$CachedInboxTableTableManager(_$ChatDatabase db, $CachedInboxTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CachedInboxTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CachedInboxTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CachedInboxTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> payload = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) => CachedInboxCompanion(id: id, payload: payload, rowid: rowid),
          createCompanionCallback:
              ({
                required String id,
                required String payload,
                Value<int> rowid = const Value.absent(),
              }) => CachedInboxCompanion.insert(
                id: id,
                payload: payload,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CachedInboxTable, CachedInboxData>(table),
                  BaseReferences<
                    _$ChatDatabase,
                    $CachedInboxTable,
                    CachedInboxData
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CachedInboxTableProcessedTableManager =
    ProcessedTableManager<
      _$ChatDatabase,
      $CachedInboxTable,
      CachedInboxData,
      $$CachedInboxTableFilterComposer,
      $$CachedInboxTableOrderingComposer,
      $$CachedInboxTableAnnotationComposer,
      $$CachedInboxTableCreateCompanionBuilder,
      $$CachedInboxTableUpdateCompanionBuilder,
      (
        CachedInboxData,
        BaseReferences<_$ChatDatabase, $CachedInboxTable, CachedInboxData>,
      ),
      CachedInboxData,
      PrefetchHooks Function()
    >;
typedef $$CachedMessagesTableCreateCompanionBuilder =
    CachedMessagesCompanion Function({
      required String id,
      required String conversation,
      required int sequence,
      Value<int?> olderSequence,
      Value<int> touched,
      Value<bool> recent,
      required String payload,
      Value<int> rowid,
    });
typedef $$CachedMessagesTableUpdateCompanionBuilder =
    CachedMessagesCompanion Function({
      Value<String> id,
      Value<String> conversation,
      Value<int> sequence,
      Value<int?> olderSequence,
      Value<int> touched,
      Value<bool> recent,
      Value<String> payload,
      Value<int> rowid,
    });

class $$CachedMessagesTableFilterComposer
    extends Composer<_$ChatDatabase, $CachedMessagesTable> {
  $$CachedMessagesTableFilterComposer({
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

  ColumnFilters<String> get conversation => $composableBuilder(
    column: $table.conversation,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sequence => $composableBuilder(
    column: $table.sequence,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get olderSequence => $composableBuilder(
    column: $table.olderSequence,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get touched => $composableBuilder(
    column: $table.touched,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get recent => $composableBuilder(
    column: $table.recent,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get payload => $composableBuilder(
    column: $table.payload,
    builder: (column) => ColumnFilters(column),
  );
}

class $$CachedMessagesTableOrderingComposer
    extends Composer<_$ChatDatabase, $CachedMessagesTable> {
  $$CachedMessagesTableOrderingComposer({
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

  ColumnOrderings<String> get conversation => $composableBuilder(
    column: $table.conversation,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sequence => $composableBuilder(
    column: $table.sequence,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get olderSequence => $composableBuilder(
    column: $table.olderSequence,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get touched => $composableBuilder(
    column: $table.touched,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get recent => $composableBuilder(
    column: $table.recent,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get payload => $composableBuilder(
    column: $table.payload,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CachedMessagesTableAnnotationComposer
    extends Composer<_$ChatDatabase, $CachedMessagesTable> {
  $$CachedMessagesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get conversation => $composableBuilder(
    column: $table.conversation,
    builder: (column) => column,
  );

  GeneratedColumn<int> get sequence =>
      $composableBuilder(column: $table.sequence, builder: (column) => column);

  GeneratedColumn<int> get olderSequence => $composableBuilder(
    column: $table.olderSequence,
    builder: (column) => column,
  );

  GeneratedColumn<int> get touched =>
      $composableBuilder(column: $table.touched, builder: (column) => column);

  GeneratedColumn<bool> get recent =>
      $composableBuilder(column: $table.recent, builder: (column) => column);

  GeneratedColumn<String> get payload =>
      $composableBuilder(column: $table.payload, builder: (column) => column);
}

class $$CachedMessagesTableTableManager
    extends
        RootTableManager<
          _$ChatDatabase,
          $CachedMessagesTable,
          CachedMessage,
          $$CachedMessagesTableFilterComposer,
          $$CachedMessagesTableOrderingComposer,
          $$CachedMessagesTableAnnotationComposer,
          $$CachedMessagesTableCreateCompanionBuilder,
          $$CachedMessagesTableUpdateCompanionBuilder,
          (
            CachedMessage,
            BaseReferences<_$ChatDatabase, $CachedMessagesTable, CachedMessage>,
          ),
          CachedMessage,
          PrefetchHooks Function()
        > {
  $$CachedMessagesTableTableManager(
    _$ChatDatabase db,
    $CachedMessagesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CachedMessagesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CachedMessagesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CachedMessagesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> conversation = const Value.absent(),
                Value<int> sequence = const Value.absent(),
                Value<int?> olderSequence = const Value.absent(),
                Value<int> touched = const Value.absent(),
                Value<bool> recent = const Value.absent(),
                Value<String> payload = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CachedMessagesCompanion(
                id: id,
                conversation: conversation,
                sequence: sequence,
                olderSequence: olderSequence,
                touched: touched,
                recent: recent,
                payload: payload,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String conversation,
                required int sequence,
                Value<int?> olderSequence = const Value.absent(),
                Value<int> touched = const Value.absent(),
                Value<bool> recent = const Value.absent(),
                required String payload,
                Value<int> rowid = const Value.absent(),
              }) => CachedMessagesCompanion.insert(
                id: id,
                conversation: conversation,
                sequence: sequence,
                olderSequence: olderSequence,
                touched: touched,
                recent: recent,
                payload: payload,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CachedMessagesTable, CachedMessage>(table),
                  BaseReferences<
                    _$ChatDatabase,
                    $CachedMessagesTable,
                    CachedMessage
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CachedMessagesTableProcessedTableManager =
    ProcessedTableManager<
      _$ChatDatabase,
      $CachedMessagesTable,
      CachedMessage,
      $$CachedMessagesTableFilterComposer,
      $$CachedMessagesTableOrderingComposer,
      $$CachedMessagesTableAnnotationComposer,
      $$CachedMessagesTableCreateCompanionBuilder,
      $$CachedMessagesTableUpdateCompanionBuilder,
      (
        CachedMessage,
        BaseReferences<_$ChatDatabase, $CachedMessagesTable, CachedMessage>,
      ),
      CachedMessage,
      PrefetchHooks Function()
    >;
typedef $$CachedAvatarsTableCreateCompanionBuilder =
    CachedAvatarsCompanion Function({
      required String id,
      required Uint8List bytes,
      required DateTime savedAt,
      Value<int> rowid,
    });
typedef $$CachedAvatarsTableUpdateCompanionBuilder =
    CachedAvatarsCompanion Function({
      Value<String> id,
      Value<Uint8List> bytes,
      Value<DateTime> savedAt,
      Value<int> rowid,
    });

class $$CachedAvatarsTableFilterComposer
    extends Composer<_$ChatDatabase, $CachedAvatarsTable> {
  $$CachedAvatarsTableFilterComposer({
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

  ColumnFilters<Uint8List> get bytes => $composableBuilder(
    column: $table.bytes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get savedAt => $composableBuilder(
    column: $table.savedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$CachedAvatarsTableOrderingComposer
    extends Composer<_$ChatDatabase, $CachedAvatarsTable> {
  $$CachedAvatarsTableOrderingComposer({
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

  ColumnOrderings<Uint8List> get bytes => $composableBuilder(
    column: $table.bytes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get savedAt => $composableBuilder(
    column: $table.savedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CachedAvatarsTableAnnotationComposer
    extends Composer<_$ChatDatabase, $CachedAvatarsTable> {
  $$CachedAvatarsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<Uint8List> get bytes =>
      $composableBuilder(column: $table.bytes, builder: (column) => column);

  GeneratedColumn<DateTime> get savedAt =>
      $composableBuilder(column: $table.savedAt, builder: (column) => column);
}

class $$CachedAvatarsTableTableManager
    extends
        RootTableManager<
          _$ChatDatabase,
          $CachedAvatarsTable,
          CachedAvatar,
          $$CachedAvatarsTableFilterComposer,
          $$CachedAvatarsTableOrderingComposer,
          $$CachedAvatarsTableAnnotationComposer,
          $$CachedAvatarsTableCreateCompanionBuilder,
          $$CachedAvatarsTableUpdateCompanionBuilder,
          (
            CachedAvatar,
            BaseReferences<_$ChatDatabase, $CachedAvatarsTable, CachedAvatar>,
          ),
          CachedAvatar,
          PrefetchHooks Function()
        > {
  $$CachedAvatarsTableTableManager(_$ChatDatabase db, $CachedAvatarsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CachedAvatarsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CachedAvatarsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CachedAvatarsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<Uint8List> bytes = const Value.absent(),
                Value<DateTime> savedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CachedAvatarsCompanion(
                id: id,
                bytes: bytes,
                savedAt: savedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required Uint8List bytes,
                required DateTime savedAt,
                Value<int> rowid = const Value.absent(),
              }) => CachedAvatarsCompanion.insert(
                id: id,
                bytes: bytes,
                savedAt: savedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CachedAvatarsTable, CachedAvatar>(table),
                  BaseReferences<
                    _$ChatDatabase,
                    $CachedAvatarsTable,
                    CachedAvatar
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CachedAvatarsTableProcessedTableManager =
    ProcessedTableManager<
      _$ChatDatabase,
      $CachedAvatarsTable,
      CachedAvatar,
      $$CachedAvatarsTableFilterComposer,
      $$CachedAvatarsTableOrderingComposer,
      $$CachedAvatarsTableAnnotationComposer,
      $$CachedAvatarsTableCreateCompanionBuilder,
      $$CachedAvatarsTableUpdateCompanionBuilder,
      (
        CachedAvatar,
        BaseReferences<_$ChatDatabase, $CachedAvatarsTable, CachedAvatar>,
      ),
      CachedAvatar,
      PrefetchHooks Function()
    >;
typedef $$CachedContactsTableCreateCompanionBuilder =
    CachedContactsCompanion Function({
      required String id,
      required String payload,
      Value<int> rowid,
    });
typedef $$CachedContactsTableUpdateCompanionBuilder =
    CachedContactsCompanion Function({
      Value<String> id,
      Value<String> payload,
      Value<int> rowid,
    });

class $$CachedContactsTableFilterComposer
    extends Composer<_$ChatDatabase, $CachedContactsTable> {
  $$CachedContactsTableFilterComposer({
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

  ColumnFilters<String> get payload => $composableBuilder(
    column: $table.payload,
    builder: (column) => ColumnFilters(column),
  );
}

class $$CachedContactsTableOrderingComposer
    extends Composer<_$ChatDatabase, $CachedContactsTable> {
  $$CachedContactsTableOrderingComposer({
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

  ColumnOrderings<String> get payload => $composableBuilder(
    column: $table.payload,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CachedContactsTableAnnotationComposer
    extends Composer<_$ChatDatabase, $CachedContactsTable> {
  $$CachedContactsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get payload =>
      $composableBuilder(column: $table.payload, builder: (column) => column);
}

class $$CachedContactsTableTableManager
    extends
        RootTableManager<
          _$ChatDatabase,
          $CachedContactsTable,
          CachedContact,
          $$CachedContactsTableFilterComposer,
          $$CachedContactsTableOrderingComposer,
          $$CachedContactsTableAnnotationComposer,
          $$CachedContactsTableCreateCompanionBuilder,
          $$CachedContactsTableUpdateCompanionBuilder,
          (
            CachedContact,
            BaseReferences<_$ChatDatabase, $CachedContactsTable, CachedContact>,
          ),
          CachedContact,
          PrefetchHooks Function()
        > {
  $$CachedContactsTableTableManager(
    _$ChatDatabase db,
    $CachedContactsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CachedContactsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CachedContactsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CachedContactsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> payload = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) => CachedContactsCompanion(id: id, payload: payload, rowid: rowid),
          createCompanionCallback:
              ({
                required String id,
                required String payload,
                Value<int> rowid = const Value.absent(),
              }) => CachedContactsCompanion.insert(
                id: id,
                payload: payload,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CachedContactsTable, CachedContact>(table),
                  BaseReferences<
                    _$ChatDatabase,
                    $CachedContactsTable,
                    CachedContact
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CachedContactsTableProcessedTableManager =
    ProcessedTableManager<
      _$ChatDatabase,
      $CachedContactsTable,
      CachedContact,
      $$CachedContactsTableFilterComposer,
      $$CachedContactsTableOrderingComposer,
      $$CachedContactsTableAnnotationComposer,
      $$CachedContactsTableCreateCompanionBuilder,
      $$CachedContactsTableUpdateCompanionBuilder,
      (
        CachedContact,
        BaseReferences<_$ChatDatabase, $CachedContactsTable, CachedContact>,
      ),
      CachedContact,
      PrefetchHooks Function()
    >;
typedef $$LocalChatsTableCreateCompanionBuilder = LocalChatsCompanion Function({
  required String id,
  required String payload,
  Value<int> rowid,
});
typedef $$LocalChatsTableUpdateCompanionBuilder = LocalChatsCompanion Function({
  Value<String> id,
  Value<String> payload,
  Value<int> rowid,
});

class $$LocalChatsTableFilterComposer
    extends Composer<_$ChatDatabase, $LocalChatsTable> {
  $$LocalChatsTableFilterComposer({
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

  ColumnFilters<String> get payload => $composableBuilder(
    column: $table.payload,
    builder: (column) => ColumnFilters(column),
  );
}

class $$LocalChatsTableOrderingComposer
    extends Composer<_$ChatDatabase, $LocalChatsTable> {
  $$LocalChatsTableOrderingComposer({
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

  ColumnOrderings<String> get payload => $composableBuilder(
    column: $table.payload,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$LocalChatsTableAnnotationComposer
    extends Composer<_$ChatDatabase, $LocalChatsTable> {
  $$LocalChatsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get payload =>
      $composableBuilder(column: $table.payload, builder: (column) => column);
}

class $$LocalChatsTableTableManager
    extends
        RootTableManager<
          _$ChatDatabase,
          $LocalChatsTable,
          LocalChat,
          $$LocalChatsTableFilterComposer,
          $$LocalChatsTableOrderingComposer,
          $$LocalChatsTableAnnotationComposer,
          $$LocalChatsTableCreateCompanionBuilder,
          $$LocalChatsTableUpdateCompanionBuilder,
          (
            LocalChat,
            BaseReferences<_$ChatDatabase, $LocalChatsTable, LocalChat>,
          ),
          LocalChat,
          PrefetchHooks Function()
        > {
  $$LocalChatsTableTableManager(_$ChatDatabase db, $LocalChatsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LocalChatsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LocalChatsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LocalChatsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> payload = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) => LocalChatsCompanion(id: id, payload: payload, rowid: rowid),
          createCompanionCallback:
              ({
                required String id,
                required String payload,
                Value<int> rowid = const Value.absent(),
              }) => LocalChatsCompanion.insert(
                id: id,
                payload: payload,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$LocalChatsTable, LocalChat>(table),
                  BaseReferences<_$ChatDatabase, $LocalChatsTable, LocalChat>(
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

typedef $$LocalChatsTableProcessedTableManager =
    ProcessedTableManager<
      _$ChatDatabase,
      $LocalChatsTable,
      LocalChat,
      $$LocalChatsTableFilterComposer,
      $$LocalChatsTableOrderingComposer,
      $$LocalChatsTableAnnotationComposer,
      $$LocalChatsTableCreateCompanionBuilder,
      $$LocalChatsTableUpdateCompanionBuilder,
      (LocalChat, BaseReferences<_$ChatDatabase, $LocalChatsTable, LocalChat>),
      LocalChat,
      PrefetchHooks Function()
    >;
typedef $$OutgoingTextsTableCreateCompanionBuilder =
    OutgoingTextsCompanion Function({
      required String id,
      required String conversation,
      required String payload,
      Value<int> rowid,
    });
typedef $$OutgoingTextsTableUpdateCompanionBuilder =
    OutgoingTextsCompanion Function({
      Value<String> id,
      Value<String> conversation,
      Value<String> payload,
      Value<int> rowid,
    });

class $$OutgoingTextsTableFilterComposer
    extends Composer<_$ChatDatabase, $OutgoingTextsTable> {
  $$OutgoingTextsTableFilterComposer({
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

  ColumnFilters<String> get conversation => $composableBuilder(
    column: $table.conversation,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get payload => $composableBuilder(
    column: $table.payload,
    builder: (column) => ColumnFilters(column),
  );
}

class $$OutgoingTextsTableOrderingComposer
    extends Composer<_$ChatDatabase, $OutgoingTextsTable> {
  $$OutgoingTextsTableOrderingComposer({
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

  ColumnOrderings<String> get conversation => $composableBuilder(
    column: $table.conversation,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get payload => $composableBuilder(
    column: $table.payload,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$OutgoingTextsTableAnnotationComposer
    extends Composer<_$ChatDatabase, $OutgoingTextsTable> {
  $$OutgoingTextsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get conversation => $composableBuilder(
    column: $table.conversation,
    builder: (column) => column,
  );

  GeneratedColumn<String> get payload =>
      $composableBuilder(column: $table.payload, builder: (column) => column);
}

class $$OutgoingTextsTableTableManager
    extends
        RootTableManager<
          _$ChatDatabase,
          $OutgoingTextsTable,
          OutgoingText,
          $$OutgoingTextsTableFilterComposer,
          $$OutgoingTextsTableOrderingComposer,
          $$OutgoingTextsTableAnnotationComposer,
          $$OutgoingTextsTableCreateCompanionBuilder,
          $$OutgoingTextsTableUpdateCompanionBuilder,
          (
            OutgoingText,
            BaseReferences<_$ChatDatabase, $OutgoingTextsTable, OutgoingText>,
          ),
          OutgoingText,
          PrefetchHooks Function()
        > {
  $$OutgoingTextsTableTableManager(_$ChatDatabase db, $OutgoingTextsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$OutgoingTextsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$OutgoingTextsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$OutgoingTextsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> conversation = const Value.absent(),
                Value<String> payload = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => OutgoingTextsCompanion(
                id: id,
                conversation: conversation,
                payload: payload,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String conversation,
                required String payload,
                Value<int> rowid = const Value.absent(),
              }) => OutgoingTextsCompanion.insert(
                id: id,
                conversation: conversation,
                payload: payload,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$OutgoingTextsTable, OutgoingText>(table),
                  BaseReferences<
                    _$ChatDatabase,
                    $OutgoingTextsTable,
                    OutgoingText
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$OutgoingTextsTableProcessedTableManager =
    ProcessedTableManager<
      _$ChatDatabase,
      $OutgoingTextsTable,
      OutgoingText,
      $$OutgoingTextsTableFilterComposer,
      $$OutgoingTextsTableOrderingComposer,
      $$OutgoingTextsTableAnnotationComposer,
      $$OutgoingTextsTableCreateCompanionBuilder,
      $$OutgoingTextsTableUpdateCompanionBuilder,
      (
        OutgoingText,
        BaseReferences<_$ChatDatabase, $OutgoingTextsTable, OutgoingText>,
      ),
      OutgoingText,
      PrefetchHooks Function()
    >;

class $ChatDatabaseManager {
  final _$ChatDatabase _db;
  $ChatDatabaseManager(this._db);
  $$CachedInboxTableTableManager get cachedInbox =>
      $$CachedInboxTableTableManager(_db, _db.cachedInbox);
  $$CachedMessagesTableTableManager get cachedMessages =>
      $$CachedMessagesTableTableManager(_db, _db.cachedMessages);
  $$CachedAvatarsTableTableManager get cachedAvatars =>
      $$CachedAvatarsTableTableManager(_db, _db.cachedAvatars);
  $$CachedContactsTableTableManager get cachedContacts =>
      $$CachedContactsTableTableManager(_db, _db.cachedContacts);
  $$LocalChatsTableTableManager get localChats =>
      $$LocalChatsTableTableManager(_db, _db.localChats);
  $$OutgoingTextsTableTableManager get outgoingTexts =>
      $$OutgoingTextsTableTableManager(_db, _db.outgoingTexts);
}
