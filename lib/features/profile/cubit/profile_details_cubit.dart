import 'package:dart_mappable/dart_mappable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tsuishin/features/profile/models/profile_details.dart';
import 'package:tsuishin/features/profile/data/cached_profile_repository.dart';

part 'profile_details_state.dart';
part 'profile_details_cubit.mapper.dart';

final class ProfileDetailsCubit extends Cubit<ProfileDetailsState> {
  ProfileDetailsCubit(this._repository, this._accountId)
    : super(const ProfileDetailsState());

  final ProfileDetailsRepository _repository;
  final String _accountId;

  Future<void> load() async {
    if (isClosed) return;
    if (state.details == null) {
      emit(const ProfileDetailsState(status: ProfileDetailsStatus.loading));
    }
    final repository = _repository;
    if (repository is LocalProfileDetailsReader && state.details == null) {
      final cached = await (repository as LocalProfileDetailsReader)
          .cachedDetails(_accountId);
      if (isClosed) return;
      if (cached != null) {
        emit(
          ProfileDetailsState(
            status: ProfileDetailsStatus.success,
            details: cached,
          ),
        );
      }
    }
    final baseline = state.details;
    try {
      final details = await _repository.readDetails(_accountId);
      if (!isClosed &&
          identical(state.details, baseline) &&
          details != baseline) {
        emit(
          ProfileDetailsState(
            status: ProfileDetailsStatus.success,
            details: details,
          ),
        );
      }
    } on Exception {
      if (isClosed) return;
      final discardShared = repository is LocalProfileDetailsReader &&
          !(repository as LocalProfileDetailsReader).canKeepCachedDetails(_accountId) &&
          identical(state.details, baseline);
      if (state.details == null || discardShared) {
        emit(const ProfileDetailsState(status: ProfileDetailsStatus.error));
      }
    }
  }

  void update(ProfileDetails details) {
    if (isClosed || state.status == ProfileDetailsStatus.loading) return;
    emit(
      state.copyWith(details: details, status: ProfileDetailsStatus.success),
    );
  }

  Future<void> save() async {
    final details = state.details;
    if (isClosed ||
        details == null ||
        state.status == ProfileDetailsStatus.loading) {
      return;
    }
    if (!validProfileDetails(details, DateTime.now())) {
      emit(state.copyWith(status: ProfileDetailsStatus.invalid));
      return;
    }
    emit(state.copyWith(status: ProfileDetailsStatus.loading));
    try {
      await _repository.saveDetails(details);
      if (!isClosed) emit(state.copyWith(status: ProfileDetailsStatus.saved));
    } on Exception {
      if (!isClosed) emit(state.copyWith(status: ProfileDetailsStatus.error));
    }
  }
}

bool validProfileDetails(ProfileDetails details, DateTime today) {
  final date = details.birthDate;
  final day = DateTime(today.year, today.month, today.day);
  return (details.bio?.trim().length ?? 0) <= 160 &&
      (date == null || (!date.isBefore(DateTime(1900)) && !date.isAfter(day)));
}
