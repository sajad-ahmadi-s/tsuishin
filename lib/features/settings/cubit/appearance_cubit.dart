import 'package:dart_mappable/dart_mappable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tsuishin/features/settings/data/appearance_repository.dart';
import 'package:tsuishin/features/settings/models/app_theme.dart';
import 'package:tsuishin/features/settings/models/app_accent.dart';

part 'appearance_state.dart';
part 'appearance_cubit.mapper.dart';

class AppearanceCubit extends Cubit<AppearanceState> {
  AppearanceCubit(this._repository) : super(const AppearanceState());

  final AppearanceRepository _repository;

  Future<void> restore() async {
    if (isClosed || state.status == AppearanceStatus.loading) return;
    emit(
      state.copyWith(
        status: AppearanceStatus.loading,
        failedTheme: null,
        failedAccent: null,
      ),
    );
    try {
      final theme = await _repository.read();
      final accent = await _repository.readAccent();
      if (!isClosed) {
        emit(
          state.copyWith(
            theme: theme,
            accent: accent,
            status: AppearanceStatus.success,
          ),
        );
      }
    } on Exception {
      if (!isClosed) emit(state.copyWith(status: AppearanceStatus.error));
    }
  }

  Future<void> select(AppTheme theme) async {
    if (isClosed || state.status == AppearanceStatus.loading) return;
    emit(
      state.copyWith(
        status: AppearanceStatus.loading,
        failedTheme: null,
        failedAccent: null,
      ),
    );
    try {
      await _repository.save(theme);
      if (!isClosed) {
        emit(state.copyWith(theme: theme, status: AppearanceStatus.success));
      }
    } on Exception {
      if (!isClosed) {
        emit(
          state.copyWith(status: AppearanceStatus.error, failedTheme: theme),
        );
      }
    }
  }

  Future<void> selectAccent(AppAccent accent) async {
    if (isClosed || state.status == AppearanceStatus.loading) return;
    emit(
      state.copyWith(
        status: AppearanceStatus.loading,
        failedTheme: null,
        failedAccent: null,
      ),
    );
    try {
      await _repository.saveAccent(accent);
      if (!isClosed) {
        emit(state.copyWith(accent: accent, status: AppearanceStatus.success));
      }
    } on Exception {
      if (!isClosed) {
        emit(
          state.copyWith(status: AppearanceStatus.error, failedAccent: accent),
        );
      }
    }
  }

  Future<void> retry() {
    final accent = state.failedAccent;
    if (accent != null) return selectAccent(accent);
    final theme = state.failedTheme;
    if (theme != null) return select(theme);
    return restore();
  }
}
