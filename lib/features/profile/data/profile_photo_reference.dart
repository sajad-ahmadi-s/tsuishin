import 'package:supabase_flutter/supabase_flutter.dart';

const profilePhotoBucket = 'profile-photos';
const _prefix = 'storage://profile-photos/';

String profilePhotoReference(String path) => '$_prefix$path';
String? profilePhotoPath(String? reference) =>
    reference != null && reference.startsWith(_prefix)
    ? reference.substring(_prefix.length)
    : null;

Future<String?> profilePhotoUrl(
  SupabaseClient client,
  String? reference,
) async {
  final path = profilePhotoPath(reference);
  if (path == null) return reference;
  return client.storage.from(profilePhotoBucket).createSignedUrl(path, 3600);
}
