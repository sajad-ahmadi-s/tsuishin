import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

part 'chat_database.g.dart';

class CachedInbox extends Table {
  TextColumn get id => text()();
  TextColumn get payload => text()();
  @override
  Set<Column> get primaryKey => {id};
}

@TableIndex.sql(
  'CREATE INDEX cached_message_sequence ON cached_messages (conversation, sequence)',
)
class CachedMessages extends Table {
  TextColumn get id => text()();
  TextColumn get conversation => text()();
  IntColumn get sequence => integer()();
  // Sequences are global. Only a server page proves two rows are neighbors.
  IntColumn get olderSequence => integer().nullable()();
  IntColumn get touched => integer().withDefault(const Constant(0))();
  BoolColumn get recent => boolean().withDefault(const Constant(false))();
  TextColumn get payload => text()();
  @override
  Set<Column> get primaryKey => {id};
}

class CachedAvatars extends Table {
  TextColumn get id => text()();
  BlobColumn get bytes => blob()();
  DateTimeColumn get savedAt => dateTime()();
  @override
  Set<Column> get primaryKey => {id};
}

class CachedContacts extends Table {
  TextColumn get id => text()();
  TextColumn get payload => text()();
  @override
  Set<Column> get primaryKey => {id};
}

class LocalChats extends Table {
  TextColumn get id => text()();
  TextColumn get payload => text()();
  @override
  Set<Column> get primaryKey => {id};
}

class OutgoingTexts extends Table {
  TextColumn get id => text()();
  TextColumn get conversation => text()();
  TextColumn get payload => text()();
  @override
  Set<Column> get primaryKey => {id};
}

@DriftDatabase(
  tables: [
    CachedInbox,
    CachedMessages,
    CachedAvatars,
    CachedContacts,
    LocalChats,
    OutgoingTexts,
  ],
)
class ChatDatabase extends _$ChatDatabase {
  ChatDatabase(String scope)
    : super(driftDatabase(name: 'tsuishin_${Uri.encodeComponent(scope)}'));
  ChatDatabase.testing(super.executor);

  @override
  int get schemaVersion => 6;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onUpgrade: (migrator, from, to) async {
      if (from < 6) await migrator.createTable(outgoingTexts);
      if (from < 5) await migrator.createTable(localChats);
      if (from < 2) await migrator.createTable(cachedAvatars);
      if (from < 3) await migrator.createTable(cachedContacts);
      if (from < 4) {
        await migrator.addColumn(cachedMessages, cachedMessages.olderSequence);
        await migrator.addColumn(cachedMessages, cachedMessages.touched);
        await migrator.addColumn(cachedMessages, cachedMessages.recent);
        // Earlier versions only saved a single timeline per conversation.
        await customStatement("""
          UPDATE cached_messages AS m SET recent = 1, older_sequence = (
            SELECT max(o.sequence) FROM cached_messages AS o
            WHERE o.conversation = m.conversation AND o.sequence < m.sequence
          )
        """);
      }
    },
  );
}
