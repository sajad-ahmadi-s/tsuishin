import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tsuishin/app/tsuishin_app.dart';
import 'package:tsuishin/features/authentication/data/demo_authentication_repository.dart';
import 'package:ui_kit/ui_kit.dart';

void main() {
  final binding = TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() {
    binding.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
  });
  tearDown(binding.platformDispatcher.clearAccessibilityFeaturesTestValue);

  testWidgets('password visibility toggles without losing the password', (
    tester,
  ) async {
    await tester.pumpWidget(
      TsuishinApp(repository: DemoAuthenticationRepository()),
    );
    await tester.pumpAndSettle();
    final password = find.byType(TextField).last;
    expect(find.byType(UiEyeVisibilityIcon), findsOneWidget);
    await tester.enterText(password, 'demo-password');
    expect(tester.widget<TextField>(password).obscureText, isTrue);
    await tester.tap(find.byTooltip('Show password'));
    await tester.pumpAndSettle();
    final visible = tester.widget<TextField>(password);
    expect(visible.obscureText, isFalse);
    expect(visible.autocorrect, isFalse);
    expect(visible.enableSuggestions, isFalse);
    expect(visible.controller!.text, 'demo-password');
    await tester.tap(find.byTooltip('Hide password'));
    await tester.pumpAndSettle();
    expect(tester.widget<TextField>(password).obscureText, isTrue);
  });

  testWidgets('Demo login fits a narrow dark screen with larger text', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(320, 568));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final platform = tester.binding.platformDispatcher;
    platform.platformBrightnessTestValue = Brightness.dark;
    platform.textScaleFactorTestValue = 2;
    addTearDown(platform.clearPlatformBrightnessTestValue);
    addTearDown(platform.clearTextScaleFactorTestValue);

    await tester.pumpWidget(
      TsuishinApp(repository: DemoAuthenticationRepository()),
    );
    await tester.pumpAndSettle();

    expect(find.byType(UiTextEntry), findsNWidgets(2));
    final login = find.text('Sign in');
    await tester.ensureVisible(login);
    expect(login.hitTestable(), findsOneWidget);
    expect(Theme.of(tester.element(login)).brightness, Brightness.dark);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Demo account signs in with the documented credentials', (
    tester,
  ) async {
    await tester.pumpWidget(
      TsuishinApp(repository: DemoAuthenticationRepository()),
    );
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField).first, 'demo@example.test');
    await tester.enterText(find.byType(TextField).last, 'wrong-password');
    await tester.ensureVisible(find.text('Sign in'));
    await tester.tap(find.text('Sign in'));
    await tester.pumpAndSettle();
    expect(
      find.textContaining('authentication request failed'),
      findsOneWidget,
    );

    await tester.enterText(find.byType(TextField).last, 'tsuishin-demo');
    await tester.ensureVisible(find.text('Sign in'));
    await tester.tap(find.text('Sign in'));
    await tester.pumpAndSettle();
    expect(find.text("You're signed in."), findsOneWidget);

    await tester.tap(find.text('Sign out'));
    await tester.pumpAndSettle();
    expect(find.text('Sign in'), findsOneWidget);
  });
}
