import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tsuishin/app/tsuishin_app.dart';
import 'package:tsuishin/features/authentication/data/demo_authentication_repository.dart';
import 'package:tsuishin/features/direct_messages/data/demo_direct_message_repository.dart';
import 'package:tsuishin/features/direct_messages/models/direct_message.dart';
import 'package:tsuishin/app/widgets/messaging/message_bubble.dart';
import 'package:tsuishin/app/widgets/messaging/message_text.dart';
import 'package:tsuishin/features/direct_messages/widgets/reaction_bar.dart';
import 'package:tsuishin/features/direct_messages/widgets/reply_quote.dart';

void main() {
  for (final fromTop in [false, true]) {
    testWidgets(
      'message focus is centered with full-screen blur when pressed at ${fromTop ? 'top' : 'bottom'}',
      (tester) async {
        tester.view.physicalSize = const Size(390, 844);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        final auth = DemoAuthenticationRepository();
        await auth.signIn(
          DemoAuthenticationRepository.email,
          DemoAuthenticationRepository.password,
        );
        final source = DemoDirectMessageRepository('demo-account');
        for (var index = 0; index < 25; index++) {
          await source.send('demo-thread', 'message-$index', 'Message $index');
        }
        await tester.pumpWidget(
          TsuishinApp(repository: auth, directMessages: (_) => source),
        );
        await tester.pumpAndSettle();
        await tester.tap(find.text('Aya Tanaka'));
        await tester.pumpAndSettle();
        final messages = find.byType(MessageText).hitTestable();
        final pressed = fromTop ? messages.last : messages.first;
        final before = tester.getCenter(pressed);
        expect(before.dy, fromTop ? lessThan(422) : greaterThan(600));
        final original = tester.widget<MessageBubble>(
          find.ancestor(of: pressed, matching: find.byType(MessageBubble)),
        );
        await tester.longPress(pressed);
        await tester.pumpAndSettle();
        final backdrop = tester.getRect(
          find.byKey(const ValueKey('message-menu-backdrop')),
        );
        expect(backdrop, const Rect.fromLTWH(0, 0, 390, 844));
        final previewFinder = find.byKey(
          const ValueKey('message-menu-preview'),
        );
        final preview = tester.getRect(previewFinder);
        expect(preview.top, greaterThanOrEqualTo(0));
        expect(preview.bottom, lessThanOrEqualTo(844));
        final strip = tester.getRect(
          find.byKey(const ValueKey('message-menu-emoji-strip')),
        );
        final actions = tester.getRect(
          find.byKey(const ValueKey('message-menu-actions')),
        );
        expect(strip.bottom, lessThan(preview.top));
        expect(actions.top, closeTo(preview.bottom + 12, 1));
        expect(actions.bottom, lessThanOrEqualTo(832));
        final focusedBubble = tester.widget<MessageBubble>(
          find.descendant(
            of: previewFinder,
            matching: find.byType(MessageBubble),
          ),
        );
        expect(focusedBubble.outgoing, original.outgoing);
        expect(focusedBubble.status, original.status);
        expect(focusedBubble.showTail, original.showTail);
        expect(focusedBubble.timestamp, original.timestamp);
        final circle = find.byKey(
          const ValueKey('message-menu-chevron-background'),
        );
        expect(tester.getSize(circle), const Size(32, 32));
      },
    );
  }
  testWidgets(
    'focused message retains its quote and read-only reaction chips',
    (tester) async {
      final auth = DemoAuthenticationRepository();
      await auth.signIn(
        DemoAuthenticationRepository.email,
        DemoAuthenticationRepository.password,
      );
      final source = DemoDirectMessageRepository('demo-account');
      final original = (await source.messages('demo-thread')).single;
      await source.sendReply(
        'demo-thread',
        'quoted',
        'A reply',
        MessageReply(
          original.id,
          original.sequence,
          original.senderId,
          original.body,
        ),
      );
      await source.setReaction('demo-thread', 'quoted', '❤️', true);
      await tester.pumpWidget(
        TsuishinApp(repository: auth, directMessages: (_) => source),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Aya Tanaka'));
      await tester.pumpAndSettle();
      await tester.longPress(find.widgetWithText(MessageText, 'A reply'));
      await tester.pumpAndSettle();
      final preview = find.byKey(const ValueKey('message-menu-preview'));
      final quote = tester.widget<ReplyQuote>(
        find.descendant(of: preview, matching: find.byType(ReplyQuote)),
      );
      expect(quote.author, 'Aya Tanaka');
      expect(quote.preview, original.body);
      final reactions = tester.widget<ReactionBar>(
        find.descendant(of: preview, matching: find.byType(ReactionBar)),
      );
      expect(reactions.readOnly, isTrue);
      expect(reactions.reactions.single.label, '❤️ 1');
      expect(tester.takeException(), isNull);
    },
  );
}
