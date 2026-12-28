import 'package:shared_preferences/shared_preferences.dart';
import 'package:tsuishin/features/settings/models/app_theme.dart';
import 'package:tsuishin/features/settings/models/app_accent.dart';

class AppearanceRepository {
  const AppearanceRepository({this.preferences});

  final SharedPreferencesAsync? preferences;
  SharedPreferencesAsync get _store => preferences ?? SharedPreferencesAsync();

  Future<AppTheme> read() async =>
      AppTheme.restore(await _store.getString('appearance.theme'));

  Future<void> save(AppTheme theme) =>
      _store.setString('appearance.theme', theme.name);
  Future<AppAccent> readAccent() async =>
      AppAccent.restore(await _store.getString('appearance.accent'));

  Future<void> saveAccent(AppAccent accent) =>
      _store.setString('appearance.accent', accent.name);
}
