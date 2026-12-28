import 'package:flutter/widgets.dart';
import 'package:ui_kit/ui_kit.dart';

final class ConversationHeader extends StatelessWidget {
  const ConversationHeader({
    super.key,
    required this.name,
    this.subtitle,
    this.image,
    this.trailing,
    this.padding,
    this.size = avatarSize,
  });

  static const avatarSize = 44.0;
  static const gap = 12.0;
  static const textInset = avatarSize + gap;
  final double size;
  final String name;
  final String? subtitle;
  final ImageProvider? image;
  final Widget? trailing;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    final theme = UiTheme.of(context);
    return Padding(
      padding: padding ?? const EdgeInsets.symmetric(vertical: 9),
      child: Row(
        spacing: gap,
        children: [
          UiAvatar(name: name, size: size, image: image),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              spacing: theme.spacing.sp1,
              children: [
                Text(
                  name,
                  style: TextStyle(
                    color: theme.colors.ink0,
                    fontSize: 17,
                    fontWeight: FontWeight.w600,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                if (subtitle case final subtitle?)
                  UiText.body(
                    subtitle,
                    color: theme.colors.ink2,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
              ],
            ),
          ),
          ?trailing,
        ],
      ),
    );
  }
}
