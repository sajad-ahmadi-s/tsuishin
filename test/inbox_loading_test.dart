import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:tsuishin/features/direct_messages/cubit/inbox_cubit.dart';
import 'package:tsuishin/features/direct_messages/data/cached_direct_message_repository.dart';
import 'package:tsuishin/features/direct_messages/data/direct_message_repository.dart';
import 'package:tsuishin/features/direct_messages/models/direct_message.dart';

final class _InboxFixture
    implements DirectMessageRepository, DirectMessageCache {
  final created = Completer<String>();
  @override
  Future<String> openDirect(String peerId) => created.future;
  final cached = Completer<List<DirectConversation>>();
  final live = Completer<List<DirectConversation>>();
  @override
  Future<List<DirectConversation>> cachedInbox() => cached.future;
  @override
  Future<List<DirectConversation>> inbox() => live.future;
  @override
  Stream<void> watchChanges({String? conversationId}) => const Stream.empty();
  @override
  Future<void> close() async {}
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  test('a group with the same id never replaces a new direct chat', () async {
    final repository = _InboxFixture();
    final cubit = InboxCubit(repository, 'account');
    const peer = DirectContact('peer', 'Aya', null);
    final group = DirectConversation(
      'group',
      peer,
      null,
      DateTime(2026),
      0,
      isGroup: true,
    );
    repository.live.complete([group]);
    await cubit.refresh();
    final pending = cubit.open(peer);
    expect(cubit.state.openingContact, isTrue);
    expect(await cubit.open(peer), isNull);
    repository.created.complete('new-direct');
    expect((await pending)?.id, 'new-direct');
    expect(cubit.state.openingContact, isFalse);
    await cubit.close();
  });

  test('empty cache stays loading until the live inbox completes', () async {
    final repository = _InboxFixture();
    final cubit = InboxCubit(repository, 'account');
    cubit.start();
    expect(cubit.state.status, InboxStatus.loading);
    repository.cached.complete([]);
    await Future<void>.delayed(Duration.zero);
    expect(cubit.state.status, InboxStatus.loading);
    repository.live.complete([]);
    await Future<void>.delayed(Duration.zero);
    expect(cubit.state.status, InboxStatus.success);
    expect(cubit.state.conversations, isEmpty);
    await cubit.close();
  });

  test('nonempty cache appears while the live inbox loads', () async {
    final repository = _InboxFixture();
    final cubit = InboxCubit(repository, 'account');
    final conversation = DirectConversation(
      'id',
      const DirectContact('peer', 'Aya', null),
      null,
      DateTime(2026),
      0,
    );
    cubit.start();
    repository.cached.complete([conversation]);
    await Future<void>.delayed(Duration.zero);
    expect(cubit.state.status, InboxStatus.success);
    expect(cubit.state.conversations.single.id, 'id');
    expect(await cubit.open(conversation.contact), same(conversation));
    expect(cubit.state.openingContact, isFalse);
    repository.live.complete([conversation]);
    await Future<void>.delayed(Duration.zero);
    await cubit.close();
  });
}
