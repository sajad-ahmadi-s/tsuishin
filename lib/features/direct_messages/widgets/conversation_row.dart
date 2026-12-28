import 'package:tsuishin/features/direct_messages/models/chat_preferences.dart';
import 'package:tsuishin/l10n/app_localizations.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_kit/ui_kit.dart';

final class ConversationRow extends StatelessWidget {
  const ConversationRow({
    super.key,
    required this.name,
    required this.preview,
    required this.timestamp,
    required this.onPressed,
    this.settings = const ChatPreferences(),
    this.image,
    this.unreadCount,
    this.semanticLabel,
    this.onLongPress,
  });

  static const avatarSize = 52.0;
  static const gap = 12.0;
  static const textInset = avatarSize + gap;
  final ChatPreferences settings;
  final String name;
  final String preview;
  final String timestamp;
  final VoidCallback onPressed;
  final VoidCallback? onLongPress;
  final ImageProvider? image;

  /// A localized display count, or null for a read conversation.
  final String? unreadCount;

  /// Include a localized unread announcement when there are unread messages.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final theme = UiTheme.of(context);
    final unread = unreadCount;
    final strings = AppLocalizations.of(context);
    final draft = settings.hasDraft;
    return UiPressable(
      onTap: onPressed,
      onLongPress: onLongPress,
      semanticLabel: semanticLabel,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 76),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Row(
            spacing: gap,
            children: [
              UiAvatar(
                name: name,
                size: avatarSize,
                image: image,
                color: theme.colors.ink0.computeLuminance() > .5
                    ? const Color(0xff354784)
                    : null,
              ),
              Expanded(
                flex: 3,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: theme.spacing.sp1,
                  children: [
                    Text(
                      name,
                      style: TextStyle(
                        color: theme.colors.ink0,
                        fontSize: 17,
                        fontWeight: unread == null
                            ? FontWeight.w600
                            : FontWeight.w700,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      draft
                          ? '${strings!.draftLabel}: ${settings.draft.isEmpty ? settings.reply?.body : settings.draft}'
                          : preview,
                      style: TextStyle(
                        color: draft ? theme.colors.primary : theme.colors.ink2,
                        fontWeight: draft ? FontWeight.w600 : null,
                        fontSize: 15,
                      ),
                      maxLines: MediaQuery.textScalerOf(context).scale(15) > 18
                          ? 2
                          : 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              Flexible(
                child: Align(
                  alignment: AlignmentDirectional.centerEnd,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    spacing: theme.spacing.sp1,
                    children: [
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          timestamp,
                          maxLines: 1,
                          style: TextStyle(
                            color: theme.colors.ink2,
                            fontSize: 13,
                          ),
                          textAlign: TextAlign.end,
                        ),
                      ),
                      if (unread != null ||
                          settings.markedUnread ||
                          settings.pinned ||
                          settings.muted)
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            spacing: 4,
                            children: [
                              if (settings.pinned)
                                Semantics(
                                  label: strings!.pinnedChat,
                                  child: UiIcon(
                                    kind: UiIconKind.pin,
                                    size: 14,
                                    color: theme.colors.primary,
                                  ),
                                ),
                              if (settings.muted)
                                Semantics(
                                  label: strings!.mutedChat,
                                  child: UiIcon(
                                    kind: UiIconKind.bell,
                                    size: 14,
                                    color: theme.colors.ink2,
                                  ),
                                ),
                              if (unread != null)
                                UiCountBadge(
                                  label: unread,
                                  tone: settings.muted
                                      ? UiCountBadgeTone.neutral
                                      : UiCountBadgeTone.primary,
                                )
                              else if (settings.markedUnread)
                                Semantics(
                                  label: strings!.unreadDivider,
                                  child: DecoratedBox(
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: settings.muted
                                          ? theme.colors.ink2
                                          : theme.colors.primary,
                                    ),
                                    child: const SizedBox.square(dimension: 10),
                                  ),
                                ),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
