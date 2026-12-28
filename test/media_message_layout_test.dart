import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tsuishin/app/paper_theme.dart';
import 'package:tsuishin/features/attachments/logic/attachment_preview.dart';
import 'package:tsuishin/features/attachments/logic/attachment_size.dart';
import 'package:tsuishin/app/widgets/messaging/message_bubble.dart';
import 'package:tsuishin/features/attachments/widgets/media_frame.dart';
import 'package:ui_kit/ui_kit.dart';

void main() {
  test('formats bounded file transfer sizes and recognizes visual media', () {
    expect(attachmentTransferLabel(1024, 2048), '1.0 KB / 2.0 KB');
    expect(attachmentTransferLabel(8, 4), '4 B / 4 B');
    expect(attachmentTransferLabel(0, 0), '0 B');
    expect(isVisualAttachment('image/png'), isTrue);
    expect(isVisualAttachment('video/mp4'), isTrue);
    expect(isVisualAttachment('application/pdf'), isFalse);
  });

  testWidgets('visual message places timestamp over media', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: UiTheme(
          data: paperLight,
          child: const Scaffold(
            body: MessageBubble(
              mediaOverlay: true,
              outgoing: true,
              timestamp: '12:30',
              body: MediaFrame(
                aspectRatio: 1.5,
                child: ColoredBox(color: Color(0xFF445566)),
              ),
            ),
          ),
        ),
      ),
    );
    final frame = tester.getRect(find.byType(MediaFrame));
    final timestamp = tester.getRect(find.text('12:30'));
    expect(frame.contains(timestamp.center), isTrue);
    expect(timestamp.right, lessThan(frame.right));
    expect(timestamp.bottom, lessThan(frame.bottom));
  });

  testWidgets('Mist aligns caption time with the trailing edge', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: UiTheme(
          data: const UiThemeData.mist(),
          child: const Scaffold(
            body: MessageBubble(
              mediaOverlay: true,
              mediaCaption: 'Sunset',
              outgoing: true,
              timestamp: '12:30',
              body: MediaFrame(
                aspectRatio: 1.5,
                child: ColoredBox(color: Color(0xFF445566)),
              ),
            ),
          ),
        ),
      ),
    );
    final frame = tester.getRect(find.byType(MediaFrame));
    final caption = tester.getRect(find.text('Sunset'));
    final timestamp = tester.getRect(find.text('12:30'));
    expect(caption.top, greaterThan(frame.bottom));
    expect(timestamp.bottom, closeTo(caption.bottom, 1));
    expect(timestamp.right, closeTo(frame.right - 9, 1));
  });

  testWidgets('Paper caption keeps the time and receipt at the media edge', (
    tester,
  ) async {
    for (final caption in [
      'Hi',
      'A longer caption that wraps over several lines below the photo',
    ]) {
      await tester.pumpWidget(
        MaterialApp(
          home: UiTheme(
            data: paperLight,
            child: Scaffold(
              body: MessageColors(
                indigo: true,
                outgoing: MessageColors.lightFill,
                child: MessageBubble(
                  outgoing: true,
                  mediaOverlay: true,
                  mediaCaption: caption,
                  timestamp: '17:52',
                  status: MessageStatus.sent,
                  body: const MediaFrame(
                    aspectRatio: 1,
                    child: SizedBox.expand(),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      final frame = tester.getRect(find.byType(MediaFrame));
      final label = tester.getRect(find.text(caption));
      final time = tester.getRect(find.text('17:52'));
      final check = tester.getRect(find.byType(UiIcon));
      expect(frame.width, 280);
      expect(check.right, closeTo(frame.right - 9, 1));
      expect(time.right, closeTo(check.left - 3, 1));
      expect(time.bottom, closeTo(label.bottom, 1));
      expect(label.left, closeTo(frame.left + 9, 1));
    }
  });
}
