import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tsuishin/app/paper_theme.dart';
import 'package:tsuishin/features/direct_messages/models/direct_message.dart';
import 'package:tsuishin/features/direct_messages/widgets/forward_message_quote.dart';
import 'package:tsuishin/l10n/app_localizations.dart';
import 'package:ui_kit/ui_kit.dart';

void main() {
  Future<void> showQuote(WidgetTester tester, DirectMessage message) =>
      tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: UiTheme(
            data: paperLight,
            child: Scaffold(
              body: ForwardMessageQuote(
                message: message,
                author: 'Forwarded from You',
                count: 1,
              ),
            ),
          ),
        ),
      );

  DirectMessage message(String body, [DirectAttachment? attachment]) =>
      DirectMessage(
        'id',
        1,
        'sender',
        body,
        DateTime(2026),
        attachment: attachment,
      );

  const photo = DirectAttachment(
    objectPath: 'photo',
    fileName: 'generated-name.png',
    contentType: 'image/png',
    sizeBytes: 10,
    preview: 'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mP8/x8AAwMCAO+/a4sAAAAASUVORK5CYII=',
  );
  const file = DirectAttachment(
    objectPath: 'file',
    fileName: 'report.pdf',
    contentType: 'application/pdf',
    sizeBytes: 10,
  );

  testWidgets('shows media thumbnail and caption without generated filename', (
    tester,
  ) async {
    await showQuote(tester, message('Sunset', photo));
    expect(find.text('Sunset'), findsOneWidget);
    expect(find.byType(Image), findsOneWidget);
    expect(find.text('generated-name.png'), findsNothing);
    await showQuote(tester, message('generated-name.png', photo));
    expect(find.text('Photo'), findsOneWidget);
  });

  testWidgets('shows file captions and preserves text and emoji', (
    tester,
  ) async {
    await showQuote(tester, message('Quarterly results', file));
    expect(find.text('Quarterly results'), findsOneWidget);
    await showQuote(tester, message('report.pdf', file));
    expect(find.text('report.pdf'), findsOneWidget);
    await showQuote(tester, message('Hello ❤️'));
    expect(find.text('Hello ❤️'), findsOneWidget);
    await showQuote(tester, message('😂'));
    expect(find.text('😂'), findsOneWidget);
  });
}
