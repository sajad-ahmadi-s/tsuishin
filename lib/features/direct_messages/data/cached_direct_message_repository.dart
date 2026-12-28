import 'device_push.dart';
import '../logic/message_draft.dart';

import 'package:tsuishin/features/direct_messages/data/chat_tools.dart';
import 'package:tsuishin/features/direct_messages/models/chat_preferences.dart';

import 'dart:async';

import 'package:tsuishin/features/groups/data/group_repository.dart';
import 'package:tsuishin/features/groups/models/group_details.dart';
import 'package:tsuishin/features/profile/models/profile_photo.dart';
import 'package:tsuishin/features/direct_messages/logic/message_search.dart';
import 'package:tsuishin/features/direct_messages/models/message_search_page.dart';
import 'package:tsuishin/features/direct_messages/logic/message_deletion.dart';
import 'package:tsuishin/features/direct_messages/logic/message_reactions.dart';
import 'package:drift/drift.dart';
import 'package:tsuishin/core/storage/chat_database.dart' hide OutgoingText;
import 'package:tsuishin/core/storage/local_account_cache.dart';
import 'package:tsuishin/features/direct_messages/data/direct_message_repository.dart';
import 'package:tsuishin/features/direct_messages/models/direct_message.dart';

abstract interface class DirectMessageCache {
  Future<List<DirectConversation>> cachedInbox();
  Future<List<DirectMessage>> cachedMessages(String conversationId);
  Future<void> close();
}

abstract interface class DirectPinCache {
  Future<List<DirectMessage>> cachedPins(String conversationId);
}

abstract interface class MessagePageCache {
  Future<List<DirectMessage>> cachedPage(
    String conversationId, {
    int? anchor,
    bool newer = false,
  });
}

abstract interface class DirectContactCache {
  Future<List<DirectContact>> cachedContacts();
}

