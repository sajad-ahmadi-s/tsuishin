import 'package:camera/camera.dart';
import 'package:tsuishin/features/attachments/data/attachment_image_preview.dart';
import 'package:tsuishin/features/attachments/logic/attachment_validation.dart';
import 'package:tsuishin/features/attachments/models/picked_attachment.dart';

abstract interface class CameraPreviewRepository {
  Future<int> start();
  Future<void> stop();
}

abstract interface class CameraCaptureRepository {
  Future<PickedAttachment> capture();
}

final class NativeCameraPreviewRepository
    implements CameraPreviewRepository, CameraCaptureRepository {
  CameraController? _controller;
  int _revision = 0;

  @override
  Future<int> start() async {
    final revision = ++_revision;
    final previous = _controller;
    _controller = null;
    if (previous != null) await previous.dispose();
    if (revision != _revision) {
      throw CameraException('previewCancelled', 'Preview cancelled');
    }
    final cameras = await availableCameras();
    final back = cameras
        .where((item) => item.lensDirection == CameraLensDirection.back)
        .firstOrNull;
    if (back == null || revision != _revision) {
      throw CameraException('cameraUnavailable', 'Rear camera unavailable');
    }
    final controller = CameraController(
      back,
      ResolutionPreset.low,
      enableAudio: false,
    );
    _controller = controller;
    try {
      await controller.initialize();
      if (revision != _revision) {
        throw CameraException('previewCancelled', 'Preview cancelled');
      }
      return controller.cameraId;
    } on Exception {
      if (identical(_controller, controller)) _controller = null;
      await controller.dispose();
      rethrow;
    }
  }

  @override
  Future<PickedAttachment> capture() async {
    final controller = _controller;
    if (controller == null || !controller.value.isInitialized) {
      throw CameraException('cameraUnavailable', 'Camera unavailable');
    }
    final picture = await controller.takePicture();
    return withImagePreview(
      validatedAttachment(picture.name, await picture.readAsBytes()),
    );
  }

  @override
  Future<void> stop() async {
    _revision++;
    final controller = _controller;
    _controller = null;
    if (controller != null) await controller.dispose();
  }
}
