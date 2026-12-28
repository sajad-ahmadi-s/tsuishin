import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tsuishin/app/paper_theme.dart';
import 'package:tsuishin/app/widgets/messaging/message_bubble.dart';
import 'package:tsuishin/app/widgets/messaging/emoji_picker.dart';
import 'package:tsuishin/features/direct_messages/widgets/message_context_menu.dart';
import 'package:ui_kit/ui_kit.dart';

void main() {
  for (final theme in [paperLight, const UiThemeData.charcoal()]) {
    testWidgets(
      'floating menu fits narrow RTL screens and expands a keyboard-safe emoji grid ${theme.colors.cream0}',
      (tester) async {
        tester.view.physicalSize = const Size(320, 640);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);
        addTearDown(tester.view.resetViewInsets);
        String? selected;
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: UiTheme(
                data: theme,
                child: Directionality(
                  textDirection: TextDirection.rtl,
                  child: MessageContextMenu(
                    preview: const MessageBubble(
                      body: Text('Focused message'),
                      timestamp: '12:09',
                      outgoing: false,
                    ),
                    emojis: const ['😂', '👍', '❤️', '😍', '😁', '🤔', '🙏'],
                    expandLabel: 'More emoji',
                    searchLabel: 'Search emoji',
                    onEmoji: (value) => selected = value,
                    actions: [
                      UiMenuItem(label: 'Reply', onPressed: () {}),
                      UiMenuItem(label: 'Copy Text', onPressed: () {}),
                      const UiMenuDivider(),
                      UiMenuItem(label: 'Forward', onPressed: () {}),
                      UiMenuItem(label: 'Select', onPressed: () {}),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        final panel = tester.getRect(
          find.byKey(const ValueKey('message-menu-actions')),
        );
        expect(panel.left, greaterThanOrEqualTo(12));
        expect(panel.right, lessThanOrEqualTo(308));
        expect(panel.bottom, lessThanOrEqualTo(640));
        expect(
          tester.getSize(find.byKey(const ValueKey('message-menu-gap'))).height,
          12,
        );
        await tester.tap(find.bySemanticsLabel('More emoji'));
        await tester.pumpAndSettle();
        tester.view.viewInsets = const FakeViewPadding(bottom: 240);
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        await tester.enterText(
          find.descendant(
            of: find.byType(EmojiPicker),
            matching: find.byType(TextField),
          ),
          'rocket',
        );
        await tester.pumpAndSettle();
        await tester.tap(find.text('🚀'));
        expect(selected, '🚀');
        expect(tester.takeException(), isNull);
      },
    );
  }
}
