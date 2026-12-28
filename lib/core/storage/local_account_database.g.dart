// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'local_account_database.dart';

// ignore_for_file: type=lint
class $CachedLocalProfilesTable extends CachedLocalProfiles
    with TableInfo<$CachedLocalProfilesTable, CachedLocalProfile> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CachedLocalProfilesTable(this.attachedDatabase, [this._alias]);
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
  static const String $name = 'cached_local_profiles';
  @override
  VerificationContext validateIntegrity(
    Insertable<CachedLocalProfile> instance, {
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
  CachedLocalProfile map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CachedLocalProfile(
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
  $CachedLocalProfilesTable createAlias(String alias) {
    return $CachedLocalProfilesTable(attachedDatabase, alias);
  }
}

class CachedLocalProfile extends DataClass
    implements Insertable<CachedLocalProfile> {
  final String id;
  final String payload;
  const CachedLocalProfile({required this.id, required this.payload});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['payload'] = Variable<String>(payload);
    return map;
  }

  CachedLocalProfilesCompanion toCompanion(bool nullToAbsent) {
    return CachedLocalProfilesCompanion(id: Value(id), payload: Value(payload));
  }

  factory CachedLocalProfile.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CachedLocalProfile(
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

  CachedLocalProfile copyWith({String? id, String? payload}) =>
      CachedLocalProfile(id: id ?? this.id, payload: payload ?? this.payload);
  CachedLocalProfile copyWithCompanion(CachedLocalProfilesCompanion data) {
    return CachedLocalProfile(
      id: data.id.present ? data.id.value : this.id,
      payload: data.payload.present ? data.payload.value : this.payload,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CachedLocalProfile(')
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
      (other is CachedLocalProfile &&
          other.id == this.id &&
          other.payload == this.payload);
}

class CachedLocalProfilesCompanion extends UpdateCompanion<CachedLocalProfile> {
  final Value<String> id;
  final Value<String> payload;
  final Value<int> rowid;
  const CachedLocalProfilesCompanion({
    this.id = const Value.absent(),
    this.payload = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CachedLocalProfilesCompanion.insert({
    required String id,
    required String payload,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       payload = Value(payload);
  static Insertable<CachedLocalProfile> custom({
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

  CachedLocalProfilesCompanion copyWith({
    Value<String>? id,
    Value<String>? payload,
    Value<int>? rowid,
  }) {
    return CachedLocalProfilesCompanion(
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
    return (StringBuffer('CachedLocalProfilesCompanion(')
          ..write('id: $id, ')
          ..write('payload: $payload, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CachedAttachmentFilesTable extends CachedAttachmentFiles
    with TableInfo<$CachedAttachmentFilesTable, CachedAttachmentFile> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CachedAttachmentFilesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _pathMeta = const VerificationMeta('path');
  @override
  late final GeneratedColumn<String> path = GeneratedColumn<String>(
    'path',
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
  List<GeneratedColumn> get $columns => [path, bytes, savedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'cached_attachment_files';
  @override
  VerificationContext validateIntegrity(
    Insertable<CachedAttachmentFile> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('path')) {
      context.handle(
        _pathMeta,
        path.isAcceptableOrUnknown(data['path']!, _pathMeta),
      );
    } else if (isInserting) {
      context.missing(_pathMeta);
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
  Set<GeneratedColumn> get $primaryKey => {path};
  @override
  CachedAttachmentFile map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CachedAttachmentFile(
      path: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}path'],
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
  $CachedAttachmentFilesTable createAlias(String alias) {
    return $CachedAttachmentFilesTable(attachedDatabase, alias);
  }
}

class CachedAttachmentFile extends DataClass
    implements Insertable<CachedAttachmentFile> {
  final String path;
  final Uint8List bytes;
  final DateTime savedAt;
  const CachedAttachmentFile({
    required this.path,
    required this.bytes,
    required this.savedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['path'] = Variable<String>(path);
    map['bytes'] = Variable<Uint8List>(bytes);
    map['saved_at'] = Variable<DateTime>(savedAt);
    return map;
  }

  CachedAttachmentFilesCompanion toCompanion(bool nullToAbsent) {
    return CachedAttachmentFilesCompanion(
      path: Value(path),
      bytes: Value(bytes),
      savedAt: Value(savedAt),
    );
  }

  factory CachedAttachmentFile.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CachedAttachmentFile(
      path: serializer.fromJson<String>(json['path']),
      bytes: serializer.fromJson<Uint8List>(json['bytes']),
      savedAt: serializer.fromJson<DateTime>(json['savedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'path': serializer.toJson<String>(path),
      'bytes': serializer.toJson<Uint8List>(bytes),
      'savedAt': serializer.toJson<DateTime>(savedAt),
    };
  }

  CachedAttachmentFile copyWith({
    String? path,
    Uint8List? bytes,
    DateTime? savedAt,
  }) => CachedAttachmentFile(
    path: path ?? this.path,
    bytes: bytes ?? this.bytes,
    savedAt: savedAt ?? this.savedAt,
  );
  CachedAttachmentFile copyWithCompanion(CachedAttachmentFilesCompanion data) {
    return CachedAttachmentFile(
      path: data.path.present ? data.path.value : this.path,
      bytes: data.bytes.present ? data.bytes.value : this.bytes,
      savedAt: data.savedAt.present ? data.savedAt.value : this.savedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CachedAttachmentFile(')
          ..write('path: $path, ')
          ..write('bytes: $bytes, ')
          ..write('savedAt: $savedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(path, $driftBlobEquality.hash(bytes), savedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CachedAttachmentFile &&
          other.path == this.path &&
          $driftBlobEquality.equals(other.bytes, this.bytes) &&
          other.savedAt == this.savedAt);
}

class CachedAttachmentFilesCompanion
    extends UpdateCompanion<CachedAttachmentFile> {
  final Value<String> path;
  final Value<Uint8List> bytes;
  final Value<DateTime> savedAt;
  final Value<int> rowid;
  const CachedAttachmentFilesCompanion({
    this.path = const Value.absent(),
    this.bytes = const Value.absent(),
    this.savedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CachedAttachmentFilesCompanion.insert({
    required String path,
    required Uint8List bytes,
    required DateTime savedAt,
    this.rowid = const Value.absent(),
  }) : path = Value(path),
       bytes = Value(bytes),
       savedAt = Value(savedAt);
  static Insertable<CachedAttachmentFile> custom({
    Expression<String>? path,
    Expression<Uint8List>? bytes,
    Expression<DateTime>? savedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (path != null) 'path': path,
      if (bytes != null) 'bytes': bytes,
      if (savedAt != null) 'saved_at': savedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CachedAttachmentFilesCompanion copyWith({
    Value<String>? path,
    Value<Uint8List>? bytes,
    Value<DateTime>? savedAt,
    Value<int>? rowid,
  }) {
    return CachedAttachmentFilesCompanion(
      path: path ?? this.path,
      bytes: bytes ?? this.bytes,
      savedAt: savedAt ?? this.savedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (path.present) {
      map['path'] = Variable<String>(path.value);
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
    return (StringBuffer('CachedAttachmentFilesCompanion(')
          ..write('path: $path, ')
          ..write('bytes: $bytes, ')
          ..write('savedAt: $savedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CachedConversationsTable extends CachedConversations
    with TableInfo<$CachedConversationsTable, CachedConversation> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CachedConversationsTable(this.attachedDatabase, [this._alias]);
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
  static const String $name = 'cached_conversations';
  @override
  VerificationContext validateIntegrity(
    Insertable<CachedConversation> instance, {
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
  CachedConversation map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CachedConversation(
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
  $CachedConversationsTable createAlias(String alias) {
    return $CachedConversationsTable(attachedDatabase, alias);
  }
}

class CachedConversation extends DataClass
    implements Insertable<CachedConversation> {
  final String id;
  final String payload;
  const CachedConversation({required this.id, required this.payload});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['payload'] = Variable<String>(payload);
    return map;
  }

  CachedConversationsCompanion toCompanion(bool nullToAbsent) {
    return CachedConversationsCompanion(id: Value(id), payload: Value(payload));
  }

  factory CachedConversation.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CachedConversation(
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

  CachedConversation copyWith({String? id, String? payload}) =>
      CachedConversation(id: id ?? this.id, payload: payload ?? this.payload);
  CachedConversation copyWithCompanion(CachedConversationsCompanion data) {
    return CachedConversation(
      id: data.id.present ? data.id.value : this.id,
      payload: data.payload.present ? data.payload.value : this.payload,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CachedConversation(')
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
      (other is CachedConversation &&
          other.id == this.id &&
          other.payload == this.payload);
}

class CachedConversationsCompanion extends UpdateCompanion<CachedConversation> {
  final Value<String> id;
  final Value<String> payload;
  final Value<int> rowid;
  const CachedConversationsCompanion({
    this.id = const Value.absent(),
    this.payload = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CachedConversationsCompanion.insert({
    required String id,
    required String payload,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       payload = Value(payload);
  static Insertable<CachedConversation> custom({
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

  CachedConversationsCompanion copyWith({
    Value<String>? id,
    Value<String>? payload,
    Value<int>? rowid,
  }) {
    return CachedConversationsCompanion(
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
    return (StringBuffer('CachedConversationsCompanion(')
          ..write('id: $id, ')
          ..write('payload: $payload, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$LocalAccountDatabase extends GeneratedDatabase {
  _$LocalAccountDatabase(QueryExecutor e) : super(e);
  $LocalAccountDatabaseManager get managers =>
      $LocalAccountDatabaseManager(this);
  late final $CachedLocalProfilesTable cachedLocalProfiles =
      $CachedLocalProfilesTable(this);
  late final $CachedAttachmentFilesTable cachedAttachmentFiles =
      $CachedAttachmentFilesTable(this);
  late final $CachedConversationsTable cachedConversations =
      $CachedConversationsTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    cachedLocalProfiles,
    cachedAttachmentFiles,
    cachedConversations,
  ];
}

typedef $$CachedLocalProfilesTableCreateCompanionBuilder =
    CachedLocalProfilesCompanion Function({
      required String id,
      required String payload,
      Value<int> rowid,
    });
typedef $$CachedLocalProfilesTableUpdateCompanionBuilder =
    CachedLocalProfilesCompanion Function({
      Value<String> id,
      Value<String> payload,
      Value<int> rowid,
    });

class $$CachedLocalProfilesTableFilterComposer
    extends Composer<_$LocalAccountDatabase, $CachedLocalProfilesTable> {
  $$CachedLocalProfilesTableFilterComposer({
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

class $$CachedLocalProfilesTableOrderingComposer
    extends Composer<_$LocalAccountDatabase, $CachedLocalProfilesTable> {
  $$CachedLocalProfilesTableOrderingComposer({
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

class $$CachedLocalProfilesTableAnnotationComposer
    extends Composer<_$LocalAccountDatabase, $CachedLocalProfilesTable> {
  $$CachedLocalProfilesTableAnnotationComposer({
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

class $$CachedLocalProfilesTableTableManager
    extends
        RootTableManager<
          _$LocalAccountDatabase,
          $CachedLocalProfilesTable,
          CachedLocalProfile,
          $$CachedLocalProfilesTableFilterComposer,
          $$CachedLocalProfilesTableOrderingComposer,
          $$CachedLocalProfilesTableAnnotationComposer,
          $$CachedLocalProfilesTableCreateCompanionBuilder,
          $$CachedLocalProfilesTableUpdateCompanionBuilder,
          (
            CachedLocalProfile,
            BaseReferences<
              _$LocalAccountDatabase,
              $CachedLocalProfilesTable,
              CachedLocalProfile
            >,
          ),
          CachedLocalProfile,
          PrefetchHooks Function()
        > {
  $$CachedLocalProfilesTableTableManager(
    _$LocalAccountDatabase db,
    $CachedLocalProfilesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CachedLocalProfilesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CachedLocalProfilesTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$CachedLocalProfilesTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> payload = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CachedLocalProfilesCompanion(
                id: id,
                payload: payload,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String payload,
                Value<int> rowid = const Value.absent(),
              }) => CachedLocalProfilesCompanion.insert(
                id: id,
                payload: payload,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CachedLocalProfilesTable, CachedLocalProfile>(
                    table,
                  ),
                  BaseReferences<
                    _$LocalAccountDatabase,
                    $CachedLocalProfilesTable,
                    CachedLocalProfile
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CachedLocalProfilesTableProcessedTableManager =
    ProcessedTableManager<
      _$LocalAccountDatabase,
      $CachedLocalProfilesTable,
      CachedLocalProfile,
      $$CachedLocalProfilesTableFilterComposer,
      $$CachedLocalProfilesTableOrderingComposer,
      $$CachedLocalProfilesTableAnnotationComposer,
      $$CachedLocalProfilesTableCreateCompanionBuilder,
      $$CachedLocalProfilesTableUpdateCompanionBuilder,
      (
        CachedLocalProfile,
        BaseReferences<
          _$LocalAccountDatabase,
          $CachedLocalProfilesTable,
          CachedLocalProfile
        >,
      ),
      CachedLocalProfile,
      PrefetchHooks Function()
    >;
typedef $$CachedAttachmentFilesTableCreateCompanionBuilder =
    CachedAttachmentFilesCompanion Function({
      required String path,
      required Uint8List bytes,
      required DateTime savedAt,
      Value<int> rowid,
    });
typedef $$CachedAttachmentFilesTableUpdateCompanionBuilder =
    CachedAttachmentFilesCompanion Function({
      Value<String> path,
      Value<Uint8List> bytes,
      Value<DateTime> savedAt,
      Value<int> rowid,
    });

class $$CachedAttachmentFilesTableFilterComposer
    extends Composer<_$LocalAccountDatabase, $CachedAttachmentFilesTable> {
  $$CachedAttachmentFilesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get path => $composableBuilder(
    column: $table.path,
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

class $$CachedAttachmentFilesTableOrderingComposer
    extends Composer<_$LocalAccountDatabase, $CachedAttachmentFilesTable> {
  $$CachedAttachmentFilesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get path => $composableBuilder(
    column: $table.path,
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

class $$CachedAttachmentFilesTableAnnotationComposer
    extends Composer<_$LocalAccountDatabase, $CachedAttachmentFilesTable> {
  $$CachedAttachmentFilesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get path =>
      $composableBuilder(column: $table.path, builder: (column) => column);

  GeneratedColumn<Uint8List> get bytes =>
      $composableBuilder(column: $table.bytes, builder: (column) => column);

  GeneratedColumn<DateTime> get savedAt =>
      $composableBuilder(column: $table.savedAt, builder: (column) => column);
}

class $$CachedAttachmentFilesTableTableManager
    extends
        RootTableManager<
          _$LocalAccountDatabase,
          $CachedAttachmentFilesTable,
          CachedAttachmentFile,
          $$CachedAttachmentFilesTableFilterComposer,
          $$CachedAttachmentFilesTableOrderingComposer,
          $$CachedAttachmentFilesTableAnnotationComposer,
          $$CachedAttachmentFilesTableCreateCompanionBuilder,
          $$CachedAttachmentFilesTableUpdateCompanionBuilder,
          (
            CachedAttachmentFile,
            BaseReferences<
              _$LocalAccountDatabase,
              $CachedAttachmentFilesTable,
              CachedAttachmentFile
            >,
          ),
          CachedAttachmentFile,
          PrefetchHooks Function()
        > {
  $$CachedAttachmentFilesTableTableManager(
    _$LocalAccountDatabase db,
    $CachedAttachmentFilesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CachedAttachmentFilesTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer: () =>
              $$CachedAttachmentFilesTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$CachedAttachmentFilesTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> path = const Value.absent(),
                Value<Uint8List> bytes = const Value.absent(),
                Value<DateTime> savedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CachedAttachmentFilesCompanion(
                path: path,
                bytes: bytes,
                savedAt: savedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String path,
                required Uint8List bytes,
                required DateTime savedAt,
                Value<int> rowid = const Value.absent(),
              }) => CachedAttachmentFilesCompanion.insert(
                path: path,
                bytes: bytes,
                savedAt: savedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<
                    $CachedAttachmentFilesTable,
                    CachedAttachmentFile
                  >(table),
                  BaseReferences<
                    _$LocalAccountDatabase,
                    $CachedAttachmentFilesTable,
                    CachedAttachmentFile
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CachedAttachmentFilesTableProcessedTableManager =
    ProcessedTableManager<
      _$LocalAccountDatabase,
      $CachedAttachmentFilesTable,
      CachedAttachmentFile,
      $$CachedAttachmentFilesTableFilterComposer,
      $$CachedAttachmentFilesTableOrderingComposer,
      $$CachedAttachmentFilesTableAnnotationComposer,
      $$CachedAttachmentFilesTableCreateCompanionBuilder,
      $$CachedAttachmentFilesTableUpdateCompanionBuilder,
      (
        CachedAttachmentFile,
        BaseReferences<
          _$LocalAccountDatabase,
          $CachedAttachmentFilesTable,
          CachedAttachmentFile
        >,
      ),
      CachedAttachmentFile,
      PrefetchHooks Function()
    >;
typedef $$CachedConversationsTableCreateCompanionBuilder =
    CachedConversationsCompanion Function({
      required String id,
      required String payload,
      Value<int> rowid,
    });
typedef $$CachedConversationsTableUpdateCompanionBuilder =
    CachedConversationsCompanion Function({
      Value<String> id,
      Value<String> payload,
      Value<int> rowid,
    });

class $$CachedConversationsTableFilterComposer
    extends Composer<_$LocalAccountDatabase, $CachedConversationsTable> {
  $$CachedConversationsTableFilterComposer({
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

class $$CachedConversationsTableOrderingComposer
    extends Composer<_$LocalAccountDatabase, $CachedConversationsTable> {
  $$CachedConversationsTableOrderingComposer({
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

class $$CachedConversationsTableAnnotationComposer
    extends Composer<_$LocalAccountDatabase, $CachedConversationsTable> {
  $$CachedConversationsTableAnnotationComposer({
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

class $$CachedConversationsTableTableManager
    extends
        RootTableManager<
          _$LocalAccountDatabase,
          $CachedConversationsTable,
          CachedConversation,
          $$CachedConversationsTableFilterComposer,
          $$CachedConversationsTableOrderingComposer,
          $$CachedConversationsTableAnnotationComposer,
          $$CachedConversationsTableCreateCompanionBuilder,
          $$CachedConversationsTableUpdateCompanionBuilder,
          (
            CachedConversation,
            BaseReferences<
              _$LocalAccountDatabase,
              $CachedConversationsTable,
              CachedConversation
            >,
          ),
          CachedConversation,
          PrefetchHooks Function()
        > {
  $$CachedConversationsTableTableManager(
    _$LocalAccountDatabase db,
    $CachedConversationsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CachedConversationsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CachedConversationsTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$CachedConversationsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> payload = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CachedConversationsCompanion(
                id: id,
                payload: payload,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String payload,
                Value<int> rowid = const Value.absent(),
              }) => CachedConversationsCompanion.insert(
                id: id,
                payload: payload,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CachedConversationsTable, CachedConversation>(
                    table,
                  ),
                  BaseReferences<
                    _$LocalAccountDatabase,
                    $CachedConversationsTable,
                    CachedConversation
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CachedConversationsTableProcessedTableManager =
    ProcessedTableManager<
      _$LocalAccountDatabase,
      $CachedConversationsTable,
      CachedConversation,
      $$CachedConversationsTableFilterComposer,
      $$CachedConversationsTableOrderingComposer,
      $$CachedConversationsTableAnnotationComposer,
      $$CachedConversationsTableCreateCompanionBuilder,
      $$CachedConversationsTableUpdateCompanionBuilder,
      (
        CachedConversation,
        BaseReferences<
          _$LocalAccountDatabase,
          $CachedConversationsTable,
          CachedConversation
        >,
      ),
      CachedConversation,
      PrefetchHooks Function()
    >;

class $LocalAccountDatabaseManager {
  final _$LocalAccountDatabase _db;
  $LocalAccountDatabaseManager(this._db);
  $$CachedLocalProfilesTableTableManager get cachedLocalProfiles =>
      $$CachedLocalProfilesTableTableManager(_db, _db.cachedLocalProfiles);
  $$CachedAttachmentFilesTableTableManager get cachedAttachmentFiles =>
      $$CachedAttachmentFilesTableTableManager(_db, _db.cachedAttachmentFiles);
  $$CachedConversationsTableTableManager get cachedConversations =>
      $$CachedConversationsTableTableManager(_db, _db.cachedConversations);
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

abstract class _$AvatarDatabase extends GeneratedDatabase {
  _$AvatarDatabase(QueryExecutor e) : super(e);
  $AvatarDatabaseManager get managers => $AvatarDatabaseManager(this);
  late final $CachedAvatarsTable cachedAvatars = $CachedAvatarsTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [cachedAvatars];
}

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
    extends Composer<_$AvatarDatabase, $CachedAvatarsTable> {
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
    extends Composer<_$AvatarDatabase, $CachedAvatarsTable> {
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
    extends Composer<_$AvatarDatabase, $CachedAvatarsTable> {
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
          _$AvatarDatabase,
          $CachedAvatarsTable,
          CachedAvatar,
          $$CachedAvatarsTableFilterComposer,
          $$CachedAvatarsTableOrderingComposer,
          $$CachedAvatarsTableAnnotationComposer,
          $$CachedAvatarsTableCreateCompanionBuilder,
          $$CachedAvatarsTableUpdateCompanionBuilder,
          (
            CachedAvatar,
            BaseReferences<_$AvatarDatabase, $CachedAvatarsTable, CachedAvatar>,
          ),
          CachedAvatar,
          PrefetchHooks Function()
        > {
  $$CachedAvatarsTableTableManager(
    _$AvatarDatabase db,
    $CachedAvatarsTable table,
  ) : super(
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
                    _$AvatarDatabase,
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
      _$AvatarDatabase,
      $CachedAvatarsTable,
      CachedAvatar,
      $$CachedAvatarsTableFilterComposer,
      $$CachedAvatarsTableOrderingComposer,
      $$CachedAvatarsTableAnnotationComposer,
      $$CachedAvatarsTableCreateCompanionBuilder,
      $$CachedAvatarsTableUpdateCompanionBuilder,
      (
        CachedAvatar,
        BaseReferences<_$AvatarDatabase, $CachedAvatarsTable, CachedAvatar>,
      ),
      CachedAvatar,
      PrefetchHooks Function()
    >;

class $AvatarDatabaseManager {
  final _$AvatarDatabase _db;
  $AvatarDatabaseManager(this._db);
  $$CachedAvatarsTableTableManager get cachedAvatars =>
      $$CachedAvatarsTableTableManager(_db, _db.cachedAvatars);
}
