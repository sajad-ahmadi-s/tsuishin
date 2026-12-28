import '../data/delivery.dart';

import 'package:tsuishin/features/direct_messages/data/chat_tools.dart';
import 'package:tsuishin/features/direct_messages/logic/chat_tools.dart';
import 'package:tsuishin/features/attachments/logic/attachment_id.dart';
import 'package:tsuishin/features/direct_messages/logic/message_selection.dart';
import 'package:tsuishin/features/attachments/data/attachment_repository.dart';
import 'package:tsuishin/features/direct_messages/logic/message_deletion.dart';
import 'package:tsuishin/features/direct_messages/logic/message_reactions.dart';
import 'package:tsuishin/features/direct_messages/logic/message_reply.dart';
import 'package:tsuishin/features/direct_messages/data/cached_direct_message_repository.dart';

import 'dart:async';

import 'package:tsuishin/features/direct_messages/logic/message_window.dart';

import 'package:dart_mappable/dart_mappable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tsuishin/features/direct_messages/data/direct_message_repository.dart';
import 'package:tsuishin/features/direct_messages/logic/direct_message_order.dart';
import 'package:tsuishin/features/direct_messages/logic/message_draft.dart';
import 'package:tsuishin/features/direct_messages/models/direct_message.dart';

part 'direct_thread_state.dart';
part 'direct_thread_cubit.mapper.dart';

final class DirectThreadCubit extends Cubit<DirectThreadState> {
  DirectThreadCubit(
    this._repository,
    this._conversationId, {
    this.attachments,
    MessageReply? initialReply,
  }) : super(DirectThreadState(replyTarget: initialReply));

  final DirectMessageRepository _repository;
  final String _conversationId;
  final AttachmentRepository? attachments;
  StreamSubscription<void>? _subscription;
  Completer<void>? _refreshCompletion;
  bool _refreshQueued = false;
  int _readThrough = 0;

  StreamSubscription<DirectMessage>? _edits;
  ChatTools? get _tools {
    final repo = _repository;
    if (repo is CachedDirectMessageRepository && repo.remote is! ChatTools) {
      return null;
    }
    return repo is ChatTools ? repo as ChatTools : null;
  }

  Delivery? get _delivery {
    final repo = _repository;
    final source = repo is CachedDirectMessageRepository ? repo.remote : repo;
    return source is Delivery ? source as Delivery : null;
  }

  bool get supportsDelivery => _delivery != null;

  Future<void> loadScheduled({String? cancelId}) async {
    if (isClosed) return;
    emit(state.copyWith(toolStatus: ToolStatus.loading));
    try {
      if (cancelId != null) await _delivery!.cancel(cancelId);
      final rows = await _delivery!.scheduled(_conversationId);
      if (!isClosed) {
        emit(
          state.copyWith(
            scheduled: List.unmodifiable(rows),
            toolStatus: ToolStatus.success,
          ),
        );
      }
    } on Exception {
      if (!isClosed) emit(state.copyWith(toolStatus: ToolStatus.error));
    }
  }

  Future<bool> schedule(String input, DateTime at) async {
    final draft = MessageDraft.prepare(input);
    if (isClosed ||
        state.toolStatus == ToolStatus.loading ||
        draft == null ||
        !at.isAfter(DateTime.now()) ||
        _delivery == null) {
      return false;
    }
    emit(state.copyWith(toolStatus: ToolStatus.loading));
    try {
      await _delivery!.schedule(_conversationId, draft.body, at);
      if (!isClosed) emit(state.copyWith(toolStatus: ToolStatus.success));
      return true;
    } on Exception {
      if (!isClosed) emit(state.copyWith(toolStatus: ToolStatus.error));
      return false;
    }
  }

  Future<void> language(String id, {String? target}) async {
    if (isClosed) return;
    emit(state.copyWith(languageResult: null, toolStatus: ToolStatus.loading));
    try {
      final text = await _delivery!
          .language(id, target: target)
          .timeout(const Duration(seconds: 60));
      if (!isClosed) {
        emit(
          state.copyWith(languageResult: text, toolStatus: ToolStatus.success),
        );
      }
    } on Exception {
      if (!isClosed) emit(state.copyWith(toolStatus: ToolStatus.error));
    }
  }

