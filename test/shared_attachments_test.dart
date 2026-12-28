import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:tsuishin/features/direct_messages/models/direct_message.dart';
import 'package:tsuishin/features/profile/cubit/shared_attachments_cubit.dart';
import 'package:tsuishin/features/profile/models/shared_attachments.dart';

SharedAttachment attachment(int index) => SharedAttachment(
  '$index',
  DirectAttachment(
    objectPath: 'path/$index',
    fileName: '$index',
    contentType: 'image/png',
    sizeBytes: 4,
  ),
  DateTime.utc(2026),
);

final class SharedAttachmentsFixture
    implements SharedAttachmentRepository, SharedAttachmentCache {
  final cached = <SharedAttachmentCategory, List<SharedAttachment>>{};
  @override
  List<SharedAttachment>? cachedSharedAttachments(
    String conversationId,
    SharedAttachmentCategory category, {
    required int limit,
  }) => cached[category];
  final calls = <(SharedAttachmentCategory, int, int)>[];
  final pending =
      <SharedAttachmentCategory, Completer<List<SharedAttachment>>>{};
  bool fail = false;
  bool music = false;

  @override
  Future<List<SharedAttachment>> sharedAttachments(
    String conversationId,
    SharedAttachmentCategory category, {
    required int offset,
    required int limit,
  }) async {
    calls.add((category, offset, limit));
    if (fail) throw Exception('offline');
    if (pending[category] case final gate?) return gate.future;
    return switch (category) {
      SharedAttachmentCategory.photos =>
        offset == 0 ? List.generate(40, attachment) : [attachment(40)],
      SharedAttachmentCategory.files => [attachment(50)],
      SharedAttachmentCategory.music => music ? [attachment(60)] : [],
    };
  }
}

void main() {
  test(
    'shows cached pages during refresh and retries failures from offset zero',
    () async {
      final repository = SharedAttachmentsFixture();
      repository.cached[SharedAttachmentCategory.photos] = [attachment(99)];
      repository.cached[SharedAttachmentCategory.files] = [attachment(98)];
      repository.cached[SharedAttachmentCategory.music] = [attachment(97)];
      final cubit = SharedAttachmentsCubit(repository, 'thread');
      addTearDown(cubit.close);
      final refresh = cubit.start();
      expect(cubit.state.items.single.id, '99');
      expect(cubit.state.hasMusic, isTrue);
      await refresh;
      expect(cubit.state.items.first.id, '0');
      expect(cubit.state.hasMusic, isFalse);
      repository.fail = true;
      await cubit.select(SharedAttachmentCategory.files);
      expect(cubit.state.status, SharedAttachmentsStatus.error);
      expect(cubit.state.items.single.id, '98');
      repository.fail = false;
      await cubit.retry();
      expect(repository.calls.last, (SharedAttachmentCategory.files, 0, 40));
      expect(cubit.state.items.single.id, '50');
    },
  );

  test('loads photos, detects music, and appends the next page', () async {
    final repository = SharedAttachmentsFixture()..music = true;
    final cubit = SharedAttachmentsCubit(repository, 'conversation');
    addTearDown(cubit.close);
    await cubit.start();
    expect(cubit.state.hasMusic, isTrue);
    expect(cubit.state.hasMore, isTrue);
    expect(cubit.state.items, hasLength(40));
    await cubit.loadMore();
    expect(cubit.state.items, hasLength(41));
    expect(cubit.state.hasMore, isFalse);
    expect(repository.calls.last, (SharedAttachmentCategory.photos, 40, 40));
    await cubit.select(SharedAttachmentCategory.files);
    expect(cubit.state.items.single.id, '50');
    expect(cubit.state.hasMusic, isTrue);
  });

  test('retries initial and category failures', () async {
    final repository = SharedAttachmentsFixture()..fail = true;
    final cubit = SharedAttachmentsCubit(repository, 'conversation');
    addTearDown(cubit.close);
    await cubit.start();
    expect(cubit.state.status, SharedAttachmentsStatus.error);
    repository.fail = false;
    await cubit.retry();
    expect(cubit.state.status, SharedAttachmentsStatus.success);
    expect(cubit.state.hasMusic, isFalse);
    repository.fail = true;
    await cubit.select(SharedAttachmentCategory.files);
    expect(cubit.state.status, SharedAttachmentsStatus.error);
    repository.fail = false;
    await cubit.retry();
    expect(cubit.state.category, SharedAttachmentCategory.files);
    expect(cubit.state.items.single.id, '50');
  });

  test('ignores a response from a previously selected category', () async {
    final repository = SharedAttachmentsFixture();
    final cubit = SharedAttachmentsCubit(repository, 'conversation');
    addTearDown(cubit.close);
    await cubit.start();
    final gate = Completer<List<SharedAttachment>>();
    repository.pending[SharedAttachmentCategory.files] = gate;
    final loading = cubit.select(SharedAttachmentCategory.files);
    await cubit.select(SharedAttachmentCategory.photos);
    gate.complete([attachment(50)]);
    await loading;
    expect(cubit.state.category, SharedAttachmentCategory.photos);
    expect(cubit.state.items.first.id, '0');
  });
}
