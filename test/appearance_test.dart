import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tsuishin/app/app_theme_data.dart';
import 'package:tsuishin/app/paper_theme.dart';
import 'package:tsuishin/app/tsuishin_app.dart';
import 'package:tsuishin/app/widgets/branding/paper_background.dart';
import 'package:tsuishin/features/authentication/data/demo_authentication_repository.dart';
import 'package:tsuishin/features/direct_messages/data/demo_direct_message_repository.dart';
import 'package:tsuishin/features/settings/cubit/appearance_cubit.dart';
import 'package:tsuishin/features/settings/data/appearance_repository.dart';
import 'package:tsuishin/features/settings/models/app_accent.dart';
import 'package:tsuishin/features/settings/models/app_theme.dart';
import 'package:tsuishin/app/widgets/navigation/chat_navigation_bar.dart';
import 'package:ui_kit/ui_kit.dart';

class _PreferenceBehavior {
  bool failRead = false;
  bool failWrite = false;
  Completer<void>? writeGate;
}

class _PreferenceStore implements SharedPreferencesAsync {
  final values = <String, String>{};
  final behavior = _PreferenceBehavior();

  @override
  Future<String?> getString(String key) async {
    if (behavior.failRead) throw Exception('read failed');
    return values[key];
  }

  @override
  Future<void> setString(String key, String value) async {
    final gate = behavior.writeGate;
    behavior.writeGate = null;
    if (gate != null) await gate.future;
    if (behavior.failWrite) throw Exception('write failed');
    values[key] = value;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  final binding = TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() {
    binding.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
  });
  tearDown(binding.platformDispatcher.clearAccessibilityFeaturesTestValue);

