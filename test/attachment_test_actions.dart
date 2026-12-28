import 'package:flutter_test/flutter_test.dart';
import 'package:tsuishin/features/attachments/view/attachment_caption_page.dart';
import 'package:tsuishin/features/attachments/view/recent_file_picker.dart';
import 'package:ui_kit/ui_kit.dart';

Future<void> chooseFilesSource(WidgetTester tester) async {
  await tester.tap(find.text('Browse files'));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 400));
  await tester.pump();
}

Future<void> sendSelectedFile(WidgetTester tester) async {
  await tester.tap(
    find.descendant(
      of: find.byType(RecentFilePicker),
      matching: find.byWidgetPredicate(
        (widget) => widget is UiIconButton && widget.tooltip == 'Send',
      ),
    ),
  );
}

Future<void> confirmCaption(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 400));
  await tester.pump();
  await tester.tap(
    find.descendant(
      of: find.byType(AttachmentCaptionPage),
      matching: find.byWidgetPredicate(
        (widget) => widget is UiIconButton && widget.tooltip == 'Send',
      ),
    ),
  );
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 400));
  await tester.pump();
}
