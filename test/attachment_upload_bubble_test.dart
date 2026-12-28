import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tsuishin/app/paper_theme.dart';
import 'package:tsuishin/features/attachments/cubit/attachment_batch_cubit.dart';
import 'package:tsuishin/features/attachments/data/attachment_repository.dart';
import 'package:tsuishin/features/attachments/models/attachment_transfer.dart';
import 'package:tsuishin/features/attachments/models/gallery_photo.dart';
import 'package:tsuishin/features/attachments/models/picked_attachment.dart';
import 'package:tsuishin/features/attachments/view/attachment_upload_bubble.dart';
import 'package:tsuishin/l10n/app_localizations.dart';
import 'package:tsuishin/features/attachments/widgets/photo_attachment.dart';
import 'package:ui_kit/ui_kit.dart';

final class _Uploads implements AttachmentRepository {
  Completer<String> gate = Completer<String>();
  AttachmentProgress? progress;
  PickedAttachment? uploaded;
  @override
  Future<PickedAttachment?> pickRecent(String id) async => PickedAttachment(
    name: 'photo.png',
    contentType: 'image/png',
    bytes: Uint8List.fromList([1, 2, 3, 4]),
  );
  @override
  Future<String> upload({
    required String conversationId,
    required String attachmentId,
    required PickedAttachment file,
    required AttachmentCancellation cancellation,
    required AttachmentProgress onProgress,
  }) {
    uploaded = file;
    progress = onProgress;
    return gate.future;
  }

  @override
  Future<AttachmentCancelResult> cancelUpload({
    required String conversationId,
    required String attachmentId,
    PickedAttachment? file,
  }) async {
    if (!gate.isCompleted) gate.completeError(Exception('cancelled'));
    return AttachmentCancelResult.cancelled;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  testWidgets('photo keeps original bytes and dimensions until confirmation', (
    tester,
  ) async {
    final repository = _Uploads();
    final cubit = AttachmentBatchCubit(repository, 'thread');
    addTearDown(cubit.close);
    cubit.enqueuePhotos([
      GalleryPhoto('photo', Uint8List.fromList([9]), width: 400, height: 600),
    ]);
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (_, child) => UiTheme(data: paperLight, child: child!),
        home: Scaffold(
          body: BlocProvider.value(
            value: cubit,
            child: BlocBuilder<AttachmentBatchCubit, AttachmentBatchState>(
              builder: (_, state) => state.items.isEmpty
                  ? const SizedBox()
                  : AttachmentUploadBubble(
                      item: state.items.single,
                      showTail: true,
                    ),
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    final before = tester.getSize(find.byType(PhotoAttachment));
    expect(before.width, closeTo(240, .1));
    expect(before.height, closeTo(360, .1));
    final id = cubit.state.items.single.id;
    repository.gate.complete(id);
    await tester.pumpAndSettle();
    expect(cubit.state.items.single.file, isNotNull);
    expect(
      (tester.widget<PhotoAttachment>(find.byType(PhotoAttachment)).image!
              as MemoryImage)
          .bytes,
      [1, 2, 3, 4],
    );
    expect(tester.getSize(find.byType(PhotoAttachment)), before);
    cubit.acknowledge([id]);
    expect(cubit.state.items, isEmpty);
  });

  testWidgets('photo uploads show their thumbnail and circular progress', (
    tester,
  ) async {
    final repository = _Uploads();
    final cubit = AttachmentBatchCubit(repository, 'thread');
    addTearDown(cubit.close);
    final thumbnail = base64Decode(
      'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mP8/x8AAwMCAO+/a4sAAAAASUVORK5CYII=',
    );
    cubit.enqueuePhotos([GalleryPhoto('photo', thumbnail)], caption: 'Sunset');
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (_, child) => UiTheme(data: paperLight, child: child!),
        home: Scaffold(
          body: BlocProvider.value(
            value: cubit,
            child: BlocBuilder<AttachmentBatchCubit, AttachmentBatchState>(
              builder: (_, state) => AttachmentUploadBubble(
                item: state.items.first,
                showTail: true,
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    expect(find.byType(PhotoAttachment), findsOneWidget);
    expect(find.text('Sunset'), findsOneWidget);
    expect(repository.uploaded?.caption, 'Sunset');
    expect(find.byType(UiTransferProgress), findsOneWidget);
    await cubit.cancelItem(cubit.state.items.first.id);
  });

  testWidgets(
    'upload bubble shows circular progress and cancels its transfer',
    (tester) async {
      final repository = _Uploads();
      final cubit = AttachmentBatchCubit(repository, 'thread');
      addTearDown(cubit.close);
      cubit.enqueueFile(
        PickedAttachment(
          name: 'file.bin',
          contentType: 'application/octet-stream',
          bytes: Uint8List.fromList([1, 2, 3, 4]),
          caption: 'Invoice',
        ),
      );
      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          builder: (_, child) => UiTheme(data: paperLight, child: child!),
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
      await tester.pump();
      expect(find.byType(UiTransferProgress), findsOneWidget);
      expect(find.text('1 B / 4 B'), findsOneWidget);
      expect(find.text('Invoice'), findsOneWidget);
      expect(repository.uploaded?.caption, 'Invoice');
      await tester.tap(
        find.byWidgetPredicate(
          (widget) =>
              widget is UiPressable && widget.semanticLabel == 'Cancel upload',
        ),
      );
      await tester.pumpAndSettle();
      expect(cubit.state.items, isEmpty);
    },
  );

  testWidgets('a failed upload offers an individual retry in chat', (
    tester,
  ) async {
    final repository = _Uploads();
    final cubit = AttachmentBatchCubit(repository, 'thread');
    addTearDown(cubit.close);
    cubit.enqueueFile(
      PickedAttachment(
        name: 'file.bin',
        contentType: 'application/octet-stream',
        bytes: Uint8List.fromList([1, 2, 3, 4]),
      ),
    );
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (_, child) => UiTheme(data: paperLight, child: child!),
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
    repository.gate.completeError(Exception('offline'));
    await tester.pumpAndSettle();
    final retry = find.byWidgetPredicate(
      (widget) => widget is UiIconButton && widget.tooltip == 'Retry',
    );
    expect(retry, findsOneWidget);
    repository.gate = Completer<String>();
    await tester.tap(retry);
    await tester.pump();
    expect(find.byType(UiTransferProgress), findsOneWidget);
    repository.gate.complete(cubit.state.items.single.id);
    await tester.pumpAndSettle();
    expect(retry, findsNothing);
  });
}