  testWidgets('settings theme applies and restores in a new app session', (
    tester,
  ) async {
    final preferences = _PreferenceStore();
    final appearance = AppearanceCubit(
      AppearanceRepository(preferences: preferences),
    );
    await appearance.restore();
    final auth = DemoAuthenticationRepository();
    await auth.signIn(
      DemoAuthenticationRepository.email,
      DemoAuthenticationRepository.password,
    );
    await tester.pumpWidget(
      TsuishinApp(
        appearance: appearance,
        repository: auth,
        directMessages: DemoDirectMessageRepository.new,
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Theme'));
    await tester.pumpAndSettle();
    await appearance.select(AppTheme.paper);
    await tester.pumpAndSettle();
    final preview = tester.getRect(find.byType(PaperBackground));
    final back = tester.getRect(find.byType(ChatBackButton));
    final question = tester.getRect(find.text('Tea after work?'));
    final answer = tester.getRect(find.text('See you at six!'));
    for (final theme in AppTheme.values) {
      await appearance.select(theme);
      await tester.pumpAndSettle();
      expect(
        tester.getRect(find.byType(PaperBackground)),
        preview,
        reason: theme.name,
      );
      expect(tester.getRect(find.byType(ChatBackButton)), back);
      expect(tester.getRect(find.text('Tea after work?')), question);
      expect(tester.getRect(find.text('See you at six!')), answer);
      expect(
        tester.getRect(find.text('9:42')).bottom,
        closeTo(answer.bottom, 1),
      );
      final time = tester.widget<Text>(find.text('9:42'));
      final fill = MessageColors.outgoingOf(tester.element(find.text('9:42')));
      expect(fill.a, 1, reason: theme.name);
      final background = fill.computeLuminance();
      final foreground = time.style!.color!.computeLuminance();
      final contrast = foreground > background
          ? (foreground + .05) / (background + .05)
          : (background + .05) / (foreground + .05);
      expect(contrast, greaterThanOrEqualTo(4.5), reason: theme.name);
      expect(
        UiTheme.of(tester.element(find.text('Theme'))).colors.cream0,
        appThemeData(theme).colors.cream0,
      );
    }
    await tester.tap(find.text('System'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Midnight'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Midnight'));
    await tester.pumpAndSettle();
    expect(preferences.values['appearance.theme'], 'midnight');
    expect(
      Theme.of(tester.element(find.text('Theme'))).brightness,
      Brightness.dark,
    );
    await tester.pumpWidget(const SizedBox());
    await appearance.close();
    final restored = AppearanceCubit(
      AppearanceRepository(preferences: preferences),
    );
    await restored.restore();
    expect(restored.state.theme, AppTheme.midnight);
    await restored.close();
  });

  test('unknown stored theme falls back to system', () {
    expect(AppTheme.restore('removed-theme'), AppTheme.system);
  });
  test(
    'accent and theme persist independently across repository recreation',
    () async {
      final store = _PreferenceStore()..values['appearance.theme'] = 'mist';
      final cubit = AppearanceCubit(AppearanceRepository(preferences: store));
      await cubit.restore();
      expect(cubit.state.theme, AppTheme.mist);
      expect(cubit.state.accent, AppAccent.themeDefault);
      await cubit.selectAccent(AppAccent.green);
      expect(store.values['appearance.theme'], 'mist');
      expect(store.values['appearance.accent'], 'green');
      await cubit.select(AppTheme.midnight);
      expect(cubit.state.accent, AppAccent.green);
      await cubit.close();
      final restored = AppearanceCubit(
        AppearanceRepository(preferences: store),
      );
      await restored.restore();
      expect(restored.state.theme, AppTheme.midnight);
      expect(restored.state.accent, AppAccent.green);
      await restored.selectAccent(AppAccent.themeDefault);
      expect(restored.state.theme, AppTheme.midnight);
      expect(store.values['appearance.theme'], 'midnight');
      expect(store.values['appearance.accent'], 'themeDefault');
      await restored.close();
    },
  );

  test(
    'missing and unknown stored accent preserve the existing theme',
    () async {
      final store = _PreferenceStore()
        ..values.addAll({
          'appearance.theme': 'rose',
          'appearance.accent': 'removed-color',
        });
      final cubit = AppearanceCubit(AppearanceRepository(preferences: store));
      await cubit.restore();
      expect(cubit.state.theme, AppTheme.rose);
      expect(cubit.state.accent, AppAccent.themeDefault);
      expect(AppAccent.restore(null), AppAccent.themeDefault);
      await cubit.close();
    },
  );

  test('failed accent and theme writes preserve confirmed values and retry the intended choice', () async {
    final store = _PreferenceStore();
    final cubit = AppearanceCubit(AppearanceRepository(preferences: store));
    await cubit.restore();
    await cubit.selectAccent(AppAccent.teal);
    store.behavior.failWrite = true;
    final statuses = <AppearanceStatus>[];
    final subscription = cubit.stream.listen(
      (state) => statuses.add(state.status),
    );
    await cubit.selectAccent(AppAccent.violet);
    expect(cubit.state.accent, AppAccent.teal);
    expect(cubit.state.failedAccent, AppAccent.violet);
    expect(cubit.state.status, AppearanceStatus.error);
    store.behavior.failWrite = false;
    await cubit.retry();
    expect(cubit.state.accent, AppAccent.violet);
    expect(cubit.state.failedAccent, isNull);
    store.behavior.failWrite = true;
    await cubit.select(AppTheme.charcoal);
    expect(cubit.state.theme, AppTheme.system);
    expect(cubit.state.accent, AppAccent.violet);
    expect(cubit.state.failedTheme, AppTheme.charcoal);
    store.behavior.failWrite = false;
    await cubit.retry();
    expect(cubit.state.theme, AppTheme.charcoal);
    expect(cubit.state.accent, AppAccent.violet);
    await Future<void>.delayed(Duration.zero);
    expect(statuses.take(4), [
      AppearanceStatus.loading,
      AppearanceStatus.error,
      AppearanceStatus.loading,
      AppearanceStatus.success,
    ]);
    await subscription.cancel();
    await cubit.close();
  });

  test('restore failures are explicit and retriable', () async {
    final store = _PreferenceStore()..behavior.failRead = true;
    final cubit = AppearanceCubit(AppearanceRepository(preferences: store));
    await cubit.restore();
    expect(cubit.state.status, AppearanceStatus.error);
    store.behavior.failRead = false;
    await cubit.retry();
    expect(cubit.state.status, AppearanceStatus.success);
    await cubit.close();
  });

  test('in-flight accent write blocks overlapping changes and ignores completion after close', () async {
    final store = _PreferenceStore();
    final cubit = AppearanceCubit(AppearanceRepository(preferences: store));
    await cubit.restore();
    final gate = Completer<void>();
    store.behavior.writeGate = gate;
    final saving = cubit.selectAccent(AppAccent.coral);
    await cubit.select(AppTheme.sand);
    await cubit.restore();
    expect(cubit.state.theme, AppTheme.system);
    expect(cubit.state.status, AppearanceStatus.loading);
    await cubit.close();
    gate.complete();
    await saving;
    expect(store.values['appearance.accent'], 'coral');
    expect(store.values['appearance.theme'], isNull);
  });

  test('every accent preserves theme surfaces and readable action colors', () {
    double contrast(Color a, Color b) {
      final x = a.computeLuminance();
      final y = b.computeLuminance();
      return x > y ? (x + .05) / (y + .05) : (y + .05) / (x + .05);
    }

    for (final theme in AppTheme.values) {
      final base = appThemeData(theme);
      for (final accent in AppAccent.values) {
        final chosen = appThemeData(theme, accent: accent);
        final colors = chosen.colors;
        expect(colors.cream0, base.colors.cream0);
        expect(colors.cream1, base.colors.cream1);
        expect(colors.ink0, base.colors.ink0);
        expect(colors.success, base.colors.success);
        expect(colors.terracotta, base.colors.terracotta);
        expect(
          contrast(colors.primaryFill, colors.onPrimary),
          greaterThanOrEqualTo(4.5),
        );
        if (accent != AppAccent.themeDefault) {
          expect(
            contrast(colors.primary, colors.cream0),
            greaterThanOrEqualTo(4.5),
          );
          expect(
            contrast(colors.primary, colors.cream1),
            greaterThanOrEqualTo(4.5),
          );
        } else {
          expect(colors.primary, base.colors.primary);
        }
      }
    }
  });

  testWidgets(
    'settings accent applies, survives a theme change and restores on reopen',
    (tester) async {
      final store = _PreferenceStore();
      final appearance = AppearanceCubit(
        AppearanceRepository(preferences: store),
      );
      await appearance.restore();
      final auth = DemoAuthenticationRepository();
      await auth.signIn(
        DemoAuthenticationRepository.email,
        DemoAuthenticationRepository.password,
      );
      await tester.pumpWidget(
        TsuishinApp(
          appearance: appearance,
          repository: auth,
          directMessages: DemoDirectMessageRepository.new,
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Settings'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Accent color'));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Green'));
      await tester.tap(find.text('Green'));
      await tester.pumpAndSettle();
      expect(store.values['appearance.accent'], 'green');
      final picker = find.text('Green');
      expect(
        find.descendant(
          of: find
              .ancestor(of: picker, matching: find.byType(UiPressable))
              .first,
          matching: find.byType(UiIcon),
        ),
        findsOneWidget,
      );
      final colors = UiTheme.of(tester.element(picker)).colors;
      expect(
        Theme.of(tester.element(picker)).colorScheme.primary,
        colors.primaryFill,
      );
      await tester.tap(find.byType(ChatBackButton));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Theme'));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('System'));
      await tester.tap(find.text('System'));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Midnight'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Midnight'));
      await tester.pumpAndSettle();
      expect(appearance.state.accent, AppAccent.green);
      expect(appearance.state.theme, AppTheme.midnight);
      await tester.pumpWidget(const SizedBox());
      await appearance.close();
      final restored = AppearanceCubit(
        AppearanceRepository(preferences: store),
      );
      await restored.restore();
      await tester.pumpWidget(
        TsuishinApp(
          appearance: restored,
          repository: auth,
          directMessages: DemoDirectMessageRepository.new,
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Settings'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Accent color'));
      await tester.pumpAndSettle();
      expect(restored.state.accent.name, 'green');
      expect(
        UiTheme.of(tester.element(find.text('Green'))).colors.primary,
        appThemeData(AppTheme.midnight, accent: AppAccent.green).colors.primary,
      );
      await tester.pumpWidget(const SizedBox());
      await restored.close();
    },
  );

