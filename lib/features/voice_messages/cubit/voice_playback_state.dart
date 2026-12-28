part of 'voice_playback_cubit.dart';

enum VoicePlaybackStatus { initial, loading, playing, paused, error }

@MappableClass()
final class VoicePlaybackState with VoicePlaybackStateMappable {
  const VoicePlaybackState({
    this.speed = 1,
    this.peaks = const [],
    this.messageId,
    this.status = VoicePlaybackStatus.initial,
    this.positionMs = 0,
    this.durationMs = 0,
  });
  final double speed;
  final List<double> peaks;
  final String? messageId;
  final VoicePlaybackStatus status;
  final int positionMs;
  final int durationMs;
}
