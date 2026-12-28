import 'package:tsuishin/features/direct_messages/logic/message_window.dart';
import 'package:tsuishin/features/direct_messages/widgets/timeline_divider.dart';

import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:scroll_to_index/scroll_to_index.dart';
import 'package:tsuishin/features/attachments/data/attachment_repository.dart';
import 'package:tsuishin/features/attachments/logic/attachment_preview.dart';
import 'package:tsuishin/features/attachments/models/attachment_batch_item.dart';
import 'package:tsuishin/features/attachments/view/attachment_upload_bubble.dart';
import 'package:tsuishin/features/attachments/view/message_attachment.dart';
import 'package:tsuishin/features/direct_messages/cubit/direct_thread_cubit.dart';
import 'package:tsuishin/features/direct_messages/models/direct_message.dart';
import 'package:tsuishin/features/direct_messages/widgets/message_actions.dart';
import 'package:tsuishin/features/direct_messages/widgets/message_reactions.dart';
import 'package:tsuishin/l10n/app_localizations.dart';
import 'package:tsuishin/app/widgets/messaging/message_bubble.dart';
import 'package:tsuishin/features/direct_messages/widgets/floating_date.dart';
import 'package:tsuishin/features/direct_messages/widgets/message_context_menu.dart';
import 'package:tsuishin/app/widgets/messaging/message_text.dart';
import 'package:tsuishin/features/direct_messages/widgets/reply_gesture.dart';
import 'package:tsuishin/features/direct_messages/widgets/reply_quote.dart';
import 'package:ui_kit/ui_kit.dart';

class MessageTimeline extends StatefulWidget {
  const MessageTimeline({
    super.key,
    required this.state,
    this.initialUnread = 0,
    this.unread = 0,
    required this.accountId,
    required this.controller,
    required this.loadOlder,
    required this.loadNewer,
    required this.peerName,
    required this.visibleDate,
    required this.headerInset,
    required this.onForward,
    this.senderNames = const {},
    this.attachments,
    this.transfers = const [],
  });

  final DirectThreadState state;
  final int initialUnread;
  final int unread;
  final String accountId;
  final AutoScrollController controller;
  final Future<void> Function() loadOlder;
  final Future<void> Function() loadNewer;
  final String peerName;
  final Map<String, String> senderNames;
  final ValueNotifier<DateTime?> visibleDate;
  final double headerInset;
  final Future<void> Function(List<String>) onForward;
  final AttachmentRepository? attachments;
  final List<AttachmentBatchItem> transfers;

  @override
  State<MessageTimeline> createState() => _MessageTimelineState();
}

class _MessageTimelineState extends State<MessageTimeline> {
  int? _openingSequence;

  @override
  void initState() {
    super.initState();
    _captureOpeningSequence();
  }

  @override
  void didUpdateWidget(MessageTimeline oldWidget) {
    super.didUpdateWidget(oldWidget);
    _captureOpeningSequence();
  }

  void _captureOpeningSequence() {
    if (!widget.state.hasNewer && !widget.state.cached) {
      _openingSequence ??= widget.state.messages.firstOrNull?.sequence;
    }
  }

  final _dates = <String, GlobalKey>{};
  final _photoKeys = <String, GlobalKey>{};
  final _viewport = GlobalKey();

  bool _dateScheduled = false;
  int _leadingItems = 0;

