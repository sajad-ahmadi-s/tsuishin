import 'dart:typed_data';

enum ProfilePhotoFormat { jpeg, png, webp }

class ProfilePhoto {
  const ProfilePhoto(this.bytes, this.format);
  final Uint8List bytes;
  final ProfilePhotoFormat format;
}