  StreamSubscription<List<OutgoingText>>? _outbox;
  void _watchQueue() {
    final source = _repository;
    if (source is! CachedDirectMessageRepository) return;
    _outbox ??= source.queuedTexts().listen(
      (items) {
        if (isClosed) return;
        final drafts = queuedForThread(
          items,
          _conversationId,
          state.pendingDrafts,
        );
        final removed = state.failedDrafts.any(
          (d) => !drafts.any((q) => q.id == d.id),
        );
        emit(state.copyWith(failedDrafts: drafts));
        if (removed) unawaited(refresh());
      },
      onError: (Object error) {
        if (!isClosed) emit(state.copyWith(status: DirectThreadStatus.error));
      },
    );
  }

  bool get supportsEditing => _tools != null;
  void _applyEdit(DirectMessage row) {
    if (isClosed || row.editedAt == null) return;
    emit(
      state.copyWith(
        messages: applyEdit(state.messages, row),
        pinnedMessages: applyEdit(state.pinnedMessages, row),
      ),
    );
  }

  Future<void> edit(String id, String text) async {
    final source = _tools;
    if (isClosed || source == null) return;
    emit(state.copyWith(editFailed: false));
    try {
      _applyEdit(await source.editText(_conversationId, id, text.trim()));
    } on Exception {
      if (!isClosed) emit(state.copyWith(editFailed: true));
    }
  }

  Future<void> start({DirectMessage? initialMessage}) async {
    _watchQueue();
    _edits ??= _tools
        ?.edits(_conversationId)
        .listen(
          _applyEdit,
          onError: (Object error) {
            if (!isClosed) {
              emit(state.copyWith(status: DirectThreadStatus.error));
            }
          },
        );
    unawaited(_restorePins());
    if (initialMessage == null) return _restore();
    emit(state.copyWith(status: DirectThreadStatus.loading));
    _subscribe();
    await revealReply(replyFromMessage(initialMessage));
    if (isClosed) return;
    if (state.messages.isEmpty) {
      await _restore();
    } else if (state.status != DirectThreadStatus.error) {
      await refresh();
    }
  }

  Future<List<DirectMessage>> _cachedPage({
    int? anchor,
    bool newer = false,
  }) async {
    final repository = _repository;
    if (repository is MessagePageCache) {
      return (repository as MessagePageCache).cachedPage(
        _conversationId,
        anchor: anchor,
        newer: newer,
      );
    }
    if (anchor == null && repository is DirectMessageCache) {
      return (repository as DirectMessageCache).cachedMessages(_conversationId);
    }
    return const [];
  }

  void _subscribe() {
    _subscription ??= _repository
        .watchChanges(conversationId: _conversationId)
        .listen(
          (_) => refresh(),
          onError: (Object error) {
            if (!isClosed) {
              emit(
                state.copyWith(
                  status: DirectThreadStatus.error,
                  cached: state.messages.isNotEmpty,
                ),
              );
            }
          },
        );
  }

  Future<void> _restore() async {
    emit(state.copyWith(status: DirectThreadStatus.loading));
    final repository = _repository;
    if (repository is DirectMessageCache) {
      try {
        final rows = await _cachedPage();
        if (isClosed) return;
        emit(
          state.copyWith(
            messages: rows,
            hasOlder: rows.length == messagePageSize,
            cached: rows.isNotEmpty,
            status: rows.isEmpty
                ? DirectThreadStatus.loading
                : DirectThreadStatus.success,
          ),
        );
      } on Exception {
        if (!isClosed) {
          emit(
            state.copyWith(
              status: DirectThreadStatus.error,
              cached: state.messages.isNotEmpty,
            ),
          );
        }
      }
    }
    if (isClosed) return;
    _subscribe();
    await refresh();
  }

