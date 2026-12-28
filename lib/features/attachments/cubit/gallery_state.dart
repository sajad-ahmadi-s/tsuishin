part of 'gallery_cubit.dart';

enum GalleryStatus { initial, loading, success, denied, error }

@MappableClass(generateMethods: GenerateMethods.copy)
final class GalleryState with GalleryStateMappable {
  const GalleryState({
    this.status = GalleryStatus.initial,
    this.photos = const [],
    this.selectedIds = const [],
    this.selectionLimitReached = false,
  });
  final GalleryStatus status;
  final List<GalleryPhoto> photos;
  final List<String> selectedIds;
  final bool selectionLimitReached;
}
