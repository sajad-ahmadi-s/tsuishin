import 'dart:async';

import 'package:dart_mappable/dart_mappable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tsuishin/features/attachments/data/attachment_repository.dart';
import 'package:tsuishin/features/attachments/logic/attachment_id.dart';
import 'package:tsuishin/features/attachments/models/attachment_batch_item.dart';
import 'package:tsuishin/features/attachments/models/attachment_transfer.dart';
import 'package:tsuishin/features/attachments/models/gallery_photo.dart';
import 'package:tsuishin/features/attachments/models/picked_attachment.dart';

part 'attachment_batch_state.dart';
part 'attachment_batch_cubit.mapper.dart';

final class AttachmentBatchCubit extends Cubit<AttachmentBatchState> {
  AttachmentBatchCubit(this._repository, this._conversationId)
    : super(const AttachmentBatchState());
  final AttachmentRepository _repository;
  final String _conversationId;

  void enqueuePhotos(List<GalleryPhoto> photos, {String? caption}) {
    if (isClosed || photos.isEmpty) return;
    final items = photos.map(
      (photo) => AttachmentBatchItem(
        sourceId: photo.id,
        caption: photo == photos.first ? caption : null,
        id: newAttachmentId(),
        thumbnail: photo.thumbnail,
        isPhoto: !photo.isVideo,
        width: photo.width,
        height: photo.height,
      ),
    );
    emit(state.copyWith(items: List.unmodifiable([...state.items, ...items])));
    unawaited(_drain());
  }

  void enqueueFile(PickedAttachment file) => enqueueFiles([file]);

  void enqueueFiles(List<PickedAttachment> files) {
    if (isClosed || files.isEmpty) return;
    final items = files.map(
      (file) => AttachmentBatchItem(
        sourceId: '',
        id: newAttachmentId(),
        file: file,
        fileName: file.name,
        isPhoto: file.contentType.startsWith('image/'),
        width: file.width,
        height: file.height,
      ),
    );
    emit(state.copyWith(items: List.unmodifiable([...state.items, ...items])));
    unawaited(_drain());
  }

  Future<void> _drain() async {
    if (isClosed || state.status == AttachmentBatchStatus.loading) return;
    emit(state.copyWith(status: AttachmentBatchStatus.loading));
    while (!isClosed && state.status == AttachmentBatchStatus.loading) {
      final pending = state.items
          .where((item) => item.status == AttachmentBatchItemStatus.pending)
          .firstOrNull;
      if (pending == null) break;
      _update(
        pending.copyWith(
          status: AttachmentBatchItemStatus.loading,
          transferred: 0,
        ),
      );
      try {
        final file =
            pending.file ?? await _repository.pickRecent(pending.sourceId);
        if (isClosed) return;
        final current = _item(pending.id);
        if (current == null ||
            current.status != AttachmentBatchItemStatus.loading) {
          continue;
        }
        if (file == null) throw Exception('Photo unavailable');
        final preview = current.thumbnail;
        final withPreview = preview == null
            ? file
            : PickedAttachment(
                name: file.name,
                contentType: file.contentType,
                bytes: file.bytes,
                width: file.width,
                height: file.height,
                preview: preview,
              );
        final prepared = current.caption == null
            ? withPreview
            : withPreview.withCaption(current.caption);
        _update(
          current.copyWith(
            file: prepared,
            attempted: true,
            fileName: file.name,
            isPhoto: file.contentType.startsWith('image/'),
          ),
        );
        await _repository.upload(
          conversationId: _conversationId,
          attachmentId: pending.id,
          file: prepared,
          cancellation: AttachmentCancellation(),
          onProgress: (sent, _) {
            if (isClosed) return;
            final item = _item(pending.id);
            if (item?.status == AttachmentBatchItemStatus.loading) {
              _update(item!.copyWith(transferred: sent));
            }
          },
        );
        if (isClosed) return;
        final item = _item(pending.id);
        if (item?.status == AttachmentBatchItemStatus.loading) {
          _update(
            item!.copyWith(
              status: AttachmentBatchItemStatus.sent,
              file:
                  item.isPhoto ||
                      item.file?.contentType.startsWith('video/') == true
                  ? item.file
                  : null,
            ),
          );
        }
      } on Exception {
        if (isClosed) return;
        final item = _item(pending.id);
        if (item?.status == AttachmentBatchItemStatus.loading) {
          _update(item!.copyWith(status: AttachmentBatchItemStatus.failed));
        }
      }
    }
    if (!isClosed && state.status == AttachmentBatchStatus.loading) {
      emit(
        state.copyWith(
          status:
              state.items.any(
                (item) => item.status == AttachmentBatchItemStatus.failed,
              )
              ? AttachmentBatchStatus.error
              : AttachmentBatchStatus.success,
        ),
      );
    }
  }

  AttachmentBatchItem? _item(String id) =>
      state.items.where((item) => item.id == id).firstOrNull;

  void _update(AttachmentBatchItem item) => emit(
    state.copyWith(
      items: List.unmodifiable(
        state.items.map((value) => value.id == item.id ? item : value),
      ),
    ),
  );

  void acknowledge(Iterable<String> messageIds) {
    if (isClosed) return;
    final ids = messageIds.toSet();
    final remaining = state.items
        .where(
          (item) =>
              item.status != AttachmentBatchItemStatus.sent ||
              !ids.contains(item.id),
        )
        .toList();
    if (remaining.length != state.items.length) {
      emit(state.copyWith(items: List.unmodifiable(remaining)));
    }
  }

  Future<void> retryItem(String id) async {
    if (isClosed) return;
    final item = _item(id);
    if (item == null || item.status != AttachmentBatchItemStatus.failed) return;
    if (item.cleanupFailed) {
      await cancelItem(id);
      return;
    }
    _update(
      item.copyWith(status: AttachmentBatchItemStatus.pending, transferred: 0),
    );
    await _drain();
  }

  Future<void> cancelItem(String id) async {
    if (isClosed) return;
    final item = _item(id);
    if (item == null ||
        item.status == AttachmentBatchItemStatus.sent ||
        item.status == AttachmentBatchItemStatus.cancelling) {
      return;
    }
    if (!item.attempted) {
      emit(
        state.copyWith(
          items: List.unmodifiable(
            state.items.where((entry) => entry.id != id),
          ),
        ),
      );
      return;
    }
    _update(
      item.copyWith(
        status: AttachmentBatchItemStatus.cancelling,
        cleanupFailed: false,
      ),
    );
    try {
      final result = await _repository.cancelUpload(
        conversationId: _conversationId,
        attachmentId: item.id,
        file: item.file,
      );
      if (isClosed) return;
      final current = _item(id);
      if (current == null) return;
      if (result == AttachmentCancelResult.alreadySent) {
        _update(
          current.copyWith(
            status: AttachmentBatchItemStatus.sent,
            file:
                current.isPhoto ||
                    current.file?.contentType.startsWith('video/') == true
                ? current.file
                : null,
          ),
        );
      } else {
        emit(
          state.copyWith(
            items: List.unmodifiable(
              state.items.where((entry) => entry.id != id),
            ),
          ),
        );
      }
    } on Exception {
      if (isClosed) return;
      final current = _item(id);
      if (current != null) {
        _update(
          current.copyWith(
            status: AttachmentBatchItemStatus.failed,
            cleanupFailed: true,
          ),
        );
      }
    }
  }
}
