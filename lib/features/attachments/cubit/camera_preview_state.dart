part of 'camera_preview_cubit.dart';

enum CameraPreviewStatus { initial, loading, success, error }

@MappableClass()
final class CameraPreviewState with CameraPreviewStateMappable {
  const CameraPreviewState({
    this.status = CameraPreviewStatus.initial,
    this.textureId,
    this.revision = 0,
  });
  final CameraPreviewStatus status;
  final int? textureId;
  final int revision;
}
