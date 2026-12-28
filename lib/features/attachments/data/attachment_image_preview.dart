import 'dart:ui' as ui;

import 'package:tsuishin/features/attachments/models/picked_attachment.dart';

/// Creates a small, uncropped preview while retaining the original image bytes.
Future<PickedAttachment> withImagePreview(PickedAttachment file) async {
  if (!file.contentType.startsWith('image/')) return file;
  ui.ImmutableBuffer? buffer;
  ui.ImageDescriptor? descriptor;
  ui.Codec? codec;
  ui.Image? image;
  try {
    buffer = await ui.ImmutableBuffer.fromUint8List(file.bytes);
    descriptor = await ui.ImageDescriptor.encoded(buffer);
    final width = descriptor.width;
    final height = descriptor.height;
    const maxSize = 128;
    final targetWidth = width >= height
        ? maxSize
        : (maxSize * width / height).round().clamp(1, maxSize);
    final targetHeight = height >= width
        ? maxSize
        : (maxSize * height / width).round().clamp(1, maxSize);
    codec = await descriptor.instantiateCodec(
      targetWidth: targetWidth,
      targetHeight: targetHeight,
    );
    image = (await codec.getNextFrame()).image;
    final data = await image.toByteData(format: ui.ImageByteFormat.png);
    if (data == null) return file;
    return PickedAttachment(
      name: file.name,
      caption: file.caption,
      contentType: file.contentType,
      bytes: file.bytes,
      width: width,
      height: height,
      preview: data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes),
    );
  } on Exception {
    // Some image formats cannot be decoded on this platform; they remain sendable.
    return file;
  } finally {
    image?.dispose();
    codec?.dispose();
    descriptor?.dispose();
    buffer?.dispose();
  }
}
