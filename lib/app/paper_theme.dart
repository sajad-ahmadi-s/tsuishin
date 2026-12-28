import 'package:flutter/widgets.dart';
import 'package:ui_kit/ui_kit.dart';

/// Paper bubbles retain their original tint even when the accent changes.
class MessageColors extends InheritedWidget {
  const MessageColors({
    required this.outgoing,
    required this.indigo,
    required super.child,
    super.key,
  });
  final Color outgoing;
  final bool indigo;
  static const lightFill = Color(0xff303d80);
  static const darkFill = Color(0xff354784);
  static const onIndigo = Color(0xffffffff);
  static const secondary = Color(0xffe1e6ff);
  static bool usesIndigo(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<MessageColors>()?.indigo ??
      false;

  static Color outgoingOf(BuildContext context) {
    final palette = context.dependOnInheritedWidgetOfExactType<MessageColors>();
    if (palette != null) return palette.outgoing;
    final colors = UiTheme.of(context).colors;
    return Color.alphaBlend(colors.sage3, colors.cream0);
  }

  @override
  bool updateShouldNotify(MessageColors oldWidget) =>
      indigo != oldWidget.indigo || outgoing != oldWidget.outgoing;
}

const paperLight = UiThemeData(
  colors: UiThemeColors.custom(
    cream0: Color(0xFFF7EFE4),
    cream1: Color(0xFFFFFAF5),
    cream2: Color(0xFFDED4C8),
    creamShadow: Color(0xFFD0C9BA),
    surfaceMute: Color(0xFFEDE9DF),
    sage0: UiColors.sage0,
    sage1: UiColors.sage1,
    sage2: UiColors.sage2,
    sage3: Color(0xFFE5EAE5),
    ink0: Color(0xFF16171D),
    ink1: Color(0xFF343630),
    ink2: Color(0xFF605C59),
    ink3: Color(0xFF74776F),
    ink4: Color(0xFF999B92),
    success: UiColors.success,
    successTint: UiColors.successTint,
    gold: UiColors.gold,
    goldTint: UiColors.goldTint,
    terracotta: UiColors.terracotta,
    terracottaTint: UiColors.terracottaTint,
    info: UiColors.info,
    infoTint: UiColors.infoTint,
    ai1: UiColors.ai1,
    ai2: UiColors.ai2,
    ai3: UiColors.ai3,
    ai4: Color(0xFF253674),
    ai5: UiColors.ai5,
    aiG1: UiColors.aiG1,
    aiG2: UiColors.aiG2,
    aiTint: UiColors.aiTint,
    glowStrength: UiColors.glowStrength,
  ),
);
const paperDarkTheme = UiThemeData(
  colors: UiThemeColors.custom(
    cream0: Color(0xFF1D201F),
    cream1: Color(0xFF292D2B),
    cream2: Color(0xFF484D47),
    creamShadow: Color(0xFF101211),
    surfaceMute: Color(0xFF343A36),
    sage3: Color(0xFF343E3B),
    ink0: Color(0xFFF6EFE6),
    ink1: Color(0xFFDADDD4),
    ink2: Color(0xFFC1BDB7),
    ink3: Color(0xFFADB1A7),
    ink4: Color(0xFF858A80),
    success: Color(0xFF81C9A5),
    successTint: Color(0x3381C9A5),
    gold: Color(0xFFE0B24B),
    goldTint: Color(0x33E0B24B),
    terracotta: Color(0xFFF1A194),
    terracottaTint: Color(0x33F1A194),
    info: Color(0xFF9ABAC5),
    infoTint: Color(0x339ABAC5),
    ai3: Color(0xFF9ABAC5),
    ai4: Color(0xFFBAC7FF),
    ai5: Color(0xFFB8D1D8),
    aiTint: Color(0x339ABAC5),
  ),
);

/// Only the content inside a bubble inherits these colors.
final class MessageInk extends InheritedWidget {
  const MessageInk({
    super.key,
    required this.foreground,
    required this.secondary,
    required super.child,
  });
  final Color foreground, secondary;
  static MessageInk? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<MessageInk>();
  @override
  bool updateShouldNotify(MessageInk oldWidget) =>
      foreground != oldWidget.foreground || secondary != oldWidget.secondary;
}
