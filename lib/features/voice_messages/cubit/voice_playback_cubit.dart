import 'package:tsuishin/features/voice_messages/logic/voice_progress.dart';

import 'dart:async';

import 'package:dart_mappable/dart_mappable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tsuishin/features/direct_messages/models/direct_message.dart';
import 'package:tsuishin/features/voice_messages/data/voice_playback_repository.dart';

part 'voice_playback_state.dart';
part 'voice_playback_cubit.mapper.dart';

final class VoicePlaybackCubit extends Cubit<VoicePlaybackState> {
  VoicePlaybackCubit(this._repository) : super(const VoicePlaybackState()) {
    _subscription = _repository.progress.listen(_progress);
  }
  final VoicePlaybackRepository _repository;
  late final StreamSubscription<VoicePlaybackProgress> _subscription;

  void _progress(VoicePlaybackProgress progress) {
    if (isClosed || state.status == VoicePlaybackStatus.loading) return;
    if (progress.failed) {
      emit(state.copyWith(status: VoicePlaybackStatus.error));
      return;
    }
    emit(
      state.copyWith(
        positionMs: progress.completed ? 0 : progress.position.inMilliseconds,
        durationMs: progress.duration.inMilliseconds,
        status: progress.completed || !progress.playing
            ? VoicePlaybackStatus.paused
            : VoicePlaybackStatus.playing,
      ),
    );
  }

  Future<void> toggle(String messageId, DirectAttachment attachment) async {
    if (isClosed || state.status == VoicePlaybackStatus.loading) return;
    try {
      if (state.messageId == messageId &&
          state.status == VoicePlaybackStatus.playing) {
        emit(state.copyWith(status: VoicePlaybackStatus.paused));
        await _repository.pause();
        return;
      }
      if (state.messageId != messageId ||
          state.status == VoicePlaybackStatus.error) {
        emit(
          VoicePlaybackState(
            messageId: messageId,
            speed: state.speed,
            status: VoicePlaybackStatus.loading,
          ),
        );
        await _repository.load(attachment);
        if (isClosed) return;
        await _repository.speed(state.speed);
        if (!isClosed) unawaited(_readPeaks(messageId));
        if (isClosed) return;
        emit(state.copyWith(status: VoicePlaybackStatus.playing));
      } else {
        emit(state.copyWith(status: VoicePlaybackStatus.playing));
      }
      await _repository.play();
    } on Exception {
      if (!isClosed) emit(state.copyWith(status: VoicePlaybackStatus.error));
    }
  }

  Future<void> _readPeaks(String id) async {
    try {
      final values = await _repository.peaks();
      if (!isClosed && state.messageId == id) {
        emit(state.copyWith(peaks: values));
      }
    } on Exception catch (error, stack) {
      // Decoding is optional. Keep seeking and playback available.
      if (!isClosed) addError(error, stack);
    }
  }

  Future<void> seek(double fraction) async {
    final position = voicePosition(state.durationMs, fraction);
    try {
      await _repository.seek(position);
    } on Exception {
      if (!isClosed) emit(state.copyWith(status: VoicePlaybackStatus.error));
    }
  }

  Future<void> cycleSpeed() async {
    final next = nextVoiceSpeed(state.speed);
    try {
      await _repository.speed(next);
      if (!isClosed) emit(state.copyWith(speed: next));
    } on Exception {
      if (!isClosed) emit(state.copyWith(status: VoicePlaybackStatus.error));
    }
  }

  Future<void> pause() async {
    if (state.status != VoicePlaybackStatus.playing) return;
    emit(state.copyWith(status: VoicePlaybackStatus.paused));
    try {
      await _repository.pause();
    } on Exception {
      if (!isClosed) emit(state.copyWith(status: VoicePlaybackStatus.error));
    }
  }

  @override
  Future<void> close() async {
    await super.close();
    await _subscription.cancel();
    await _repository.close();
  }
}
