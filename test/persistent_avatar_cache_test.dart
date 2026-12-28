import 'dart:io';
import 'dart:typed_data';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:tsuishin/core/storage/avatar_cache.dart';
import 'package:tsuishin/core/storage/chat_database.dart';
import 'package:tsuishin/core/storage/local_account_database.dart' as local;
import 'package:tsuishin/features/direct_messages/cubit/inbox_cubit.dart';
import 'package:tsuishin/features/direct_messages/data/cached_direct_message_repository.dart';
import 'package:tsuishin/features/direct_messages/data/direct_message_repository.dart';
import 'package:tsuishin/features/direct_messages/models/direct_message.dart';

class _ContactSource implements DirectMessageRepository {
  bool offline = false;
  @override
  Future<List<DirectContact>> contacts(String accountId) async {
    if (offline) throw const SocketException('offline');
    return const [DirectContact('peer', 'Saved contact', null)];
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  const signed =
      'https://example.com/storage/v1/object/sign/photos/a.jpg?token=one';
  const renewed =
      'https://example.com/storage/v1/object/sign/photos/a.jpg?token=two';

  test('contacts restore while offline and refresh when available', () async {
    final source = _ContactSource();
    final cache = CachedDirectMessageRepository(
      source,
      ChatDatabase.testing(NativeDatabase.memory()),
    );
    await cache.contacts('account');
    source.offline = true;
    final inbox = InboxCubit(cache, 'account');
    await inbox.loadContacts();
    expect(inbox.state.contacts.single.name, 'Saved contact');
    expect(inbox.state.contactError, isTrue);
    await inbox.close();
    await cache.close();
  });

  test(
    'avatars persist across reopen and signed tokens share a cache key',
    () async {
      final directory = await Directory.systemTemp.createTemp('avatar-cache-');
      addTearDown(() => directory.delete(recursive: true));
      final file = File('${directory.path}/account-a.sqlite');
      var requests = 0;
      var cache = AvatarCache(
        local.AvatarDatabase.testing(NativeDatabase(file)),
        MockClient((_) async {
          requests++;
          return http.Response.bytes([1, 2, 3], 200);
        }),
      );
      final both = await Future.wait([cache.read(signed), cache.read(signed)]);
      expect(both.first, [1, 2, 3]);
      expect(requests, 1);
      await cache.close();

      cache = AvatarCache(
        local.AvatarDatabase.testing(NativeDatabase(file)),
        MockClient((_) async => throw const SocketException('offline')),
      );
      expect(await cache.read(renewed), [1, 2, 3]);
      await cache.close();

      final other = AvatarCache(
        local.AvatarDatabase.testing(
          NativeDatabase(File('${directory.path}/account-b.sqlite')),
        ),
        MockClient((_) async => throw const SocketException('offline')),
      );
      await expectLater(other.read(renewed), throwsA(isA<SocketException>()));
      await other.close();
      expect(
        avatarCacheKey('https://example.com/avatar?size=1'),
        'https://example.com/avatar?size=1',
      );
    },
  );

  test('stale avatars remain available when refresh fails', () async {
    final database = local.AvatarDatabase.testing(NativeDatabase.memory());
    await database
        .into(database.cachedAvatars)
        .insert(
          local.CachedAvatarsCompanion.insert(
            id: avatarCacheKey(signed),
            bytes: Uint8List.fromList([4, 5]),
            savedAt: DateTime.now().subtract(const Duration(days: 8)),
          ),
        );
    final cache = AvatarCache(
      database,
      MockClient((_) async => throw const SocketException('offline')),
    );
    expect(await cache.read(signed), [4, 5]);
    await cache.close();
  });

  test(
    'upgrades an existing chat database without losing inbox rows',
    () async {
      final directory = await Directory.systemTemp.createTemp(
        'chat-migration-',
      );
      addTearDown(() => directory.delete(recursive: true));
      final file = File('${directory.path}/v1.sqlite');
      final old = NativeDatabase(
        file,
        setup: (db) {
          db.execute(
            'CREATE TABLE cached_inbox (id TEXT PRIMARY KEY, payload TEXT NOT NULL)',
          );
          db.execute(
            'CREATE TABLE cached_messages (id TEXT PRIMARY KEY, conversation TEXT NOT NULL, sequence INTEGER NOT NULL, payload TEXT NOT NULL)',
          );
          db.execute("INSERT INTO cached_inbox VALUES ('thread', '{}')");
          db.execute('PRAGMA user_version = 1');
        },
      );
      final database = ChatDatabase.testing(old);
      expect(
        (await database.select(database.cachedInbox).getSingle()).id,
        'thread',
      );
      expect(await database.select(database.cachedContacts).get(), isEmpty);
      expect(await database.select(database.cachedAvatars).get(), isEmpty);
      await database.close();
    },
  );
}
