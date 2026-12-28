import '../data/device_push.dart';
import '../logic/message_draft.dart';

import 'package:tsuishin/features/direct_messages/data/chat_tools.dart';
import 'package:tsuishin/features/direct_messages/logic/chat_list.dart';
import 'package:tsuishin/features/direct_messages/models/chat_preferences.dart';
import 'package:tsuishin/features/direct_messages/data/cached_direct_message_repository.dart';

import 'dart:async';

import 'package:dart_mappable/dart_mappable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tsuishin/features/direct_messages/data/direct_message_repository.dart';
import 'package:tsuishin/features/direct_messages/models/direct_message.dart';

part 'inbox_state.dart';
part 'inbox_cubit.mapper.dart';

final class InboxCubit extends Cubit<InboxState> {
  InboxCubit(this._repository, this._accountId) : super(const InboxState());

  final DirectMessageRepository _repository;
  final String _accountId;
  StreamSubscription<void>? _subscription;
  bool _refreshing = false;
  bool _refreshQueued = false;

  StreamSubscription<String>? _tokens;
  DevicePush? get _push {
    final repo = _repository;
    return repo is CachedDirectMessageRepository ? repo.push : null;
  }

  bool get supportsPush => _push != null;
  Future<void> _restorePush() async {
    try {
      if (await _push?.enabled() == true && !isClosed) await setPush(true);
    } on Exception {
      if (!isClosed) emit(state.copyWith(pushError: true));
    }
  }

  Future<void> setPush(bool active, {String? token}) async {
    final push = _push;
    if (push == null || isClosed || state.pushBusy) return;
    emit(state.copyWith(pushBusy: true, pushError: false));
    try {
      await push.update(active, mutedIds(state.preferences), token: token);
      if (isClosed) return;
      if (active) {
        _tokens ??= push.refresh.listen(
          (value) => setPush(true, token: value),
          onError: (Object e) {
            if (!isClosed) emit(state.copyWith(pushError: true));
          },
        );
      } else {
        await _tokens?.cancel();
        _tokens = null;
      }
      if (!isClosed) emit(state.copyWith(pushEnabled: active, pushBusy: false));
    } on Exception {
      if (!isClosed) emit(state.copyWith(pushBusy: false, pushError: true));
    }
  }

  void selectFolder(String value) => emit(state.copyWith(folder: value));
  Future<void> moveToFolder(String id, String name) =>
      _save(id, state.settings(id).copyWith(folder: name.trim()));

  StreamSubscription<List<OutgoingText>>? _queue;
  Timer? _retry;
  void startDelivery() {
    final repo = _repository;
    if (repo is! CachedDirectMessageRepository) return;
    _queue ??= repo.queuedTexts().listen(
      (rows) {
        if (isClosed) return;
        final first = state.queued.isEmpty;
        emit(
          state.copyWith(
            queued: List.unmodifiable(rows),
            queueError: rows.isNotEmpty && state.queueError,
          ),
        );
        if (rows.isEmpty) {
          _retry?.cancel();
          _retry = null;
          return;
        }
        _retry ??= Timer.periodic(
          const Duration(seconds: 30),
          (_) => retryDelivery(),
        );
        if (first) unawaited(retryDelivery());
      },
      onError: (Object e) {
        if (!isClosed) emit(state.copyWith(queueError: true));
      },
    );
  }

  Future<void> retryDelivery() async {
    final repo = _repository;
    if (repo is! CachedDirectMessageRepository) return;
    // A revoked chat must not prevent delivery to the other chats.
    final blocked = <String>{};
    for (final item in state.queued) {
      if (blocked.contains(item.chatId)) continue;
      if (isClosed) return;
      try {
        await repo.deliver(item, replay: true);
      } on Exception {
        blocked.add(item.chatId);
        if (!isClosed) emit(state.copyWith(queueError: true));
      }
    }
    if (!isClosed && blocked.isEmpty) await refresh();
  }

  Future<void> discard(String id) async {
    try {
      await (_repository as CachedDirectMessageRepository).discardText(id);
    } on Exception {
      if (!isClosed) emit(state.copyWith(queueError: true));
    }
  }

