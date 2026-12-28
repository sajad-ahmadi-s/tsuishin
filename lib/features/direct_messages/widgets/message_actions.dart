import 'delivery_dialogs.dart';

import 'package:tsuishin/features/direct_messages/logic/chat_tools.dart';
import 'package:cupertino_ui/cupertino_ui.dart'
    show
        CupertinoActionSheet,
        CupertinoActionSheetAction,
        showCupertinoModalPopup;
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tsuishin/features/attachments/logic/attachment_preview.dart';
import 'package:tsuishin/features/attachments/view/message_attachment.dart';
import 'package:tsuishin/features/direct_messages/cubit/direct_thread_cubit.dart';
import 'package:tsuishin/features/direct_messages/logic/message_reactions.dart';
import 'package:tsuishin/features/direct_messages/logic/message_selection.dart';
import 'package:tsuishin/features/direct_messages/models/direct_message.dart';
import 'package:tsuishin/features/direct_messages/widgets/message_reactions.dart';
import 'package:tsuishin/features/voice_messages/data/voice_playback_repository.dart';
import 'package:tsuishin/l10n/app_localizations.dart';
import 'package:tsuishin/app/widgets/messaging/message_bubble.dart';
import 'package:tsuishin/features/direct_messages/widgets/message_context_menu.dart';
import 'package:tsuishin/app/widgets/messaging/message_text.dart';
import 'package:tsuishin/features/direct_messages/widgets/reply_quote.dart';
import 'package:ui_kit/ui_kit.dart';

enum _MessageAction {
  language,
  edit,
  reply,
  copy,
  forward,
  pin,
  unpin,
  select,
  delete,
}

Future<void> copyMessages(BuildContext context, List<String> ids) async {
  final cubit = context.read<DirectThreadCubit>();
  try {
    await Clipboard.setData(
      ClipboardData(text: selectedMessageText(cubit.state.messages, ids)),
    );
    cubit.copied();
  } on Exception {
    cubit.copied(failed: true);
  }
}

Future<void> showMessageActions(
  BuildContext context,
  DirectMessage message,
  Rect anchor,
  String accountId,
  Future<void> Function(List<String>) onForward, {
  required String peerName,
  required bool showTail,
}) async {
  if (message.deleted) return;
  final cubit = context.read<DirectThreadCubit>();
  final strings = AppLocalizations.of(context)!;
  final voice =
      message.attachment != null && isVoiceMessage(message.attachment!);
  final choice = await showGeneralDialog<Object>(
    context: context,
    barrierDismissible: true,
    barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
    barrierColor: Colors.transparent,
    useRootNavigator: true,
    transitionDuration: MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : const Duration(milliseconds: 160),
    transitionBuilder: (context, animation, secondary, child) => FadeTransition(
      opacity: animation,
      child: ScaleTransition(
        scale: Tween<double>(begin: .96, end: 1).animate(
          CurvedAnimation(parent: animation, curve: Curves.easeOutCubic),
        ),
        child: child,
      ),
    ),
    pageBuilder: (context, _, _) => Material(
      type: MaterialType.transparency,
      child: MessageContextMenu(
        anchor: anchor,
        outgoing: message.senderId == accountId,
        emojis: supportedMessageReactions,
        expandLabel: strings.moreEmojis,
        preview: MessageBubble(
          mediaOverlay:
              isVisualAttachment(message.attachment?.contentType) &&
              cubit.attachments != null,
          mediaCaption:
              isVisualAttachment(message.attachment?.contentType) &&
                  cubit.attachments != null &&
                  message.body != message.attachment?.fileName
              ? message.body
              : null,
          forwardedLabel: message.forwardedFrom == null
              ? null
              : strings.forwardedFrom(message.forwardedFrom!),
          quote: message.reply == null
              ? null
              : ReplyQuote(
                  author: message.reply!.senderId == accountId
                      ? strings.you
                      : peerName,
                  preview: message.reply!.deleted
                      ? strings.messageDeleted
                      : message.reply!.body,
                ),
          reactions: message.reactions.isEmpty
              ? null
              : MessageReactionRow(message: message, readOnly: true),
          showTail: showTail,
          status: message.senderId != accountId
              ? null
              : message.sequence <= cubit.state.peerReadThrough
              ? MessageStatus.read
              : MessageStatus.sent,
          statusLabel: message.senderId != accountId
              ? null
              : message.sequence <= cubit.state.peerReadThrough
              ? strings.readMessage
              : strings.sentMessage,
          body: message.attachment != null && cubit.attachments != null
              ? MessageAttachmentView(
                  repository: cubit.attachments!,
                  attachment: message.attachment!,
                )
              : MessageText(
                  message.attachment != null &&
                          isVoiceMessage(message.attachment!)
                      ? strings.voiceMessage
                      : message.body,
                ),
          timestamp: MaterialLocalizations.of(context).formatTimeOfDay(
            TimeOfDay.fromDateTime(message.sentAt.toLocal()),
            alwaysUse24HourFormat: MediaQuery.alwaysUse24HourFormatOf(context),
          ),
          outgoing: message.senderId == accountId,
        ),
        onEmoji: (emoji) =>
            Navigator.of(context, rootNavigator: true).pop(emoji),
        searchLabel: strings.searchEmojis,
        actions: [
          UiMenuItem(
            label: strings.reply,
            leadingIcon: UiIconKind.undo,
            onPressed: () => Navigator.of(
              context,
              rootNavigator: true,
            ).pop(_MessageAction.reply),
          ),
          UiMenuItem(
            label: strings.copyMessage,
            leadingIcon: UiIconKind.copy,
            onPressed: () => Navigator.of(
              context,
              rootNavigator: true,
            ).pop(_MessageAction.copy),
          ),
          UiMenuItem(
            label: strings.forwardMessage,
            leadingIcon: UiIconKind.arrowR,
            trailingIcon: UiIconKind.right,
            onPressed: () => Navigator.of(
              context,
              rootNavigator: true,
            ).pop(_MessageAction.forward),
          ),
          if (cubit.supportsDelivery && (voice || message.attachment == null))
            UiMenuItem(
              label: voice ? strings.transcribeVoice : strings.translateText,
              leadingIcon: voice ? UiIconKind.mic : UiIconKind.sparkle,
              onPressed: () => Navigator.of(
                context,
                rootNavigator: true,
              ).pop(_MessageAction.language),
            ),
          if (cubit.supportsPin && !cubit.state.pinBusy)
            UiMenuItem(
              label:
                  cubit.state.pinnedMessages.any(
                    (item) => item.id == message.id,
                  )
                  ? strings.unpinMessage
                  : strings.pinMessage,
              leadingIcon: UiIconKind.pin,
              onPressed: () => Navigator.of(context, rootNavigator: true).pop(
                cubit.state.pinnedMessages.any((item) => item.id == message.id)
                    ? _MessageAction.unpin
                    : _MessageAction.pin,
              ),
            ),
          if (cubit.supportsEditing && editable(message, accountId))
            UiMenuItem(
              label: strings.editMessage,
              leadingIcon: UiIconKind.pencil,
              onPressed: () => Navigator.of(
                context,
                rootNavigator: true,
              ).pop(_MessageAction.edit),
            ),
          const UiMenuDivider(),
          UiMenuItem(
            label: strings.selectMessage,
            leadingIcon: UiIconKind.checkCircle,
            onPressed: () => Navigator.of(
              context,
              rootNavigator: true,
            ).pop(_MessageAction.select),
          ),
          if (message.senderId == accountId)
            UiMenuItem(
              label: strings.deleteMessageAction,
              leadingIcon: UiIconKind.trash,
              isDanger: true,
              onPressed: () => Navigator.of(
                context,
                rootNavigator: true,
              ).pop(_MessageAction.delete),
            ),
        ],
      ),
    ),
  );
  if (!context.mounted || cubit.isClosed) return;
  final current = cubit.state.messages
      .where((row) => row.id == message.id)
      .firstOrNull;
  if (current == null || current.deleted) return;
  switch (choice) {
    case String emoji:
      await cubit.react(message.id, emoji);
    case _MessageAction.language:
      await languageDialog(context, current.id, voice);
    case _MessageAction.edit:
      final text = await showDialog<String>(
        context: context,
        builder: (_) => _EditDialog(current.body),
      );
      if (text != null && !cubit.isClosed) await cubit.edit(current.id, text);
    case _MessageAction.reply:
      cubit.selectReply(current);
    case _MessageAction.copy:
      await copyMessages(context, [message.id]);
    case _MessageAction.forward:
      await onForward([message.id]);
    case _MessageAction.pin:
      await cubit.setMessagePin(current, true);
    case _MessageAction.unpin:
      await cubit.setMessagePin(current, false);
    case _MessageAction.select:
      FocusScope.of(context).unfocus();
      cubit.toggleSelection(message.id);
    case _MessageAction.delete:
      if (message.senderId != accountId ||
          !context.mounted ||
          await confirmMessageDeletion(context) != true ||
          cubit.isClosed) {
        return;
      }
      await cubit.deleteMessage(message.id);
    default:
      break;
  }
}

