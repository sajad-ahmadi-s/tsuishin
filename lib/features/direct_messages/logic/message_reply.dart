import 'package:tsuishin/features/direct_messages/models/direct_message.dart';

MessageReply replyFromMessage(DirectMessage message) => MessageReply(
  message.id,
  message.sequence,
  message.senderId,
  String.fromCharCodes(message.body.runes.take(160)),
);
