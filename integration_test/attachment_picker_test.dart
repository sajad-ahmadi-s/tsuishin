import 'package:tsuishin/app/paper_theme.dart';
import 'package:tsuishin/features/attachments/widgets/attachment_gallery.dart';
import 'dart:async';
import 'dart:typed_data';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tsuishin/features/attachments/data/attachment_repository.dart';
import 'package:tsuishin/features/attachments/cubit/attachment_batch_cubit.dart';
import 'package:tsuishin/features/attachments/data/camera_preview_repository.dart';
import 'package:tsuishin/features/attachments/data/gallery_repository.dart';
import 'package:tsuishin/features/attachments/models/attachment_transfer.dart';
import 'package:tsuishin/features/attachments/models/gallery_photo.dart';
import 'package:tsuishin/features/attachments/models/picked_attachment.dart';
import 'package:tsuishin/features/attachments/view/attachment_draggable_sheet.dart';
import 'package:tsuishin/features/attachments/view/attachment_upload_bubble.dart';
import 'package:tsuishin/l10n/app_localizations.dart';
import 'package:ui_kit/ui_kit.dart';

final class FixtureGallery implements GalleryRepository {
  @override
  Future<List<GalleryPhoto>?> recent() async => const [
    GalleryPhoto('one', null),
    GalleryPhoto('two', null),
  ];
}

final class FixtureCamera implements CameraPreviewRepository {
  @override
  Future<int> start() async => throw Exception('No simulator camera');
  @override
  Future<void> stop() async {}
}

final class FixtureAttachments implements AttachmentRepository {
  final sent = <String>[];
  Uint8List? image;
  PickedAttachment? uploaded;
  Completer<String>? gate;
  AttachmentProgress? progress;
  @override
  Future<PickedAttachment?> pickRecent(String id) async => PickedAttachment(
    name: id,
    contentType: 'image/png',
    bytes: image ?? Uint8List.fromList([1]),
  );
  @override
  Future<String> upload({
    required String conversationId,
    required String attachmentId,
    required PickedAttachment file,
    required AttachmentCancellation cancellation,
    required AttachmentProgress onProgress,
  }) async {
    uploaded = file;
    sent.add(file.name);
    progress = onProgress;
    if (gate case final pending?) return pending.future;
    return attachmentId;
  }

  @override
  Future<AttachmentCancelResult> cancelUpload({
    required String conversationId,
    required String attachmentId,
    PickedAttachment? file,
  }) async {
    final pending = gate;
    if (pending != null && !pending.isCompleted) {
      pending.completeError(Exception('cancelled'));
    }
    return AttachmentCancelResult.cancelled;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  testWidgets('picker expands and sends selected photos in order', (
    tester,
  ) async {
    final repository = FixtureAttachments();
    bool? dismissed;
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (_, child) =>
            UiTheme(data: paperLight, child: child!),
        home: Scaffold(
          body: AttachmentDraggableSheet(
            repository: repository,
            conversationId: 'fixture',
            galleryRepository: FixtureGallery(),
            cameraRepository: FixtureCamera(),
            onDismiss: (sent) => dismissed = sent,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final close = find.byWidgetPredicate(
      (widget) => widget is UiIconButton && widget.tooltip == 'Close sheet',
    );
    expect(
      tester.getCenter(close).dx,
      lessThan(tester.getCenter(find.text('Recents')).dx),
    );
    expect(tester.getTopLeft(close).dx, lessThan(24));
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
    Finder photo(String label) => find.byWidgetPredicate(
      (widget) => widget is UiPressable && widget.semanticLabel == label,
    );
    await tester.tap(photo('Photo 1'));
    await tester.tap(photo('Photo 2'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(UiAction, 'Send 2'));
    await tester.pumpAndSettle();
    expect(repository.sent, ['one', 'two']);
    expect(dismissed, isFalse);
  });

  testWidgets('chat upload shows percentage and can be cancelled', (
    tester,
  ) async {
    final repository = FixtureAttachments()..gate = Completer<String>();
    final cubit = AttachmentBatchCubit(repository, 'fixture');
    addTearDown(cubit.close);
    cubit.enqueueFile(
      PickedAttachment(
        name: 'fixture.txt',
        contentType: 'text/plain',
        bytes: Uint8List.fromList([1, 2, 3, 4]),
      ),
    );
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (_, child) =>
            UiTheme(data: paperLight, child: child!),
        home: Scaffold(
          body: BlocProvider.value(
            value: cubit,
            child: BlocBuilder<AttachmentBatchCubit, AttachmentBatchState>(
              builder: (_, state) => state.items.isEmpty
                  ? const SizedBox()
                  : AttachmentUploadBubble(
                      item: state.items.first,
                      showTail: true,
                    ),
            ),
          ),
        ),
      ),
    );
    repository.progress!(1, 4);
    await tester.pumpAndSettle();
    expect(find.text('25%'), findsOneWidget);
    await tester.tap(
      find.byWidgetPredicate(
        (widget) =>
            widget is UiPressable && widget.semanticLabel == 'Cancel upload',
      ),
    );
    await tester.pumpAndSettle();
    expect(cubit.state.items, isEmpty);
  });
}
