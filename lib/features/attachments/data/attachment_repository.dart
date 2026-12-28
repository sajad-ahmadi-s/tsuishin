import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:tsuishin/core/storage/local_account_cache.dart';
import 'package:http/http.dart' as http;
import 'package:file_picker/file_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:tsuishin/features/attachments/data/attachment_picker.dart';
import 'package:tsuishin/features/attachments/data/attachment_transport.dart';
import 'package:tsuishin/features/attachments/models/attachment_transfer.dart';
import 'package:tsuishin/features/attachments/models/picked_attachment.dart';
import 'package:tsuishin/features/direct_messages/models/direct_message.dart';
import 'package:tsuishin/features/profile/models/shared_attachments.dart';

abstract interface class AttachmentRepository {
  Future<PickedAttachment?> pick(AttachmentSource source);
  Future<PickedAttachment?> pickRecent(String id);
  Future<List<MessageAttachment>> forMessages(
    String conversationId,
    List<String> messageIds,
  );
  Future<String> upload({
    required String conversationId,
    required String attachmentId,
    required PickedAttachment file,
    required AttachmentCancellation cancellation,
    required AttachmentProgress onProgress,
  });
  Future<Uint8List> download({
    required DirectAttachment attachment,
    required AttachmentCancellation cancellation,
    required AttachmentProgress onProgress,
  });
  Future<Uint8List> downloadForPreview({
    required String requestId,
    required DirectAttachment attachment,
    required AttachmentProgress onProgress,
  });
  void cancelPreview(String requestId);
  Future<void> save({required String fileName, required Uint8List bytes});
  Future<AttachmentCancelResult> cancelUpload({
    required String conversationId,
    required String attachmentId,
    PickedAttachment? file,
  });
  Future<void> cleanupDeleted({
    required String conversationId,
    required String attachmentId,
  });
  Future<void> cleanupExpired();
}

abstract interface class MultipleAttachmentPicker {
  Future<List<PickedAttachment>> pickFiles();
}

abstract interface class ForwardAttachmentRepository {
  Future<String> uploadForward({
    required String conversationId,
    required String attachmentId,
    required String sourceConversationId,
    required String sourceMessageId,
    required PickedAttachment file,
    required AttachmentCancellation cancellation,
    required AttachmentProgress onProgress,
  });
}

abstract interface class AttachmentImageCache {
  Uint8List? cachedImage(DirectAttachment attachment);
}

