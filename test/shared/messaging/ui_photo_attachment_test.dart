import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tsuishin/app/paper_theme.dart';
import 'package:tsuishin/app/widgets/messaging/message_bubble.dart';
import 'package:tsuishin/features/attachments/widgets/photo_attachment.dart';
import 'package:tsuishin/features/attachments/widgets/photo_viewer.dart';
import 'package:tsuishin/features/direct_messages/widgets/message_composer.dart';
import 'package:ui_kit/ui_kit.dart';

void main() {
  final image = MemoryImage(
    base64Decode(
      'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mP8/x8AAwMCAO+aGAAAAABJRU5ErkJggg==',
    ),
  );

  testWidgets(
    'photo keeps its image state while changing from frosted preview to full image',
    (tester) async {
      final nextImage = MemoryImage(Uint8List.fromList(image.bytes));
      Widget photo(ImageProvider source, bool frosted) => MaterialApp(
        home: UiTheme(
          data: paperLight,
          child: Scaffold(
            body: PhotoAttachment(
              image: source,
              label: 'Photo',
              onOpen: null,
              frosted: frosted,
            ),
          ),
        ),
      );
      await tester.pumpWidget(photo(image, true));
      final imageState = tester.state(find.byType(Image));
      expect(tester.widget<Image>(find.byType(Image)).gaplessPlayback, isTrue);
      expect(
        tester.widget<ImageFiltered>(find.byType(ImageFiltered)).enabled,
        isTrue,
      );
      await tester.pumpWidget(photo(nextImage, false));
      expect(identical(tester.state(find.byType(Image)), imageState), isTrue);
      expect(
        tester.widget<ImageFiltered>(find.byType(ImageFiltered)).enabled,
        isFalse,
      );
    },
  );

  testWidgets('photo keeps its size when upload becomes a confirmed message', (
    tester,
  ) async {
    Widget bubble(String timestamp, Widget? control) => MaterialApp(
      home: UiTheme(
        data: paperLight,
        child: Scaffold(
          body: MessageBubble(
            outgoing: true,
            timestamp: timestamp,
            status: timestamp.isEmpty
                ? MessageStatus.pending
                : MessageStatus.sent,
            body: PhotoAttachment(
              image: image,
              label: 'Photo',
              onOpen: null,
              aspectRatio: 2 / 3,
              transferControl: control,
            ),
          ),
        ),
      ),
    );
    await tester.pumpWidget(bubble('', const SizedBox(width: 48, height: 48)));
    final photoBefore = tester.getSize(find.byType(PhotoAttachment));
    final bubbleBefore = tester.getSize(find.byType(MessageBubble));
    expect(photoBefore.width, closeTo(240, .1));
    expect(photoBefore.height, closeTo(360, .1));
    await tester.pumpWidget(bubble('15:02', null));
    expect(tester.getSize(find.byType(PhotoAttachment)), photoBefore);
    expect(tester.getSize(find.byType(MessageBubble)), bubbleBefore);
  });

  for (final direction in TextDirection.values) {
    testWidgets(
      'photo attachment exposes open, progress and cancel in ${direction.name}',
      (tester) async {
        var opened = false;
        var cancelled = false;
        await tester.pumpWidget(
          MaterialApp(
            home: UiTheme(
              data: paperLight,
              child: Directionality(
                textDirection: direction,
                child: Scaffold(
                  body: Center(
                    child: PhotoAttachment(
                      image: image,
                      label: 'Open photo',
                      onOpen: () => opened = true,
                      progress: .5,
                      cancelLabel: 'Cancel upload',
                      onCancel: () => cancelled = true,
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
        expect(find.byType(UiProgressBar), findsOneWidget);
        await tester.tap(
          find.byWidgetPredicate(
            (widget) =>
                widget is UiIconButton && widget.tooltip == 'Cancel upload',
          ),
        );
        expect(cancelled, isTrue);
        await tester.tapAt(
          tester.getTopLeft(find.byType(PhotoAttachment)) +
              const Offset(15, 15),
        );
        expect(opened, isTrue);
      },
    );
  }

  testWidgets('photo viewer provides zoom and a close action', (tester) async {
    var closed = false;
    await tester.pumpWidget(
      MaterialApp(
        home: UiTheme(
          data: const UiThemeData.midnight(),
          child: PhotoViewer(
            image: image,
            label: 'Photo',
            closeLabel: 'Close',
            onClose: () => closed = true,
          ),
        ),
      ),
    );
    expect(find.byType(InteractiveViewer), findsOneWidget);
    expect(
      tester.getCenter(find.byType(UiIconButton)).dx,
      lessThan(tester.getCenter(find.byType(InteractiveViewer)).dx),
    );
    await tester.tap(
      find.byWidgetPredicate(
        (widget) => widget is UiIconButton && widget.tooltip == 'Close',
      ),
    );
    expect(closed, isTrue);
  });
  testWidgets('composer offers an optional attachment action', (tester) async {
    final controller = TextEditingController();
    addTearDown(controller.dispose);
    var opened = false;
    await tester.pumpWidget(
      MaterialApp(
        home: UiTheme(
          data: paperLight,
          child: Scaffold(
            body: MessageComposer(
              controller: controller,
              messageLabel: 'Message',
              sendLabel: 'Send',
              onSend: null,
              attachLabel: 'Attach',
              onAttach: () => opened = true,
            ),
          ),
        ),
      ),
    );
    await tester.tap(
      find.byWidgetPredicate(
        (widget) => widget is UiIconButton && widget.tooltip == 'Attach',
      ),
    );
    expect(opened, isTrue);
  });
}