  Future<void> refresh() async {
    if (isClosed) return;
    final activeRefresh = _refreshCompletion;
    if (activeRefresh != null) {
      _refreshQueued = true;
      return activeRefresh.future;
    }
    final completion = Completer<void>();
    _refreshCompletion = completion;
    if (state.status == DirectThreadStatus.initial) {
      emit(state.copyWith(status: DirectThreadStatus.loading));
    }
    try {
      do {
        _refreshQueued = false;
        final pinSync = _refreshPin();
        final repository = _repository;
        if (repository is DirectReadReceiptRepository) {
          final read = await (repository as DirectReadReceiptRepository)
              .peerReadSequence(_conversationId);
          if (isClosed) return;
          emit(state.copyWith(peerReadThrough: read));
        }
        if (state.historyAnchor != null &&
            state.cached &&
            state.status == DirectThreadStatus.error) {
          final revision = state.windowRevision;
          await Future.wait([
            if (state.hasOlder) loadOlder(),
            if (state.hasNewer) loadNewer(),
          ]);
          if (isClosed || state.windowRevision != revision) return;
          if (!state.newerError && !state.olderError) {
            emit(
              state.copyWith(status: DirectThreadStatus.success, cached: false),
            );
          }
        }
        if (!state.hasNewer &&
            state.replyNavigationStatus != ReplyNavigationStatus.loading) {
          final revision = state.windowRevision;
          if (state.historyAnchor == null &&
              state.cached &&
              state.messages.isNotEmpty) {
            // Refresh the visible page too, including attachment metadata for
            // messages saved by older clients before forwarding was hydrated.
            final recent = await _repository.messages(
              _conversationId,
              before: state.messages.first.sequence + 1,
            );
            if (isClosed || state.windowRevision != revision) return;
            emit(
              state.copyWith(
                hasOlder:
                    state.hasOlder ||
                    (state.messages.length < messagePageSize &&
                        recent.length == messagePageSize),
                messages: mergeMessages(
                  state.messages,
                  recent,
                  deletedIds: state.deletedMessageIds,
                ),
              ),
            );
            if (!state.loadingOlder && state.hasOlder) await loadOlder();
            if (isClosed || state.windowRevision != revision) return;
          }
          final latest = state.messages.firstOrNull;
          if (latest == null) {
            final page = await _repository.messages(_conversationId);
            if (isClosed || state.windowRevision != revision) return;
            emit(
              state.copyWith(
                status:
                    _repository is CachedDirectMessageRepository &&
                        _repository.cacheUnavailable
                    ? DirectThreadStatus.error
                    : DirectThreadStatus.success,
                messages: mergeMessages(
                  state.messages,
                  page,
                  deletedIds: state.deletedMessageIds,
                ),
                cached: false,
                hasOlder: page.length == messagePageSize,
              ),
            );
          } else {
            var cursor = latest.sequence;
            while (!isClosed) {
              final page = await _repository.messages(
                _conversationId,
                after: cursor,
              );
              if (isClosed || state.windowRevision != revision) return;
              emit(
                state.copyWith(
                  status:
                      _repository is CachedDirectMessageRepository &&
                          _repository.cacheUnavailable
                      ? DirectThreadStatus.error
                      : DirectThreadStatus.success,
                  messages: mergeMessages(
                    state.messages,
                    page,
                    deletedIds: state.deletedMessageIds,
                  ),
                  cached: false,
                ),
              );
              if (page.length < messagePageSize) break;
              cursor = page.last.sequence;
            }
          }
        }
        await _refreshDeletions();
        await _refreshReactions();
        await pinSync;
      } while (_refreshQueued && !isClosed);
    } on Exception {
      if (!isClosed) {
        emit(
          state.copyWith(
            status: DirectThreadStatus.error,
            cached: state.messages.isNotEmpty,
          ),
        );
      }
    } finally {
      _refreshCompletion = null;
      completion.complete();
    }
  }

  Future<void> _restorePins() async {
    final repository = _repository;
    if (repository is! DirectPinCache) return;
    final revision = state.pinRevision;
    try {
      final pins = await (repository as DirectPinCache).cachedPins(
        _conversationId,
      );
      if (isClosed ||
          state.pinBusy ||
          revision != state.pinRevision ||
          pins.isEmpty) {
        return;
      }
      emit(
        state.copyWith(
          pinnedMessages: pins
              .where((message) => !state.deletedMessageIds.contains(message.id))
              .toList(growable: false),
        ),
      );
    } on Exception {
      if (!isClosed && revision == state.pinRevision) {
        emit(state.copyWith(pinSyncFailed: true));
      }
    }
  }

  Future<void> _refreshPin() async {
    final repository = _repository;
    if (repository is! DirectPinRepository || state.pinBusy) return;
    final revision = state.pinRevision;
    try {
      final messages = await (repository as DirectPinRepository).pinnedMessages(
        _conversationId,
      );
      if (!isClosed && !state.pinBusy && state.pinRevision == revision) {
        emit(
          state.copyWith(
            pinnedMessages: messages
                .where(
                  (message) =>
                      !message.deleted &&
                      !state.deletedMessageIds.contains(message.id),
                )
                .toList(growable: false),
            pinRevision: revision + 1,
            pinSyncFailed: false,
          ),
        );
      }
    } on Exception {
      if (!isClosed && !state.pinBusy && state.pinRevision == revision) {
        emit(state.copyWith(pinSyncFailed: true));
      }
    }
  }

