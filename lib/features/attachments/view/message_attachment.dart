import 'dart:typed_data';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tsuishin/features/attachments/cubit/attachment_preview_cubit.dart';
import 'package:tsuishin/features/attachments/data/attachment_repository.dart';
import 'package:tsuishin/features/attachments/logic/attachment_preview.dart';
import 'package:tsuishin/features/attachments/logic/attachment_size.dart';
import 'package:tsuishin/features/attachments/view/video_attachment.dart';
import 'package:tsuishin/features/direct_messages/models/direct_message.dart';
import 'package:tsuishin/features/voice_messages/cubit/voice_playback_cubit.dart';
import 'package:tsuishin/features/voice_messages/data/voice_playback_repository.dart';
import 'package:tsuishin/features/voice_messages/view/voice_message_view.dart';
import 'package:tsuishin/l10n/app_localizations.dart';
import 'package:tsuishin/features/attachments/widgets/attachment_preview.dart';
import 'package:tsuishin/features/attachments/widgets/media_frame.dart';
import 'package:tsuishin/features/attachments/widgets/photo_attachment.dart';
import 'package:tsuishin/features/attachments/widgets/photo_viewer.dart';
import 'package:ui_kit/ui_kit.dart';

class MessageAttachmentView extends StatelessWidget {
  const MessageAttachmentView({
    super.key,
    required this.repository,
    required this.attachment,
    this.photoKey,
    this.messageId,
    this.previewOnly = false,
  });

  final AttachmentRepository repository;
  final DirectAttachment attachment;
  final Key? photoKey;
  final String? messageId;
  final bool previewOnly;

  @override
  Widget build(BuildContext context) {
    if (messageId != null &&
        isVoiceMessage(attachment) &&
        context.read<VoicePlaybackCubit?>() != null) {
      return VoiceMessageView(messageId: messageId!, attachment: attachment);
    }
    return BlocProvider(
      key: ValueKey(attachment.objectPath),
      create: (_) {
        final cubit = AttachmentPreviewCubit(repository, attachment);
        if ((attachment.contentType.startsWith('image/') ||
                (previewOnly &&
                    attachment.contentType.startsWith('video/') &&
                    decodeAttachmentPreview(attachment.preview) == null)) &&
            cubit.state.bytes == null) {
          cubit.load();
        }
        return cubit;
      },
      child: _AttachmentContent(
        attachment: attachment,
        photoKey: photoKey,
        previewOnly: previewOnly,
      ),
    );
  }
}

