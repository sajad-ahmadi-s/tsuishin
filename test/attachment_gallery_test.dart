import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tsuishin/app/paper_theme.dart';
import 'package:tsuishin/features/attachments/widgets/attachment_gallery.dart';
import 'package:ui_kit/ui_kit.dart';

void main() {
  testWidgets('recent photos and attachment sources are interactive', (
    tester,
  ) async {
    int? selected;
    var openedFiles = false;
    await tester.pumpWidget(
      MaterialApp(
        home: UiTheme(
          data: paperLight,
          child: Scaffold(
            body: Column(
              children: [
                AttachmentTabBar(
                  selected: AttachmentPickerTab.gallery,
                  onCamera: () {},
                  onGallery: () {},
                  onFile: () => openedFiles = true,
                  cameraLabel: 'Camera',
                  galleryLabel: 'Photo',
                  fileLabel: 'File',
                ),
                Expanded(
                  child: AttachmentGallery(
                    galleryLabel: 'Photo',
                    photos: const [null, null],
                    onPhoto: (index) => selected = index,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    Finder control(String label) => find.byWidgetPredicate(
      (widget) => widget is UiPressable && widget.semanticLabel == label,
    );
    await tester.tap(find.byKey(const ValueKey('photo-open-1')));
    expect(selected, 1);
    await tester.tap(control('File'));
    expect(openedFiles, isTrue);
  });

  testWidgets(
    'selected gallery uses the active theme and sits above the grid',
    (tester) async {
      const theme = UiThemeData.lavender();
      await tester.pumpWidget(
        MaterialApp(
          home: UiTheme(
            data: theme,
            child: Scaffold(
              body: Column(
                children: [
                  AttachmentTabBar(
                    selected: AttachmentPickerTab.gallery,
                    onCamera: () {},
                    onGallery: () {},
                    onFile: () {},
                    cameraLabel: 'Camera',
                    galleryLabel: 'Photo',
                    fileLabel: 'File',
                  ),
                  Expanded(
                    child: AttachmentGallery(
                      galleryLabel: 'Photo',
                      photos: const [],
                      onPhoto: (_) {},
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
      expect(find.byType(UiIcon), findsNothing);
      expect(
        tester.widget<Text>(find.text('Photo')).style!.color,
        theme.colors.onPrimary,
      );
      expect(
        tester.widget<Text>(find.text('File')).style!.color,
        theme.colors.ink0,
      );
      expect(
        tester.getBottomLeft(find.byType(AttachmentTabBar)).dy,
        lessThanOrEqualTo(tester.getTopLeft(find.byType(GridView)).dy),
      );
    },
  );
}
