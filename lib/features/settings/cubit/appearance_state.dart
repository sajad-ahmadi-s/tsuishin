part of 'appearance_cubit.dart';

enum AppearanceStatus { initial, loading, success, error }

@MappableClass()
class AppearanceState with AppearanceStateMappable {
  const AppearanceState({
    this.theme = AppTheme.system,
    this.accent = AppAccent.themeDefault,
    this.failedTheme,
    this.failedAccent,
    this.status = AppearanceStatus.initial,
  });
  final AppTheme theme;
  final AppAccent accent;
  final AppTheme? failedTheme;
  final AppAccent? failedAccent;
  final AppearanceStatus status;
}
