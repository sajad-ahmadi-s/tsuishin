import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:ui_kit/ui_kit.dart';

/// Bounded media surface for a photo or a playable video.
final class MediaFrame extends StatelessWidget {
  const MediaFrame({
    super.key,
    required this.aspectRatio,
    required this.child,
    this.overlay,
  });
  static double widthFor(double ratio) => math.min(280, 360 * ratio);

  final double aspectRatio;
  final Widget child;
  final Widget? overlay;

  @override
  Widget build(BuildContext context) {
    final theme = UiTheme.of(context);
    final ratio = aspectRatio.isFinite && aspectRatio > 0 ? aspectRatio : 1.2;
    return SizedBox(
      width: widthFor(ratio),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(theme.radius.lg),
        child: AspectRatio(
          aspectRatio: ratio,
          child: Stack(
            fit: StackFit.expand,
            children: [
              child,
              if (overlay != null) Center(child: overlay),
            ],
          ),
        ),
      ),
    );
  }
}
