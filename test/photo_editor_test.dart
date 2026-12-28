import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tsuishin/app/paper_theme.dart';
import 'package:tsuishin/features/attachments/data/media_image_editor.dart';
import 'package:tsuishin/features/attachments/models/media_caption.dart';
import 'package:tsuishin/features/attachments/models/picked_attachment.dart';
import 'package:tsuishin/features/attachments/view/attachment_caption_page.dart';
import 'package:tsuishin/features/attachments/widgets/image_adjustment_page.dart';
import 'package:tsuishin/features/attachments/widgets/photo_adjustments.dart';
import 'package:tsuishin/features/attachments/widgets/photo_editor_style.dart';
import 'package:tsuishin/l10n/app_localizations.dart';
import 'package:ui_kit/ui_kit.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test('transparent artwork and filter labels stay readable across tools', () {
    for (final theme in [paperLight, paperDarkTheme]) {
      final style = PhotoEditorStyle(theme.colors);
      for (final background in [
        style.filter.background,
        style.crop.background,
        style.paint.background,
        style.blur.background,
        style.tune.background,
      ]) {
        expect(background, style.canvas);
        expect(background.computeLuminance(), greaterThan(.35));
      }
      for (final label in [
        style.filter.previewTextColor,
        style.filter.previewSelectedTextColor,
      ]) {
        final contrast =
            (style.canvas.computeLuminance() + .05) /
            (label.computeLuminance() + .05);
        expect(contrast, greaterThanOrEqualTo(4.5));
      }
    }
  });

  test('all adjustment sliders reset to neutral and preserve alpha', () {
    const identity = <double>[
      1, 0, 0, 0, 0, //
      0, 1, 0, 0, 0, //
      0, 0, 1, 0, 0, //
      0, 0, 0, 1, 0,
    ];
    for (final tool in photoAdjustments) {
      expect(tool.toMatrix(0), identity, reason: tool.id);
      for (final end in [tool.min, tool.max]) {
        final matrix = tool.toMatrix(end);
        expect(matrix, isNot(identity), reason: tool.id);
        expect(matrix.every((value) => value.isFinite), isTrue);
        expect(matrix.skip(15), identity.skip(15), reason: tool.id);
      }
    }
  });

  test('brightness visibly lifts black and darkens white at half travel', () {
    final brightness = photoAdjustments.singleWhere(
      (tool) => tool.id == 'brightness',
    );
    expect(brightness.toMatrix(.5)[4], 90);
    expect(brightness.toMatrix(-.5)[4], -90);
    final saturation = photoAdjustments.singleWhere(
      (tool) => tool.id == 'saturation',
    );
    final gray = saturation.toMatrix(-1);
    expect(gray.sublist(0, 5), gray.sublist(5, 10));
    expect(gray.sublist(0, 5), gray.sublist(10, 15));
  });

  final png = base64Decode(
    'iVBORw0KGgoAAAANSUhEUgAAACAAAAAQCAIAAAD4YuoOAAAAHUlEQVR4nGNQMnahKWIYtWDUglELRi0YtWAoWAAAiGEyEIs/dBIAAAAASUVORK5CYII=',
  );
  final original = PickedAttachment(
    name: 'walk.jpg',
    contentType: 'image/jpeg',
    bytes: png,
    caption: 'Kyoto',
  );

  test(
    'edited attachments use the new dimensions, thumbnail and caption',
    () async {
      final result = await editMediaImage(original, MediaEdit(rendered: png));
      expect(result.name, 'walk.png');
      expect(result.contentType, 'image/png');
      expect(result.width, 32);
      expect(result.height, 16);
      expect(result.preview, isNotEmpty);
      expect(result.caption, 'Kyoto');
      expect(await editMediaImage(original, const MediaEdit()), same(original));
    },
  );

  testWidgets(
    'single photo has one editor entry and edits the original, not the thumbnail',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(375, 812));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          builder: (_, child) => UiTheme(data: paperLight, child: child!),
          home: AttachmentCaptionPage(
            previews: [MemoryImage(png)],
            fullFiles: Future.value([original]),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byType(ListView), findsNothing);
      expect(find.text('Edit'), findsOneWidget);
      expect(
        find.byWidgetPredicate(
          (widget) => widget is UiIconButton && widget.icon == UiIconKind.crop,
        ),
        findsNothing,
      );
      await tester.tap(find.text('Edit'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 450));
      final editor = find.byType(ImageAdjustmentPage);
      expect(
        tester.widget<ImageAdjustmentPage>(editor).bytes,
        same(original.bytes),
      );
      for (var i = 0; i < 20 && find.text('Crop').evaluate().isEmpty; i++) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 20)),
        );
        await tester.pump(const Duration(milliseconds: 100));
      }
      for (final label in [
        'Crop',
        'Adjust',
        'Draw',
        'Text',
        'Blur',
        'Stickers',
        'Done',
      ]) {
        expect(find.text(label), findsOneWidget);
      }
      await tester.tap(find.text('Stickers'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      await tester.tap(find.text('WOW!').first);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      expect(find.text('WOW!'), findsOneWidget);
      await tester.tap(find.byTooltip('Undo'));
      await tester.pump();
      expect(find.text('WOW!'), findsNothing);
      Navigator.of(tester.element(editor)).pop(png);
      await tester.pumpAndSettle();
      final reset = find.byWidgetPredicate(
        (widget) => widget is UiIconButton && widget.tooltip == 'Reset',
      );
      expect(reset, findsOneWidget);
      await tester.tap(reset);
      await tester.pumpAndSettle();
      expect(reset, findsNothing);
    },
  );
}
