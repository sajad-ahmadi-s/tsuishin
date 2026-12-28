import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:tsuishin/features/groups/data/supabase_group_repository.dart';
import 'package:tsuishin/features/profile/models/profile_photo.dart';

class GroupPhotoBackend {
  late final HttpServer server;
  final objects = <String>{};
  String? reference;
  bool rejectUpdate = false;
  bool interruptUpdate = false;
  bool rejectVerification = false;
  bool updated = false;

  Future<void> start() async {
    server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    server.listen((request) async {
      final body = await const Utf8Decoder(allowMalformed: true)
          .bind(request)
          .join();
      final path = request.uri.path;
      request.response.headers.contentType = ContentType.json;
      Object? response;
      if (path == '/rest/v1/conversations') {
        if (updated && rejectVerification) {
          request.response.statusCode = 503;
          response = {'message': 'unavailable'};
        } else {
          response = {'group_photo': reference};
        }
      } else if (path == '/rest/v1/rpc/set_group_photo') {
        updated = true;
        if (!rejectUpdate) {
          final objectPath =
              (jsonDecode(body) as Map<String, dynamic>)['object_path']
                  as String?;
          reference = objectPath == null
              ? null
              : 'storage://group-photos/$objectPath';
        }
        if (rejectUpdate || interruptUpdate) {
          request.response.statusCode = 400;
          response = {'message': 'update interrupted', 'code': 'fixture'};
        }
      } else if (request.method == 'POST' &&
          path.startsWith('/storage/v1/object/group-photos/')) {
        final key = path.substring('/storage/v1/object/group-photos/'.length);
        objects.add(key);
        response = {'Key': 'group-photos/$key', 'Id': 'fixture'};
      } else if (request.method == 'DELETE' &&
          path == '/storage/v1/object/group-photos') {
        final keys =
            (jsonDecode(body) as Map<String, dynamic>)['prefixes']
                as List<dynamic>;
        objects.removeAll(keys.cast<String>());
        response = <Object>[];
      } else {
        request.response.statusCode = 404;
        response = {'message': 'Unexpected fixture request'};
      }
      request.response.write(jsonEncode(response));
      await request.response.close();
    });
  }
}

void main() {
  late GroupPhotoBackend backend;
  late SupabaseClient client;
  late SupabaseGroupRepository repository;
  final photo = ProfilePhoto(
    Uint8List.fromList([255, 216, 255, 0]),
    ProfilePhotoFormat.jpeg,
  );

  setUp(() async {
    backend = GroupPhotoBackend();
    await backend.start();
    client = SupabaseClient(
      'http://127.0.0.1:${backend.server.port}',
      'fixture-key',
    );
    repository = SupabaseGroupRepository(client);
  });

  tearDown(() async {
    await client.dispose();
    await backend.server.close(force: true);
  });

  test('rejected group photo update removes unused upload', () async {
    backend.rejectUpdate = true;
    await expectLater(
      repository.updateGroupPhoto('group', photo),
      throwsA(isA<PostgrestException>()),
    );
    expect(backend.reference, isNull);
    expect(backend.objects, isEmpty);
  });

  test('interrupted response preserves committed group photo', () async {
    backend.interruptUpdate = true;
    await repository.updateGroupPhoto('group', photo);
    expect(
      backend.reference,
      'storage://group-photos/${backend.objects.single}',
    );
  });

  test('unavailable verification keeps uploaded group photo', () async {
    backend.interruptUpdate = true;
    backend.rejectVerification = true;
    await expectLater(
      repository.updateGroupPhoto('group', photo),
      throwsA(isA<PostgrestException>()),
    );
    expect(
      backend.reference,
      'storage://group-photos/${backend.objects.single}',
    );
  });
}
