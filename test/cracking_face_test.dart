import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tsuishin/app/paper_theme.dart';
import 'package:tsuishin/app/widgets/messaging/emoji_picker.dart';
import 'package:ui_kit/ui_kit.dart';

void main() {
  testWidgets('Cracking Face paints in color and inserts the Unicode emoji', (
    tester,
  ) async {
    const face = '\u{1FAEB}';
    const family = 'CrackingFaceFallback';
    await tester.runAsync(
      () => (FontLoader(
        family,
      )..addFont(rootBundle.load('assets/fonts/$family.ttf'))).load(),
    );
    String? selected;
    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData(fontFamilyFallback: const [family]),
        home: UiTheme(
          data: paperLight,
          child: Scaffold(
            body: EmojiPicker(
              searchLabel: 'Search',
              onSelected: (value) => selected = value,
            ),
          ),
        ),
      ),
    );
    final cell = find.text(face);
    final boundary = tester
        .element(cell)
        .findAncestorRenderObjectOfType<RenderRepaintBoundary>()!;
    await tester.runAsync(() async {
      final image = await boundary.toImage();
      final pixels = (await image.toByteData(
        format: ui.ImageByteFormat.rawRgba,
      ))!;
      image.dispose();
      var gold = 0;
      for (var i = 0; i < pixels.lengthInBytes; i += 4) {
        if (pixels.getUint8(i) > 210 &&
            pixels.getUint8(i + 1) > 120 &&
            pixels.getUint8(i + 2) < 110) {
          gold++;
        }
      }
      expect(gold, greaterThan(100));
    });
    await tester.tap(cell);
    await tester.pumpAndSettle();
    expect(selected, face);
  });
}
