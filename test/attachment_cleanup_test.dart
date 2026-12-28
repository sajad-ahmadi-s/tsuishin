import 'package:flutter_test/flutter_test.dart';
import 'package:tsuishin/features/attachments/cubit/attachment_cleanup_cubit.dart';
import 'package:tsuishin/features/attachments/data/attachment_repository.dart';
import 'package:tsuishin/features/direct_messages/cubit/direct_thread_cubit.dart';
import 'package:tsuishin/features/direct_messages/data/direct_message_repository.dart';
import 'package:tsuishin/features/direct_messages/models/direct_message.dart';

final class CleanupFixture implements AttachmentRepository {
  bool fail = true;
  int deletedCalls = 0;
  @override
  Future<void> cleanupExpired() async {
    if (fail) throw Exception('offline');
  }

  @override
  Future<void> cleanupDeleted({
    required String conversationId,
    required String attachmentId,
  }) async {
    deletedCalls++;
    if (fail) throw Exception('offline');
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

final class MessagesFixture
    implements DirectMessageRepository, DirectDeletionRepository {
  bool deleted = false;
  @override
  Future<List<DirectMessage>> messages(
    String conversationId, {
    int? before,
    int? after,
  }) async => [
    DirectMessage(
      'file',
      1,
      'me',
      'file.txt',
      DateTime.utc(2026),
      attachment: const DirectAttachment(
        objectPath: 'path',
        fileName: 'file.txt',
        contentType: 'text/plain',
        sizeBytes: 1,
      ),
      deleted: deleted,
    ),
  ];
  @override
  Future<void> deleteMessage(String conversationId, String messageId) async {
    deleted = true;
  }

  @override
  Future<List<String>> deletedMessageIds(String conversationId) async =>
      deleted ? ['file'] : [];
  @override
  Stream<void> watchChanges({String? conversationId}) => const Stream.empty();
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  test('abandoned cleanup reports failure and can be retried', () async {
    final repository = CleanupFixture();
    final cubit = AttachmentCleanupCubit(repository);
    await cubit.run();
    expect(cubit.state.status, AttachmentCleanupStatus.error);
    repository.fail = false;
    await cubit.run();
    expect(cubit.state.status, AttachmentCleanupStatus.success);
    await cubit.close();
  });

  test(
    'deleted attachment cleanup failure is retained and can be retried',
    () async {
      final repository = CleanupFixture();
      final cubit = DirectThreadCubit(
        MessagesFixture(),
        'thread',
        attachments: repository,
      );
      await cubit.refresh();
      await cubit.deleteMessage('file');
      await Future<void>.delayed(Duration.zero);
      expect(cubit.state.failedAttachmentCleanupIds, ['file']);
      expect(cubit.state.messages.single.deleted, isTrue);
      repository.fail = false;
      await cubit.cleanupAttachment('file');
      expect(cubit.state.failedAttachmentCleanupIds, isEmpty);
      expect(repository.deletedCalls, 2);
      await cubit.close();
    },
  );
}
