import 'package:flutter/widgets.dart';
import 'package:ui_kit/ui_kit.dart';

class FloatingDate extends StatelessWidget {
  const FloatingDate({super.key, required this.label});
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = UiTheme.of(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: theme.colors.cream1.withValues(alpha: .94),
        borderRadius: BorderRadius.circular(theme.radius.pill),
        border: Border.all(color: theme.colors.cream2),
      ),
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: theme.spacing.sp3,
          vertical: theme.spacing.sp1,
        ),
        child: UiText.caption(label, color: theme.colors.ink1),
      ),
    );
  }
}
