part of 'attachment_cubit.dart';

enum AttachmentStatus { initial, loading, success, error }

enum AttachmentOperation { none, picking, uploading, cancelling }

enum AttachmentTab { gallery, file, camera }

enum AttachmentFailure { picker, empty, tooLarge, invalidName, upload, cleanup }

@MappableClass(generateMethods: GenerateMethods.copy)
final class AttachmentState with AttachmentStateMappable {
  const AttachmentState({
    this.status = AttachmentStatus.initial,
    this.operation = AttachmentOperation.none,
    this.file,
    this.id,
    this.transferred = 0,
    this.attempted = false,
    this.failure,
    this.revision = 0,
    this.tab = AttachmentTab.gallery,
    this.selectedFiles = const [],
  });

  final AttachmentStatus status;
  final AttachmentOperation operation;
  final PickedAttachment? file;
  final String? id;
  final int transferred;
  final bool attempted;
  final AttachmentFailure? failure;
  final int revision;
  final AttachmentTab tab;
  final List<PickedAttachment> selectedFiles;
}
