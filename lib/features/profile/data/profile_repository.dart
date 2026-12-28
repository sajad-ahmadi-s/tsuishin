import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, TargetPlatform, kIsWeb;

import 'dart:typed_data';
import 'dart:convert';

import 'package:image_picker/image_picker.dart';
import 'package:tsuishin/features/profile/data/profile_photo_reference.dart';
import 'package:tsuishin/features/profile/models/profile_photo.dart';
import 'package:tsuishin/features/profile/logic/profile_photo_id.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:tsuishin/features/profile/models/user_profile.dart';
import 'package:tsuishin/features/profile/models/profile_details.dart';
import 'package:tsuishin/features/authentication/data/demo_authentication_repository.dart';

abstract interface class ProfileRepository {
  Future<UserProfile> read();
  Future<UserProfile> updateName(String name);
  Future<Uint8List?> pickPhoto();
  Future<UserProfile> uploadPhoto(ProfilePhoto photo);
  Future<UserProfile> removePhoto();
  Future<void> deletePhoto(String path);
}

typedef ProfileRepositoryFactory = ProfileRepository Function(String accountId);

class SupabaseProfileRepository
    implements ProfileRepository, ProfileDetailsRepository {
  SupabaseProfileRepository(
    this._client,
    this._accountId, {
    ImagePicker? picker,
  }) : _picker = picker ?? ImagePicker();
  final ImagePicker _picker;
  final SupabaseClient _client;
  final String _accountId;

  @override
  Future<ProfileDetails> readDetails(String accountId) async {
    final row = await _client
        .rpc('read_profile_details', params: {'target_id': accountId})
        .single();
    return ProfileDetails(
      email: row['email'] as String?,
      birthDate: row['birth_date'] == null
          ? null
          : DateTime.parse(row['birth_date'] as String),
      bio: row['bio'] as String?,
      shareEmail: row['share_email'] as bool,
      shareBirthDate: row['share_birth_date'] as bool,
      shareBio: row['share_bio'] as bool,
    );
  }

  @override
  Future<void> saveDetails(ProfileDetails details) => _client.rpc<void>(
    'save_profile_details',
    params: {
      'new_birth_date': details.birthDate?.toIso8601String().split('T').first,
      'new_bio': details.bio,
      'allow_email': details.shareEmail,
      'allow_birth_date': details.shareBirthDate,
      'allow_bio': details.shareBio,
    },
  );

  @override
  Future<UserProfile> read() async {
    final row = await _client
        .from('profiles')
        .select('id,display_name,avatar_url')
        .eq('id', _accountId)
        .single();
    return UserProfile(
      row['id'] as String,
      row['display_name'] as String,
      await profilePhotoUrl(_client, row['avatar_url'] as String?),
    );
  }

  @override
  Future<UserProfile> updateName(String name) async {
    final row = await _client
        .from('profiles')
        .update({'display_name': name})
        .eq('id', _accountId)
        .select('id,display_name,avatar_url')
        .single();
    return UserProfile(
      row['id'] as String,
      row['display_name'] as String,
      await profilePhotoUrl(_client, row['avatar_url'] as String?),
    );
  }

  @override
  Future<Uint8List?> pickPhoto() async {
    XFile? recovered;
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      final lost = await _picker.retrieveLostData();
      if (lost.exception != null) throw lost.exception!;
      recovered = lost.files?.firstOrNull;
    }
    final file =
        recovered ??
        await _picker.pickImage(
          source: ImageSource.gallery,
          maxWidth: 1024,
          maxHeight: 1024,
          imageQuality: 85,
          requestFullMetadata: false,
        );
    if (file == null) return null;
    if (await file.length() > 5 * 1024 * 1024) {
      throw const ProfilePhotoTooLargeException();
    }
    return file.readAsBytes();
  }

  @override
  Future<UserProfile> uploadPhoto(ProfilePhoto photo) async {
    final previousRow = await _client
        .from('profiles')
        .select('avatar_url')
        .eq('id', _accountId)
        .single();
    final previousPath = profilePhotoPath(previousRow['avatar_url'] as String?);
    final previous = await read();
    final id = newProfilePhotoId();
    final extension = photo.format == ProfilePhotoFormat.jpeg
        ? 'jpg'
        : photo.format.name;
    final path = '$_accountId/$id.$extension';
    try {
      await _client.storage
          .from(profilePhotoBucket)
          .uploadBinary(
            path,
            photo.bytes,
            fileOptions: FileOptions(contentType: 'image/${photo.format.name}'),
          );
    } on Exception {
      try {
        await deletePhoto(path);
      } on Exception {
        throw ProfilePhotoCleanupException(previous, path);
      }
      rethrow;
    }
    try {
      await _client.rpc<void>(
        'set_profile_photo',
        params: {'object_path': path},
      );
    } on Exception {
      // An interrupted response may follow a committed update. Confirm the
      // reference before deleting the new object as compensation.
      final current = await _client
          .from('profiles')
          .select('avatar_url')
          .eq('id', _accountId)
          .single();
      if (current['avatar_url'] != profilePhotoReference(path)) {
        try {
          await deletePhoto(path);
        } on Exception {
          throw ProfilePhotoCleanupException(previous, path);
        }
        rethrow;
      }
    }
    final updated = await read();
    if (previousPath != null) {
      try {
        await deletePhoto(previousPath);
      } on Exception {
        throw ProfilePhotoCleanupException(updated, previousPath);
      }
    }
    return updated;
  }

  @override
  Future<UserProfile> removePhoto() async {
    final row = await _client
        .from('profiles')
        .select('avatar_url')
        .eq('id', _accountId)
        .single();
    final oldPath = profilePhotoPath(row['avatar_url'] as String?);
    try {
      await _client.rpc<void>(
        'set_profile_photo',
        params: {'object_path': null},
      );
    } on Exception {
      final current = await _client
          .from('profiles')
          .select('avatar_url')
          .eq('id', _accountId)
          .single();
      if (current['avatar_url'] != null) rethrow;
    }
    final updated = await read();
    if (oldPath != null) {
      try {
        await deletePhoto(oldPath);
      } on Exception {
        throw ProfilePhotoCleanupException(updated, oldPath);
      }
    }
    return updated;
  }

  @override
  Future<void> deletePhoto(String path) async {
    await _client.storage.from(profilePhotoBucket).remove([path]);
  }
}

