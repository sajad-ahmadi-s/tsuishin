import 'dart:async';
import 'dart:io';

import 'package:drift/native.dart';
import 'package:tsuishin/core/storage/local_account_cache.dart';
import 'package:tsuishin/core/storage/local_account_database.dart';
import 'package:tsuishin/features/profile/cubit/shared_attachments_cubit.dart';
import 'package:tsuishin/features/profile/models/shared_attachments.dart';

import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:tsuishin/features/attachments/data/attachment_picker.dart';
import 'package:tsuishin/features/attachments/data/attachment_repository.dart';
import 'package:tsuishin/features/attachments/models/attachment_transfer.dart';
import 'package:tsuishin/features/attachments/models/picked_attachment.dart';
import 'package:tsuishin/features/direct_messages/data/supabase_direct_message_repository.dart';
import 'package:tsuishin/features/direct_messages/models/direct_message.dart';

const threadId = '11111111-1111-4111-8111-111111111111';
const userId = '22222222-2222-4222-8222-222222222222';
const attachmentId = '33333333-3333-4333-8333-333333333333';
const objectPath = '$threadId/$userId/$attachmentId';

void main() {
  test(
    'shared pages survive restart and render before the server responds',
    () async {
      final directory = await Directory.systemTemp.createTemp('shared-cache-');
      addTearDown(() => directory.delete(recursive: true));
      LocalAccountCache open() => LocalAccountCache(
        (id) => LocalAccountDatabase.testing(
          NativeDatabase(File('${directory.path}/$id.sqlite')),
        ),
      );
      Completer<void>? response;
      final client = MockClient((request) async {
        final files = request.url.query.contains('not.like');
        final music =
            request.url.queryParameters['content_type']?.startsWith('in.') ??
            false;
        if (response case final gate?) await gate.future;
        return http.Response(
          jsonEncode(
            response != null
                ? []
                : [
                    {
                      'id': attachmentId,
                      'object_path': objectPath,
                      'file_name': files
                          ? 'note.txt'
                          : music
                          ? 'song.mp3'
                          : 'image.jpg',
                      'content_type': files
                          ? 'text/plain'
                          : music
                          ? 'audio/mpeg'
                          : 'image/jpeg',
                      'size_bytes': 3,
                      'preview': 'AQID',
                      'messages': {'sent_at': '2026-01-01T00:00:00Z'},
                    },
                  ],
          ),
          200,
          headers: {'content-type': 'application/json'},
          request: request,
        );
      });
      final supabase = SupabaseClient(
        'http://localhost:1234',
        'fixture-key',
        httpClient: client,
      );
      await supabase.auth.setInitialSession(
        jsonEncode({
          'access_token': 'fixture-token',
          'token_type': 'bearer',
          'user': {'id': userId},
        }),
      );
      addTearDown(() async {
        await supabase.dispose();
        client.close();
      });
      final first = open();
      SupabaseAttachmentRepository repository(LocalAccountCache cache) =>
          SupabaseAttachmentRepository(
            supabase,
            AttachmentPicker(),
            client,
            localCache: cache,
          );
      final source = repository(first);
      await Future.wait([
        for (final category in SharedAttachmentCategory.values)
          source.sharedAttachments(threadId, category, offset: 0, limit: 40),
        source.sharedAttachments(
          threadId,
          SharedAttachmentCategory.music,
          offset: 0,
          limit: 1,
        ),
      ]);
      await first.closeAccount(userId);
      final reopened = open();
      addTearDown(() => reopened.closeAccount(userId));
      final restored = repository(reopened);
      response = Completer<void>();
      final cubit = SharedAttachmentsCubit(restored, threadId);
      addTearDown(cubit.close);
      final refresh = cubit.start();
      final cached = await cubit.stream.firstWhere(
        (s) => s.status == SharedAttachmentsStatus.refreshing,
      );
      expect(cached.items.single.attachment.preview, 'AQID');
      expect(cached.items.single.sentAt, DateTime.utc(2026));
      expect(cached.hasMusic, isTrue);
      expect(
        restored
            .cachedSharedAttachments(
              threadId,
              SharedAttachmentCategory.files,
              limit: 40,
            )!
            .single
            .attachment
            .fileName,
        'note.txt',
      );
      expect(
        restored
            .cachedSharedAttachments(
              threadId,
              SharedAttachmentCategory.music,
              limit: 40,
            )!
            .single
            .attachment
            .fileName,
        'song.mp3',
      );
      response.complete();
      await refresh;
      expect(cubit.state.items, isEmpty);
      final stale = reopened.snapshot(userId, threadId)!;
      await reopened.retainConversations(userId, {});
      await reopened.saveSnapshot(userId, threadId, stale);
      final removed = reopened.snapshot(userId, threadId)!;
      await removed.pending;
      expect(removed.pages, isEmpty);
    },
  );

  test(
    'inbox photo previews work before the optional query is installed',
    () async {
      final client = MockClient((request) async {
        final path = request.url.path;
        Object body;
        var status = 200;
        if (path.endsWith('/rpc/direct_inbox')) {
          body = [
            {
              'id': threadId,
              'peer_id': userId,
              'display_name': 'Mina',
              'avatar_url': null,
              'preview': 'generated.jpg',
              'activity_at': '2026-01-01T00:00:00Z',
              'unread_count': 0,
            },
          ];
        } else if (path.endsWith('/rpc/group_inbox')) {
          body = [];
        } else if (path.endsWith('/rpc/direct_inbox_attachment_types')) {
          status = 404;
          body = {'code': 'PGRST202', 'message': 'function unavailable'};
        } else if (path.endsWith('/messages')) {
          body = {'id': attachmentId, 'deleted': false};
        } else if (path.endsWith('/direct_attachments')) {
          body = [
            {
              'message_id': attachmentId,
              'object_path': objectPath,
              'file_name': 'generated.jpg',
              'content_type': 'image/jpeg',
              'size_bytes': 3,
            },
          ];
        } else {
          fail('Unexpected request: $path');
        }
        return http.Response(
          jsonEncode(body),
          status,
          headers: {'content-type': 'application/json'},
          request: request,
        );
      });
      final supabase = SupabaseClient(
        'http://localhost:1234',
        'fixture-key',
        httpClient: client,
      );
      await supabase.auth.setInitialSession(
        jsonEncode({
          'access_token': 'fixture-token',
          'token_type': 'bearer',
          'user': {'id': userId},
        }),
      );
      addTearDown(() async {
        await supabase.dispose();
        client.close();
      });
      final attachments = SupabaseAttachmentRepository(
        supabase,
        AttachmentPicker(),
        client,
      );
      final repository = SupabaseDirectMessageRepository(
        supabase,
        attachments: attachments,
      );
      expect(
        (await repository.inbox()).single.previewContentType,
        'image/jpeg',
      );
    },
  );

  test('reserves, uploads and finalizes with a stable ID on retries', () async {
    var uploaded = false;
    var finishCalls = 0;
    var dimensionCalls = 0;
    var previewCalls = 0;
    var downloads = 0;
    final finishStarted = Completer<void>();
    final finishGate = Completer<void>();
    final client = MockClient((request) async {
      final path = request.url.path;
      if (path.endsWith('/rpc/reserve_direct_attachment')) {
        final payload = jsonDecode(request.body) as Map<String, dynamic>;
        expect(payload['attachment_id'], attachmentId);
        expect(payload['thread_id'], threadId);
        return http.Response(
          jsonEncode(objectPath),
          200,
          headers: {'content-type': 'application/json'},
          request: request,
        );
      }
      if (path.endsWith('/rpc/finish_direct_attachment')) {
        finishCalls++;
        if (finishCalls == 1) {
          finishStarted.complete();
          await finishGate.future;
        }
        return http.Response(
          jsonEncode({'id': attachmentId}),
          200,
          headers: {'content-type': 'application/json'},
          request: request,
        );
      }
      if (path.endsWith('/rpc/set_direct_attachment_dimensions')) {
        final payload = jsonDecode(request.body) as Map<String, dynamic>;
        expect(payload['image_width'], 400);
        expect(payload['image_height'], 600);
        dimensionCalls++;
        return http.Response('', 204, request: request);
      }
      if (path.endsWith('/rpc/set_direct_attachment_preview')) {
        final payload = jsonDecode(request.body) as Map<String, dynamic>;
        expect(payload['image_preview'], 'AQID');
        previewCalls++;
        return http.Response('', 204, request: request);
      }
      if (path.endsWith('/object/direct-attachments/$objectPath')) {
        if (request.method == 'GET') {
          downloads++;
          return http.Response('', 403);
        }
        if (uploaded) return http.Response('', 409);
        uploaded = true;
        expect(request.bodyBytes, [1, 2, 3]);
        return http.Response('', 200);
      }
      fail('Unexpected request: ${request.method} $path');
    });
    final supabase = SupabaseClient(
      'http://localhost:1234',
      'fixture-key',
      httpClient: client,
    );
    await supabase.auth.setInitialSession(
      jsonEncode({
        'access_token': 'fixture-token',
        'token_type': 'bearer',
        'user': {'id': userId},
      }),
    );
    addTearDown(() async {
      await supabase.dispose();
      client.close();
    });
    final repository = SupabaseAttachmentRepository(
      supabase,
      AttachmentPicker(),
      client,
    );
    final file = PickedAttachment(
      name: 'photo.png',
      contentType: 'image/png',
      bytes: Uint8List.fromList([1, 2, 3]),
      width: 400,
      height: 600,
      preview: Uint8List.fromList([1, 2, 3]),
    );
    Future<String> upload() => repository.upload(
      conversationId: threadId,
      attachmentId: attachmentId,
      file: file,
      cancellation: AttachmentCancellation(),
      onProgress: (_, _) {},
    );
    final firstUpload = upload();
    await finishStarted.future;
    final result = await repository.downloadForPreview(
      requestId: 'preview',
      attachment: const DirectAttachment(
        objectPath: objectPath,
        fileName: 'photo.png',
        contentType: 'image/png',
        sizeBytes: 3,
      ),
      onProgress: (_, _) {},
    );
    expect(result, [1, 2, 3]);
    finishGate.complete();
    expect(await firstUpload, attachmentId);
    expect(await upload(), attachmentId);
    expect(finishCalls, 2);
    expect(dimensionCalls, 2);
    expect(previewCalls, 2);
    await supabase.auth.setInitialSession(
      jsonEncode({
        'access_token': 'other-token',
        'token_type': 'bearer',
        'user': {'id': '44444444-4444-4444-8444-444444444444'},
      }),
    );
    await expectLater(
      repository.downloadForPreview(
        requestId: 'other-account',
        attachment: const DirectAttachment(
          objectPath: objectPath,
          fileName: 'photo.png',
          contentType: 'image/png',
          sizeBytes: 3,
        ),
        onProgress: (_, _) {},
      ),
      throwsA(isA<AttachmentTransferException>()),
    );
    expect(downloads, 1);
  });

  test('a pre-cancelled transfer does not contact the backend', () async {
    final client = MockClient(
      (request) async => fail('Unexpected backend request'),
    );
    final supabase = SupabaseClient(
      'http://localhost:1234',
      'fixture-key',
      httpClient: client,
    );
    await supabase.auth.setInitialSession(
      jsonEncode({
        'access_token': 'fixture-token',
        'token_type': 'bearer',
        'user': {'id': userId},
      }),
    );
    addTearDown(() async {
      await supabase.dispose();
      client.close();
    });
    final cancellation = AttachmentCancellation()..cancel();
    final repository = SupabaseAttachmentRepository(
      supabase,
      AttachmentPicker(),
      client,
    );
    await expectLater(
      repository.upload(
        conversationId: threadId,
        attachmentId: attachmentId,
        file: PickedAttachment(
          name: 'file.bin',
          contentType: 'application/octet-stream',
          bytes: Uint8List(1),
        ),
        cancellation: cancellation,
        onProgress: (_, _) {},
      ),
      throwsA(
        isA<AttachmentTransferException>().having(
          (e) => e.reason,
          'reason',
          AttachmentTransferFailure.cancelled,
        ),
      ),
    );
  });
  test(
    'switching accounts cancels an upload before it transfers bytes',
    () async {
      final gate = Completer<void>();
      final requested = Completer<void>();
      var uploads = 0;
      final client = MockClient((request) async {
        if (request.url.path.endsWith('/rpc/reserve_direct_attachment')) {
          requested.complete();
          await gate.future;
          return http.Response(
            jsonEncode(objectPath),
            200,
            headers: {'content-type': 'application/json'},
            request: request,
          );
        }
        uploads++;
        return http.Response('', 500, request: request);
      });
      final supabase = SupabaseClient(
        'http://localhost:1234',
        'fixture-key',
        httpClient: client,
      );
      await supabase.auth.setInitialSession(
        jsonEncode({
          'access_token': 'fixture-token',
          'token_type': 'bearer',
          'user': {'id': userId},
        }),
      );
      addTearDown(() async {
        await supabase.dispose();
        client.close();
      });
      final cancellation = AttachmentCancellation();
      final repository = SupabaseAttachmentRepository(
        supabase,
        AttachmentPicker(),
        client,
      );
      final result = repository.upload(
        conversationId: threadId,
        attachmentId: attachmentId,
        file: PickedAttachment(
          name: 'file.bin',
          contentType: 'application/octet-stream',
          bytes: Uint8List(1),
        ),
        cancellation: cancellation,
        onProgress: (_, _) {},
      );
      final expectation = expectLater(
        result,
        throwsA(isA<AttachmentTransferException>()),
      );
      await requested.future;
      await supabase.auth.setInitialSession(
        jsonEncode({
          'access_token': 'other-token',
          'token_type': 'bearer',
          'user': {'id': '44444444-4444-4444-8444-444444444444'},
        }),
      );
      gate.complete();
      await expectation;
      expect(uploads, 0);
    },
  );
  test(
    'metadata reads are conversation scoped and return stable references',
    () async {
      var requests = 0;
      final client = MockClient((request) async {
        requests++;
        expect(request.url.path, '/rest/v1/direct_attachments');
        expect(request.url.queryParameters['conversation_id'], 'eq.$threadId');
        return http.Response(
          jsonEncode([
            {
              'message_id': attachmentId,
              'object_path': objectPath,
              'file_name': 'file.bin',
              'content_type': 'application/octet-stream',
              'size_bytes': 3,
            },
          ]),
          200,
          headers: {'content-type': 'application/json'},
          request: request,
        );
      });
      final supabase = SupabaseClient(
        'http://localhost:1234',
        'fixture-key',
        httpClient: client,
      );
      await supabase.auth.setInitialSession(
        jsonEncode({
          'access_token': 'fixture-token',
          'token_type': 'bearer',
          'user': {'id': userId},
        }),
      );
      addTearDown(() async {
        await supabase.dispose();
        client.close();
      });
      final repository = SupabaseAttachmentRepository(
        supabase,
        AttachmentPicker(),
        client,
      );
      expect(await repository.forMessages(threadId, []), isEmpty);
      expect(requests, 0);
      final rows = await repository.forMessages(threadId, [attachmentId]);
      expect(rows.single.messageId, attachmentId);
      expect(rows.single.attachment.objectPath, objectPath);
      expect(rows.single.attachment.sizeBytes, 3);
    },
  );
  test(
    'cancellation claims the upload before deleting bytes and reservation',
    () async {
      final calls = <String>[];
      final client = MockClient((request) async {
        final path = request.url.path;
        calls.add(path);
        if (path.endsWith('/rpc/direct_attachment_published')) {
          return http.Response(
            'false',
            200,
            headers: {'content-type': 'application/json'},
            request: request,
          );
        }
        if (path.endsWith('/rpc/claim_direct_attachment_cleanup')) {
          return http.Response(
            jsonEncode(objectPath),
            200,
            headers: {'content-type': 'application/json'},
            request: request,
          );
        }
        if (path.endsWith('/storage/v1/object/direct-attachments')) {
          expect(request.method, 'DELETE');
          return http.Response(
            '[]',
            200,
            headers: {'content-type': 'application/json'},
            request: request,
          );
        }
        if (path.endsWith('/rpc/cancel_direct_attachment')) {
          return http.Response('', 204, request: request);
        }
        fail('Unexpected request: ${request.method} $path');
      });
      final supabase = SupabaseClient(
        'http://localhost:1234',
        'fixture-key',
        httpClient: client,
      );
      await supabase.auth.setInitialSession(
        jsonEncode({
          'access_token': 'fixture-token',
          'token_type': 'bearer',
          'user': {'id': userId},
        }),
      );
      addTearDown(() async {
        await supabase.dispose();
        client.close();
      });
      final repository = SupabaseAttachmentRepository(
        supabase,
        AttachmentPicker(),
        client,
      );
      await repository.cancelUpload(
        conversationId: threadId,
        attachmentId: attachmentId,
      );
      expect(calls, [
        '/rest/v1/rpc/direct_attachment_published',
        '/rest/v1/rpc/claim_direct_attachment_cleanup',
        '/storage/v1/object/direct-attachments',
        '/rest/v1/rpc/cancel_direct_attachment',
      ]);
    },
  );
  test(
    'message pages attach scoped metadata without storing signed URLs',
    () async {
      final client = MockClient((request) async {
        final path = request.url.path;
        Object body;
        if (path == '/rest/v1/messages') {
          body = [
            {
              'id': attachmentId,
              'sequence': 1,
              'sender_id': userId,
              'body': 'file.bin',
              'sent_at': '2026-01-01T00:00:00Z',
            },
          ];
        } else if (path.endsWith('/rpc/direct_reactions')) {
          body = [];
        } else if (path == '/rest/v1/direct_attachments') {
          body = [
            {
              'message_id': attachmentId,
              'object_path': objectPath,
              'file_name': 'file.bin',
              'content_type': 'application/octet-stream',
              'size_bytes': 3,
            },
          ];
        } else {
          fail('Unexpected request: $path');
        }
        return http.Response(
          jsonEncode(body),
          200,
          headers: {'content-type': 'application/json'},
          request: request,
        );
      });
      final supabase = SupabaseClient(
        'http://localhost:1234',
        'fixture-key',
        httpClient: client,
      );
      await supabase.auth.setInitialSession(
        jsonEncode({
          'access_token': 'fixture-token',
          'token_type': 'bearer',
          'user': {'id': userId},
        }),
      );
      addTearDown(() async {
        await supabase.dispose();
        client.close();
      });
      final attachments = SupabaseAttachmentRepository(
        supabase,
        AttachmentPicker(),
        client,
      );
      final messages = SupabaseDirectMessageRepository(
        supabase,
        attachments: attachments,
      );
      final page = await messages.messages(threadId);
      expect(page.single.attachment?.objectPath, objectPath);
      expect(page.single.attachment?.fileName, 'file.bin');
      expect(page.single.toJson(), isNot(contains('https://')));
    },
  );
  test(
    'cancellation waits for an in-flight reservation before cleanup',
    () async {
      final gate = Completer<void>();
      final requested = Completer<void>();
      final calls = <String>[];
      final client = MockClient((request) async {
        final path = request.url.path;
        calls.add(path);
        if (path.endsWith('/rpc/reserve_direct_attachment')) {
          requested.complete();
          await gate.future;
          return http.Response(
            jsonEncode(objectPath),
            200,
            headers: {'content-type': 'application/json'},
            request: request,
          );
        }
        if (path.endsWith('/rpc/direct_attachment_published')) {
          return http.Response(
            'false',
            200,
            headers: {'content-type': 'application/json'},
            request: request,
          );
        }
        if (path.endsWith('/rpc/claim_direct_attachment_cleanup')) {
          return http.Response(
            jsonEncode(objectPath),
            200,
            headers: {'content-type': 'application/json'},
            request: request,
          );
        }
        if (path.endsWith('/storage/v1/object/direct-attachments')) {
          return http.Response(
            '[]',
            200,
            headers: {'content-type': 'application/json'},
            request: request,
          );
        }
        if (path.endsWith('/rpc/cancel_direct_attachment')) {
          return http.Response('', 204, request: request);
        }
        fail('Unexpected request: $path');
      });
      final supabase = SupabaseClient(
        'http://localhost:1234',
        'fixture-key',
        httpClient: client,
      );
      await supabase.auth.setInitialSession(
        jsonEncode({
          'access_token': 'fixture-token',
          'token_type': 'bearer',
          'user': {'id': userId},
        }),
      );
      addTearDown(() async {
        await supabase.dispose();
        client.close();
      });
      final repository = SupabaseAttachmentRepository(
        supabase,
        AttachmentPicker(),
        client,
      );
      final transfer = repository.upload(
        conversationId: threadId,
        attachmentId: attachmentId,
        file: PickedAttachment(
          name: 'file.bin',
          contentType: 'application/octet-stream',
          bytes: Uint8List(1),
        ),
        cancellation: AttachmentCancellation(),
        onProgress: (_, _) {},
      );
      final transferResult = expectLater(
        transfer,
        throwsA(isA<AttachmentTransferException>()),
      );
      await requested.future;
      final cancelling = repository.cancelUpload(
        conversationId: threadId,
        attachmentId: attachmentId,
      );
      await Future<void>.delayed(Duration.zero);
      expect(calls.length, 1);
      gate.complete();
      await transferResult;
      await cancelling;
      expect(calls, [
        '/rest/v1/rpc/reserve_direct_attachment',
        '/rest/v1/rpc/direct_attachment_published',
        '/rest/v1/rpc/claim_direct_attachment_cleanup',
        '/storage/v1/object/direct-attachments',
        '/rest/v1/rpc/cancel_direct_attachment',
      ]);
    },
  );
  test(
    'cancellation reports an already-published attachment without deleting it',
    () async {
      final calls = <String>[];
      final client = MockClient((request) async {
        calls.add(request.url.path);
        if (request.url.path.endsWith('/rpc/direct_attachment_published')) {
          return http.Response(
            'true',
            200,
            headers: {'content-type': 'application/json'},
            request: request,
          );
        }
        fail('Unexpected destructive request');
      });
      final supabase = SupabaseClient(
        'http://localhost:1234',
        'fixture-key',
        httpClient: client,
      );
      await supabase.auth.setInitialSession(
        jsonEncode({
          'access_token': 'fixture-token',
          'token_type': 'bearer',
          'user': {'id': userId},
        }),
      );
      addTearDown(() async {
        await supabase.dispose();
        client.close();
      });
      final repository = SupabaseAttachmentRepository(
        supabase,
        AttachmentPicker(),
        client,
      );
      final result = await repository.cancelUpload(
        conversationId: threadId,
        attachmentId: attachmentId,
      );
      expect(result, AttachmentCancelResult.alreadySent);
      expect(calls, ['/rest/v1/rpc/direct_attachment_published']);
    },
  );
  test(
    'deleted attachment cleanup invokes the owner-authorized endpoint',
    () async {
      final client = MockClient((request) async {
        expect(request.method, 'POST');
        expect(request.url.path, '/functions/v1/cleanup-direct-attachment');
        expect(jsonDecode(request.body), {
          'threadId': threadId,
          'attachmentId': attachmentId,
        });
        return http.Response('', 204, request: request);
      });
      final supabase = SupabaseClient(
        'http://localhost:1234',
        'fixture-key',
        httpClient: client,
      );
      await supabase.auth.setInitialSession(
        jsonEncode({
          'access_token': 'fixture-token',
          'token_type': 'bearer',
          'user': {'id': userId},
        }),
      );
      addTearDown(() async {
        await supabase.dispose();
        client.close();
      });
      final repository = SupabaseAttachmentRepository(
        supabase,
        AttachmentPicker(),
        client,
      );
      await repository.cleanupDeleted(
        conversationId: threadId,
        attachmentId: attachmentId,
      );
    },
  );
  test(
    'expired cleanup only processes candidates for the active account',
    () async {
      final gate = Completer<void>();
      final requested = Completer<void>();
      var cleanupCalls = 0;
      final client = MockClient((request) async {
        if (request.url.path.endsWith(
          '/rpc/direct_attachment_cleanup_candidates',
        )) {
          requested.complete();
          await gate.future;
          return http.Response(
            jsonEncode([
              {'thread_id': threadId, 'attachment_id': attachmentId},
            ]),
            200,
            headers: {'content-type': 'application/json'},
            request: request,
          );
        }
        cleanupCalls++;
        return http.Response('', 204, request: request);
      });
      final supabase = SupabaseClient(
        'http://localhost:1234',
        'fixture-key',
        httpClient: client,
      );
      await supabase.auth.setInitialSession(
        jsonEncode({
          'access_token': 'fixture-token',
          'token_type': 'bearer',
          'user': {'id': userId},
        }),
      );
      addTearDown(() async {
        await supabase.dispose();
        client.close();
      });
      final repository = SupabaseAttachmentRepository(
        supabase,
        AttachmentPicker(),
        client,
      );
      final result = expectLater(
        repository.cleanupExpired(),
        throwsA(isA<AttachmentTransferException>()),
      );
      await requested.future;
      await supabase.auth.setInitialSession(
        jsonEncode({
          'access_token': 'other-token',
          'token_type': 'bearer',
          'user': {'id': '44444444-4444-4444-8444-444444444444'},
        }),
      );
      gate.complete();
      await result;
      expect(cleanupCalls, 0);
    },
  );
}
