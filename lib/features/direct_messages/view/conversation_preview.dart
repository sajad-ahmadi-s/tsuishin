import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tsuishin/core/storage/avatar_cache.dart';
import 'package:tsuishin/features/attachments/data/attachment_repository.dart';
import 'package:tsuishin/features/attachments/logic/attachment_preview.dart';
import 'package:tsuishin/features/attachments/view/message_attachment.dart';
import 'package:tsuishin/features/direct_messages/cubit/direct_thread_cubit.dart';
import 'package:tsuishin/features/direct_messages/data/direct_message_repository.dart';
import 'package:tsuishin/features/direct_messages/models/direct_message.dart';
import 'package:tsuishin/features/direct_messages/widgets/chat_loading.dart';
import 'package:tsuishin/features/direct_messages/widgets/message_reactions.dart';
import 'package:tsuishin/l10n/app_localizations.dart';
import 'package:tsuishin/features/direct_messages/widgets/direct_chat_title.dart';
import 'package:tsuishin/features/presence/cubit/presence_cubit.dart';
import 'package:tsuishin/app/widgets/navigation/chat_navigation_bar.dart';
import 'package:tsuishin/app/widgets/messaging/message_bubble.dart';
import 'package:tsuishin/features/direct_messages/widgets/conversation_preview_surface.dart';
import 'package:tsuishin/app/widgets/messaging/message_text.dart';
import 'package:tsuishin/features/direct_messages/widgets/reply_quote.dart';
import 'package:ui_kit/ui_kit.dart';

/// Borrows the thread reader without invoking its mark-read or send operations.
class ConversationPreview extends StatelessWidget {
  const ConversationPreview({
    super.key,
    required this.repository,
    required this.conversation,
    required this.accountId,
    this.attachments,
    this.presence,
  });

  final DirectMessageRepository repository;
  final DirectConversation conversation;
  final String accountId;
  final AttachmentRepository? attachments;
  final PresenceCubit? presence;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => DirectThreadCubit(repository, conversation.id)..start(),
    child: _PreviewView(
      presence: presence,
      conversation: conversation,
      accountId: accountId,
      attachments: attachments,
    ),
  );
}

class _PreviewView extends StatelessWidget {
  const _PreviewView({
    required this.conversation,
    required this.accountId,
    this.attachments,
    this.presence,
  });
  final DirectConversation conversation;
  final String accountId;
  final AttachmentRepository? attachments;
  final PresenceCubit? presence;

  @override
  Widget build(BuildContext context) {
    final state = context.watch<DirectThreadCubit>().state;
    final strings = AppLocalizations.of(context)!;
    final locale = MaterialLocalizations.of(context);
    return SafeArea(
      minimum: const EdgeInsets.all(14),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520, maxHeight: 760),
          child: FractionallySizedBox(
            heightFactor: .84,
            child: ConversationPreviewSurface(
              header: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                child: Row(
                  children: [
                    UiAvatar(
                      size: 40,
                      name: conversation.contact.name,
                      image: conversation.contact.avatarUrl == null
                          ? null
                          : cachedAvatarImage(
                              context,
                              conversation.contact.avatarUrl!,
                            ),
                    ),
                    Expanded(
                      child: Center(
                        child: presence == null
                            ? ChatTitle(name: conversation.contact.name)
                            : DirectChatTitle(
                                name: conversation.contact.name,
                                presence: presence,
                                centered: true,
                              ),
                      ),
                    ),
                    const SizedBox(width: 40),
                  ],
                ),
              ),
              child: Padding(
                padding: const EdgeInsets.all(10),
                child: Column(
                  children: [
                    if (state.status == DirectThreadStatus.error)
                      UiInlineMessage(
                        title: strings.directUnavailable,
                        child: UiAction.quiet(
                          label: strings.retry,
                          onPressed: context.read<DirectThreadCubit>().refresh,
                        ),
                      ),
                    Expanded(
                      child:
                          state.status == DirectThreadStatus.initial ||
                              state.status == DirectThreadStatus.loading
                          ? const SingleChildScrollView(
                              child: ChatLoading(thread: true),
                            )
                          : state.messages.isEmpty
                          ? Center(child: UiText.body(strings.emptyThread))
                          : ListView.separated(
                              reverse: true,
                              itemCount: state.messages.length,
                              separatorBuilder: (_, _) => SizedBox(
                                height: UiTheme.of(context).spacing.sp2,
                              ),
                              itemBuilder: (context, index) {
                                final message = state.messages[index];
                                final attachment = message.deleted
                                    ? null
                                    : message.attachment;
                                final visual = isVisualAttachment(
                                  attachment?.contentType,
                                );
                                final caption =
                                    attachment != null &&
                                        message.body != attachment.fileName
                                    ? message.body
                                    : null;
                                return MessageBubble(
                                  mediaOverlay: visual && attachments != null,
                                  mediaCaption: visual ? caption : null,
                                  forwardedLabel: message.forwardedFrom == null
                                      ? null
                                      : strings.forwardedFrom(
                                          message.forwardedFrom!,
                                        ),
                                  reactions: message.reactions.isEmpty
                                      ? null
                                      : MessageReactionRow(
                                          message: message,
                                          readOnly: true,
                                        ),
                                  quote: message.reply == null
                                      ? null
                                      : ReplyQuote(
                                          author:
                                              message.reply!.senderId ==
                                                  accountId
                                              ? strings.you
                                              : conversation.contact.name,
                                          preview: message.reply!.deleted
                                              ? strings.messageDeleted
                                              : message.reply!.body,
                                        ),
                                  body:
                                      attachment != null && attachments != null
                                      ? Column(
                                          mainAxisSize: MainAxisSize.min,
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            IgnorePointer(
                                              child: MessageAttachmentView(
                                                repository: attachments!,
                                                attachment: attachment,
                                                previewOnly: true,
                                              ),
                                            ),
                                            if (!visual &&
                                                caption != null &&
                                                caption.isNotEmpty)
                                              Text(caption),
                                          ],
                                        )
                                      : MessageText(
                                          message.deleted
                                              ? strings.messageDeleted
                                              : message.body,
                                        ),
                                  timestamp: locale.formatTimeOfDay(
                                    TimeOfDay.fromDateTime(
                                      message.sentAt.toLocal(),
                                    ),
                                    alwaysUse24HourFormat:
                                        MediaQuery.alwaysUse24HourFormatOf(
                                          context,
                                        ),
                                  ),
                                  outgoing: message.senderId == accountId,
                                  showTail:
                                      index == 0 ||
                                      state.messages[index - 1].senderId !=
                                          message.senderId,
                                  status: message.senderId != accountId
                                      ? null
                                      : message.sequence <=
                                            state.peerReadThrough
                                      ? MessageStatus.read
                                      : MessageStatus.sent,
                                  statusLabel: message.senderId != accountId
                                      ? null
                                      : message.sequence <=
                                            state.peerReadThrough
                                      ? strings.readMessage
                                      : strings.sentMessage,
                                );
                              },
                            ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
