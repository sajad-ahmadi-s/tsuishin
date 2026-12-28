import 'dart:typed_data';

import 'package:tsuishin/features/profile/models/profile_photo.dart';

ProfilePhoto? validatedProfilePhoto(Uint8List bytes) {
  if (bytes.isEmpty || bytes.length > 5 * 1024 * 1024) return null;
  if (bytes.length >= 3 &&
      bytes[0] == 255 &&
      bytes[1] == 216 &&
      bytes[2] == 255) {
    return ProfilePhoto(bytes, ProfilePhotoFormat.jpeg);
  }
  const png = [137, 80, 78, 71, 13, 10, 26, 10];
  if (bytes.length >= 8 &&
      List.generate(8, (i) => bytes[i] == png[i]).every((value) => value)) {
    return ProfilePhoto(bytes, ProfilePhotoFormat.png);
  }
  if (bytes.length >= 12 &&
      String.fromCharCodes(bytes.sublist(0, 4)) == 'RIFF' &&
      String.fromCharCodes(bytes.sublist(8, 12)) == 'WEBP') {
    return ProfilePhoto(bytes, ProfilePhotoFormat.webp);
  }
  return null;
}
