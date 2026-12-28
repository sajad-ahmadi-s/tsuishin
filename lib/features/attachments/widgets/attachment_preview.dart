import 'package:tsuishin/app/paper_theme.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_kit/ui_kit.dart';

final class AttachmentPreview extends StatelessWidget {
  const AttachmentPreview({
    super.key,
    required this.name,
    this.details,
    this.thumbnail,
    this.progress,
    this.control,
  });

  final String name;
  final String? details;
  final Widget? thumbnail;
  final double? progress;
  final Widget? control;

  @override
  Widget build(BuildContext context) {
    final spacing = UiTheme.of(context).spacing;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: spacing.sp2,
      children: [
        Row(
          children: [
            if (thumbnail != null) ...[
              thumbnail!,
              SizedBox(width: spacing.sp3),
            ],
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  UiText.body(
                    name,
                    color:
                        MessageInk.maybeOf(context)?.foreground ??
                        UiTheme.of(context).colors.ink0,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  if (details != null)
                    UiText.caption(
                      details!,
                      color: MessageInk.maybeOf(context)?.secondary,
                    ),
                ],
              ),
            ),
            if (control != null) ...[SizedBox(width: spacing.sp2), control!],
          ],
        ),
        if (progress case final value?)
          Semantics(
            value: '${(value.clamp(0, 1) * 100).round()}%',
            child: UiProgressBar(value: value),
          ),
      ],
    );
  }
}