  void toggleArchive() =>
      emit(state.copyWith(showArchived: !state.showArchived));

  void acknowledgeRead(String id) {
    if (isClosed ||
        !state.conversations.any(
          (chat) => chat.id == id && chat.unreadCount > 0,
        )) {
      return;
    }
    emit(
      state.copyWith(
        conversations: List.unmodifiable([
          for (final chat in state.conversations)
            if (chat.id == id) chat.copyWith(unreadCount: 0) else chat,
        ]),
      ),
    );
  }

  void clearUnreadFlag(String id) {
    if (!isClosed && state.settings(id).markedUnread) {
      unawaited(_save(id, state.settings(id).copyWith(markedUnread: false)));
    }
  }

  Future<void> saveDraft(String id, String draft, MessageReply? reply) =>
      _save(id, state.settings(id).copyWith(draft: draft, reply: reply));

  Future<void> act(DirectConversation chat, ChatAction action) async {
    final id = chat.id;
    if (action != ChatAction.unread || chat.unreadCount == 0) {
      await _save(id, state.settings(id).toggle(action));
      if (action == ChatAction.mute && state.pushEnabled) await setPush(true);
      return;
    }
    emit(state.copyWith(readError: false));
    try {
      final latest = (await _repository.messages(id)).firstOrNull;
      if (isClosed) return;
      if (latest != null) await _repository.markRead(id, latest.sequence);
      clearUnreadFlag(id);
      await refresh();
    } on Exception {
      if (!isClosed) emit(state.copyWith(readError: true));
    }
  }

  Future<void> _save(String id, ChatPreferences next) async {
    if (isClosed || state.settings(id) == next) return;
    emit(
      state.copyWith(
        preferences: Map.unmodifiable({...state.preferences, id: next}),
        preferenceError: false,
      ),
    );
    final repository = _repository;
    if (repository is! CachedDirectMessageRepository) return;
    try {
      await repository.saveChat(id, next);
    } on Exception {
      if (!isClosed) emit(state.copyWith(preferenceError: true));
    }
  }

  void toggleSearch() =>
      emit(state.copyWith(searching: !state.searching, query: ''));

  void search(String query) => emit(state.copyWith(query: query));

  StreamSubscription<Set<String>>? _typing;
  bool get supportsTools => tools != null;
  ChatTools? get tools {
    final repo = _repository;
    if (repo is CachedDirectMessageRepository && repo.remote is! ChatTools) {
      return null;
    }
    return repo is ChatTools ? repo as ChatTools : null;
  }

  Future<void> sendTyping(String id, bool active) async {
    try {
      await tools?.typing(id, active);
    } on Exception {
      if (!isClosed) emit(state.copyWith(typingUnavailable: true));
    }
  }

  Future<DirectConversation?> saved(String name) async {
    final source = tools;
    if (source == null || state.openingContact) return null;
    final contact = DirectContact(_accountId, name, null);
    final existing = state.conversationFor(contact);
    if (existing != null) return existing;
    emit(state.copyWith(openingContact: true, contactError: false));
    try {
      final id = await source.openSaved();
      if (isClosed) return null;
      unawaited(refresh());
      return DirectConversation(id, contact, null, DateTime.now(), 0);
    } on Exception {
      if (!isClosed) emit(state.copyWith(contactError: true));
      return null;
    } finally {
      if (!isClosed) emit(state.copyWith(openingContact: false));
    }
  }

  void start() {
    _typing ??= tools?.typingChats().listen(
      (ids) {
        if (!isClosed) {
          emit(
            state.copyWith(
              typingIds: List.unmodifiable(ids),
              typingUnavailable: false,
            ),
          );
        }
      },
      onError: (Object error) {
        if (!isClosed) {
          emit(state.copyWith(typingIds: const [], typingUnavailable: true));
        }
      },
    );
    unawaited(_restore());
  }

  void _subscribe() {
    _subscription ??= _repository.watchChanges().listen(
      (_) => refresh(),
      onError: (Object error) {
        if (!isClosed) {
          emit(
            state.copyWith(
              status: InboxStatus.error,
              cached: state.conversations.isNotEmpty,
            ),
          );
        }
      },
    );
  }

