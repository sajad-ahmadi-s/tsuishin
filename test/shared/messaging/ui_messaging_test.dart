import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tsuishin/app/paper_theme.dart';
import 'package:tsuishin/app/widgets/messaging/contact_row.dart';
import 'package:tsuishin/app/widgets/messaging/conversation_header.dart';
import 'package:tsuishin/features/direct_messages/widgets/conversation_row.dart';
import 'package:tsuishin/features/direct_messages/widgets/message_composer.dart';
import 'package:ui_kit/ui_kit.dart';

void main() {
  test('filled action and badge inks meet normal text contrast', () {
    for (final theme in [
      paperLight,
      const UiThemeData.sand(),
      const UiThemeData.mist(),
      const UiThemeData.sage(),
      const UiThemeData.lavender(),
      const UiThemeData.rose(),
      const UiThemeData.porcelain(),
      const UiThemeData.midnight(),
      const UiThemeData.charcoal(),
      const UiThemeData.obsidian(),
    ]) {
      final fill = theme.colors.primaryFill.computeLuminance();
      final ink = theme.colors.onPrimary.computeLuminance();
      final contrast = ink > fill
          ? (ink + .05) / (fill + .05)
          : (fill + .05) / (ink + .05);
      expect(contrast, greaterThanOrEqualTo(4.5));
      for (final fill in [
        theme.colors.sage0,
        theme.colors.gold,
        theme.colors.terracotta,
        theme.colors.ai3,
      ]) {
        final background = fill.computeLuminance();
        final foreground = UiColors.onSolid(fill).computeLuminance();
        final contrast = foreground > background
            ? (foreground + .05) / (background + .05)
            : (background + .05) / (foreground + .05);
        expect(contrast, greaterThanOrEqualTo(4.5));
      }
    }
  });

  for (final direction in TextDirection.values) {
    testWidgets('messaging identity rows align in ${direction.name}', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: UiTheme(
              data: paperLight,
              child: Directionality(
                textDirection: direction,
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      ConversationRow(
                        name: 'Inbox contact',
                        preview: 'Message preview',
                        timestamp: '12:42 PM',
                        unreadCount: '2',
                        onPressed: () {},
                      ),
                      ContactRow(
                        name: 'Picker contact',
                        subtitle: '@picker',
                        onPressed: () {},
                      ),
                      const ConversationHeader(
                        name: 'Thread contact',
                        subtitle: 'Direct message',
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      );

      final avatars = find.byType(UiAvatar);
      expect(tester.getSize(avatars.first), const Size.square(52));
      final coordinate = direction == TextDirection.ltr
          ? tester.getTopLeft
          : tester.getTopRight;
      final inset = coordinate(find.text('Inbox contact')).dx;
      for (final (index, name) in [
        'Inbox contact',
        'Picker contact',
        'Thread contact',
      ].indexed) {
        final avatar = avatars.at(index);
        expect(coordinate(avatar).dx, coordinate(avatars.first).dx);
        expect(tester.getSize(avatar), Size.square(index == 0 ? 52 : 44));
        expect(
          (coordinate(find.text(name)).dx - coordinate(avatar).dx).abs(),
          index == 0 ? 64 : 56,
        );
      }
      expect(coordinate(find.text('12:42 PM')).dx, isNot(inset));
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('conversation row and retry expose their actions', (
    tester,
  ) async {
    final controller = TextEditingController(text: 'Retained draft');
    addTearDown(controller.dispose);
    var opened = false;
    var retried = false;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: UiTheme(
            data: const UiThemeData.midnight(),
            child: Column(
              children: [
                ConversationRow(
                  name: 'Aya Tanaka',
                  preview: 'Are you still there?',
                  timestamp: '12:42 PM',
                  unreadCount: '2',
                  semanticLabel: 'Aya Tanaka, 2 unread messages',
                  onPressed: () => opened = true,
                ),
                MessageComposer(
                  controller: controller,
                  messageLabel: 'Message',
                  sendLabel: 'Send',
                  onSend: null,
                  failureLabel: 'Send failed',
                  retryLabel: 'Retry',
                  onRetry: () => retried = true,
                ),
              ],
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Are you still there?'));
    await tester.tap(find.text('Retry'));
    expect(opened, isTrue);
    expect(retried, isTrue);
    expect(controller.text, 'Retained draft');
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
  });
}
