import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tsuishin/app/tsuishin_app.dart';
import 'package:tsuishin/features/authentication/data/demo_authentication_repository.dart';
import 'package:tsuishin/features/direct_messages/data/demo_direct_message_repository.dart';
import 'package:ui_kit/ui_kit.dart';

void main() {
  testWidgets('chat search is hidden until the list is pulled down', (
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

    final search = find.byWidgetPredicate(
      (widget) =>
          widget is UiSearchField &&
          widget.variant == UiSearchFieldVariant.centered,
    );
    expect(search.hitTestable(), findsNothing);
    final gesture = await tester.startGesture(
      tester.getCenter(find.byType(CustomScrollView)),
    );
    await gesture.moveBy(const Offset(0, 36));
    await tester.pump();
    expect(
      find.byWidgetPredicate(
        (widget) =>
            widget is Transform &&
            widget.transform.storage[5] > 0 &&
            widget.transform.storage[5] < 1,
      ),
      findsWidgets,
    );
    await gesture.moveBy(const Offset(0, 50));
    await gesture.up();
    await tester.pumpAndSettle();
    expect(search.hitTestable(), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'Aya');
    await tester.pumpAndSettle();
    expect(find.text('Aya Tanaka'), findsOneWidget);
    expect(tester.getSize(search).height, 40);
    final icons = find.descendant(of: search, matching: find.byType(UiIcon));
    expect(icons, findsNWidgets(2));
    for (final icon in icons.evaluate()) {
      expect(tester.getSize(find.byWidget(icon.widget)), const Size(16, 16));
    }
    final clear = find.descendant(
      of: search,
      matching: find.byWidgetPredicate(
        (widget) => widget is UiIcon && widget.kind == UiIconKind.x,
      ),
    );
    expect(
      tester.getCenter(clear).dx,
      greaterThan(tester.getCenter(search).dx),
    );
    await tester.tap(clear);
    await tester.pumpAndSettle();
    expect(find.text('Search'), findsOneWidget);
  });
}
