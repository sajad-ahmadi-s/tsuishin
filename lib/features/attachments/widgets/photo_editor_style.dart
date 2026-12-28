import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pro_image_editor/pro_image_editor.dart';
import 'package:ui_kit/ui_kit.dart';

/// Preview surfaces sit behind transparent pixels, outside the exported image.
final class PhotoEditorStyle {
  const PhotoEditorStyle(this.colors);

  final UiThemeColors colors;
  bool get _dark =>
      ThemeData.estimateBrightnessForColor(colors.cream1) == Brightness.dark;
  Color get canvas => _dark ? const Color(0xffb8bcc3) : colors.cream0;
  SystemUiOverlayStyle get overlay =>
      _dark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark;

  CropRotateEditorStyle get crop => CropRotateEditorStyle(
    background: canvas,
    appBarBackground: colors.cream1,
    appBarColor: colors.ink0,
    bottomBarBackground: colors.cream1,
    bottomBarColor: colors.ink0,
    aspectRatioSheetBackgroundColor: colors.cream1,
    aspectRatioSheetForegroundColor: colors.ink0,
    tiltStyle: TiltStyle(
      tickMarkColor: colors.ink1,
      indicatorColor: colors.ink0,
      bottomBarSelectedColor: colors.primary,
      activeColor: colors.primary,
    ),
    uiOverlayStyle: overlay,
  );

  FilterEditorStyle get filter => FilterEditorStyle(
    background: canvas,
    appBarBackground: colors.cream1,
    appBarColor: colors.ink0,
    previewTextColor: _dark ? const Color(0xff171a21) : colors.ink0,
    previewSelectedTextColor: const Color(0xff193576),
    uiOverlayStyle: overlay,
  );

  TuneEditorStyle get tune => TuneEditorStyle(
    background: canvas,
    appBarBackground: colors.cream1,
    appBarColor: colors.ink0,
    bottomBarBackground: colors.cream1,
    bottomBarActiveItemColor: colors.primary,
    bottomBarInactiveItemColor: colors.ink1,
    uiOverlayStyle: overlay,
  );

  PaintEditorStyle get paint => PaintEditorStyle(
    background: canvas,
    appBarBackground: colors.cream1,
    appBarColor: colors.ink0,
    bottomBarBackground: colors.cream1,
    bottomBarActiveItemColor: colors.primary,
    bottomBarInactiveItemColor: colors.ink1,
    editSheetBackgroundColor: colors.cream1,
    editSheetColor: colors.ink0,
    editSheetPreviewAreaColor: canvas,
    uiOverlayStyle: overlay,
  );

  BlurEditorStyle get blur => BlurEditorStyle(
    background: canvas,
    appBarBackgroundColor: colors.cream1,
    appBarForegroundColor: colors.ink0,
    uiOverlayStyle: overlay,
  );
}