  void _scheduleDate() {
    if (_dateScheduled) return;
    _dateScheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _dateScheduled = false;
      _updateDate();
    });
  }

  void _updateDate() {
    if (!mounted) return;
    final viewport = _viewport.currentContext?.findRenderObject() as RenderBox?;
    if (viewport == null || !viewport.hasSize) return;
    final top =
        viewport.localToGlobal(Offset.zero).dy + widget.headerInset + 40;
    final bottom =
        viewport.localToGlobal(Offset.zero).dy + viewport.size.height;
    DateTime? date;
    var firstY = double.infinity;
    for (final tagIndex in widget.controller.tagMap.keys) {
      final index = tagIndex - _leadingItems;
      if (index < 0 || index >= widget.state.messages.length) continue;
      final message = widget.state.messages[index];
      final box =
          _dates[message.id]?.currentContext?.findRenderObject() as RenderBox?;
      if (box == null || !box.hasSize || !box.attached) continue;
      final y = box.localToGlobal(Offset.zero).dy;
      if (y + box.size.height > top && y < bottom && y < firstY) {
        firstY = y;
        date = message.sentAt;
      }
    }
    widget.visibleDate.value =
        date ?? widget.state.messages.firstOrNull?.sentAt;
  }

  void _showContext(DirectMessage message, bool showTail) {
    final box =
        _dates[message.id]?.currentContext?.findRenderObject() as RenderBox?;
    if (box == null || !box.hasSize) return;
    showMessageActions(
      context,
      message,
      box.localToGlobal(Offset.zero) & box.size,
      widget.accountId,
      widget.onForward,
      peerName: widget.peerName,
      showTail: showTail,
    );
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    final locale = MaterialLocalizations.of(context);
    final spacing = UiTheme.of(context).spacing.sp3;
    final state = widget.state;
    final messages = state.messages;
    final boundary = firstUnreadId(
      messages,
      widget.accountId,
      widget.unread > 0 ? widget.unread : widget.initialUnread,
      hasNewer: state.hasNewer,
      through: widget.unread > 0 ? null : _openingSequence,
    );
    final visibleIds = {
      ...messages.map((message) => message.id),
      ...widget.transfers.map((item) => item.id),
    };
    _photoKeys.removeWhere((id, _) => !visibleIds.contains(id));
    _dates.removeWhere((id, _) => !visibleIds.contains(id));
    _scheduleDate();
    final drafts = [...state.pendingDrafts, ...state.failedDrafts]
        .where((draft) => !messages.any((message) => message.id == draft.id))
        .toList()
        .reversed
        .toList();
    final draftCount = drafts.length;
    final transfers = widget.transfers
        .where((item) => !messages.any((message) => message.id == item.id))
        .toList()
        .reversed
        .toList();
    final transferCount = transfers.length;
    _leadingItems = draftCount + transferCount;
    if (messages.isEmpty && drafts.isEmpty && transfers.isEmpty) {
      return Center(child: UiText.body(strings.emptyThread));
    }
    return Stack(
      key: _viewport,
      fit: StackFit.expand,
      children: [
        NotificationListener<ScrollNotification>(
          onNotification: (notification) {
            if (notification.depth != 0 || widget.controller.isAutoScrolling) {
              return false;
            }
            final threshold = notification.metrics.viewportDimension * .75;
            if (notification.metrics.extentBefore < threshold &&
                state.hasNewer &&
                !state.loadingNewer &&
                !state.newerError) {
              unawaited(widget.loadNewer());
            }
            if (notification.metrics.extentAfter < threshold &&
                widget.state.hasOlder &&
                !widget.state.loadingOlder &&
                !widget.state.olderError) {
              unawaited(widget.loadOlder());
            }
            _scheduleDate();
            return false;
          },
          child: _TimelineScrollView(
            anchor: state.historyAnchor,
            anchorIndex: state.historyAnchor == null
                ? 0
                : messages.indexWhere((row) => row.id == state.historyAnchor) +
                      draftCount +
                      transferCount,
            newerError: state.newerError,
            retry: widget.loadNewer,
            controller: widget.controller,
            padding: EdgeInsets.fromLTRB(
              16,
              widget.headerInset + 48,
              16,
              MediaQuery.paddingOf(context).bottom + spacing,
            ),
            itemCount:
                messages.length +
                draftCount +
                transferCount +
                ((state.loadingOlder || state.olderError) ? 1 : 0),
            itemBuilder: (context, index) {
              if (index < transferCount) {
                return AutoScrollTag(
                  key: ValueKey(index),
                  controller: widget.controller,
                  index: index,
                  child: Padding(
                    padding: EdgeInsets.only(bottom: spacing),
                    child: AttachmentUploadBubble(
                      item: transfers[index],
                      photoKey: transfers[index].isPhoto
                          ? _photoKeys.putIfAbsent(
                              transfers[index].id,
                              GlobalKey.new,
                            )
                          : null,
                      showTail: index == 0,
                    ),
                  ),
                );
              }
              if (index < draftCount + transferCount) {
                final draft = drafts[index - transferCount];
                final failed = state.failedDrafts.any(
                  (item) => item.id == draft.id,
                );
                return AutoScrollTag(
                  key: ValueKey(index),
                  controller: widget.controller,
                  index: index,
                  child: Padding(
                    padding: EdgeInsets.only(bottom: spacing),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        MessageBubble(
                          quote: draft.reply == null
                              ? null
                              : ReplyQuote(
                                  author:
                                      draft.reply!.senderId == widget.accountId
                                      ? strings.you
                                      : widget.peerName,
                                  preview: draft.reply!.deleted
                                      ? strings.messageDeleted
                                      : draft.reply!.body,
                                ),
                          body: MessageText(draft.body),
                          timestamp: '',
                          outgoing: true,
                          showTail: index == 0,
                          status: failed
                              ? MessageStatus.failed
                              : MessageStatus.pending,
                          statusLabel: failed
                              ? strings.failedMessage
                              : strings.sendingMessage,
                        ),
                        if (failed)
                          UiAction.quiet(
                            label: strings.retry,
                            onPressed: () => context
                                .read<DirectThreadCubit>()
                                .retry(draft.id),
                          ),
                      ],
                    ),
                  ),
                );
              }
              final messageIndex = index - draftCount - transferCount;
              if (messageIndex == messages.length) {
                return AutoScrollTag(
                  key: ValueKey(index),
                  controller: widget.controller,
                  index: index,
                  child: Center(
                    child: state.olderError
                        ? UiIconButton(
                            icon: UiIconKind.refresh,
                            tooltip: strings.retry,
                            onPressed: widget.loadOlder,
                          )
                        : const UiSkeleton(width: 180, height: 44),
                  ),
                );
              }
              final message = messages[messageIndex];
              final timestamp = message.sentAt.toLocal();
              final newer = messageIndex > 0
                  ? messages[messageIndex - 1]
                  : null;
              final older = messageIndex + 1 < messages.length
                  ? messages[messageIndex + 1]
                  : null;
              final beginsDay =
                  older != null &&
                  !DateUtils.isSameDay(older.sentAt.toLocal(), timestamp);
              final outgoing = message.senderId == widget.accountId;
              final showTail = newer == null
                  ? !((draftCount + transferCount) > 0 && outgoing)
                  : newer.senderId != message.senderId ||
                        !DateUtils.isSameDay(newer.sentAt.toLocal(), timestamp);
              final row = Column(
                children: [
                  SelectableMessage(
                    selecting:
                        state.selectedMessageIds.isNotEmpty && !message.deleted,
                    selected: state.selectedMessageIds.contains(message.id),
                    label: message.body,
                    onToggle: () => context
                        .read<DirectThreadCubit>()
                        .toggleSelection(message.id),
                    child: ReplyGesture(
                      onLongPress: () => _showContext(message, showTail),
                      messageId: message.id,
                      label: strings.reply,
                      quickReactionLabel: strings.quickReaction,
                      onQuickReaction:
                          (message.deleted ||
                              state.reactingMessageIds.contains(message.id))
                          ? null
                          : () => context.read<DirectThreadCubit>().react(
                              message.id,
                              '❤️',
                            ),
                      onReply: message.deleted
                          ? null
                          : () => context.read<DirectThreadCubit>().selectReply(
                              message,
                            ),
                      child: MessageBubble(
                        mediaOverlay:
                            isVisualAttachment(
                              message.attachment?.contentType,
                            ) &&
                            widget.attachments != null,
                        mediaCaption:
                            isVisualAttachment(
                                  message.attachment?.contentType,
                                ) &&
                                message.body != message.attachment?.fileName
                            ? message.body
                            : null,
                        senderLabel: !outgoing && widget.senderNames.isNotEmpty
                            ? widget.senderNames[message.senderId]
                            : null,
                        forwardedLabel: message.forwardedFrom == null
                            ? null
                            : strings.forwardedFrom(message.forwardedFrom!),
                        reactions: message.reactions.isEmpty
                            ? null
                            : MessageReactionRow(message: message),
                        quote: message.reply == null
                            ? null
                            : ReplyQuote(
                                author:
                                    message.reply!.senderId == widget.accountId
                                    ? strings.you
                                    : widget.peerName,
                                preview: message.reply!.deleted
                                    ? strings.messageDeleted
                                    : message.reply!.body,
                                onPressed: () => context
                                    .read<DirectThreadCubit>()
                                    .revealReply(message.reply!),
                              ),
                        body:
                            !message.deleted &&
                                message.attachment != null &&
                                widget.attachments != null
                            ? Column(
                                mainAxisSize: MainAxisSize.min,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  MessageAttachmentView(
                                    repository: widget.attachments!,
                                    attachment: message.attachment!,
                                    messageId: message.id,
                                    photoKey:
                                        message.attachment!.contentType
                                            .startsWith('image/')
                                        ? _photoKeys.putIfAbsent(
                                            message.id,
                                            GlobalKey.new,
                                          )
                                        : null,
                                  ),
                                  if (message.body.isNotEmpty &&
                                      !isVisualAttachment(
                                        message.attachment!.contentType,
                                      ) &&
                                      message.body !=
                                          message.attachment!.fileName)
                                    Text(message.body),
                                ],
                              )
                            : MessageText(
                                message.deleted
                                    ? strings.messageDeleted
                                    : message.body,
                                deferSelection: true,
                                onLongPress: () =>
                                    _showContext(message, showTail),
                                onDoubleTap:
                                    message.deleted ||
                                        state.reactingMessageIds.contains(
                                          message.id,
                                        )
                                    ? null
                                    : () => context
                                          .read<DirectThreadCubit>()
                                          .react(message.id, '❤️'),
                              ),
                        timestamp:
                            (message.editedAt != null && !message.deleted
                                ? '${strings.editedLabel} · '
                                : '') +
                            locale.formatTimeOfDay(
                              TimeOfDay.fromDateTime(timestamp),
                              alwaysUse24HourFormat:
                                  MediaQuery.alwaysUse24HourFormatOf(context),
                            ),
                        outgoing: outgoing,
                        showTail: showTail,
                        status: !outgoing
                            ? null
                            : message.sequence <= state.peerReadThrough
                            ? MessageStatus.read
                            : MessageStatus.sent,
                        statusLabel: !outgoing
                            ? null
                            : message.sequence <= state.peerReadThrough
                            ? strings.readMessage
                            : strings.sentMessage,
                      ),
                    ),
                  ),
                  if (state.failedDeletionIds.contains(message.id))
                    UiInlineMessage(
                      title: strings.messageDeletionFailed,
                      child: UiIconButton(
                        icon: UiIconKind.refresh,
                        tooltip: strings.retry,
                        onPressed: () => context
                            .read<DirectThreadCubit>()
                            .deleteMessage(message.id),
                      ),
                    ),
                  if (state.failedAttachmentCleanupIds.contains(message.id))
                    UiInlineMessage(
                      title: strings.attachmentRemovalFailed,
                      child: UiIconButton(
                        icon: UiIconKind.refresh,
                        tooltip: strings.retry,
                        onPressed: () => context
                            .read<DirectThreadCubit>()
                            .cleanupAttachment(message.id),
                      ),
                    ),
                  if (state.failedReactions.any(
                    (failure) => failure.messageId == message.id,
                  ))
                    Align(
                      alignment: outgoing
                          ? AlignmentDirectional.centerEnd
                          : AlignmentDirectional.centerStart,
                      child: UiInlineMessage(
                        title: strings.reactionFailed,
                        child: UiIconButton(
                          icon: UiIconKind.refresh,
                          tooltip: strings.retry,
                          onPressed: () => context
                              .read<DirectThreadCubit>()
                              .retryReaction(message.id),
                        ),
                      ),
                    ),
                ],
              );
              return AutoScrollTag(
                key: ValueKey(message.id),
                controller: widget.controller,
                index: index,
                builder: (context, highlight) => Padding(
                  key: _dates.putIfAbsent(message.id, GlobalKey.new),
                  padding: EdgeInsets.only(bottom: spacing),
                  child: Column(
                    children: [
                      if (beginsDay)
                        Padding(
                          padding: EdgeInsets.only(bottom: spacing),
                          child: FloatingDate(
                            label: messageDateLabel(context, timestamp),
                          ),
                        ),
                      if (message.id == boundary)
                        Padding(
                          padding: EdgeInsets.only(bottom: spacing),
                          child: TimelineDivider(
                            label: strings.unreadDivider,
                            unread: true,
                          ),
                        ),
                      Stack(
                        clipBehavior: Clip.none,
                        children: [
                          row,
                          Positioned(
                            left: 0,
                            right: 0,
                            top: -spacing / 2,
                            bottom: -spacing / 2,
                            child: IgnorePointer(
                              child: FadeTransition(
                                key: ValueKey(
                                  'message-highlight-${message.id}',
                                ),
                                opacity: highlight,
                                child: ColoredBox(
                                  color: UiTheme.of(context).colors.primary
                                      .withValues(alpha: .12),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

/// The two lists grow away from the selected message. Neither inserts
/// children before the existing rows in its own sliver.
class _TimelineScrollView extends StatelessWidget {
  const _TimelineScrollView({
    required this.anchor,
    required this.anchorIndex,
    required this.controller,
    required this.padding,
    required this.itemCount,
    required this.itemBuilder,
    required this.newerError,
    required this.retry,
  });
  final String? anchor;
  final int anchorIndex;
  final ScrollController controller;
  final EdgeInsets padding;
  final int itemCount;
  final IndexedWidgetBuilder itemBuilder;
  final bool newerError;
  final VoidCallback retry;

  @override
  Widget build(BuildContext context) {
    if (anchor == null || anchorIndex < 0) {
      return ListView.builder(
        reverse: true,
        controller: controller,
        padding: padding,
        itemCount: itemCount,
        itemBuilder: itemBuilder,
      );
    }
    const center = ValueKey('history-center');
    return CustomScrollView(
      key: ValueKey(anchor),
      controller: controller,
      reverse: true,
      center: center,
      anchor: .44,
      slivers: [
        SliverToBoxAdapter(child: SizedBox(height: padding.bottom)),
        if (newerError)
          SliverToBoxAdapter(
            child: Center(
              child: UiIconButton(
                icon: UiIconKind.refresh,
                tooltip: AppLocalizations.of(context)!.retry,
                onPressed: retry,
              ),
            ),
          ),
        SliverPadding(
          padding: EdgeInsets.symmetric(horizontal: padding.left),
          sliver: SliverList.builder(
            itemCount: anchorIndex,
            itemBuilder: (context, i) =>
                itemBuilder(context, anchorIndex - 1 - i),
          ),
        ),
        SliverPadding(
          key: center,
          padding: EdgeInsets.only(
            left: padding.left,
            right: padding.right,
            top: padding.top,
          ),
          sliver: SliverList.builder(
            itemCount: itemCount - anchorIndex,
            itemBuilder: (context, i) => itemBuilder(context, anchorIndex + i),
          ),
        ),
      ],
    );
  }
}

class JumpLatest extends StatelessWidget {
  const JumpLatest({
    super.key,
    this.unread = 0,
    required this.latestVisible,
    required this.hasNewer,
    required this.onJump,
  });
  final int unread;
  final ValueNotifier<bool> latestVisible;
  final bool hasNewer;
  final VoidCallback onJump;
  @override
  Widget build(BuildContext context) => PositionedDirectional(
    end: UiTheme.of(context).spacing.sp3,
    bottom:
        MediaQuery.paddingOf(context).bottom + UiTheme.of(context).spacing.sp2,
    child: ValueListenableBuilder<bool>(
      valueListenable: latestVisible,
      builder: (_, latest, _) => latest && !hasNewer
          ? const SizedBox.shrink()
          : Stack(
              clipBehavior: Clip.none,
              children: [
                UiIconButton(
                  tooltip: AppLocalizations.of(context)!.jumpToLatest,
                  icon: UiIconKind.down,
                  size: 44,
                  onPressed: onJump,
                ),
                if (unread > 0)
                  PositionedDirectional(
                    top: -10,
                    end: 0,
                    child: IgnorePointer(
                      child: Semantics(
                        label: AppLocalizations.of(context)!
                            .unreadMessages(unread),
                        child: UiCountBadge(
                          label: MaterialLocalizations.of(context)
                              .formatDecimal(unread),
                          tone: UiCountBadgeTone.primary,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
    ),
  );
}

String messageDateLabel(BuildContext context, DateTime date) {
  final local = date.toLocal();
  final now = DateTime.now();
  final strings = AppLocalizations.of(context)!;
  if (DateUtils.isSameDay(local, now)) return strings.messageDateToday;
  if (DateUtils.isSameDay(local, DateTime(now.year, now.month, now.day - 1))) {
    return strings.messageDateYesterday;
  }
  return MaterialLocalizations.of(context).formatMediumDate(local);
}
