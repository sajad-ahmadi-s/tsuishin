import 'dart:async';
import 'dart:io';

import 'package:drift/native.dart';
import 'package:tsuishin/core/storage/chat_database.dart';
import 'package:tsuishin/core/storage/local_account_cache.dart';
import 'package:tsuishin/core/storage/local_account_database.dart';
import 'package:tsuishin/features/direct_messages/data/cached_direct_message_repository.dart';

import 'package:flutter_test/flutter_test.dart';
import 'package:tsuishin/features/direct_messages/cubit/direct_thread_cubit.dart';
import 'package:tsuishin/features/direct_messages/data/demo_direct_message_repository.dart';
import 'package:tsuishin/features/direct_messages/data/direct_message_repository.dart';
import 'package:tsuishin/features/direct_messages/models/direct_message.dart';

final class PinFixture implements DirectMessageRepository, DirectPinRepository {
  final demo = DemoDirectMessageRepository('me');
  Completer<void>? gate;
  bool fail = false;
  Completer<void>? timeline;
  Completer<void>? pinRead;
  bool offline = false;

  @override
  Future<List<DirectMessage>> pinnedMessages(String conversationId) async {
    await pinRead?.future;
    if (offline) throw const SocketException('offline');
    return demo.pinnedMessages(conversationId);
  }

  @override
  Future<void> setMessagePin(
    String conversationId,
    String messageId,
    bool pinned,
  ) async {
    await gate?.future;
    if (fail) throw Exception('failed');
    await demo.setMessagePin(conversationId, messageId, pinned);
  }

  @override
  Future<List<DirectMessage>> messages(
    String conversationId, {
    int? before,
    int? after,
  }) async {
    await timeline?.future;
    return demo.messages(conversationId, before: before, after: after);
  }

  @override
  Stream<void> watchChanges({String? conversationId}) => const Stream.empty();

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  test('pins refresh independently of a delayed message page', () async {
    final source = PinFixture()..timeline = Completer<void>();
    await source.demo.setMessagePin('demo-thread', 'welcome', true);
    final cubit = DirectThreadCubit(source, 'demo-thread');
    addTearDown(cubit.close);
    final opening = cubit.start();
    await cubit.stream.firstWhere((state) => state.pinnedMessages.isNotEmpty);
    expect(cubit.state.messages, isEmpty);
    source.timeline!.complete();
    await opening;
  });

  test('reopened pins appear before network, survive failure, and clear after unpin', () async {
    const thread = 'demo-thread';
    final directory = await Directory.systemTemp.createTemp('pin-cache-');
    addTearDown(() => directory.delete(recursive: true));
    final local = LocalAccountCache(
      (account) => LocalAccountDatabase.testing(
        NativeDatabase(File('${directory.path}/$account.sqlite')),
      ),
    );
    addTearDown(() => local.closeAccount('me'));
    final source = PinFixture();
    final cache = CachedDirectMessageRepository(
      source,
      ChatDatabase.testing(NativeDatabase.memory()),
      localCache: local,
      accountId: 'me',
    );
    addTearDown(cache.close);
    final first = (await cache.messages(thread)).single;
    final second = await source.demo.send(thread, 'second', 'Second');
    await source.demo.setMessagePin(thread, first.id, true);
    await source.demo.setMessagePin(thread, second.id, true);
    await cache.pinnedMessages(thread);
    await local.closeAccount('me');
    final other = local.snapshot('other', thread)!;
    await other.pending;
    expect(other.pins, isNull);
    await local.closeAccount('other');
    local.openAccount('me');
    source.pinRead = Completer<void>();
    source.timeline = Completer<void>();
    source.offline = true;
    final cubit = DirectThreadCubit(cache, thread);
    addTearDown(cubit.close);
    final opening = cubit.start();
    final restored = await cubit.stream.firstWhere(
      (s) => s.pinnedMessages.isNotEmpty,
    );
    expect(restored.pinnedMessages.map((m) => m.id), [second.id, first.id]);
    expect(await cache.cachedPins('other-thread'), isEmpty);
    source.pinRead!.complete();
    source.timeline!.complete();
    await opening;
    expect(cubit.state.pinSyncFailed, isTrue);
    expect(cubit.state.pinnedMessages, hasLength(2));
    await cubit.setMessagePin(first, false);
    await local.closeAccount('me');
    local.openAccount('me');
    expect((await cache.cachedPins(thread)).single.id, second.id);
    source.offline = false;
    await source.demo.setMessagePin(thread, second.id, false);
    await cubit.refresh();
    expect(cubit.state.pinnedMessages, isEmpty);
    await local.closeAccount('me');
    local.openAccount('me');
    expect(await cache.cachedPins(thread), isEmpty);
  });

  test('deleting a pinned message removes it from the saved banner', () async {
    const thread = 'demo-thread';
    final local = LocalAccountCache(
      (_) => LocalAccountDatabase.testing(NativeDatabase.memory()),
    );
    addTearDown(() => local.closeAccount('me'));
    final source = DemoDirectMessageRepository('me');
    final repository = CachedDirectMessageRepository(
      source,
      ChatDatabase.testing(NativeDatabase.memory()),
      accountId: 'me',
      localCache: local,
    );
    addTearDown(repository.close);
    final sent = await repository.send(thread, 'saved-pin', 'Important');
    await repository.setMessagePin(thread, sent.id, true);
    expect((await repository.cachedPins(thread)).single.id, sent.id);
    await repository.deleteMessage(thread, sent.id);
    expect(await repository.cachedPins(thread), isEmpty);
  });

  test('pins multiple messages and unpins individually', () async {
    final repository = PinFixture();
    final first = (await repository.messages('demo-thread')).first;
    final second = await repository.demo.send(
      'demo-thread',
      'second',
      'Second',
    );
    final cubit = DirectThreadCubit(repository, 'demo-thread');
    await cubit.start();
    await cubit.setMessagePin(first, true);
    await cubit.setMessagePin(second, true);
    expect(cubit.state.pinnedMessages.map((m) => m.id), [second.id, first.id]);
    await cubit.setMessagePin(first, false);
    expect(cubit.state.pinnedMessages.map((m) => m.id), [second.id]);
    await cubit.close();
  });

  test('pin appears immediately and rolls back on failure', () async {
    final repository = PinFixture()
      ..gate = Completer<void>()
      ..fail = true;
    final message = (await repository.messages('demo-thread')).first;
    final cubit = DirectThreadCubit(repository, 'demo-thread');
    await cubit.start();
    final pending = cubit.setMessagePin(message, true);
    expect(cubit.state.pinnedMessages.single.id, message.id);
    expect(cubit.state.pinBusy, isTrue);
    repository.gate!.complete();
    await pending;
    expect(cubit.state.pinnedMessages, isEmpty);
    expect(cubit.state.pinFailed, isTrue);
    await cubit.close();
  });

  test('failed unpin restores the original pin', () async {
    final repository = PinFixture();
    final message = (await repository.messages('demo-thread')).first;
    final cubit = DirectThreadCubit(repository, 'demo-thread');
    await cubit.start();
    await cubit.setMessagePin(message, true);
    repository
      ..gate = Completer<void>()
      ..fail = true;
    final pending = cubit.setMessagePin(message, false);
    expect(cubit.state.pinnedMessages, isEmpty);
    repository.gate!.complete();
    await pending;
    expect(cubit.state.pinnedMessages.single.id, message.id);
    expect(cubit.state.pinFailed, isTrue);
    await cubit.close();
  });
}
