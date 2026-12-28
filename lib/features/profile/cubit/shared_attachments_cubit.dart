import 'package:tsuishin/core/storage/local_account_cache.dart'
    show ConversationSnapshotReader;
import 'package:dart_mappable/dart_mappable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tsuishin/features/profile/models/shared_attachments.dart';

part 'shared_attachments_state.dart';
part 'shared_attachments_cubit.mapper.dart';

final class SharedAttachmentsCubit extends Cubit<SharedAttachmentsState> {
  SharedAttachmentsCubit(this._repository, this._conversationId)
    : super(const SharedAttachmentsState());

  final SharedAttachmentRepository _repository;
  final String _conversationId;
  static const _pageSize = 40;
  int _request = 0;

  List<SharedAttachment>? _cached(
    SharedAttachmentCategory category, {
    int limit = _pageSize,
  }) {
    final repository = _repository;
    if (repository is! SharedAttachmentCache) return null;
    return (repository as SharedAttachmentCache).cachedSharedAttachments(
      _conversationId,
      category,
      limit: limit,
    );
  }

  Future<void>? _restore() {
    final repository = _repository;
    return repository is ConversationSnapshotReader
        ? (repository as ConversationSnapshotReader).restoreConversation(
            _conversationId,
          )
        : null;
  }

  Future<void> start() async {
    if (isClosed) return;
    final request = ++_request;
    if (_restore() case final pending?) {
      emit(
        const SharedAttachmentsState(status: SharedAttachmentsStatus.loading),
      );
      await pending;
      if (isClosed || request != _request) return;
    }
    final cached = _cached(SharedAttachmentCategory.photos);
    emit(
      SharedAttachmentsState(
        status: cached == null
            ? SharedAttachmentsStatus.loading
            : SharedAttachmentsStatus.refreshing,
        items: cached ?? const [],
        hasMusic:
            _cached(SharedAttachmentCategory.music, limit: 1)?.isNotEmpty ??
            false,
      ),
    );
    try {
      final results = await Future.wait([
        _repository.sharedAttachments(
          _conversationId,
          SharedAttachmentCategory.photos,
          offset: 0,
          limit: _pageSize,
        ),
        _repository.sharedAttachments(
          _conversationId,
          SharedAttachmentCategory.music,
          offset: 0,
          limit: 1,
        ),
      ]);
      if (isClosed || request != _request) return;
      emit(
        SharedAttachmentsState(
          status: SharedAttachmentsStatus.success,
          items: List.unmodifiable(results.first),
          hasMusic: results.last.isNotEmpty,
          initialized: true,
          hasMore: results.first.length == _pageSize,
        ),
      );
    } on Exception {
      if (!isClosed && request == _request) {
        emit(state.copyWith(status: SharedAttachmentsStatus.error));
      }
    }
  }

  Future<void> select(SharedAttachmentCategory category) async {
    if (isClosed ||
        (category == state.category &&
            state.status != SharedAttachmentsStatus.error)) {
      return;
    }
    final request = ++_request;
    if (_restore() case final pending?) {
      await pending;
      if (isClosed || request != _request) return;
    }
    final hasMusic = state.hasMusic;
    final cached = _cached(category);
    emit(
      SharedAttachmentsState(
        category: category,
        hasMusic: hasMusic,
        status: cached == null
            ? SharedAttachmentsStatus.loading
            : SharedAttachmentsStatus.refreshing,
        items: cached ?? const [],
      ),
    );
    await _load(category, request, const [], hasMusic);
  }

  Future<void> retry() async {
    if (isClosed) return;
    if (state.status == SharedAttachmentsStatus.error && !state.initialized) {
      if (state.category == SharedAttachmentCategory.photos) {
        await start();
      } else {
        await select(state.category);
      }
      return;
    }
    await loadMore();
  }

  Future<void> loadMore() async {
    if (isClosed ||
        state.status == SharedAttachmentsStatus.loading ||
        state.status == SharedAttachmentsStatus.refreshing ||
        (!state.hasMore && state.status != SharedAttachmentsStatus.error)) {
      return;
    }
    final current = state;
    final request = ++_request;
    emit(current.copyWith(status: SharedAttachmentsStatus.loading));
    await _load(current.category, request, current.items, current.hasMusic);
  }

  Future<void> _load(
    SharedAttachmentCategory category,
    int request,
    List<SharedAttachment> previous,
    bool hasMusic,
  ) async {
    try {
      final rows = await _repository.sharedAttachments(
        _conversationId,
        category,
        offset: previous.length,
        limit: _pageSize,
      );
      if (isClosed || request != _request) return;
      emit(
        SharedAttachmentsState(
          status: SharedAttachmentsStatus.success,
          category: category,
          hasMusic: hasMusic,
          initialized: true,
          items: List.unmodifiable([...previous, ...rows]),
          hasMore: rows.length == _pageSize,
        ),
      );
    } on Exception {
      if (!isClosed && request == _request) {
        emit(state.copyWith(status: SharedAttachmentsStatus.error));
      }
    }
  }
}
