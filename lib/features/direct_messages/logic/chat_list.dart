import 'package:tsuishin/features/direct_messages/models/chat_preferences.dart';
import 'package:tsuishin/features/direct_messages/models/direct_message.dart';

Map<String, ChatPreferences> retainedPreferences(
  Map<String, ChatPreferences> saved,
  List<DirectConversation> chats,
) => Map.unmodifiable({for (final chat in chats) chat.id: ?saved[chat.id]});

List<DirectConversation> visibleChats(
  List<DirectConversation> chats,
  Map<String, ChatPreferences> saved, {
  String folder = "",
  required String query,
  required bool archived,
}) {
  final term = query.trim().toLowerCase();
  final pinned = <DirectConversation>[];
  final regular = <DirectConversation>[];
  for (final chat in chats) {
    final settings = saved[chat.id];
    if ((folder.isNotEmpty && settings?.folder != folder) ||
        (settings?.archived ?? false) != archived ||
        !chat.contact.name.toLowerCase().contains(term)) {
      continue;
    }
    (settings?.pinned == true ? pinned : regular).add(chat);
  }
  return [...pinned, ...regular];
}

List<String> mutedIds(Map<String, ChatPreferences> saved) => [
  for (final e in saved.entries)
    if (e.value.muted) e.key,
];
