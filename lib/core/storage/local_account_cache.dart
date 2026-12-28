import 'dart:convert';
import 'dart:developer' as developer;

import 'package:drift/drift.dart';
import 'package:tsuishin/features/groups/models/group_details.dart';
import 'package:tsuishin/features/profile/models/shared_attachments.dart';
import 'package:tsuishin/core/storage/local_account_database.dart';
import 'package:tsuishin/features/profile/models/profile_details.dart';
import 'package:tsuishin/features/profile/models/user_profile.dart';
import 'package:tsuishin/core/storage/avatar_cache.dart' show avatarCacheKey;
import 'package:tsuishin/features/direct_messages/models/direct_message.dart';

part 'conversation_snapshot.dart';

typedef AccountDatabaseFactory = LocalAccountDatabase Function(
  String accountId,
);

/// Stores data belonging to each signed-in account in a separate database.
final class LocalAccountCache {
  LocalAccountCache(this.databaseFor);
  final AccountDatabaseFactory databaseFor;
  final _databases = <String, LocalAccountDatabase>{};
  final _operations = <String, Future<void>>{};
  final _closedAccounts = <String>{};

  final _snapshots = <String, Map<String, ConversationSnapshot>>{};

  ConversationSnapshot? snapshot(String account, String conversation) {
    if (_closedAccounts.contains(account)) return null;
    final entries = _snapshots.putIfAbsent(account, () => {});
    final existing = entries.remove(conversation);
    final value = existing ?? ConversationSnapshot._();
    entries[conversation] = value;
    if (entries.length > 32) entries.remove(entries.keys.first);
    if (existing == null) {
      value._pending = _restore(account, conversation, value);
    }
    return value;
  }

  Future<void> _restore(
    String account,
    String id,
    ConversationSnapshot value,
  ) async {
    try {
      final row = await _withDatabase(
        account,
        (db) => (db.select(
          db.cachedConversations,
        )..where((row) => row.id.equals(id))).getSingleOrNull(),
      );
      if (row != null && identical(_snapshots[account]?[id], value)) {
        value._decode(id, row.payload);
      }
    } on Object catch (error, stack) {
      developer.log(
        'Invalid cached conversation',
        error: error,
        stackTrace: stack,
      );
    } finally {
      value._pending = null;
    }
  }

  Future<void> saveSnapshot(
    String account,
    String id,
    ConversationSnapshot value,
  ) async {
    if (value.pending case final future?) await future;
    if (!identical(_snapshots[account]?[id], value)) return;
    await _withDatabase(
      account,
      (db) => db
          .into(db.cachedConversations)
          .insertOnConflictUpdate(
            CachedConversationsCompanion.insert(
              id: id,
              payload: value._encode(),
            ),
          ),
    );
  }

  Future<void> forgetConversation(String account, String conversation) async {
    _snapshots[account]?.remove(conversation);
    await _withDatabase(
      account,
      (db) => (db.delete(
        db.cachedConversations,
      )..where((row) => row.id.equals(conversation))).go(),
    );
  }

  Future<void> retainConversations(String account, Set<String> allowed) async {
    _snapshots[account]?.removeWhere((id, _) => !allowed.contains(id));
    await _withDatabase(
      account,
      (db) => (db.delete(
        db.cachedConversations,
      )..where((row) => row.id.isNotIn(allowed))).go(),
    );
  }

  Future<T?> _withDatabase<T>(
    String accountId,
    Future<T?> Function(LocalAccountDatabase database) operation,
  ) {
    if (_closedAccounts.contains(accountId)) return Future.value();
    final previous = _operations[accountId] ?? Future<void>.value();
    final result = previous.then<T?>((_) async {
      if (_closedAccounts.contains(accountId)) return null;
      try {
        final database = _databases.putIfAbsent(
          accountId,
          () => databaseFor(accountId),
        );
        return await operation(database);
      } on Exception catch (error, stack) {
        developer.log(
          'Local account cache unavailable',
          error: error,
          stackTrace: stack,
        );
        return null;
      }
    });
    _operations[accountId] = result.then<void>(
      (_) {},
      onError: (Object error, StackTrace stack) {
        developer.log(
          'Local account cache operation failed',
          error: error,
          stackTrace: stack,
        );
      },
    );
    return result;
  }

  void openAccount(String accountId) => _closedAccounts.remove(accountId);

  Future<void> closeAccount(String accountId) {
    _closedAccounts.add(accountId);
    _snapshots.remove(accountId);
    final previous = _operations[accountId] ?? Future<void>.value();
    final closed = previous.then((_) async {
      await _databases.remove(accountId)?.close();
    });
    _operations[accountId] = closed;
    return closed;
  }

  Future<String?> _read(String accountId, String key) => _withDatabase(
    accountId,
    (database) async => (await (database.select(
      database.cachedLocalProfiles,
    )..where((row) => row.id.equals(key))).getSingleOrNull())?.payload,
  );

