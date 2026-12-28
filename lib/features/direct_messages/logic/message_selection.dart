import 'package:tsuishin/features/direct_messages/models/direct_message.dart';

import 'message_draft.dart';

List<DirectMessage> selectedMessages(
  List<DirectMessage> messages,
  List<String> ids,
) => List.unmodifiable(
  messages
      .where((message) => ids.contains(message.id) && !message.deleted)
      .toList()
    ..sort((a, b) => a.sequence.compareTo(b.sequence)),
);

List<String> toggleMessageSelection(List<String> ids, String id) =>
    List.unmodifiable(
      ids.contains(id) ? ids.where((value) => value != id) : [...ids, id],
    );

String selectedMessageText(List<DirectMessage> messages, List<String> ids) =>
    selectedMessages(messages, ids).map((message) => message.body).join('\n');

bool canDeleteSelection(
  List<DirectMessage> messages,
  List<String> ids,
  String accountId,
) {
  final selected = selectedMessages(messages, ids);
  return selected.isNotEmpty &&
      selected.length == ids.length &&
      selected.every((message) => message.senderId == accountId);
}

List<ForwardDraft> prepareForwards(
  List<DirectMessage> messages,
  List<String> ids,
  String target,
) => List.unmodifiable(
  selectedMessages(messages, ids).map(
    (message) =>
        ForwardDraft(target, message.id, MessageDraft.prepare(message.body)!),
  ),
);

int forwardedMessageCount(
  List<ForwardDraft> drafts,
  List<ForwardDraft> failed,
) => drafts.length - failed.length;
