import 'package:flutter/widgets.dart';
import 'package:ui_kit/ui_kit.dart';

final class PickerActionRow extends StatelessWidget {
  const PickerActionRow({
    super.key,
    required this.icon,
    required this.label,
    required this.onPressed,
  });

  final UiIconKind icon;
  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final colors = UiTheme.of(context).colors;
    return UiPressable(
      onTap: onPressed,
      child: SizedBox(
        height: 62,
        child: Row(
          children: [
            SizedBox(
              width: 54,
              child: Center(
                child: UiIcon(kind: icon, size: 30, color: colors.primary),
              ),
            ),
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 18,
                  color: colors.ink0,
                ),
              ),
            ),
            UiIcon(kind: UiIconKind.right, color: colors.primary, size: 22),
          ],
        ),
      ),
    );
  }
}
