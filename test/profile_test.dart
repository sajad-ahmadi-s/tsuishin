import 'package:tsuishin/features/attachments/widgets/image_adjustment_page.dart';

import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tsuishin/app/tsuishin_app.dart';
import 'package:tsuishin/features/authentication/data/demo_authentication_repository.dart';
import 'package:tsuishin/features/direct_messages/data/demo_direct_message_repository.dart';
import 'package:tsuishin/features/profile/cubit/profile_cubit.dart';
import 'package:tsuishin/features/profile/data/profile_repository.dart';
import 'package:tsuishin/features/profile/logic/profile_name.dart';
import 'package:tsuishin/features/profile/logic/profile_photo_validation.dart';
import 'package:tsuishin/features/profile/models/profile_photo.dart';
import 'package:tsuishin/features/profile/models/user_profile.dart';
import 'package:tsuishin/features/profile/widgets/profile_photo_editor.dart';
import 'package:ui_kit/ui_kit.dart';

class ProfileFixture implements ProfileRepository {
  UserProfile profile = const UserProfile('me', 'Mina', null);
  bool fail = false;
  int updates = 0;
  Uint8List? selectedPhoto;
  bool failPhoto = false;
  bool failPick = false;
  bool failCleanup = false;
  bool cleanupRequired = false;
  int uploads = 0;
  @override
  Future<Uint8List?> pickPhoto() async {
    if (failPick) throw Exception('permission denied');
    return selectedPhoto;
  }

  @override
  Future<UserProfile> uploadPhoto(ProfilePhoto photo) async {
    uploads++;
    if (failPhoto) throw Exception('upload failed');
    return profile = UserProfile(
      profile.id,
      profile.displayName,
      'data:image/png;base64,${base64Encode(photo.bytes)}',
    );
  }

  @override
  Future<UserProfile> removePhoto() async {
    if (failPhoto) throw Exception('remove failed');
    profile = UserProfile(profile.id, profile.displayName, null);
    if (cleanupRequired) {
      throw ProfilePhotoCleanupException(profile, 'me/old.png');
    }
    return profile;
  }

  @override
  Future<void> deletePhoto(String path) async {
    if (failCleanup) throw Exception('delete failed');
  }

  @override
  Future<UserProfile> read() async => profile;
  @override
  Future<UserProfile> updateName(String name) async {
    updates++;
    if (fail) throw Exception('unavailable');
    return profile = UserProfile(profile.id, name, profile.avatarUrl);
  }
}

