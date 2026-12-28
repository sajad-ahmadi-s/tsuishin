import '../models/media_caption.dart';
import '../models/picked_attachment.dart';
import 'attachment_image_preview.dart';

Future<PickedAttachment> editMediaImage(
  PickedAttachment file,
  MediaEdit edit,
) async {
  final bytes = edit.rendered;
  if (bytes == null || !file.contentType.startsWith('image/')) return file;
  final name = file.name.replaceFirst(RegExp(r'\.[^.]+$'), '');
  final rendered = await withImagePreview(
    PickedAttachment(
      name: '$name.png',
      contentType: 'image/png',
      bytes: bytes,
      caption: file.caption,
    ),
  );
  if (rendered.width == null) {
    throw const FormatException('Invalid edited image');
  }
  return rendered;
}