Future<bool?> confirmMessageDeletion(
  BuildContext context, {
  bool multiple = false,
}) {
  final strings = AppLocalizations.of(context)!;
  return showCupertinoModalPopup<bool>(
    context: context,
    builder: (sheet) => CupertinoActionSheet(
      title: Text(strings.deleteMessage),
      message: Text(
        multiple
            ? strings.deleteSelectedMessagesConfirmation
            : strings.deleteMessageConfirmation,
      ),
      actions: [
        CupertinoActionSheetAction(
          isDestructiveAction: true,
          onPressed: () => Navigator.pop(sheet, true),
          child: Text(strings.deleteMessageAction),
        ),
      ],
      cancelButton: CupertinoActionSheetAction(
        onPressed: () => Navigator.pop(sheet, false),
        child: Text(MaterialLocalizations.of(context).cancelButtonLabel),
      ),
    ),
  );
}

class _EditDialog extends StatefulWidget {
  const _EditDialog(this.body);
  final String body;
  @override
  State<_EditDialog> createState() => _EditDialogState();
}

class _EditDialogState extends State<_EditDialog> {
  late final controller = TextEditingController(text: widget.body);
  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context)!;
    final theme = UiTheme.of(context);
    return AlertDialog(
      backgroundColor: theme.colors.cream1,
      surfaceTintColor: Colors.transparent,
      title: UiText.h3(s.editMessage),
      content: TextField(
        controller: controller,
        autofocus: true,
        minLines: 2,
        maxLines: 6,
        maxLength: 4000,
        style: TextStyle(color: theme.colors.ink0),
        decoration: uiRoundedInputDecoration(theme, hintText: s.messageField),
      ),
      actions: [
        UiAction.quiet(
          label: MaterialLocalizations.of(context).cancelButtonLabel,
          onPressed: () => Navigator.pop(context),
        ),
        ValueListenableBuilder(
          valueListenable: controller,
          builder: (_, value, child) => UiAction.primary(
            label: s.saveProfile,
            onPressed:
                value.text.trim().isEmpty || value.text.trim() == widget.body
                ? null
                : () => Navigator.pop(context, value.text),
          ),
        ),
      ],
    );
  }
}
