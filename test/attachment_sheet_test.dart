import 'attachment_test_actions.dart';

import 'dart:async';
import 'dart:typed_data';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tsuishin/app/paper_theme.dart';
import 'package:tsuishin/features/attachments/cubit/attachment_batch_cubit.dart';
import 'package:tsuishin/features/attachments/cubit/attachment_cubit.dart';
import 'package:tsuishin/features/attachments/data/attachment_repository.dart';
import 'package:tsuishin/features/attachments/models/attachment_transfer.dart';
import 'package:tsuishin/features/attachments/models/picked_attachment.dart';
import 'package:tsuishin/features/attachments/view/attachment_sheet.dart';
import 'package:tsuishin/l10n/app_localizations.dart';
import 'package:ui_kit/ui_kit.dart';

class SheetAttachmentFixture implements AttachmentRepository {
  AttachmentProgress? progress;
  final done = Completer<String>();
  String? id;
  bool failCleanup = false;

  @override
  Future<PickedAttachment?> pick(AttachmentSource source) async =>
      PickedAttachment(
        name: 'document.pdf',
        contentType: 'application/pdf',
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
    id = attachmentId;
    progress = onProgress;
    return done.future;
  }

  @override
  Future<AttachmentCancelResult> cancelUpload({
    required String conversationId,
    required String attachmentId,
    PickedAttachment? file,
  }) async {
    if (!done.isCompleted) {
      done.completeError(
        const AttachmentTransferException(AttachmentTransferFailure.cancelled),
      );
    }
    if (failCleanup) throw Exception('cleanup failed');
    return AttachmentCancelResult.cancelled;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  testWidgets('files stay in the tab and send with their caption', (
    tester,
  ) async {
    final repository = SheetAttachmentFixture();
    final cubit = AttachmentCubit(repository, 'thread');
    final batch = AttachmentBatchCubit(repository, 'thread');
    addTearDown(cubit.close);
    addTearDown(batch.close);
    bool? result;
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: UiTheme(
          data: paperLight,
          child: MultiBlocProvider(
            providers: [
              BlocProvider.value(value: cubit),
              BlocProvider.value(value: batch),
            ],
            child: Scaffold(
              body: AttachmentSheet(onDismiss: (sent) => result = sent),
            ),
          ),
        ),
      ),
    );
    await _pumpFrames(tester);
    await tester.tap(
      find.byWidgetPredicate(
        (widget) => widget is UiPressable && widget.semanticLabel == 'File',
      ),
    );
    await _pumpFrames(tester);
    await chooseFilesSource(tester);
    expect(find.text('document.pdf'), findsOneWidget);
    expect(cubit.state.tab, AttachmentTab.file);
    await tester.enterText(find.byType(EditableText), 'Invoice');
    await sendSelectedFile(tester);
    await tester.pump();
    expect(result, isFalse);
    expect(batch.state.items.single.file?.caption, 'Invoice');
    repository.done.complete(repository.id);
    await _pumpFrames(tester);
  });
  testWidgets('sheet retains a failed cancellation until cleanup succeeds', (
    tester,
  ) async {
    final repository = SheetAttachmentFixture()..failCleanup = true;
    final cubit = AttachmentCubit(repository, 'thread');
    await cubit.pick(AttachmentSource.file);
    addTearDown(cubit.close);
    bool? result;
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: UiTheme(
          data: paperLight,
          child: BlocProvider.value(
            value: cubit,
            child: Scaffold(
              body: AttachmentSheet(onDismiss: (sent) => result = sent),
            ),
          ),
        ),
      ),
    );
    await _pumpFrames(tester);
    await tester.tap(find.widgetWithText(UiAction, 'Send'));
    await tester.pump();
    await tester.tap(
      find.descendant(
        of: find.byType(AttachmentSheet),
        matching: find.byWidgetPredicate(
          (widget) => widget is UiIconButton && widget.tooltip == 'Close sheet',
        ),
      ),
    );
    await _pumpFrames(tester);
    expect(result, isNull);
    expect(
      find.text('Could not cancel the upload. Try again.'),
      findsOneWidget,
    );
    repository.failCleanup = false;
    await tester.tap(find.widgetWithText(UiAction, 'Retry'));
    await _pumpFrames(tester);
    expect(cubit.state.file, isNull);
    expect(result, isFalse);
  });
}

// The native photo permission request can remain pending in widget tests.
Future<void> _pumpFrames(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 600));
  await tester.pump();
}