  bool get supportsPin => _repository is DirectPinRepository;

  Future<void> setMessagePin(DirectMessage message, bool pinned) async {
    final repository = _repository;
    if (isClosed || state.pinBusy || repository is! DirectPinRepository) return;
    final previous = state.pinnedMessages;
    final remaining = previous.where((item) => item.id != message.id);
    emit(
      state.copyWith(
        pinnedMessages: [if (pinned) message, ...remaining],
        pinBusy: true,
        pinFailed: false,
        pinRevision: state.pinRevision + 1,
      ),
    );
    try {
      await (repository as DirectPinRepository).setMessagePin(
        _conversationId,
        message.id,
        pinned,
      );
    } on Exception {
      if (!isClosed) {
        emit(
          state.copyWith(
            pinnedMessages: previous,
            pinBusy: false,
            pinFailed: true,
          ),
        );
        await _refreshPin();
      }
      return;
    }
    if (isClosed) return;
    emit(state.copyWith(pinBusy: false));
    await _refreshPin();
  }

  void dismissPinFailure() {
    if (!isClosed) emit(state.copyWith(pinFailed: false));
  }

  Future<void> _refreshDeletions() async {
    final repository = _repository;
    if (repository is! DirectDeletionRepository) return;
    final ids = await (repository as DirectDeletionRepository)
        .deletedMessageIds(_conversationId);
    if (!isClosed) _applyDeletions(ids);
  }

  void _applyDeletions(List<String> ids) {
    ids = {...state.deletedMessageIds, ...ids}.toList();
    emit(
      state.copyWith(
        messages: withDeletedMessages(state.messages, ids),
        pinnedMessages: state.pinnedMessages
            .where((message) => !ids.contains(message.id))
            .toList(),
        deletedMessageIds: ids,
        selectedMessageIds: state.selectedMessageIds
            .where((id) => !ids.contains(id))
            .toList(),
        pendingDrafts: withDeletedDraftReplies(state.pendingDrafts, ids),
        failedDrafts: withDeletedDraftReplies(state.failedDrafts, ids),
        replyTarget: ids.contains(state.replyTarget?.id)
            ? null
            : state.replyTarget,
        failedDeletionIds: state.failedDeletionIds
            .where((id) => !ids.contains(id))
            .toList(),
        failedReactions: state.failedReactions
            .where((failure) => !ids.contains(failure.messageId))
            .toList(),
      ),
    );
  }

  Future<void> deleteMessage(String messageId) async {
    final repository = _repository;
    final hasAttachment = state.messages.any(
      (message) => message.id == messageId && message.attachment != null,
    );
    if (isClosed ||
        repository is! DirectDeletionRepository ||
        state.deletingMessageIds.contains(messageId)) {
      return;
    }
    emit(
      state.copyWith(
        deletingMessageIds: [...state.deletingMessageIds, messageId],
        failedDeletionIds: state.failedDeletionIds
            .where((id) => id != messageId)
            .toList(),
      ),
    );
    try {
      await (repository as DirectDeletionRepository).deleteMessage(
        _conversationId,
        messageId,
      );
      if (hasAttachment && attachments != null) {
        unawaited(cleanupAttachment(messageId));
      }
      if (isClosed) return;
      _applyDeletions([messageId]);
      emit(
        state.copyWith(
          deletingMessageIds: state.deletingMessageIds
              .where((id) => id != messageId)
              .toList(),
        ),
      );
    } on Exception {
      if (isClosed) return;
      emit(
        state.copyWith(
          deletingMessageIds: state.deletingMessageIds
              .where((id) => id != messageId)
              .toList(),
          failedDeletionIds: [...state.failedDeletionIds, messageId],
        ),
      );
    }
    if (!isClosed) unawaited(refresh());
  }

  Future<void> cleanupAttachment(String messageId) async {
    final repository = attachments;
    if (repository == null) return;
    try {
      await repository.cleanupDeleted(
        conversationId: _conversationId,
        attachmentId: messageId,
      );
      if (!isClosed) {
        emit(
          state.copyWith(
            failedAttachmentCleanupIds: state.failedAttachmentCleanupIds
                .where((id) => id != messageId)
                .toList(),
          ),
        );
      }
    } on Exception {
      if (!isClosed && !state.failedAttachmentCleanupIds.contains(messageId)) {
        emit(
          state.copyWith(
            failedAttachmentCleanupIds: [
              ...state.failedAttachmentCleanupIds,
              messageId,
            ],
          ),
        );
      }
    }
  }

