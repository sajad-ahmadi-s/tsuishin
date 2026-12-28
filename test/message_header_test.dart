import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tsuishin/app/tsuishin_app.dart';
import 'package:tsuishin/features/authentication/data/demo_authentication_repository.dart';
import 'package:tsuishin/features/direct_messages/data/cached_direct_message_repository.dart';
import 'package:tsuishin/features/direct_messages/data/demo_direct_message_repository.dart';
import 'package:tsuishin/features/direct_messages/data/direct_message_repository.dart';
import 'package:tsuishin/features/direct_messages/models/direct_message.dart';
import 'package:tsuishin/app/widgets/navigation/chat_navigation_bar.dart';
import 'package:tsuishin/features/direct_messages/widgets/floating_date.dart';

class HeaderFixture implements DirectMessageRepository, DirectMessageCache {
  final demo = DemoDirectMessageRepository('demo-account');
  final gate = Completer<void>();
  List<DirectMessage>? fixtureMessages;
  @override
  Future<List<DirectMessage>> cachedMessages(String conversationId) =>
      fixtureMessages == null
      ? demo.messages(conversationId)
      : Future.value(fixtureMessages);
  @override
  Future<List<DirectMessage>> messages(
    String conversationId, {
    int? before,
    int? after,
  }) async {
    await gate.future;
    return fixtureMessages ??
        demo.messages(conversationId, before: before, after: after);
  }

  @override
  Future<List<DirectConversation>> inbox() => demo.inbox();
  @override
  Future<List<DirectConversation>> cachedInbox() => demo.inbox();
  @override
  Stream<void> watchChanges({String? conversationId}) =>
      demo.watchChanges(conversationId: conversationId);
  @override
  Future<void> close() async {}
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  testWidgets('date header stays anchored while cached feedback disappears', (
    tester,
  ) async {
    final auth = DemoAuthenticationRepository();
    await auth.signIn(
      DemoAuthenticationRepository.email,
      DemoAuthenticationRepository.password,
    );
    final source = HeaderFixture();
    await tester.pumpWidget(
      TsuishinApp(repository: auth, directMessages: (_) => source),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Aya Tanaka'));
    await tester.pumpAndSettle();
    final date = find.byType(FloatingDate);
    final before = tester.getTopLeft(date);
    final barBottom = tester.getBottomLeft(find.byType(ChatNavigationBar)).dy;
    expect(before.dy, closeTo(barBottom + 12, 1));
    source.gate.complete();
    await tester.pumpAndSettle();
    expect(tester.getTopLeft(date), before);
    await tester.pump(const Duration(seconds: 1));
    expect(tester.getTopLeft(date), before);
  });
  testWidgets(
    'shows separate compact day labels for messages from different days',
    (tester) async {
      final auth = DemoAuthenticationRepository();
      await auth.signIn(
        DemoAuthenticationRepository.email,
        DemoAuthenticationRepository.password,
      );
      final source = HeaderFixture();
      final now = DateTime.now();
      source.fixtureMessages = [
        DirectMessage('new', 2, 'aya', 'New day', now),
        DirectMessage(
          'old',
          1,
          'aya',
          'Older day',
          now.subtract(const Duration(days: 2)),
        ),
      ];
      source.gate.complete();
      await tester.pumpWidget(
        TsuishinApp(repository: auth, directMessages: (_) => source),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Aya Tanaka'));
      await tester.pumpAndSettle();
      expect(find.text('New day'), findsOneWidget);
      expect(find.text('Older day'), findsOneWidget);
      expect(find.text('Today'), findsOneWidget);
      expect(find.byType(FloatingDate), findsNWidgets(2));
    },
  );
  testWidgets('floating date follows scrolling between days', (tester) async {
    final auth = DemoAuthenticationRepository();
    await auth.signIn(
      DemoAuthenticationRepository.email,
      DemoAuthenticationRepository.password,
    );
    final source = HeaderFixture();
    final now = DateTime.now();
    source.fixtureMessages = List.generate(
      24,
      (index) => DirectMessage(
        'message-$index',
        24 - index,
        'aya',
        'Message $index',
        index < 12 ? now : now.subtract(const Duration(days: 2)),
      ),
    );
    source.gate.complete();
    await tester.pumpWidget(
      TsuishinApp(repository: auth, directMessages: (_) => source),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Aya Tanaka'));
    await tester.pumpAndSettle();
    FloatingDate floating() => tester.widget<FloatingDate>(
      find.byWidgetPredicate((widget) => widget is FloatingDate).last,
    );
    expect(floating().label, 'Today');
    await tester.drag(find.byType(ListView).last, const Offset(0, 1600));
    await tester.pumpAndSettle();
    expect(floating().label, isNot('Today'));
    await tester.drag(find.byType(ListView).last, const Offset(0, -2000));
    await tester.pumpAndSettle();
    expect(floating().label, 'Today');
  });
}
