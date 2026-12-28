import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_kit/ui_kit.dart';

import '../tool/gallery/main.dart' as gallery;

void main() {
  testWidgets('gallery renders Messaging and supports RTL', (tester) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    gallery.main();
    await tester.pump();
    await tester.pump();
    expect(find.text('Messaging'), findsWidgets);
    await tester.binding.setSurfaceSize(const Size(800, 600));
    await tester.pump();
    final toggle = find.byType(UiToggle).first;
    await tester.tap(toggle);
    await tester.pump();
    expect(Directionality.of(tester.element(toggle)), TextDirection.rtl);
  });
}
