import 'package:tsuishin/features/direct_messages/data/chat_tools.dart';
import 'package:tsuishin/features/direct_messages/models/direct_message.dart';

bool editable(DirectMessage message, String account) =>
    !message.deleted &&
    message.senderId == account &&
    message.attachment == null &&
    message.forwardedFrom == null;

List<DirectMessage> applyEdit(List<DirectMessage> rows, DirectMessage edit) => [
  for (final row in rows)
    if (row.id == edit.id &&
        !row.deleted &&
        (row.editedAt == null || edit.editedAt!.isAfter(row.editedAt!)))
      row.copyWith(body: edit.body, editedAt: edit.editedAt)
    else
      row,
];

bool matchesChatQuery(DirectMessage m, ChatQuery q) {
  if (m.deleted || q.author != null && q.author != m.senderId) return false;
  final day = q.day;
  final sent = m.sentAt.toLocal();
  if (day != null &&
      (sent.year != day.year ||
          sent.month != day.month ||
          sent.day != day.day)) {
    return false;
  }
  final file = m.attachment;
  final term = q.term.toLowerCase();
  if (!m.body.toLowerCase().contains(term) &&
      !(file?.fileName.toLowerCase().contains(term) ?? false)) {
    return false;
  }
  final media =
      file != null &&
      (file.contentType.startsWith('image/') ||
          file.contentType.startsWith('video/'));
  return switch (q.kind) {
    SearchKind.all => true,
    SearchKind.media => media,
    SearchKind.files => file != null && !media,
    SearchKind.links => RegExp(
      r'https?://',
      caseSensitive: false,
    ).hasMatch(m.body),
  };
}
