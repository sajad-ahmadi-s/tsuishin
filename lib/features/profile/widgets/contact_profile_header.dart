import 'package:tsuishin/features/profile/widgets/preview_avatar.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_kit/ui_kit.dart';

/// Contact identity and an explicit action to open the conversation.
class ContactProfileHeader extends StatelessWidget {
  const ContactProfileHeader({
    super.key,
    required this.name,
    required this.messageLabel,
    required this.onMessage,
    this.image,
    this.onSearch,
    this.searchLabel,
  });

  final String name;
  final String messageLabel;
  final VoidCallback? onMessage;
  final ImageProvider? image;
  final VoidCallback? onSearch;
  final String? searchLabel;

  @override
  Widget build(BuildContext context) {
    final theme = UiTheme.of(context);
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(
        horizontal: theme.spacing.sp4,
        vertical: theme.spacing.sp5,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          PreviewAvatar(name: name, size: 152, image: image),
          SizedBox(height: theme.spacing.sp3),
          UiText.h2(name, textAlign: TextAlign.center),
          SizedBox(height: theme.spacing.sp4),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: theme.spacing.sp2,
            runSpacing: theme.spacing.sp2,
            children: [
              if (onMessage != null)
                UiAction.primary(
                  label: messageLabel,
                  leadingIcon: UiIconKind.chat,

                  onPressed: onMessage,
                ),
              if (searchLabel != null && onSearch != null)
                UiAction.secondary(
                  label: searchLabel!,
                  leadingIcon: UiIconKind.search,
                  onPressed: onSearch,
                ),
            ],
          ),
        ],
      ),
    );
  }
}
