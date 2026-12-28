import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tsuishin/app/tsuishin_app.dart';
import 'package:tsuishin/features/authentication/data/demo_authentication_repository.dart';
import 'package:tsuishin/features/direct_messages/data/demo_direct_message_repository.dart';
import 'package:tsuishin/app/widgets/messaging/emoji_picker.dart';
import 'package:tsuishin/features/direct_messages/widgets/message_context_menu.dart';
import 'package:tsuishin/app/widgets/messaging/message_text.dart';

void main() {
  testWidgets(
    'heart quick reaction and floating menu expand to the full emoji catalog',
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
      final body = find.byType(MessageText).first;
      await tester.tap(body);
      await tester.pump(const Duration(milliseconds: 80));
      await tester.tap(body);
      await tester.pumpAndSettle();
      expect(find.text('❤️ 1'), findsOneWidget);
      await tester.tap(find.text('❤️ 1'));
      await tester.pumpAndSettle();
      expect(find.text('❤️ 1'), findsNothing);
      await tester.longPress(body);
      await tester.pumpAndSettle();
      expect(find.byType(MessageContextMenu), findsOneWidget);
      expect(find.text('Reply'), findsOneWidget);
      expect(find.text('Copy Text'), findsOneWidget);
      expect(find.text('Forward'), findsOneWidget);
      expect(find.text('Select'), findsOneWidget);
      final gap = find.byKey(const ValueKey('message-menu-gap'));
      expect(tester.getSize(gap).height, 12);
      expect(
        find.ancestor(of: gap, matching: find.byType(DecoratedBox)),
        findsNothing,
      );
      await tester.tap(find.bySemanticsLabel('More emoji'));
      await tester.pumpAndSettle();
      expect(find.byType(EmojiPicker), findsOneWidget);
      expect(find.text('Reply'), findsNothing);
      await tester.enterText(
        find.descendant(
          of: find.byType(EmojiPicker),
          matching: find.byType(TextField),
        ),
        'rocket',
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('🚀'));
      await tester.pumpAndSettle();
      expect(find.text('🚀 1'), findsOneWidget);
      expect(find.byType(MessageContextMenu), findsNothing);
      final message = (await repository.messages('demo-thread')).single;
      expect(message.reactions.single.emoji, '🚀');
    },
  );
}
