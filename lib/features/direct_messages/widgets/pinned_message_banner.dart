import 'dart:math' as math;

import 'package:cupertino_ui/cupertino_ui.dart'
    show showCupertinoSheet, CupertinoPageScaffold;
import 'package:material_ui/material_ui.dart';
import 'package:tsuishin/features/direct_messages/models/direct_message.dart';
import 'package:tsuishin/features/voice_messages/data/voice_playback_repository.dart';
import 'package:tsuishin/l10n/app_localizations.dart';
import 'package:ui_kit/ui_kit.dart';

final class PinnedMessageBanner extends StatelessWidget {
  const PinnedMessageBanner({
    super.key,
    required this.messages,
    required this.onOpen,
    required this.onUnpin,
  });

  final List<DirectMessage> messages;
  final ValueChanged<DirectMessage> onOpen;
  final ValueChanged<DirectMessage>? onUnpin;

  static double heightOf(BuildContext context) {
    final typography = UiTheme.of(context).typography;
    final scaler = MediaQuery.textScalerOf(context);
    return math.max(44, scaler.scale(typography.sm) * 1.5 + 8);
  }

  String _preview(DirectMessage message, AppLocalizations strings) {
    if (message.deleted) return strings.messageDeleted;
    final attachment = message.attachment;
    if (attachment == null) return message.body;
    if (isVoiceMessage(attachment)) return strings.voiceMessage;
    if (attachment.contentType.startsWith('image/')) return strings.attachPhoto;
    return attachment.fileName;
  }

  Future<void> _showList(BuildContext context) async {
    final strings = AppLocalizations.of(context)!;
    final labels = MaterialLocalizations.of(context);
    final clock = MediaQuery.alwaysUse24HourFormatOf(context);
    final selected = await showCupertinoSheet<({DirectMessage message, bool unpin})>(
      context: context,
      scrollableBuilder: (sheetContext, controller) => CupertinoPageScaffold(
        backgroundColor: UiTheme.of(context).colors.cream0,
        child: SafeArea(
          child: ListView(
            controller: controller,
            padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
            children: [
              UiSheetHeader.endAction(
                trailing: UiIconButton.plain(
                  icon: UiIconKind.x,
                  tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
                  onPressed: () => Navigator.pop(sheetContext),
                ),
                title: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: UiText.h2(strings.pinnedMessages),
                ),
              ),
              for (final message in messages) ...[
                const UiHairline(),
                Row(
                  children: [
                    Expanded(
                      flex: 2,
                      child: UiPressable(
                        onTap: () => Navigator.pop(sheetContext, (
                          message: message,
                          unpin: false,
                        )),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            spacing: 6,
                            children: [
                              UiText.caption(
                                '${labels.formatMediumDate(message.sentAt.toLocal())}  ${labels.formatTimeOfDay(TimeOfDay.fromDateTime(message.sentAt.toLocal()), alwaysUse24HourFormat: clock)}',
                              ),
                              UiText.body(
                                _preview(message, strings),
                                maxLines: 3,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    if (onUnpin != null)
                      Flexible(
                        fit: FlexFit.loose,
                        child: Align(
                          alignment: AlignmentDirectional.centerEnd,
                          child: UiAction.quiet(
                            label: strings.unpin,
                            onPressed: () => Navigator.pop(sheetContext, (
                              message: message,
                              unpin: true,
                            )),
                          ),
                        ),
                      ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
    if (selected == null || !context.mounted) return;
    if (selected.unpin) {
      onUnpin?.call(selected.message);
    } else {
      onOpen(selected.message);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (messages.isEmpty) return const SizedBox.shrink();
    final colors = UiTheme.of(context).colors;
    final strings = AppLocalizations.of(context)!;
    final latest = messages.first;
    final preview = _preview(latest, strings);
    return ColoredBox(
      color: colors.cream0,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
        child: Container(
          height: heightOf(context),
          decoration: BoxDecoration(
            color: colors.cream1,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: colors.cream2),
          ),
          child: Row(
            children: [
              Expanded(
                child: UiPressable(
                  onTap: () => onOpen(latest),
                  semanticLabel: '${strings.pinnedMessage}, $preview',
                  child: Row(
                    children: [
                      const SizedBox(width: 12),
                      UiIcon(kind: UiIconKind.pin, color: colors.primary),
                      const SizedBox(width: 8),
                      Expanded(
                        child: UiText.body(
                          preview,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              if (messages.length > 1)
                UiText.small(messages.length.toString(), color: colors.primary),
              UiIconButton.plain(
                icon: UiIconKind.right,
                tooltip: strings.pinnedMessages,
                onPressed: () => _showList(context),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
