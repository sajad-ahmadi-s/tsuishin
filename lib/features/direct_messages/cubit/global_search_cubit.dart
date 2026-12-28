import 'package:dart_mappable/dart_mappable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tsuishin/features/direct_messages/data/chat_tools.dart';
import 'package:tsuishin/features/direct_messages/models/direct_message.dart';

part 'global_search_state.dart';
part 'global_search_cubit.mapper.dart';

final class GlobalSearchCubit extends Cubit<GlobalSearchState> {
  GlobalSearchCubit(this._source) : super(const GlobalSearchState());
  final ChatTools _source;

  Future<void> search(ChatQuery query, {bool append = false}) async {
    final previous = state;
    if (append &&
        (!previous.more || previous.status == GlobalSearchStatus.loading)) {
      return;
    }
    emit(
      GlobalSearchState(
        term: query.term,
        kind: query.kind,
        author: query.author,
        day: query.day,
        rows: append ? previous.rows : const [],
        chats: append ? previous.chats : const {},
        more: append,
        status: GlobalSearchStatus.loading,
      ),
    );
    final request = state;
    try {
      final hits = await _source.searchAll(
        query,
        before: append ? previous.rows.last.sequence : null,
      );
      if (isClosed || !identical(state, request)) return;
      emit(
        request.copyWith(
          status: GlobalSearchStatus.success,
          rows: List.unmodifiable([
            ...request.rows,
            for (final hit in hits.take(30)) hit.message,
          ]),
          chats: Map.unmodifiable({
            ...request.chats,
            for (final hit in hits.take(30)) hit.message.id: hit.chatId,
          }),
          more: hits.length > 30,
        ),
      );
    } on Exception {
      if (!isClosed && identical(state, request)) {
        emit(request.copyWith(status: GlobalSearchStatus.error));
      }
    }
  }
}
