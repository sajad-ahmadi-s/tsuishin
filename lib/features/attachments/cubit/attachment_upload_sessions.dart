import 'package:tsuishin/features/attachments/cubit/attachment_batch_cubit.dart';
import 'package:tsuishin/features/attachments/data/attachment_repository.dart';

/// Keeps conversation uploads alive within a signed-in session.
final class AttachmentUploadSessions {
  AttachmentUploadSessions(this._repository);
  final AttachmentRepository _repository;
  final _conversations = <String, AttachmentBatchCubit>{};

  AttachmentBatchCubit forConversation(String id) => _conversations.putIfAbsent(
    id,
    () => AttachmentBatchCubit(_repository, id),
  );

  Future<void> close() async {
    await Future.wait(_conversations.values.map((cubit) => cubit.close()));
    _conversations.clear();
  }
}
