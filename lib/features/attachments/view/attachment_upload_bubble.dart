import 'package:tsuishin/app/paper_theme.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tsuishin/features/attachments/cubit/attachment_batch_cubit.dart';
import 'package:tsuishin/features/attachments/logic/attachment_size.dart';
import 'package:tsuishin/features/attachments/models/attachment_batch_item.dart';
import 'package:tsuishin/features/attachments/view/video_attachment.dart';
import 'package:tsuishin/l10n/app_localizations.dart';
import 'package:tsuishin/app/widgets/messaging/message_bubble.dart';
import 'package:tsuishin/features/attachments/widgets/attachment_preview.dart';
import 'package:tsuishin/features/attachments/widgets/photo_attachment.dart';
import 'package:ui_kit/ui_kit.dart';

final class AttachmentUploadBubble extends StatelessWidget {
  const AttachmentUploadBubble({
    super.key,
    required this.item,
    required this.showTail,
    this.photoKey,
  });
  final AttachmentBatchItem item;
  final bool showTail;
  final Key? photoKey;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    final cubit = context.read<AttachmentBatchCubit>();
    final file = item.file;
    final video = file?.contentType.startsWith('video/') == true;
    final thumbnail =
        (file?.contentType.startsWith('image/') == true ? file!.bytes : null) ??
        item.thumbnail;
    final failed = item.status == AttachmentBatchItemStatus.failed;
    final sent = item.status == AttachmentBatchItemStatus.sent;
    final cancelling = item.status == AttachmentBatchItemStatus.cancelling;
    final control = sent
        ? null
        : failed
        ? Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              UiIconButton(
                icon: UiIconKind.refresh,
                tooltip: strings.retry,
                onPressed: () => cubit.retryItem(item.id),
              ),
              if (!item.cleanupFailed)
                UiIconButton(
                  icon: UiIconKind.x,
                  tooltip: strings.attachmentCancel,
                  onPressed: () => cubit.cancelItem(item.id),
                ),
            ],
          )
        : _UploadProgress(
            itemId: item.id,
            label: strings.sendingMessage,
            cancelLabel: strings.attachmentCancel,
            showPercentage: item.isPhoto || video,
            onCancel: cancelling ? null : () => cubit.cancelItem(item.id),
          );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        MessageBubble(
          outgoing: true,
          mediaOverlay: item.isPhoto || video,
          mediaCaption: file?.caption ?? item.caption,
          showTail: showTail,
          timestamp: '',
          status: failed
              ? MessageStatus.failed
              : sent
              ? MessageStatus.sent
              : MessageStatus.pending,
          statusLabel: failed
              ? strings.failedMessage
              : sent
              ? strings.sentMessage
              : strings.sendingMessage,
          body:
              item.fileName == 'voice-message.m4a' &&
                  file?.contentType == 'audio/mp4'
              ? SizedBox(
                  width: 220,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Builder(
                        builder: (context) => UiText.small(
                          strings.voiceMessage,
                          color: MessageInk.maybeOf(context)?.foreground,
                        ),
                      ),
                      ?control,
                    ],
                  ),
                )
              : video
              ? VideoAttachmentView(
                  bytes: file!.bytes,
                  contentType: file.contentType,
                  label: file.name,
                  transferControl: control,
                )
              : item.isPhoto
              ? PhotoAttachment(
                  key: photoKey,
                  image: thumbnail == null ? null : MemoryImage(thumbnail),
                  frosted: file == null && thumbnail != null,
                  aspectRatio:
                      item.width != null &&
                          item.width! > 0 &&
                          item.height != null &&
                          item.height! > 0
                      ? item.width! / item.height!
                      : 1.2,
                  label: strings.attachmentPreview,
                  onOpen: null,
                  transferControl: control,
                )
              : _FileUploadPreview(item: item, control: control),
        ),
      ],
    );
  }
}

final class _FileUploadPreview extends StatelessWidget {
  const _FileUploadPreview({required this.item, this.control});
  final AttachmentBatchItem item;
  final Widget? control;

  @override
  Widget build(BuildContext context) =>
      BlocSelector<AttachmentBatchCubit, AttachmentBatchState, (int, int)>(
        selector: (state) {
          final current = state.items
              .where((entry) => entry.id == item.id)
              .firstOrNull;
          return (current?.transferred ?? 0, current?.file?.bytes.length ?? 0);
        },
        builder: (context, progress) => SizedBox(
          width: 220,
          child: AttachmentPreview(
            name: item.fileName ?? item.file?.name ?? '',
            details: progress.$2 == 0
                ? null
                : attachmentTransferLabel(progress.$1, progress.$2),
            thumbnail:
                control ??
                UiIcon(
                  kind: UiIconKind.doc,
                  color:
                      MessageInk.maybeOf(context)?.foreground ??
                      UiTheme.of(context).colors.ink1,
                ),
          ),
        ),
      );
}

final class _UploadProgress extends StatelessWidget {
  const _UploadProgress({
    required this.itemId,
    required this.label,
    required this.cancelLabel,
    required this.onCancel,
    this.showPercentage = true,
  });
  final String itemId;
  final String label;
  final String cancelLabel;
  final VoidCallback? onCancel;
  final bool showPercentage;

  @override
  Widget build(BuildContext context) =>
      BlocSelector<AttachmentBatchCubit, AttachmentBatchState, (int, int)>(
        selector: (state) {
          final item = state.items
              .where((entry) => entry.id == itemId)
              .firstOrNull;
          return (item?.transferred ?? 0, item?.file?.bytes.length ?? 0);
        },
        builder: (_, value) => UiTransferProgress(
          value: value.$2 > 0 ? value.$1 / value.$2 : 0,
          label: label,
          cancelLabel: cancelLabel,
          onCancel: onCancel,
          showPercentage: showPercentage,
        ),
      );
}
