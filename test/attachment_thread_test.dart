import 'attachment_test_actions.dart';

import 'dart:async';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tsuishin/app/paper_theme.dart';
import 'package:tsuishin/app/tsuishin_app.dart';
import 'package:tsuishin/features/attachments/cubit/attachment_batch_cubit.dart';
import 'package:tsuishin/features/attachments/data/attachment_repository.dart';
import 'package:tsuishin/features/attachments/models/attachment_transfer.dart';
import 'package:tsuishin/features/attachments/models/picked_attachment.dart';
import 'package:tsuishin/features/attachments/view/attachment_draggable_sheet.dart';
import 'package:tsuishin/features/authentication/data/demo_authentication_repository.dart';
import 'package:tsuishin/features/direct_messages/data/demo_direct_message_repository.dart';
import 'package:tsuishin/features/direct_messages/data/direct_message_repository.dart';
import 'package:tsuishin/features/direct_messages/models/direct_message.dart';
import 'package:tsuishin/features/direct_messages/view/direct_thread_page.dart';
import 'package:tsuishin/l10n/app_localizations.dart';
import 'package:tsuishin/app/widgets/navigation/chat_navigation_bar.dart';
import 'package:tsuishin/features/attachments/widgets/photo_attachment.dart';
import 'package:tsuishin/features/direct_messages/widgets/message_composer.dart';
import 'package:ui_kit/ui_kit.dart';

final class AttachmentFixture implements AttachmentRepository {
  Completer<String>? gate;
  AttachmentProgress? progress;
  @override
  Future<void> cleanupExpired() async {}
  @override
  void cancelPreview(String requestId) {}

  @override
  Future<PickedAttachment?> pick(AttachmentSource source) async =>
      PickedAttachment(
        name: 'notes.txt',
        contentType: 'text/plain',
        bytes: Uint8List.fromList([1, 2, 3]),
      );

