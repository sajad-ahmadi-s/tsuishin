part of 'attachment_cleanup_cubit.dart';

enum AttachmentCleanupStatus { initial, loading, success, error }

@MappableClass()
final class AttachmentCleanupState with AttachmentCleanupStateMappable {
  const AttachmentCleanupState({this.status = AttachmentCleanupStatus.initial});

  final AttachmentCleanupStatus status;
}
