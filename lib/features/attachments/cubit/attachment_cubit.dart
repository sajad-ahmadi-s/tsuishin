import 'package:tsuishin/features/attachments/data/media_image_editor.dart';
import 'package:tsuishin/features/attachments/models/media_caption.dart';
import 'package:tsuishin/features/profile/models/shared_attachments.dart';
import 'package:dart_mappable/dart_mappable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tsuishin/features/attachments/data/attachment_repository.dart';
import 'package:tsuishin/features/attachments/logic/attachment_id.dart';
import 'package:tsuishin/features/attachments/models/attachment_transfer.dart';
import 'package:tsuishin/features/attachments/models/picked_attachment.dart';

part 'attachment_state.dart';
part 'attachment_cubit.mapper.dart';

final class AttachmentCubit extends Cubit<AttachmentState> {
  AttachmentCubit(this._repository, this._conversationId)
    : super(const AttachmentState());

  final AttachmentRepository _repository;
  final String _conversationId;

  Future<void> pick(AttachmentSource source) =>
      _pick(() => _repository.pick(source));

  Future<void> pickRecent(String id) => _pick(() => _repository.pickRecent(id));

  Future<List<PickedAttachment?>> loadPhotos(List<String> ids) async {
    try {
      return await Future.wait(ids.map(_repository.pickRecent));
    } on Exception {
      if (!isClosed) {
        emit(
          state.copyWith(
            status: AttachmentStatus.error,
            failure: AttachmentFailure.picker,
          ),
        );
      }
      return const [];
    }
  }

  Future<List<PickedAttachment>?> applyEdits(
    List<PickedAttachment?> files,
    MediaCaption caption,
  ) async {
    try {
      final result = <PickedAttachment>[];
      for (var i = 0; i < files.length; i++) {
        final file = files[i];
        if (file == null) throw Exception('Photo unavailable');
        final edited = await editMediaImage(file, caption.edits[i]);
        result.add(
          i == 0 && caption.caption.isNotEmpty
              ? edited.withCaption(caption.caption)
              : edited,
        );
      }
      return result;
    } on Exception {
      if (!isClosed) {
        emit(
          state.copyWith(
            status: AttachmentStatus.error,
            failure: AttachmentFailure.picker,
          ),
        );
      }
      return null;
    }
  }

  List<SharedAttachment>? get cachedRecentFiles {
    final repository = _repository;
    if (repository is! SharedAttachmentCache) return null;
    return (repository as SharedAttachmentCache).cachedSharedAttachments(
      _conversationId,
      SharedAttachmentCategory.files,
      limit: 40,
    );
  }

  Future<List<SharedAttachment>> recentFiles() async {
    final repository = _repository;
    if (repository is! SharedAttachmentRepository) return const [];
    return (repository as SharedAttachmentRepository).sharedAttachments(
      _conversationId,
      SharedAttachmentCategory.files,
      offset: 0,
      limit: 40,
    );
  }

  Future<PickedAttachment?> reuseFile(SharedAttachment item) async {
    try {
      final bytes = await _repository.download(
        attachment: item.attachment,
        cancellation: AttachmentCancellation(),
        onProgress: (_, _) {},
      );
      if (isClosed) return null;
      return PickedAttachment(
        name: item.attachment.fileName,
        contentType: item.attachment.contentType,
        bytes: bytes,
        width: item.attachment.width,
        height: item.attachment.height,
      );
    } on Exception {
      if (!isClosed) {
        emit(
          state.copyWith(
            status: AttachmentStatus.error,
            failure: AttachmentFailure.picker,
          ),
        );
      }
      return null;
    }
  }

  bool get supportsMultipleFiles => _repository is MultipleAttachmentPicker;

  void showTab(AttachmentTab tab) {
    if (isClosed) return;
    emit(state.copyWith(tab: tab, failure: null));
  }

  void removeSelectedFile(int index) {
    if (isClosed || index < 0 || index >= state.selectedFiles.length) return;
    emit(
      state.copyWith(
        selectedFiles: List.unmodifiable([
          for (var i = 0; i < state.selectedFiles.length; i++)
            if (i != index) state.selectedFiles[i],
        ]),
      ),
    );
  }

  Future<void> selectFiles() async {
    final files = await pickFiles();
    if (isClosed || files.isEmpty) return;
    emit(
      state.copyWith(
        selectedFiles: List.unmodifiable([...state.selectedFiles, ...files]),
      ),
    );
  }

  Future<void> selectRecentFile(SharedAttachment item) async {
    if (isClosed || state.status == AttachmentStatus.loading) return;
    emit(state.copyWith(status: AttachmentStatus.loading, failure: null));
    final file = await reuseFile(item);
    if (isClosed || file == null) return;
    emit(
      state.copyWith(
        status: AttachmentStatus.initial,
        selectedFiles: List.unmodifiable([...state.selectedFiles, file]),
      ),
    );
  }