  @override
  Future<String> upload({
    required String conversationId,
    required String attachmentId,
    required PickedAttachment file,
    required AttachmentCancellation cancellation,
    required AttachmentProgress onProgress,
  }) async {
    progress = onProgress;
    return gate == null ? attachmentId : gate!.future;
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

final class AttachmentMessages implements DirectMessageRepository {
  final demo = DemoDirectMessageRepository('demo-account');

  @override
  Future<List<DirectMessage>> messages(
    String id, {
    int? before,
    int? after,
  }) async => [
    DirectMessage(
      'file',
      1,
      'other',
      'notes.txt',
      DateTime.now(),
      attachment: const DirectAttachment(
        objectPath: 'file-path',
        fileName: 'notes.txt',
        contentType: 'text/plain',
        sizeBytes: 3,
      ),
    ),
  ];

  @override
  Future<void> markRead(String id, int sequence) => demo.markRead(id, sequence);

  @override
  Stream<void> watchChanges({String? conversationId}) =>
      demo.watchChanges(conversationId: conversationId);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

final class _PhotoMessages implements DirectMessageRepository {
  final changes = StreamController<void>.broadcast();
  final rows = <DirectMessage>[
    DirectMessage('earlier', 1, 'other', 'earlier', DateTime.now()),
  ];
  @override
  Future<List<DirectMessage>> messages(
    String id, {
    int? before,
    int? after,
  }) async => List.of(rows.reversed);
  @override
  Future<void> markRead(String id, int sequence) async {}
  @override
  Stream<void> watchChanges({String? conversationId}) => changes.stream;
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

final class _PhotoAttachments
    implements AttachmentRepository, AttachmentImageCache {
  final gate = Completer<String>();
  Uint8List? bytes;
  AttachmentProgress? progress;
  int downloads = 0;
  @override
  Uint8List? cachedImage(DirectAttachment attachment) => bytes;
  @override
  Future<String> upload({
    required String conversationId,
    required String attachmentId,
    required PickedAttachment file,
    required AttachmentCancellation cancellation,
    required AttachmentProgress onProgress,
  }) {
    bytes = file.bytes;
    progress = onProgress;
    return gate.future;
  }

  @override
  Future<Uint8List> downloadForPreview({
    required String requestId,
    required DirectAttachment attachment,
    required AttachmentProgress onProgress,
  }) async {
    downloads++;
    throw Exception('unexpected download');
  }

  @override
  void cancelPreview(String requestId) {}
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  testWidgets(
    'confirmed photo retains its size and does not move earlier messages',
    (tester) async {
      final messages = _PhotoMessages();
      final attachments = _PhotoAttachments();
      final batch = AttachmentBatchCubit(attachments, 'thread');
      addTearDown(batch.close);
      addTearDown(messages.changes.close);
      final conversation = DirectConversation(
        'thread',
        const DirectContact('other', 'Aya', null),
        null,
        DateTime.now(),
        0,
      );
      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          builder: (_, child) => UiTheme(data: paperLight, child: child!),
          home: DirectThreadPage(
            repository: messages,
            accountId: 'me',
            conversation: conversation,
            attachments: attachments,
            transfers: batch,
          ),
        ),
      );
      await _pumpFrames(tester);
      batch.enqueueFile(
        PickedAttachment(
          name: 'photo.png',
          contentType: 'image/png',
          bytes: Uint8List.fromList([1, 2, 3]),
          width: 400,
          height: 600,
        ),
      );
      await _pumpFrames(tester);
      final originalSize = tester.getSize(find.byType(PhotoAttachment));
      final originalPosition = tester.getTopLeft(find.text('earlier'));
      final originalPhoto = tester.widget<PhotoAttachment>(
        find.byType(PhotoAttachment),
      );
      Finder photoImage() => find.descendant(
        of: find.byType(PhotoAttachment),
        matching: find.byType(Image),
      );
      final originalImageState = tester.state(photoImage());
      attachments.progress!(1, 3);
      await _pumpFrames(tester);
      expect(
        identical(
          tester.widget<PhotoAttachment>(find.byType(PhotoAttachment)),
          originalPhoto,
        ),
        isTrue,
      );
      expect(find.text('33%'), findsOneWidget);
      final id = batch.state.items.single.id;
      messages.rows.add(
        DirectMessage(
          id,
          2,
          'me',
          'photo.png',
          DateTime.now(),
          attachment: const DirectAttachment(
            objectPath: 'photo',
            fileName: 'photo.png',
            contentType: 'image/png',
            sizeBytes: 3,
            width: 400,
            height: 600,
          ),
        ),
      );
      messages.changes.add(null);
      await _pumpFrames(tester);
      expect(tester.getSize(find.byType(PhotoAttachment)), originalSize);
      expect(tester.getTopLeft(find.text('earlier')), originalPosition);
      expect(identical(tester.state(photoImage()), originalImageState), isTrue);
      expect(attachments.downloads, 0);
      attachments.gate.complete(id);
      await _pumpFrames(tester);
      expect(tester.getSize(find.byType(PhotoAttachment)), originalSize);
      expect(tester.getTopLeft(find.text('earlier')), originalPosition);
    },
  );

  testWidgets('an in-flight upload remains visible after reopening its chat', (
    tester,
  ) async {
    final auth = DemoAuthenticationRepository();
    await auth.signIn(
      DemoAuthenticationRepository.email,
      DemoAuthenticationRepository.password,
    );
    final attachments = AttachmentFixture()..gate = Completer<String>();
    await tester.pumpWidget(
      TsuishinApp(
        repository: auth,
        directMessages: DemoDirectMessageRepository.new,
        attachments: attachments,
      ),
    );
    await _pumpFrames(tester);
    await tester.tap(find.text('Aya Tanaka'));
    await _pumpFrames(tester);
    await tester.tap(
      find.byWidgetPredicate(
        (widget) => widget is UiIconButton && widget.tooltip == 'Attach',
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
    await tester.pumpAndSettle();
    await sendSelectedFile(tester);
    await _pumpFrames(tester);
    expect(find.byType(UiTransferProgress), findsOneWidget);
    await tester.tap(find.byType(ChatBackButton));
    await _pumpFrames(tester);
    await tester.tap(find.text('Aya Tanaka'));
    await _pumpFrames(tester);
    expect(find.byType(UiTransferProgress), findsOneWidget);
    attachments.gate!.complete('ignored');
    await _pumpFrames(tester);
  });

  testWidgets('the signed-in app provides attachments to the conversation', (
    tester,
  ) async {
    final auth = DemoAuthenticationRepository();
    await auth.signIn(
      DemoAuthenticationRepository.email,
      DemoAuthenticationRepository.password,
    );
    await tester.pumpWidget(
      TsuishinApp(
        repository: auth,
        directMessages: DemoDirectMessageRepository.new,
        attachments: AttachmentFixture(),
      ),
    );
    await _pumpFrames(tester);
    await tester.tap(find.text('Aya Tanaka'));
    await _pumpFrames(tester);
    final attach = find.byWidgetPredicate(
      (widget) => widget is UiIconButton && widget.tooltip == 'Attach',
    );
    expect(attach, findsOneWidget);
    final field = find.byType(TextField).last;
    await tester.enterText(field, 'Draft');
    await tester.pumpAndSettle();
    expect(tester.testTextInput.isVisible, isTrue);
    await tester.tapAt(const Offset(100, 160));
    await tester.pumpAndSettle();
    expect(tester.testTextInput.isVisible, isFalse);
    expect(find.text('Draft'), findsOneWidget);
    await tester.tap(find.byTooltip('More emoji'));
    await tester.pumpAndSettle();
    await tester.tapAt(const Offset(100, 160));
    await tester.pumpAndSettle();
    expect(find.byTooltip('More emoji'), findsOneWidget);
    await tester.tap(attach);
    await _pumpFrames(tester);
    expect(find.byType(AttachmentDraggableSheet), findsOneWidget);
    await tester.tapAt(const Offset(100, 100));
    await tester.pumpAndSettle();
    expect(find.byType(AttachmentDraggableSheet), findsNothing);
    expect(find.text('Draft'), findsOneWidget);
  });

  testWidgets('attachment composer opens and closes from a conversation', (
    tester,
  ) async {
    final messages = DemoDirectMessageRepository('demo-account');
    final conversation = (await messages.inbox()).first;
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (_, child) => UiTheme(data: paperLight, child: child!),
        home: DirectThreadPage(
          repository: messages,
          accountId: 'demo-account',
          conversation: conversation,
          attachments: AttachmentFixture(),
        ),
      ),
    );
    await _pumpFrames(tester);
    Finder icon(String tooltip) => find.byWidgetPredicate(
      (widget) => widget is UiIconButton && widget.tooltip == tooltip,
    );
    Finder source(String label) => find.byWidgetPredicate(
      (widget) => widget is UiPressable && widget.semanticLabel == label,
    );
    expect(
      tester.widget<UiIconButton>(icon('Attach')).icon,
      UiIconKind.plusCircle,
    );
    final landscape = find.byWidgetPredicate(
      (w) =>
          w is Image &&
          w.image is ResizeImage &&
          (w.image as ResizeImage).imageProvider ==
              const AssetImage('assets/branding/landscape.png'),
    );
    expect(
      tester.getBottomLeft(landscape).dy,
      closeTo(tester.getTopLeft(icon('Attach')).dy - 8, .5),
    );
    await tester.tap(icon('Attach'));
    await _pumpFrames(tester);
    expect(source('Gallery'), findsOneWidget);
    expect(source('Camera'), findsOneWidget);
    expect(source('File'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('ui-bottom-sheet-handle')));
    await _pumpFrames(tester);
    await _pumpFrames(tester);
    expect(source('Gallery'), findsNothing);
  });

  testWidgets('sending an attachment dismisses its sheet', (tester) async {
    final messages = DemoDirectMessageRepository('demo-account');
    final conversation = (await messages.inbox()).first;
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (_, child) => UiTheme(data: paperLight, child: child!),
        home: DirectThreadPage(
          repository: messages,
          accountId: 'demo-account',
          conversation: conversation,
          attachments: AttachmentFixture(),
        ),
      ),
    );
    await _pumpFrames(tester);
    Finder icon(String tooltip) => find.byWidgetPredicate(
      (widget) => widget is UiIconButton && widget.tooltip == tooltip,
    );
    await tester.tap(icon('Attach'));
    await _pumpFrames(tester);
    await tester.tap(
      find.byWidgetPredicate(
        (widget) => widget is UiPressable && widget.semanticLabel == 'File',
      ),
    );
    await _pumpFrames(tester);
    await chooseFilesSource(tester);
    await tester.pumpAndSettle();
    expect(find.text('notes.txt'), findsOneWidget);
    await sendSelectedFile(tester);
    await _pumpFrames(tester);
    expect(find.byType(AttachmentDraggableSheet), findsNothing);
    expect(find.text('notes.txt'), findsOneWidget);
    expect(find.byType(MessageComposer), findsOneWidget);
  });