final class CachedDirectMessageRepository
    implements
        ChatTools,
        DirectMessageRepository,
        DirectMessageCache,
        MessagePageCache,
        DirectContactCache,
        DirectReadReceiptRepository,
        DirectReplyRepository,
        DirectReactionRepository,
        DirectDeletionRepository,
        DirectPinRepository,
        DirectPinCache,
        DirectMessageSearchRepository,
        DirectForwardRepository,
        GroupRepository,
        ConversationSnapshotReader,
        GroupDetailsCache,
        GroupDetailsUpdates,
        ConversationCacheInvalidation {
  CachedDirectMessageRepository(
    this.remote,
    this.database, {
    this.push,
    this.localCache,
    this.accountId,
  });
  final DirectMessageRepository remote;
  final ChatDatabase database;
  final LocalAccountCache? localCache;
  final DevicePush? push;
  final String? accountId;
  bool cacheUnavailable = false;
  bool _closed = false;
  final _forgottenConversations = <String>{};

  Future<List<({String id, ChatPreferences settings})>> localChats() async {
    final rows = await database.select(database.localChats).get();
    return [
      for (final row in rows)
        (id: row.id, settings: ChatPreferencesMapper.fromJson(row.payload)),
    ];
  }

  Future<void> saveChat(String id, ChatPreferences settings) async {
    if (_closed || _forgottenConversations.contains(id)) return;
    await database
        .into(database.localChats)
        .insertOnConflictUpdate(
          LocalChatsCompanion.insert(id: id, payload: settings.toJson()),
        );
  }

  ChatTools get _tools => remote as ChatTools;
  @override
  Future<String> openSaved() => _tools.openSaved();
  @override
  Future<List<ChatHit>> searchAll(ChatQuery query, {int? before}) =>
      _tools.searchAll(query, before: before);
  @override
  Stream<Set<String>> typingChats() =>
      remote is ChatTools ? _tools.typingChats() : const Stream.empty();
  @override
  Future<void> typing(String chatId, bool active) async {
    if (remote is ChatTools) await _tools.typing(chatId, active);
  }

  @override
  Future<DirectMessage> editText(String chatId, String id, String body) async {
    final edit = await _tools.editText(chatId, id, body);
    await _storeEdit(chatId, edit);
    return edit;
  }

  @override
  Stream<DirectMessage> edits(String chatId) => remote is! ChatTools
      ? const Stream.empty()
      : _tools.edits(chatId).asyncMap((edit) async {
          await _storeEdit(chatId, edit);
          return edit;
        });

  Future<void> _storeEdit(String id, DirectMessage edit) => _persist(() async {
    final table = database.cachedMessages;
    await database.transaction(() async {
      final match = table.conversation.equals(id) & table.id.equals(edit.id);
      final row = await (database.select(
        table,
      )..where((_) => match)).getSingleOrNull();
      if (row == null) return;
      final previous = DirectMessageMapper.fromJson(row.payload);
      if (previous.deleted ||
          previous.editedAt?.isAfter(edit.editedAt!) == true) {
        return;
      }
      final updated = previous.copyWith(
        body: edit.body,
        editedAt: edit.editedAt,
      );
      await (database.update(table)..where((_) => match)).write(
        CachedMessagesCompanion(payload: Value(updated.toJson())),
      );
    });
  });
  @override
  Stream<void> watchGroupDetails(String id) {
    final source = remote;
    return source is GroupDetailsUpdates
        ? (source as GroupDetailsUpdates).watchGroupDetails(id)
        : remote.watchChanges(conversationId: id);
  }

  @override
  Future<void> forgetConversation(String id) async {
    _forgottenConversations.add(id);
    if (accountId case final account?) {
      await localCache?.forgetConversation(account, id);
    }
    await _persist(() async {
      final messages = await _readMessages(id);
      await database.transaction(() async {
        await (database.delete(
          database.outgoingTexts,
        )..where((r) => r.conversation.equals(id))).go();
        await (database.delete(
          database.cachedMessages,
        )..where((row) => row.conversation.equals(id))).go();
        await (database.delete(
          database.localChats,
        )..where((row) => row.id.equals(id))).go();
        await (database.delete(
          database.cachedInbox,
        )..where((row) => row.id.equals(id))).go();
      });
      final cache = localCache;
      final account = accountId;
      if (cache == null || account == null) return;
      for (final message in messages) {
        final path = message.attachment?.objectPath;
        if (path != null) await cache.removeAttachmentPath(account, path);
      }
    });
  }

  int _reactionRevision = 0;

  GroupRepository get _groups {
    final source = remote;
    if (source is GroupRepository) return source as GroupRepository;
    throw UnsupportedError('Groups are unavailable');
  }

  @override
  Future<Uint8List?> pickGroupPhoto() => _groups.pickGroupPhoto();

  @override
  Future<String> createGroup(String name, List<String> members) =>
      _groups.createGroup(name, members);
  ConversationSnapshot? _snapshot(String id) {
    final account = accountId;
    if (_closed || account == null || _forgottenConversations.contains(id)) {
      return null;
    }
    return localCache?.snapshot(account, id);
  }

  @override
  Future<void>? restoreConversation(String id) => _snapshot(id)?.pending;

  @override
  GroupDetails? cachedGroupDetails(String id) => _snapshot(id)?.group;

  @override
  Future<GroupDetails> groupDetails(String id) async {
    final snapshot = _snapshot(id);
    final details = await _groups.groupDetails(id);
    if (snapshot != null) {
      snapshot.group = details;
      await localCache!.saveSnapshot(accountId!, id, snapshot);
    }
    return details;
  }

  @override
  Future<void> updateGroup(String id, String name, List<String> members) =>
      _groups.updateGroup(id, name, members);
  @override
  Future<void> updateGroupPhoto(String id, ProfilePhoto? photo) =>
      _groups.updateGroupPhoto(id, photo);

  @override
  Future<void> manageMember(
    String id,
    String target,
    GroupMemberAction action,
  ) async {
    await _groups.manageMember(id, target, action);
    if (action == GroupMemberAction.leave) await forgetConversation(id);
  }

  Future<void> _persist(Future<void> Function() write) async {
    if (_closed) return;
    try {
      await write();
      cacheUnavailable = false;
    } on Exception {
      cacheUnavailable = true;
    }
  }

  @override
  Future<List<DirectConversation>> cachedInbox() async {
    final rows = await database.select(database.cachedInbox).get();
    return rows
        .map((row) => DirectConversationMapper.fromJson(row.payload))
        .toList()
      ..sort((a, b) {
        final order = b.activityAt.compareTo(a.activityAt);
        return order == 0 ? a.id.compareTo(b.id) : order;
      });
  }

  @override
  Future<List<DirectMessage>> cachedMessages(String conversationId) async {
    if (_forgottenConversations.contains(conversationId)) return const [];
    // Warm the recent files picker without delaying the message timeline.
    unawaited(restoreConversation(conversationId));
    return _readMessages(conversationId);
  }

  @override
  Future<List<DirectMessage>> cachedPage(
    String conversationId, {
    int? anchor,
    bool newer = false,
  }) async {
    if (_closed || _forgottenConversations.contains(conversationId)) {
      return const [];
    }
    unawaited(restoreConversation(conversationId));
    try {
      final table = database.cachedMessages;
      final start =
          anchor ??
          (await (database.select(table)
                    ..where(
                      (r) =>
                          r.conversation.equals(conversationId) &
                          r.recent.equals(true),
                    )
                    ..orderBy([(r) => OrderingTerm.desc(r.sequence)])
                    ..limit(1))
                  .getSingleOrNull())
              ?.sequence;
      if (start == null) return const [];
      final rows =
          await (database.select(table)
                ..where(
                  (r) =>
                      r.conversation.equals(conversationId) &
                      (newer
                          ? r.sequence.isBiggerOrEqualValue(start)
                          : r.sequence.isSmallerOrEqualValue(start)),
                )
                ..orderBy([
                  (r) => newer
                      ? OrderingTerm.asc(r.sequence)
                      : OrderingTerm.desc(r.sequence),
                ])
                ..limit(anchor == null ? 30 : 31))
              .get();
      if (rows.isEmpty ||
          rows.first.sequence != start ||
          _forgottenConversations.contains(conversationId)) {
        return const [];
      }
      final page = <DirectMessage>[];
      for (var i = 0; i < rows.length; i++) {
        if (i > 0) {
          final later = newer ? rows[i] : rows[i - 1];
          final earlier = newer ? rows[i - 1] : rows[i];
          if (later.olderSequence != earlier.sequence) break;
        }
        page.add(DirectMessageMapper.fromJson(rows[i].payload));
      }
      return page;
    } on Exception {
      cacheUnavailable = true;
      return const [];
    }
  }

  Future<List<DirectMessage>> _readMessages(String conversationId) async {
    final query = database.select(database.cachedMessages)
      ..where((row) => row.conversation.equals(conversationId))
      ..orderBy([(row) => OrderingTerm.desc(row.sequence)]);
    return (await query.get())
        .map((row) => DirectMessageMapper.fromJson(row.payload))
        .toList();
  }

  @override
  Future<List<DirectConversation>> inbox() async {
    final rows = await remote.inbox();
    final allowed = rows.map((row) => row.id).toSet();
    _forgottenConversations.removeAll(allowed);
    final account = accountId;
    if (!_closed && account != null) {
      await localCache?.retainConversations(account, allowed);
    }
    await _persist(
      () => database.transaction(() async {
        await database.delete(database.cachedInbox).go();
        await (database.delete(
          database.localChats,
        )..where((row) => row.id.isNotIn(allowed))).go();
        for (final row in rows) {
          await database
              .into(database.cachedInbox)
              .insertOnConflictUpdate(
                CachedInboxCompanion.insert(id: row.id, payload: row.toJson()),
              );
        }
        await (database.delete(
          database.cachedMessages,
        )..where((row) => row.conversation.isNotIn(allowed))).go();
      }),
    );
    return rows;
  }

  Future<void> _save(
    String conversationId,
    List<DirectMessage> rows, {
    int? reactionRevision,
    int? before,
    int? after,
    bool sent = false,
  }) async {
    if (rows.isEmpty || _forgottenConversations.contains(conversationId)) {
      return;
    }
    final removedPaths = <String>{};
    await database.transaction(() async {
      var confirmed = rows;
      if (reactionRevision != null && reactionRevision != _reactionRevision) {
        final query = database.select(database.cachedMessages)
          ..where(
            (row) =>
                row.conversation.equals(conversationId) &
                row.id.isIn(rows.map((message) => message.id)),
          );
        final cached = (await query.get())
            .map((row) => DirectMessageMapper.fromJson(row.payload))
            .toList();
        confirmed = withMessageReactions(
          rows,
          cached.expand((message) => message.reactions).toList(),
          messageIds: cached.map((message) => message.id).toList(),
        );
      }
      final table = database.cachedMessages;
      final affected = {
        for (final row in rows) row.id,
        for (final row in rows)
          if (row.reply != null) row.reply!.id,
      };
      final stored =
          await (database.select(table)..where(
                (r) =>
                    r.conversation.equals(conversationId) & r.id.isIn(affected),
              ))
              .get();
      final byId = {for (final row in stored) row.id: row};
      final existing = stored
          .map((row) => DirectMessageMapper.fromJson(row.payload))
          .toList();
      confirmed = withDeletedMessages(
        confirmed,
        knownDeletedMessageIds(existing),
      );
      final deletedIds = confirmed
          .where((message) => message.deleted)
          .map((message) => message.id)
          .toSet();
      for (final message in existing) {
        if (deletedIds.contains(message.id) && message.attachment != null) {
          removedPaths.add(message.attachment!.objectPath);
        }
      }
      final isPage = reactionRevision != null;
      final head = sent || after != null
          ? (await (database.select(table)
                      ..where(
                        (r) =>
                            r.conversation.equals(conversationId) &
                            r.recent.equals(true),
                      )
                      ..orderBy([(r) => OrderingTerm.desc(r.sequence)])
                      ..limit(1))
                    .getSingleOrNull())
                ?.sequence
          : null;
      final recent =
          sent ||
          (isPage && before == null && (after == null || after == head));
      final ordered = confirmed.toList()
        ..sort((a, b) => b.sequence.compareTo(a.sequence));
      final now = DateTime.now().microsecondsSinceEpoch;
      await database.batch((batch) {
        batch.insertAllOnConflictUpdate(table, [
          for (final (index, row) in ordered.indexed)
            CachedMessagesCompanion.insert(
              id: row.id,
              conversation: conversationId,
              sequence: row.sequence,
              payload: row.toJson(),
              recent: Value(recent || (byId[row.id]?.recent ?? false)),
              touched: Value(isPage || sent ? now : byId[row.id]?.touched ?? 0),
              olderSequence: Value(
                isPage && index + 1 < ordered.length
                    ? ordered[index + 1].sequence
                    : (sent && head != null && head < row.sequence
                          ? head
                          : after ?? byId[row.id]?.olderSequence),
              ),
            ),
        ]);
        if (before != null && before > ordered.first.sequence) {
          batch.update(
            table,
            CachedMessagesCompanion(
              olderSequence: Value(ordered.first.sequence),
            ),
            where: (r) =>
                r.conversation.equals(conversationId) &
                r.sequence.equals(before),
          );
        }
      });
      // Keep the latest page and the most recently visited history, even
      // when a search jumps much farther back than the disk budget.
      if (isPage || sent) {
        await database.customUpdate(
          '''
          DELETE FROM cached_messages WHERE conversation = ? AND id IN (
            SELECT id FROM cached_messages WHERE conversation = ?
            ORDER BY sequence >= COALESCE((SELECT sequence FROM cached_messages
              WHERE conversation = ? ORDER BY sequence DESC LIMIT 1 OFFSET 29), 0) DESC,
              touched DESC, sequence DESC LIMIT -1 OFFSET 1000
          )
        ''',
          variables: [
            for (var i = 0; i < 3; i++) Variable.withString(conversationId),
          ],
        );
      }
    });
    final cache = localCache;
    final account = accountId;
    if (cache != null && account != null) {
      if (removedPaths.isNotEmpty) {
        final snapshot = _snapshot(conversationId);
        if (snapshot != null) {
          await snapshot.pending;
          snapshot.pages.clear();
          await cache.saveSnapshot(account, conversationId, snapshot);
        }
      }
      for (final path in removedPaths) {
        await cache.removeAttachmentPath(account, path);
      }
    }
  }

  @override
  Future<List<DirectMessage>> messages(
    String conversationId, {
    int? before,
    int? after,
  }) async {
    final revision = _reactionRevision;
    final rows = await remote.messages(
      conversationId,
      before: before,
      after: after,
    );
    await _persist(
      () => _save(
        conversationId,
        rows,
        reactionRevision: revision,
        before: before,
        after: after,
      ),
    );
    return rows;
  }

  Stream<List<OutgoingText>> queuedTexts() =>
      (database.select(
        database.outgoingTexts,
      )..orderBy([(r) => OrderingTerm.asc(r.rowId)])).watch().map(
        (rows) => [
          for (final row in rows)
            OutgoingText(
              row.conversation,
              MessageDraftMapper.fromJson(row.payload),
            ),
        ],
      );

  final _sending = <String, Future<DirectMessage>>{};
  Future<void> discardText(String id) async {
    if (_sending.containsKey(id)) throw StateError('Delivery in progress');
    await _removeText(id);
  }

  Future<int> _removeText(String id) => (database.delete(
    database.outgoingTexts,
  )..where((r) => r.id.equals(id))).go();

  Future<DirectMessage> deliver(OutgoingText item, {bool replay = false}) {
    final id = item.draft.id;
    return _sending.putIfAbsent(
      id,
      () => _deliver(item, replay).whenComplete(() {
        _sending.remove(id);
      }),
    );
  }

  Future<DirectMessage> _deliver(OutgoingText item, bool replay) async {
    final draft = item.draft;
    final id = item.chatId;
    if (replay) {
      final row = await (database.select(
        database.outgoingTexts,
      )..where((r) => r.id.equals(draft.id))).getSingleOrNull();
      if (row == null) throw const ReplyUnavailableException();
    } else {
      await database
          .into(database.outgoingTexts)
          .insert(
            OutgoingTextsCompanion.insert(
              id: draft.id,
              conversation: id,
              payload: draft.toJson(),
            ),
            mode: InsertMode.insertOrIgnore,
          );
    }
    if (_closed || _forgottenConversations.contains(id)) {
      throw const ReplyUnavailableException();
    }
    final reply = draft.reply;
    final message = reply == null
        ? await remote.send(id, draft.id, draft.body)
        : await (remote as DirectReplyRepository).sendReply(
            id,
            draft.id,
            draft.body,
            reply,
          );
    await _persist(() => _save(id, [message], sent: true));
    await _removeText(draft.id);
    return message;
  }

  @override
  Future<DirectMessage> send(
    String conversationId,
    String messageId,
    String body,
  ) async {
    return deliver(OutgoingText(conversationId, MessageDraft(messageId, body)));
  }

  @override
  Future<DirectMessage> sendReply(
    String conversationId,
    String messageId,
    String body,
    MessageReply reply,
  ) async {
    final source = remote;
    if (source is! DirectReplyRepository) {
      throw const ReplyUnavailableException();
    }
    return deliver(
      OutgoingText(conversationId, MessageDraft(messageId, body, reply: reply)),
    );
  }

  Future<void> _storeReactions(
    String conversationId,
    List<String> ids,
    List<MessageReaction> reactions, {
    int? expectedRevision,
  }) async {
    await _persist(
      () => database.transaction(() async {
        if (expectedRevision != null && expectedRevision != _reactionRevision) {
          return;
        }
        final query = database.select(database.cachedMessages)
          ..where(
            (row) => row.conversation.equals(conversationId) & row.id.isIn(ids),
          );
        final rows = (await query.get())
            .map((row) => DirectMessageMapper.fromJson(row.payload))
            .toList();
        await _save(conversationId, withMessageReactions(rows, reactions));
      }),
    );
  }

  @override
  Future<List<MessageReaction>> reactions(
    String conversationId,
    List<String> messageIds,
  ) async {
    final source = remote;
    if (source is! DirectReactionRepository) return [];
    final revision = _reactionRevision;
    final reactions = await (source as DirectReactionRepository).reactions(
      conversationId,
      messageIds,
    );
    if (revision == _reactionRevision) {
      await _storeReactions(
        conversationId,
        messageIds,
        reactions,
        expectedRevision: revision,
      );
    }
    return reactions;
  }

  @override
  Future<List<MessageReaction>> setReaction(
    String conversationId,
    String messageId,
    String emoji,
    bool selected,
  ) async {
    final source = remote;
    if (source is! DirectReactionRepository) {
      throw const ReactionUnavailableException();
    }
    _reactionRevision++;
    try {
      final reactions = await (source as DirectReactionRepository).setReaction(
        conversationId,
        messageId,
        emoji,
        selected,
      );
      _reactionRevision++;
      await _storeReactions(conversationId, [messageId], reactions);
      return reactions;
    } on Exception {
      _reactionRevision++;
      rethrow;
    }
  }

  Future<void> _storeDeletions(String conversationId, List<String> ids) async {
    if (ids.isEmpty) return;
    final snapshot = _snapshot(conversationId);
    if (snapshot != null) {
      await snapshot.pending;
      final pins = snapshot.pins;
      if (pins != null &&
          pins.any(
            (row) => ids.contains(row.id) || ids.contains(row.reply?.id),
          )) {
        snapshot.pinRevision++;
        await _savePins(
          conversationId,
          snapshot,
          withDeletedMessages(pins, ids),
        );
      }
    }
    await _persist(
      () => database.transaction(() async {
        final rows = await cachedMessages(conversationId);
        await _save(conversationId, withDeletedMessages(rows, ids));
        if (rows.isNotEmpty && ids.contains(rows.first.id)) {
          final inbox = await (database.select(
            database.cachedInbox,
          )..where((row) => row.id.equals(conversationId))).getSingleOrNull();
          if (inbox != null) {
            final conversation = DirectConversationMapper.fromJson(
              inbox.payload,
            );
            if (!conversation.activityAt.isAtSameMomentAs(rows.first.sentAt)) {
              return;
            }
            await database
                .into(database.cachedInbox)
                .insertOnConflictUpdate(
                  CachedInboxCompanion.insert(
                    id: conversationId,
                    payload: conversation.copyWith(preview: '').toJson(),
                  ),
                );
          }
        }
      }),
    );
  }

  @override
  Future<DirectMessage> forwardMessage(
    String sourceConversationId,
    String sourceMessageId,
    String targetConversationId,
    String messageId,
  ) async {
    final source = remote;
    if (source is! DirectForwardRepository) {
      throw const ForwardUnavailableException();
    }
    final message = await (source as DirectForwardRepository).forwardMessage(
      sourceConversationId,
      sourceMessageId,
      targetConversationId,
      messageId,
    );
    await _persist(() => _save(targetConversationId, [message], sent: true));
    return message;
  }

  @override
  Future<MessageSearchPage> searchMessages(
    String conversationId,
    String query, {
    int? before,
    bool cachedOnly = false,
  }) async {
    final source = remote;
    if (!cachedOnly && source is DirectMessageSearchRepository) {
      try {
        return await (source as DirectMessageSearchRepository).searchMessages(
          conversationId,
          query,
          before: before,
        );
      } on Exception {
        // A source change restarts paging over the explicitly labeled cache.
        return searchCachedMessages(
          await cachedMessages(conversationId),
          query,
        );
      }
    }
    return searchCachedMessages(
      await cachedMessages(conversationId),
      query,
      before: before,
    );
  }

  @override
  Future<List<DirectMessage>> cachedPins(String conversationId) async {
    final snapshot = _snapshot(conversationId);
    if (snapshot == null) return const [];
    await snapshot.pending;
    if (!identical(snapshot, _snapshot(conversationId))) return const [];
    return snapshot.pins ?? const [];
  }

  Future<void> _savePins(
    String id,
    ConversationSnapshot snapshot,
    List<DirectMessage> rows,
  ) async {
    final pins = rows.where((row) => !row.deleted).toList(growable: false);
    final previous = snapshot.pins ?? const <DirectMessage>[];
    if (previous.length == pins.length &&
        pins.indexed.every((entry) => previous[entry.$1] == entry.$2)) {
      return;
    }
    snapshot.pins = List.unmodifiable(pins);
    await localCache!.saveSnapshot(accountId!, id, snapshot);
  }

  @override
  Future<List<DirectMessage>> pinnedMessages(String conversationId) async {
    final source = remote;
    if (source is! DirectPinRepository) {
      throw const MessagePinUnavailableException();
    }
    final snapshot = _snapshot(conversationId);
    final revision = snapshot?.pinRevision;
    final pins = await (source as DirectPinRepository).pinnedMessages(
      conversationId,
    );
    if (snapshot != null) {
      await snapshot.pending;
      if (revision == snapshot.pinRevision) {
        await _savePins(conversationId, snapshot, pins);
      }
    }
    return pins;
  }

  @override
  Future<void> setMessagePin(
    String conversationId,
    String messageId,
    bool pinned,
  ) async {
    final source = remote;
    if (source is! DirectPinRepository) {
      throw const MessagePinUnavailableException();
    }
    final snapshot = _snapshot(conversationId);
    await (source as DirectPinRepository).setMessagePin(
      conversationId,
      messageId,
      pinned,
    );
    if (snapshot == null) return;
    final revision = ++snapshot.pinRevision;
    await _persist(() async {
      await snapshot.pending;
      final row = pinned
          ? await (database.select(database.cachedMessages)..where(
                  (r) =>
                      r.conversation.equals(conversationId) &
                      r.id.equals(messageId),
                ))
                .getSingleOrNull()
          : null;
      if (revision != snapshot.pinRevision) return;
      await _savePins(conversationId, snapshot, [
        if (row != null) DirectMessageMapper.fromJson(row.payload),
        for (final pin in snapshot.pins ?? const <DirectMessage>[])
          if (pin.id != messageId) pin,
      ]);
    });
  }

  @override
  Future<List<String>> deletedMessageIds(String conversationId) async {
    final source = remote;
    if (source is! DirectDeletionRepository) return [];
    final ids = await (source as DirectDeletionRepository).deletedMessageIds(
      conversationId,
    );
    await _storeDeletions(conversationId, ids);
    return ids;
  }

  @override
  Future<void> deleteMessage(String conversationId, String messageId) async {
    final source = remote;
    if (source is! DirectDeletionRepository) {
      throw const MessageDeletionUnavailableException();
    }
    await (source as DirectDeletionRepository).deleteMessage(
      conversationId,
      messageId,
    );
    await _storeDeletions(conversationId, [messageId]);
  }

  @override
  Stream<void> watchChanges({String? conversationId}) =>
      remote.watchChanges(conversationId: conversationId);
  @override
  Future<List<DirectContact>> contacts(String accountId) async {
    final contacts = await remote.contacts(accountId);
    await _persist(
      () => database.transaction(() async {
        await database.delete(database.cachedContacts).go();
        await database.batch((batch) {
          batch.insertAll(
            database.cachedContacts,
            contacts
                .map(
                  (contact) => CachedContactsCompanion.insert(
                    id: contact.id,
                    payload: contact.toJson(),
                  ),
                )
                .toList(),
          );
        });
      }),
    );
    return contacts;
  }

  @override
  Future<List<DirectContact>> cachedContacts() async =>
      (await database.select(database.cachedContacts).get())
          .map((row) => DirectContactMapper.fromJson(row.payload))
          .toList()
        ..sort((a, b) => a.name.compareTo(b.name));
  @override
  Future<String> openDirect(String peerId) => remote.openDirect(peerId);
  @override
  Future<int> peerReadSequence(String conversationId) async {
    final source = remote;
    return source is DirectReadReceiptRepository
        ? (source as DirectReadReceiptRepository).peerReadSequence(
            conversationId,
          )
        : 0;
  }

  @override
  Future<void> markRead(String conversationId, int sequence) =>
      remote.markRead(conversationId, sequence);
  @override
  Future<void> close() async {
    _closed = true;
    await database.close();
  }
}
