import 'package:drift/native.dart';
import 'package:tsuishin/core/storage/chat_database.dart';
import 'package:tsuishin/features/direct_messages/data/cached_direct_message_repository.dart';

import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:tsuishin/features/direct_messages/cubit/direct_thread_cubit.dart';
import 'package:tsuishin/features/direct_messages/data/direct_message_repository.dart';
import 'package:tsuishin/features/direct_messages/models/direct_message.dart';

class ReactionFixture
    implements DirectMessageRepository, DirectReactionRepository {
  final rows = List.generate(
    2,
    (index) => DirectMessage(
      'message-$index',
      index + 1,
      'peer',
      'Message $index',
      DateTime.utc(2026),
    ),
  );
  final actors = <String, Map<String, Set<String>>>{};
  final writes = <({String messageId, String emoji, bool selected})>[];
  Completer<void>? writeGate;
  Completer<List<MessageReaction>>? readGate;
  Completer<List<DirectMessage>>? messageGate;
  bool failAfterCommit = false;

  void peerReact(String messageId, String emoji) => actors
      .putIfAbsent(messageId, () => {})
      .putIfAbsent(emoji, () => {})
      .add('peer');

  List<MessageReaction> snapshot(List<String> ids) => [
    for (final id in ids)
      for (final entry in (actors[id] ?? <String, Set<String>>{}).entries)
        if (entry.value.isNotEmpty)
          MessageReaction(
            id,
            entry.key,
            entry.value.length,
            entry.value.contains('me'),
          ),
  ];

  @override
  Future<List<MessageReaction>> reactions(
    String conversationId,
    List<String> messageIds,
  ) async {
    final gate = readGate;
    readGate = null;
    if (gate != null) return gate.future;
    return snapshot(messageIds);
  }

  @override
  Future<List<MessageReaction>> setReaction(
    String conversationId,
    String messageId,
    String emoji,
    bool selected,
  ) async {
    writes.add((messageId: messageId, emoji: emoji, selected: selected));
    final gate = writeGate;
    writeGate = null;
    if (gate != null) await gate.future;
    final users = actors
        .putIfAbsent(messageId, () => {})
        .putIfAbsent(emoji, () => {});
    if (selected) {
      users.add('me');
    } else {
      users.remove('me');
    }
    if (failAfterCommit) {
      failAfterCommit = false;
      throw Exception('response lost');
    }
    return snapshot([messageId]);
  }

  @override
  Future<List<DirectMessage>> messages(
    String conversationId, {
    int? before,
    int? after,
  }) async {
    final gate = messageGate;
    messageGate = null;
    if (gate != null) return gate.future;
    return after == null ? rows.reversed.toList() : [];
  }

  @override
  Stream<void> watchChanges({String? conversationId}) => const Stream.empty();
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

Future<void> waitForIdle(DirectThreadCubit cubit) async {
  await Future<void>.delayed(Duration.zero);
  await cubit.refresh();
  await Future<void>.delayed(Duration.zero);
}

void main() {
  test('a stale message page preserves newer cached reaction counts', () async {
    final source = ReactionFixture();
    final cache = CachedDirectMessageRepository(
      source,
      ChatDatabase.testing(NativeDatabase.memory()),
    );
    await cache.messages('thread');
    final stale = Completer<List<DirectMessage>>();
    source.messageGate = stale;
    final oldPage = cache.messages('thread');
    await Future<void>.delayed(Duration.zero);
    await cache.setReaction('thread', 'message-1', '👍', true);
    stale.complete(source.rows.reversed.toList());
    await oldPage;
    expect(
      (await cache.cachedMessages('thread')).first.reactions.single.count,
      1,
    );
    await cache.close();
  });

  test(
    'stale reaction reads do not overwrite a newer confirmed cache update',
    () async {
      final source = ReactionFixture();
      final cache = CachedDirectMessageRepository(
        source,
        ChatDatabase.testing(NativeDatabase.memory()),
      );
      await cache.messages('thread');
      final stale = Completer<List<MessageReaction>>();
      source.readGate = stale;
      final oldRead = cache.reactions('thread', ['message-1']);
      await Future<void>.delayed(Duration.zero);
      await cache.setReaction('thread', 'message-1', '👍', true);
      stale.complete([]);
      await oldRead;
      final cached = await cache.cachedMessages('thread');
      expect(cached.first.reactions.single.selected, isTrue);
      expect(cached.first.reactions.single.count, 1);
      await cache.close();
    },
  );

  test(
    'per-user reactions toggle without removing another user reaction',
    () async {
      final repository = ReactionFixture();
      final cubit = DirectThreadCubit(repository, 'thread');
      addTearDown(cubit.close);
      await cubit.refresh();
      await cubit.react('message-1', '👍');
      expect(cubit.state.messages.first.reactions.single.count, 1);
      expect(cubit.state.messages.first.reactions.single.selected, isTrue);
      await cubit.react('message-1', '👍');
      expect(cubit.state.messages.first.reactions, isEmpty);
      repository.peerReact('message-1', '👍');
      await waitForIdle(cubit);
      expect(cubit.state.messages.first.reactions.single.selected, isFalse);
      await cubit.react('message-1', '👍');
      expect(cubit.state.messages.first.reactions.single.count, 2);
      await cubit.react('message-1', '👍');
      expect(cubit.state.messages.first.reactions.single.count, 1);
      expect(cubit.state.messages.first.reactions.single.selected, isFalse);
      final count = repository.writes.length;
      await cubit.react('message-1', 'unsupported');
      expect(repository.writes.length, count);
    },
  );

  test(
    'ambiguous failure retries the desired selection without toggling it off',
    () async {
      final repository = ReactionFixture()..failAfterCommit = true;
      final cubit = DirectThreadCubit(repository, 'thread');
      addTearDown(cubit.close);
      await cubit.refresh();
      await cubit.react('message-1', '❤️');
      expect(cubit.state.failedReactions.single.selected, isTrue);
      await waitForIdle(cubit);
      expect(cubit.state.messages.first.reactions.single.selected, isTrue);
      await cubit.retryReaction('message-1');
      expect(repository.writes.map((write) => write.selected), [true, true]);
      expect(cubit.state.failedReactions, isEmpty);
      expect(cubit.state.messages.first.reactions.single.count, 1);
      expect(cubit.state.messages.first.reactions.single.selected, isTrue);
    },
  );

  test(
    'reaction replaces previous choice immediately and rolls back on failure',
    () async {
      final repository = ReactionFixture();
      final cubit = DirectThreadCubit(repository, 'thread');
      addTearDown(cubit.close);
      await cubit.refresh();
      await cubit.react('message-1', '👍');
      final gate = Completer<void>();
      repository.writeGate = gate;
      repository.failAfterCommit = true;
      final pending = cubit.react('message-1', '❤️');
      expect(cubit.state.messages.first.reactions.single.emoji, '❤️');
      expect(cubit.state.messages.first.reactions.single.selected, isTrue);
      gate.complete();
      await pending;
      expect(cubit.state.failedReactions.single.emoji, '❤️');
    },
  );

  test('a pending reaction blocks duplicates only for that message', () async {
    final repository = ReactionFixture();
    final cubit = DirectThreadCubit(repository, 'thread');
    addTearDown(cubit.close);
    await cubit.refresh();
    final gate = Completer<void>();
    repository.writeGate = gate;
    final pending = cubit.react('message-1', '👍');
    await cubit.react('message-1', '😂');
    await cubit.react('message-0', '🙏');
    expect(repository.writes.length, 2);
    expect(cubit.state.reactingMessageIds, ['message-1']);
    gate.complete();
    await pending;
    expect(cubit.state.reactingMessageIds, isEmpty);
    expect(cubit.state.messages.first.reactions.single.emoji, '👍');
    expect(cubit.state.messages.last.reactions.single.emoji, '🙏');
  });

  test('stale refresh cannot overwrite a completed reaction update', () async {
    final repository = ReactionFixture();
    final cubit = DirectThreadCubit(repository, 'thread');
    addTearDown(cubit.close);
    await cubit.refresh();
    final gate = Completer<List<MessageReaction>>();
    repository.readGate = gate;
    final refreshing = cubit.refresh();
    await Future<void>.delayed(Duration.zero);
    await cubit.react('message-1', '👍');
    gate.complete([]);
    await refreshing;
    expect(cubit.state.messages.first.reactions.single.selected, isTrue);
    expect(cubit.state.messages.first.reactions.single.count, 1);
  });
}
