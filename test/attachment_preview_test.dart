import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tsuishin/app/paper_theme.dart';
import 'package:tsuishin/features/attachments/cubit/attachment_preview_cubit.dart';
import 'package:tsuishin/features/attachments/data/attachment_repository.dart';
import 'package:tsuishin/features/attachments/models/attachment_transfer.dart';
import 'package:tsuishin/features/attachments/view/message_attachment.dart';
import 'package:tsuishin/features/direct_messages/models/direct_message.dart';
import 'package:tsuishin/l10n/app_localizations.dart';
import 'package:tsuishin/features/attachments/widgets/photo_attachment.dart';
import 'package:tsuishin/features/attachments/widgets/photo_viewer.dart';
import 'package:ui_kit/ui_kit.dart';

const attachment = DirectAttachment(
  objectPath: 'path',
  fileName: 'notes.pdf',
  contentType: 'application/pdf',
  sizeBytes: 3,
);

final class PreviewFixture implements AttachmentRepository {
  final requests = <Completer<Uint8List>>[];
  AttachmentProgress? progress;
  int cancellations = 0;
  Uint8List? saved;
  bool failSave = false;

  @override
  Future<Uint8List> downloadForPreview({
    required String requestId,
    required DirectAttachment attachment,
    required AttachmentProgress onProgress,
  }) {
    progress = onProgress;
    final request = Completer<Uint8List>();
    requests.add(request);
    return request.future;
  }

  @override
  void cancelPreview(String requestId) => cancellations++;

  @override
  Future<void> save({
    required String fileName,
    required Uint8List bytes,
  }) async {
    if (failSave) throw Exception('save failed');
    saved = bytes;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

final class CachedPreviewFixture
    implements AttachmentRepository, AttachmentImageCache {
  int downloads = 0;
  @override
  Uint8List? cachedImage(DirectAttachment attachment) =>
      Uint8List.fromList([1, 2, 3]);
  @override
  Future<Uint8List> downloadForPreview({
    required String requestId,
    required DirectAttachment attachment,
    required AttachmentProgress onProgress,
  }) async {
    downloads++;
    return Uint8List(0);
  }

  @override
  void cancelPreview(String requestId) {}
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  testWidgets('a cached sent image is displayed on the first frame', (
    tester,
  ) async {
    final repository = CachedPreviewFixture();
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (_, child) => UiTheme(data: paperLight, child: child!),
        home: Scaffold(
          body: MessageAttachmentView(
            repository: repository,
            attachment: const DirectAttachment(
              objectPath: 'cached',
              fileName: 'photo.png',
              contentType: 'image/png',
              sizeBytes: 3,
            ),
          ),
        ),
      ),
    );
    expect(
      tester.widget<PhotoAttachment>(find.byType(PhotoAttachment)).image,
      isA<MemoryImage>(),
    );
    expect(find.byType(UiTransferProgress), findsNothing);
    expect(repository.downloads, 0);
  });
  test('cancelling an old download cannot overwrite its replacement', () async {
    final repository = PreviewFixture();
    final cubit = AttachmentPreviewCubit(repository, attachment);
    final first = cubit.load();
    repository.progress!(1, 3);
    expect(cubit.state.received, 1);
    cubit.cancel();
    final second = cubit.load();
    repository.requests.first.complete(Uint8List.fromList([1]));
    await first;
    expect(cubit.state.status, AttachmentPreviewStatus.loading);
    repository.requests.last.complete(Uint8List.fromList([2, 3, 4]));
    await second;
    expect(cubit.state.bytes, [2, 3, 4]);
    repository.failSave = true;
    await cubit.save();
    expect(cubit.state.saveFailed, isTrue);
    repository.failSave = false;
    await cubit.save();
    expect(repository.saved, [2, 3, 4]);
    expect(cubit.state.saveFailed, isFalse);
    await cubit.close();
    expect(repository.cancellations, 2);
  });

  testWidgets('file attachment can be downloaded and saved', (tester) async {
    final repository = PreviewFixture();
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (_, child) => UiTheme(data: paperLight, child: child!),
        home: Scaffold(
          body: MessageAttachmentView(
            repository: repository,
            attachment: attachment,
          ),
        ),
      ),
    );
    Finder icon(String tooltip) => find.byWidgetPredicate(
      (widget) => widget is UiIconButton && widget.tooltip == tooltip,
    );
    await tester.tap(icon('Download attachment'));
    await tester.pump();
    expect(icon('Cancel download'), findsOneWidget);
    repository.progress!(1, 3);
    await tester.pumpAndSettle();
    expect(find.text('1 B / 3 B'), findsOneWidget);
    repository.requests.single.complete(Uint8List.fromList([1, 2, 3]));
    await tester.pumpAndSettle();
    await tester.tap(icon('Save attachment'));
    await tester.pumpAndSettle();
    expect(repository.saved, [1, 2, 3]);
  });

  testWidgets('photo download can be retried and opened', (tester) async {
    const photo = DirectAttachment(
      objectPath: 'photo',
      fileName: 'photo.png',
      contentType: 'image/png',
      sizeBytes: 1,
      width: 400,
      height: 600,
      preview: 'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mP8/x8AAwMCAO+/a4sAAAAASUVORK5CYII=',
    );
    final repository = PreviewFixture();
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (_, child) => UiTheme(data: paperLight, child: child!),
        home: Scaffold(
          body: MessageAttachmentView(
            repository: repository,
            attachment: photo,
          ),
        ),
      ),
    );
    await tester.pump();
    final before = tester.getSize(find.byType(PhotoAttachment));
    final photoBeforeProgress = tester.widget<PhotoAttachment>(
      find.byType(PhotoAttachment),
    );
    expect(photoBeforeProgress.frosted, isTrue);
    expect(
      tester.widget<PhotoAttachment>(find.byType(PhotoAttachment)).image,
      isA<MemoryImage>(),
    );
    expect(find.byType(UiTransferProgress), findsOneWidget);
    expect(find.text('0%'), findsNothing);
    repository.progress!(1, 4);
    await tester.pumpAndSettle();
    expect(
      identical(
        tester.widget<PhotoAttachment>(find.byType(PhotoAttachment)),
        photoBeforeProgress,
      ),
      isTrue,
    );
    repository.requests.single.completeError(Exception('offline'));
    await tester.pumpAndSettle();
    final retry = find.byWidgetPredicate(
      (widget) =>
          widget is UiIconButton && widget.tooltip == 'Download attachment',
    );
    await tester.tap(retry);
    await tester.pump();
    repository.requests.last.complete(
      base64Decode(
        'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mP8/x8AAwMCAO+/a4sAAAAASUVORK5CYII=',
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byType(PhotoAttachment), findsOneWidget);
    expect(tester.getSize(find.byType(PhotoAttachment)), before);
    expect(
      tester.widget<PhotoAttachment>(find.byType(PhotoAttachment)).frosted,
      isFalse,
    );
    await tester.tap(find.byType(PhotoAttachment));
    await tester.pumpAndSettle();
    expect(find.byType(PhotoViewer), findsOneWidget);
  });
}
