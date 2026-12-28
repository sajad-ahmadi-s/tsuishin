import 'package:dart_mappable/dart_mappable.dart';
import 'package:tsuishin/features/direct_messages/models/direct_message.dart';

part 'chat_preferences.mapper.dart';

enum ChatAction { pin, archive, mute, unread }

@MappableClass()
final class ChatPreferences with ChatPreferencesMappable {
  const ChatPreferences({
    this.folder = "",
    this.draft = '',
    this.reply,
    this.pinned = false,
    this.archived = false,
    this.muted = false,
    this.markedUnread = false,
  });

  final String folder;
  final String draft;
  final MessageReply? reply;
  final bool pinned;
  final bool archived;
  final bool muted;
  final bool markedUnread;

  bool get hasDraft => draft.trim().isNotEmpty || reply != null;

  ChatPreferences toggle(ChatAction action) => switch (action) {
    ChatAction.pin => copyWith(pinned: !pinned),
    ChatAction.archive => copyWith(archived: !archived),
    ChatAction.mute => copyWith(muted: !muted),
    ChatAction.unread => copyWith(markedUnread: !markedUnread),
  };
}
