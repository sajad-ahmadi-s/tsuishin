import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tsuishin/app/tsuishin_app.dart';
import 'package:tsuishin/features/authentication/data/demo_authentication_repository.dart';
import 'package:tsuishin/features/direct_messages/data/demo_direct_message_repository.dart';
import 'package:tsuishin/features/direct_messages/models/direct_message.dart';
import 'package:tsuishin/features/direct_messages/view/contact_picker.dart';
import 'package:tsuishin/app/widgets/messaging/message_bubble.dart';
import 'package:tsuishin/app/widgets/navigation/chat_navigation_bar.dart';
import 'package:tsuishin/app/widgets/navigation/root_navigation_bar.dart';
import 'package:tsuishin/features/direct_messages/widgets/conversation_row.dart';
import 'package:tsuishin/features/direct_messages/widgets/floating_date.dart';
import 'package:tsuishin/features/direct_messages/widgets/message_composer.dart';
import 'package:tsuishin/app/widgets/messaging/message_text.dart';
import 'package:tsuishin/features/direct_messages/widgets/reply_gesture.dart';
import 'package:tsuishin/features/direct_messages/widgets/reply_quote.dart';
import 'package:tsuishin/features/direct_messages/widgets/timeline_divider.dart';
import 'package:ui_kit/ui_kit.dart';

