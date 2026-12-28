import 'dart:async';

import 'package:tsuishin/features/direct_messages/cubit/direct_thread_cubit.dart';
import 'package:tsuishin/features/direct_messages/cubit/inbox_cubit.dart';

import 'dart:io';
import 'dart:typed_data';

import 'package:tsuishin/core/storage/local_account_cache.dart';
import 'package:tsuishin/core/storage/local_account_database.dart';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tsuishin/features/direct_messages/data/direct_message_repository.dart';
import 'package:tsuishin/core/storage/chat_database.dart';
import 'package:tsuishin/features/direct_messages/data/cached_direct_message_repository.dart';
import 'package:tsuishin/features/direct_messages/data/demo_direct_message_repository.dart';
import 'package:tsuishin/features/direct_messages/models/direct_message.dart';

class OfflineMessages implements DirectMessageRepository {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
  @override
  Stream<void> watchChanges({String? conversationId}) => const Stream.empty();
  @override
  Future<List<DirectMessage>> messages(
    String conversationId, {
    int? before,
    int? after,
  }) => Future.error(const SocketException('offline'));
  @override
  Future<List<DirectConversation>> inbox() =>
      Future.error(const SocketException('offline'));
}

void main() {
  test('v3 cached messages retain their timeline after upgrading', () async {
    final directory = await Directory.systemTemp.createTemp('chat-v3-');
    addTearDown(() => directory.delete(recursive: true));
    final file = File('${directory.path}/chat.sqlite');
    final legacy = ChatDatabase.testing(NativeDatabase(file));
    await legacy.customStatement('DROP TABLE outgoing_texts');
    await legacy.customStatement('DROP TABLE local_chats');
    await legacy.customStatement('DROP TABLE cached_messages');
    await legacy.customStatement(
      'CREATE TABLE cached_messages (id TEXT PRIMARY KEY, conversation TEXT NOT NULL, sequence INTEGER NOT NULL, payload TEXT NOT NULL)',
    );
    for (final sequence in [5, 27, 44]) {
      final row = DirectMessage(
        'm$sequence',
        sequence,
        'peer',
        'body',
        DateTime.utc(2026),
      );
      await legacy.customStatement(
        'INSERT INTO cached_messages VALUES (?, ?, ?, ?)',
        [row.id, 'thread', sequence, row.toJson()],
      );
    }
    await legacy.customStatement('PRAGMA user_version = 3');
    await legacy.close();
    final cache = CachedDirectMessageRepository(
      OfflineMessages(),
      ChatDatabase.testing(NativeDatabase(file)),
    );
    addTearDown(cache.close);
    expect((await cache.cachedPage('thread')).map((row) => row.sequence), [
      44,
      27,
      5,
    ]);
  });

  test('distant windows persist independently of latest and page offline in both directions', () async {
    final directory = await Directory.systemTemp.createTemp('history-pages-');
    addTearDown(() => directory.delete(recursive: true));
    final file = File('${directory.path}/cache.sqlite');
    final remote = ReconnectingMessages();
    addTearDown(remote.changes.close);
    remote.rows
      ..clear()
      ..addAll(
        List.generate(
          3200,
          (i) => DirectMessage(
            'id-$i',
            i * 7 + 2,
            'peer',
            'Row $i',
            DateTime.utc(2026),
          ),
        ),
      );
    final target = remote.rows[205];
    CachedDirectMessageRepository open() => CachedDirectMessageRepository(
      remote,
      ChatDatabase.testing(NativeDatabase(file)),
    );
    final source = open();
    final cubit = DirectThreadCubit(source, 'thread');
    await cubit.start();
    expect(cubit.state.messages.first.id, 'id-3199');
    for (var i = 1; i < 34; i++) {
      await source.messages(
        'thread',
        before: remote.rows[3200 - i * 30].sequence,
      );
    }
    expect(await source.cachedMessages('thread'), hasLength(1000));
    remote.requests.clear();
    await cubit.revealSearchResult(target);
    expect(remote.requests, [
      (before: target.sequence + 1, after: null),
      (before: null, after: target.sequence),
    ]);
    expect(cubit.state.messages.first.id, 'id-235');
    expect(cubit.state.messages.last.id, 'id-176');
    await Future.wait([cubit.loadOlder(), cubit.loadNewer()]);
    expect(cubit.state.messages.length, 120);
    await cubit.refresh();
    expect(cubit.state.messages.length, 120);
    await cubit.close();
    await source.close();

    final restored = open();
    addTearDown(restored.close);
    final reader = DirectThreadCubit(restored, 'thread');
    addTearDown(reader.close);
    final gate = Completer<List<DirectMessage>>();
    remote.delayed = gate;
    final opening = reader.start(initialMessage: target);
    final cached = await reader.stream.firstWhere(
      (s) => s.historyAnchor == target.id,
    );
    expect(cached.cached, isTrue);
    expect(cached.messages.length, 60);
    remote.offline = true;
    remote.delayed = null;
    gate.completeError(const SocketException('offline'));
    await opening;
    remote.requests.clear();
    await reader.loadOlder();
    await reader.loadNewer();
    expect(remote.requests, isEmpty);
    expect(reader.state.newerError, isFalse);
    expect(reader.state.olderError, isFalse);
    expect(reader.state.messages.map((m) => m.id), [
      for (var i = 265; i >= 146; i--) 'id-$i',
    ]);
    await reader.jumpLatest();
    expect(reader.state.messages.length, 30);
    expect(reader.state.messages.first.id, 'id-3199');
    expect(reader.state.messages.last.id, 'id-3170');
  });

  test(
    'forgetting a thread clears attachment bytes and cached messages',
    () async {
      final local = LocalAccountCache(
        (_) => LocalAccountDatabase.testing(NativeDatabase.memory()),
      );
      addTearDown(() => local.closeAccount('self'));
      final remote = ReconnectingMessages();
      addTearDown(remote.changes.close);
      remote.rows.add(
        DirectMessage(
          'file',
          2,
          'self',
          '',
          DateTime.utc(2026),
          attachment: const DirectAttachment(
            objectPath: 'path',
            fileName: 'file',
            contentType: 'text/plain',
            sizeBytes: 1,
          ),
        ),
      );
      final repository = CachedDirectMessageRepository(
        remote,
        ChatDatabase.testing(NativeDatabase.memory()),
        accountId: 'self',
        localCache: local,
      );
      addTearDown(repository.close);
      await repository.messages('thread');
      await local.saveAttachment('self', 'path', Uint8List(1));
      expect(await local.attachment('self', 'path'), isNotNull);
      await repository.forgetConversation('thread');
      expect(await local.attachment('self', 'path'), isNull);
      expect(await repository.cachedMessages('thread'), isEmpty);
    },
  );

  test('empty cache stays loading until the first remote response', () async {
    final remote = ReconnectingMessages();
    final response = Completer<List<DirectMessage>>();
    remote.delayed = response;
    final cache = CachedDirectMessageRepository(
      remote,
      ChatDatabase.testing(NativeDatabase.memory()),
    );
    final cubit = DirectThreadCubit(cache, 'thread');
    cubit.start();
    await remote.started.future;
    expect(cubit.state.status, DirectThreadStatus.loading);
    expect(cubit.state.messages, isEmpty);
    final loaded = cubit.stream.firstWhere(
      (state) => state.status == DirectThreadStatus.success,
    );
    response.complete([]);
    await loaded;
    expect(cubit.state.messages, isEmpty);
    await cubit.close();
    await cache.close();
    await remote.changes.close();
  });

  test(
    'reconnect catches up multiple pages without duplicates and persists them',
    () async {
      final remote = ReconnectingMessages();
      final cache = CachedDirectMessageRepository(
        remote,
        ChatDatabase.testing(NativeDatabase.memory()),
      );
      await cache.messages('thread');
      final cubit = DirectThreadCubit(cache, 'thread');
      var ready = cubit.stream.firstWhere(
        (state) => state.status == DirectThreadStatus.success && !state.cached,
      );
      cubit.start();
      await ready;
      remote.offline = true;
      final disconnected = cubit.stream.firstWhere(
        (state) => state.status == DirectThreadStatus.error,
      );
      remote.changes.add(null);
      await disconnected;
      expect(cubit.state.messages.length, 1);
      remote.rows.addAll(
        List.generate(
          65,
          (index) => DirectMessage(
            'message-${index + 2}',
            index + 2,
            'peer',
            'Arrival ${index + 2}',
            DateTime.utc(2026),
          ),
        ),
      );
      remote.offline = false;
      final caughtUp = cubit.stream.firstWhere(
        (state) => state.messages.length == 66,
      );
      remote.changes.add(null);
      await caughtUp;
      await cubit.refresh();
      expect(
        cubit.state.messages.map((message) => message.id).toSet().length,
        66,
      );
      expect((await cache.cachedMessages('thread')).length, 66);
      await cubit.close();
      await cache.close();
      await remote.changes.close();
    },
  );

  test(
    'account switch ignores a late remote response from the old account',
    () async {
      final remote = ReconnectingMessages();
      final delayed = Completer<List<DirectMessage>>();
      remote.delayed = delayed;
      final old = CachedDirectMessageRepository(
        remote,
        ChatDatabase.testing(NativeDatabase.memory()),
      );
      final cubit = DirectThreadCubit(old, 'thread');
      cubit.start();
      await remote.started.future;
      await cubit.close();
      await old.close();
      final next = CachedDirectMessageRepository(
        ReconnectingMessages(),
        ChatDatabase.testing(NativeDatabase.memory()),
      );
      delayed.complete(remote.rows);
      await Future<void>.delayed(Duration.zero);
      expect(await next.cachedMessages('thread'), isEmpty);
      expect(await next.cachedInbox(), isEmpty);
      await next.close();
      await remote.changes.close();
    },
  );

  test('confirmed inbox and messages persist across database reopen and isolate accounts', () async {
    final directory = await Directory.systemTemp.createTemp('tsuishin-cache-');
    addTearDown(() => directory.delete(recursive: true));
    final file = File('${directory.path}/account-a.sqlite');
    final remote = DemoDirectMessageRepository('demo-account');
    var cache = CachedDirectMessageRepository(
      remote,
      ChatDatabase.testing(NativeDatabase(file)),
    );
    final id = await cache.openDirect('aya');
    await cache.send(id, 'fixture-message', 'Saved offline');
    final inbox = await cache.inbox();
    final confirmed = (await cache.messages(id)).first;
    await cache.sendReply(
      id,
      'cached-reply',
      'Saved reply',
      MessageReply(
        confirmed.id,
        confirmed.sequence,
        confirmed.senderId,
        confirmed.body,
      ),
    );
    await cache.setReaction(id, 'cached-reply', '❤️', true);
    await cache.close();
    cache = CachedDirectMessageRepository(
      OfflineMessages(),
      ChatDatabase.testing(NativeDatabase(file)),
    );
    expect(
      (await cache.cachedInbox()).map((row) => row.id),
      contains(inbox.first.id),
    );
    expect(
      (await cache.cachedMessages(id)).map((row) => row.body),
      contains('Saved offline'),
    );
    expect((await cache.cachedMessages(id)).first.reply!.id, confirmed.id);
    final reaction = (await cache.cachedMessages(id)).first.reactions.single;
    expect(reaction.emoji, '❤️');
    expect(reaction.count, 1);
    expect(reaction.selected, isTrue);

    await expectLater(cache.inbox(), throwsA(isA<SocketException>()));
    expect(await cache.cachedInbox(), isNotEmpty);
    final cubit = InboxCubit(cache, 'demo-account');
    final offline = cubit.stream.firstWhere(
      (state) =>
          state.status == InboxStatus.error && state.conversations.isNotEmpty,
    );
    cubit.start();
    final state = await offline;
    expect(state.cached, isTrue);
    await cubit.close();
    final thread = DirectThreadCubit(cache, id);
    final restored = thread.stream.firstWhere(
      (state) =>
          state.status == DirectThreadStatus.error && state.messages.isNotEmpty,
    );
    thread.start();
    expect(
      (await restored).messages.map((message) => message.body),
      contains('Saved offline'),
    );
    expect(thread.state.cached, isTrue);
    expect(thread.state.hasOlder, isFalse);
    await thread.close();
    await cache.close();
    final other = CachedDirectMessageRepository(
      remote,
      ChatDatabase.testing(NativeDatabase.memory()),
    );
    expect(await other.cachedInbox(), isEmpty);
    expect(await other.cachedMessages(id), isEmpty);
    await other.close();
  });
}

class ReconnectingMessages implements DirectMessageRepository {
  final requests = <({int? before, int? after})>[];
  final changes = StreamController<void>.broadcast();
  final started = Completer<void>();
  Completer<List<DirectMessage>>? delayed;
  bool offline = false;
  final rows = <DirectMessage>[
    DirectMessage('message-1', 1, 'peer', 'Saved', DateTime.utc(2026)),
  ];
  @override
  Stream<void> watchChanges({String? conversationId}) => changes.stream;
  @override
  Future<List<DirectMessage>> messages(
    String conversationId, {
    int? before,
    int? after,
  }) async {
    requests.add((before: before, after: after));
    if (!started.isCompleted) started.complete();
    if (delayed != null) return delayed!.future;
    if (offline) throw const SocketException('offline');
    final selected =
        rows
            .where(
              (row) =>
                  (before == null || row.sequence < before) &&
                  (after == null || row.sequence > after),
            )
            .toList()
          ..sort(
            (a, b) => after == null
                ? b.sequence.compareTo(a.sequence)
                : a.sequence.compareTo(b.sequence),
          );
    return selected.take(30).toList();
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