void main() {
  test('display names trim whitespace and validate Unicode length', () {
    expect(validatedProfileName('  Mina  '), 'Mina');
    expect(validatedProfileName('  '), isNull);
    expect(validatedProfileName('追' * 80), isNotNull);
    expect(validatedProfileName('追' * 81), isNull);
  });

  test('profile saves expose errors and allow a validated retry', () async {
    final repository = ProfileFixture();
    final cubit = ProfileCubit(repository);
    await cubit.load();
    expect(cubit.state.profile!.displayName, 'Mina');
    await cubit.save(' ');
    expect(cubit.state.invalidName, isTrue);
    expect(repository.updates, 0);
    repository.fail = true;
    await cubit.save('Aya');
    expect(cubit.state.status, ProfileStatus.error);
    expect(cubit.state.profile!.displayName, 'Mina');
    expect(cubit.state.saved, isFalse);
    repository.fail = false;
    await cubit.save('  Aya  ');
    expect(cubit.state.status, ProfileStatus.success);
    expect(cubit.state.profile!.displayName, 'Aya');
    expect(cubit.state.saved, isTrue);
    await cubit.close();
  });

  test('photo validation accepts supported signatures and rejects invalid size/type', () {
    expect(
      validatedProfilePhoto(Uint8List.fromList([255, 216, 255, 0]))!.format,
      ProfilePhotoFormat.jpeg,
    );
    expect(
      validatedProfilePhoto(
        Uint8List.fromList([137, 80, 78, 71, 13, 10, 26, 10]),
      )!.format,
      ProfilePhotoFormat.png,
    );
    expect(
      validatedProfilePhoto(Uint8List.fromList('RIFF0000WEBP'.codeUnits))!
          .format,
      ProfilePhotoFormat.webp,
    );
    expect(validatedProfilePhoto(Uint8List(0)), isNull);
    expect(validatedProfilePhoto(Uint8List(5 * 1024 * 1024 + 1)), isNull);
    expect(
      validatedProfilePhoto(Uint8List.fromList('not an image'.codeUnits)),
      isNull,
    );
  });

  test(
    'photo cancellation, validation, upload and removal have independent state',
    () async {
      final repository = ProfileFixture();
      final cubit = ProfileCubit(repository);
      await cubit.load();
      await cubit.changePhoto();
      expect(repository.uploads, 0);
      expect(cubit.state.photoStatus, ProfilePhotoStatus.initial);
      repository.selectedPhoto = Uint8List(4);
      await cubit.changePhoto();
      expect(cubit.state.photoError, ProfilePhotoError.invalid);
      expect(repository.uploads, 0);
      repository.selectedPhoto = Uint8List.fromList([255, 216, 255, 0]);
      repository.failPick = true;
      await cubit.changePhoto();
      expect(cubit.state.photoError, ProfilePhotoError.unavailable);
      expect(repository.uploads, 0);
      repository.failPick = false;
      repository.failPhoto = true;
      await cubit.changePhoto();
      expect(cubit.state.photoError, ProfilePhotoError.unavailable);
      expect(cubit.state.profile!.avatarUrl, isNull);
      repository.failPhoto = false;

      await cubit.changePhoto();
      expect(cubit.state.profile!.avatarUrl, isNotNull);
      expect(cubit.state.photoStatus, ProfilePhotoStatus.success);
      expect(cubit.state.saved, isFalse);
      expect(cubit.state.profile!.displayName, 'Mina');
      repository.failPhoto = true;
      final photo = cubit.state.profile!.avatarUrl;
      await cubit.removePhoto();
      expect(cubit.state.profile!.avatarUrl, photo);
      expect(cubit.state.photoError, ProfilePhotoError.unavailable);
      repository.failPhoto = false;
      await cubit.removePhoto();
      expect(cubit.state.profile!.avatarUrl, isNull);
      await cubit.close();
    },
  );

  test(
    'cleanup failure reflects committed removal and can be retried',
    () async {
      final repository = ProfileFixture()
        ..profile = const UserProfile('me', 'Mina', 'old-photo')
        ..cleanupRequired = true;
      final cubit = ProfileCubit(repository);
      await cubit.load();
      await cubit.removePhoto();
      expect(cubit.state.profile!.avatarUrl, isNull);
      expect(cubit.state.photoError, ProfilePhotoError.cleanup);
      expect(cubit.state.cleanupPath, 'me/old.png');
      repository.failCleanup = true;
      await cubit.retryPhotoCleanup();
      expect(cubit.state.cleanupPath, isNotNull);
      repository.failCleanup = false;
      await cubit.retryPhotoCleanup();
      expect(cubit.state.cleanupPath, isNull);
      expect(cubit.state.photoError, isNull);
      await cubit.close();
    },
  );

  testWidgets('profile in settings loads and saves with UI kit controls', (
    tester,
  ) async {
    final auth = DemoAuthenticationRepository();
    await auth.signIn(
      DemoAuthenticationRepository.email,
      DemoAuthenticationRepository.password,
    );
    final repository = ProfileFixture();
    await tester.pumpWidget(
      TsuishinApp(
        repository: auth,
        directMessages: DemoDirectMessageRepository.new,
        profiles: (_) => repository,
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('My Profile'));
    await tester.pumpAndSettle();
    expect(
      tester.widget<TextField>(find.byType(TextField)).controller!.text,
      'Mina',
    );
    expect(find.byType(UiTextEntry), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'Aya');
    repository.selectedPhoto = base64Decode(
      'iVBORw0KGgoAAAANSUhEUgAAACAAAAAQCAIAAAD4YuoOAAAAHUlEQVR4nGNQMnahKWIYtWDUglELRi0YtWAoWAAAiGEyEIs/dBIAAAAASUVORK5CYII=',
    );
    expect(find.byType(ProfilePhotoEditor), findsOneWidget);
    await tester.tap(find.text('Add photo'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.byType(ImageAdjustmentPage), findsOneWidget);
    Navigator.of(tester.element(find.byType(ImageAdjustmentPage))).pop();
    await tester.pumpAndSettle();
    expect(
      tester.widget<TextField>(find.byType(TextField)).controller!.text,
      'Aya',
    );
    expect(repository.profile.avatarUrl, isNull);
    expect(find.text('Add photo'), findsOneWidget);

    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(repository.profile.displayName, 'Aya');
    expect(find.text('Theme'), findsOneWidget);
    expect(find.text('Save'), findsNothing);
  });
}
