import 'delivery.dart';

import 'package:tsuishin/features/direct_messages/data/chat_tools.dart';

import 'dart:convert';
import 'dart:typed_data';

import 'package:tsuishin/features/groups/models/group_details.dart';
import 'package:tsuishin/features/profile/models/profile_photo.dart';
import 'package:tsuishin/features/groups/data/group_repository.dart';
import 'package:tsuishin/features/groups/data/supabase_group_repository.dart';
import 'package:tsuishin/features/attachments/data/attachment_repository.dart';
import 'package:tsuishin/features/attachments/models/attachment_transfer.dart';
import 'package:tsuishin/features/attachments/models/picked_attachment.dart';
import 'package:tsuishin/features/direct_messages/models/message_search_page.dart';
import 'package:tsuishin/features/direct_messages/logic/message_reactions.dart';
import 'package:tsuishin/features/profile/data/profile_photo_reference.dart';

import 'dart:async';

import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:tsuishin/features/direct_messages/data/direct_message_repository.dart';
import 'package:tsuishin/features/direct_messages/models/direct_message.dart';

final class SupabaseDirectMessageRepository
    implements
        Delivery,
        ChatTools,
        DirectMessageRepository,
        DirectReadReceiptRepository,
        DirectReplyRepository,
        DirectReactionRepository,
        DirectDeletionRepository,
        DirectPinRepository,
        DirectMessageSearchRepository,
        DirectForwardRepository,
        GroupRepository,
        GroupDetailsUpdates {
  SupabaseDirectMessageRepository(this._client, {this.attachments});

  final SupabaseClient _client;
  @override
  Future<List<ScheduledText>> scheduled(String chat) async {
    final rows = await _client
        .from('scheduled_texts')
        .select('id,body,deliver_at')
        .eq('conversation_id', chat)
        .order('deliver_at');
    return [
      for (final r in rows)
        ScheduledText(
          r['id'] as String,
          r['body'] as String,
          DateTime.parse(r['deliver_at'] as String),
        ),
    ];
  }

  @override
  Future<void> schedule(String chat, String body, DateTime at) async {
    await _client.from('scheduled_texts').insert({
      'conversation_id': chat,
      'body': body,
      'deliver_at': at.toUtc().toIso8601String(),
    });
  }

  @override
  Future<void> cancel(String id) async {
    await _client
        .from('scheduled_texts')
        .delete()
        .eq('id', id)
        .select('id')
        .single();
  }

  @override
  Future<String> language(String messageId, {String? target}) async {
    final result = await _client.functions.invoke(
      'message-language',
      body: {'id': messageId, 'target': target},
    );
    return result.data['text'] as String;
  }

  @override
  Future<void> syncPush(String? token, List<String> muted) async {
    await _client.rpc(
      'sync_push',
      params: {'device_token': token, 'muted_chats': muted},
    );
  }

  late final _groups = SupabaseGroupRepository(_client);
  final AttachmentRepository? attachments;

  @override
  Stream<void> watchGroupDetails(String id) => _groups.watchGroupDetails(id);

  @override
  Stream<void> watchChanges({String? conversationId}) => Stream<void>.multi((
    controller,
  ) {
    final channel = _client.channel('direct:${identityHashCode(controller)}');
    channel.onPostgresChanges(
      event: PostgresChangeEvent.insert,
      schema: 'public',
      table: 'messages',
      filter: conversationId == null
          ? null
          : PostgresChangeFilter(
              type: PostgresChangeFilterType.eq,
              column: 'conversation_id',
              value: conversationId,
            ),
      callback: (_) => controller.add(null),
    );
    channel.onPostgresChanges(
      event: PostgresChangeEvent.all,
      schema: 'public',
      table: 'conversations',
      filter: conversationId == null
          ? null
          : PostgresChangeFilter(
              type: PostgresChangeFilterType.eq,
              column: 'id',
              value: conversationId,
            ),
      callback: (_) => controller.add(null),
    );
    if (conversationId == null) {
      channel.onPostgresChanges(
        event: PostgresChangeEvent.update,
        schema: 'public',
        table: 'messages',
        callback: (change) {
          if (change.newRecord['edited_at'] != null) controller.add(null);
        },
      );
      channel.onPostgresChanges(
        event: PostgresChangeEvent.update,
        schema: 'public',
        table: 'profiles',
        callback: (_) => controller.add(null),
      );
    }
    channel.subscribe((status, error) {
      switch (status) {
        case RealtimeSubscribeStatus.subscribed:
          controller.add(null);
        case RealtimeSubscribeStatus.channelError:
        case RealtimeSubscribeStatus.timedOut:
          controller.addError(const DirectConnectionException());
        case RealtimeSubscribeStatus.closed:
          break;
      }
    });
    controller.onCancel = () async {
      await _client.removeChannel(channel);
    };
  });

  @override
  Future<List<DirectContact>> contacts(String accountId) async {
    final rows = await _client
        .from('profiles')
        .select('id, display_name, avatar_url')
        .neq('id', accountId)
        .order('display_name')
        .order('id');
    return Future.wait(rows.map((row) => _contact(row, 'id')));
  }

  @override
  Future<List<DirectConversation>> inbox() async {
    final rows = await _client.rpc<List<dynamic>>('direct_inbox');
    List<DirectConversation> groups;
    try {
      groups = await _groups.inbox();
    } on PostgrestException catch (error) {
      if (error.code != 'PGRST202') rethrow;
      groups = const [];
    }
    final types = <String, String>{};
    final source = attachments;
    if (source != null && rows.isNotEmpty) {
      try {
        final previews = await _client.rpc<List<dynamic>>(
          'direct_inbox_attachment_types',
        );
        for (final row in previews) {
          types[row['conversation_id'] as String] =
              row['content_type'] as String;
        }
      } on PostgrestException catch (error) {
        if (error.code != 'PGRST202') rethrow;
        // Older databases can use their existing participant-scoped policies.
        await Future.wait(
          rows.map((row) async {
            final id = row['id'] as String;
            final message = await _client
                .from('messages')
                .select('id,deleted')
                .eq('conversation_id', id)
                .order('sequence', ascending: false)
                .limit(1)
                .maybeSingle();
            if (message == null || message['deleted'] == true) return;
            final previews = await source.forMessages(id, [
              message['id'] as String,
            ]);
            if (previews.isNotEmpty) {
              types[id] = previews.first.attachment.contentType;
            }
          }),
        );
      }
    }
    final direct = await Future.wait(
      rows
          .cast<Map<String, dynamic>>()
          .map(
            (row) async => DirectConversation(
              row['id'] as String,
              row['peer_id'] == _client.auth.currentUser?.id
                  ? DirectContact(
                      row['peer_id'] as String,
                      'Saved Messages',
                      null,
                    )
                  : await _contact(row, 'peer_id'),
              row['preview'] as String?,
              DateTime.parse(row['activity_at'] as String),
              row['unread_count'] as int,
              previewContentType: types[row['id'] as String],
            ),
          )
          .toList(),
    );
    return [...direct, ...groups]
      ..sort((a, b) => b.activityAt.compareTo(a.activityAt));
  }

  @override
  Future<Uint8List?> pickGroupPhoto() => _groups.pickGroupPhoto();

  @override
  Future<String> createGroup(String name, List<String> members) =>
      _groups.createGroup(name, members);

  @override
  Future<GroupDetails> groupDetails(String id) => _groups.groupDetails(id);

  @override
  Future<void> updateGroup(String id, String name, List<String> members) =>
      _groups.updateGroup(id, name, members);

  @override
  Future<void> updateGroupPhoto(String id, ProfilePhoto? photo) =>
      _groups.updateGroupPhoto(id, photo);

  @override
  Future<void> manageMember(
    String id,
    String target,
    GroupMemberAction action,
  ) => _groups.manageMember(id, target, action);

  @override
  Future<String> openDirect(String peerId) =>
      _client.rpc<String>('open_direct', params: {'peer_id': peerId});

  @override
  Future<List<DirectMessage>> messages(
    String conversationId, {
    int? before,
    int? after,
  }) async {
    var query = _client
        .from('messages')
        .select()
        .eq('conversation_id', conversationId);
    if (before != null) query = query.lt('sequence', before);
    if (after != null) query = query.gt('sequence', after);
    final rows = await query
        .order('sequence', ascending: after != null)
        .limit(30);
    final messages = rows.map(_message).toList();
    if (messages.isEmpty) return messages;
    final withReactions = withMessageReactions(
      messages,
      await reactions(
        conversationId,
        messages.map((message) => message.id).toList(),
      ),
    );
    final source = attachments;
    if (source == null) return withReactions;
    final attachmentRows = await source.forMessages(
      conversationId,
      messages.map((message) => message.id).toList(),
    );
    final byMessage = {
      for (final row in attachmentRows) row.messageId: row.attachment,
    };
    return List.unmodifiable(
      withReactions.map(
        (message) => message.copyWith(
          attachment: message.deleted ? null : byMessage[message.id],
        ),
      ),
    );
  }

  @override
  Future<DirectMessage> send(
    String conversationId,
    String messageId,
    String body,
  ) async {
    final row = await _client
        .rpc(
          'send_direct',
          params: {
            'thread_id': conversationId,
            'message_id': messageId,
            'message_body': body,
          },
        )
        .single();
    return _message(row);
  }

  @override
  Future<DirectMessage> sendReply(
    String conversationId,
    String messageId,
    String body,
    MessageReply reply,
  ) async {
    final row = await _client
        .rpc(
          'send_direct_reply',
          params: {
            'thread_id': conversationId,
            'message_id': messageId,
            'message_body': body,
            'reply_id': reply.id,
          },
        )
        .single();
    return _message(row);
  }

  @override
  Future<List<MessageReaction>> reactions(
    String conversationId,
    List<String> messageIds,
  ) async {
    if (messageIds.isEmpty) return [];
    final rows = await _client.rpc<List<dynamic>>(
      'direct_reactions',
      params: {'thread_id': conversationId, 'message_ids': messageIds},
    );
    return rows
        .cast<Map<String, dynamic>>()
        .map(
          (row) => MessageReaction(
            row['message_id'] as String,
            row['emoji'] as String,
            row['reaction_count'] as int,
            row['selected'] as bool,
          ),
        )
        .toList();
  }

  @override
  Future<List<MessageReaction>> setReaction(
    String conversationId,
    String messageId,
    String emoji,
    bool selected,
  ) async {
    await _client.rpc<void>(
      'set_direct_reaction',
      params: {
        'thread_id': conversationId,
        'target_id': messageId,
        'reaction_emoji': emoji,
        'is_selected': selected,
      },
    );
    return reactions(conversationId, [messageId]);
  }

  @override
  Future<DirectMessage> forwardMessage(
    String sourceConversationId,
    String sourceMessageId,
    String targetConversationId,
    String messageId,
  ) async {
    final actor = _client.auth.currentUser?.id;
    if (actor == null) throw const ForwardUnavailableException();
    final existing = await _client
        .from('messages')
        .select()
        .eq('id', messageId)
        .eq('conversation_id', targetConversationId)
        .eq('sender_id', actor)
        .eq('forwarded_source_id', sourceMessageId)
        .maybeSingle();
    if (existing != null) {
      return _forwardedMessage(targetConversationId, existing);
    }
    final attachmentRepository = attachments;
    if (attachmentRepository != null) {
      final rows = await attachmentRepository.forMessages(
        sourceConversationId,
        [sourceMessageId],
      );
      if (rows.isNotEmpty) {
        if (attachmentRepository is! ForwardAttachmentRepository) {
          throw const ForwardUnavailableException();
        }
        final attachment = rows.single.attachment;
        final cancellation = AttachmentCancellation();
        try {
          final bytes = await attachmentRepository.download(
            attachment: attachment,
            cancellation: cancellation,
            onProgress: (_, _) {},
          );
          await (attachmentRepository as ForwardAttachmentRepository)
              .uploadForward(
                conversationId: targetConversationId,
                attachmentId: messageId,
                sourceConversationId: sourceConversationId,
                sourceMessageId: sourceMessageId,
                file: PickedAttachment(
                  name: attachment.fileName,
                  contentType: attachment.contentType,
                  bytes: bytes,
                  width: attachment.width,
                  height: attachment.height,
                  preview: attachment.preview == null
                      ? null
                      : base64Decode(attachment.preview!),
                ),
                cancellation: cancellation,
                onProgress: (_, _) {},
              );
          final row = await _client
              .from('messages')
              .select()
              .eq('id', messageId)
              .single();
          return await _forwardedMessage(targetConversationId, row);
        } on Exception {
          try {
            await attachmentRepository.cancelUpload(
              conversationId: targetConversationId,
              attachmentId: messageId,
            );
          } on Exception {
            throw const ForwardUnavailableException();
          }
          throw const ForwardUnavailableException();
        }
      }
    }
    final row = await _client
        .rpc(
          'forward_direct_message',
          params: {
            'source_thread': sourceConversationId,
            'source_id': sourceMessageId,
            'target_thread': targetConversationId,
            'message_id': messageId,
          },
        )
        .single();
    return _message(row);
  }

  Future<DirectMessage> _forwardedMessage(
    String conversationId,
    Map<String, dynamic> row,
  ) async {
    final message = _message(row);
    final source = attachments;
    if (source == null) return message;
    final files = await source.forMessages(conversationId, [message.id]);
    return files.isEmpty
        ? message
        : message.copyWith(attachment: files.single.attachment);
  }

  @override
  Future<MessageSearchPage> searchMessages(
    String conversationId,
    String query, {
    int? before,
    bool cachedOnly = false,
  }) async {
    final rows = await _client.rpc<List<dynamic>>(
      'search_direct_messages',
      params: {
        'thread_id': conversationId,
        'search_text': query,
        'before_sequence': before,
      },
    );
    final messages = rows.cast<Map<String, dynamic>>().map(_message).toList();
    return MessageSearchPage(
      List.unmodifiable(messages.take(30)),
      messages.length > 30,
      MessageSearchSource.remote,
    );
  }

  @override
  Future<List<DirectMessage>> pinnedMessages(String conversationId) async {
    final rows = await _client.rpc<List<dynamic>>(
      'pinned_messages',
      params: {'thread_id': conversationId},
    );
    return rows.map((row) => _message(row as Map<String, dynamic>)).toList();
  }

  @override
  Future<void> setMessagePin(
    String conversationId,
    String messageId,
    bool pinned,
  ) => _client.rpc<void>(
    'update_message_pin',
    params: {
      'thread_id': conversationId,
      'target_id': messageId,
      'is_pinned': pinned,
    },
  );

  @override
  Future<List<String>> deletedMessageIds(String conversationId) async {
    final ids = <String>[];
    var offset = 0;
    while (true) {
      final rows = await _client
          .from('messages')
          .select('id')
          .eq('conversation_id', conversationId)
          .eq('deleted', true)
          .order('sequence')
          .range(offset, offset + 499);
      ids.addAll(rows.map((row) => row['id'] as String));
      if (rows.length < 500) return ids;
      offset += rows.length;
    }
  }

  @override
  Future<void> deleteMessage(String conversationId, String messageId) =>
      _client.rpc<void>(
        'delete_direct_message',
        params: {'thread_id': conversationId, 'target_id': messageId},
      );

  @override
  Future<int> peerReadSequence(String conversationId) => _client.rpc<int>(
    'direct_peer_read',
    params: {'thread_id': conversationId},
  );

  @override
  Future<void> markRead(String conversationId, int sequence) async {
    await _client.rpc<void>(
      'mark_direct_read',
      params: {'thread_id': conversationId, 'seen_sequence': sequence},
    );
  }

  @override
  Future<String> openSaved() => _client.rpc<String>('open_saved_messages');

  @override
  Future<DirectMessage> editText(String chatId, String id, String body) async {
    final row = await _client
        .rpc(
          'edit_chat_message',
          params: {'thread_id': chatId, 'target_id': id, 'new_body': body},
        )
        .single();
    return _message(row);
  }

  @override
  Future<List<ChatHit>> searchAll(ChatQuery query, {int? before}) async {
    final day = query.day;
    final rows = await _client.rpc<List<dynamic>>(
      'search_all_chats',
      params: {
        'term': query.term,
        'category': query.kind.name,
        'author': query.author,
        'since_time': day?.toUtc().toIso8601String(),
        'until_time': day == null
            ? null
            : DateTime(
                day.year,
                day.month,
                day.day + 1,
              ).toUtc().toIso8601String(),
        'cursor_sequence': before,
      },
    );
    return [
      for (final row in rows.cast<Map<String, dynamic>>())
        (chatId: row['conversation_id'] as String, message: _message(row)),
    ];
  }

  @override
  Stream<DirectMessage> edits(String chatId) => Stream.multi((sink) {
    final channel = _client
        .channel('edits:${identityHashCode(sink)}')
        .onPostgresChanges(
          event: PostgresChangeEvent.update,
          schema: 'public',
          table: 'messages',
          filter: PostgresChangeFilter(
            type: PostgresChangeFilterType.eq,
            column: 'conversation_id',
            value: chatId,
          ),
          callback: (payload) {
            final row = payload.newRecord;
            if (row['edited_at'] != null && row['deleted'] != true) {
              sink.add(_message(row));
            }
          },
        )
        .subscribe((status, error) {
          if (status == RealtimeSubscribeStatus.channelError ||
              status == RealtimeSubscribeStatus.timedOut) {
            sink.addError(const DirectConnectionException());
          }
        });
    sink.onCancel = () async {
      await _client.removeChannel(channel);
    };
  });

  @override
  Future<void> typing(String chatId, bool active) => _client.rpc<void>(
    'set_chat_typing',
    params: {'thread_id': chatId, 'active': active},
  );

  @override
  Stream<Set<String>> typingChats() => Stream.multi((sink) {
    final timers = <(String, String), Timer>{};
    void publish() => sink.add({for (final key in timers.keys) key.$1});
    final channel = _client
        .channel('typing:${identityHashCode(sink)}')
        .onPostgresChanges(
          event: PostgresChangeEvent.all,
          schema: 'public',
          table: 'chat_typing',
          callback: (payload) {
            final row = payload.newRecord;
            if (row.isEmpty ||
                row['account_id'] == _client.auth.currentUser?.id) {
              return;
            }
            final key = (
              row['conversation_id'] as String,
              row['account_id'] as String,
            );
            timers.remove(key)?.cancel();
            final until = DateTime.tryParse(row['expires_at'] as String);
            if (until != null && until.isAfter(DateTime.now())) {
              timers[key] = Timer(
                until.difference(DateTime.now()) > const Duration(seconds: 5)
                    ? const Duration(seconds: 5)
                    : until.difference(DateTime.now()),
                () {
                  timers.remove(key);
                  publish();
                },
              );
            }
            publish();
          },
        )
        .subscribe((status, error) {
          if (status == RealtimeSubscribeStatus.channelError ||
              status == RealtimeSubscribeStatus.timedOut) {
            sink.addError(const DirectConnectionException());
          }
        });
    sink.onCancel = () async {
      for (final timer in timers.values) {
        timer.cancel();
      }
      await _client.removeChannel(channel);
    };
  });

  Future<DirectContact> _contact(Map<String, dynamic> row, String id) async =>
      DirectContact(
        row[id] as String,
        row['display_name'] as String,
        await profilePhotoUrl(_client, row['avatar_url'] as String?),
      );

  DirectMessage _message(Map<String, dynamic> row) => DirectMessage(
    row['id'] as String,
    row['sequence'] as int,
    row['sender_id'] as String,
    row['body'] as String,
    DateTime.parse(row['sent_at'] as String),
    editedAt: DateTime.tryParse(row['edited_at'] as String? ?? ''),
    deleted: row['deleted'] as bool? ?? false,
    forwardedFrom: row['forwarded_from'] as String?,
    reply: row['reply_to_id'] == null
        ? null
        : MessageReply(
            row['reply_to_id'] as String,
            row['reply_sequence'] as int,
            row['reply_sender_id'] as String,
            row['reply_body'] as String,
            deleted: row['reply_deleted'] as bool? ?? false,
          ),
  );
}

final class DirectConnectionException implements Exception {
  const DirectConnectionException();
}
