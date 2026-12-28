import 'dart:typed_data';

Uint8List? inlineProfilePhoto(String? reference) =>
    reference != null && reference.startsWith('data:image/')
    ? UriData.parse(reference).contentAsBytes()
    : null;
