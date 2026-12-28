import 'package:dart_mappable/dart_mappable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tsuishin/features/direct_messages/data/direct_message_repository.dart';
import 'package:tsuishin/features/direct_messages/logic/message_search.dart';
import 'package:tsuishin/features/direct_messages/models/direct_message.dart';
import 'package:tsuishin/features/direct_messages/models/message_search_page.dart';

part 'message_search_state.dart';
part 'message_search_cubit.mapper.dart';

final class MessageSearchCubit extends Cubit<MessageSearchState> {
  MessageSearchCubit(this._repository, this._conversationId)
    : super(const MessageSearchState());
  final DirectMessageRepository _repository;
  final String _conversationId;

  void updateQuery(String input) {
    if (isClosed) return;
    emit(
      MessageSearchState(
        query: normalizeMessageSearch(input),
        revision: state.revision + 1,
      ),
    );
  }

  Future<void> search(String input) async {
    if (isClosed) return;
    final query = normalizeMessageSearch(input);
    final revision = state.revision + 1;
    if (query.isEmpty) {
      updateQuery(input);
      return;
    }
    if (!validMessageSearch(query)) {
      emit(
        MessageSearchState(
          query: query,
          revision: revision,
          status: MessageSearchStatus.error,
          failure: MessageSearchFailure.queryTooLong,
        ),
      );
      return;
    }
    emit(
      MessageSearchState(
        query: query,
        revision: revision,
        status: MessageSearchStatus.loading,
      ),
    );
    final repository = _repository;
    try {
      if (repository is! DirectMessageSearchRepository) {
        throw const MessageSearchUnavailableException();
      }
      final page = await (repository as DirectMessageSearchRepository)
          .searchMessages(_conversationId, query);
      if (isClosed || state.revision != revision) return;
      emit(
        state.copyWith(
          status: MessageSearchStatus.success,
          results: page.messages,
          hasMore: page.hasMore,
          source: page.source,
        ),
      );
    } on Exception {
      if (!isClosed && state.revision == revision) {
        emit(
          state.copyWith(
            status: MessageSearchStatus.error,
            failure: MessageSearchFailure.unavailable,
          ),
        );
      }
    }
  }

  Future<void> loadMore() async {
    if (isClosed ||
        state.loadingMore ||
        !state.hasMore ||
        state.results.isEmpty) {
      return;
    }
    final repository = _repository;
    if (repository is! DirectMessageSearchRepository) return;
    final revision = state.revision;
    final before = state.results.last.sequence;
    emit(state.copyWith(loadingMore: true, failure: null));
    try {
      final page = await (repository as DirectMessageSearchRepository)
          .searchMessages(
            _conversationId,
            state.query,
            before: before,
            cachedOnly: state.source == MessageSearchSource.cache,
          );
      if (isClosed || state.revision != revision) return;
      emit(
        state.copyWith(
          results: state.source == page.source
              ? mergeSearchResults(state.results, page.messages)
              : page.messages,
          source: page.source,
          hasMore: page.hasMore,
          loadingMore: false,
        ),
      );
    } on Exception {
      if (!isClosed && state.revision == revision) {
        emit(
          state.copyWith(
            loadingMore: false,
            failure: MessageSearchFailure.unavailable,
          ),
        );
      }
    }
  }
}