  Future<void> _refreshReactions() async {
    final repository = _repository;
    if (isClosed ||
        repository is! DirectReactionRepository ||
        state.messages.isEmpty) {
      return;
    }
    final revision = state.reactionRevision;
    final window = state.windowRevision;
    final ids = state.messages.map((message) => message.id).toList();
    final values = await (repository as DirectReactionRepository).reactions(
      _conversationId,
      ids,
    );
    if (isClosed || window != state.windowRevision) return;
    if (revision != state.reactionRevision) {
      _refreshQueued = true;
      return;
    }
    emit(
      state.copyWith(
        messages: withMessageReactions(
          state.messages,
          values,
          messageIds: ids,
          preserveIds: state.reactingMessageIds,
        ),
      ),
    );
  }

  void toggleSelection(String id) {
    if (isClosed || selectedMessages(state.messages, [id]).isEmpty) return;
    emit(
      state.copyWith(
        selectedMessageIds: toggleMessageSelection(
          state.selectedMessageIds,
          id,
        ),
      ),
    );
  }

  void clearSelection() {
    if (!isClosed) emit(state.copyWith(selectedMessageIds: const []));
  }

  void copied({bool failed = false}) {
    if (!isClosed) {
      emit(
        state.copyWith(
          copyFailed: failed,
          selectedMessageIds: failed ? state.selectedMessageIds : const [],
        ),
      );
    }
  }

  void stageForwards(String source, List<DirectMessage> messages) {
    if (isClosed || messages.isEmpty) return;
    emit(
      state.copyWith(
        stagedForwards: messages,
        forwardSource: source,
        forwardSendFailed: false,
        selectedMessageIds: const [],
      ),
    );
  }

  void cancelStagedForwards() {
    if (isClosed || state.forwarding) return;
    emit(
      state.copyWith(
        stagedForwards: const [],
        forwardSource: null,
        forwardSendFailed: false,
      ),
    );
  }

  Future<void> sendStagedForwards() async {
    final source = state.forwardSource;
    final repository = _repository;
    if (isClosed ||
        state.forwarding ||
        source == null ||
        repository is! DirectForwardRepository) {
      return;
    }
    final messages = state.stagedForwards;
    emit(state.copyWith(forwarding: true, forwardSendFailed: false));
    final failed = <DirectMessage>[];
    for (final message in messages) {
      try {
        await (repository as DirectForwardRepository).forwardMessage(
          source,
          message.id,
          _conversationId,
          newAttachmentId(),
        );
      } on Exception {
        failed.add(message);
      }
      if (isClosed) return;
    }
    emit(
      state.copyWith(
        forwarding: false,
        stagedForwards: failed,
        forwardSendFailed: failed.isNotEmpty,
      ),
    );
    unawaited(refresh());
  }

  void dismissForwardFeedback() {
    if (!isClosed) emit(state.copyWith(forwardedCount: 0));
  }

  Future<void> forwardMessages(List<String> ids, String target) async {
    if (isClosed || state.forwarding) return;
    await _forwardBatch(prepareForwards(state.messages, ids, target));
  }

  Future<void> retryForwards() async {
    if (isClosed || state.forwarding) return;
    await _forwardBatch(state.failedForwards);
  }

  Future<void> _forwardBatch(List<ForwardDraft> drafts) async {
    if (drafts.isEmpty) return;
    emit(
      state.copyWith(
        forwarding: true,
        failedForwards: const [],
        forwardedCount: 0,
      ),
    );
    final failed = <ForwardDraft>[];
    for (final draft in drafts) {
      final result = await _forwardDraft(draft);
      if (isClosed) return;
      if (result != null) failed.add(result);
    }
    emit(
      state.copyWith(
        forwarding: false,
        failedForwards: failed,
        forwardedCount: forwardedMessageCount(drafts, failed),
        selectedMessageIds: const [],
      ),
    );
    unawaited(refresh());
  }

  Future<ForwardDraft?> _forwardDraft(ForwardDraft draft) async {
    try {
      final repository = _repository;
      if (repository is! DirectForwardRepository) {
        throw const ForwardUnavailableException();
      }
      await (repository as DirectForwardRepository).forwardMessage(
        _conversationId,
        draft.sourceId,
        draft.conversationId,
        draft.draft.id,
      );
      return null;
    } on Exception {
      return draft;
    }
  }

