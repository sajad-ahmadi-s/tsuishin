import 'dart:async';
import 'dart:typed_data';

import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:tsuishin/features/direct_messages/models/direct_message.dart';
import 'package:tsuishin/features/groups/data/group_repository.dart';
import 'package:tsuishin/features/groups/models/group_details.dart';
import 'package:tsuishin/features/profile/data/profile_photo_reference.dart';
import 'package:tsuishin/features/profile/logic/profile_photo_id.dart';
import 'package:tsuishin/features/profile/models/profile_photo.dart';

final class SupabaseGroupRepository
    implements GroupRepository, GroupDetailsUpdates {
  SupabaseGroupRepository(this._client);
  final SupabaseClient _client;
  static const _bucket = 'group-photos';
  static const _prefix = 'storage://group-photos/';
  final _photoUrls = <String, ({String url, DateTime expires})>{};

  Future<String?> _cachedPhoto(
    String? reference,
    Future<String?> Function() resolve,
  ) async {
    if (reference == null || !reference.startsWith('storage://')) {
      return reference;
    }
    final cached = _photoUrls[reference];
    if (cached != null && DateTime.now().isBefore(cached.expires)) {
      return cached.url;
    }
    final url = await resolve();
    if (url != null) {
      if (_photoUrls.length >= 256) _photoUrls.clear();
      _photoUrls[reference] = (
        url: url,
        expires: DateTime.now().add(const Duration(minutes: 45)),
      );
    }
    return url;
  }

  @override
  Stream<void> watchGroupDetails(String id) => Stream<void>.multi((controller) {
    final channel = _client.channel(
      'group-details:$id:${identityHashCode(controller)}',
    );
    channel.onPostgresChanges(
      event: PostgresChangeEvent.update,
      schema: 'public',
      table: 'conversations',
      filter: PostgresChangeFilter(
        type: PostgresChangeFilterType.eq,
        column: 'id',
        value: id,
      ),
      callback: (_) => controller.add(null),
    );
    channel.subscribe((status, error) {
      if (status == RealtimeSubscribeStatus.subscribed) controller.add(null);
    });
    // A removed member may no longer receive the conversation update.
    final timer = Timer.periodic(
      const Duration(seconds: 30),
      (_) => controller.add(null),
    );
    controller.onCancel = () async {
      timer.cancel();
      await _client.removeChannel(channel);
    };
  });

  Future<String?> photoUrl(String? reference) async {
    if (reference == null || !reference.startsWith(_prefix)) return reference;
    return _cachedPhoto(
      reference,
      () => _client.storage
          .from(_bucket)
          .createSignedUrl(reference.substring(_prefix.length), 3600),
    );
  }

  Future<List<DirectConversation>> inbox() async {
    final rows = await _client.rpc<List<dynamic>>('group_inbox');
    return Future.wait(
      rows.cast<Map<String, dynamic>>().map((row) async {
        final id = row['id'] as String;
        return DirectConversation(
          id,
          DirectContact(
            id,
            row['display_name'] as String,
            await photoUrl(row['avatar_url'] as String?),
          ),
          row['preview'] as String?,
          DateTime.parse(row['activity_at'] as String),
          row['unread_count'] as int,
          isGroup: true,
        );
      }),
    );
  }

  @override
  Future<Uint8List?> pickGroupPhoto() async {
    final file = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      maxWidth: 1024,
      maxHeight: 1024,
      imageQuality: 85,
      requestFullMetadata: false,
    );
    if (file == null) return null;
    if (await file.length() > 5 * 1024 * 1024) {
      throw const FormatException('Photo too large');
    }
    return file.readAsBytes();
  }

  @override
  Future<String> createGroup(String name, List<String> members) =>
      _client.rpc<String>(
        'create_group',
        params: {'group_title': name, 'member_ids': members},
      );

  @override
  Future<GroupDetails> groupDetails(String id) async {
    try {
      return await _readGroupDetails(id);
    } on PostgrestException catch (error) {
      if (error.code == '42501' || error.code == 'PGRST116') {
        throw const GroupAccessDeniedException();
      }
      rethrow;
    }
  }

  Future<GroupDetails> _readGroupDetails(String id) async {
    final conversation = await _client
        .from('conversations')
        .select('group_name,group_photo')
        .eq('id', id)
        .eq('is_group', true)
        .single();
    final rows = await _client.rpc<List<dynamic>>(
      'group_members_v2',
      params: {'thread_id': id},
    );
    final members = await Future.wait(
      rows.cast<Map<String, dynamic>>().map(
        (row) async => GroupMember(
          DirectContact(
            row['account_id'] as String,
            row['display_name'] as String,
            await _cachedPhoto(
              row['avatar_url'] as String?,
              () => profilePhotoUrl(_client, row['avatar_url'] as String?),
            ),
          ),
          row['is_owner'] as bool,
          isAdmin: row['is_admin'] as bool,
        ),
      ),
    );
    return GroupDetails(
      id,
      conversation['group_name'] as String,
      await photoUrl(conversation['group_photo'] as String?),
      members,
    );
  }

  @override
  Future<void> updateGroup(String id, String name, List<String> members) =>
      _client.rpc<void>(
        'update_group',
        params: {'thread_id': id, 'group_title': name, 'new_members': members},
      );

  @override
  Future<void> manageMember(
    String id,
    String target,
    GroupMemberAction action,
  ) => _client.rpc<void>(
    'manage_group_member',
    params: {'thread_id': id, 'target_id': target, 'action': action.name},
  );

  @override
  Future<void> updateGroupPhoto(String id, ProfilePhoto? photo) async {
    final old = await _client
        .from('conversations')
        .select('group_photo')
        .eq('id', id)
        .single();
    final reference = old['group_photo'] as String?;
    final previous = reference != null && reference.startsWith(_prefix)
        ? reference.substring(_prefix.length)
        : null;
    String? path;
    if (photo != null) {
      final extension = photo.format == ProfilePhotoFormat.jpeg
          ? 'jpg'
          : photo.format.name;
      path = '$id/${newProfilePhotoId()}.$extension';
      await _client.storage
          .from(_bucket)
          .uploadBinary(
            path,
            photo.bytes,
            fileOptions: FileOptions(contentType: 'image/${photo.format.name}'),
          );
    }
    try {
      await _client.rpc<void>(
        'set_group_photo',
        params: {'thread_id': id, 'object_path': path},
      );
    } on Exception {
      // The server may have committed before the response was interrupted.
      // If this read fails, leave the uploaded object intact.
      final current = await _client
          .from('conversations')
          .select('group_photo')
          .eq('id', id)
          .single();
      final expected = path == null ? null : '$_prefix$path';
      if (current['group_photo'] != expected) {
        if (path != null) await _client.storage.from(_bucket).remove([path]);
        rethrow;
      }
    }
    if (previous != null && previous != path) {
      await _client.storage.from(_bucket).remove([previous]);
    }
  }
}
