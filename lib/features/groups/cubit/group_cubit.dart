import 'dart:typed_data';
import 'dart:async';

import 'package:tsuishin/core/storage/local_account_cache.dart'
    show ConversationSnapshotReader;

import 'package:dart_mappable/dart_mappable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tsuishin/features/direct_messages/data/direct_message_repository.dart';
import 'package:tsuishin/features/direct_messages/data/cached_direct_message_repository.dart';
import 'package:tsuishin/features/direct_messages/models/direct_message.dart';
import 'package:tsuishin/features/groups/data/group_repository.dart';
import 'package:tsuishin/features/groups/models/group_details.dart';
import 'package:tsuishin/features/groups/logic/same_group_details.dart';
import 'package:tsuishin/features/groups/logic/group_candidates.dart';
import 'package:tsuishin/features/profile/logic/profile_photo_validation.dart';
import 'package:tsuishin/features/profile/models/profile_photo.dart';

part 'group_state.dart';
part 'group_cubit.mapper.dart';

final class GroupCubit extends Cubit<GroupState> {
  GroupCubit(this._groups, this._messages, this._accountId, {this.groupId})
    : super(const GroupState());

  final GroupRepository _groups;
  final DirectMessageRepository _messages;
  final String _accountId;
  final String? groupId;
  StreamSubscription<void>? _subscription;

  void watchThread() {
    final id = groupId;
    if (id == null || _subscription != null) return;
    unawaited(load(includeContacts: false));
    final groups = _groups;
    final updates = groups is GroupDetailsUpdates
        ? (groups as GroupDetailsUpdates).watchGroupDetails(id)
        : _messages.watchChanges(conversationId: id);
    _subscription = updates.listen(
      (_) => load(includeContacts: false),
      onError: (Object error) {
        if (!isClosed && state.failure != GroupFailure.accessDenied) {
          emit(
            state.copyWith(
              status: GroupStatus.error,
              failure: GroupFailure.unavailable,
            ),
          );
        }
      },
    );
  }

  Future<void> load({bool includeContacts = true}) async {
    if (isClosed || state.busy) return;
    final id = groupId;
    if (state.failure != GroupFailure.accessDenied) {
      if (id != null &&
          state.details == null &&
          _groups is ConversationSnapshotReader) {
        final pending = (_groups as ConversationSnapshotReader)
            .restoreConversation(id);
        if (pending != null) {
          emit(state.copyWith(status: GroupStatus.loading, failure: null));
          await pending;
          if (isClosed) return;
        }
      }
      final cached =
          state.details ??
          (id != null && _groups is GroupDetailsCache
              ? (_groups as GroupDetailsCache).cachedGroupDetails(id)
              : null);
      emit(
        state.copyWith(
          details: cached,
          name: state.details == null ? cached?.name ?? state.name : state.name,
          status: cached == null ? GroupStatus.loading : GroupStatus.refreshing,
          failure: null,
        ),
      );
    }
    try {
      if (includeContacts &&
          state.contacts.isEmpty &&
          _messages is DirectContactCache) {
        try {
          final cached = await (_messages as DirectContactCache)
              .cachedContacts();
          if (isClosed) return;
          if (cached.isNotEmpty) {
            emit(
              state.copyWith(
                contacts: cached,
                visibleContacts: groupCandidates(
                  cached,
                  state.details,
                  state.query,
                ),
              ),
            );
          }
        } on Exception {
          if (isClosed) return;
          emit(state.copyWith(failure: GroupFailure.unavailable));
        }
      }
      final details = id == null ? null : await _groups.groupDetails(id);
      if (isClosed) return;
      if (includeContacts &&
          details != null &&
          !sameGroupDetails(state.details, details)) {
        emit(
          state.copyWith(
            status: GroupStatus.refreshing,
            details: details,
            name: state.details == null || state.name == state.details!.name
                ? details.name
                : state.name,
            visibleContacts: groupCandidates(
              state.contacts,
              details,
              state.query,
            ),
          ),
        );
      }
      final contacts = includeContacts
          ? await _messages.contacts(_accountId)
          : state.contacts;
      if (isClosed) return;
      emit(
        state.copyWith(
          status: GroupStatus.success,
          failure: null,
          details: details != null && sameGroupDetails(state.details, details)
              ? state.details
              : details,
          name: state.details != null && state.name != state.details!.name
              ? state.name
              : details?.name ?? state.name,
          contacts: contacts,
          visibleContacts: groupCandidates(contacts, details, state.query),
        ),
      );
    } on GroupAccessDeniedException {
      if (!isClosed) {
        emit(
          state.copyWith(
            status: GroupStatus.error,
            failure: GroupFailure.accessDenied,
            details: null,
            name: '',
            contacts: const [],
            visibleContacts: const [],
            selected: const [],
          ),
        );
      }
      final messages = _messages;
      if (id != null && messages is ConversationCacheInvalidation) {
        await (messages as ConversationCacheInvalidation).forgetConversation(
          id,
        );
      }
    } on Exception {
      if (!isClosed && state.failure != GroupFailure.accessDenied) {
        emit(
          state.copyWith(
            status: GroupStatus.error,
            failure: GroupFailure.unavailable,
          ),
        );
      }
    }
  }

