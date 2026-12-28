import 'package:tsuishin/features/direct_messages/models/message_search_page.dart';
import 'package:tsuishin/features/direct_messages/models/direct_message.dart';

abstract interface class ConversationCacheInvalidation {
  Future<void> forgetConversation(String id);
}

abstract interface class DirectMessageRepository {
  Stream<void> watchChanges({String? conversationId});
  Future<List<DirectContact>> contacts(String accountId);
  Future<List<DirectConversation>> inbox();
  Future<String> openDirect(String peerId);
  Future<List<DirectMessage>> messages(
    String conversationId, {
    int? before,
    int? after,
  });
  Future<DirectMessage> send(
    String conversationId,
    String messageId,
    String body,
  );
  Future<void> markRead(String conversationId, int sequence);
}

typedef DirectMessageRepositoryFactory = DirectMessageRepository Function(
  String accountId,
);

abstract interface class DirectReadReceiptRepository {
  Future<int> peerReadSequence(String conversationId);
}

abstract interface class DirectReplyRepository {
  Future<DirectMessage> sendReply(
    String conversationId,
    String messageId,
    String body,
    MessageReply reply,
  );
}

class ReplyUnavailableException implements Exception {
  const ReplyUnavailableException();
}

class DirectMessageConflictException implements Exception {
  const DirectMessageConflictException();
}

abstract interface class DirectReactionRepository {
  Future<List<MessageReaction>> reactions(
    String conversationId,
    List<String> messageIds,
  );
  Future<List<MessageReaction>> setReaction(
    String conversationId,
    String messageId,
    String emoji,
    bool selected,
  );
}

class ReactionUnavailableException implements Exception {
  const ReactionUnavailableException();
}

abstract interface class DirectDeletionRepository {
  Future<List<String>> deletedMessageIds(String conversationId);
  Future<void> deleteMessage(String conversationId, String messageId);
}

class MessageDeletionUnavailableException implements Exception {
  const MessageDeletionUnavailableException();
}

abstract interface class DirectMessageSearchRepository {
  Future<MessageSearchPage> searchMessages(
    String conversationId,
    String query, {
    int? before,
    bool cachedOnly = false,
  });
}

class MessageSearchUnavailableException implements Exception {
  const MessageSearchUnavailableException();
}

abstract interface class DirectForwardRepository {
  Future<DirectMessage> forwardMessage(
    String sourceConversationId,
    String sourceMessageId,
    String targetConversationId,
    String messageId,
  );
}

class ForwardUnavailableException implements Exception {
  const ForwardUnavailableException();
}

abstract interface class DirectPinRepository {
  Future<List<DirectMessage>> pinnedMessages(String conversationId);
  Future<void> setMessagePin(
    String conversationId,
    String messageId,
    bool pinned,
  );
}

class MessagePinUnavailableException implements Exception {
  const MessagePinUnavailableException();
}
