import 'package:tsuishin/features/direct_messages/models/direct_message.dart';
import 'package:tsuishin/features/direct_messages/models/message_search_page.dart';

String normalizeMessageSearch(String input) => input.trim();
bool validMessageSearch(String query) =>
    query.isNotEmpty && query.runes.length <= 128;

MessageSearchPage searchCachedMessages(
  Iterable<DirectMessage> messages,
  String query, {
  int? before,
  MessageSearchSource source = MessageSearchSource.cache,
}) {
  final term = normalizeMessageSearch(query).toLowerCase();
  if (!validMessageSearch(term)) {
    return MessageSearchPage(const [], false, source);
  }
  final matches =
      messages
          .where(
            (message) =>
                !message.deleted &&
                (before == null || message.sequence < before) &&
                message.body.toLowerCase().contains(term),
          )
          .toList()
        ..sort((a, b) => b.sequence.compareTo(a.sequence));
  return MessageSearchPage(
    List.unmodifiable(matches.take(30)),
    matches.length > 30,
    source,
  );
}

List<DirectMessage> mergeSearchResults(
  List<DirectMessage> existing,
  List<DirectMessage> incoming,
) {
  final rows = {
    for (final message in existing) message.id: message,
    for (final message in incoming) message.id: message,
  };
  return List.unmodifiable(
    rows.values.toList()..sort((a, b) => b.sequence.compareTo(a.sequence)),
  );
}
