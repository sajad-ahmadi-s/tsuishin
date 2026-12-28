import 'package:tsuishin/features/direct_messages/models/direct_message.dart';

import 'dart:math';

import 'package:dart_mappable/dart_mappable.dart';

part 'message_draft.mapper.dart';

@MappableClass()
final class OutgoingText with OutgoingTextMappable {
  const OutgoingText(this.chatId, this.draft);
  final String chatId;
  final MessageDraft draft;
}

@MappableClass()
final class MessageDraft with MessageDraftMappable {
  const MessageDraft(this.id, this.body, {this.reply});

  final String id;
  final String body;
  final MessageReply? reply;

  static MessageDraft? prepare(String input, {MessageReply? reply}) {
    final body = input.trim();
    if (body.isEmpty || body.runes.length > 4000) return null;

    final random = Random.secure();
    final bytes = List.generate(16, (_) => random.nextInt(256));
    bytes[6] = (bytes[6] & 15) | 64;
    bytes[8] = (bytes[8] & 63) | 128;
    final hex = bytes
        .map((byte) => byte.toRadixString(16).padLeft(2, '0'))
        .join();
    return MessageDraft(
      '${hex.substring(0, 8)}-${hex.substring(8, 12)}-${hex.substring(12, 16)}-'
      '${hex.substring(16, 20)}-${hex.substring(20)}',
      body,
      reply: reply,
    );
  }
}

@MappableClass()
final class ForwardDraft with ForwardDraftMappable {
  const ForwardDraft(this.conversationId, this.sourceId, this.draft);
  final String conversationId;
  final String sourceId;
  final MessageDraft draft;
}

List<MessageDraft> queuedForThread(
  List<OutgoingText> items,
  String chat,
  List<MessageDraft> pending,
) => List.unmodifiable([
  for (final item in items)
    if (item.chatId == chat &&
        !pending.any((draft) => draft.id == item.draft.id))
      item.draft,
]);
