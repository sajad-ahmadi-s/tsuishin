import 'package:tsuishin/app/paper_theme.dart';
import 'package:flutter/painting.dart' show Color;
import 'package:tsuishin/features/settings/models/app_accent.dart';
import 'package:tsuishin/features/settings/models/app_theme.dart';
import 'package:ui_kit/ui_kit.dart';

Color outgoingMessageColor(
  AppTheme appearance,
  UiThemeData effective, {
  required bool useDark,
}) => switch (appearance) {
  AppTheme.system when useDark => MessageColors.darkFill,
  AppTheme.system || AppTheme.paper => MessageColors.lightFill,
  _ => Color.alphaBlend(effective.colors.sage3, effective.colors.cream0),
};

UiThemeData appThemeData(
  AppTheme theme, {
  AppAccent accent = AppAccent.themeDefault,
}) {
  final base = switch (theme) {
    AppTheme.system || AppTheme.paper => paperLight,
    AppTheme.sand => const UiThemeData.sand(),
    AppTheme.mist => const UiThemeData.mist(),
    AppTheme.sage => const UiThemeData.sage(),
    AppTheme.lavender => const UiThemeData.lavender(),
    AppTheme.rose => const UiThemeData.rose(),
    AppTheme.porcelain => const UiThemeData.porcelain(),
    AppTheme.midnight => const UiThemeData.midnight(),
    AppTheme.charcoal => const UiThemeData.charcoal(),
    AppTheme.obsidian => const UiThemeData.obsidian(),
  };
  final argb = accent.argb;
  return argb == null ? base : base.withAccent(Color(argb));
}
