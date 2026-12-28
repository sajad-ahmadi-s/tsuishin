import 'package:tsuishin/app/paper_theme.dart';
import 'package:tsuishin/app/widgets/messaging/message_bubble.dart';

import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ui_kit/ui_kit.dart';

void main() {
  for (final direction in TextDirection.values) {
    for (final outgoing in [false, true]) {
      testWidgets(
        'bubble fits content and metadata stays at the trailing edge in ${direction.name}, outgoing=$outgoing',
        (tester) async {
          await tester.pumpWidget(
            MaterialApp(
              home: Scaffold(
                body: UiTheme(
                  data: paperLight,
                  child: Directionality(
                    textDirection: direction,
                    child: Column(
                      children: [
                        MessageBubble(
                          key: const ValueKey('short'),
                          body: const Text('Hi'),
                          timestamp: '09:08',
                          outgoing: outgoing,
                          status: outgoing ? MessageStatus.read : null,
                        ),
                        MessageBubble(
                          key: const ValueKey('long'),
                          body: const Text(
                            'A considerably longer message that should need more room',
                          ),
                          timestamp: '09:09',
                          outgoing: outgoing,
                          status: outgoing ? MessageStatus.read : null,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          );
          final shortPaint = find.descendant(
            of: find.byKey(const ValueKey('short')),
            matching: find.byWidgetPredicate(
              (widget) => widget is CustomPaint && widget.painter != null,
            ),
          );
          final longPaint = find.descendant(
            of: find.byKey(const ValueKey('long')),
            matching: find.byWidgetPredicate(
              (widget) => widget is CustomPaint && widget.painter != null,
            ),
          );
          expect(
            tester.getSize(shortPaint).width,
            lessThan(tester.getSize(longPaint).width),
          );
          final time = tester.getRect(find.text('09:08'));
          final bubble = tester.getRect(shortPaint);
          final inset = direction == TextDirection.ltr
              ? bubble.right - time.right
              : time.left - bubble.left;
          expect(inset, closeTo(outgoing ? 35 : 14, 1));
          expect(tester.takeException(), isNull);
        },
      );
    }
  }
  for (final dark in [false, true]) {
    for (final direction in TextDirection.values) {
      for (final outgoing in [false, true]) {
        testWidgets(
          'tail fill and join match body in ${direction.name}, outgoing=$outgoing, dark=$dark',
          (tester) async {
            final theme =
                (dark
                        ? const UiThemeData.midnight()
                        : const UiThemeData.lavender())
                    .withAccent(const Color(0xFF8052C5));
            final boundary = GlobalKey();
            await tester.pumpWidget(
              MaterialApp(
                home: Scaffold(
                  body: Align(
                    alignment: Alignment.topLeft,
                    child: UiTheme(
                      data: theme,
                      child: Directionality(
                        textDirection: direction,
                        child: RepaintBoundary(
                          key: boundary,
                          child: SizedBox(
                            width: 240,
                            height: 160,
                            child: ColoredBox(
                              color: theme.colors.cream0,
                              child: Padding(
                                padding: const EdgeInsets.all(12),
                                child: MessageBubble(
                                  body: const SizedBox(width: 100, height: 32),
                                  timestamp: '',
                                  outgoing: outgoing,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            );
            await tester.pumpAndSettle();
            final paint = find.descendant(
              of: find.byType(MessageBubble),
              matching: find.byWidgetPredicate(
                (widget) => widget is CustomPaint && widget.painter != null,
              ),
            );
            final origin = tester.getTopLeft(find.byKey(boundary));
            final rect = tester.getRect(paint).shift(-origin);
            final render =
                boundary.currentContext!.findRenderObject()!
                    as RenderRepaintBoundary;
            await tester.runAsync(() async {
              final image = await render.toImage(pixelRatio: 1);
              final bytes = (await image.toByteData(
                format: ui.ImageByteFormat.rawRgba,
              ))!;
              List<int> pixel(double x, double y) {
                final offset = (y.floor() * image.width + x.floor()) * 4;
                return List.generate(
                  4,
                  (index) => bytes.getUint8(offset + index),
                );
              }

              final right = outgoing != (direction == TextDirection.rtl);
              final body = pixel(rect.center.dx, rect.bottom - 8);
              // The old separate tail left a border seam here and composited alpha twice.
              final join = pixel(
                right ? rect.right - 1 : rect.left,
                rect.bottom - 8,
              );
              final tail = pixel(
                right ? rect.right + 1 : rect.left - 2,
                rect.bottom - 3,
              );
              expect(join, body);
              expect(tail, body);
              image.dispose();
            });
          },
        );
      }
    }
  }
}
