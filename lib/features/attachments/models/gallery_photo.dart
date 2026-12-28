import 'dart:typed_data';

final class GalleryPhoto {
  const GalleryPhoto(
    this.id,
    this.thumbnail, {
    this.width,
    this.height,
    this.isVideo = false,
  });

  final String id;
  final Uint8List? thumbnail;
  final int? width;
  final int? height;
  final bool isVideo;
}
