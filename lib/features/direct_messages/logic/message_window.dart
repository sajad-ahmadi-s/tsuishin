import 'package:tsuishin/features/direct_messages/logic/direct_message_order.dart';
import 'package:tsuishin/features/direct_messages/models/direct_message.dart';
import 'package:tsuishin/features/direct_messages/logic/message_deletion.dart';

const messagePageSize = 30;

typedef MessageWindow = ({
  List<DirectMessage> messages,
  bool hasOlder,
  bool hasNewer,
});

MessageWindow? messageWindow(
  MessageReply target,
  List<DirectMessage> older,
  List<DirectMessage> newer, {
  required bool cached,
  required List<String> deletedIds,
}) {
  if (older.isEmpty ||
      older.first.id != target.id ||
      older.first.sequence != target.sequence) {
    return null;
  }
  return (
    messages: mergeMessages(older, newer, deletedIds: deletedIds),
    hasOlder: cached || older.length == messagePageSize,
    hasNewer: cached || newer.length == messagePageSize,
  );
}

/// Pages are already ordered by the server. Avoid sorting or copying every
/// message model again when appending a disjoint page.
List<DirectMessage> extendMessageWindow(
  List<DirectMessage> current,
  List<DirectMessage> page, {
  required bool newer,
  required List<String> deletedIds,
}) {
  if (page.isEmpty) return current;
  if (current.isEmpty ||
      (newer
          ? page.first.sequence <= current.first.sequence
          : page.first.sequence >= current.last.sequence)) {
    return mergeMessages(current, page, deletedIds: deletedIds);
  }
  if (page.any((row) => row.deleted || (row.reply?.deleted ?? false))) {
    return mergeMessages(current, page, deletedIds: deletedIds);
  }
  final rows = withDeletedMessages(page, {
    ...deletedIds,
    ...knownDeletedMessageIds(current),
  });
  return List.unmodifiable(
    newer ? [...rows.reversed, ...current] : [...current, ...rows],
  );
}

/// The inbox counts only incoming, non-deleted messages. A partial history
/// window cannot establish the boundary until it reaches the newest page.
String? firstUnreadId(
  List<DirectMessage> newestFirst,
  String accountId,
  int count, {
  required bool hasNewer,
  int? through,
}) {
  if (hasNewer || count <= 0) return null;
  for (final message in newestFirst) {
    if (message.deleted ||
        message.senderId == accountId ||
        (through != null && message.sequence > through)) {
      continue;
    }
    if (--count == 0) return message.id;
  }
  return null;
}
