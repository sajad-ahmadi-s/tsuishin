import 'package:tsuishin/features/direct_messages/models/direct_message.dart';

enum SharedAttachmentCategory { photos, files, music }

/// Audio formats offered in the Music tab.
const sharedMusicTypes = [
  'audio/mpeg',
  'audio/mp4',
  'audio/aac',
  'audio/ogg',
  'audio/wav',
  'audio/x-wav',
  'audio/flac',
  'audio/x-flac',
  'audio/x-m4a',
];

final class SharedAttachment {
  const SharedAttachment(this.id, this.attachment, this.sentAt);

  final String id;
  final DirectAttachment attachment;
  final DateTime sentAt;
}

abstract interface class SharedAttachmentCache {
  List<SharedAttachment>? cachedSharedAttachments(
    String conversationId,
    SharedAttachmentCategory category, {
    required int limit,
  });
}

abstract interface class SharedAttachmentRepository {
  Future<List<SharedAttachment>> sharedAttachments(
    String conversationId,
    SharedAttachmentCategory category, {
    required int offset,
    required int limit,
  });
}
