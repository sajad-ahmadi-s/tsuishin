import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tsuishin/app/tsuishin_app.dart';
import 'package:tsuishin/features/authentication/data/demo_authentication_repository.dart';
import 'package:tsuishin/features/direct_messages/data/demo_direct_message_repository.dart';
import 'package:tsuishin/features/presence/data/presence_repository.dart';
import 'package:tsuishin/features/presence/models/presence.dart';
import 'package:tsuishin/app/widgets/navigation/chat_navigation_bar.dart';

class PresenceFlowFixture implements PresenceRepository {
  PresenceVisibility saved = PresenceVisibility.hidden;
  @override
  Future<PresenceVisibility> visibility() async => saved;
  @override
  Future<void> setVisibility(PresenceVisibility value) async {
    saved = value;
  }

  @override
  Future<void> updateSession(String id, bool active, int revision) async {}
  @override
  Future<PresenceSnapshot> peer(String id) async =>
      PresenceSnapshot(PresenceKind.online, observedAt: DateTime.now().toUtc());
}

void main() {
  testWidgets(
    'privacy setting saves and a conversation shows an online status',
    (tester) async {
      final binding = TestWidgetsFlutterBinding.ensureInitialized();
      binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      final auth = DemoAuthenticationRepository();
      await auth.signIn(
        DemoAuthenticationRepository.email,
        DemoAuthenticationRepository.password,
      );
      final repository = PresenceFlowFixture();
      await tester.pumpWidget(
        TsuishinApp(
          repository: auth,
          directMessages: DemoDirectMessageRepository.new,
          presence: (_) => repository,
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Settings'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Online status and last seen'));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Nobody'));
      await tester.tap(find.text('Nobody'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('People I message').last);
      await tester.pumpAndSettle();
      expect(repository.saved, PresenceVisibility.contacts);
      await tester.tap(find.byType(ChatBackButton));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Chats'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Aya Tanaka'));
      await tester.pumpAndSettle();
      expect(find.text('Online'), findsOneWidget);
      expect(tester.widget<ChatTitle>(find.byType(ChatTitle)).online, isTrue);
      await tester.pumpWidget(const SizedBox());
    },
  );
}
