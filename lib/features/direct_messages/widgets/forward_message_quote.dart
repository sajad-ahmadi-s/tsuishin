import 'dart:typed_data';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tsuishin/features/attachments/cubit/attachment_preview_cubit.dart';
import 'package:tsuishin/features/attachments/data/attachment_repository.dart';
import 'package:tsuishin/features/attachments/logic/attachment_preview.dart';
import 'package:tsuishin/features/direct_messages/models/direct_message.dart';
import 'package:tsuishin/features/voice_messages/data/voice_playback_repository.dart';
import 'package:tsuishin/l10n/app_localizations.dart';
import 'package:tsuishin/features/direct_messages/widgets/reply_quote.dart';
import 'package:ui_kit/ui_kit.dart';

final class ForwardMessageQuote extends StatelessWidget {
  const ForwardMessageQuote({
    super.key,
    required this.message,
    required this.author,
    required this.count,
    this.attachments,
  });

  final DirectMessage message;
  final String author;
  final int count;
  final AttachmentRepository? attachments;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    final attachment = message.attachment;
    final caption =
        attachment != null &&
            message.body != attachment.fileName &&
            message.body.trim().isNotEmpty
        ? message.body
        : null;
    final preview = attachment == null
        ? message.body
        : caption ??
              (isVoiceMessage(attachment)
                  ? strings.voiceMessage
                  : attachment.contentType.startsWith('image/')
                  ? strings.attachPhoto
                  : attachment.contentType.startsWith('video/')
                  ? strings.attachVideo
                  : attachment.fileName);
    return ReplyQuote(
      author: count > 1 ? '$author · $count' : author,
      preview: preview,
      leading: attachment == null
          ? null
          : _ForwardThumbnail(attachment: attachment, repository: attachments),
    );
  }
}

final class _ForwardThumbnail extends StatelessWidget {
  const _ForwardThumbnail({required this.attachment, this.repository});

  final DirectAttachment attachment;
  final AttachmentRepository? repository;

  @override
  Widget build(BuildContext context) {
    final colors = UiTheme.of(context).colors;
    final preview = decodeAttachmentPreview(attachment.preview);
    Widget image(Uint8List? bytes) => bytes != null
        ? Image.memory(
            bytes,
            fit: BoxFit.cover,
            errorBuilder: (_, _, _) => Center(
              child: UiIcon(kind: UiIconKind.image, color: colors.ink2),
            ),
          )
        : Center(
            child: UiIcon(
              kind: isVoiceMessage(attachment)
                  ? UiIconKind.mic
                  : attachment.contentType.startsWith('video/')
                  ? UiIconKind.play
                  : attachment.contentType.startsWith('image/')
                  ? UiIconKind.image
                  : UiIconKind.doc,
              color: colors.ink2,
            ),
          );
    return ClipRRect(
      borderRadius: BorderRadius.circular(6),
      child: SizedBox.square(
        dimension: 40,
        child: ColoredBox(
          color: colors.cream2,
          child:
              preview == null &&
                  repository != null &&
                  attachment.contentType.startsWith('image/')
              ? BlocProvider(
                  key: ValueKey(attachment.objectPath),
                  create: (_) {
                    final cubit = AttachmentPreviewCubit(
                      repository!,
                      attachment,
                    );
                    if (cubit.state.bytes == null) cubit.load();
                    return cubit;
                  },
                  child:
                      BlocBuilder<
                        AttachmentPreviewCubit,
                        AttachmentPreviewState
                      >(builder: (_, state) => image(state.bytes)),
                )
              : image(preview),
        ),
      ),
    );
  }
}
