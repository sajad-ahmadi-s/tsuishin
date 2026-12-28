import 'package:tsuishin/app/widgets/messaging/conversation_header.dart';
import 'package:ui_kit/ui_kit.dart';
import 'package:flutter/semantics.dart' show CustomSemanticsAction;
import 'package:flutter/widgets.dart';

final class ContactRow extends StatelessWidget {
  const ContactRow({
    super.key,
    required this.name,
    required this.onPressed,
    this.subtitle,
    this.image,
    this.selected,
    this.onLongPress,
    this.longPressLabel,
    this.padding,
  });

  final String name;
  final VoidCallback onPressed;
  final String? subtitle;
  final ImageProvider? image;
  final bool? selected;
  final VoidCallback? onLongPress;
  final String? longPressLabel;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      selected: selected,
      customSemanticsActions: {
        if (onLongPress != null && longPressLabel != null)
          CustomSemanticsAction(label: longPressLabel!): onLongPress!,
      },
      child: UiPressable(
        onTap: onPressed,
        onLongPress: onLongPress,
        child: ConversationHeader(
          name: name,
          subtitle: subtitle,
          image: image,
          padding: padding,
          trailing: selected == true
              ? UiIcon(
                  kind: UiIconKind.check,
                  color: UiTheme.of(context).colors.ink1,
                )
              : null,
        ),
      ),
    );
  }
}
