import 'dart:async';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tsuishin/core/storage/chat_database.dart';
import 'package:tsuishin/features/direct_messages/cubit/message_search_cubit.dart';
import 'package:tsuishin/features/direct_messages/cubit/direct_thread_cubit.dart';
import 'package:tsuishin/features/direct_messages/data/cached_direct_message_repository.dart';
import 'package:tsuishin/features/direct_messages/data/direct_message_repository.dart';
import 'package:tsuishin/features/direct_messages/logic/message_search.dart';
import 'package:tsuishin/features/direct_messages/models/direct_message.dart';
import 'package:tsuishin/features/direct_messages/models/message_search_page.dart';

class SearchFixture
    implements DirectMessageRepository, DirectMessageSearchRepository {
  final rows = List.generate(
    65,
    (index) => DirectMessage(
      'message-$index',
      index + 1,
      'peer',
      'Needle $index',
      DateTime.utc(2026),
    ),
  );
  bool failSearch = false;
  final messageRequests = <({int? before, int? after})>[];
  Completer<List<DirectMessage>>? messageGate;
  final gates = <String, Completer<MessageSearchPage>>{};
  final calls = <({String query, int? before, bool cachedOnly})>[];
  @override
  Future<MessageSearchPage> searchMessages(
    String conversationId,
    String query, {
    int? before,
    bool cachedOnly = false,
  }) async {
    calls.add((query: query, before: before, cachedOnly: cachedOnly));
    if (failSearch) throw Exception('search unavailable');
    final gate = gates.remove(query);
    if (gate != null) return gate.future;
    return searchCachedMessages(
      rows,
      query,
      before: before,
      source: MessageSearchSource.remote,
    );
  }

  @override
  Future<List<DirectMessage>> messages(
    String conversationId, {
    int? before,
    int? after,
  }) async {
    messageRequests.add((before: before, after: after));
    final gate = messageGate;
    messageGate = null;
    if (gate != null) return gate.future;
    final ordered = after == null ? rows.reversed : rows;
    return ordered
        .where(
          (message) =>
              (before == null || message.sequence < before) &&
              (after == null || message.sequence > after),
        )
        .take(30)
        .toList();
  }

  @override
  Stream<void> watchChanges({String? conversationId}) => const Stream.empty();
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  test('literal case-insensitive matching excludes deleted messages and validates Unicode', () {
    final rows = [
      DirectMessage('literal', 1, 'me', '100%_Literal 追伸', DateTime.utc(2026)),
      DirectMessage('other', 2, 'me', 'Unrelated text', DateTime.utc(2026)),
      DirectMessage(
        'deleted',
        3,
        'me',
        'Literal',
        DateTime.utc(2026),
        deleted: true,
      ),
    ];
    expect(
      searchCachedMessages(rows, ' %_literal ').messages.single.id,
      'literal',
    );
    expect(searchCachedMessages(rows, '追伸').messages.single.id, 'literal');
    expect(searchCachedMessages(rows, 'literal').messages.length, 1);
    expect(searchCachedMessages(rows, '   ').messages, isEmpty);
    expect(validMessageSearch('😀' * 128), isTrue);
    expect(validMessageSearch('😀' * 129), isFalse);
  });

  test(
    'results paginate without duplicates and failed pages can retry',
    () async {
      final source = SearchFixture();
      final cubit = MessageSearchCubit(source, 'thread');
      addTearDown(cubit.close);
      await cubit.search(' Needle ');
      expect(cubit.state.query, 'Needle');
      expect(cubit.state.results.length, 30);
      source.failSearch = true;
      await cubit.loadMore();
      expect(cubit.state.failure, MessageSearchFailure.unavailable);
      expect(cubit.state.results.length, 30);
      source.failSearch = false;
      await cubit.loadMore();
      expect(cubit.state.failure, isNull);
      expect(cubit.state.results.length, 60);
      await cubit.loadMore();
      expect(cubit.state.results.length, 65);
      expect(
        cubit.state.results.map((message) => message.id).toSet().length,
        65,
      );
      expect(cubit.state.hasMore, isFalse);
    },
  );

  test(
    'stale query and page responses cannot replace a newer search or clear',
    () async {
      final source = SearchFixture();
      final cubit = MessageSearchCubit(source, 'thread');
      addTearDown(cubit.close);
      final old = Completer<MessageSearchPage>();
      source.gates['Needle'] = old;
      final request = cubit.search('Needle');
      await cubit.search('No matches');
      old.complete(searchCachedMessages(source.rows, 'Needle'));
      await request;
      expect(cubit.state.query, 'No matches');
      expect(cubit.state.results, isEmpty);
      await cubit.search('Needle');
      final page = Completer<MessageSearchPage>();
      source.gates['Needle'] = page;
      final paging = cubit.loadMore();
      cubit.updateQuery('');
      page.complete(searchCachedMessages(source.rows, 'Needle', before: 36));
      await paging;
      expect(cubit.state.status, MessageSearchStatus.initial);
      expect(cubit.state.results, isEmpty);
      await cubit.search('😀' * 129);
      expect(cubit.state.failure, MessageSearchFailure.queryTooLong);
      final callCount = source.calls.length;
      await cubit.search('   ');
      expect(source.calls.length, callCount);
    },
  );

  test('offline fallback is scoped to cached conversation and never creates sparse history', () async {
    final source = SearchFixture();
    final cache = CachedDirectMessageRepository(
      source,
      ChatDatabase.testing(NativeDatabase.memory()),
    );
    addTearDown(cache.close);
    final page = await cache.searchMessages('thread', 'Needle');
    expect(page.source, MessageSearchSource.remote);
    expect(await cache.cachedMessages('thread'), isEmpty);
    await cache.messages('thread');
    source.failSearch = true;
    final cached = await cache.searchMessages('thread', 'Needle');
    expect(cached.source, MessageSearchSource.cache);
    expect(cached.messages.length, 30);
    expect(cached.hasMore, isFalse);
    expect(
      (await cache.searchMessages('other-thread', 'Needle')).messages,
      isEmpty,
    );
    await cache.close();
    final otherAccount = CachedDirectMessageRepository(
      source,
      ChatDatabase.testing(NativeDatabase.memory()),
    );
    addTearDown(otherAccount.close);
    expect(
      (await otherAccount.searchMessages('thread', 'Needle')).messages,
      isEmpty,
    );
  });

  test(
    'offline paging stays in cached scope until an explicit new search',
    () async {
      final source = SearchFixture();
      final cache = CachedDirectMessageRepository(
        source,
        ChatDatabase.testing(NativeDatabase.memory()),
      );
      addTearDown(cache.close);
      await cache.messages('thread');
      await cache.messages('thread', before: 36);
      await cache.messages('thread', before: 6);
      source.failSearch = true;
      final cubit = MessageSearchCubit(cache, 'thread');
      addTearDown(cubit.close);
      await cubit.search('Needle');
      expect(cubit.state.source, MessageSearchSource.cache);
      expect(cubit.state.results.length, 30);
      source.failSearch = false;
      final requests = source.calls.length;
      await cubit.loadMore();
      await cubit.loadMore();
      expect(cubit.state.results.length, 65);
      expect(cubit.state.source, MessageSearchSource.cache);
      expect(source.calls.length, requests);
      await cubit.search('Needle');
      expect(cubit.state.source, MessageSearchSource.remote);
    },
  );

  test('search jumps to loaded results locally and fetches both sides of distant results', () async {
    final source = SearchFixture();
    final cubit = DirectThreadCubit(source, 'thread');
    addTearDown(cubit.close);
    await cubit.refresh();
    source.messageRequests.clear();
    await cubit.revealSearchResult(source.rows.last);
    expect(cubit.state.replyNavigationId, source.rows.last.id);
    expect(source.messageRequests, isEmpty);
    await cubit.revealSearchResult(source.rows.first);
    expect(cubit.state.replyNavigationId, source.rows.first.id);
    expect(source.messageRequests, [
      (before: 2, after: null),
      (before: null, after: 1),
    ]);
  });

  test('a newer jump wins even when an earlier target finishes last', () async {
    final source = SearchFixture();
    final cubit = DirectThreadCubit(source, 'thread');
    addTearDown(cubit.close);
    await cubit.refresh();
    final gate = Completer<List<DirectMessage>>();
    source.messageGate = gate;
    final first = cubit.revealSearchResult(source.rows.first);
    await Future<void>.delayed(Duration.zero);
    await cubit.revealSearchResult(source.rows[15]);
    gate.complete([source.rows.first]);
    await first;
    expect(cubit.state.historyAnchor, source.rows[15].id);
    expect(cubit.state.replyNavigationId, source.rows[15].id);
  });

  test('search navigation supersedes a stale in-flight refresh', () async {
    final source = SearchFixture();
    final cubit = DirectThreadCubit(source, 'thread');
    addTearDown(cubit.close);
    await cubit.refresh();
    final newest = DirectMessage(
      'newest',
      66,
      'peer',
      'New result',
      DateTime.utc(2026),
    );
    source.rows.add(newest);
    final gate = Completer<List<DirectMessage>>();
    source.messageGate = gate;
    final refreshing = cubit.refresh();
    final navigating = cubit.revealSearchResult(newest);
    await Future<void>.delayed(Duration.zero);
    expect(cubit.state.replyNavigationId, newest.id);
    gate.complete([newest]);
    await refreshing;
    await navigating;
    expect(cubit.state.replyNavigationStatus, ReplyNavigationStatus.success);
    expect(cubit.state.replyNavigationId, newest.id);
  });

  test(
    'losing connection while paging restarts results in cached scope',
    () async {
      final source = SearchFixture();
      final cache = CachedDirectMessageRepository(
        source,
        ChatDatabase.testing(NativeDatabase.memory()),
      );
      addTearDown(cache.close);
      await cache.messages('thread');
      final cubit = MessageSearchCubit(cache, 'thread');
      addTearDown(cubit.close);
      await cubit.search('Needle');
      source.failSearch = true;
      await cubit.loadMore();
      expect(cubit.state.source, MessageSearchSource.cache);
      expect(cubit.state.results.length, 30);
      expect(cubit.state.results.first.sequence, 65);
      expect(cubit.state.hasMore, isFalse);
    },
  );
}
