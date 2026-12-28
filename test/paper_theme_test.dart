import 'package:tsuishin/app/widgets/messaging/message_bubble.dart';
import 'package:ui_kit/ui_kit.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tsuishin/app/app_theme_data.dart';
import 'package:tsuishin/app/paper_theme.dart';
import 'package:tsuishin/features/settings/models/app_theme.dart';

void main() {
  testWidgets(
    'short messages fit the time and receipt on one line in both directions',
    (tester) async {
      for (final direction in TextDirection.values) {
        await tester.pumpWidget(
          MaterialApp(
            home: Directionality(
              textDirection: direction,
              child: const UiTheme(
                data: paperLight,
                child: MessageColors(
                  indigo: true,
                  outgoing: MessageColors.lightFill,
                  child: MessageBubble(
                    body: Text('Hi'),
                    timestamp: '9:42',
                    outgoing: true,
                    status: MessageStatus.read,
                  ),
                ),
              ),
            ),
          ),
        );
        final text = tester.getRect(find.text('Hi'));
        final stamp = tester.getRect(find.text('9:42'));
        expect(stamp.bottom, closeTo(text.bottom, 1));
        expect(
          direction == TextDirection.ltr
              ? stamp.left - text.right
              : text.left - stamp.right,
          greaterThanOrEqualTo(8),
        );
      }
    },
  );

  test(
    'explicit Paper stays light and other themes keep their accent tint',
    () {
      const accent = Color(0xFFE0557F);
      final light = paperLight.withAccent(accent);
      final midnight = appThemeData(AppTheme.midnight).withAccent(accent);
      expect(
        outgoingMessageColor(AppTheme.paper, light, useDark: true),
        MessageColors.lightFill,
      );
      expect(
        outgoingMessageColor(AppTheme.midnight, midnight, useDark: false),
        Color.alphaBlend(midnight.colors.sage3, midnight.colors.cream0),
      );
    },
  );

  test('Paper light retains its custom palette', () {
    expect(paperLight.colors.cream0, const Color(0xFFF7EFE4));
    expect(paperLight.colors.cream1, const Color(0xFFFFFAF5));
    expect(paperLight.colors.cream2, const Color(0xFFDED4C8));
    expect(paperLight.colors.creamShadow, const Color(0xFFD0C9BA));
    expect(paperLight.colors.surfaceMute, const Color(0xFFEDE9DF));
    expect(paperLight.colors.sage3, const Color(0xFFE5EAE5));
    expect(paperLight.colors.ink0, const Color(0xFF16171D));
    expect(paperLight.colors.ink1, const Color(0xFF343630));
    expect(paperLight.colors.ink2, const Color(0xFF605C59));
    expect(paperLight.colors.ink3, const Color(0xFF74776F));
    expect(paperLight.colors.ink4, const Color(0xFF999B92));
    expect(paperLight.colors.ai4, const Color(0xFF253674));
  });

  test(
    'paper message surfaces survive accent changes and retain ink contrast',
    () {
      for (final theme in [paperLight, paperDarkTheme]) {
        final accented = theme.withAccent(const Color(0xFFE0557F));
        expect(accented.colors.cream1, theme.colors.cream1);
        expect(
          outgoingMessageColor(
            AppTheme.system,
            accented,
            useDark: theme == paperDarkTheme,
          ),
          theme == paperDarkTheme
              ? MessageColors.darkFill
              : MessageColors.lightFill,
        );
        final fill = theme == paperDarkTheme
            ? MessageColors.darkFill
            : MessageColors.lightFill;
        for (final (surface, foreground) in [
          (theme.colors.cream1, theme.colors.ink0),
          (theme.colors.cream1, theme.colors.ink2),
          (fill, MessageColors.onIndigo),
          (fill, MessageColors.secondary),
          (
            Color.alphaBlend(const Color(0x99000000), const Color(0xffffffff)),
            const Color(0xffffffff),
          ),
          (theme.colors.primaryFill, theme.colors.onPrimary),
        ]) {
          final ink = foreground.computeLuminance();
          final background = surface.computeLuminance();
          final contrast = ink > background
              ? (ink + .05) / (background + .05)
              : (background + .05) / (ink + .05);
          expect(contrast, greaterThanOrEqualTo(4.5));
        }
      }
    },
  );
}