class DemoProfileRepository
    implements ProfileRepository, ProfileDetailsRepository {
  DemoProfileRepository(String accountId)
    : _profile = UserProfile(accountId, 'Mina Rahimi', null);
  UserProfile _profile;
  ProfileDetails _details = const ProfileDetails(
    email: DemoAuthenticationRepository.email,
  );

  @override
  Future<ProfileDetails> readDetails(String accountId) async =>
      accountId == _profile.id ? _details : const ProfileDetails();

  @override
  Future<void> saveDetails(ProfileDetails details) async {
    _details = details;
  }

  @override
  Future<UserProfile> read() async => _profile;
  @override
  Future<UserProfile> updateName(String name) async =>
      _profile = UserProfile(_profile.id, name, _profile.avatarUrl);

  @override
  Future<Uint8List?> pickPhoto() async {
    final file = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      maxWidth: 1024,
      maxHeight: 1024,
      imageQuality: 85,
      requestFullMetadata: false,
    );
    return file?.readAsBytes();
  }

  @override
  Future<UserProfile> uploadPhoto(ProfilePhoto photo) async =>
      _profile = UserProfile(
        _profile.id,
        _profile.displayName,
        'data:image/${photo.format.name};base64,${base64Encode(photo.bytes)}',
      );
  @override
  Future<UserProfile> removePhoto() async =>
      _profile = UserProfile(_profile.id, _profile.displayName, null);
  @override
  Future<void> deletePhoto(String path) async {}
}

class ProfilePhotoTooLargeException implements Exception {
  const ProfilePhotoTooLargeException();
}

class ProfilePhotoCleanupException implements Exception {
  const ProfilePhotoCleanupException(this.profile, this.path);
  final UserProfile profile;
  final String path;
}
