import 'package:ui_kit/ui_kit.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tsuishin/app/paper_theme.dart';
import 'package:tsuishin/features/profile/widgets/profile_details_section.dart';
import 'package:tsuishin/l10n/app_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tsuishin/features/profile/cubit/profile_details_cubit.dart';
import 'package:tsuishin/features/profile/models/profile_details.dart';

final class _DetailsRepository implements ProfileDetailsRepository {
  ProfileDetails details = const ProfileDetails(email: 'owner@example.test');
  bool fail = false;
  int saves = 0;

  @override
  Future<ProfileDetails> readDetails(String accountId) async {
    if (fail) throw Exception('Unavailable');
    return details;
  }

  @override
  Future<void> saveDetails(ProfileDetails details) async {
    if (fail) throw Exception('Unavailable');
    saves++;
    this.details = details;
  }
}

void main() {
  testWidgets('birthday wheel edits only after explicit confirmation', (
    tester,
  ) async {
    final repo = _DetailsRepository();
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (context, child) => UiTheme(data: paperLight, child: child!),
        home: Scaffold(
          body: SingleChildScrollView(
            child: ProfileDetailsSection(
              repository: repo,
              accountId: 'owner',
              editable: true,
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final choose = find.text('Choose birthday');
    final labels = MaterialLocalizations.of(tester.element(choose));
    await tester.tap(choose);
    await tester.pumpAndSettle();
    await tester.tap(find.text(labels.cancelButtonLabel));
    await tester.pumpAndSettle();
    expect(choose, findsOneWidget);
    await tester.tap(choose);
    await tester.pumpAndSettle();
    await tester.tap(find.text(labels.okButtonLabel));
    await tester.pumpAndSettle();
    expect(find.text('Remove birthday'), findsOneWidget);
    expect(repo.saves, 0);
  });

  test('validates dates and bio length', () {
    final today = DateTime(2026, 12, 22);
    expect(
      validProfileDetails(ProfileDetails(birthDate: today), today),
      isTrue,
    );
    expect(
      validProfileDetails(ProfileDetails(birthDate: DateTime(2027)), today),
      isFalse,
    );
    expect(
      validProfileDetails(ProfileDetails(birthDate: DateTime(1899)), today),
      isFalse,
    );
    expect(validProfileDetails(ProfileDetails(bio: 'a' * 161), today), isFalse);
  });

  test('loads, saves consent and preserves edits when saving fails', () async {
    final repository = _DetailsRepository();
    final cubit = ProfileDetailsCubit(repository, 'owner');
    await cubit.load();
    expect(cubit.state.status, ProfileDetailsStatus.success);
    final updated = cubit.state.details!.copyWith(
      birthDate: DateTime(1995, 5, 1),
      shareBirthDate: true,
    );
    cubit.update(updated);
    repository.fail = true;
    await cubit.save();
    expect(cubit.state.status, ProfileDetailsStatus.error);
    expect(cubit.state.details, same(updated));
    repository.fail = false;
    await cubit.save();
    expect(cubit.state.status, ProfileDetailsStatus.saved);
    expect(repository.details.shareBirthDate, isTrue);
    expect(repository.details.shareEmail, isFalse);
    await cubit.close();
  });

  test('invalid details are not saved', () async {
    final repository = _DetailsRepository();
    final cubit = ProfileDetailsCubit(repository, 'owner');
    await cubit.load();
    cubit.update(cubit.state.details!.copyWith(bio: 'a' * 161));
    await cubit.save();
    expect(cubit.state.status, ProfileDetailsStatus.invalid);
    expect(repository.saves, 0);
    await cubit.close();
  });
}