  void rename(String name) => emit(state.copyWith(name: name));

  void searchContacts(String query) => emit(
    state.copyWith(
      query: query,
      visibleContacts: groupCandidates(state.contacts, state.details, query),
    ),
  );

  void clearMemberSelection() => emit(
    state.copyWith(
      selected: const [],
      query: '',
      visibleContacts: groupCandidates(state.contacts, state.details, ''),
    ),
  );

  Future<bool> addSelectedMembers() async {
    final id = groupId;
    if (isClosed || id == null || state.busy || state.selected.isEmpty) {
      return false;
    }
    emit(state.copyWith(status: GroupStatus.loading, failure: null));
    final remaining = state.selected.toList();
    try {
      while (remaining.isNotEmpty) {
        await _groups.manageMember(id, remaining.first, GroupMemberAction.add);
        remaining.removeAt(0);
      }
      if (isClosed) return false;
      emit(state.copyWith(status: GroupStatus.success, selected: const []));
      await load(includeContacts: false);
      return true;
    } on Exception {
      if (!isClosed) {
        emit(
          state.copyWith(
            status: GroupStatus.error,
            failure: GroupFailure.unavailable,
            selected: remaining,
          ),
        );
      }
      return false;
    }
  }

  void toggle(String id) {
    final selected = state.selected.toSet();
    if (!selected.remove(id)) selected.add(id);
    emit(state.copyWith(selected: selected.toList()));
  }

  Future<String?> save() async {
    if (isClosed || state.busy) return null;
    final name = state.name.trim();
    if (name.isEmpty ||
        name.length > 80 ||
        state.selected.length > 99 ||
        (groupId == null && state.selected.isEmpty)) {
      emit(
        state.copyWith(
          status: GroupStatus.error,
          failure: GroupFailure.invalid,
        ),
      );
      return null;
    }
    emit(state.copyWith(status: GroupStatus.loading, failure: null));
    try {
      final id = groupId;
      if (id == null) {
        final photo = state.photo;
        final created =
            state.createdGroupId ??
            await _groups.createGroup(name, state.selected);
        if (photo != null) {
          if (!isClosed) emit(state.copyWith(createdGroupId: created));
          await _groups.updateGroupPhoto(created, photo);
        }
        if (!isClosed) {
          emit(state.copyWith(status: GroupStatus.success, failure: null));
        }
        return created;
      }
      await _groups.updateGroup(id, name, state.selected);
      if (!isClosed) {
        emit(
          state.copyWith(
            status: GroupStatus.success,
            name: name,
            selected: const [],
          ),
        );
        await load(includeContacts: false);
      }
      return id;
    } on Exception {
      if (!isClosed) {
        emit(
          state.copyWith(
            status: GroupStatus.error,
            failure: state.createdGroupId == null
                ? GroupFailure.unavailable
                : GroupFailure.photoUpload,
          ),
        );
      }
      return null;
    }
  }

  Future<bool> manageMember(String target, GroupMemberAction action) async {
    final id = groupId;
    if (isClosed || id == null || state.busy) {
      return false;
    }
    emit(state.copyWith(status: GroupStatus.loading, failure: null));
    try {
      await _groups.manageMember(id, target, action);
      if (isClosed) return false;
      emit(state.copyWith(status: GroupStatus.success, failure: null));
      if (action != GroupMemberAction.leave) await load();
      return true;
    } on Exception {
      if (!isClosed) {
        emit(
          state.copyWith(
            status: GroupStatus.error,
            failure: GroupFailure.unavailable,
          ),
        );
      }
      return false;
    }
  }

  @override
  Future<void> close() async {
    await _subscription?.cancel();
    return super.close();
  }

  Future<void> changePhoto({
    bool remove = false,
    Future<Uint8List?> Function(Uint8List)? adjust,
  }) async {
    final id = groupId;
    if (isClosed || state.busy) return;
    emit(state.copyWith(status: GroupStatus.updatingPhoto, failure: null));
    try {
      final picked = remove ? null : await _groups.pickGroupPhoto();
      final bytes = picked == null || adjust == null
          ? picked
          : await adjust(picked);
      if (!remove && bytes == null) {
        if (!isClosed) {
          emit(state.copyWith(status: GroupStatus.success, failure: null));
        }
        return;
      }
      final photo = bytes == null ? null : validatedProfilePhoto(bytes);
      if (!remove && photo == null) {
        if (!isClosed) {
          emit(
            state.copyWith(
              status: GroupStatus.error,
              failure: GroupFailure.invalid,
            ),
          );
        }
        return;
      }
      if (id == null) {
        if (!isClosed) {
          emit(
            state.copyWith(
              status: GroupStatus.success,
              photo: photo,
              failure: null,
            ),
          );
        }
        return;
      }
      await _groups.updateGroupPhoto(id, photo);
      if (!isClosed) {
        emit(state.copyWith(status: GroupStatus.success, failure: null));
        await load(includeContacts: false);
      }
    } on Exception {
      if (!isClosed) {
        emit(
          state.copyWith(
            status: GroupStatus.error,
            failure: GroupFailure.unavailable,
          ),
        );
      }
    }
  }
}
