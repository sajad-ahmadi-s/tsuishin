import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tsuishin/features/attachments/models/picked_attachment.dart';
import 'package:tsuishin/features/voice_messages/cubit/voice_recording_cubit.dart';
import 'package:tsuishin/l10n/app_localizations.dart';
import 'package:tsuishin/features/voice_messages/widgets/voice_message.dart';
import 'package:ui_kit/ui_kit.dart';

final class VoiceRecordingComposer extends StatelessWidget {
  const VoiceRecordingComposer({
    super.key,
    required this.child,
    required this.onSend,
  });
  final Widget child;
  final ValueChanged<PickedAttachment> onSend;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<VoiceRecordingCubit?>();
    if (cubit == null) return child;
    final strings = AppLocalizations.of(context)!;
    return BlocBuilder<VoiceRecordingCubit, VoiceRecordingState>(
      builder: (context, state) => switch (state.status) {
        VoiceRecordingStatus.initial => child,
        VoiceRecordingStatus.denied || VoiceRecordingStatus.error => Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            UiInlineMessage(
              title: state.status == VoiceRecordingStatus.denied
                  ? strings.voicePermissionDenied
                  : strings.voiceRecordingFailed,
              tone: UiFeedbackTone.danger,
              child: UiAction.quiet(
                label: strings.dismissVoiceError,
                onPressed: cubit.dismissError,
              ),
            ),
            child,
          ],
        ),
        VoiceRecordingStatus.requesting || VoiceRecordingStatus.finishing =>
          UiText.caption(strings.recordingVoice),
        VoiceRecordingStatus.recording => Row(
          children: [
            Expanded(
              child: VoiceMessage(
                mode: VoiceMode.recording,
                actionLabel: strings.sendMessage,
                durationLabel: _duration(state.seconds),
                onPressed: () async {
                  final file = await cubit.finish();
                  if (file != null && context.mounted) onSend(file);
                },
              ),
            ),
            UiIconButton(
              icon: UiIconKind.trash,
              tooltip: strings.attachmentCancel,
              onPressed: cubit.cancel,
            ),
          ],
        ),
      },
    );
  }

  String _duration(int seconds) =>
      '${seconds ~/ 60}:${(seconds % 60).toString().padLeft(2, '0')}';
}
