import 'package:photo_manager/photo_manager.dart';
import 'package:tsuishin/features/attachments/models/gallery_photo.dart';

abstract interface class GalleryRepository {
  Future<List<GalleryPhoto>?> recent();
}

final class NativeGalleryRepository implements GalleryRepository {
  const NativeGalleryRepository();

  @override
  Future<List<GalleryPhoto>?> recent() async {
    final permission = await PhotoManager.requestPermissionExtend(
      requestOption: const PermissionRequestOption(
        androidPermission: AndroidPermission(
          type: RequestType.common,
          mediaLocation: false,
        ),
      ),
    );
    if (!permission.hasAccess) return null;
    final albums = await PhotoManager.getAssetPathList(
      type: RequestType.common,
      onlyAll: true,
    );
    if (albums.isEmpty) return const [];
    final assets = await albums.first.getAssetListPaged(page: 0, size: 60);
    final photos = await Future.wait(
      assets.map((asset) async {
        const previewSize = 128;
        final width = asset.width;
        final height = asset.height;
        final size = width > 0 && height > 0
            ? ThumbnailSize(
                width >= height
                    ? previewSize
                    : (previewSize * width / height).round().clamp(
                        1,
                        previewSize,
                      ),
                height >= width
                    ? previewSize
                    : (previewSize * height / width).round().clamp(
                        1,
                        previewSize,
                      ),
              )
            : const ThumbnailSize.square(previewSize);
        final thumbnail = await asset.thumbnailDataWithSize(size);
        return GalleryPhoto(
          asset.id,
          thumbnail?.asUnmodifiableView(),
          width: asset.width,
          height: asset.height,
          isVideo: asset.type == AssetType.video,
        );
      }),
    );
    return List.unmodifiable(photos);
  }
}
