import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tsuishin/app/tsuishin_app.dart';
import 'package:tsuishin/features/attachments/data/attachment_repository.dart';
import 'package:tsuishin/features/attachments/models/attachment_transfer.dart';
import 'package:tsuishin/features/authentication/data/demo_authentication_repository.dart';
import 'package:tsuishin/features/direct_messages/data/direct_message_repository.dart';
import 'package:tsuishin/features/direct_messages/models/direct_message.dart';
import 'package:tsuishin/features/attachments/widgets/media_frame.dart';
import 'package:tsuishin/features/attachments/widgets/photo_attachment.dart';
import 'package:tsuishin/features/direct_messages/widgets/conversation_preview_surface.dart';
import 'package:tsuishin/features/direct_messages/widgets/conversation_row.dart';
import 'package:tsuishin/features/direct_messages/widgets/message_composer.dart';
import 'package:tsuishin/app/widgets/messaging/message_text.dart';
import 'package:tsuishin/features/direct_messages/widgets/reaction_bar.dart';
import 'package:ui_kit/ui_kit.dart';

class PreviewMessages implements DirectMessageRepository {
  int readCalls = 0;
  final conversation = DirectConversation(
    'thread',
    const DirectContact('peer', 'Aya', null),
    'Unread message',
    DateTime.utc(2026),
    3,
  );
  @override
  Future<List<DirectConversation>> inbox() async => [conversation];
  @override
  Stream<void> watchChanges({String? conversationId}) => const Stream.empty();
  @override
  Future<List<DirectMessage>> messages(
    String conversationId, {
    int? before,
    int? after,
  }) async => after == null
      ? [
          DirectMessage(
            'message',
            1,
            'peer',
            'Unread message',
            DateTime.utc(2026),
            reactions: const [MessageReaction('message', '👍', 2, true)],
          ),
        ]
      : [];
  @override
  Future<void> markRead(String conversationId, int sequence) async {
    readCalls++;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _MediaPreviewMessages extends PreviewMessages {
  @override
  Future<List<DirectMessage>> messages(
    String conversationId, {
    int? before,
    int? after,
  }) async => after != null
      ? []
      : [
          DirectMessage(
            'photo',
            2,
            'peer',
            'Photo caption',
            DateTime.utc(2026),
            attachment: const DirectAttachment(
              objectPath: 'photo',
              fileName: 'photo.png',
              contentType: 'image/png',
              sizeBytes: 100,
              width: 400,
              height: 600,
            ),
          ),
          DirectMessage(
            'video',
            1,
            'peer',
            'video.mp4',
            DateTime.utc(2026),
            attachment: DirectAttachment(
              objectPath: 'video',
              fileName: 'video.mp4',
              contentType: 'video/mp4',
              sizeBytes: 100,
              width: 400,
              height: 600,
              preview: base64Encode(_image),
            ),
          ),
        ];
}

final _image = base64Decode(
  'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mP8/x8AAwMCAO+/a4sAAAAASUVORK5CYII=',
);

class _PreviewAttachments implements AttachmentRepository {
  final downloads = <String>[];
  @override
  Future<void> cleanupExpired() async {}
  @override
  Future<Uint8List> downloadForPreview({
    required String requestId,
    required DirectAttachment attachment,
    required AttachmentProgress onProgress,
  }) async {
    downloads.add(attachment.objectPath);
    return _image;
  }

  @override
  void cancelPreview(String requestId) {}

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  testWidgets(
    'long press loads photo and video previews without marking read',
    (tester) async {
      final auth = DemoAuthenticationRepository();
      await auth.signIn(
        DemoAuthenticationRepository.email,
        DemoAuthenticationRepository.password,
      );
      final messages = _MediaPreviewMessages();
      final attachments = _PreviewAttachments();
      await tester.pumpWidget(
        TsuishinApp(
          repository: auth,
          directMessages: (_) => messages,
          attachments: attachments,
        ),
      );
      await tester.pumpAndSettle();
      await tester.longPress(find.byType(ConversationRow));
      await tester.pumpAndSettle();
      expect(attachments.downloads, ['photo']);
      expect(find.byType(PhotoAttachment), findsOneWidget);
      await tester.drag(
        find.descendant(
          of: find.byType(ConversationPreviewSurface),
          matching: find.byType(ListView),
        ),
        const Offset(0, 350),
      );
      await tester.pumpAndSettle();
      expect(find.byType(MediaFrame), findsOneWidget);
      expect(find.text('Photo caption'), findsOneWidget);
      expect(messages.readCalls, 0);
    },
  );
  testWidgets('long press preview leaves messages unread and has no composer', (
    tester,
  ) async {
    final auth = DemoAuthenticationRepository();
    await auth.signIn(
      DemoAuthenticationRepository.email,
      DemoAuthenticationRepository.password,
    );
    final repository = PreviewMessages();
    await tester.pumpWidget(
      TsuishinApp(repository: auth, directMessages: (_) => repository),
    );
    await tester.pumpAndSettle();
    await tester.longPress(find.byType(ConversationRow));
    await tester.pumpAndSettle();
    expect(find.byType(ConversationPreviewSurface), findsOneWidget);
    final card = tester.getRect(find.byType(ConversationPreviewSurface));
    final screen = tester.view.physicalSize / tester.view.devicePixelRatio;
    expect(card.center, screen.center(Offset.zero));
    final avatar = find.descendant(
      of: find.byType(ConversationPreviewSurface),
      matching: find.byType(UiAvatar),
    );
    expect(tester.getCenter(avatar).dx, lessThan(card.center.dx));
    expect(card.width, lessThan(screen.width));
    expect(card.height, lessThan(screen.height));
    expect(
      tester.getCenter(find.text('Aya').last).dx,
      closeTo(card.center.dx, 3),
    );
    expect(find.byType(MessageText), findsOneWidget);
    expect(
      tester.getCenter(find.byType(MessageText)).dy,
      greaterThan(card.center.dy),
    );
    expect(find.byType(SelectionArea), findsOneWidget);
    final messageContext = tester.element(find.byType(MessageText));
    final inherited = DefaultTextStyle.of(messageContext).style;
    final body = Theme.of(messageContext).textTheme.bodyMedium!;
    expect(inherited.fontSize, 17);
    expect(inherited.decoration, isNot(TextDecoration.underline));
    final titleContext = tester.element(find.text('Aya').last);
    expect(DefaultTextStyle.of(titleContext).style.fontSize, body.fontSize);
    expect(
      DefaultTextStyle.of(titleContext).style.decoration,
      isNot(TextDecoration.underline),
    );
    expect(find.byType(MessageComposer), findsNothing);
    expect(
      tester.widget<ReactionBar>(find.byType(ReactionBar)).readOnly,
      isTrue,
    );
    expect(find.text('👍 2'), findsOneWidget);
    await tester.tapAt(tester.getCenter(find.text('👍 2')));
    await tester.pumpAndSettle();
    expect(find.byType(UiBottomSheet), findsNothing);

    expect(find.text('Open conversation'), findsNothing);
    expect(find.text('Preview · Messages stay unread'), findsNothing);
    expect(repository.readCalls, 0);
    await tester.tapAt(const Offset(4, 4));
    await tester.pumpAndSettle();
    expect(repository.readCalls, 0);
    expect(find.text('3'), findsOneWidget);
  });
  testWidgets('screen reader can open and dismiss an unread preview', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    final auth = DemoAuthenticationRepository();
    await auth.signIn(
      DemoAuthenticationRepository.email,
      DemoAuthenticationRepository.password,
    );
    final repository = PreviewMessages();
    await tester.pumpWidget(
      TsuishinApp(repository: auth, directMessages: (_) => repository),
    );
    await tester.pumpAndSettle();
    final row = tester.getSemantics(find.byType(ConversationRow));
    expect(row.getSemanticsData().hasAction(SemanticsAction.longPress), isTrue);
    row.owner!.performAction(row.id, SemanticsAction.longPress);
    await tester.pumpAndSettle();
    expect(find.byType(ConversationPreviewSurface), findsOneWidget);
    expect(find.bySemanticsLabel(RegExp('Unread message')), findsWidgets);
    final dismiss = find.bySemanticsLabel('Dismiss');
    expect(dismiss, findsOneWidget);
    final barrier = tester.getSemantics(dismiss);
    barrier.owner!.performAction(barrier.id, SemanticsAction.tap);
    await tester.pumpAndSettle();
    expect(find.byType(ConversationPreviewSurface), findsNothing);
    expect(repository.readCalls, 0);
    semantics.dispose();
  });
}
