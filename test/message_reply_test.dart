import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:tsuishin/features/direct_messages/cubit/direct_thread_cubit.dart';
import 'package:tsuishin/features/direct_messages/data/direct_message_repository.dart';
import 'package:tsuishin/features/direct_messages/logic/message_reply.dart';
import 'package:tsuishin/features/direct_messages/models/direct_message.dart';

class ReplyFixture implements DirectMessageRepository, DirectReplyRepository {
  final rows = List.generate(
    70,
    (index) => DirectMessage(
      'message-${index + 1}',
      index + 1,
      'peer',
      'Message ${index + 1}',
      DateTime.utc(2026),
    ),
  );
  final calls = <({String id, MessageReply reply})>[];
  bool failReply = true;
  int olderReads = 0;
  Completer<List<DirectMessage>>? olderGate;
  @override
  Future<List<DirectMessage>> messages(
    String conversationId, {
    int? before,
    int? after,
  }) async {
    if (before != null) {
      olderReads++;
      final gate = olderGate;
      olderGate = null;
      if (gate != null) return gate.future;
    }
    final selected =
        rows
            .where(
              (message) =>
                  (before == null || message.sequence < before) &&
                  (after == null || message.sequence > after),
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
  Future<DirectMessage> sendReply(
    String conversationId,
    String messageId,
    String body,
    MessageReply reply,
  ) async {
    calls.add((id: messageId, reply: reply));
    if (failReply) throw Exception('offline');
    final message = DirectMessage(
      messageId,
      71,
      'me',
      body,
      DateTime.utc(2026),
      reply: reply,
    );
    rows.add(message);
    return message;
  }

  @override
  Stream<void> watchChanges({String? conversationId}) => const Stream.empty();
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  test('reply navigation supersedes an already-loading older page', () async {
    final repository = ReplyFixture();
    final cubit = DirectThreadCubit(repository, 'thread');
    addTearDown(cubit.close);
    await cubit.refresh();
    final gate = Completer<List<DirectMessage>>();
    repository.olderGate = gate;
    final loading = cubit.loadOlder();
    await Future<void>.delayed(Duration.zero);
    final reveal = cubit.revealReply(replyFromMessage(repository.rows.first));
    expect(cubit.state.replyNavigationStatus, ReplyNavigationStatus.loading);
    gate.complete(repository.rows.sublist(10, 40).reversed.toList());
    await loading;
    await reveal;
    expect(cubit.state.replyNavigationId, 'message-1');
    expect(cubit.state.replyNavigationStatus, ReplyNavigationStatus.success);
  });

  test('quote preview truncates Unicode by code point', () {
    final target = DirectMessage(
      'id',
      1,
      'peer',
      '追' * 200,
      DateTime.utc(2026),
    );
    final reply = replyFromMessage(target);
    expect(reply.body.runes.length, 160);
    expect(reply.id, target.id);
  });

  test(
    'reply selection, cancellation and failed retry keep the original target',
    () async {
      final repository = ReplyFixture();
      final cubit = DirectThreadCubit(repository, 'thread');
      addTearDown(cubit.close);
      await cubit.refresh();
      final original = repository.rows.first;
      cubit.selectReply(original);
      expect(cubit.state.replyTarget!.id, original.id);
      await cubit.send(' ');
      expect(cubit.state.replyTarget!.id, original.id);
      cubit.cancelReply();
      expect(cubit.state.replyTarget, isNull);
      cubit.selectReply(original);
      expect(await cubit.send('Reply text'), isFalse);
      expect(cubit.state.replyTarget, isNull);
      final failed = cubit.state.failedDrafts.single;
      expect(failed.reply!.id, original.id);
      cubit.selectReply(repository.rows.last);
      repository.failReply = false;
      await cubit.retry(failed.id);
      expect(repository.calls.map((call) => call.id).toSet(), {failed.id});
      expect(repository.calls.map((call) => call.reply.id).toSet(), {
        original.id,
      });
      expect(cubit.state.messages.first.reply!.id, original.id);
      expect(cubit.state.replyTarget!.id, 'message-70');
    },
  );

  test(
    'reply navigation goes directly to the target and reports missing messages',
    () async {
      final repository = ReplyFixture();
      final cubit = DirectThreadCubit(repository, 'thread');
      addTearDown(cubit.close);
      await cubit.refresh();
      expect(cubit.state.messages.length, 30);
      await cubit.revealReply(replyFromMessage(repository.rows.first));
      expect(cubit.state.replyNavigationStatus, ReplyNavigationStatus.success);
      expect(cubit.state.replyNavigationId, 'message-1');
      expect(repository.olderReads, 1);
      await cubit.revealReply(
        const MessageReply('missing', 1, 'peer', 'Missing'),
      );
      expect(cubit.state.replyNavigationStatus, ReplyNavigationStatus.error);
      expect(cubit.state.replyNavigationId, isNull);
      expect(repository.olderReads, 2);
    },
  );
}