  Future<void> react(String messageId, String emoji) async {
    final message = state.messages
        .where((message) => message.id == messageId)
        .firstOrNull;
    if (message == null ||
        message.deleted ||
        !isSupportedMessageReaction(emoji)) {
      return;
    }
    await _setReaction(messageId, emoji, nextReactionSelection(message, emoji));
  }

  Future<void> retryReaction(String messageId) async {
    final failure = state.failedReactions
        .where((failure) => failure.messageId == messageId)
        .firstOrNull;
    if (failure == null) return;
    await _setReaction(failure.messageId, failure.emoji, failure.selected);
  }

  Future<void> _setReaction(
    String messageId,
    String emoji,
    bool selected,
  ) async {
    final repository = _repository;
    if (isClosed ||
        repository is! DirectReactionRepository ||
        state.reactingMessageIds.contains(messageId)) {
      return;
    }
    final previous = state.messages
        .where((message) => message.id == messageId)
        .firstOrNull;
    if (previous == null || previous.deleted) return;
    emit(
      state.copyWith(
        messages: withMessageReactions(
          state.messages,
          optimisticReaction(previous.reactions, messageId, emoji, selected),
          messageIds: [messageId],
        ),
        reactingMessageIds: [...state.reactingMessageIds, messageId],
        reactionRevision: state.reactionRevision + 1,
        failedReactions: state.failedReactions
            .where((failure) => failure.messageId != messageId)
            .toList(),
      ),
    );
    try {
      final values = await (repository as DirectReactionRepository).setReaction(
        _conversationId,
        messageId,
        emoji,
        selected,
      );
      if (isClosed) return;
      emit(
        state.copyWith(
          messages: withMessageReactions(
            state.messages,
            values,
            messageIds: [messageId],
          ),
          reactingMessageIds: pendingReactionIds(
            state.reactingMessageIds,
            messageId,
          ),
          reactionRevision: state.reactionRevision + 1,
        ),
      );
    } on Exception {
      if (isClosed) return;
      emit(
        state.copyWith(
          reactingMessageIds: pendingReactionIds(
            state.reactingMessageIds,
            messageId,
          ),
          messages: withMessageReactions(
            state.messages,
            previous.reactions,
            messageIds: [messageId],
          ),
          failedReactions: [
            ...state.failedReactions,
            if (!state.deletedMessageIds.contains(messageId))
              FailedReaction(messageId, emoji, selected),
          ],
          reactionRevision: state.reactionRevision + 1,
        ),
      );
    }
    if (!isClosed) unawaited(refresh());
  }

  Future<void> loadOlder() => _loadPage(newer: false);

  Future<void> loadNewer() => _loadPage(newer: true);

  Future<void> _loadPage({required bool newer}) async {
    if (isClosed ||
        state.messages.isEmpty ||
        state.replyNavigationStatus == ReplyNavigationStatus.loading) {
      return;
    }
    if (newer
        ? state.loadingNewer || !state.hasNewer
        : state.loadingOlder || !state.hasOlder) {
      return;
    }
    final revision = state.windowRevision;
    final cursor =
        (newer ? state.messages.first : state.messages.last).sequence;
    emit(
      newer
          ? state.copyWith(loadingNewer: true, newerError: false)
          : state.copyWith(loadingOlder: true, olderError: false),
    );
    try {
      final cached = await _cachedPage(anchor: cursor, newer: newer);
      if (isClosed || state.windowRevision != revision) return;
      if (cached.length > 1) {
        final complete = cached.length == messagePageSize + 1;
        emit(
          state.copyWith(
            loadingOlder: !newer && complete ? false : state.loadingOlder,
            loadingNewer: newer && complete ? false : state.loadingNewer,
            messages: extendMessageWindow(
              state.messages,
              cached.skip(1).toList(),
              newer: newer,
              deletedIds: state.deletedMessageIds,
            ),
          ),
        );
        if (complete) return;
      }
      final page = await _repository.messages(
        _conversationId,
        before: newer ? null : cursor,
        after: newer ? cursor : null,
      );
      if (isClosed || state.windowRevision != revision) return;
      final messages = extendMessageWindow(
        state.messages,
        page,
        newer: newer,
        deletedIds: state.deletedMessageIds,
      );
      emit(
        newer
            ? state.copyWith(
                loadingNewer: false,
                messages: messages,
                hasNewer: page.length == messagePageSize,
              )
            : state.copyWith(
                loadingOlder: false,
                messages: messages,
                hasOlder: page.length == messagePageSize,
              ),
      );
    } on Exception {
      if (isClosed || state.windowRevision != revision) return;
      emit(
        newer
            ? state.copyWith(loadingNewer: false, newerError: true)
            : state.copyWith(loadingOlder: false, olderError: true),
      );
    }
  }

