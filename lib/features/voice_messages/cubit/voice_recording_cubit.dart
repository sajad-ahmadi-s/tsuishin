import 'dart:async';

import 'package:dart_mappable/dart_mappable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tsuishin/features/attachments/models/picked_attachment.dart';
import 'package:tsuishin/features/voice_messages/data/voice_recording_repository.dart';

part 'voice_recording_state.dart';
part 'voice_recording_cubit.mapper.dart';

final class VoiceRecordingCubit extends Cubit<VoiceRecordingState> {
  VoiceRecordingCubit(this._repository) : super(const VoiceRecordingState());
  final VoiceRecordingRepository _repository;
  Timer? _timer;
  StreamSubscription<void>? _interruptions;
  Future<void>? _operation;
  bool _closing = false;

  Future<T> _track<T>(Future<T> operation) {
    _operation = operation.then<void>(
      (_) {},
      onError: (Object _, StackTrace _) {},
    );
    return operation;
  }

  Future<void> start() {
    if (_closing ||
        state.status == VoiceRecordingStatus.requesting ||
        state.status == VoiceRecordingStatus.recording ||
        state.status == VoiceRecordingStatus.finishing) {
      return Future.value();
    }
    return _track(_start());
  }

  Future<void> _start() async {
    if (_closing) return;
    if (state.status == VoiceRecordingStatus.requesting ||
        state.status == VoiceRecordingStatus.recording ||
        state.status == VoiceRecordingStatus.finishing) {
      return;
    }
    emit(const VoiceRecordingState(status: VoiceRecordingStatus.requesting));
    try {
      final allowed = await _repository.start();
      if (isClosed || _closing) return;
      if (!allowed) {
        emit(const VoiceRecordingState(status: VoiceRecordingStatus.denied));
        return;
      }
      await _interruptions?.cancel();
      if (_closing) return;
      _interruptions = _repository.interruptions.listen(
        (_) => _interrupt(),
        onError: (Object _) => _interrupt(),
      );
      emit(const VoiceRecordingState(status: VoiceRecordingStatus.recording));
      _timer = Timer.periodic(const Duration(seconds: 1), (_) {
        if (!isClosed &&
            !_closing &&
            state.status == VoiceRecordingStatus.recording) {
          emit(state.copyWith(seconds: state.seconds + 1));
        }
      });
    } on Exception {
      if (!isClosed && !_closing) {
        emit(const VoiceRecordingState(status: VoiceRecordingStatus.error));
      }
    } on StateError {
      if (!isClosed && !_closing) {
        emit(const VoiceRecordingState(status: VoiceRecordingStatus.error));
      }
    }
  }

  Future<void> _interrupt() async {
    if (_closing || state.status != VoiceRecordingStatus.recording) return;
    await cancel();
    if (!isClosed && !_closing) {
      emit(const VoiceRecordingState(status: VoiceRecordingStatus.error));
    }
  }

  Future<PickedAttachment?> finish() {
    if (_closing || state.status != VoiceRecordingStatus.recording) {
      return Future.value();
    }
    return _track(_finish());
  }

  Future<PickedAttachment?> _finish() async {
    if (_closing) return null;
    if (state.status != VoiceRecordingStatus.recording) return null;
    _timer?.cancel();
    emit(const VoiceRecordingState(status: VoiceRecordingStatus.finishing));
    try {
      final file = await _repository.finish();
      if (!isClosed && !_closing) emit(const VoiceRecordingState());
      return file;
    } on Exception {
      if (!isClosed && !_closing) {
        emit(const VoiceRecordingState(status: VoiceRecordingStatus.error));
      }
    } on StateError {
      if (!isClosed && !_closing) {
        emit(const VoiceRecordingState(status: VoiceRecordingStatus.error));
      }
    }
    return null;
  }

  Future<void> cancel() {
    if (_closing || state.status != VoiceRecordingStatus.recording) {
      return Future.value();
    }
    return _track(_cancel());
  }

  Future<void> _cancel() async {
    if (_closing) return;
    if (state.status != VoiceRecordingStatus.recording) return;
    _timer?.cancel();
    emit(const VoiceRecordingState(status: VoiceRecordingStatus.finishing));
    try {
      await _repository.cancel();
      if (!isClosed && !_closing) emit(const VoiceRecordingState());
    } on Exception {
      if (!isClosed && !_closing) {
        emit(const VoiceRecordingState(status: VoiceRecordingStatus.error));
      }
    }
  }

  void dismissError() {
    if (state.status == VoiceRecordingStatus.denied ||
        state.status == VoiceRecordingStatus.error) {
      emit(const VoiceRecordingState());
    }
  }

  @override
  Future<void> close() async {
    _closing = true;
    _timer?.cancel();
    await _interruptions?.cancel();
    await _operation;
    try {
      await _repository.close();
    } finally {
      await super.close();
    }
  }
}
