import 'package:dart_mappable/dart_mappable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tsuishin/features/attachments/data/camera_preview_repository.dart';
import 'package:tsuishin/features/attachments/models/picked_attachment.dart';

part 'camera_preview_state.dart';
part 'camera_preview_cubit.mapper.dart';

final class CameraPreviewCubit extends Cubit<CameraPreviewState> {
  CameraPreviewCubit(this._repository) : super(const CameraPreviewState());
  final CameraPreviewRepository _repository;

  Future<PickedAttachment?> capture() async {
    final repository = _repository;
    if (isClosed || state.status != CameraPreviewStatus.success) return null;
    final revision = state.revision + 1;
    final textureId = state.textureId;
    emit(
      CameraPreviewState(
        status: CameraPreviewStatus.loading,
        textureId: textureId,
        revision: revision,
      ),
    );
    try {
      if (repository is! CameraCaptureRepository) {
        throw UnsupportedError('Camera capture unavailable');
      }
      final file = await (repository as CameraCaptureRepository).capture();
      if (isClosed || state.revision != revision) return null;
      emit(
        CameraPreviewState(
          status: CameraPreviewStatus.success,
          textureId: textureId,
          revision: revision,
        ),
      );
      return file;
    } on Object {
      if (!isClosed && state.revision == revision) {
        emit(
          CameraPreviewState(
            status: CameraPreviewStatus.error,
            revision: revision,
          ),
        );
      }
      return null;
    }
  }

  Future<void> start() async {
    if (isClosed ||
        state.status == CameraPreviewStatus.loading ||
        state.status == CameraPreviewStatus.success) {
      return;
    }
    final revision = state.revision + 1;
    emit(
      CameraPreviewState(
        status: CameraPreviewStatus.loading,
        revision: revision,
      ),
    );
    try {
      final id = await _repository.start();
      if (!isClosed && state.revision == revision) {
        emit(
          CameraPreviewState(
            status: CameraPreviewStatus.success,
            textureId: id,
            revision: revision,
          ),
        );
      }
    } on Exception {
      if (!isClosed && state.revision == revision) {
        emit(
          CameraPreviewState(
            status: CameraPreviewStatus.error,
            revision: revision,
          ),
        );
      }
    }
  }

  Future<void> stop() async {
    if (isClosed) return;
    final revision = state.revision + 1;
    emit(CameraPreviewState(revision: revision));
    try {
      await _repository.stop();
    } on Exception {
      if (!isClosed && state.revision == revision) {
        emit(
          CameraPreviewState(
            status: CameraPreviewStatus.error,
            revision: revision,
          ),
        );
      }
    }
  }

  @override
  Future<void> close() async {
    try {
      await _repository.stop();
    } finally {
      await super.close();
    }
  }
}
