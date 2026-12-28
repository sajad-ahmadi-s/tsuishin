import 'package:dart_mappable/dart_mappable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tsuishin/features/attachments/data/attachment_repository.dart';

part 'attachment_cleanup_state.dart';
part 'attachment_cleanup_cubit.mapper.dart';

final class AttachmentCleanupCubit extends Cubit<AttachmentCleanupState> {
  AttachmentCleanupCubit(this._repository)
    : super(const AttachmentCleanupState());

  final AttachmentRepository _repository;

  Future<void> run() async {
    if (isClosed || state.status == AttachmentCleanupStatus.loading) return;
    emit(const AttachmentCleanupState(status: AttachmentCleanupStatus.loading));
    try {
      await _repository.cleanupExpired();
      if (!isClosed) {
        emit(
          const AttachmentCleanupState(status: AttachmentCleanupStatus.success),
        );
      }
    } on Exception {
      if (!isClosed) {
        emit(
          const AttachmentCleanupState(status: AttachmentCleanupStatus.error),
        );
      }
    }
  }
}