  Future<void> jumpLatest() async {
    if (isClosed || state.historyAnchor == null) return;
    final revision = state.windowRevision + 1;
    emit(
      state.copyWith(
        windowRevision: revision,
        loadingOlder: false,
        loadingNewer: false,
        replyNavigationStatus: ReplyNavigationStatus.initial,
        replyNavigationId: null,
      ),
    );
    try {
      final cached = await _cachedPage();
      if (isClosed || state.windowRevision != revision) return;
      if (cached.isNotEmpty) _showLatest(cached, cached: true);
      final page = await _repository.messages(_conversationId);
      if (isClosed || state.windowRevision != revision) return;
      if (cached.isNotEmpty &&
          state.messages.length > cached.length &&
          page.any((row) => row.id == cached.first.id)) {
        emit(
          state.copyWith(
            messages: mergeMessages(
              state.messages,
              page,
              deletedIds: state.deletedMessageIds,
            ),
            cached: false,
            status: DirectThreadStatus.success,
          ),
        );
      } else {
        _showLatest(page, cached: false);
      }
    } on Exception {
      if (!isClosed && state.windowRevision == revision) {
        emit(state.copyWith(status: DirectThreadStatus.error));
      }
    }
  }

  void _showLatest(List<DirectMessage> rows, {required bool cached}) {
    emit(
      state.copyWith(
        messages: mergeMessages(
          const [],
          rows,
          deletedIds: state.deletedMessageIds,
        ),
        historyAnchor: null,
        loadingOlder: false,
        loadingNewer: false,
        hasNewer: false,
        newerError: false,
        olderError: false,
        cached: cached,
        status: DirectThreadStatus.success,
        hasOlder: rows.length == messagePageSize,
      ),
    );
  }

  Future<bool> send(String input) async {
    if (isClosed) return false;
    final draft = MessageDraft.prepare(input, reply: state.replyTarget);
    if (draft == null) {
      emit(state.copyWith(invalidDraft: true));
      return false;
    }
    emit(state.copyWith(replyTarget: null));
    return _sendDraft(draft);
  }

  void selectReply(DirectMessage message) {
    if (isClosed || message.deleted) return;
    emit(state.copyWith(replyTarget: replyFromMessage(message)));
  }

  void cancelReply() {
    if (!isClosed) emit(state.copyWith(replyTarget: null));
  }

  Future<void> revealSearchResult(DirectMessage message) =>
      revealReply(replyFromMessage(message));

  Future<void> revealReply(MessageReply reply) async {
    if (isClosed) return;
    final superseding =
        state.replyNavigationStatus == ReplyNavigationStatus.loading;
    emit(
      state.copyWith(
        windowRevision: superseding
            ? state.windowRevision + 1
            : state.windowRevision,
        replyNavigationStatus: ReplyNavigationStatus.loading,
        replyNavigationId: null,
      ),
    );
    if (state.messages.any((message) => message.id == reply.id)) {
      emit(
        state.copyWith(
          historyAnchor: state.historyAnchor == null ? null : reply.id,
          replyNavigationStatus: ReplyNavigationStatus.success,
          replyNavigationId: reply.id,
        ),
      );
      return;
    }
    final revision = state.windowRevision + 1;
    emit(
      state.copyWith(
        windowRevision: revision,
        loadingOlder: false,
        loadingNewer: false,
      ),
    );
    try {
      final cached = await Future.wait([
        _cachedPage(anchor: reply.sequence),
        _cachedPage(anchor: reply.sequence, newer: true),
      ]);
      if (isClosed || state.windowRevision != revision) return;
      final local = messageWindow(
        reply,
        cached.first.take(messagePageSize).toList(),
        cached.last.skip(1).toList(),
        cached: true,
        deletedIds: state.deletedMessageIds,
      );
      if (local != null) _showWindow(local, reply.id, cached: true);
      final pages = await Future.wait([
        _repository.messages(_conversationId, before: reply.sequence + 1),
        _repository.messages(_conversationId, after: reply.sequence),
      ]);
      if (isClosed || state.windowRevision != revision) return;
      final window = messageWindow(
        reply,
        pages.first,
        pages.last,
        cached: false,
        deletedIds: state.deletedMessageIds,
      );
      if (window != null) {
        if (local == null) {
          _showWindow(window, reply.id, cached: false);
        } else {
          emit(
            state.copyWith(
              messages: mergeMessages(
                state.messages,
                window.messages,
                deletedIds: state.deletedMessageIds,
              ),
              hasOlder:
                  state.messages.last.sequence < local.messages.last.sequence
                  ? state.hasOlder
                  : window.hasOlder,
              hasNewer:
                  state.messages.first.sequence > local.messages.first.sequence
                  ? state.hasNewer
                  : window.hasNewer,
              cached: false,
            ),
          );
        }
        return;
      }
    } on Exception {
      if (isClosed || state.windowRevision != revision) return;
      if (state.historyAnchor == reply.id) {
        emit(state.copyWith(status: DirectThreadStatus.error));
        return;
      }
    }
    emit(state.copyWith(replyNavigationStatus: ReplyNavigationStatus.error));
  }