void main() {
  testWidgets('emoji replaces a selection and advances by whole sequences', (
    tester,
  ) async {
    final auth = DemoAuthenticationRepository();
    await auth.signIn(
      DemoAuthenticationRepository.email,
      DemoAuthenticationRepository.password,
    );
    final repository = DemoDirectMessageRepository('demo-account');
    await tester.pumpWidget(
      TsuishinApp(repository: auth, directMessages: (_) => repository),
    );
    await tester.pumpAndSettle();
    await tester.tap(
      find.descendant(
        of: find.byType(ConversationRow),
        matching: find.byType(UiAvatar),
      ),
    );
    await tester.pumpAndSettle();
    final field = find.byType(TextField);
    await tester.enterText(field, 'abc');
    final input = tester.widget<TextField>(field);
    input.controller!.selection = const TextSelection(
      baseOffset: 1,
      extentOffset: 2,
    );
    final composer = find.byType(MessageComposer);
    final closed = tester.getSize(composer).height;
    await tester.tap(find.byTooltip('More emoji'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 60));
    final opening = tester.getSize(composer).height;
    await tester.pumpAndSettle();
    final open = tester.getSize(composer).height;
    expect(opening, inExclusiveRange(closed, open));
    var inserted = '';
    for (final emoji in ['🇯🇵', '👍🏽', '👩‍💻']) {
      await tester.enterText(find.byType(UiSearchField), emoji);
      await tester.pumpAndSettle();
      await tester.tap(find.text(emoji).last);
      await tester.pumpAndSettle();
      inserted += emoji;
      expect(input.controller!.text, 'a${inserted}c');
      expect(input.controller!.selection.extentOffset, 1 + inserted.length);
    }
    await tester.tap(find.bySemanticsLabel('Delete previous character'));
    await tester.pumpAndSettle();
    expect(input.controller!.text, 'a🇯🇵👍🏽c');
    await tester.tap(find.bySemanticsLabel('Animals and nature'));
    await tester.pumpAndSettle();
    expect(find.text('🐵'), findsOneWidget);
    await tester.tap(find.byTooltip('Show keyboard'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 60));
    expect(tester.getSize(composer).height, inExclusiveRange(closed, open));
    await tester.pumpAndSettle();
    expect(tester.getSize(composer).height, closed);
    expect(input.focusNode!.hasFocus, isTrue);
    expect(find.byType(UiSearchField), findsNothing);
  });
  testWidgets(
    'swiping a message selects a cancellable reply and sends its quote',
    (tester) async {
      final auth = DemoAuthenticationRepository();
      await auth.signIn(
        DemoAuthenticationRepository.email,
        DemoAuthenticationRepository.password,
      );
      final repository = DemoDirectMessageRepository('demo-account');
      await tester.pumpWidget(
        TsuishinApp(repository: auth, directMessages: (_) => repository),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Aya Tanaka'));
      await tester.pumpAndSettle();
      final message = find.byType(ReplyGesture).first;
      await tester.drag(message, const Offset(120, 0));
      await tester.pumpAndSettle();
      expect(
        find.descendant(
          of: find.byType(MessageComposer),
          matching: find.byType(ReplyQuote),
        ),
        findsOneWidget,
      );
      final cancel = find.byWidgetPredicate(
        (widget) => widget is UiIconButton && widget.tooltip == 'Cancel reply',
      );
      expect(tester.widget<UiIconButton>(cancel).plain, isTrue);
      expect(tester.getSize(cancel), const Size.square(44));
      final composer = find.byType(MessageComposer);
      final expanded = tester.getSize(composer).height;
      await tester.tap(cancel);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 60));
      final closing = tester.getSize(composer).height;
      await tester.pumpAndSettle();
      expect(
        closing,
        inExclusiveRange(tester.getSize(composer).height, expanded),
      );
      expect(find.byType(ReplyQuote), findsNothing);
      await tester.drag(message, const Offset(120, 0));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), 'Quoted response');
      await tester.pumpAndSettle();
      await tester.tap(
        find.byWidgetPredicate(
          (widget) => widget is UiIconButton && widget.icon == UiIconKind.send,
        ),
      );
      await tester.pumpAndSettle();
      final rows = await repository.messages('demo-thread');
      expect(rows.first.reply!.id, 'welcome');
      expect(find.byType(ReplyQuote), findsOneWidget);
      await tester.tap(find.byType(ReplyQuote));
      await tester.pumpAndSettle();
      final original = find.widgetWithText(
        MessageText,
        'Hi! Try sending a message in this demo thread.',
      );
      expect(original.hitTestable(), findsOneWidget);
      String? copied;
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        (call) async {
          if (call.method == 'Clipboard.setData') {
            copied =
                (call.arguments as Map<Object?, Object?>)['text'] as String?;
          }
          if (call.method == 'Clipboard.hasStrings') {
            return {'value': copied != null};
          }
          return null;
        },
      );
      addTearDown(
        () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          SystemChannels.platform,
          null,
        ),
      );
      await tester.longPress(original);
      await tester.pumpAndSettle();
      expect(find.text('Copy Text'), findsOneWidget);
      await tester.tap(find.text('Copy Text'));
      await tester.pumpAndSettle();
      expect(copied, 'Hi! Try sending a message in this demo thread.');
      await tester.drag(original, const Offset(120, 0));
      await tester.pumpAndSettle();
      await tester.pump(const Duration(seconds: 1));
      await tester.pumpAndSettle();
      expect(
        find.descendant(
          of: find.byType(MessageComposer),
          matching: find.byType(ReplyQuote),
        ),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'sending a reply from older history returns to the latest message',
    (tester) async {
      final auth = DemoAuthenticationRepository();
      await auth.signIn(
        DemoAuthenticationRepository.email,
        DemoAuthenticationRepository.password,
      );
      final source = DemoDirectMessageRepository('demo-account');
      for (var index = 0; index < 35; index++) {
        await source.send(
          'demo-thread',
          'history-$index',
          'History message $index',
        );
      }
      await tester.pumpWidget(
        TsuishinApp(repository: auth, directMessages: (_) => source),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Aya Tanaka'));
      await tester.pumpAndSettle();
      final list = find.byType(ListView).first;
      await tester.drag(list, const Offset(0, 1300));
      await tester.pumpAndSettle();
      expect(
        find.byWidgetPredicate(
          (widget) =>
              widget is UiIconButton && widget.tooltip == 'Jump to latest',
        ),
        findsOneWidget,
      );
      final visible = find.byType(MessageText).hitTestable().first;
      await tester.drag(visible, const Offset(120, 0));
      await tester.pumpAndSettle();
      expect(
        find.descendant(
          of: find.byType(MessageComposer),
          matching: find.byType(ReplyQuote),
        ),
        findsOneWidget,
      );
      await tester.enterText(find.byType(TextField), 'Reply from history');
      await tester.pumpAndSettle();
      await tester.tap(
        find.byWidgetPredicate(
          (widget) => widget is UiIconButton && widget.icon == UiIconKind.send,
        ),
      );
      await tester.pumpAndSettle();
      expect(
        find.widgetWithText(MessageText, 'Reply from history').hitTestable(),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'quoted original can be found outside the loaded message window',
    (tester) async {
      final auth = DemoAuthenticationRepository();
      await auth.signIn(
        DemoAuthenticationRepository.email,
        DemoAuthenticationRepository.password,
      );
      final repository = DemoDirectMessageRepository('demo-account');
      final id = await repository.openDirect('aya');
      final original = (await repository.messages(id)).single;
      for (var index = 0; index < 65; index++) {
        await repository.send(id, 'history-$index', 'History $index');
      }
      await repository.sendReply(
        id,
        'quoted-history',
        'See original',
        MessageReply(
          original.id,
          original.sequence,
          original.senderId,
          original.body,
        ),
      );
      await tester.pumpWidget(
        TsuishinApp(repository: auth, directMessages: (_) => repository),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Aya Tanaka'));
      await tester.pumpAndSettle();
      expect(find.widgetWithText(MessageText, original.body), findsNothing);
      await tester.tap(find.byType(ReplyQuote));
      await tester.pumpAndSettle();
      expect(
        find.widgetWithText(MessageText, original.body).hitTestable(),
        findsOneWidget,
      );
      expect(find.text('The original message is unavailable.'), findsNothing);
      await tester.pump(const Duration(seconds: 1));
      await tester.pumpAndSettle();
    },
  );

  testWidgets('demo login opens a contact and sending updates the inbox', (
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
      ),
    );
    await tester.pumpAndSettle();

    final newMessage = find.descendant(
      of: find.byType(RootNavigationBar),
      matching: find.byWidgetPredicate(
        (widget) =>
            widget is UiIconButton &&
            widget.tooltip == 'New message' &&
            widget.icon == UiIconKind.squarePencil,
      ),
    );
    expect(newMessage, findsOneWidget);
    expect(find.byType(UiFloatingNavigation), findsOneWidget);
    expect(find.text('Contacts'), findsOneWidget);
    expect(find.text('Chats'), findsNWidgets(2));
    expect(find.text('Settings'), findsOneWidget);
    await tester.tap(newMessage);
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Aya');
    await tester.pumpAndSettle();
    await tester.tap(
      find.descendant(
        of: find.byType(ContactPicker),
        matching: find.text('Aya Tanaka'),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byType(MessageBubble), findsOneWidget);

    final send = find.descendant(
      of: find.byType(MessageComposer),
      matching: find.byWidgetPredicate(
        (widget) => widget is UiIconButton && widget.icon == UiIconKind.send,
      ),
    );
    final back = find.byType(ChatBackButton);
    final avatar = find.descendant(
      of: find.byType(ChatNavigationBar),
      matching: find.byType(UiAvatar),
    );
    expect(tester.getRect(back).width, greaterThanOrEqualTo(44));
    final backIcon = tester.widget<UiIcon>(
      find.descendant(of: back, matching: find.byType(UiIcon)),
    );
    expect(backIcon.color, UiTheme.of(tester.element(back)).colors.primary);

    expect(
      tester.getCenter(avatar).dx,
      lessThan(tester.getCenter(find.byType(ChatTitle)).dx),
    );
    expect(
      tester.getCenter(back).dx,
      lessThan(tester.getCenter(find.byType(ChatTitle)).dx),
    );
    expect(find.text('Status unavailable'), findsOneWidget);
    expect(send.hitTestable(), findsNothing);
    await tester.enterText(find.byType(TextField), '   ');
    await tester.pump();
    expect(send.hitTestable(), findsNothing);
    await tester.enterText(find.byType(TextField), 'Hello Aya!');
    await tester.pump();
    final appearance = find.byWidgetPredicate(
      (widget) =>
          widget is AnimatedScale &&
          widget.child is UiIconButton &&
          (widget.child! as UiIconButton).icon == UiIconKind.send,
    );
    expect(appearance, findsOneWidget);
    expect(send.hitTestable(), findsNothing);
    await tester.pumpAndSettle();
    expect(send, findsOneWidget);
    expect(tester.widget<UiIconButton>(send).active, isTrue);
    final sendIcon = find.descendant(of: send, matching: find.byType(UiIcon));
    expect(tester.widget<UiIcon>(sendIcon).color, const Color(0xFFFFFFFF));
    final field = tester.getRect(find.byType(TextField));
    final button = tester.getRect(send);
    expect(button.left, greaterThanOrEqualTo(field.right));
    expect(button.height, 44);
    expect(find.text('Send'), findsNothing);
    expect(
      tester.widget<TextField>(find.byType(TextField)).decoration!.hintText,
      'Message',
    );
    expect(find.byType(TimelineDivider), findsOneWidget);
    expect(find.byType(FloatingDate), findsOneWidget);
    tester.view.viewInsets = const FakeViewPadding(bottom: 180);
    await tester.pumpAndSettle();
    expect(
      tester.getRect(find.byType(TextField)).bottom,
      lessThanOrEqualTo(
        (tester.view.physicalSize.height - 180) / tester.view.devicePixelRatio,
      ),
    );
    tester.view.resetViewInsets();
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), '');
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 40));
    final shrinking = tester.widget<Transform>(
      find.descendant(of: appearance, matching: find.byType(Transform)).first,
    );
    expect(shrinking.transform.entry(0, 0), inExclusiveRange(0, 1));
    await tester.pumpAndSettle();
    expect(send.hitTestable(), findsNothing);
    await tester.enterText(find.byType(TextField), 'Hello Aya!');
    await tester.pumpAndSettle();
    await tester.tap(send);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 40));
    final afterSending = tester.widget<Transform>(
      find.descendant(of: appearance, matching: find.byType(Transform)).first,
    );
    expect(afterSending.transform.entry(0, 0), inExclusiveRange(0, 1));
    await tester.pumpAndSettle();
    expect(find.text('Hello Aya!'), findsOneWidget);
    expect(find.byType(MessageBubble), findsNWidgets(2));
    expect(send.hitTestable(), findsNothing);

    await tester.tap(find.byType(ChatBackButton));
    await tester.pumpAndSettle();
    expect(find.text('Hello Aya!'), findsOneWidget);
  });
  testWidgets(
    'jump icon overlays the trailing edge without resizing the timeline',
    (tester) async {
      final auth = DemoAuthenticationRepository();
      await auth.signIn(
        DemoAuthenticationRepository.email,
        DemoAuthenticationRepository.password,
      );
      final repository = DemoDirectMessageRepository('demo-account');
      final conversation = await repository.openDirect('aya');
      for (var index = 0; index < 65; index++) {
        await repository.send(conversation, 'fixture-$index', 'Message $index');
      }
      await tester.pumpWidget(
        TsuishinApp(repository: auth, directMessages: (_) => repository),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Aya Tanaka'));
      await tester.pumpAndSettle();
      final timeline = find.byType(ListView);
      final viewport = tester.getRect(timeline);
      await tester.drag(timeline, const Offset(0, 250));
      await tester.pumpAndSettle();

      final jump = find.byWidgetPredicate(
        (widget) =>
            widget is UiIconButton && widget.tooltip == 'Jump to latest',
      );
      expect(jump, findsOneWidget);
      expect(find.text('Jump to latest'), findsNothing);
      expect(tester.getRect(timeline), viewport);
      expect(
        tester.getTopRight(jump).dx,
        viewport.right - UiTheme.of(tester.element(timeline)).spacing.sp3,
      );
      final surface =
          tester
                  .widget<DecoratedBox>(
                    find
                        .descendant(
                          of: jump,
                          matching: find.byType(DecoratedBox),
                        )
                        .first,
                  )
                  .decoration
              as BoxDecoration;
      expect(surface.shape, BoxShape.circle);
      expect(surface.color!.a, 1);
      await tester.longPress(jump);
      await tester.pumpAndSettle();
      expect(find.text('Jump to latest'), findsOneWidget);
      await tester.tap(jump);
      await tester.pumpAndSettle();
      expect(jump, findsNothing);
      expect(find.text('Message 64').hitTestable(), findsOneWidget);
      for (var page = 0; page < 12; page++) {
        await tester.drag(timeline, const Offset(0, 700));
        await tester.pumpAndSettle();
      }
      expect(find.text('Message 0'), findsOneWidget);
      expect(find.text('Load older messages'), findsNothing);
    },
  );
}
