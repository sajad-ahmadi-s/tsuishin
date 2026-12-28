part of 'local_account_cache.dart';

/// Returns null when the conversation is already in memory.
abstract interface class ConversationSnapshotReader {
  Future<void>? restoreConversation(String id);
}

final class ConversationSnapshot {
  ConversationSnapshot._();
  Future<void>? _pending;
  Future<void>? get pending => _pending;
  GroupDetails? group;
  List<DirectMessage>? pins;
  int pinRevision = 0;
  final pages = <(SharedAttachmentCategory, int), List<SharedAttachment>>{};

  String? _photoKey(String? url) => url == null ? null : avatarCacheKey(url);

  String _encode() => jsonEncode({
    if (pins case final messages?)
      'pins': [for (final message in messages) message.toMap()],
    if (group case final details?)
      'group': {
        'name': details.name,
        'photo': _photoKey(details.photoUrl),
        'members': [
          for (final member in details.members)
            {
              'contact': member.contact
                  .copyWith(avatarUrl: _photoKey(member.contact.avatarUrl))
                  .toMap(),
              'owner': member.isOwner,
              'admin': member.isAdmin,
            },
        ],
      },
    'pages': [
      for (final entry in pages.entries)
        {
          'category': entry.key.$1.name,
          'limit': entry.key.$2,
          'items': [
            for (final item in entry.value)
              {
                'id': item.id,
                'attachment': item.attachment.toMap(),
                'sentAt': item.sentAt.toIso8601String(),
              },
          ],
        },
    ],
  });

  void _decode(String id, String payload) {
    final data = jsonDecode(payload) as Map<String, dynamic>;
    final savedPins = data['pins'] as List?;
    if (savedPins != null) {
      pins ??= List.unmodifiable(
        savedPins.cast<Map<String, dynamic>>().map(DirectMessageMapper.fromMap),
      );
    }
    final details = data['group'] as Map<String, dynamic>?;
    if (details != null) {
      group ??= GroupDetails(
        id,
        details['name'] as String,
        details['photo'] as String?,
        List.unmodifiable([
          for (final member
              in (details['members'] as List).cast<Map<String, dynamic>>())
            GroupMember(
              DirectContactMapper.fromMap(
                member['contact'] as Map<String, dynamic>,
              ),
              member['owner'] as bool,
              isAdmin: member['admin'] as bool,
            ),
        ]),
      );
    }
    for (final page in (data['pages'] as List).cast<Map<String, dynamic>>()) {
      final category = SharedAttachmentCategory.values.byName(
        page['category'] as String,
      );
      pages[(category, page['limit'] as int)] ??= List.unmodifiable([
        for (final item in (page['items'] as List).cast<Map<String, dynamic>>())
          SharedAttachment(
            item['id'] as String,
            DirectAttachmentMapper.fromMap(
              item['attachment'] as Map<String, dynamic>,
            ),
            DateTime.parse(item['sentAt'] as String),
          ),
      ]);
    }
  }
}