  void _showWindow(
    MessageWindow window,
    String anchor, {
    required bool cached,
  }) {
    emit(
      state.copyWith(
        historyAnchor: anchor,
        messages: window.messages,
        cached: cached,
        hasNewer: window.hasNewer,
        hasOlder: window.hasOlder,
        newerError: false,
        olderError: false,
        status: DirectThreadStatus.success,
        replyNavigationStatus: ReplyNavigationStatus.success,
        replyNavigationId: anchor,
      ),
    );
  }

  Future<void> retry(String id) async {
    final draft = state.failedDrafts
        .where((draft) => draft.id == id)
        .firstOrNull;
    if (draft == null || isClosed) return;
    await _sendDraft(draft);
  }

  Future<bool> _sendDraft(MessageDraft draft) async {
    if (state.historyAnchor != null) await jumpLatest();
    if (isClosed) return false;
    if (state.pendingDrafts.any((item) => item.id == draft.id)) return false;
    emit(
      state.copyWith(
        invalidDraft: false,
        pendingDrafts: [...state.pendingDrafts, draft],
        failedDrafts: state.failedDrafts
            .where((item) => item.id != draft.id)
            .toList(),
      ),
    );
    try {
      final repository = _repository;
      final reply = draft.reply;
      if (reply != null && repository is! DirectReplyRepository) {
        throw const ReplyUnavailableException();
      }
      final confirmed = reply == null
          ? await repository.send(_conversationId, draft.id, draft.body)
          : await (repository as DirectReplyRepository).sendReply(
              _conversationId,
              draft.id,
              draft.body,
              reply,
            );
      if (isClosed) return false;
      emit(
        state.copyWith(
          messages: mergeMessages(state.messages, [
            confirmed,
          ], deletedIds: state.deletedMessageIds),
          pendingDrafts: state.pendingDrafts
              .where((item) => item.id != draft.id)
              .toList(),
        ),
      );
      unawaited(refresh());
      return true;
    } on Exception {
      if (!isClosed) {
        emit(
          state.copyWith(
            pendingDrafts: state.pendingDrafts
                .where((item) => item.id != draft.id)
                .toList(),
            failedDrafts: withDeletedDraftReplies([
              ...state.failedDrafts,
              draft,
            ], state.deletedMessageIds),
          ),
        );
      }
      return false;
    }
  }

  Future<void> markRead(int sequence, {void Function()? onRead}) async {
    if (isClosed || sequence <= _readThrough) return;
    _readThrough = sequence;
    try {
      await _repository.markRead(_conversationId, sequence);
      if (!isClosed &&
          state.messages.firstOrNull?.sequence == sequence &&
          !state.hasNewer) {
        onRead?.call();
      }
    } on Exception {
      if (isClosed) return;
      if (_readThrough == sequence) _readThrough = 0;
      emit(
        state.copyWith(
          status: DirectThreadStatus.error,
          cached: state.messages.isNotEmpty,
        ),
      );
    }
  }

  @override
  Future<void> close() async {
    final subscription = _subscription;
    await super.close();
    await subscription?.cancel();
    await _edits?.cancel();
    await _outbox?.cancel();
  }
}
