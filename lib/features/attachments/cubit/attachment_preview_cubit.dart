import 'dart:typed_data';

import 'package:dart_mappable/dart_mappable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tsuishin/features/attachments/data/attachment_repository.dart';
import 'package:tsuishin/features/attachments/logic/attachment_id.dart';
import 'package:tsuishin/features/direct_messages/models/direct_message.dart';

part 'attachment_preview_state.dart';
part 'attachment_preview_cubit.mapper.dart';

final class AttachmentPreviewCubit extends Cubit<AttachmentPreviewState> {
  AttachmentPreviewCubit(this._repository, this._attachment)
    : _requestId = newAttachmentId(),
      super(_initialPreview(_repository, _attachment));

  final AttachmentRepository _repository;
  final DirectAttachment _attachment;
  final String _requestId;

  Future<void> load() async {
    if (isClosed || state.status == AttachmentPreviewStatus.loading) return;
    final revision = state.revision + 1;
    emit(
      AttachmentPreviewState(
        status: AttachmentPreviewStatus.loading,
        revision: revision,
      ),
    );
    try {
      final bytes = await _repository.downloadForPreview(
        requestId: _requestId,
        attachment: _attachment,
        onProgress: (received, total) {
          if (!isClosed &&
              state.revision == revision &&
              state.status == AttachmentPreviewStatus.loading) {
            emit(state.copyWith(received: received, total: total));
          }
        },
      );
      if (!isClosed &&
          state.revision == revision &&
          state.status == AttachmentPreviewStatus.loading) {
        emit(
          AttachmentPreviewState(
            status: AttachmentPreviewStatus.success,
            bytes: bytes.asUnmodifiableView(),
            revision: revision,
          ),
        );
      }
    } on Exception {
      if (!isClosed &&
          state.revision == revision &&
          state.status == AttachmentPreviewStatus.loading) {
        emit(
          AttachmentPreviewState(
            status: AttachmentPreviewStatus.error,
            revision: revision,
          ),
        );
      }
    }
  }

  void cancel() {
    if (isClosed || state.status != AttachmentPreviewStatus.loading) return;
    _repository.cancelPreview(_requestId);
    emit(AttachmentPreviewState(revision: state.revision + 1));
  }

  Future<void> save() async {
    final bytes = state.bytes;
    if (isClosed || bytes == null || state.saving) return;
    final revision = state.revision;
    emit(state.copyWith(saving: true, saveFailed: false));
    try {
      await _repository.save(fileName: _attachment.fileName, bytes: bytes);
      if (!isClosed && state.revision == revision) {
        emit(state.copyWith(saving: false));
      }
    } on Exception {
      if (!isClosed && state.revision == revision) {
        emit(state.copyWith(saving: false, saveFailed: true));
      }
    }
  }

  @override
  Future<void> close() {
    _repository.cancelPreview(_requestId);
    return super.close();
  }
}

AttachmentPreviewState _initialPreview(
  AttachmentRepository repository,
  DirectAttachment attachment,
) {
  if (repository is! AttachmentImageCache ||
      !attachment.contentType.startsWith('image/')) {
    return const AttachmentPreviewState();
  }
  final bytes = (repository as AttachmentImageCache).cachedImage(attachment);
  return bytes == null
      ? const AttachmentPreviewState()
      : AttachmentPreviewState(
          status: AttachmentPreviewStatus.success,
          bytes: bytes,
        );
}
