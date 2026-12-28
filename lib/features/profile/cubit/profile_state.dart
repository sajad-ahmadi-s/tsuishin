part of 'profile_cubit.dart';

enum ProfilePhotoStatus { initial, loading, success, error }

enum ProfilePhotoError { invalid, unavailable, cleanup }

enum ProfileStatus { initial, loading, success, error }

@MappableClass()
class ProfileState with ProfileStateMappable {
  const ProfileState({
    this.status = ProfileStatus.initial,
    this.profile,
    this.invalidName = false,
    this.saved = false,
    this.photoStatus = ProfilePhotoStatus.initial,
    this.photoError,
    this.cleanupPath,
  });
  final ProfileStatus status;
  final ProfilePhotoStatus photoStatus;
  final ProfilePhotoError? photoError;
  final String? cleanupPath;
  final UserProfile? profile;
  final bool invalidName;
  final bool saved;
}
