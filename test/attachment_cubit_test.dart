import 'dart:async';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:tsuishin/features/attachments/cubit/attachment_cubit.dart';
import 'package:tsuishin/features/attachments/data/attachment_repository.dart';
import 'package:tsuishin/features/attachments/models/attachment_transfer.dart';
import 'package:tsuishin/features/attachments/models/picked_attachment.dart';

class AttachmentFixture implements AttachmentRepository {
  PickedAttachment? file = PickedAttachment(
    name: 'photo.png',
    contentType: 'image/png',
    bytes: Uint8List.fromList([1, 2, 3]),
  );
  Completer<PickedAttachment?>? pickGate;
  final ids = <String>[];
  Completer<String>? gate;
  AttachmentCancellation? cancellation;
  AttachmentProgress? progress;
  bool failCleanup = false;
  bool alreadySent = false;

  @override
  Future<PickedAttachment?> pick(AttachmentSource source) async =>
      pickGate == null ? file : pickGate!.future;

  @override
  Future<String> upload({
    required String conversationId,
    required String attachmentId,
    required PickedAttachment file,
    required AttachmentCancellation cancellation,
    required AttachmentProgress onProgress,
  }) {
    ids.add(attachmentId);
    this.cancellation = cancellation;
    progress = onProgress;
    gate = Completer<String>();
    return gate!.future;
  }

  @override
  Future<AttachmentCancelResult> cancelUpload({
    required String conversationId,
    required String attachmentId,
    PickedAttachment? file,
  }) async {
    cancellation?.cancel();
    if (gate != null && !gate!.isCompleted) {
      gate!.completeError(
        const AttachmentTransferException(AttachmentTransferFailure.cancelled),
      );
    }
    if (failCleanup) throw Exception('cleanup failed');
    return alreadySent
        ? AttachmentCancelResult.alreadySent
        : AttachmentCancelResult.cancelled;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  test('upload reports progress and retries with the same identity', () async {
    final repository = AttachmentFixture();
    final cubit = AttachmentCubit(repository, 'thread');
    addTearDown(cubit.close);
    await cubit.pick(AttachmentSource.gallery);
    final id = cubit.state.id;
    expect(id, isNotNull);
    final sending = cubit.send();
    repository.progress!(2, 3);
    expect(cubit.state.transferred, 2);
    repository.gate!.completeError(Exception('network'));
    await sending;
    expect(cubit.state.failure, AttachmentFailure.upload);
    final retry = cubit.send();
    repository.gate!.complete(id);
    await retry;
    expect(repository.ids, [id, id]);
    expect(cubit.state.status, AttachmentStatus.success);
  });

  test('cancellation waits for cleanup and exposes cleanup failure', () async {
    final repository = AttachmentFixture()..failCleanup = true;
    final cubit = AttachmentCubit(repository, 'thread');
    addTearDown(cubit.close);
    await cubit.pick(AttachmentSource.file);
    final sending = cubit.send();
    await cubit.cancel();
    await sending;
    expect(cubit.state.failure, AttachmentFailure.cleanup);
    expect(repository.cancellation!.isCancelled, isTrue);
    repository.failCleanup = false;
    await cubit.cancel();
    expect(cubit.state.status, AttachmentStatus.initial);
    expect(cubit.state.file, isNull);
  });
  test('cancelled picker cannot restore a late selection', () async {
    final repository = AttachmentFixture()
      ..pickGate = Completer<PickedAttachment?>();
    final cubit = AttachmentCubit(repository, 'thread');
    addTearDown(cubit.close);
    final picking = cubit.pick(AttachmentSource.gallery);
    await cubit.cancel();
    repository.pickGate!.complete(repository.file);
    await picking;
    expect(cubit.state.file, isNull);
    expect(cubit.state.status, AttachmentStatus.initial);
  });
  test(
    'a cancellation racing a completed send reports the sent result',
    () async {
      final repository = AttachmentFixture()..alreadySent = true;
      final cubit = AttachmentCubit(repository, 'thread');
      addTearDown(cubit.close);
      await cubit.pick(AttachmentSource.file);
      final sending = cubit.send();
      await cubit.cancel();
      await sending;
      expect(cubit.state.status, AttachmentStatus.success);
      expect(cubit.state.operation, AttachmentOperation.uploading);
    },
  );
}
