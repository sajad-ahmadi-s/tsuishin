import 'package:tsuishin/app/paper_theme.dart';
import 'package:tsuishin/features/attachments/widgets/attachment_gallery.dart';
import 'package:tsuishin/features/attachments/view/attachment_caption_page.dart';

import 'attachment_test_actions.dart';

import 'dart:async';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:cupertino_ui/cupertino_ui.dart' show showCupertinoSheet;
import 'package:material_ui/material_ui.dart';
import 'package:tsuishin/features/attachments/data/attachment_repository.dart';
import 'package:tsuishin/features/attachments/cubit/attachment_batch_cubit.dart';
import 'package:tsuishin/features/attachments/data/camera_preview_repository.dart';
import 'package:tsuishin/features/attachments/data/gallery_repository.dart';
import 'package:tsuishin/features/attachments/models/attachment_transfer.dart';
import 'package:tsuishin/features/attachments/models/gallery_photo.dart';
import 'package:tsuishin/features/attachments/models/picked_attachment.dart';
import 'package:tsuishin/features/attachments/view/attachment_draggable_sheet.dart';
import 'package:tsuishin/l10n/app_localizations.dart';
import 'package:ui_kit/ui_kit.dart';

final class _Gallery implements GalleryRepository {
  _Gallery([this.gate]);
  final Completer<List<GalleryPhoto>?>? gate;
  @override
  Future<List<GalleryPhoto>?> recent() async {
    final pending = gate;
    if (pending != null) return pending.future;
    return const [GalleryPhoto('one', null), GalleryPhoto('two', null)];
  }
}

final class _Camera implements CameraPreviewRepository {
  int stops = 0;
  int starts = 0;
  Completer<void>? stopGate;
  @override
  Future<int> start() async {
    starts++;
    return 4;
  }

  @override
  Future<void> stop() async {
    stops++;
    await stopGate?.future;
  }
}

final class _Attachments implements AttachmentRepository {
  final sent = <String>[];
  final captions = <String?>[];
  String? failName;
  int cleanups = 0;
  Completer<String>? gate;
  @override
  Future<PickedAttachment?> pick(AttachmentSource source) async =>
      PickedAttachment(
        name: 'notes.txt',
        contentType: 'text/plain',
        bytes: Uint8List.fromList([1]),
      );
  @override
  Future<PickedAttachment?> pickRecent(String id) async => PickedAttachment(
    name: id,
    contentType: 'image/png',
    bytes: Uint8List.fromList([1]),
  );
  @override
  Future<String> upload({
    required String conversationId,
    required String attachmentId,
    required PickedAttachment file,
    required AttachmentCancellation cancellation,
    required AttachmentProgress onProgress,
  }) async {
    if (file.name == failName) throw Exception('offline');
    sent.add(file.name);
    captions.add(file.caption);
    if (gate case final pending?) return pending.future;
    return attachmentId;
  }

