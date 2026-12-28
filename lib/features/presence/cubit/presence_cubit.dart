import 'dart:async';

import 'package:dart_mappable/dart_mappable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tsuishin/features/presence/data/presence_repository.dart';
import 'package:tsuishin/features/presence/logic/presence_age.dart';
import 'package:tsuishin/features/presence/models/presence.dart';

part 'presence_state.dart';
part 'presence_cubit.mapper.dart';

final class PresenceCubit extends Cubit<PresenceState> {
  PresenceCubit(this._repository, this._sessionId)
    : super(const PresenceState());
  final PresenceRepository _repository;
  final String _sessionId;
  Timer? _timer;
  String? _thread;
  bool _active = false;
  int _revision = 0;
  int _sessionRevision = 0;

  Future<void> start() async {
    if (isClosed) return;
    emit(state.copyWith(status: PresenceStatus.loading));
    try {
      final value = await _repository.visibility().timeout(
        const Duration(seconds: 10),
      );
      if (isClosed) return;
      emit(state.copyWith(visibility: value, status: PresenceStatus.success));
      if (_active) await setActive(true);
    } on Exception {
      if (!isClosed) emit(state.copyWith(status: PresenceStatus.error));
    }
  }

  Future<void> setVisibility(PresenceVisibility value) async {
    if (isClosed || state.status == PresenceStatus.loading) return;
    emit(
      state.copyWith(status: PresenceStatus.loading, failedVisibility: null),
    );
    try {
      await _repository
          .setVisibility(value)
          .timeout(const Duration(seconds: 10));
      if (isClosed) return;
      emit(state.copyWith(visibility: value, status: PresenceStatus.success));
      if (_active && value == PresenceVisibility.contacts) await _heartbeat();
    } on Exception {
      if (!isClosed) {
        emit(
          state.copyWith(status: PresenceStatus.error, failedVisibility: value),
        );
      }
    }
  }

  Future<void> retry() {
    final failed = state.failedVisibility;
    return failed == null ? start() : setVisibility(failed);
  }

  Future<void> setActive(bool active) async {
    if (isClosed) return;
    _active = active;
    _timer?.cancel();
    if (!active) {
      _revision++;
      emit(
        state.copyWith(
          snapshot: const PresenceSnapshot(PresenceKind.unavailable),
        ),
      );
      try {
        await _repository
            .updateSession(_sessionId, false, ++_sessionRevision)
            .timeout(const Duration(seconds: 3));
      } on Exception {
        if (!isClosed) emit(state.copyWith(status: PresenceStatus.error));
      }
      return;
    }
    unawaited(_heartbeat());
    _timer = Timer.periodic(const Duration(seconds: 30), (_) {
      if (isClosed) return;
      emit(
        state.copyWith(
          snapshot: currentPresence(state.snapshot, DateTime.now().toUtc()),
        ),
      );
      unawaited(_heartbeat());
    });
  }

  Future<void> watchThread(String? thread) async {
    _thread = thread;
    _revision++;
    if (isClosed) return;
    emit(
      state.copyWith(
        snapshot: const PresenceSnapshot(PresenceKind.unavailable),
      ),
    );
    if (_active && thread != null) await _loadPeer(thread);
  }

  Future<void> _heartbeat() async {
    if (isClosed || !_active) return;
    try {
      if (state.visibility == PresenceVisibility.contacts) {
        await _repository
            .updateSession(_sessionId, true, ++_sessionRevision)
            .timeout(const Duration(seconds: 10));
      }
      final thread = _thread;
      if (thread != null && _active) await _loadPeer(thread);
    } on Exception {
      if (!isClosed) {
        emit(
          state.copyWith(
            status: PresenceStatus.error,
            snapshot: const PresenceSnapshot(PresenceKind.unavailable),
          ),
        );
      }
    }
  }

  Future<void> _loadPeer(String thread) async {
    final revision = ++_revision;
    try {
      final value = await _repository
          .peer(thread)
          .timeout(const Duration(seconds: 10));
      if (!isClosed && _active && revision == _revision) {
        emit(
          state.copyWith(
            snapshot: currentPresence(value, DateTime.now().toUtc()),
          ),
        );
      }
    } on Exception {
      if (!isClosed && revision == _revision) {
        emit(
          state.copyWith(
            snapshot: const PresenceSnapshot(PresenceKind.unavailable),
          ),
        );
      }
    }
  }

  @override
  Future<void> close() async {
    _active = false;
    _revision++;
    _timer?.cancel();
    // Expiry handles a terminated process or an unavailable connection.
    await super.close();
  }
}
