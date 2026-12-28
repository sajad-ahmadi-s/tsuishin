import 'package:flutter/widgets.dart';
import 'package:ui_kit/ui_kit.dart';

final class ReplyQuote extends StatelessWidget {
  const ReplyQuote({
    super.key,
    required this.author,
    required this.preview,
    this.leading,
    this.onPressed,
  });

  final String author;
  final String preview;
  final Widget? leading;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final theme = UiTheme.of(context);
    return UiPressable(
      onTap: onPressed,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: theme.colors.cream0,
          border: BorderDirectional(
            start: BorderSide(color: theme.colors.ai4, width: 2),
          ),
        ),
        child: Padding(
          padding: EdgeInsets.all(theme.spacing.sp2),
          child: Row(
            children: [
              if (leading != null) ...[
                leading!,
                SizedBox(width: theme.spacing.sp2),
              ],
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    UiText.small(author, color: theme.colors.ink0),
                    UiText.caption(
                      preview,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