  Future<List<PickedAttachment>> pickFiles() async {
    final source = _repository;
    if (isClosed ||
        state.status == AttachmentStatus.loading ||
        state.attempted) {
      return const [];
    }
    final revision = state.revision + 1;
    emit(
      state.copyWith(
        status: AttachmentStatus.loading,
        operation: AttachmentOperation.picking,
        failure: null,
        revision: revision,
      ),
    );
    try {
      final List<PickedAttachment> files;
      if (source is MultipleAttachmentPicker) {
        files = await (source as MultipleAttachmentPicker).pickFiles();
      } else {
        final file = await source.pick(AttachmentSource.file);
        files = file == null ? const [] : [file];
      }
      if (isClosed || state.revision != revision) return const [];
      emit(
        state.copyWith(
          status: AttachmentStatus.initial,
          operation: AttachmentOperation.none,
        ),
      );
      return files;
    } on AttachmentPickException catch (error) {
      if (!isClosed && state.revision == revision) {
        emit(
          state.copyWith(
            status: AttachmentStatus.error,
            operation: AttachmentOperation.none,
            revision: revision,
            failure: switch (error.reason) {
              AttachmentPickFailure.empty => AttachmentFailure.empty,
              AttachmentPickFailure.tooLarge => AttachmentFailure.tooLarge,
              AttachmentPickFailure.invalidName =>
                AttachmentFailure.invalidName,
            },
          ),
        );
      }
    } on Exception {
      if (!isClosed && state.revision == revision) {
        emit(
          state.copyWith(
            status: AttachmentStatus.error,
            operation: AttachmentOperation.none,
            revision: revision,
            failure: AttachmentFailure.picker,
          ),
        );
      }
    }
    return const [];
  }

  Future<void> _pick(Future<PickedAttachment?> Function() load) async {
    if (isClosed ||
        state.status == AttachmentStatus.loading ||
        state.attempted) {
      return;
    }
    final revision = state.revision + 1;
    emit(
      state.copyWith(
        status: AttachmentStatus.loading,
        operation: AttachmentOperation.picking,
        failure: null,
        revision: revision,
      ),
    );
    try {
      final file = await load();
      if (isClosed || state.revision != revision) return;
      if (file == null) {
        emit(AttachmentState(revision: revision));
        return;
      }
      emit(
        AttachmentState(file: file, id: newAttachmentId(), revision: revision),
      );
    } on AttachmentPickException catch (error) {
      if (isClosed || state.revision != revision) return;
      emit(
        state.copyWith(
          status: AttachmentStatus.error,
          operation: AttachmentOperation.none,
          failure: switch (error.reason) {
            AttachmentPickFailure.empty => AttachmentFailure.empty,
            AttachmentPickFailure.tooLarge => AttachmentFailure.tooLarge,
            AttachmentPickFailure.invalidName => AttachmentFailure.invalidName,
          },
        ),
      );
    } on Exception {
      if (isClosed || state.revision != revision) return;
      emit(
        state.copyWith(
          status: AttachmentStatus.error,
          operation: AttachmentOperation.none,
          failure: AttachmentFailure.picker,
        ),
      );
    }
  }

  Future<void> send() async {
    final file = state.file;
    final id = state.id;
    if (isClosed ||
        state.status == AttachmentStatus.loading ||
        state.operation != AttachmentOperation.none ||
        state.failure == AttachmentFailure.cleanup ||
        file == null ||
        id == null) {
      return;
    }
    emit(
      state.copyWith(
        status: AttachmentStatus.loading,
        operation: AttachmentOperation.uploading,
        attempted: true,
        transferred: 0,
        failure: null,
      ),
    );
    try {
      await _repository.upload(
        conversationId: _conversationId,
        attachmentId: id,
        file: file,
        cancellation: AttachmentCancellation(),
        onProgress: (sent, _) {
          if (!isClosed &&
              state.operation == AttachmentOperation.uploading &&
              state.id == id) {
            emit(state.copyWith(transferred: sent));
          }
        },
      );
      if (!isClosed && state.operation == AttachmentOperation.uploading) {
        emit(
          state.copyWith(
            status: AttachmentStatus.success,
            operation: AttachmentOperation.uploading,
          ),
        );
      }
    } on Exception {
      if (!isClosed && state.operation == AttachmentOperation.uploading) {
        emit(
          state.copyWith(
            status: AttachmentStatus.error,
            operation: AttachmentOperation.none,
            failure: AttachmentFailure.upload,
          ),
        );
      }
    }
  }

  Future<void> cancel() async {
    final id = state.id;
    if (isClosed ||
        state.operation == AttachmentOperation.cancelling ||
        (state.status == AttachmentStatus.success &&
            state.operation == AttachmentOperation.uploading)) {
      return;
    }
    if (!state.attempted || id == null) {
      emit(AttachmentState(revision: state.revision + 1));
      return;
    }
    emit(
      state.copyWith(
        status: AttachmentStatus.loading,
        operation: AttachmentOperation.cancelling,
        failure: null,
      ),
    );
    try {
      final result = await _repository.cancelUpload(
        conversationId: _conversationId,
        attachmentId: id,
        file: state.file,
      );
      if (isClosed) return;
      if (result == AttachmentCancelResult.alreadySent) {
        emit(
          state.copyWith(
            status: AttachmentStatus.success,
            operation: AttachmentOperation.uploading,
          ),
        );
      } else {
        emit(AttachmentState(revision: state.revision + 1));
      }
    } on Exception {
      if (isClosed) return;
      emit(
        state.copyWith(
          status: AttachmentStatus.error,
          operation: AttachmentOperation.none,
          failure: AttachmentFailure.cleanup,
        ),
      );
    }
  }
}
