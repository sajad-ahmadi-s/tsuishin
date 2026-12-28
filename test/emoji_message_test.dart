import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tsuishin/app/paper_theme.dart';
import 'package:tsuishin/app/widgets/messaging/emoji_message.dart';
import 'package:tsuishin/app/widgets/messaging/message_bubble.dart';
import 'package:tsuishin/app/widgets/messaging/message_text.dart';
import 'package:ui_kit/ui_kit.dart';

void main() {
  test('counts emoji graphemes and leaves mixed content alone', () {
    for (final text in [
      '😂',
      '❤️',
      '👩🏽‍💻',
      '🇯🇵',
      '1️⃣',
      '👨‍👩‍👧‍👦',
      '👍🏾',
    ]) {
      expect(emojiMessageSize(text.characters), 76, reason: text);
    }
    expect(emojiMessageSize('😂 👩🏽‍💻'.characters), 56);
    expect(emojiMessageSize('😂😂😂'.characters), 46);
    for (final text in [
      '',
      ' ',
      '123',
      '#',
      '*',
      '™',
      'hello 😂',
      '🌸!',
      '😄a',
    ]) {
      expect(emojiMessageSize(text.characters), isNull, reason: text);
    }
  });

  testWidgets(
    'emoji has no painted bubble and retains timestamp, checks and gestures',
    (tester) async {
      var tapped = false;
      for (final text in ['😂', '😂😂', 'hi 😂']) {
        await tester.pumpWidget(
          MaterialApp(
            home: UiTheme(
              data: paperLight,
              child: Scaffold(
                body: MessageBubble(
                  body: MessageText(
                    text,
                    deferSelection: true,
                    onDoubleTap: () => tapped = true,
                  ),
                  timestamp: '17:01',
                  outgoing: true,
                  status: MessageStatus.read,
                  statusLabel: 'Read',
                ),
              ),
            ),
          ),
        );
        final label = find.text(text);
        final painted = find.ancestor(
          of: label,
          matching: find.byWidgetPredicate(
            (w) => w is CustomPaint && w.painter != null,
          ),
        );
        expect(painted, text.startsWith('hi') ? findsOneWidget : findsNothing);
        expect(
          DefaultTextStyle.of(tester.element(label)).style.fontSize,
          text.startsWith('hi')
              ? 17
              : text == '😂'
              ? 76
              : 56,
        );
        expect(find.text('17:01'), findsOneWidget);
        expect(find.byType(UiIcon), findsNWidgets(2));
        if (text == '😂') {
          await tester.tap(label);
          await tester.pump(const Duration(milliseconds: 60));
          await tester.tap(label);
          await tester.pumpAndSettle();
          expect(tapped, isTrue);
        }
      }
    },
  );
}
