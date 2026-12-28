import 'dart:typed_data';

import 'package:tsuishin/core/storage/avatar_cache.dart';
import 'package:tsuishin/core/storage/local_account_cache.dart';
import 'package:tsuishin/features/profile/data/profile_repository.dart';
import 'package:tsuishin/features/profile/models/profile_details.dart';
import 'package:tsuishin/features/profile/models/profile_photo.dart';
import 'package:tsuishin/features/profile/models/user_profile.dart';

abstract interface class LocalProfileReader {
  Future<UserProfile?> cachedProfile();
}

abstract interface class LocalProfileDetailsReader {
  Future<ProfileDetails?> cachedDetails(String accountId);
  bool canKeepCachedDetails(String accountId);
}

bool sameProfile(UserProfile a, UserProfile b) =>
    a.id == b.id &&
    a.displayName == b.displayName &&
    (a.avatarUrl == null ? null : avatarCacheKey(a.avatarUrl!)) ==
        (b.avatarUrl == null ? null : avatarCacheKey(b.avatarUrl!));

final class CachedProfileRepository
    implements
        ProfileRepository,
        ProfileDetailsRepository,
        LocalProfileReader,
        LocalProfileDetailsReader {
  CachedProfileRepository(
    this.remote,
    this.details,
    this.cache,
    this.accountId,
  );

  final ProfileRepository remote;
  final ProfileDetailsRepository details;
  final LocalAccountCache cache;
  final String accountId;
  int _revision = 0;

  @override
  Future<UserProfile?> cachedProfile() => cache.profile(accountId);

  @override
  Future<ProfileDetails?> cachedDetails(String id) =>
      id == accountId ? cache.details(id) : cache.sharedDetails(accountId, id);

  @override
  bool canKeepCachedDetails(String id) => id == accountId;

  @override
  Future<UserProfile> read() async {
    final revision = _revision;
    final profile = await remote.read();
    if (revision == _revision) await cache.saveProfile(accountId, profile);
    return profile;
  }

  Future<UserProfile> _saveProfile(Future<UserProfile> operation) async {
    _revision++;
    try {
      final profile = await operation;
      await cache.saveProfile(accountId, profile);
      return profile;
    } on ProfilePhotoCleanupException catch (error) {
      await cache.saveProfile(accountId, error.profile);
      rethrow;
    } finally {
      _revision++;
    }
  }

  @override
  Future<UserProfile> updateName(String name) =>
      _saveProfile(remote.updateName(name));

  @override
  Future<Uint8List?> pickPhoto() => remote.pickPhoto();

  @override
  Future<UserProfile> uploadPhoto(ProfilePhoto photo) =>
      _saveProfile(remote.uploadPhoto(photo));

  @override
  Future<UserProfile> removePhoto() => _saveProfile(remote.removePhoto());

  @override
  Future<void> deletePhoto(String path) => remote.deletePhoto(path);

  @override
  Future<ProfileDetails> readDetails(String id) async {
    final revision = _revision;
    try {
      final result = await details.readDetails(id);
      if (revision == _revision) {
        if (id == accountId) {
          await cache.saveDetails(id, result);
        } else {
          await cache.saveSharedDetails(accountId, id, result);
        }
      }
      return result;
    } on Exception {
      if (id != accountId) await cache.removeSharedDetails(accountId, id);
      rethrow;
    }
  }

  @override
  Future<void> saveDetails(ProfileDetails value) async {
    _revision++;
    try {
      await details.saveDetails(value);
      await cache.saveDetails(accountId, value);
    } finally {
      _revision++;
    }
  }
}
