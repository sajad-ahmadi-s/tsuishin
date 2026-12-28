import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tsuishin/app/tsuishin_app.dart';
import 'package:tsuishin/features/authentication/data/demo_authentication_repository.dart';
import 'package:tsuishin/features/direct_messages/data/demo_direct_message_repository.dart';
import 'package:tsuishin/features/direct_messages/view/contact_picker.dart';
import 'package:ui_kit/ui_kit.dart';

void main() {
  testWidgets('compose sheet supports sorting, search and closing', (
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
    await tester.tap(
      find.byWidgetPredicate(
        (widget) =>
            widget is UiIconButton && widget.icon == UiIconKind.squarePencil,
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byType(UiSheetHeader), findsOneWidget);
    final header = tester.widget<UiSheetHeader>(find.byType(UiSheetHeader));
    expect((header.leading as UiIconButton).icon, UiIconKind.x);
    await tester.tap(
      find.byWidgetPredicate(
        (widget) =>
            widget is UiIconButton && widget.icon == UiIconKind.sortLines,
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Recent chats'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.descendant(
        of: find.byType(UiSearchField),
        matching: find.byType(TextField),
      ),
      'unmatched',
    );
    await tester.pumpAndSettle();
    expect(
      find.descendant(
        of: find.byType(ContactPicker),
        matching: find.text('Aya Tanaka'),
      ),
      findsNothing,
    );
    await tester.tap(
      find.descendant(
        of: find.byType(UiSheetHeader),
        matching: find.byWidgetPredicate(
          (widget) => widget is UiIconButton && widget.icon == UiIconKind.x,
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byType(ContactPicker), findsNothing);
  });
}
