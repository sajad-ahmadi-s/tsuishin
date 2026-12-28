import 'package:tsuishin/features/direct_messages/logic/chat_tools.dart';
import 'package:tsuishin/features/direct_messages/data/chat_tools.dart';
import 'package:tsuishin/features/direct_messages/logic/message_search.dart';
import 'package:tsuishin/features/direct_messages/models/message_search_page.dart';
import 'package:tsuishin/features/direct_messages/logic/message_deletion.dart';
import 'package:tsuishin/features/direct_messages/logic/message_reactions.dart';
import 'package:tsuishin/features/direct_messages/logic/message_reply.dart';

import 'dart:async';

import 'package:tsuishin/features/direct_messages/data/direct_message_repository.dart';
import 'package:tsuishin/features/direct_messages/models/direct_message.dart';

final class DemoDirectMessageRepository
    implements
        ChatTools,
        DirectMessageRepository,
        DirectReplyRepository,
        DirectReactionRepository,
        DirectDeletionRepository,
        DirectPinRepository,
        DirectMessageSearchRepository,
        DirectForwardRepository {
  DemoDirectMessageRepository(this.accountId);

  final String accountId;
  static const _peer = DirectContact('aya', 'Aya Tanaka', null);
  final _notes = <DirectMessage>[];
  bool _saved = false;
  static const _self = 'saved';
  List<DirectMessage> _rows(String id) => id == _self ? _notes : _messages;
  static const _thread = 'demo-thread';
  final _changes = StreamController<void>.broadcast();
  final _messages = [
    DirectMessage(
      'welcome',
      1,
      _peer.id,
      'Hi! Try sending a message in this demo thread.',
      DateTime.now(),
    ),
  ];
  int get _nextSequence => _messages.length + _notes.length + 1;
  @override
  Future<String> openSaved() async {
    _saved = true;
    _changes.add(null);
    return _self;
  }

  @override
  Stream<Set<String>> typingChats() => const Stream.empty();
  @override
  Future<void> typing(String chatId, bool active) async {}
  @override
  Stream<DirectMessage> edits(String chatId) => const Stream.empty();
  @override
  Future<DirectMessage> editText(String chatId, String id, String body) async {
    final rows = _rows(chatId);
    final index = rows.indexWhere(
      (row) => row.id == id && editable(row, accountId),
    );
    if (index < 0 || body.trim().isEmpty || body.runes.length > 4000) {
      throw const DirectMessageConflictException();
    }
    final result = rows[index].copyWith(
      body: body.trim(),
      editedAt: DateTime.now(),
    );
    rows[index] = result;
    _changes.add(null);
    return result;
  }

  @override
  Future<List<ChatHit>> searchAll(ChatQuery query, {int? before}) async {
    final hits = <ChatHit>[
      for (final id in [_thread, _self])
        for (final row in _rows(id))
          if ((before == null || row.sequence < before) &&
              (query.author == null || query.author == row.senderId) &&
              matchesChatQuery(row, query))
            (chatId: id, message: row),
    ];
    hits.sort((a, b) => b.message.sequence.compareTo(a.message.sequence));
    return hits.take(31).toList();
  }

  int _read = 0;
  final _forwardSources = <String, String>{};

  @override
  Stream<void> watchChanges({String? conversationId}) => _changes.stream;

  @override
  Future<List<DirectContact>> contacts(String accountId) async => [_peer];

  @override
  Future<List<DirectConversation>> inbox() async => [
    if (_saved)
      DirectConversation(
        _self,
        DirectContact(accountId, 'Saved Messages', null),
        _notes.lastOrNull?.body,
        _notes.lastOrNull?.sentAt ?? DateTime.now(),
        0,
      ),
    DirectConversation(
      _thread,
      _peer,
      _messages.last.body,
      _messages.last.sentAt,
      _read == 0 ? 1 : 0,
    ),
  ];

  @override
  Future<String> openDirect(String peerId) async => _thread;

  @override
  Future<List<DirectMessage>> messages(
    String conversationId, {
    int? before,
    int? after,
  }) async {
    final matches = _rows(conversationId)
        .where(
          (message) =>
              (before == null || message.sequence < before) &&
              (after == null || message.sequence > after),
        )
        .toList();
    return (after == null ? matches.reversed : matches).take(30).toList();
  }

  @override
  Future<DirectMessage> send(
    String conversationId,
    String messageId,
    String body,
  ) async {
    for (final message in _rows(conversationId)) {
      if (message.id == messageId) {
        if (message.body != body || message.reply != null) {
          throw const DirectMessageConflictException();
        }
        return message;
      }
    }
    final message = DirectMessage(
      messageId,
      _nextSequence,
      accountId,
      body,
      DateTime.now(),
    );
    _rows(conversationId).add(message);
    _changes.add(null);
    return message;
  }

  @override
  Future<DirectMessage> sendReply(
    String conversationId,
    String messageId,
    String body,
    MessageReply reply,
  ) async {
    final existing = _rows(conversationId)
        .where((message) => message.id == messageId)
        .firstOrNull;
    if (existing != null) {
      if (existing.body != body || existing.reply?.id != reply.id) {
        throw const DirectMessageConflictException();
      }
      return existing;
    }
    final target = _rows(conversationId)
        .where((message) => message.id == reply.id)
        .firstOrNull;
    if (target == null || target.deleted) {
      throw const ReplyUnavailableException();
    }
    final message = DirectMessage(
      messageId,
      _nextSequence,
      accountId,
      body,
      DateTime.now(),
      reply: replyFromMessage(target),
    );
    _rows(conversationId).add(message);
    _changes.add(null);
    return message;
  }

  @override
  Future<List<MessageReaction>> reactions(
    String conversationId,
    List<String> messageIds,
  ) async =>
      _rows(conversationId)
          .where((message) => messageIds.contains(message.id))
          .expand((message) => message.reactions)
          .toList();

  @override
  Future<List<MessageReaction>> setReaction(
    String conversationId,
    String messageId,
    String emoji,
    bool selected,
  ) async {
    if (!isSupportedMessageReaction(emoji)) {
      throw const ReactionUnavailableException();
    }
    final index = _rows(conversationId)
        .indexWhere((message) => message.id == messageId);
    if (index < 0 || _rows(conversationId)[index].deleted) {
      throw const ReactionUnavailableException();
    }
    final updated = _rows(conversationId)[index].reactions
        .where(
          (reaction) =>
              reaction.emoji != emoji && (!selected || !reaction.selected),
        )
        .toList();
    if (selected) updated.add(MessageReaction(messageId, emoji, 1, true));
    _rows(conversationId)[index] = _rows(
      conversationId,
    )[index].copyWith(reactions: updated);
    _changes.add(null);
    return updated;
  }

  @override
  Future<DirectMessage> forwardMessage(
    String sourceConversationId,
    String sourceMessageId,
    String targetConversationId,
    String messageId,
  ) async {
    if (!{
      _thread,
      _self,
    }.containsAll([sourceConversationId, targetConversationId])) {
      throw const ForwardUnavailableException();
    }
    final prior = _rows(targetConversationId)
        .where((message) => message.id == messageId)
        .firstOrNull;
    if (prior != null) {
      if (_forwardSources[messageId] != sourceMessageId ||
          prior.senderId != accountId) {
        throw const DirectMessageConflictException();
      }
      return prior;
    }
    final source = _rows(sourceConversationId)
        .where((message) => message.id == sourceMessageId && !message.deleted)
        .firstOrNull;
    if (source == null) throw const ForwardUnavailableException();
    final message = DirectMessage(
      messageId,
      _nextSequence,
      accountId,
      source.body,
      DateTime.now(),
      attachment: source.attachment,
      forwardedFrom:
          source.forwardedFrom ??
          (source.senderId == accountId ? 'Demo user' : _peer.name),
    );
    _rows(targetConversationId).add(message);
    _forwardSources[messageId] = sourceMessageId;
    _changes.add(null);
    return message;
  }

  @override
  Future<MessageSearchPage> searchMessages(
    String conversationId,
    String query, {
    int? before,
    bool cachedOnly = false,
  }) async {
    if (conversationId != _thread && conversationId != _self) {
      throw const MessageSearchUnavailableException();
    }
    return searchCachedMessages(
      _rows(conversationId),
      query,
      before: before,
      source: MessageSearchSource.remote,
    );
  }

  final _pinnedIds = <String>[];

  @override
  Future<List<DirectMessage>> pinnedMessages(String conversationId) async =>
      conversationId == _thread || conversationId == _self
      ? [
          for (final id in _pinnedIds)
            ..._rows(conversationId)
                .where((message) => message.id == id && !message.deleted),
        ]
      : [];

  @override
  Future<void> setMessagePin(
    String conversationId,
    String messageId,
    bool pinned,
  ) async {
    if (conversationId != _thread && conversationId != _self ||
        !_rows(conversationId)
            .any((message) => message.id == messageId && !message.deleted)) {
      throw const MessagePinUnavailableException();
    }
    if (pinned && !_pinnedIds.contains(messageId)) {
      _pinnedIds.insert(0, messageId);
    }
    if (!pinned) _pinnedIds.remove(messageId);
    _changes.add(null);
  }

  @override
  Future<List<String>> deletedMessageIds(String conversationId) async =>
      _rows(conversationId)
          .where((message) => message.deleted)
          .map((message) => message.id)
          .toList();

  @override
  Future<void> deleteMessage(String conversationId, String messageId) async {
    final message = _rows(conversationId)
        .where((message) => message.id == messageId)
        .firstOrNull;
    if (conversationId != _thread && conversationId != _self ||
        message == null ||
        message.senderId != accountId) {
      throw const MessageDeletionUnavailableException();
    }
    final updated = withDeletedMessages(_rows(conversationId), [messageId]);
    _rows(conversationId)
      ..clear()
      ..addAll(updated);
    _changes.add(null);
  }

  @override
  Future<void> markRead(String conversationId, int sequence) async {
    if (conversationId == _self) return;
    if (sequence <= _read) return;
    _read = sequence;
    _changes.add(null);
  }
}
