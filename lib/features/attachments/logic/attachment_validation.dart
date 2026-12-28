import 'dart:typed_data';

import 'package:mime/mime.dart';
import 'package:tsuishin/features/attachments/models/picked_attachment.dart';

const attachmentMaxBytes = 20 * 1024 * 1024;

PickedAttachment validatedGalleryAttachment(String? title, Uint8List bytes) {
  try {
    return validatedAttachment(title ?? '', bytes);
  } on AttachmentPickException catch (error) {
    if (error.reason != AttachmentPickFailure.invalidName) rethrow;
    return validatedAttachment('photo', bytes);
  }
}

PickedAttachment validatedAttachment(String sourceName, Uint8List bytes) {
  final name = sourceName.split(RegExp(r'[/\\]')).last.trim();
  if (name.isEmpty ||
      name.runes.length > 160 ||
      RegExp(r'[\x00-\x1f\x7f]').hasMatch(name)) {
    throw const AttachmentPickException(AttachmentPickFailure.invalidName);
  }
  if (bytes.isEmpty) {
    throw const AttachmentPickException(AttachmentPickFailure.empty);
  }
  if (bytes.length > attachmentMaxBytes) {
    throw const AttachmentPickException(AttachmentPickFailure.tooLarge);
  }
  final mime =
      lookupMimeType(name, headerBytes: bytes) ?? 'application/octet-stream';
  return PickedAttachment(name: name, contentType: mime, bytes: bytes);
}
