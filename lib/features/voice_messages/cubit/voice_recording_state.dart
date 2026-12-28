part of 'voice_recording_cubit.dart';

enum VoiceRecordingStatus {
  initial,
  requesting,
  recording,
  finishing,
  denied,
  error,
}

@MappableClass()
final class VoiceRecordingState with VoiceRecordingStateMappable {
  const VoiceRecordingState({
    this.status = VoiceRecordingStatus.initial,
    this.seconds = 0,
  });
  final VoiceRecordingStatus status;
  final int seconds;
}
