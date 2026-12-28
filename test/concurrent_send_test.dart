import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:tsuishin/features/direct_messages/cubit/direct_thread_cubit.dart';
import 'package:tsuishin/features/direct_messages/data/direct_message_repository.dart';
import 'package:tsuishin/features/direct_messages/models/direct_message.dart';

void main() {
  test('read receipts advance only when the peer reports reading', () async {
    final repository = ControlledMessages();
    final cubit = DirectThreadCubit(repository, 'thread');
    final sent = cubit.send('Receipt');
    repository.complete(0, sequence: 1);
    await sent;
    expect(cubit.state.peerReadThrough, 0);
    final receipt = cubit.stream.firstWhere(
      (state) => state.peerReadThrough == 1,
    );
    repository.peerRead = 1;
    await cubit.refresh();
    await receipt;
    expect(cubit.state.peerReadThrough, 1);
    expect(cubit.state.messages.single.sequence, 1);
    await cubit.close();
  });

  test(
    'concurrent sends remain independent and complete out of order',
    () async {
      final repository = ControlledMessages();
      final cubit = DirectThreadCubit(repository, 'thread');
      addTearDown(cubit.close);
      final first = cubit.send('First');
      final second = cubit.send('Second');
      expect(cubit.state.pendingDrafts.map((draft) => draft.body), [
        'First',
        'Second',
      ]);
      expect(repository.calls.length, 2);
      repository.complete(1, sequence: 2);
      expect(await second, isTrue);
      expect(cubit.state.pendingDrafts.single.body, 'First');
      repository.complete(0, sequence: 1);
      expect(await first, isTrue);
      expect(cubit.state.pendingDrafts, isEmpty);
      expect(cubit.state.messages.map((message) => message.body), [
        'Second',
        'First',
      ]);
      expect(
        cubit.state.messages.map((message) => message.id).toSet().length,
        2,
      );
    },
  );

  test(
    'retry targets one failure and preserves its ID and other sends',
    () async {
      final repository = ControlledMessages();
      final cubit = DirectThreadCubit(repository, 'thread');
      addTearDown(cubit.close);
      final first = cubit.send('First');
      final second = cubit.send('Second');
      repository.calls[0].completion.completeError(Exception('offline'));
      repository.calls[1].completion.completeError(Exception('offline'));
      expect(await first, isFalse);
      expect(await second, isFalse);
      final firstId = repository.calls[0].id;
      final secondId = repository.calls[1].id;
      final retry = cubit.retry(firstId);
      final duplicateRetry = cubit.retry(firstId);
      final third = cubit.send('Third');
      expect(repository.calls.length, 4);
      expect(repository.calls[2].id, firstId);
      expect(cubit.state.failedDrafts.single.id, secondId);
      expect(cubit.state.pendingDrafts.length, 2);
      repository.calls[2].completion.completeError(Exception('still offline'));
      await retry;
      await duplicateRetry;
      expect(cubit.state.failedDrafts.length, 2);
      final retryAgain = cubit.retry(firstId);
      expect(repository.calls[4].id, firstId);
      repository.complete(4, sequence: 1);
      await retryAgain;
      repository.complete(3, sequence: 2);
      expect(await third, isTrue);
      expect(cubit.state.failedDrafts.single.id, secondId);
      expect(cubit.state.pendingDrafts, isEmpty);
      expect(cubit.state.messages.length, 2);
      await cubit.retry('missing');
      expect(repository.calls.length, 5);
    },
  );

  test('invalid input does not enqueue or disturb pending messages', () async {
    final repository = ControlledMessages();
    final cubit = DirectThreadCubit(repository, 'thread');
    addTearDown(cubit.close);
    final pending = cubit.send('Valid');
    expect(await cubit.send('   '), isFalse);
    expect(cubit.state.invalidDraft, isTrue);
    expect(cubit.state.pendingDrafts.single.body, 'Valid');
    expect(repository.calls.length, 1);
    repository.complete(0, sequence: 1);
    await pending;
  });

  test('late completion after closing is ignored', () async {
    final repository = ControlledMessages();
    final cubit = DirectThreadCubit(repository, 'thread');
    final send = cubit.send('Late');
    await cubit.close();
    repository.complete(0, sequence: 1);
    expect(await send, isFalse);
  });
}

class ControlledMessages
    implements DirectMessageRepository, DirectReadReceiptRepository {
  int peerRead = 0;
  @override
  Future<int> peerReadSequence(String conversationId) async => peerRead;
  final calls =
      <({String id, String body, Completer<DirectMessage> completion})>[];

  void complete(int index, {required int sequence}) {
    final call = calls[index];
    call.completion.complete(
      DirectMessage(call.id, sequence, 'me', call.body, DateTime.utc(2026)),
    );
  }

  @override
  Future<DirectMessage> send(
    String conversationId,
    String messageId,
    String body,
  ) {
    final completion = Completer<DirectMessage>();
    calls.add((id: messageId, body: body, completion: completion));
    return completion.future;
  }

  @override
  Future<List<DirectMessage>> messages(
    String conversationId, {
    int? before,
    int? after,
  }) async => [];
  @override
  Stream<void> watchChanges({String? conversationId}) => const Stream.empty();
  @override
  Future<void> markRead(String conversationId, int sequence) async {}
  @override
  Future<List<DirectContact>> contacts(String accountId) async => [];
  @override
  Future<List<DirectConversation>> inbox() async => [];
  @override
  Future<String> openDirect(String peerId) async => 'thread';
}
