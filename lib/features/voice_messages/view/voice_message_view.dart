import 'package:tsuishin/app/paper_theme.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tsuishin/features/direct_messages/models/direct_message.dart';
import 'package:tsuishin/features/voice_messages/cubit/voice_playback_cubit.dart';
import 'package:tsuishin/l10n/app_localizations.dart';
import 'package:tsuishin/features/voice_messages/widgets/voice_message.dart';
import 'package:ui_kit/ui_kit.dart';

final class VoiceMessageView extends StatelessWidget {
  const VoiceMessageView({
    super.key,
    required this.messageId,
    required this.attachment,
  });
  final String messageId;
  final DirectAttachment attachment;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    final cubit = context.read<VoicePlaybackCubit>();
    final (
      status,
      duration,
      position,
    ) = context.select<VoicePlaybackCubit, (VoicePlaybackStatus, int, int)>(
      (cubit) => cubit.state.messageId == messageId
          ? (cubit.state.status, cubit.state.durationMs, cubit.state.positionMs)
          : (VoicePlaybackStatus.initial, 0, 0),
    );
    final speed = context.select<VoicePlaybackCubit, double>(
      (c) => c.state.speed,
    );
    final peaks = context.select<VoicePlaybackCubit, List<double>>(
      (c) => c.state.messageId == messageId ? c.state.peaks : const [],
    );
    final ink =
        MessageInk.maybeOf(context)?.foreground ??
        UiTheme.of(context).colors.primary;
    final playing = status == VoicePlaybackStatus.playing;
    return SizedBox(
      width: 220,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          VoiceMessage(
            mode: playing ? VoiceMode.playing : VoiceMode.play,
            actionLabel: playing ? strings.pauseVoice : strings.playVoice,
            durationLabel: _duration(playing ? position : duration),

            onPressed: status == VoicePlaybackStatus.loading
                ? null
                : () => cubit.toggle(messageId, attachment),
          ),
          Row(
            children: [
              Expanded(
                child: UiWaveform(
                  peaks: peaks,
                  color: ink,
                  label: strings.voiceSeek,
                  position: duration > 0
                      ? (position / duration).clamp(0, 1)
                      : 0,
                  onSeek: duration > 0 ? cubit.seek : null,
                ),
              ),
              if (duration > 0)
                UiPressable(
                  semanticLabel: strings.voiceSpeed,
                  onTap: cubit.cycleSpeed,
                  child: SizedBox.square(
                    dimension: 44,
                    child: Center(
                      child: UiText.small(
                        '${speed.toStringAsFixed(speed == 1.5 ? 1 : 0)}×',
                        color: ink,
                      ),
                    ),
                  ),
                ),
            ],
          ),
          if (status == VoicePlaybackStatus.loading)
            const UiSkeleton(width: 120, height: 8),
          if (status == VoicePlaybackStatus.error)
            UiText.caption(strings.voicePlaybackFailed),
        ],
      ),
    );
  }

  String _duration(int milliseconds) {
    final seconds = milliseconds ~/ 1000;
    return '${seconds ~/ 60}:${(seconds % 60).toString().padLeft(2, '0')}';
  }
}
