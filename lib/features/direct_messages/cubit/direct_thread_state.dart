part of 'direct_thread_cubit.dart';

enum ToolStatus { initial, loading, success, error }

enum ReplyNavigationStatus { initial, loading, success, error }

enum DirectThreadStatus { initial, loading, success, error }

@MappableClass()
final class DirectThreadState with DirectThreadStateMappable {
  const DirectThreadState({
    this.toolStatus = ToolStatus.initial,
    this.scheduled = const [],
    this.languageResult,
    this.editFailed = false,
    this.stagedForwards = const [],
    this.forwardSource,
    this.forwardSendFailed = false,
    this.pinnedMessages = const [],
    this.pinBusy = false,
    this.pinRevision = 0,
    this.pinFailed = false,
    this.pinSyncFailed = false,
    this.cached = false,
    this.peerReadThrough = 0,
    this.status = DirectThreadStatus.initial,
    this.messages = const [],
    this.historyAnchor,
    this.windowRevision = 0,
    this.hasNewer = false,
    this.loadingNewer = false,
    this.newerError = false,
    this.hasOlder = false,
    this.loadingOlder = false,
    this.olderError = false,
    this.pendingDrafts = const [],
    this.failedDrafts = const [],
    this.invalidDraft = false,
    this.replyTarget,
    this.replyNavigationStatus = ReplyNavigationStatus.initial,
    this.replyNavigationId,
    this.reactingMessageIds = const [],
    this.failedReactions = const [],
    this.reactionRevision = 0,
    this.deletingMessageIds = const [],
    this.failedDeletionIds = const [],
    this.failedAttachmentCleanupIds = const [],
    this.deletedMessageIds = const [],
    this.selectedMessageIds = const [],
    this.failedForwards = const [],
    this.forwarding = false,
    this.forwardedCount = 0,
    this.copyFailed = false,
  });

  final ToolStatus toolStatus;
  final List<ScheduledText> scheduled;
  final String? languageResult;
  final bool editFailed;
  final List<DirectMessage> stagedForwards;
  final String? forwardSource;
  final bool forwardSendFailed;
  final List<DirectMessage> pinnedMessages;
  final bool pinBusy;
  final int pinRevision;
  final bool pinFailed;
  final bool pinSyncFailed;
  final bool cached;
  final int peerReadThrough;
  final DirectThreadStatus status;
  final List<DirectMessage> messages;
  final String? historyAnchor;
  final int windowRevision;
  final bool hasNewer;
  final bool loadingNewer;
  final bool newerError;
  final bool hasOlder;
  final bool loadingOlder;
  final bool olderError;
  final List<MessageDraft> pendingDrafts;
  final List<MessageDraft> failedDrafts;
  final bool invalidDraft;
  final MessageReply? replyTarget;
  final ReplyNavigationStatus replyNavigationStatus;
  final String? replyNavigationId;
  final List<String> reactingMessageIds;
  final List<FailedReaction> failedReactions;
  final int reactionRevision;
  final List<String> deletingMessageIds;
  final List<String> failedDeletionIds;
  final List<String> failedAttachmentCleanupIds;
  final List<String> deletedMessageIds;
  final List<String> selectedMessageIds;
  final List<ForwardDraft> failedForwards;
  final bool forwarding;
  final int forwardedCount;
  final bool copyFailed;
}
