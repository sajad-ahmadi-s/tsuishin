import 'package:tsuishin/features/authentication/cubit/authentication_cubit.dart';

import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tsuishin/app/tsuishin_app.dart';
import 'package:tsuishin/features/authentication/data/authentication_repository.dart';

class FixtureAuthentication implements AuthenticationRepository {
  FixtureAuthentication({this.accountId});

  String? accountId;
  bool rejectSignIn = false;
  int attempts = 0;
  Completer<RegistrationResult>? registration;
  final changes = StreamController<String?>.broadcast();

  @override
  Stream<String?> watchAccount() async* {
    yield accountId;
    yield* changes.stream;
  }

  void switchTo(String? id) {
    accountId = id;
    changes.add(id);
  }

  @override
  Future<void> signIn(String email, String password) async {
    if (rejectSignIn) throw const FormatException('Fixture rejected sign-in');
    switchTo('fixture-account');
  }

  @override
  Future<RegistrationResult> register(
    String name,
    String email,
    String password,
  ) async {
    attempts++;
    return await (registration?.future ??
        Future.value(RegistrationResult.confirmationRequired));
  }

  @override
  Future<void> signOut() async => switchTo(null);
}

void main() {
  final binding = TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() {
    binding.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
  });
  tearDown(binding.platformDispatcher.clearAccessibilityFeaturesTestValue);

  test(
    'registration guards pending requests and allows retry after failure',
    () async {
      final auth = FixtureAuthentication();
      final cubit = AuthenticationCubit(auth);
      addTearDown(cubit.close);
      await cubit.stream.firstWhere((s) => s.hasRestored);
      cubit.selectMode(true);
      Future<void> submit() =>
          cubit.register('Aya', 'aya@example.test', 'example-pass');
      auth.registration = Completer();
      final pending = submit();
      await submit();
      expect(auth.attempts, 1);
      auth.registration!.completeError(const FormatException());
      await pending;
      expect(cubit.state.status, AuthenticationStatus.error);
      auth.registration = Completer();
      final retry = submit();
      auth.registration!.complete(RegistrationResult.signedIn);
      await retry;
      expect(cubit.state.accountId, isNull);
      final session = cubit.stream.firstWhere((s) => s.accountId != null);
      auth.switchTo('aya');
      expect((await session).accountId, 'aya');
      expect(auth.attempts, 2);
    },
  );

  testWidgets(
    'registration validates, preserves email and waits for confirmation',
    (tester) async {
      final auth = FixtureAuthentication();
      await tester.pumpWidget(TsuishinApp(repository: auth));
      await tester.pumpAndSettle();
      final fields = find.byType(TextField);
      Future<void> press(String label) async {
        await tester.ensureVisible(find.text(label));
        await tester.pumpAndSettle();
        await tester.tap(find.text(label));
        await tester.pumpAndSettle();
      }

      await tester.enterText(fields.first, 'aya@example.test');
      await tester.enterText(fields.last, 'old-password');
      await press('Register');
      expect(fields, findsNWidgets(3));
      expect(tester.widget<TextField>(fields.last).controller!.text, isEmpty);
      await press('Create account');
      expect(auth.attempts, 0);
      expect(find.textContaining('valid email'), findsOneWidget);
      await press('Login');
      expect(find.textContaining('valid email'), findsNothing);
      await press('Register');
      await tester.enterText(fields.first, 'Aya');
      await tester.enterText(fields.last, 'new-password');
      await press('Create account');
      expect(auth.attempts, 1);
      expect(find.textContaining('Check your email'), findsOneWidget);
      expect(find.text('Sign in'), findsOneWidget);
      expect(
        tester.widget<TextField>(fields.first).controller!.text,
        'aya@example.test',
      );
      expect(tester.widget<TextField>(fields.last).controller!.text, isEmpty);
    },
  );

  testWidgets('Missing config shows setup instructions', (tester) async {
    await tester.pumpWidget(const TsuishinApp());
    expect(find.textContaining('--dart-define-from-file='), findsOneWidget);
  });

  testWidgets('Sign-in failure allows retry and sign-out', (tester) async {
    final auth = FixtureAuthentication()..rejectSignIn = true;
    await tester.pumpWidget(TsuishinApp(repository: auth));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, 'demo@example.test');
    await tester.enterText(find.byType(TextField).last, 'fixture-password');
    await tester.ensureVisible(find.text('Sign in'));
    await tester.tap(find.text('Sign in'));
    await tester.pumpAndSettle();
    expect(
      find.textContaining('authentication request failed'),
      findsOneWidget,
    );

    auth.rejectSignIn = false;
    await tester.ensureVisible(find.text('Sign in'));
    await tester.tap(find.text('Sign in'));
    await tester.pumpAndSettle();
    expect(find.text("You're signed in."), findsOneWidget);

    await tester.tap(find.text('Sign out'));
    await tester.pumpAndSettle();
    expect(find.text('Sign in'), findsOneWidget);
    expect(find.text('fixture-password'), findsNothing);
    await tester.pumpWidget(const SizedBox());
    await auth.changes.close();
  });

  testWidgets('Restores session and clears routes on account change', (
    tester,
  ) async {
    final auth = FixtureAuthentication(accountId: 'first-account');
    await tester.pumpWidget(TsuishinApp(repository: auth));
    await tester.pumpAndSettle();
    final navigator = tester.state<NavigatorState>(
      find.byKey(const ValueKey<String?>('first-account')),
    );
    unawaited(
      navigator.push<void>(
        MaterialPageRoute(
          builder: (_) => const Scaffold(body: Text('Account route')),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Account route'), findsOneWidget);

    auth.switchTo('second-account');
    await tester.pumpAndSettle();
    expect(find.text('Account route'), findsNothing);
    expect(find.text('Sign out'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
    await auth.changes.close();
  });
}