class _AttachmentContent extends StatelessWidget {
  const _AttachmentContent({
    required this.attachment,
    this.photoKey,
    required this.previewOnly,
  });
  final DirectAttachment attachment;
  final Key? photoKey;
  final bool previewOnly;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    final (status, bytes, saving, saveFailed) = context
        .select<
          AttachmentPreviewCubit,
          (AttachmentPreviewStatus, Uint8List?, bool, bool)
        >(
          (cubit) => (
            cubit.state.status,
            cubit.state.bytes,
            cubit.state.saving,
            cubit.state.saveFailed,
          ),
        );
    final cubit = context.read<AttachmentPreviewCubit>();
    final photo = attachment.contentType.startsWith('image/');
    final video = attachment.contentType.startsWith('video/');
    final width = attachment.width;
    final height = attachment.height;
    final aspectRatio =
        width != null && width > 0 && height != null && height > 0
        ? width / height
        : 1.2;
    if (video) {
      final preview = decodeAttachmentPreview(attachment.preview);
      if (previewOnly && preview != null) {
        return MediaFrame(
          aspectRatio: aspectRatio,
          overlay: UiIcon(
            kind: UiIconKind.play,
            size: 32,
            color: const Color(0xFFFFFFFF),
          ),
          child: Image.memory(
            preview,
            fit: BoxFit.cover,
            gaplessPlayback: true,
          ),
        );
      }
      if (bytes != null) {
        return VideoAttachmentView(
          bytes: bytes,
          contentType: attachment.contentType,
          label: attachment.fileName,
          previewOnly: previewOnly,
          aspectRatio: aspectRatio,
        );
      }
      return MediaFrame(
        aspectRatio: aspectRatio,
        overlay: status == AttachmentPreviewStatus.loading
            ? _DownloadProgress(
                label: strings.attachmentDownload,
                cancelLabel: strings.attachmentCancelDownload,
                onCancel: cubit.cancel,
              )
            : UiIconButton(
                icon: UiIconKind.download,
                tooltip: strings.attachmentDownload,
                onPressed: cubit.load,
              ),
        child: ColoredBox(color: UiTheme.of(context).colors.cream2),
      );
    }
    if (photo && bytes != null) {
      final image = MemoryImage(bytes);
      return PhotoAttachment(
        key: photoKey,
        image: image,
        label: attachment.fileName,
        aspectRatio: aspectRatio,
        onOpen: () => Navigator.of(context).push<void>(
          MaterialPageRoute(
            builder: (context) => PhotoViewer(
              image: image,
              label: attachment.fileName,
              closeLabel: MaterialLocalizations.of(context).closeButtonLabel,
              onClose: () => Navigator.of(context).pop(),
            ),
          ),
        ),
      );
    }
    final loading = status == AttachmentPreviewStatus.loading;
    if (photo) {
      final preview = decodeAttachmentPreview(attachment.preview);
      return PhotoAttachment(
        key: photoKey,
        image: preview == null ? null : MemoryImage(preview),
        frosted: preview != null,
        label: strings.attachmentPreview,
        aspectRatio: aspectRatio,
        onOpen: loading ? null : cubit.load,
        transferControl: loading
            ? _DownloadProgress(
                label: strings.attachmentDownload,
                cancelLabel: strings.attachmentCancelDownload,
                onCancel: cubit.cancel,
              )
            : UiIconButton(
                icon: UiIconKind.download,
                tooltip: strings.attachmentDownload,
                onPressed: cubit.load,
              ),
      );
    }
    return SizedBox(
      width: 240,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          BlocSelector<
            AttachmentPreviewCubit,
            AttachmentPreviewState,
            (int, int)
          >(
            selector: (state) => (state.received, state.total),
            builder: (_, progress) => AttachmentPreview(
              name: attachment.fileName,
              details: loading && progress.$2 > 0
                  ? attachmentTransferLabel(progress.$1, progress.$2)
                  : attachmentSizeLabel(attachment.sizeBytes),
              thumbnail: UiIconButton(
                icon: loading
                    ? UiIconKind.x
                    : bytes == null
                    ? UiIconKind.download
                    : UiIconKind.doc,
                tooltip: loading
                    ? strings.attachmentCancelDownload
                    : bytes == null
                    ? strings.attachmentDownload
                    : strings.attachmentSave,
                onPressed: saving
                    ? null
                    : loading
                    ? cubit.cancel
                    : bytes == null
                    ? cubit.load
                    : cubit.save,
              ),
            ),
          ),
          if (status == AttachmentPreviewStatus.error)
            UiInlineMessage(title: strings.attachmentDownloadFailed),
          if (saveFailed) UiInlineMessage(title: strings.attachmentSaveFailed),
        ],
      ),
    );
  }
}

final class _DownloadProgress extends StatelessWidget {
  const _DownloadProgress({
    required this.label,
    required this.cancelLabel,
    required this.onCancel,
  });
  final String label;
  final String cancelLabel;
  final VoidCallback onCancel;
  @override
  Widget build(BuildContext context) =>
      BlocSelector<AttachmentPreviewCubit, AttachmentPreviewState, (int, int)>(
        selector: (state) => (state.received, state.total),
        builder: (_, value) => UiTransferProgress(
          value: value.$2 > 0 ? value.$1 / value.$2 : 0,
          label: label,
          cancelLabel: cancelLabel,
          onCancel: onCancel,
          showPercentage: false,
        ),
      );
}
