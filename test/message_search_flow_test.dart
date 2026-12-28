import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tsuishin/features/direct_messages/cubit/direct_thread_cubit.dart';
import 'package:tsuishin/features/direct_messages/widgets/message_timeline.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tsuishin/app/tsuishin_app.dart';
import 'package:tsuishin/features/authentication/data/demo_authentication_repository.dart';
import 'package:tsuishin/features/direct_messages/data/demo_direct_message_repository.dart';
import 'package:tsuishin/app/widgets/navigation/chat_navigation_bar.dart';

import 'package:tsuishin/app/widgets/messaging/message_text.dart';
import 'package:ui_kit/ui_kit.dart';

Future<void> _openSearch(WidgetTester tester) async {
  expect(
    find.byWidgetPredicate(
      (widget) => widget is UiAction && widget.label == 'Search messages',
    ),
    findsNothing,
  );
  await tester.tap(find.byType(ChatTitle));
  await tester.pumpAndSettle();
  await tester.tap(
    find.byWidgetPredicate(
      (widget) => widget is UiAction && widget.label == 'Search messages',
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('search opens and navigates to a matching message', (
    tester,
  ) async {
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
    await tester.tap(find.text('Aya Tanaka'));
    await tester.pumpAndSettle();
    expect(find.byType(ChatTitle), findsOneWidget);
    await _openSearch(tester);
    await tester.enterText(find.byType(UiSearchField), 'sending a message');
    await tester.testTextInput.receiveAction(TextInputAction.search);
    await tester.pumpAndSettle();
    expect(
      find.text('Hi! Try sending a message in this demo thread.'),
      findsOneWidget,
    );
    await tester.tap(
      find.text('Hi! Try sending a message in this demo thread.'),
    );
    await tester.pumpAndSettle();
    expect(find.byType(ChatTitle), findsOneWidget);
    expect(
      find.text('Hi! Try sending a message in this demo thread.'),
      findsOneWidget,
    );
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();
  });
  testWidgets('search jumps to an older result beyond the loaded pages', (
    tester,
  ) async {
    final auth = DemoAuthenticationRepository();
    await auth.signIn(
      DemoAuthenticationRepository.email,
      DemoAuthenticationRepository.password,
    );
    final repository = DemoDirectMessageRepository('demo-account');
    for (var i = 0; i < 100; i++) {
      await repository.send(
        'demo-thread',
        'older-$i',
        'Older message $i${' wrap' * (i % 27)}',
      );
    }
    await repository.send(
      'demo-thread',
      'target',
      'Distinct old search target',
    );
    for (var i = 0; i < 120; i++) {
      await repository.send('demo-thread', 'history-$i', 'History message $i');
    }
    await tester.pumpWidget(
      TsuishinApp(repository: auth, directMessages: (_) => repository),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Aya Tanaka'));
    await tester.pumpAndSettle();
    await _openSearch(tester);
    await tester.enterText(
      find.byType(UiSearchField),
      'Distinct old search target',
    );
    await tester.testTextInput.receiveAction(TextInputAction.search);
    await tester.pumpAndSettle();
    await tester.tap(
      find.widgetWithText(UiPressable, 'Distinct old search target'),
    );
    await tester.pumpAndSettle();
    expect(
      find
          .widgetWithText(MessageText, 'Distinct old search target')
          .hitTestable(),
      findsOneWidget,
    );
    final target = find.widgetWithText(
      MessageText,
      'Distinct old search target',
    );
    final viewport = find.byType(CustomScrollView).first;
    expect(
      tester.getCenter(target).dy,
      closeTo(tester.getCenter(viewport).dy, 120),
    );
    final cubit = tester
        .element(find.byType(MessageTimeline))
        .read<DirectThreadCubit>();
    expect(cubit.state.hasOlder, isTrue);
    expect(cubit.state.hasNewer, isTrue);
    final original = tester.getRect(target);
    await cubit.loadOlder();
    await tester.pumpAndSettle();
    expect(tester.getRect(target), original);
    await cubit.loadNewer();
    await tester.pumpAndSettle();
    expect(tester.getRect(target), original);
    expect(cubit.state.messages.length, 120);
    final scroll = tester
        .widget<MessageTimeline>(find.byType(MessageTimeline))
        .controller;
    // Exercise prefetch while a real, variable-height row is on screen.
    for (final newer in [true, false]) {
      final position = scroll.position;
      final offset = newer
          ? position.minScrollExtent + 200
          : position.maxScrollExtent - 200;
      final before = cubit.state.messages.length;
      scroll.jumpTo(offset);
      await tester.pumpAndSettle();
      expect(cubit.state.messages.length, greaterThan(before));
      expect(scroll.offset, closeTo(offset, .01));
    }
    final selected = cubit.state.messages.singleWhere(
      (row) => row.id == 'target',
    );
    await cubit.revealSearchResult(selected);
    await tester.pumpAndSettle();
    expect(tester.getRect(target), original);
    final other = cubit.state.messages.singleWhere(
      (row) => row.id == 'history-35',
    );
    await cubit.revealSearchResult(other);
    await tester.pumpAndSettle();
    expect(find.text(other.body).hitTestable(), findsOneWidget);
    await tester.tap(
      find.byWidgetPredicate(
        (w) => w is UiIconButton && w.tooltip == 'Jump to latest',
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('History message 119').hitTestable(), findsOneWidget);
    expect(cubit.state.historyAnchor, isNull);
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();
  });
}
