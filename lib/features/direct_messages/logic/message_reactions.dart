import 'package:emojis/emoji.dart';
import 'package:tsuishin/features/direct_messages/models/direct_message.dart';

const supportedMessageReactions = ['😂', '👍', '❤️', '😍', '😁', '🫡', '🙏'];
final _reactionCatalog = Emoji.all().map((emoji) => emoji.char).toSet();

bool nextReactionSelection(DirectMessage message, String emoji) => !message
    .reactions
    .any((reaction) => reaction.emoji == emoji && reaction.selected);

List<DirectMessage> withMessageReactions(
  List<DirectMessage> messages,
  List<MessageReaction> reactions, {
  List<String>? messageIds,
  List<String> preserveIds = const [],
}) => List.unmodifiable(
  messages.map(
    (message) =>
        message.deleted ||
            preserveIds.contains(message.id) ||
            (messageIds != null && !messageIds.contains(message.id))
        ? message
        : message.copyWith(
            reactions: List.unmodifiable(
              reactions.where((reaction) => reaction.messageId == message.id),
            ),
          ),
  ),
);

List<String> pendingReactionIds(List<String> pending, String messageId) =>
    List.unmodifiable(pending.where((id) => id != messageId));

bool isSupportedMessageReaction(String emoji) =>
    _reactionCatalog.contains(emoji);

List<MessageReaction> optimisticReaction(
  List<MessageReaction> existing,
  String messageId,
  String emoji,
  bool selected,
) {
  final result = <MessageReaction>[];
  for (final item in existing) {
    final removeMine = item.selected && (selected || item.emoji == emoji);
    final count = item.count - (removeMine ? 1 : 0);
    if (count > 0) {
      result.add(
        MessageReaction(
          messageId,
          item.emoji,
          count,
          item.selected && !removeMine,
        ),
      );
    }
  }
  if (selected) {
    final index = result.indexWhere((item) => item.emoji == emoji);
    if (index < 0) {
      result.add(MessageReaction(messageId, emoji, 1, true));
    } else {
      final item = result[index];
      result[index] = MessageReaction(messageId, emoji, item.count + 1, true);
    }
  }
  return result;
}
