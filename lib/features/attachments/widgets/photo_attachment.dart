import 'dart:ui' show ImageFilter;

import 'package:flutter/widgets.dart';
import 'package:tsuishin/features/attachments/widgets/media_frame.dart';
import 'package:ui_kit/ui_kit.dart';

/// A full-bleed photo in a conversation, with optional transfer controls.
class PhotoAttachment extends StatelessWidget {
  const PhotoAttachment({
    super.key,
    required this.image,
    required this.label,
    required this.onOpen,
    this.progress,
    this.cancelLabel,
    this.onCancel,
    this.transferControl,
    this.aspectRatio = 1.2,
    this.frosted = false,
  });

  final ImageProvider? image;
  final String label;
  final VoidCallback? onOpen;
  final double? progress;
  final String? cancelLabel;
  final VoidCallback? onCancel;
  final Widget? transferControl;
  final double aspectRatio;
  final bool frosted;

  @override
  Widget build(BuildContext context) {
    final theme = UiTheme.of(context);
    final ratio = aspectRatio.isFinite && aspectRatio > 0 ? aspectRatio : 1.2;
    return SizedBox(
      width: MediaFrame.widthFor(ratio),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(theme.radius.lg),
        child: Stack(
          alignment: Alignment.center,
          children: [
            UiPressable(
              onTap: onOpen,
              semanticLabel: label,
              child: AspectRatio(
                aspectRatio: ratio,
                child: image == null
                    ? ColoredBox(color: theme.colors.cream2)
                    : Stack(
                        fit: StackFit.expand,
                        children: [
                          ImageFiltered(
                            enabled: frosted,
                            imageFilter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
                            child: Image(
                              image: image!,
                              fit: BoxFit.cover,
                              gaplessPlayback: true,
                              excludeFromSemantics: true,
                              errorBuilder: (_, _, _) => ColoredBox(
                                color: theme.colors.cream2,
                                child: Center(
                                  child: UiIcon(
                                    kind: UiIconKind.image,
                                    size: 32,
                                    color: theme.colors.ink2,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          if (frosted)
                            IgnorePointer(
                              child: ColoredBox(
                                color: theme.colors.cream1.withValues(
                                  alpha: .12,
                                ),
                              ),
                            ),
                        ],
                      ),
              ),
            ),
            if (onCancel != null)
              UiIconButton(
                icon: UiIconKind.x,
                active: true,
                tooltip: cancelLabel,
                onPressed: onCancel,
                size: 44,
              ),
            ?transferControl,
            if (progress case final value?)
              PositionedDirectional(
                bottom: 8,
                start: 8,
                end: 8,
                child: Semantics(
                  value: '${(value.clamp(0, 1) * 100).round()}%',
                  child: UiProgressBar(value: value, height: 4),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
