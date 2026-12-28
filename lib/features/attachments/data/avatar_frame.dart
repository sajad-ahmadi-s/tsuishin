import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

/// The cropper renders the transformed square in the center of its canvas.
/// Remove only the margins, preserving transparent pixels inside the frame.
Future<Uint8List> avatarFrame(Uint8List canvasBytes) async {
  final codec = await ui.instantiateImageCodec(canvasBytes);
  try {
    final source = (await codec.getNextFrame()).image;
    try {
      if (source.width == source.height && source.width <= 1024) {
        return canvasBytes;
      }
      final side = math.min(source.width, source.height);
      final size = math.min(1024, side);
      final recorder = ui.PictureRecorder();
      ui.Canvas(recorder).drawImageRect(
        source,
        ui.Rect.fromCenter(
          center: ui.Offset(source.width / 2, source.height / 2),
          width: side.toDouble(),
          height: side.toDouble(),
        ),
        ui.Rect.fromLTWH(0, 0, size.toDouble(), size.toDouble()),
        ui.Paint()..filterQuality = ui.FilterQuality.medium,
      );
      final picture = recorder.endRecording();
      try {
        final image = await picture.toImage(size, size);
        try {
          final data = await image.toByteData(format: ui.ImageByteFormat.png);
          if (data == null) {
            throw const FormatException('Avatar encoding failed');
          }
          return data.buffer.asUint8List(
            data.offsetInBytes,
            data.lengthInBytes,
          );
        } finally {
          image.dispose();
        }
      } finally {
        picture.dispose();
      }
    } finally {
      source.dispose();
    }
  } finally {
    codec.dispose();
  }
}