  Future<void> _restore() async {
    emit(state.copyWith(status: InboxStatus.loading));
    final repository = _repository;
    if (repository is CachedDirectMessageRepository) {
      try {
        final saved = await repository.localChats();
        if (isClosed) return;
        emit(
          state.copyWith(
            preferences: Map.unmodifiable({
              for (final chat in saved) chat.id: chat.settings,
              ...state.preferences,
            }),
          ),
        );
      } on Exception {
        if (isClosed) return;
        emit(state.copyWith(preferenceError: true));
      }
    }
    if (repository is DirectMessageCache) {
      try {
        final rows = await (repository as DirectMessageCache).cachedInbox();
        if (isClosed) return;
        if (rows.isNotEmpty) {
          emit(
            state.copyWith(
              conversations: rows,
              cached: true,
              status: InboxStatus.success,
            ),
          );
        }
      } on Exception {
        if (!isClosed) {
          emit(
            state.copyWith(
              status: InboxStatus.error,
              cached: state.conversations.isNotEmpty,
            ),
          );
        }
      }
    }
    if (isClosed) return;
    if (_queue != null) unawaited(_restorePush());
    _subscribe();
    await refresh();
  }

  Future<void> refresh() async {
    if (isClosed) return;
    if (_refreshing) {
      _refreshQueued = true;
      return;
    }
    _refreshing = true;
    if (state.status == InboxStatus.initial) {
      emit(state.copyWith(status: InboxStatus.loading));
    }
    try {
      do {
        _refreshQueued = false;
        final rows = await _repository.inbox();
        if (!isClosed) {
          emit(
            state.copyWith(
              status:
                  _repository is CachedDirectMessageRepository &&
                      _repository.cacheUnavailable
                  ? InboxStatus.error
                  : InboxStatus.success,
              preferences: retainedPreferences(state.preferences, rows),
              conversations: List.unmodifiable(rows),
              cached: false,
            ),
          );
        }
      } while (_refreshQueued && !isClosed);
    } on Exception {
      if (!isClosed) {
        emit(
          state.copyWith(
            status: InboxStatus.error,
            cached: state.conversations.isNotEmpty,
          ),
        );
      }
    } finally {
      _refreshing = false;
    }
  }

  Future<void> loadContacts() async {
    if (isClosed || state.loadingContacts) return;
    emit(state.copyWith(loadingContacts: true, contactError: false));
    final repository = _repository;
    if (repository is DirectContactCache && state.contacts.isEmpty) {
      try {
        final cached = await (repository as DirectContactCache)
            .cachedContacts();
        if (isClosed) return;
        if (cached.isNotEmpty) emit(state.copyWith(contacts: cached));
      } on Exception {
        if (isClosed) return;
        emit(state.copyWith(contactError: true));
      }
    }
    try {
      final contacts = await _repository.contacts(_accountId);
      if (!isClosed) {
        emit(
          state.copyWith(
            loadingContacts: false,
            contactError: false,
            contacts: List.unmodifiable(contacts),
          ),
        );
      }
    } on Exception {
      if (!isClosed) {
        emit(state.copyWith(loadingContacts: false, contactError: true));
      }
    }
  }

  Future<DirectConversation?> open(DirectContact contact) async {
    if (isClosed || state.openingContact) return null;
    final existing = state.conversationFor(contact);
    if (existing != null) {
      if (state.contactError) emit(state.copyWith(contactError: false));
      return existing;
    }
    emit(state.copyWith(openingContact: true, contactError: false));
    try {
      final id = await _repository.openDirect(contact.id);
      if (isClosed) return null;
      unawaited(refresh());
      return DirectConversation(id, contact, null, DateTime.now(), 0);
    } on Exception {
      if (!isClosed) emit(state.copyWith(contactError: true));
      return null;
    } finally {
      if (!isClosed) emit(state.copyWith(openingContact: false));
    }
  }

  @override
  Future<void> close() async {
    final subscription = _subscription;
    await _tokens?.cancel();
    _retry?.cancel();
    await _queue?.cancel();
    await super.close();
    await subscription?.cancel();
    await _typing?.cancel();
  }
}
