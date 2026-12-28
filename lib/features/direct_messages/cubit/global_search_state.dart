part of 'global_search_cubit.dart';

enum GlobalSearchStatus { initial, loading, success, error }

@MappableClass()
final class GlobalSearchState with GlobalSearchStateMappable {
  const GlobalSearchState({
    this.term = '',
    this.kind = SearchKind.all,
    this.author,
    this.day,
    this.rows = const [],
    this.chats = const {},
    this.more = false,
    this.status = GlobalSearchStatus.initial,
  });
  final String term;
  final SearchKind kind;
  final String? author;
  final DateTime? day;
  final List<DirectMessage> rows;
  final Map<String, String> chats;
  final bool more;
  final GlobalSearchStatus status;
  ChatQuery get query => (term: term, kind: kind, author: author, day: day);
}