final class SupabaseAttachmentRepository
    implements
        AttachmentRepository,
        ForwardAttachmentRepository,
        MultipleAttachmentPicker,
        AttachmentImageCache,
        ConversationSnapshotReader,
        SharedAttachmentCache,
        SharedAttachmentRepository {
  SupabaseAttachmentRepository(
    this._client,
    this._picker,
    this._http, {
    this.localCache,
  });

  final SupabaseClient _client;
  final AttachmentPicker _picker;
  final http.Client _http;
  final LocalAccountCache? localCache;
  final _activeUploads = <String, _ActiveUpload>{};
  final _previewDownloads = <String, AttachmentCancellation>{};
  final _imageCache = <String, Uint8List>{};
  String? _cacheAccountId;
  int _cachedBytes = 0;

  void _selectCacheAccount(String? accountId) {
    if (_cacheAccountId == accountId) return;
    _imageCache.clear();
    _cachedBytes = 0;
    _cacheAccountId = accountId;
  }

  void _cacheImage(String path, Uint8List bytes, String accountId) {
    _selectCacheAccount(_client.auth.currentSession?.user.id);
    if (_cacheAccountId != accountId) return;
    const limit = 40 * 1024 * 1024;
    final existing = _imageCache.remove(path);
    if (existing != null) _cachedBytes -= existing.length;
    if (bytes.length > limit) return;
    while (_cachedBytes + bytes.length > limit && _imageCache.isNotEmpty) {
      final first = _imageCache.keys.first;
      _cachedBytes -= _imageCache.remove(first)!.length;
    }
    _imageCache[path] = bytes;
    _cachedBytes += bytes.length;
  }

  @override
  Uint8List? cachedImage(DirectAttachment attachment) {
    final accountId = _client.auth.currentSession?.user.id;
    _selectCacheAccount(accountId);
    if (accountId == null) return null;
    final cached = _imageCache.remove(attachment.objectPath);
    if (cached != null) _imageCache[attachment.objectPath] = cached;
    return cached;
  }

  @override
  Future<Uint8List> downloadForPreview({
    required String requestId,
    required DirectAttachment attachment,
    required AttachmentProgress onProgress,
  }) async {
    final accountId = _client.auth.currentSession?.user.id;
    _selectCacheAccount(accountId);
    if (accountId == null) {
      throw const AttachmentTransferException(
        AttachmentTransferFailure.unauthenticated,
      );
    }
    final cached = cachedImage(attachment);
    if (cached != null) return cached;
    if (_previewDownloads.containsKey(requestId)) {
      throw const AttachmentTransferException(
        AttachmentTransferFailure.unavailable,
      );
    }
    final cancellation = AttachmentCancellation();
    _previewDownloads[requestId] = cancellation;
    try {
      final bytes = await download(
        attachment: attachment,
        cancellation: cancellation,
        onProgress: onProgress,
      );
      if (attachment.contentType.startsWith('image/')) {
        _cacheImage(attachment.objectPath, bytes, accountId);
      }
      return bytes;
    } finally {
      if (identical(_previewDownloads[requestId], cancellation)) {
        _previewDownloads.remove(requestId);
      }
    }
  }

  @override
  void cancelPreview(String requestId) =>
      _previewDownloads.remove(requestId)?.cancel();

  @override
  Future<void> save({
    required String fileName,
    required Uint8List bytes,
  }) async {
    await FilePicker.saveFile(fileName: fileName, bytes: bytes);
  }

  @override
  Future<List<PickedAttachment>> pickFiles() => _picker.pickFiles();

  @override
  Future<PickedAttachment?> pick(AttachmentSource source) =>
      _picker.pick(source);

  @override
  Future<PickedAttachment?> pickRecent(String id) => _picker.pickRecent(id);

  @override
  Future<void>? restoreConversation(String id) {
    final account = _client.auth.currentSession?.user.id;
    return account == null ? null : localCache?.snapshot(account, id)?.pending;
  }

  @override
  List<SharedAttachment>? cachedSharedAttachments(
    String conversationId,
    SharedAttachmentCategory category, {
    required int limit,
  }) {
    final account = _client.auth.currentSession?.user.id;
    if (account == null) return null;
    return localCache?.snapshot(account, conversationId)?.pages[(
      category,
      limit,
    )];
  }

  @override
  Future<List<SharedAttachment>> sharedAttachments(
    String conversationId,
    SharedAttachmentCategory category, {
    required int offset,
    required int limit,
  }) async {
    final accountId = _client.auth.currentSession?.user.id;
    if (accountId == null || offset < 0 || limit < 1) {
      throw const AttachmentTransferException(
        AttachmentTransferFailure.unauthenticated,
      );
    }
    try {
      final snapshot = offset == 0
          ? localCache?.snapshot(accountId, conversationId)
          : null;
      var query = _client
          .from('direct_attachments')
          .select(
            'id,object_path,file_name,content_type,size_bytes,width,height,preview,messages!inner(sent_at)',
          )
          .eq('conversation_id', conversationId)
          .not('message_id', 'is', null);
      query = switch (category) {
        SharedAttachmentCategory.photos => query.like(
          'content_type',
          'image/%',
        ),
        SharedAttachmentCategory.music => query.inFilter(
          'content_type',
          sharedMusicTypes,
        ),
        SharedAttachmentCategory.files =>
          query
              .not('content_type', 'like', 'image/%')
              .not('content_type', 'in', '(${sharedMusicTypes.join(',')})'),
      };
      final rows = await query
          .order('created_at', ascending: false)
          .order('id', ascending: false)
          .range(offset, offset + limit - 1);
      if (_client.auth.currentSession?.user.id != accountId) {
        throw const AttachmentTransferException(
          AttachmentTransferFailure.unauthenticated,
        );
      }
      final items = List<SharedAttachment>.unmodifiable(
        rows.map((row) {
          final message = row['messages'] as Map<String, dynamic>;
          return SharedAttachment(
            row['id'] as String,
            DirectAttachment(
              objectPath: row['object_path'] as String,
              fileName: row['file_name'] as String,
              contentType: row['content_type'] as String,
              sizeBytes: row['size_bytes'] as int,
              width: row['width'] as int?,
              height: row['height'] as int?,
              preview: row['preview'] as String?,
            ),
            DateTime.parse(message['sent_at'] as String),
          );
        }),
      );
      if (snapshot != null) {
        snapshot.pages[(category, limit)] = items;
        await localCache!.saveSnapshot(accountId, conversationId, snapshot);
        if (_client.auth.currentSession?.user.id != accountId) {
          throw const AttachmentTransferException(
            AttachmentTransferFailure.unauthenticated,
          );
        }
      }
      return items;
    } on AttachmentTransferException {
      rethrow;
    } on Exception {
      throw const AttachmentTransferException(
        AttachmentTransferFailure.unavailable,
      );
    }
  }

  @override
  Future<List<MessageAttachment>> forMessages(
    String conversationId,
    List<String> messageIds,
  ) async {
    if (messageIds.isEmpty) return const [];
    final session = _client.auth.currentSession;
    if (session == null) {
      throw const AttachmentTransferException(
        AttachmentTransferFailure.unauthenticated,
      );
    }
    try {
      final rows = await _client
          .from('direct_attachments')
          .select(
            'message_id,object_path,file_name,content_type,size_bytes,width,height,preview',
          )
          .eq('conversation_id', conversationId)
          .inFilter('message_id', messageIds);
      if (_client.auth.currentSession?.user.id != session.user.id) {
        throw const AttachmentTransferException(
          AttachmentTransferFailure.unauthenticated,
        );
      }
      return List.unmodifiable(
        rows.map(
          (row) => MessageAttachment(
            row['message_id'] as String,
            DirectAttachment(
              objectPath: row['object_path'] as String,
              fileName: row['file_name'] as String,
              contentType: row['content_type'] as String,
              sizeBytes: row['size_bytes'] as int,
              width: row['width'] as int?,
              height: row['height'] as int?,
              preview: row['preview'] as String?,
            ),
          ),
        ),
      );
    } on AttachmentTransferException {
      rethrow;
    } on Exception {
      throw const AttachmentTransferException(
        AttachmentTransferFailure.unavailable,
      );
    }
  }

  @override
  Future<String> upload({
    required String conversationId,
    required String attachmentId,
    required PickedAttachment file,
    required AttachmentCancellation cancellation,
    required AttachmentProgress onProgress,
  }) => _upload(
    conversationId: conversationId,
    attachmentId: attachmentId,
    file: file,
    cancellation: cancellation,
    onProgress: onProgress,
  );

  @override
  Future<String> uploadForward({
    required String conversationId,
    required String attachmentId,
    required String sourceConversationId,
    required String sourceMessageId,
    required PickedAttachment file,
    required AttachmentCancellation cancellation,
    required AttachmentProgress onProgress,
  }) => _upload(
    conversationId: conversationId,
    attachmentId: attachmentId,
    file: file,
    cancellation: cancellation,
    onProgress: onProgress,
    source: (conversationId: sourceConversationId, messageId: sourceMessageId),
  );

  Future<String> _upload({
    required String conversationId,
    required String attachmentId,
    required PickedAttachment file,
    required AttachmentCancellation cancellation,
    required AttachmentProgress onProgress,
    ({String conversationId, String messageId})? source,
  }) async {
    final session = _client.auth.currentSession;
    if (session == null) {
      throw const AttachmentTransferException(
        AttachmentTransferFailure.unauthenticated,
      );
    }
    if (cancellation.isCancelled) {
      throw const AttachmentTransferException(
        AttachmentTransferFailure.cancelled,
      );
    }
    if (_activeUploads.containsKey(attachmentId)) {
      throw const AttachmentTransferException(
        AttachmentTransferFailure.unavailable,
      );
    }
    final active = _ActiveUpload(conversationId, session.user.id, cancellation);
    _activeUploads[attachmentId] = active;
    final accountEvents = _client.auth.onAuthStateChange.listen((event) {
      if (event.session?.user.id != session.user.id) cancellation.cancel();
    });
    try {
      final path = await _client.rpc<String>(
        'reserve_direct_attachment',
        params: {
          'thread_id': conversationId,
          'attachment_id': attachmentId,
          'name': file.name,
          'mime': file.contentType,
          'bytes': file.bytes.length,
        },
      );
      final expectedPath = '$conversationId/${session.user.id}/$attachmentId';
      if (path != expectedPath) {
        throw const AttachmentTransferException(
          AttachmentTransferFailure.invalidResponse,
        );
      }
      if (file.contentType.startsWith('image/')) {
        _cacheImage(expectedPath, file.bytes, session.user.id);
      }
      if (file.width != null &&
          file.height != null &&
          file.width! > 0 &&
          file.height! > 0) {
        await _client.rpc<void>(
          'set_direct_attachment_dimensions',
          params: {
            'thread_id': conversationId,
            'attachment_id': attachmentId,
            'image_width': file.width,
            'image_height': file.height,
          },
        );
      }
      final preview = file.preview;
      if (preview != null &&
          preview.isNotEmpty &&
          preview.length <= 98304 &&
          file.contentType.startsWith('image/')) {
        await _client.rpc<void>(
          'set_direct_attachment_preview',
          params: {
            'thread_id': conversationId,
            'attachment_id': attachmentId,
            'image_preview': base64Encode(preview),
          },
        );
      }
      if (cancellation.isCancelled ||
          _client.auth.currentSession?.user.id != session.user.id) {
        throw const AttachmentTransferException(
          AttachmentTransferFailure.cancelled,
        );
      }
      final transport = _transport(session.accessToken);
      await transport.upload(
        objectPath: path,
        file: file,
        cancellation: cancellation,
        onProgress: onProgress,
      );
      if (cancellation.isCancelled) {
        throw const AttachmentTransferException(
          AttachmentTransferFailure.cancelled,
        );
      }
      if (_client.auth.currentSession?.user.id != session.user.id) {
        throw const AttachmentTransferException(
          AttachmentTransferFailure.unauthenticated,
        );
      }
      final row = await _client
          .rpc(
            source != null
                ? 'finish_forwarded_attachment'
                : file.caption != null
                ? 'finish_direct_attachment_with_caption'
                : 'finish_direct_attachment',
            params: {
              'thread_id': conversationId,
              'attachment_id': attachmentId,
              if (source == null && file.caption != null)
                'caption': file.caption,
              if (source != null) 'source_thread': source.conversationId,
              if (source != null) 'source_id': source.messageId,
            },
          )
          .single();
      if (row['id'] != attachmentId) {
        throw const AttachmentTransferException(
          AttachmentTransferFailure.invalidResponse,
        );
      }
      await localCache?.saveAttachment(
        session.user.id,
        expectedPath,
        file.bytes,
      );
      return attachmentId;
    } on AttachmentTransferException {
      rethrow;
    } on Exception {
      throw AttachmentTransferException(
        cancellation.isCancelled
            ? AttachmentTransferFailure.cancelled
            : AttachmentTransferFailure.unavailable,
      );
    } finally {
      try {
        await accountEvents.cancel();
      } finally {
        _activeUploads.remove(attachmentId);
        active.settled.complete();
      }
    }
  }

  @override
  Future<Uint8List> download({
    required DirectAttachment attachment,
    required AttachmentCancellation cancellation,
    required AttachmentProgress onProgress,
  }) async {
    final session = _client.auth.currentSession;
    if (session == null) {
      throw const AttachmentTransferException(
        AttachmentTransferFailure.unauthenticated,
      );
    }
    final accountEvents = _client.auth.onAuthStateChange.listen((event) {
      if (event.session?.user.id != session.user.id) cancellation.cancel();
    });
    try {
      final cached = await localCache?.attachment(
        session.user.id,
        attachment.objectPath,
      );
      if (cancellation.isCancelled) {
        throw const AttachmentTransferException(
          AttachmentTransferFailure.cancelled,
        );
      }
      if (_client.auth.currentSession?.user.id != session.user.id) {
        throw const AttachmentTransferException(
          AttachmentTransferFailure.unauthenticated,
        );
      }
      if (cached != null && cached.length == attachment.sizeBytes) {
        onProgress(cached.length, cached.length);
        return cached;
      }
      final bytes = await _transport(session.accessToken).download(
        objectPath: attachment.objectPath,
        expectedSize: attachment.sizeBytes,
        cancellation: cancellation,
        onProgress: onProgress,
      );
      if (_client.auth.currentSession?.user.id != session.user.id) {
        throw const AttachmentTransferException(
          AttachmentTransferFailure.unauthenticated,
        );
      }
      await localCache?.saveAttachment(
        session.user.id,
        attachment.objectPath,
        bytes,
      );
      if (cancellation.isCancelled) {
        throw const AttachmentTransferException(
          AttachmentTransferFailure.cancelled,
        );
      }
      if (_client.auth.currentSession?.user.id != session.user.id) {
        throw const AttachmentTransferException(
          AttachmentTransferFailure.unauthenticated,
        );
      }
      return bytes;
    } finally {
      await accountEvents.cancel();
    }
  }

  @override
  Future<AttachmentCancelResult> cancelUpload({
    required String conversationId,
    required String attachmentId,
    PickedAttachment? file,
  }) async {
    final session = _client.auth.currentSession;
    if (session == null) {
      throw const AttachmentTransferException(
        AttachmentTransferFailure.unauthenticated,
      );
    }
    final active = _activeUploads[attachmentId];
    if (active != null) {
      if (active.conversationId != conversationId ||
          active.accountId != session.user.id) {
        throw const AttachmentTransferException(
          AttachmentTransferFailure.unauthenticated,
        );
      }
      active.cancellation.cancel();
      await active.settled.future;
      if (_client.auth.currentSession?.user.id != session.user.id) {
        throw const AttachmentTransferException(
          AttachmentTransferFailure.unauthenticated,
        );
      }
    }
    final path = '$conversationId/${session.user.id}/$attachmentId';
    try {
      final params = {
        'thread_id': conversationId,
        'attachment_id': attachmentId,
      };
      if (await _client.rpc<bool>(
        'direct_attachment_published',
        params: params,
      )) {
        return AttachmentCancelResult.alreadySent;
      }
      if (_client.auth.currentSession?.user.id != session.user.id) {
        throw const AttachmentTransferException(
          AttachmentTransferFailure.unauthenticated,
        );
      }
      if (file != null) {
        final reservedPath = await _client.rpc<String>(
          'reserve_direct_attachment',
          params: {
            ...params,
            'name': file.name,
            'mime': file.contentType,
            'bytes': file.bytes.length,
          },
        );
        if (reservedPath != path) {
          throw const AttachmentTransferException(
            AttachmentTransferFailure.invalidResponse,
          );
        }
      }
      if (_client.auth.currentSession?.user.id != session.user.id) {
        throw const AttachmentTransferException(
          AttachmentTransferFailure.unauthenticated,
        );
      }
      final claimedPath = await _client.rpc<String>(
        'claim_direct_attachment_cleanup',
        params: params,
      );
      if (claimedPath != path) {
        throw const AttachmentTransferException(
          AttachmentTransferFailure.invalidResponse,
        );
      }
      if (_client.auth.currentSession?.user.id != session.user.id) {
        throw const AttachmentTransferException(
          AttachmentTransferFailure.unauthenticated,
        );
      }
      await _client.storage.from('direct-attachments').remove([path]);
      if (_client.auth.currentSession?.user.id != session.user.id) {
        throw const AttachmentTransferException(
          AttachmentTransferFailure.unauthenticated,
        );
      }
      await _client.rpc<void>('cancel_direct_attachment', params: params);
      return AttachmentCancelResult.cancelled;
    } on AttachmentTransferException {
      rethrow;
    } on Exception {
      if (_client.auth.currentSession?.user.id == session.user.id) {
        try {
          if (await _client.rpc<bool>(
            'direct_attachment_published',
            params: {
              'thread_id': conversationId,
              'attachment_id': attachmentId,
            },
          )) {
            return AttachmentCancelResult.alreadySent;
          }
        } on Exception {
          throw const AttachmentTransferException(
            AttachmentTransferFailure.unavailable,
          );
        }
      }
      throw const AttachmentTransferException(
        AttachmentTransferFailure.unavailable,
      );
    }
  }

  AttachmentTransport _transport(String token) => AttachmentTransport(
    Uri.parse(_client.storage.url),
    _client.storage.headers['apikey'] ?? '',
    token,
    _http,
  );

  @override
  Future<void> cleanupDeleted({
    required String conversationId,
    required String attachmentId,
  }) async {
    final session = _client.auth.currentSession;
    if (session == null) {
      throw const AttachmentTransferException(
        AttachmentTransferFailure.unauthenticated,
      );
    }
    try {
      final response = await _client.functions.invoke(
        'cleanup-direct-attachment',
        body: {'threadId': conversationId, 'attachmentId': attachmentId},
      );
      if (_client.auth.currentSession?.user.id != session.user.id) {
        throw const AttachmentTransferException(
          AttachmentTransferFailure.unauthenticated,
        );
      }
      if (response.status != 204) {
        throw const AttachmentTransferException(
          AttachmentTransferFailure.unavailable,
        );
      }
      await localCache?.removeAttachment(session.user.id, attachmentId);
    } on AttachmentTransferException {
      rethrow;
    } on Exception {
      throw const AttachmentTransferException(
        AttachmentTransferFailure.unavailable,
      );
    }
  }

  @override
  Future<void> cleanupExpired() async {
    final accountId = _client.auth.currentSession?.user.id;
    if (accountId == null) {
      throw const AttachmentTransferException(
        AttachmentTransferFailure.unauthenticated,
      );
    }
    try {
      while (true) {
        final rows = await _client.rpc<List<dynamic>>(
          'direct_attachment_cleanup_candidates',
        );
        if (_client.auth.currentSession?.user.id != accountId) {
          throw const AttachmentTransferException(
            AttachmentTransferFailure.unauthenticated,
          );
        }
        for (final row in rows) {
          await cleanupDeleted(
            conversationId: row['thread_id'] as String,
            attachmentId: row['attachment_id'] as String,
          );
        }
        if (rows.length < 50) return;
      }
    } on AttachmentTransferException {
      rethrow;
    } on Exception {
      throw const AttachmentTransferException(
        AttachmentTransferFailure.unavailable,
      );
    }
  }
}

final class _ActiveUpload {
  _ActiveUpload(this.conversationId, this.accountId, this.cancellation);

  final String conversationId;
  final String accountId;
  final AttachmentCancellation cancellation;
  final settled = Completer<void>();
}
