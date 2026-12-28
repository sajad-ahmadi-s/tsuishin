import 'package:pro_image_editor/pro_image_editor.dart';

/// Each slider spans -100 to +100 with an unchanged image at zero.
final photoAdjustments = _options(
  const I18nTuneEditor(),
  const TuneEditorIcons(),
);

List<TuneAdjustmentItem> _options(
  I18nTuneEditor labels,
  TuneEditorIcons icons,
) => [
  TuneAdjustmentItem(
    id: 'brightness',
    label: labels.brightness,
    icon: icons.brightness,
    min: -1,
    max: 1,
    toMatrix: (value) => _offset(value * 180, value * 180, value * 180),
  ),
  TuneAdjustmentItem(
    id: 'contrast',
    label: labels.contrast,
    icon: icons.contrast,
    min: -1,
    max: 1,
    // Full negative flattens to gray. Limit positive gain to avoid clipping too early.
    toMatrix: (value) =>
        ColorFilterAddons.contrast(value < 0 ? value : value * .65),
  ),
  TuneAdjustmentItem(
    id: 'saturation',
    label: labels.saturation,
    icon: icons.saturation,
    min: -1,
    max: 1,
    toMatrix: ColorFilterAddons.saturation,
  ),
  TuneAdjustmentItem(
    id: 'exposure',
    label: labels.exposure,
    icon: icons.exposure,
    min: -1,
    max: 1,
    toMatrix: (value) => ColorFilterAddons.exposure(value * 3),
  ),
  TuneAdjustmentItem(
    id: 'hue',
    label: labels.hue,
    icon: icons.hue,
    min: -1,
    max: 1,
    toMatrix: ColorFilterAddons.hue,
  ),
  TuneAdjustmentItem(
    id: 'temperature',
    label: labels.temperature,
    icon: icons.temperature,
    min: -1,
    max: 1,
    toMatrix: (value) => _offset(value * 80, value * 12, -value * 80),
  ),
  TuneAdjustmentItem(
    id: 'tint',
    label: labels.tint,
    icon: icons.tint,
    min: -1,
    max: 1,
    toMatrix: ColorFilterAddons.tint,
  ),
  TuneAdjustmentItem(
    id: 'fade',
    label: labels.fade,
    icon: icons.fade,
    min: -1,
    max: 1,
    toMatrix: (value) => ColorFilterAddons.fade(value * 3),
  ),
];

// ColorFilter.matrix uses 8-bit offsets. Preserve the original alpha channel.
List<double> _offset(double red, double green, double blue) => [
  1, 0, 0, 0, red, //
  0, 1, 0, 0, green, //
  0, 0, 1, 0, blue, //
  0, 0, 0, 1, 0,
];