  testWidgets(
    'system brightness retains accent in UI kit and Material themes',
    (tester) async {
      final appearance = AppearanceCubit(
        AppearanceRepository(preferences: _PreferenceStore()),
      );
      await appearance.restore();
      await appearance.selectAccent(AppAccent.violet);
      binding.platformDispatcher.platformBrightnessTestValue = Brightness.light;
      addTearDown(binding.platformDispatcher.clearPlatformBrightnessTestValue);
      await tester.pumpWidget(TsuishinApp(appearance: appearance));
      await tester.pumpAndSettle();
      final page = find.byType(Scaffold);
      expect(
        UiTheme.of(tester.element(page)).colors.primary,
        appThemeData(AppTheme.paper, accent: AppAccent.violet).colors.primary,
      );
      binding.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
      await tester.pumpAndSettle();
      final colors = UiTheme.of(tester.element(page)).colors;
      expect(
        colors.primary,
        paperDarkTheme.withAccent(Color(AppAccent.violet.argb!)).colors.primary,
      );
      expect(
        Theme.of(tester.element(page)).colorScheme.primary,
        colors.primaryFill,
      );
      expect(appearance.state.accent, AppAccent.violet);
      await tester.pumpWidget(const SizedBox());
      await appearance.close();
    },
  );
}
