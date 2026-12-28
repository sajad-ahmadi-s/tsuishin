import 'package:tsuishin/app/paper_theme.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_kit/ui_kit.dart';

enum VoiceMode { record, recording, play, playing }

final class VoiceMessage extends StatelessWidget {
  const VoiceMessage({
    super.key,
    required this.mode,
    required this.actionLabel,
    required this.durationLabel,
    required this.onPressed,
    this.progress,
  });

  final VoiceMode mode;
  final String actionLabel;
  final String durationLabel;
  final VoidCallback? onPressed;
  final double? progress;

  @override
  Widget build(BuildContext context) {
    final spacing = UiTheme.of(context).spacing;
    final icon = switch (mode) {
      VoiceMode.record => UiIconKind.mic,
      VoiceMode.recording => UiIconKind.check,
      VoiceMode.play => UiIconKind.play,
      VoiceMode.playing => UiIconKind.pause,
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: spacing.sp2,
      children: [
        Wrap(
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: spacing.sp3,
          children: [
            UiAction.secondary(
              label: actionLabel,
              leadingIcon: icon,
              onPressed: onPressed,
            ),
            UiText.caption(
              durationLabel,
              color: MessageInk.maybeOf(context)?.secondary,
            ),
          ],
        ),
        if (progress case final value?) UiProgressBar(value: value),
      ],
    );
  }
}
