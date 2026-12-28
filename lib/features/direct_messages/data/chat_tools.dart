import 'package:tsuishin/features/direct_messages/models/direct_message.dart';

enum SearchKind { all, media, files, links }

typedef ChatHit = ({String chatId, DirectMessage message});
typedef ChatQuery = ({
  String term,
  SearchKind kind,
  String? author,
  DateTime? day,
});

abstract interface class ChatTools {
  Future<String> openSaved();
  Future<DirectMessage> editText(String chatId, String id, String body);
  Stream<DirectMessage> edits(String chatId);
  Future<List<ChatHit>> searchAll(ChatQuery query, {int? before});
  Stream<Set<String>> typingChats();
  Future<void> typing(String chatId, bool active);
}
