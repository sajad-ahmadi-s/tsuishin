import 'dart:convert';
import 'dart:ui' as ui;

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tsuishin/app/paper_theme.dart';
import 'package:tsuishin/app/tsuishin_app.dart';
import 'package:tsuishin/features/attachments/view/attachment_draggable_sheet.dart';
import 'package:tsuishin/features/authentication/data/demo_authentication_repository.dart';
import 'package:tsuishin/features/direct_messages/data/demo_direct_message_repository.dart';
import 'package:tsuishin/l10n/app_localizations.dart';
import 'package:ui_kit/ui_kit.dart';

import '../test/group_inbox_flow_test.dart' show GroupInboxFixture;
import '../test/profile_test.dart' show ProfileFixture;
import 'attachment_picker_test.dart'
    show FixtureGallery, FixtureCamera, FixtureAttachments;

Future<Uint8List> _photo() async =>
    (await rootBundle.load('assets/branding/landscape.png')).buffer
        .asUint8List();

Future<void> _wait(
  WidgetTester tester,
  bool Function() ready,
  String stage,
) async {
  for (var i = 0; i < 150; i++) {
    await tester.pump(const Duration(milliseconds: 100));
    if (ready()) return;
  }
  fail('Timed out waiting for $stage');
}

Future<void> _tap(WidgetTester tester, Finder target) async {
  await _wait(tester, () => target.evaluate().isNotEmpty, target.toString());
  await tester.pump(const Duration(milliseconds: 500));
  await tester.tap(target);
}

Future<void> _edit(WidgetTester tester, {required bool avatar}) async {
  await _tap(tester, find.text('Stickers'));
  await _tap(tester, find.text('WOW!'));
  await _tap(tester, find.text(avatar ? 'Frame' : 'Done'));
  if (avatar) {
    await _tap(tester, find.byTooltip('Done'));
  }
}

Future<void> _check(Uint8List bytes, {required bool avatar}) async {
  final codec = await ui.instantiateImageCodec(bytes);
  final image = (await codec.getNextFrame()).image;
  try {
    debugPrint(
      'Rendered ${image.width} x ${image.height} (${bytes.length} bytes)',
    );
    expect(image.width, greaterThan(50));
    if (avatar) {
      expect(image.width, image.height);
      expect(image.width, lessThanOrEqualTo(1024));
    }
    // Check the sticker itself survived both rendering and avatar framing.
    final pixels = (await image.toByteData())!;
    var indigoPixels = 0;
    for (var i = 0; i < pixels.lengthInBytes; i += 16) {
      if (pixels.getUint32(i) == 0x304084ff) indigoPixels++;
    }
    expect(indigoPixels, greaterThan(100));
  } finally {
    image.dispose();
    codec.dispose();
  }
}

Future<DemoAuthenticationRepository> _session() async {
  final auth = DemoAuthenticationRepository();
  await auth.signIn(
    DemoAuthenticationRepository.email,
    DemoAuthenticationRepository.password,
  );
  return auth;
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  testWidgets('Edit a photo and send it with a caption', (tester) async {
    final repository = FixtureAttachments()..image = await _photo();
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (_, child) => UiTheme(data: paperLight, child: child!),
        home: Scaffold(
          body: AttachmentDraggableSheet(
            repository: repository,
            conversationId: 'fixture',
            galleryRepository: FixtureGallery(),
            cameraRepository: FixtureCamera(),
            onDismiss: (_) {},
          ),
        ),
      ),
    );
    await _tap(tester, find.byKey(const ValueKey('photo-open-0')));
    await _tap(tester, find.text('Edit'));
    await _edit(tester, avatar: false);
    await _wait(
      tester,
      () => find
          .byWidgetPredicate((w) => w is UiIconButton && w.tooltip == 'Reset')
          .evaluate()
          .isNotEmpty,
      'edited preview',
    );
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(EditableText), 'Mountain view');
    await _tap(
      tester,
      find.byWidgetPredicate((w) => w is UiIconButton && w.tooltip == 'Send'),
    );
    await _wait(tester, () => repository.uploaded != null, 'upload');
    expect(repository.uploaded!.caption, 'Mountain view');
    await _check(repository.uploaded!.bytes, avatar: false);
  });

  testWidgets('Edit and frame a profile avatar', (tester) async {
    final profile = ProfileFixture()..selectedPhoto = await _photo();
    await tester.pumpWidget(
      TsuishinApp(
        repository: await _session(),
        directMessages: DemoDirectMessageRepository.new,
        profiles: (_) => profile,
      ),
    );
    await _tap(tester, find.text('Settings'));
    await _tap(tester, find.text('My Profile'));
    await _tap(tester, find.text('Add photo'));
    await _edit(tester, avatar: true);
    await _wait(tester, () => profile.uploads == 1, 'profile upload');
    await _check(
      base64Decode(profile.profile.avatarUrl!.split(',').last),
      avatar: true,
    );
  });

  testWidgets('Edit and frame a group avatar as an admin', (tester) async {
    final group = GroupInboxFixture(owner: false, admin: true);
    addTearDown(group.changes.close);
    group.photo.complete(await _photo());
    await tester.pumpWidget(
      TsuishinApp(repository: await _session(), directMessages: (_) => group),
    );
    for (var i = 0; i < 2; i++) {
      await _tap(tester, find.text('Study'));
      await tester.pumpAndSettle();
    }
    await _tap(tester, find.text('Edit group'));
    await _tap(tester, find.text('Change group photo'));
    await _edit(tester, avatar: true);
    await _wait(tester, () => group.uploads == 1, 'group upload');
    expect(group.uploadedGroupId, 'group');
    await _check(group.uploadedPhoto!.bytes, avatar: true);
  });
}
