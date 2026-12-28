import 'package:tsuishin/features/direct_messages/models/direct_message.dart';

import 'message_draft.dart';

/// Deletions are monotonic, including quote snapshots from stale message pages.
List<DirectMessage> withDeletedMessages(
  Iterable<DirectMessage> messages,
  Iterable<String> deletedIds,
) {
  final ids = deletedIds.toSet();
  return List.unmodifiable(
    messages.map((message) {
      if (message.deleted || ids.contains(message.id)) {
        return message.copyWith(
          deleted: true,
          body: '',
          forwardedFrom: null,
          attachment: null,
          reply: null,
          reactions: const [],
        );
      }
      final reply = message.reply;
      if (reply != null && (reply.deleted || ids.contains(reply.id))) {
        return message.copyWith(reply: reply.copyWith(deleted: true, body: ''));
      }
      return message;
    }),
  );
}

Set<String> knownDeletedMessageIds(Iterable<DirectMessage> messages) => {
  for (final message in messages) ...[
    if (message.deleted) message.id,
    if (message.reply?.deleted ?? false) message.reply!.id,
  ],
};

List<MessageDraft> withDeletedDraftReplies(
  List<MessageDraft> drafts,
  List<String> ids,
) => List.unmodifiable(
  drafts.map((draft) {
    final reply = draft.reply;
    if (reply == null || !ids.contains(reply.id)) return draft;
    return draft.copyWith(reply: reply.copyWith(deleted: true, body: ''));
  }),
);
