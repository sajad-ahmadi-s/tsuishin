import 'package:flutter_test/flutter_test.dart';
import 'package:tsuishin/app/tsuishin_app.dart';
import 'package:tsuishin/features/authentication/data/demo_authentication_repository.dart';
import 'package:tsuishin/features/direct_messages/data/demo_direct_message_repository.dart';
import 'package:tsuishin/app/widgets/messaging/message_text.dart';
import 'package:ui_kit/ui_kit.dart';

void main() {
  testWidgets(
    'own messages offer deletion with cancellation and confirmation',
    (tester) async {
      final auth = DemoAuthenticationRepository();
      await auth.signIn(
        DemoAuthenticationRepository.email,
        DemoAuthenticationRepository.password,
      );
      final repository = DemoDirectMessageRepository('demo-account');
      await repository.send('demo-thread', 'own', 'Remove this message');
      await tester.pumpWidget(
        TsuishinApp(repository: auth, directMessages: (_) => repository),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Aya Tanaka'));
      await tester.pumpAndSettle();
      final own = find.widgetWithText(MessageText, 'Remove this message');
      await tester.longPress(own);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Delete'));
      await tester.pumpAndSettle();
      expect(find.text('Delete message'), findsOneWidget);
      expect(find.byType(UiDialogShell), findsNothing);
      await tester.tapAt(const Offset(5, 5));
      await tester.pumpAndSettle();
      expect((await repository.messages('demo-thread')).first.deleted, isFalse);
      await tester.longPress(own);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Delete'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Delete'));
      await tester.pumpAndSettle();
      expect(find.text('Remove this message'), findsNothing);
      expect(find.text('Message deleted'), findsOneWidget);
      expect((await repository.messages('demo-thread')).first.deleted, isTrue);
      final peer = find.widgetWithText(
        MessageText,
        'Hi! Try sending a message in this demo thread.',
      );
      await tester.longPress(peer);
      await tester.pumpAndSettle();
      expect(find.text('Delete'), findsNothing);
      expect(find.text('Reply'), findsOneWidget);
    },
  );
}