  testWidgets('sending shows a cancellable progress indicator in the chat', (
    tester,
  ) async {
    final messages = DemoDirectMessageRepository('demo-account');
    final conversation = (await messages.inbox()).first;
    final attachments = AttachmentFixture()..gate = Completer<String>();
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (_, child) => UiTheme(data: paperLight, child: child!),
        home: DirectThreadPage(
          repository: messages,
          accountId: 'demo-account',
          conversation: conversation,
          attachments: attachments,
        ),
      ),
    );
    await _pumpFrames(tester);
    await tester.tap(
      find.byWidgetPredicate(
        (widget) => widget is UiIconButton && widget.tooltip == 'Attach',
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
    await sendSelectedFile(tester);
    await _pumpFrames(tester);
    expect(find.byType(AttachmentDraggableSheet), findsNothing);
    expect(find.byType(UiTransferProgress), findsOneWidget);
    attachments.progress!(1, 3);
    await _pumpFrames(tester);
    expect(find.text('1 B / 3 B'), findsOneWidget);
    await tester.tap(
      find.byWidgetPredicate(
        (widget) =>
            widget is UiPressable && widget.semanticLabel == 'Cancel upload',
      ),
    );
    await _pumpFrames(tester);
    expect(find.byType(UiTransferProgress), findsNothing);
  });

  testWidgets('the conversation shows received attachment controls', (
    tester,
  ) async {
    final messages = AttachmentMessages();
    final conversation = (await messages.demo.inbox()).first;
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (_, child) => UiTheme(data: paperLight, child: child!),
        home: DirectThreadPage(
          repository: messages,
          accountId: 'demo-account',
          conversation: conversation,
          attachments: AttachmentFixture(),
        ),
      ),
    );
    await _pumpFrames(tester);
    expect(find.text('notes.txt'), findsOneWidget);
    expect(
      find.byWidgetPredicate(
        (widget) =>
            widget is UiIconButton && widget.tooltip == 'Download attachment',
      ),
      findsOneWidget,
    );
  });
}

// The native photo permission request can remain pending in widget tests.
Future<void> _pumpFrames(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 600));
  await tester.pump();
}
