import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:tsuishin/features/direct_messages/cubit/direct_thread_cubit.dart';
import 'package:tsuishin/features/direct_messages/data/demo_direct_message_repository.dart';
import 'package:tsuishin/features/direct_messages/data/direct_message_repository.dart';
import 'package:tsuishin/features/direct_messages/logic/message_reactions.dart';
import 'package:tsuishin/features/direct_messages/logic/message_selection.dart';
import 'package:tsuishin/features/direct_messages/models/direct_message.dart';

class ForwardFixture
    implements DirectMessageRepository, DirectForwardRepository {
  final demo = DemoDirectMessageRepository('me');
  bool loseResponse = true;
  final ids = <String>[];
  @override
  Future<DirectMessage> forwardMessage(
    String sourceConversationId,
    String sourceMessageId,
    String targetConversationId,
    String messageId,
  ) async {
    ids.add(messageId);
    final message = await demo.forwardMessage(
      sourceConversationId,
      sourceMessageId,
      targetConversationId,
      messageId,
    );
    if (loseResponse) {
      loseResponse = false;
      throw Exception('response lost');
    }
    return message;
  }

  @override
  Future<List<DirectMessage>> messages(String id, {int? before, int? after}) =>
      demo.messages(id, before: before, after: after);
  @override
  Stream<void> watchChanges({String? conversationId}) => const Stream.empty();
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  test('full reactions accept a single catalog emoji and reject text or combined emoji', () {
    expect(isSupportedMessageReaction('🚀'), isTrue);
    expect(isSupportedMessageReaction('👩🏽‍💻'), isTrue);
    expect(isSupportedMessageReaction('🇯🇵'), isTrue);
    expect(isSupportedMessageReaction('text'), isFalse);
    expect(isSupportedMessageReaction('❤️❤️'), isFalse);
  });
  test('selection copies in chronological order and only own selections can delete', () {
    final rows = [
      DirectMessage('b', 2, 'me', 'Second', DateTime.utc(2026)),
      DirectMessage('a', 1, 'peer', 'First', DateTime.utc(2026)),
      DirectMessage('gone', 3, 'me', '', DateTime.utc(2026), deleted: true),
    ];
    expect(selectedMessageText(rows, ['b', 'a', 'gone']), 'First\nSecond');
    expect(canDeleteSelection(rows, ['b'], 'me'), isTrue);
    expect(canDeleteSelection(rows, ['a', 'b'], 'me'), isFalse);
    expect(canDeleteSelection(rows, [], 'me'), isFalse);
    expect(canDeleteSelection(rows, ['gone'], 'me'), isFalse);
  });
  test('failed forward retries reuse identity and preserve attribution without duplicates', () async {
    final source = ForwardFixture();
    final cubit = DirectThreadCubit(source, 'demo-thread');
    addTearDown(cubit.close);
    await cubit.refresh();
    cubit.toggleSelection('welcome');
    expect(cubit.state.selectedMessageIds, ['welcome']);
    cubit.toggleSelection('missing');
    expect(cubit.state.selectedMessageIds, ['welcome']);
    await cubit.forwardMessages(['welcome'], 'demo-thread');
    expect(cubit.state.failedForwards.length, 1);
    expect(cubit.state.forwarding, isFalse);
    await cubit.retryForwards();
    expect(cubit.state.failedForwards, isEmpty);
    expect(source.ids[0], source.ids[1]);
    final rows = await source.demo.messages('demo-thread');
    expect(rows.length, 2);
    expect(rows.first.forwardedFrom, 'Aya Tanaka');
    expect(rows.first.body, rows.last.body);
    expect(cubit.state.forwardedCount, 1);
  });
  test(
    'forwarded copies persist as snapshots after the owned original is deleted',
    () async {
      final source = DemoDirectMessageRepository('me');
      await source.send('demo-thread', 'own', 'Original text');
      final copy = await source.forwardMessage(
        'demo-thread',
        'own',
        'demo-thread',
        'copy',
      );
      await source.deleteMessage('demo-thread', 'own');
      final retry = await source.forwardMessage(
        'demo-thread',
        'own',
        'demo-thread',
        'copy',
      );
      expect(retry.sequence, copy.sequence);
      expect(retry.body, 'Original text');
      expect(retry.forwardedFrom, 'Demo user');
      await expectLater(
        source.forwardMessage('demo-thread', 'welcome', 'demo-thread', 'copy'),
        throwsA(isA<DirectMessageConflictException>()),
      );
    },
  );
}
