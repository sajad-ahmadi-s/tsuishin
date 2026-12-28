import 'package:tsuishin/features/direct_messages/models/direct_message.dart';

import 'message_deletion.dart';

List<DirectMessage> mergeMessages(
  List<DirectMessage> existing,
  Iterable<DirectMessage> incoming, {
  Iterable<String> deletedIds = const [],
}) {
  final byId = {for (final message in existing) message.id: message};
  for (final message in incoming) {
    final previous = byId[message.id];
    byId[message.id] = previous != null
        ? message.copyWith(reactions: previous.reactions)
        : message;
  }
  return withDeletedMessages(
    byId.values.toList()..sort((a, b) => b.sequence.compareTo(a.sequence)),
    {
      ...deletedIds,
      ...knownDeletedMessageIds(existing),
      ...knownDeletedMessageIds(incoming),
    },
  );
}

List<DirectContact> filterContacts(List<DirectContact> contacts, String query) {
  final term = query.trim().toLowerCase();
  return contacts
      .where((contact) => contact.name.toLowerCase().contains(term))
      .toList();
}

List<DirectContact> orderPickerContacts(
  List<DirectContact> contacts,
  List<DirectConversation> conversations, {
  required bool recent,
}) {
  final activity = {
    for (final conversation in conversations)
      if (!conversation.isGroup)
        conversation.contact.id: conversation.activityAt,
  };
  return [...contacts]..sort((a, b) {
    if (recent) {
      final first = activity[a.id];
      final second = activity[b.id];
      if (first != null && second != null) {
        final order = second.compareTo(first);
        if (order != 0) return order;
      } else if (first != null) {
        return -1;
      } else if (second != null) {
        return 1;
      }
    }
    final order = a.name.toLowerCase().compareTo(b.name.toLowerCase());
    return order == 0 ? a.id.compareTo(b.id) : order;
  });
}
