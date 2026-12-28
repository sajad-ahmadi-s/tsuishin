part of 'message_search_cubit.dart';

enum MessageSearchStatus { initial, loading, success, error }

enum MessageSearchFailure { unavailable, queryTooLong }

@MappableClass()
final class MessageSearchState with MessageSearchStateMappable {
  const MessageSearchState({
    this.status = MessageSearchStatus.initial,
    this.query = '',
    this.results = const [],
    this.source = MessageSearchSource.remote,
    this.hasMore = false,
    this.loadingMore = false,
    this.failure,
    this.revision = 0,
  });
  final MessageSearchStatus status;
  final String query;
  final List<DirectMessage> results;
  final MessageSearchSource source;
  final bool hasMore;
  final bool loadingMore;
  final MessageSearchFailure? failure;
  final int revision;
}
