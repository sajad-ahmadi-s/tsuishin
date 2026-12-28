import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tsuishin/app/paper_theme.dart';
import 'package:tsuishin/features/direct_messages/models/direct_message.dart';
import 'package:tsuishin/features/direct_messages/widgets/pinned_message_banner.dart';
import 'package:tsuishin/l10n/app_localizations.dart';
import 'package:ui_kit/ui_kit.dart';

void main() {
  final first = DirectMessage(
    '1',
    1,
    'a',
    List.filled(30, 'A long message ').join(),
    DateTime(2026),
  );
  final second = DirectMessage(
    '2',
    2,
    'b',
    'image_picker.png',
    DateTime(2026),
    attachment: const DirectAttachment(
      objectPath: 'photo',
      fileName: 'image_picker.png',
      contentType: 'image/png',
      sizeBytes: 100,
    ),
  );

  Future<void> pumpBanner(
    WidgetTester tester,
    List<DirectMessage> messages, {
    ValueChanged<DirectMessage>? onOpen,
    ValueChanged<DirectMessage>? onUnpin,
    TextScaler textScaler = TextScaler.noScaling,
  }) => tester.pumpWidget(
    MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      builder: (_, child) => UiTheme(data: paperLight, child: child!),
      home: Scaffold(
        body: MediaQuery(
          data: MediaQueryData(textScaler: textScaler),
          child: Center(
            child: SizedBox(
              width: 340,
              child: PinnedMessageBanner(
                messages: messages,
                onOpen: onOpen ?? (_) {},
                onUnpin: onUnpin,
              ),
            ),
          ),
        ),
      ),
    ),
  );

  testWidgets('compact pin opens its message and only unpins from the list', (
    tester,
  ) async {
    DirectMessage? opened;
    DirectMessage? unpinned;
    await pumpBanner(
      tester,
      [second, first],
      onOpen: (message) => opened = message,
      onUnpin: (message) => unpinned = message,
    );
    final buttons = find.byType(UiIconButton);
    expect(buttons, findsOneWidget);
    final list = tester.getRect(buttons);
    final banner = tester.getRect(find.byType(PinnedMessageBanner));
    expect(banner.right - list.right, greaterThanOrEqualTo(12));
    expect(banner.height, 48);
    expect(find.text('Unpin'), findsNothing);
    expect(find.text('Photo'), findsOneWidget);
    await tester.tap(find.text('Photo'));
    expect(opened, second);
    await tester.tap(buttons);
    await tester.pumpAndSettle();
    expect(unpinned, isNull);
    await tester.tap(find.text('Unpin').first);
    await tester.pumpAndSettle();
    expect(unpinned, second);
  });

  testWidgets('single pin and large text fit', (tester) async {
    await pumpBanner(tester, [first], textScaler: const TextScaler.linear(2));
    expect(find.byType(UiIconButton), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
