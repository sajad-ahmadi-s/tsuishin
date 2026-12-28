import 'package:tsuishin/app/paper_theme.dart';
import 'package:ui_kit/ui_kit.dart';
import 'package:material_ui/material_ui.dart' show SelectionArea;
import 'package:flutter/widgets.dart';

/// Native selection for previews, or app-owned gestures for chat message text.
class MessageText extends StatelessWidget {
  const MessageText(
    this.text, {
    super.key,
    this.deferSelection = false,
    this.onDoubleTap,
    this.onLongPress,
  });
  final String text;
  final bool deferSelection;
  final VoidCallback? onDoubleTap;
  final VoidCallback? onLongPress;

  @override
  Widget build(BuildContext context) {
    final content = Text(
      text,
      style: MessageInk.maybeOf(context) == null
          ? TextStyle(color: UiTheme.of(context).colors.ink0)
          : null,
    );
    if (!deferSelection) return SelectionArea(child: content);
    return GestureDetector(
      onDoubleTap: onDoubleTap,
      onLongPress: onLongPress,
      onSecondaryTap: onLongPress,
      child: content,
    );
  }
}
