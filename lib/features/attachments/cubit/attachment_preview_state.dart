part of 'attachment_preview_cubit.dart';

enum AttachmentPreviewStatus { initial, loading, success, error }

@MappableClass(generateMethods: GenerateMethods.copy)
final class AttachmentPreviewState with AttachmentPreviewStateMappable {
  const AttachmentPreviewState({
    this.status = AttachmentPreviewStatus.initial,
    this.bytes,
    this.received = 0,
    this.total = 0,
    this.revision = 0,
    this.saving = false,
    this.saveFailed = false,
  });

  final AttachmentPreviewStatus status;
  final Uint8List? bytes;
  final int received;
  final int total;
  final int revision;
  final bool saving;
  final bool saveFailed;
}
