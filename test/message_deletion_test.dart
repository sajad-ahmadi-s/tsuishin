import 'dart:async';
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tsuishin/core/storage/chat_database.dart';
import 'package:tsuishin/features/direct_messages/cubit/direct_thread_cubit.dart';
import 'package:tsuishin/features/direct_messages/data/cached_direct_message_repository.dart';
import 'package:tsuishin/features/direct_messages/data/demo_direct_message_repository.dart';
import 'package:tsuishin/features/direct_messages/data/direct_message_repository.dart';
import 'package:tsuishin/features/direct_messages/logic/direct_message_order.dart';
import 'package:tsuishin/features/direct_messages/logic/message_deletion.dart';
import 'package:tsuishin/features/direct_messages/models/direct_message.dart';

class DeletionFixture
    implements DirectMessageRepository, DirectDeletionRepository {
  final demo = DemoDirectMessageRepository('me');
  bool fail = false;
  bool offline = false;
  Completer<List<DirectMessage>>? pageGate;
  @override
  Future<List<DirectMessage>> messages(
    String conversationId, {
    int? before,
    int? after,
  }) async {
    if (offline) throw Exception('offline');
    final gate = pageGate;
    pageGate = null;
    if (gate != null) return gate.future;
    return demo.messages(conversationId, before: before, after: after);
  }

  @override
  Future<List<String>> deletedMessageIds(String conversationId) async {
    if (offline) throw Exception('offline');
    return demo.deletedMessageIds(conversationId);
  }

  @override
  Future<void> deleteMessage(String conversationId, String messageId) async {
    if (fail) throw Exception('temporary failure');
    await demo.deleteMessage(conversationId, messageId);
  }

  @override
  Stream<void> watchChanges({String? conversationId}) => const Stream.empty();
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  test(
    'deletion clears content and quote snapshots without changing cursors',
    () {
      final time = DateTime.utc(2026);
      final target = DirectMessage(
        'original',
        1,
        'me',
        'Private text',
        time,
        reactions: const [MessageReaction('original', '👍', 1, true)],
      );
      final reply = DirectMessage(
        'reply',
        2,
        'peer',
        'Reply',
        time,
        reply: const MessageReply('original', 1, 'me', 'Private text'),
      );
      final deleted = withDeletedMessages([reply, target], ['original']);
      expect(deleted.last.body, isEmpty);
      expect(deleted.last.deleted, isTrue);
      expect(deleted.last.reactions, isEmpty);
      expect(deleted.last.sequence, target.sequence);
      expect(deleted.last.sentAt, time);
      expect(deleted.first.reply!.body, isEmpty);
      expect(deleted.first.reply!.deleted, isTrue);
      expect(deleted.first.reply!.id, target.id);
      final merged = mergeMessages(deleted, [target, reply]);
      expect(merged.last.body, isEmpty);
      expect(merged.first.reply!.body, isEmpty);
      expect(
        DirectMessageMapper.fromJson(merged.last.toJson()).deleted,
        isTrue,
      );
    },
  );

  test(
    'owner deletion is idempotent and rejects deleting peer messages',
    () async {
      final repository = DemoDirectMessageRepository('me');
      final original = await repository.send(
        'demo-thread',
        'own',
        'Private text',
      );
      await repository.sendReply(
        'demo-thread',
        'reply',
        'Reply',
        MessageReply(
          original.id,
          original.sequence,
          original.senderId,
          original.body,
        ),
      );
      await repository.setReaction('demo-thread', 'own', '👍', true);
      await repository.deleteMessage('demo-thread', 'own');
      await repository.deleteMessage('demo-thread', 'own');
      final rows = await repository.messages('demo-thread');
      expect(rows.first.reply!.deleted, isTrue);
      expect(rows.first.reply!.body, isEmpty);
      expect(rows[1].deleted, isTrue);
      expect(rows[1].reactions, isEmpty);
      await expectLater(
        repository.deleteMessage('demo-thread', 'welcome'),
        throwsA(isA<MessageDeletionUnavailableException>()),
      );
      await expectLater(
        repository.setReaction('demo-thread', 'own', '👍', true),
        throwsA(isA<ReactionUnavailableException>()),
      );
      await expectLater(
        repository.sendReply(
          'demo-thread',
          'new-reply',
          'Reply',
          MessageReply(
            original.id,
            original.sequence,
            original.senderId,
            original.body,
          ),
        ),
        throwsA(isA<ReplyUnavailableException>()),
      );
    },
  );

  test(
    'individual failed deletion retries and clears an active reply',
    () async {
      final source = DeletionFixture();
      final message = await source.demo.send(
        'demo-thread',
        'own',
        'Private text',
      );
      final cubit = DirectThreadCubit(source, 'demo-thread');
      addTearDown(cubit.close);
      await cubit.refresh();
      cubit.selectReply(message);
      source.fail = true;
      await cubit.deleteMessage('own');
      expect(cubit.state.failedDeletionIds, ['own']);
      expect(cubit.state.messages.first.deleted, isFalse);
      source.fail = false;
      await cubit.deleteMessage('own');
      expect(cubit.state.failedDeletionIds, isEmpty);
      expect(cubit.state.deletingMessageIds, isEmpty);
      expect(cubit.state.replyTarget, isNull);
      expect(cubit.state.messages.first.deleted, isTrue);
      cubit.selectReply(cubit.state.messages.first);
      expect(cubit.state.replyTarget, isNull);
    },
  );

  test('deleting an old cached message preserves a newer inbox preview', () async {
    final source = DemoDirectMessageRepository('me');
    final cache = CachedDirectMessageRepository(
      source,
      ChatDatabase.testing(NativeDatabase.memory()),
    );
    addTearDown(cache.close);
    await cache.send('demo-thread', 'old', 'Old cached message');
    await Future<void>.delayed(const Duration(milliseconds: 1));
    // The inbox has observed a newer message that this thread has not fetched.
    await source.send('demo-thread', 'new', 'New inbox preview');
    await cache.inbox();
    await cache.deleteMessage('demo-thread', 'old');
    expect((await cache.cachedInbox()).single.preview, 'New inbox preview');
  });

  test(
    'deleted content and redacted quotes remain deleted after database reopen',
    () async {
      final directory = await Directory.systemTemp.createTemp(
        'tsuishin-deletion-',
      );
      addTearDown(() => directory.delete(recursive: true));
      final file = File('${directory.path}/account.sqlite');
      final source = DemoDirectMessageRepository('me');
      var cache = CachedDirectMessageRepository(
        source,
        ChatDatabase.testing(NativeDatabase(file)),
      );
      final original = await cache.send(
        'demo-thread',
        'original',
        'Private text',
      );
      await cache.sendReply(
        'demo-thread',
        'reply',
        'A reply',
        MessageReply(
          original.id,
          original.sequence,
          original.senderId,
          original.body,
        ),
      );
      await cache.send('demo-thread', 'latest', 'Latest private text');
      await cache.inbox();
      await cache.deleteMessage('demo-thread', 'original');
      await cache.deleteMessage('demo-thread', 'latest');
      expect((await cache.cachedInbox()).single.preview, isEmpty);
      await cache.close();
      cache = CachedDirectMessageRepository(
        DeletionFixture()..offline = true,
        ChatDatabase.testing(NativeDatabase(file)),
      );
      final rows = await cache.cachedMessages('demo-thread');
      expect(rows.where((message) => message.deleted).length, 2);
      final reply = rows.singleWhere((message) => message.id == 'reply').reply!;
      expect(reply.deleted, isTrue);
      expect(reply.body, isEmpty);
      expect(reply.id, 'original');
      expect(rows.every((message) => message.body != 'Private text'), isTrue);
      expect((await cache.cachedInbox()).single.preview, isEmpty);
      await cache.close();
    },
  );

  test('reconnect finds older deletions and stale pages cannot restore cached text', () async {
    final source = DeletionFixture();
    await source.demo.send('demo-thread', 'own', 'Private text');
    final database = ChatDatabase.testing(NativeDatabase.memory());
    final cache = CachedDirectMessageRepository(source, database);
    addTearDown(cache.close);
    final original = await cache.messages('demo-thread');
    final stale = Completer<List<DirectMessage>>();
    source.pageGate = stale;
    final oldRead = cache.messages('demo-thread');
    await cache.deleteMessage('demo-thread', 'own');
    stale.complete(original);
    await oldRead;
    expect((await cache.cachedMessages('demo-thread')).first.body, isEmpty);
    final cubit = DirectThreadCubit(cache, 'demo-thread');
    source.offline = true;
    cubit.start();
    await cubit.stream.firstWhere(
      (state) => state.status == DirectThreadStatus.error,
    );
    expect(cubit.state.messages.first.deleted, isTrue);
    await cubit.close();
    source.offline = false;
    // Restore stale state in a new reader, then reconcile an old server deletion.
    final live = DirectThreadCubit(source, 'demo-thread');
    addTearDown(live.close);
    source.pageGate = Completer<List<DirectMessage>>()..complete(original);
    await live.refresh();
    expect(live.state.messages.first.deleted, isTrue);
    expect(live.state.messages.first.body, isEmpty);
  });
}
