import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:tsuishin/core/storage/chat_database.dart' show CachedAvatars;

part 'local_account_database.g.dart';

class CachedLocalProfiles extends Table {
  TextColumn get id => text()();
  TextColumn get payload => text()();
  @override
  Set<Column> get primaryKey => {id};
}

class CachedAttachmentFiles extends Table {
  TextColumn get path => text()();
  BlobColumn get bytes => blob()();
  DateTimeColumn get savedAt => dateTime()();
  @override
  Set<Column> get primaryKey => {path};
}

class CachedConversations extends Table {
  TextColumn get id => text()();
  TextColumn get payload => text()();
  @override
  Set<Column> get primaryKey => {id};
}

@DriftDatabase(
  tables: [CachedLocalProfiles, CachedAttachmentFiles, CachedConversations],
)
class LocalAccountDatabase extends _$LocalAccountDatabase {
  LocalAccountDatabase(String scope)
    : super(
        driftDatabase(name: 'tsuishin_local_${Uri.encodeComponent(scope)}'),
      );
  LocalAccountDatabase.testing(super.executor);

  @override
  int get schemaVersion => 2;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onUpgrade: (migrator, from, to) async {
      if (from < 2) await migrator.createTable(cachedConversations);
    },
  );
}

@DriftDatabase(tables: [CachedAvatars])
class AvatarDatabase extends _$AvatarDatabase {
  AvatarDatabase(String scope)
    : super(
        driftDatabase(name: 'tsuishin_${Uri.encodeComponent(scope)}_avatars'),
      );
  AvatarDatabase.testing(super.executor);

  @override
  int get schemaVersion => 3;
}