  @override
  Future<AttachmentCancelResult> cancelUpload({
    required String conversationId,
    required String attachmentId,
    PickedAttachment? file,
  }) async {
    cleanups++;
    return AttachmentCancelResult.cancelled;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  testWidgets('attachment tabs remain visible when switching sources', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (_, child) => UiTheme(data: paperLight, child: child!),
        home: Scaffold(
          body: AttachmentDraggableSheet(
            repository: _Attachments(),
            conversationId: 'thread',
            galleryRepository: _Gallery(),
            cameraRepository: _Camera(),
            onDismiss: (_) {},
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final bar = find.byType(AttachmentTabBar);
    Future<void> select(String label, AttachmentPickerTab tab) async {
      await tester.tap(find.descendant(of: bar, matching: find.text(label)));
      await tester.pumpAndSettle();
      expect(bar, findsOneWidget);
      expect(tester.widget<AttachmentTabBar>(bar).selected, tab);
    }

    expect(
      tester.widget<AttachmentTabBar>(bar).selected,
      AttachmentPickerTab.gallery,
    );
    await select('File', AttachmentPickerTab.file);
    await select('Camera', AttachmentPickerTab.camera);
    await select('Gallery', AttachmentPickerTab.gallery);
  });

  testWidgets('expanded modal stays below the status bar', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    tester.view.padding = const FakeViewPadding(top: 48, bottom: 34);
    tester.view.viewPadding = const FakeViewPadding(top: 48, bottom: 34);
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPadding);
    addTearDown(tester.view.resetViewPadding);
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (_, child) => UiTheme(data: paperLight, child: child!),
        home: Scaffold(
          body: Builder(
            builder: (context) => UiAction.primary(
              label: 'Open',
              onPressed: () => showCupertinoSheet<void>(
                context: context,
                enableDrag: false,
                topGap:
                    (MediaQuery.viewPaddingOf(context).top + 4) /
                    MediaQuery.sizeOf(context).height,
                scrollableBuilder: (_, _) => AttachmentDraggableSheet(
                  repository: _Attachments(),
                  conversationId: 'thread',
                  galleryRepository: _Gallery(),
                  cameraRepository: _Camera(),
                  onDismiss: (_) {},
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.widgetWithText(UiAction, 'Open'));
    await tester.pumpAndSettle();
    await tester.drag(
      find.byKey(const ValueKey('ui-bottom-sheet-handle')),
      const Offset(0, -500),
    );
    await tester.pumpAndSettle();
    expect(
      tester.getTopLeft(find.byType(UiBottomSheet)).dy,
      greaterThanOrEqualTo(48),
    );
    expect(
      tester.getTopLeft(find.text('Gallery')).dy,
      greaterThanOrEqualTo(48),
    );
    expect(tester.getTopLeft(find.byType(UiBottomSheet)).dy, closeTo(52, 2));

    for (final label in ['File', 'Camera']) {
      final bar = find.byType(AttachmentTabBar);
      await tester.tap(find.descendant(of: bar, matching: find.text(label)));
      await tester.pumpAndSettle();
      final expandedTop = tester.getTopLeft(find.byType(UiBottomSheet)).dy;
      await tester.drag(
        find.byKey(const ValueKey('ui-bottom-sheet-handle')),
        const Offset(0, 300),
      );
      await tester.pumpAndSettle();
      expect(
        tester.getTopLeft(find.byType(UiBottomSheet)).dy,
        greaterThan(expandedTop),
      );
      await tester.drag(find.text(label).first, const Offset(0, -500));
      await tester.pumpAndSettle();
      expect(tester.getTopLeft(find.byType(UiBottomSheet)).dy, closeTo(52, 2));
      expect(bar, findsOneWidget);
    }
  });

  testWidgets('file picker opens without waiting for camera disposal', (
    tester,
  ) async {
    final camera = _Camera()..stopGate = Completer<void>();
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (_, child) => UiTheme(data: paperLight, child: child!),
        home: Scaffold(
          body: AttachmentDraggableSheet(
            repository: _Attachments(),
            conversationId: 'thread',
            galleryRepository: _Gallery(),
            cameraRepository: camera,
            onDismiss: (_) {},
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(
      find.byWidgetPredicate(
        (widget) => widget is UiPressable && widget.semanticLabel == 'File',
      ),
    );
    await tester.pumpAndSettle();
    await chooseFilesSource(tester);
    expect(find.text('notes.txt'), findsOneWidget);
    expect(camera.stopGate!.isCompleted, isFalse);
    camera.stopGate!.complete();
    await tester.pump();
  });

  testWidgets('camera waits until photo-library access resolves', (
    tester,
  ) async {
    final gate = Completer<List<GalleryPhoto>?>();
    final camera = _Camera();
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (_, child) => UiTheme(data: paperLight, child: child!),
        home: Scaffold(
          body: AttachmentDraggableSheet(
            repository: _Attachments(),
            conversationId: 'thread',
            galleryRepository: _Gallery(gate),
            cameraRepository: camera,
            onDismiss: (_) {},
          ),
        ),
      ),
    );
    await tester.pump();
    expect(camera.starts, 0);
    expect(find.byType(UiSkeleton), findsWidgets);
    await tester.tap(find.text('Camera'));
    await tester.pump();
    expect(camera.starts, 0);
    gate.complete(const []);
    await tester.pumpAndSettle();
    expect(camera.starts, 1);
    expect(find.byType(UiSkeleton), findsNothing);
  });

  testWidgets('sheet expands, selects photos and sends them in order', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final repository = _Attachments();
    final camera = _Camera();
    bool? dismissed;
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (_, child) => UiTheme(data: paperLight, child: child!),
        home: Scaffold(
          body: AttachmentDraggableSheet(
            repository: repository,
            conversationId: 'thread',
            galleryRepository: _Gallery(),
            cameraRepository: camera,
            onDismiss: (sent) => dismissed = sent,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(camera.starts, 0);
    expect(
      tester.getBottomLeft(find.byType(AttachmentTabBar)).dy,
      lessThanOrEqualTo(tester.getTopLeft(find.byType(AttachmentGallery)).dy),
    );
    final before = tester.getSize(find.byType(AttachmentGallery)).height;
    await tester.drag(
      find.byKey(const ValueKey('ui-bottom-sheet-handle')),
      const Offset(0, -300),
    );
    await tester.pumpAndSettle();
    expect(
      tester.getSize(find.byType(AttachmentGallery)).height,
      greaterThan(before),
    );
    await tester.tap(find.byKey(const ValueKey('photo-select-0')));
    await tester.tap(find.byKey(const ValueKey('photo-select-1')));
    await tester.pumpAndSettle();
    expect(find.text('Continue (2)'), findsOneWidget);
    expect(find.text('1'), findsOneWidget);
    expect(find.text('2'), findsOneWidget);
    await tester.tap(find.text('Continue (2)'));
    await tester.pumpAndSettle();
    await tester.tap(find.bySemanticsLabel('2 / 2'));
    await tester.pumpAndSettle();
    expect(
      tester.widget<PageView>(find.byType(PageView).last).controller!.page,
      1,
    );
    await confirmCaption(tester);
    await tester.pumpAndSettle();
    expect(repository.sent, ['one', 'two']);
    expect(dismissed, isFalse);
  });

  testWidgets('sending closes the sheet while the shared upload continues', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final repository = _Attachments()..gate = Completer<String>();
    final batch = AttachmentBatchCubit(repository, 'thread');
    final camera = _Camera()..stopGate = Completer<void>();
    addTearDown(batch.close);
    bool? result;
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (_, child) => UiTheme(data: paperLight, child: child!),
        home: Scaffold(
          body: Builder(
            builder: (context) => UiAction.primary(
              label: 'Open',
              onPressed: () async {
                result = await showCupertinoSheet<bool>(
                  context: context,
                  enableDrag: false,
                  scrollableBuilder: (sheetContext, _) =>
                      AttachmentDraggableSheet(
                        repository: repository,
                        conversationId: 'thread',
                        batchCubit: batch,
                        galleryRepository: _Gallery(),
                        cameraRepository: camera,
                        onDismiss: (sent) =>
                            Navigator.of(sheetContext).pop(sent),
                      ),
                );
              },
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.widgetWithText(UiAction, 'Open'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('photo-select-0')));
    await tester.tap(find.byKey(const ValueKey('photo-select-1')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Continue (2)'));
    await confirmCaption(tester);
    await tester.pumpAndSettle();
    expect(find.byType(AttachmentDraggableSheet), findsNothing);
    expect(result, isFalse);
    expect(camera.stopGate!.isCompleted, isFalse);
    camera.stopGate!.complete();
    expect(batch.state.items, hasLength(2));
    expect(repository.sent, ['one']);
    final firstId = batch.state.items.first.id;
    repository.gate!.complete(firstId);
    repository.gate = null;
    await tester.pumpAndSettle();
    expect(repository.sent, ['one', 'two']);
  });

  testWidgets('tapping a photo opens caption without selecting or sending', (
    tester,
  ) async {
    final repository = _Attachments();
    final batch = AttachmentBatchCubit(repository, 'thread');
    addTearDown(batch.close);
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (_, child) => UiTheme(data: paperLight, child: child!),
        home: Scaffold(
          body: AttachmentDraggableSheet(
            repository: repository,
            conversationId: 'thread',
            batchCubit: batch,
            galleryRepository: _Gallery(),
            cameraRepository: _Camera(),
            onDismiss: (_) {},
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final close = find.byWidgetPredicate(
      (w) => w is UiIconButton && w.icon == UiIconKind.left,
    );
    await tester.tap(find.byKey(const ValueKey('photo-open-0')));
    await tester.pumpAndSettle();
    final editor = find.byType(AttachmentCaptionPage);
    final button = tester.getCenter(
      find.descendant(of: editor, matching: close),
    );
    expect(button.dx, lessThan(tester.getCenter(editor).dx));
    expect(button.dy, lessThan(tester.getCenter(editor).dy));
    expect(repository.sent, isEmpty);
    await tester.enterText(find.byType(EditableText), 'A caption');
    await confirmCaption(tester);
    await tester.pumpAndSettle();
    expect(repository.sent, ['one']);
    expect(repository.captions, ['A caption']);
  });
}
