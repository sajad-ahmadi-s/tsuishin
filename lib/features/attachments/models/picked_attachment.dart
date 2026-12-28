import 'dart:typed_data';

enum AttachmentSource { gallery, camera, file }

enum AttachmentPickFailure { invalidName, empty, tooLarge }

final class AttachmentPickException implements Exception {
  const AttachmentPickException(this.reason);
  final AttachmentPickFailure reason;
}

final class PickedAttachment {
  PickedAttachment({
    required this.name,
    required this.contentType,
    required Uint8List bytes,
    this.width,
    this.height,
    this.preview,
    this.caption,
  }) : bytes = Uint8List.fromList(bytes).asUnmodifiableView();

  final String name;
  final String contentType;
  final Uint8List bytes;
  final int? width;
  final int? height;
  final Uint8List? preview;
  final String? caption;

  PickedAttachment withCaption(String? value) => PickedAttachment(
    name: name,
    contentType: contentType,
    bytes: bytes,
    width: width,
    height: height,
    preview: preview,
    caption: value,
  );
}
