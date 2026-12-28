import 'dart:async';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:tsuishin/features/attachments/cubit/attachment_batch_cubit.dart';
import 'package:tsuishin/features/attachments/cubit/attachment_upload_sessions.dart';
import 'package:tsuishin/features/attachments/data/attachment_repository.dart';
import 'package:tsuishin/features/attachments/models/attachment_batch_item.dart';
import 'package:tsuishin/features/attachments/models/attachment_transfer.dart';
import 'package:tsuishin/features/attachments/models/gallery_photo.dart';
import 'package:tsuishin/features/attachments/models/picked_attachment.dart';

final class BatchFixture implements AttachmentRepository {
  final uploads = <String, List<String>>{};
  final fail = <String>{};
  final pickGate = <String, Completer<PickedAttachment?>>{};
  Completer<String>? uploadGate;
  bool cleanupFails = false;
  bool alreadySent = false;
  int cleanupCalls = 0;
  PickedAttachment file(String name) => PickedAttachment(
    name: name,
    contentType: 'image/png',
    bytes: Uint8List.fromList([1, 2]),
  );
  @override
  Future<PickedAttachment?> pickRecent(String id) async =>
      pickGate[id] == null ? file(id) : pickGate[id]!.future;
  @override
  Future<String> upload({
    required String conversationId,
    required String attachmentId,
    required PickedAttachment file,
    required AttachmentCancellation cancellation,
    required AttachmentProgress onProgress,
  }) async {
    uploads.putIfAbsent(file.name, () => []).add(attachmentId);
    if (fail.remove(file.name)) throw Exception('offline');
    if (uploadGate case final gate?) return gate.future;
    return attachmentId;
  }

