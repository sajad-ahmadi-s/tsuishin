import 'package:flutter/widgets.dart' show ListView, ValueKey;
import 'package:tsuishin/app/widgets/messaging/message_bubble.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tsuishin/app/tsuishin_app.dart';
import 'package:tsuishin/features/authentication/data/demo_authentication_repository.dart';
import 'package:tsuishin/features/direct_messages/data/demo_direct_message_repository.dart';
import 'package:tsuishin/app/widgets/messaging/contact_row.dart';
import 'package:tsuishin/features/direct_messages/widgets/message_composer.dart';
import 'package:tsuishin/features/direct_messages/widgets/message_context_menu.dart';
import 'package:tsuishin/app/widgets/messaging/message_text.dart';
import 'package:tsuishin/features/direct_messages/widgets/reply_quote.dart';
import 'package:ui_kit/ui_kit.dart';

const welcome = 'Hi! Try sending a message in this demo thread.';

void main() {
  testWidgets('pinning shows a banner and can be undone', (tester) async {
    final auth = DemoAuthenticationRepository();
    await auth.signIn(
      DemoAuthenticationRepository.email,
      DemoAuthenticationRepository.password,
    );
    final source = DemoDirectMessageRepository('demo-account');
    await tester.pumpWidget(
      TsuishinApp(repository: auth, directMessages: (_) => source),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Aya Tanaka'));
    await tester.pumpAndSettle();
    await tester.longPress(find.widgetWithText(MessageText, welcome));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Pin message'));
    await tester.pumpAndSettle();
    expect(find.text(welcome), findsNWidgets(2));
    expect(find.text('Unpin'), findsNothing);
    await tester.tap(
      find.byWidgetPredicate(
        (widget) =>
            widget is UiIconButton && widget.tooltip == 'Pinned messages',
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Unpin'));
    await tester.pumpAndSettle();
    expect(find.text(welcome), findsOneWidget);
    expect((await source.pinnedMessages('demo-thread')), isEmpty);
  });

  testWidgets('multiple pins open a list and navigate to a message', (
    tester,
  ) async {
    final auth = DemoAuthenticationRepository();
    await auth.signIn(
      DemoAuthenticationRepository.email,
      DemoAuthenticationRepository.password,
    );
    final source = DemoDirectMessageRepository('demo-account');
    await source.send('demo-thread', 'second', 'Second pinned message');
    await tester.pumpWidget(
      TsuishinApp(repository: auth, directMessages: (_) => source),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Aya Tanaka'));
    await tester.pumpAndSettle();
    for (final body in [welcome, 'Second pinned message']) {
      await tester.longPress(find.widgetWithText(MessageText, body));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Pin message'));
      await tester.pumpAndSettle();
    }
    await tester.tap(
      find.byWidgetPredicate(
        (widget) =>
            widget is UiIconButton && widget.tooltip == 'Pinned messages',
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Pinned messages'), findsOneWidget);
    final close = find.descendant(
      of: find.byType(UiSheetHeader),
      matching: find.byType(UiIconButton),
    );
    expect(tester.widget<UiIconButton>(close).plain, isTrue);
    expect(tester.getSize(close).width, 44);
    final list = find
        .ancestor(of: close, matching: find.byType(ListView))
        .first;
    expect(tester.getTopRight(list).dx - tester.getTopRight(close).dx, 16);
    await tester.tap(find.text(welcome).last);
    await tester.pumpAndSettle();
    final original = (await source.messages('demo-thread')).last;
    final highlight = tester.getRect(
      find.byKey(ValueKey('message-highlight-${original.id}')),
    );
    final next = tester.getRect(
      find.widgetWithText(MessageBubble, 'Second pinned message'),
    );
    expect(highlight.bottom, lessThan(next.top));
    for (var i = 0; i < 4; i++) {
      await tester.pump(const Duration(seconds: 1));
      await tester.pumpAndSettle();
    }
    expect(find.text('Pinned messages'), findsNothing);
  });

  testWidgets(
    'reply dismisses the full-screen menu and opens the composer quote',
    (tester) async {
      final auth = DemoAuthenticationRepository();
      await auth.signIn(
        DemoAuthenticationRepository.email,
        DemoAuthenticationRepository.password,
      );
      final source = DemoDirectMessageRepository('demo-account');
      await tester.pumpWidget(
        TsuishinApp(repository: auth, directMessages: (_) => source),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Aya Tanaka'));
      await tester.pumpAndSettle();
      await tester.longPress(find.widgetWithText(MessageText, welcome));
      await tester.pumpAndSettle();
      expect(find.byType(MessageContextMenu), findsOneWidget);
      await tester.tap(find.text('Reply'));
      await tester.pumpAndSettle();
      expect(find.byType(MessageContextMenu), findsNothing);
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
    'message selection supports multiple rows and copies chronologically',
    (tester) async {
      final auth = DemoAuthenticationRepository();
      await auth.signIn(
        DemoAuthenticationRepository.email,
        DemoAuthenticationRepository.password,
      );
      final source = DemoDirectMessageRepository('demo-account');
      await source.send('demo-thread', 'own', 'An owned message');
      String? copied;
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        (call) async {
          if (call.method == 'Clipboard.setData') {
            copied =
                (call.arguments as Map<Object?, Object?>)['text'] as String;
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
      await tester.pumpWidget(
        TsuishinApp(repository: auth, directMessages: (_) => source),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Aya Tanaka'));
      await tester.pumpAndSettle();
      await tester.longPress(find.widgetWithText(MessageText, welcome));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Select'));
      await tester.pumpAndSettle();
      expect(find.text('1 selected'), findsOneWidget);
      expect(find.byType(MessageComposer), findsNothing);
      expect(
        find.byWidgetPredicate(
          (widget) => widget is UiIconButton && widget.tooltip == 'Delete',
        ),
        findsNothing,
      );
      await tester.tapAt(
        tester.getCenter(find.widgetWithText(MessageText, 'An owned message')),
      );
      await tester.pumpAndSettle();
      expect(find.text('2 selected'), findsOneWidget);
      await tester.tap(
        find.byWidgetPredicate(
          (widget) => widget is UiIconButton && widget.tooltip == 'Copy Text',
        ),
      );
      await tester.pumpAndSettle();
      expect(copied, '$welcome\nAn owned message');
      expect(find.text('2 selected'), findsNothing);
      expect(find.byType(MessageComposer), findsOneWidget);
    },
  );

  testWidgets(
    'forward action chooses a destination and preserves author attribution',
    (tester) async {
      final auth = DemoAuthenticationRepository();
      await auth.signIn(
        DemoAuthenticationRepository.email,
        DemoAuthenticationRepository.password,
      );
      final source = DemoDirectMessageRepository('demo-account');
      await tester.pumpWidget(
        TsuishinApp(repository: auth, directMessages: (_) => source),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Aya Tanaka'));
      await tester.pumpAndSettle();
      await tester.longPress(find.widgetWithText(MessageText, welcome));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Forward'));
      await tester.pumpAndSettle();
      expect(find.byType(ContactRow), findsOneWidget);
      await tester.tap(find.byType(ContactRow));
      await tester.pumpAndSettle();
      expect(find.text('Forwarded from Aya Tanaka'), findsOneWidget);
      expect((await source.messages('demo-thread')).length, 1);
      await tester.tap(
        find.byWidgetPredicate(
          (widget) => widget is UiIconButton && widget.tooltip == 'Send',
        ),
      );
      await tester.pumpAndSettle();
      expect(
        (await source.messages('demo-thread')).first.forwardedFrom,
        'Aya Tanaka',
      );
    },
  );
}
