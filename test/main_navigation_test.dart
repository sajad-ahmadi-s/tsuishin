import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tsuishin/app/tsuishin_app.dart';
import 'package:tsuishin/features/authentication/data/demo_authentication_repository.dart';
import 'package:tsuishin/features/direct_messages/data/demo_direct_message_repository.dart';
import 'package:tsuishin/app/widgets/navigation/chat_navigation_bar.dart';
import 'package:ui_kit/ui_kit.dart';

void main() {
  testWidgets(
    'contacts open chats and settings remain available from the bar',
    (tester) async {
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

      expect(find.byType(UiFloatingNavigation), findsOneWidget);
      await tester.tap(find.text('Contacts'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      final fade = find
          .ancestor(
            of: find.byType(TextField),
            matching: find.byType(AnimatedOpacity),
          )
          .last;
      final animation = tester
          .widget<FadeTransition>(
            find
                .descendant(of: fade, matching: find.byType(FadeTransition))
                .first,
          )
          .opacity;
      expect(animation.value, inExclusiveRange(0, 1));
      await tester.pumpAndSettle();
      expect(animation.value, 1);
      await tester.enterText(find.byType(TextField), 'Aya');
      await tester.pumpAndSettle();
      await tester.tap(find.text('Aya Tanaka'));
      await tester.pumpAndSettle();
      expect(find.byType(UiFloatingNavigation), findsNothing);
      await tester.tap(find.byType(ChatBackButton));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Settings'));
      await tester.pumpAndSettle();
      expect(find.text('Theme'), findsOneWidget);
      await tester.tap(find.text('Chats'));
      await tester.pumpAndSettle();
      expect(find.text('Aya Tanaka'), findsOneWidget);
      await tester.tap(find.text('Contacts'));
      await tester.pumpAndSettle();
      expect(
        tester.widget<TextField>(find.byType(TextField)).controller?.text,
        'Aya',
      );
    },
  );
}
