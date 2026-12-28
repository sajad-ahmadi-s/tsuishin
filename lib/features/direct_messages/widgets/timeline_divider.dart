import 'package:ui_kit/ui_kit.dart';
import 'package:material_ui/material_ui.dart' show Divider;
import 'package:flutter/widgets.dart';

final class TimelineDivider extends StatelessWidget {
  const TimelineDivider({super.key, required this.label, this.unread = false});

  final String label;
  final bool unread;

  @override
  Widget build(BuildContext context) {
    final theme = UiTheme.of(context);
    final line = Divider(
      color: unread ? theme.colors.ai4 : theme.colors.creamShadow,
    );
    return Row(
      spacing: theme.spacing.sp3,
      children: [
        Expanded(child: line),
        Flexible(
          flex: 4,
          child: UiText.caption(label, color: theme.colors.ink1),
        ),
        Expanded(child: line),
      ],
    );
  }
}