  Future<void> _write(String accountId, String key, String payload) async {
    await _withDatabase(accountId, (database) async {
      await database
          .into(database.cachedLocalProfiles)
          .insertOnConflictUpdate(
            CachedLocalProfilesCompanion.insert(id: key, payload: payload),
          );
    });
  }

  Future<UserProfile?> profile(String accountId) async {
    final payload = await _read(accountId, 'profile');
    if (payload == null) return null;
    try {
      return UserProfileMapper.fromJson(payload);
    } on Exception catch (error, stack) {
      developer.log('Invalid cached profile', error: error, stackTrace: stack);
      return null;
    }
  }

  Future<void> saveProfile(String accountId, UserProfile profile) =>
      _write(accountId, 'profile', profile.toJson());

  ProfileDetails _decodeDetails(Map<String, dynamic> data) => ProfileDetails(
    email: data['email'] as String?,
    birthDate: data['birthDate'] == null
        ? null
        : DateTime.parse(data['birthDate'] as String),
    bio: data['bio'] as String?,
    shareEmail: data['shareEmail'] as bool,
    shareBirthDate: data['shareBirthDate'] as bool,
    shareBio: data['shareBio'] as bool,
  );

  Map<String, Object?> _encodeDetails(ProfileDetails details) => {
    'email': details.email,
    'birthDate': details.birthDate?.toIso8601String(),
    'bio': details.bio,
    'shareEmail': details.shareEmail,
    'shareBirthDate': details.shareBirthDate,
    'shareBio': details.shareBio,
  };

  Future<ProfileDetails?> details(String accountId) async {
    final payload = await _read(accountId, 'details');
    if (payload == null) return null;
    try {
      return _decodeDetails(jsonDecode(payload) as Map<String, dynamic>);
    } on Exception catch (error, stack) {
      developer.log(
        'Invalid cached profile details',
        error: error,
        stackTrace: stack,
      );
      return null;
    }
  }

  Future<void> saveDetails(String accountId, ProfileDetails details) =>
      _write(accountId, 'details', jsonEncode(_encodeDetails(details)));

  Future<ProfileDetails?> sharedDetails(String accountId, String target) async {
    final payload = await _read(accountId, 'shared:$target');
    if (payload == null) return null;
    try {
      final data = jsonDecode(payload) as Map<String, dynamic>;
      final savedAt = DateTime.parse(data['savedAt'] as String);
      if (DateTime.now().difference(savedAt) > const Duration(minutes: 1)) {
        await removeSharedDetails(accountId, target);
        return null;
      }
      return _decodeDetails(data['details'] as Map<String, dynamic>);
    } on Exception catch (error, stack) {
      developer.log(
        'Invalid cached shared details',
        error: error,
        stackTrace: stack,
      );
      return null;
    }
  }

  Future<void> saveSharedDetails(
    String accountId,
    String target,
    ProfileDetails details,
  ) => _write(
    accountId,
    'shared:$target',
    jsonEncode({
      'savedAt': DateTime.now().toIso8601String(),
      'details': _encodeDetails(details),
    }),
  );

  Future<void> removeSharedDetails(String accountId, String target) async {
    await _withDatabase(accountId, (database) async {
      await (database.delete(
        database.cachedLocalProfiles,
      )..where((row) => row.id.equals('shared:$target'))).go();
    });
  }

  Future<Uint8List?> attachment(String accountId, String path) => _withDatabase(
    accountId,
    (database) async => (await (database.select(
      database.cachedAttachmentFiles,
    )..where((row) => row.path.equals(path))).getSingleOrNull())?.bytes,
  );

  Future<void> saveAttachment(
    String accountId,
    String path,
    Uint8List bytes,
  ) async {
    if (bytes.length > 20 * 1024 * 1024) return;
    await _withDatabase(
      accountId,
      (database) => database.transaction(() async {
        await database
            .into(database.cachedAttachmentFiles)
            .insertOnConflictUpdate(
              CachedAttachmentFilesCompanion.insert(
                path: path,
                bytes: bytes,
                savedAt: DateTime.now(),
              ),
            );
        final entries = await database
            .customSelect(
              'SELECT path, length(bytes) AS size FROM cached_attachment_files '
              'ORDER BY saved_at DESC, path',
            )
            .get();
        var total = 0;
        final expired = <String>[];
        for (final entry in entries) {
          total += entry.read<int>('size');
          if (total > 256 * 1024 * 1024) {
            expired.add(entry.read<String>('path'));
          }
        }
        if (expired.isNotEmpty) {
          await (database.delete(
            database.cachedAttachmentFiles,
          )..where((row) => row.path.isIn(expired))).go();
        }
      }),
    );
  }

  Future<void> removeAttachment(String accountId, String attachmentId) async {
    await _withDatabase(accountId, (database) async {
      await (database.delete(
        database.cachedAttachmentFiles,
      )..where((row) => row.path.like('%/$attachmentId'))).go();
    });
  }

  Future<void> removeAttachmentPath(String accountId, String path) async {
    await _withDatabase(accountId, (database) async {
      await (database.delete(
        database.cachedAttachmentFiles,
      )..where((row) => row.path.equals(path))).go();
    });
  }
}
