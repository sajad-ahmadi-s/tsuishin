import 'package:dart_mappable/dart_mappable.dart';

part 'direct_message.mapper.dart';

@MappableClass()
final class DirectContact with DirectContactMappable {
  const DirectContact(this.id, this.name, this.avatarUrl);

  final String id;
  final String name;
  final String? avatarUrl;
}

@MappableClass()
final class DirectConversation with DirectConversationMappable {
  const DirectConversation(
    this.id,
    this.contact,
    this.preview,
    this.activityAt,
    this.unreadCount, {
    this.previewContentType,
    this.isGroup = false,
  });

  final String id;
  final DirectContact contact;
  final String? preview;
  final DateTime activityAt;
  final int unreadCount;
  final String? previewContentType;
  final bool isGroup;
}

@MappableClass()
final class DirectAttachment with DirectAttachmentMappable {
  const DirectAttachment({
    required this.objectPath,
    required this.fileName,
    required this.contentType,
    required this.sizeBytes,
    this.width,
    this.height,
    this.preview,
  });

  final String objectPath;
  final String fileName;
  final String contentType;
  final int sizeBytes;
  final int? width;
  final int? height;
  final String? preview;
}

@MappableClass()
final class DirectMessage with DirectMessageMappable {
  const DirectMessage(
    this.id,
    this.sequence,
    this.senderId,
    this.body,
    this.sentAt, {
    this.reply,
    this.reactions = const [],
    this.deleted = false,
    this.editedAt,
    this.forwardedFrom,
    this.attachment,
  });

  final String id;
  final int sequence;
  final String senderId;
  final String body;
  final DateTime sentAt;
  final MessageReply? reply;
  final List<MessageReaction> reactions;
  final bool deleted;
  final DateTime? editedAt;
  final String? forwardedFrom;
  final DirectAttachment? attachment;
}

@MappableClass()
final class MessageReply with MessageReplyMappable {
  const MessageReply(
    this.id,
    this.sequence,
    this.senderId,
    this.body, {
    this.deleted = false,
  });
  final String id;
  final int sequence;
  final String senderId;
  final String body;
  final bool deleted;
}

@MappableClass()
final class MessageReaction with MessageReactionMappable {
  const MessageReaction(this.messageId, this.emoji, this.count, this.selected);
  final String messageId;
  final String emoji;
  final int count;
  final bool selected;
}

@MappableClass()
final class FailedReaction with FailedReactionMappable {
  const FailedReaction(this.messageId, this.emoji, this.selected);
  final String messageId;
  final String emoji;
  final bool selected;
}
