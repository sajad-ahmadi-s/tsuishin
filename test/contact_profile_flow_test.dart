import 'package:tsuishin/features/attachments/widgets/photo_viewer.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tsuishin/app/tsuishin_app.dart';
import 'package:tsuishin/features/authentication/data/demo_authentication_repository.dart';
import 'package:tsuishin/features/direct_messages/data/demo_direct_message_repository.dart';
import 'package:tsuishin/features/direct_messages/data/direct_message_repository.dart';
import 'package:tsuishin/features/direct_messages/models/direct_message.dart';
import 'package:tsuishin/features/direct_messages/view/contact_picker.dart';
import 'package:tsuishin/features/direct_messages/view/contact_profile_page.dart';
import 'package:tsuishin/features/direct_messages/widgets/message_composer.dart';
import 'package:ui_kit/ui_kit.dart';

class ContactProfileFixture implements DirectMessageRepository {
  ContactProfileFixture({this.hasConversation = true});

  final bool hasConversation;
  final source = DemoDirectMessageRepository('demo-account');
  int openCalls = 0;

  @override
  Future<List<DirectContact>> contacts(String accountId) =>
      source.contacts(accountId);
  @override
  Future<void> markRead(String id, int sequence) =>
      source.markRead(id, sequence);
  @override
  Future<List<DirectConversation>> inbox() => hasConversation || openCalls > 0
      ? source.inbox()
      : Future.value(const []);
  @override
  Future<List<DirectMessage>> messages(String id, {int? before, int? after}) =>
      source.messages(id, before: before, after: after);
  @override
  Stream<void> watchChanges({String? conversationId}) =>
      source.watchChanges(conversationId: conversationId);
  @override
  Future<String> openDirect(String id) async {
    openCalls++;
    return source.openDirect(id);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  testWidgets(
    'contact profile opens from a conversation without creating a chat',
    (tester) async {
      final auth = DemoAuthenticationRepository();
      await auth.signIn(
        DemoAuthenticationRepository.email,
        DemoAuthenticationRepository.password,
      );
      final repository = ContactProfileFixture();
      await tester.pumpWidget(
        TsuishinApp(repository: auth, directMessages: (_) => repository),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Aya Tanaka'));
      await tester.pumpAndSettle();
      await tester.tap(find.byType(UiAvatar));
      await tester.pumpAndSettle();
      expect(find.byType(PhotoViewer), findsOneWidget);
      expect(find.byType(ContactProfilePage), findsNothing);
      await tester.tap(
        find.descendant(
          of: find.byType(PhotoViewer),
          matching: find.byType(UiIconButton),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Aya Tanaka'));
      await tester.pumpAndSettle();
      expect(find.byType(ContactProfilePage), findsOneWidget);
      expect(find.text('Aya Tanaka'), findsOneWidget);
      expect(
        find.byWidgetPredicate(
          (widget) =>
              widget is UiAction &&
              widget.label == 'Search messages' &&
              widget.onPressed != null,
        ),
        findsOneWidget,
      );
      expect(repository.openCalls, 0);
      await tester.tap(find.widgetWithText(UiAction, 'Message'));
      await tester.pumpAndSettle();
      expect(find.byType(ContactProfilePage), findsNothing);
      expect(find.byType(MessageComposer), findsOneWidget);
      expect(repository.openCalls, 0);
    },
  );
  testWidgets('directory profile creates a conversation only after Message', (
    tester,
  ) async {
    final auth = DemoAuthenticationRepository();
    await auth.signIn(
      DemoAuthenticationRepository.email,
      DemoAuthenticationRepository.password,
    );
    final repository = ContactProfileFixture(hasConversation: false);
    await tester.pumpWidget(
      TsuishinApp(repository: auth, directMessages: (_) => repository),
    );
    await tester.pumpAndSettle();
    await tester.tap(
      find.byWidgetPredicate(
        (widget) => widget is UiIconButton && widget.tooltip == 'New message',
      ),
    );
    await tester.pumpAndSettle();
    await tester.longPress(
      find.descendant(
        of: find.byType(ContactPicker),
        matching: find.text('Aya Tanaka'),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byType(ContactProfilePage), findsOneWidget);
    expect(repository.openCalls, 0);
    await tester.tap(find.widgetWithText(UiAction, 'Message'));
    await tester.pumpAndSettle();
    expect(repository.openCalls, 1);
    expect(find.byType(MessageComposer), findsOneWidget);
  });
}
