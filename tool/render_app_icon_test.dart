import 'package:tsuishin/app/paper_theme.dart';
import 'package:tsuishin/app/widgets/branding/postscript_logo.dart';

import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_kit/ui_kit.dart';

void main() {
  testWidgets('render original app icon', (tester) async {
    await tester.binding.setSurfaceSize(const Size(1024, 1024));
    final key = GlobalKey();
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: UiTheme(
          data: paperLight,
          child: RepaintBoundary(
            key: key,
            child: const ColoredBox(
              color: Color(0xFFF6F1E8),
              child: Center(child: PostscriptLogo(size: 760)),
            ),
          ),
        ),
      ),
    );
    await tester.runAsync(() async {
      await precacheImage(
        const AssetImage('assets/branding/tsuishin-calligraphy.png'),
        tester.element(find.byType(PostscriptLogo)),
      );
    });
    await tester.pump();
    final boundary =
        key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    await tester.runAsync(() async {
      final image = await boundary.toImage();
      final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
      await File('assets/branding/app-icon.png')
          .writeAsBytes(bytes!.buffer.asUint8List());
      image.dispose();
    });
  });
}