  @override
  Future<AttachmentCancelResult> cancelUpload({
    required String conversationId,
    required String attachmentId,
    PickedAttachment? file,
  }) async {
    cleanupCalls++;
    if (uploadGate case final gate?) {
      if (!gate.isCompleted) gate.completeError(Exception('cancelled'));
    }
    if (cleanupFails) throw Exception('cleanup failed');
    return alreadySent
        ? AttachmentCancelResult.alreadySent
        : AttachmentCancelResult.cancelled;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  test('multiple files appear immediately and fail independently', () async {
    final repository = BatchFixture()..fail.add('b');
    final cubit = AttachmentBatchCubit(repository, 'thread');
    cubit.enqueueFiles([
      repository.file('a'),
      repository.file('b'),
      repository.file('c'),
    ]);
    expect(cubit.state.items.map((item) => item.fileName), ['a', 'b', 'c']);
    expect(cubit.state.items.map((item) => item.id).toSet(), hasLength(3));
    await Future<void>.delayed(Duration.zero);
    expect(cubit.state.items.map((item) => item.status), [
      AttachmentBatchItemStatus.sent,
      AttachmentBatchItemStatus.failed,
      AttachmentBatchItemStatus.sent,
    ]);
    await cubit.retryItem(cubit.state.items[1].id);
    expect(repository.uploads['a'], hasLength(1));
    expect(repository.uploads['b'], hasLength(2));
    expect(repository.uploads['c'], hasLength(1));
    await cubit.close();
  });

  test('conversation uploads survive reopening and stay isolated', () async {
    final repository = BatchFixture()..uploadGate = Completer<String>();
    final sessions = AttachmentUploadSessions(repository);
    final first = sessions.forConversation('first');
    final other = sessions.forConversation('second');
    first.enqueueFile(repository.file('a'));
    await Future<void>.delayed(Duration.zero);
    expect(identical(first, sessions.forConversation('first')), isTrue);
    expect(other.state.items, isEmpty);
    final id = first.state.items.first.id;
    repository.uploadGate!.complete(id);
    await Future<void>.delayed(Duration.zero);
    expect(first.state.items.first.status, AttachmentBatchItemStatus.sent);
    await sessions.close();
  });

  test(
    'closing a signed-in session does not start its remaining uploads',
    () async {
      final repository = BatchFixture()..uploadGate = Completer<String>();
      final sessions = AttachmentUploadSessions(repository);
      final cubit = sessions.forConversation('first');
      cubit.enqueueFile(repository.file('a'));
      cubit.enqueueFile(repository.file('b'));
      await Future<void>.delayed(Duration.zero);
      final firstId = cubit.state.items.first.id;
      await sessions.close();
      repository.uploadGate!.complete(firstId);
      await Future<void>.delayed(Duration.zero);
      expect(repository.uploads.containsKey('b'), isFalse);
    },
  );

  test(
    'a queued item can be cancelled without stopping another upload',
    () async {
      final repository = BatchFixture()..uploadGate = Completer<String>();
      final cubit = AttachmentBatchCubit(repository, 'thread');
      cubit.enqueueFile(repository.file('a'));
      cubit.enqueueFile(repository.file('b'));
      await Future<void>.delayed(Duration.zero);
      final first = cubit.state.items.first.id;
      final second = cubit.state.items.last.id;
      await cubit.cancelItem(second);
      expect(cubit.state.items.map((item) => item.id), [first]);
      repository.uploadGate!.complete(first);
      await Future<void>.delayed(Duration.zero);
      expect(repository.uploads.containsKey('b'), isFalse);
      expect(cubit.state.items.single.status, AttachmentBatchItemStatus.sent);
      await cubit.close();
    },
  );

  test(
    'retrying one failed item preserves its id and does not resend others',
    () async {
      final repository = BatchFixture()..fail.add('b');
      final cubit = AttachmentBatchCubit(repository, 'thread');
      cubit.enqueuePhotos(const [
        GalleryPhoto('a', null),
        GalleryPhoto('b', null),
        GalleryPhoto('c', null),
      ]);
      await Future<void>.delayed(Duration.zero);
      expect(cubit.state.status, AttachmentBatchStatus.error);
      final id = cubit.state.items[1].id;
      await cubit.retryItem(id);
      expect(repository.uploads['a']!.length, 1);
      expect(repository.uploads['c']!.length, 1);
      expect(repository.uploads['b'], [id, id]);
      await cubit.close();
    },
  );

  test('failed cleanup is retained and can be retried', () async {
    final repository = BatchFixture()
      ..uploadGate = Completer<String>()
      ..cleanupFails = true;
    final cubit = AttachmentBatchCubit(repository, 'thread');
    cubit.enqueuePhotos(const [GalleryPhoto('a', null)]);
    await Future<void>.delayed(Duration.zero);
    final id = cubit.state.items.single.id;
    await cubit.cancelItem(id);
    expect(cubit.state.items.single.cleanupFailed, isTrue);
    repository.cleanupFails = false;
    await cubit.retryItem(id);
    expect(cubit.state.items, isEmpty);
    expect(repository.cleanupCalls, 2);
    await cubit.close();
  });

  test('a cancelled picker cannot upload when it returns late', () async {
    final repository = BatchFixture()
      ..pickGate['a'] = Completer<PickedAttachment?>();
    final cubit = AttachmentBatchCubit(repository, 'thread');
    cubit.enqueuePhotos(const [GalleryPhoto('a', null)]);
    await cubit.cancelItem(cubit.state.items.single.id);
    repository.pickGate['a']!.complete(repository.file('a'));
    await Future<void>.delayed(Duration.zero);
    expect(repository.uploads, isEmpty);
    await cubit.close();
  });

  test('a photo that finishes during cancellation remains sent', () async {
    final repository = BatchFixture()
      ..uploadGate = Completer<String>()
      ..alreadySent = true;
    final cubit = AttachmentBatchCubit(repository, 'thread');
    cubit.enqueuePhotos(const [GalleryPhoto('a', null)]);
    await Future<void>.delayed(Duration.zero);
    await cubit.cancelItem(cubit.state.items.single.id);
    expect(cubit.state.items.single.status, AttachmentBatchItemStatus.sent);
    await cubit.close();
  });
}
