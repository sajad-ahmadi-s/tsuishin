part of 'attachment_batch_cubit.dart';

enum AttachmentBatchStatus { initial, loading, success, error }

@MappableClass(generateMethods: GenerateMethods.copy)
final class AttachmentBatchState with AttachmentBatchStateMappable {
  const AttachmentBatchState({
    this.status = AttachmentBatchStatus.initial,
    this.items = const [],
  });
  final AttachmentBatchStatus status;
  final List<AttachmentBatchItem> items;
}
