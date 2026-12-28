import 'dart:typed_data';
import 'package:tsuishin/features/profile/logic/profile_photo_validation.dart';
import 'package:dart_mappable/dart_mappable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tsuishin/features/profile/data/profile_repository.dart';
import 'package:tsuishin/features/profile/data/cached_profile_repository.dart';
import 'package:tsuishin/features/profile/models/user_profile.dart';
import 'package:tsuishin/features/profile/logic/profile_name.dart';

part 'profile_state.dart';
part 'profile_cubit.mapper.dart';

class ProfileCubit extends Cubit<ProfileState> {
  ProfileCubit(this._repository) : super(const ProfileState());
  final ProfileRepository _repository;

  Future<void> load() async {
    if (isClosed) return;
    if (state.profile == null) {
      emit(state.copyWith(status: ProfileStatus.loading));
    }
    final repository = _repository;
    if (repository is LocalProfileReader && state.profile == null) {
      final cached = await (repository as LocalProfileReader).cachedProfile();
      if (isClosed) return;
      if (cached != null) {
        emit(state.copyWith(status: ProfileStatus.success, profile: cached));
      }
    }
    final baseline = state.profile;
    try {
      final profile = await _repository.read();
      if (!isClosed &&
          identical(state.profile, baseline) &&
          (baseline == null || !sameProfile(baseline, profile))) {
        emit(state.copyWith(status: ProfileStatus.success, profile: profile));
      }
    } on Exception {
      if (!isClosed && state.profile == null) {
        emit(state.copyWith(status: ProfileStatus.error));
      }
    }
  }

  Future<void> save(String input) async {
    if (isClosed ||
        state.status == ProfileStatus.loading ||
        state.photoStatus == ProfilePhotoStatus.loading) {
      return;
    }
    final name = validatedProfileName(input);
    if (name == null) {
      emit(state.copyWith(invalidName: true));
      return;
    }
    emit(
      state.copyWith(
        status: ProfileStatus.loading,
        invalidName: false,
        saved: false,
      ),
    );
    try {
      final profile = await _repository.updateName(name);
      if (!isClosed) {
        emit(
          state.copyWith(
            status: ProfileStatus.success,
            profile: profile,
            saved: true,
          ),
        );
      }
    } on Exception {
      if (!isClosed) emit(state.copyWith(status: ProfileStatus.error));
    }
  }

  Future<void> changePhoto({
    Future<Uint8List?> Function(Uint8List)? adjust,
  }) async {
    if (isClosed ||
        state.photoStatus == ProfilePhotoStatus.loading ||
        state.status == ProfileStatus.loading ||
        state.cleanupPath != null) {
      return;
    }
    emit(
      state.copyWith(photoStatus: ProfilePhotoStatus.loading, photoError: null),
    );
    try {
      final picked = await _repository.pickPhoto();
      if (isClosed) return;
      final bytes = picked == null || adjust == null
          ? picked
          : await adjust(picked);
      if (isClosed) return;
      if (bytes == null) {
        emit(state.copyWith(photoStatus: ProfilePhotoStatus.initial));
        return;
      }
      final photo = validatedProfilePhoto(bytes);
      if (photo == null) {
        emit(
          state.copyWith(
            photoStatus: ProfilePhotoStatus.error,
            photoError: ProfilePhotoError.invalid,
          ),
        );
        return;
      }
      final profile = await _repository.uploadPhoto(photo);
      if (!isClosed) {
        emit(
          state.copyWith(
            profile: profile,
            photoStatus: ProfilePhotoStatus.success,
          ),
        );
      }
    } on ProfilePhotoTooLargeException {
      if (!isClosed) {
        emit(
          state.copyWith(
            photoStatus: ProfilePhotoStatus.error,
            photoError: ProfilePhotoError.invalid,
          ),
        );
      }
    } on ProfilePhotoCleanupException catch (error) {
      if (!isClosed) {
        emit(
          state.copyWith(
            profile: error.profile,
            cleanupPath: error.path,
            photoStatus: ProfilePhotoStatus.error,
            photoError: ProfilePhotoError.cleanup,
          ),
        );
      }
    } on Exception {
      if (!isClosed) {
        emit(
          state.copyWith(
            photoStatus: ProfilePhotoStatus.error,
            photoError: ProfilePhotoError.unavailable,
          ),
        );
      }
    }
  }

  Future<void> removePhoto() async {
    if (isClosed ||
        state.photoStatus == ProfilePhotoStatus.loading ||
        state.status == ProfileStatus.loading ||
        state.cleanupPath != null) {
      return;
    }
    emit(
      state.copyWith(photoStatus: ProfilePhotoStatus.loading, photoError: null),
    );
    try {
      final profile = await _repository.removePhoto();
      if (!isClosed) {
        emit(
          state.copyWith(
            profile: profile,
            photoStatus: ProfilePhotoStatus.success,
          ),
        );
      }
    } on ProfilePhotoCleanupException catch (error) {
      if (!isClosed) {
        emit(
          state.copyWith(
            profile: error.profile,
            cleanupPath: error.path,
            photoStatus: ProfilePhotoStatus.error,
            photoError: ProfilePhotoError.cleanup,
          ),
        );
      }
    } on Exception {
      if (!isClosed) {
        emit(
          state.copyWith(
            photoStatus: ProfilePhotoStatus.error,
            photoError: ProfilePhotoError.unavailable,
          ),
        );
      }
    }
  }

  Future<void> retryPhotoCleanup() async {
    final path = state.cleanupPath;
    if (isClosed ||
        path == null ||
        state.photoStatus == ProfilePhotoStatus.loading) {
      return;
    }
    emit(
      state.copyWith(photoStatus: ProfilePhotoStatus.loading, photoError: null),
    );
    try {
      await _repository.deletePhoto(path);
      if (!isClosed) {
        emit(
          state.copyWith(
            cleanupPath: null,
            photoStatus: ProfilePhotoStatus.success,
          ),
        );
      }
    } on Exception {
      if (!isClosed) {
        emit(
          state.copyWith(
            photoStatus: ProfilePhotoStatus.error,
            photoError: ProfilePhotoError.cleanup,
          ),
        );
      }
    }
  }
}
