import 'dart:convert';
import 'dart:typed_data';

bool isVisualAttachment(String? contentType) =>
    contentType?.startsWith('image/') == true ||
    contentType?.startsWith('video/') == true;

Uint8List? decodeAttachmentPreview(String? encoded) {
  if (encoded == null || encoded.isEmpty || encoded.length > 131072) {
    return null;
  }
  try {
    return base64Decode(encoded);
  } on FormatException {
    return null;
  }
}
