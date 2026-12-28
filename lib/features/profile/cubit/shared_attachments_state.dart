part of 'shared_attachments_cubit.dart';

enum SharedAttachmentsStatus { initial, loading, refreshing, success, error }

@MappableClass(generateMethods: GenerateMethods.copy)
final class SharedAttachmentsState with SharedAttachmentsStateMappable {
  const SharedAttachmentsState({
    this.status = SharedAttachmentsStatus.initial,
    this.category = SharedAttachmentCategory.photos,
    this.items = const [],
    this.hasMusic = false,
    this.hasMore = false,
    this.initialized = false,
  });

  final SharedAttachmentsStatus status;
  final SharedAttachmentCategory category;
  final List<SharedAttachment> items;
  final bool hasMusic;
  final bool hasMore;
  final bool initialized;
}
