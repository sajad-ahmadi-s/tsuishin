import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:tsuishin/features/profile/data/profile_repository.dart';
import 'package:tsuishin/features/profile/data/profile_photo_reference.dart';
import 'package:tsuishin/features/profile/models/profile_photo.dart';

class PhotoBackend {
  late final HttpServer server;
  String? reference;
  final objects = <String>{};
  bool rejectUpdate = false;
  bool rejectUpload = false;
  bool ambiguousUpdate = false;
  bool rejectDelete = false;

  Future<void> start() async {
    server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    server.listen((request) async {
      final body = await const Utf8Decoder(allowMalformed: true)
          .bind(request)
          .join();
      final path = request.uri.path;
      request.response.headers.contentType = ContentType.json;
      Object? response;
      if (path == '/rest/v1/profiles') {
        response = {
          'id': 'account',
          'display_name': 'Mina',
          'avatar_url': reference,
        };
      } else if (path == '/rest/v1/rpc/set_profile_photo') {
        if (rejectUpdate) {
          request.response.statusCode = 403;
          response = {'message': 'denied', 'code': '42501'};
        } else {
          final objectPath =
              (jsonDecode(body) as Map<String, dynamic>)['object_path']
                  as String?;
          reference = objectPath == null
              ? null
              : profilePhotoReference(objectPath);
          if (ambiguousUpdate) {
            request.response.statusCode = 400;
            response = {'message': 'response interrupted', 'code': 'fixture'};
          }
        }
      } else if (path.startsWith('/storage/v1/object/sign/')) {
        response = {
          'signedURL': '/object/sign/profile-photos/fixture?token=fixture',
        };
      } else if (request.method == 'POST' &&
          path.startsWith('/storage/v1/object/profile-photos/')) {
        final key = path.substring('/storage/v1/object/profile-photos/'.length);
        objects.add(key);
        response = {'Key': 'profile-photos/$key', 'Id': 'fixture'};
        if (rejectUpload) {
          request.response.statusCode = 400;
          response = {'message': 'upload interrupted', 'statusCode': '400'};
        }
      } else if (request.method == 'DELETE' &&
          path == '/storage/v1/object/profile-photos') {
        if (rejectDelete) {
          request.response.statusCode = 400;
          response = {'message': 'delete failed', 'statusCode': '400'};
        } else {
          final keys =
              (jsonDecode(body) as Map<String, dynamic>)['prefixes']
                  as List<dynamic>;
          for (final key in keys.cast<String>()) {
            objects.remove(key);
          }
          response = <Object>[];
        }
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
  late PhotoBackend backend;
  late SupabaseClient client;
  late SupabaseProfileRepository repository;
  final photo = ProfilePhoto(
    Uint8List.fromList([255, 216, 255, 0]),
    ProfilePhotoFormat.jpeg,
  );

  setUp(() async {
    backend = PhotoBackend();
    await backend.start();
    client = SupabaseClient(
      'http://127.0.0.1:${backend.server.port}',
      'fixture-key',
    );
    repository = SupabaseProfileRepository(client, 'account');
  });
  tearDown(() async {
    await client.dispose();
    await backend.server.close(force: true);
  });

  test(
    'replacement and removal keep stable references and delete old objects',
    () async {
      await repository.uploadPhoto(photo);
      final first = backend.reference;
      expect(first, startsWith('storage://profile-photos/account/'));
      expect(backend.objects.length, 1);
      final updated = await repository.uploadPhoto(photo);
      expect(backend.reference, isNot(first));
      expect(updated.avatarUrl, contains('/object/sign/'));
      expect(backend.objects.length, 1);
      final removed = await repository.removePhoto();
      expect(removed.avatarUrl, isNull);
      expect(backend.reference, isNull);
      expect(backend.objects, isEmpty);
    },
  );

  test('interrupted upload removes only the unused new object', () async {
    await repository.uploadPhoto(photo);
    final original = backend.reference;
    backend.rejectUpload = true;
    await expectLater(
      repository.uploadPhoto(photo),
      throwsA(isA<StorageException>()),
    );
    expect(backend.reference, original);
    expect(backend.objects.single, profilePhotoPath(original));
  });

  test('rejected profile update deletes the unused upload', () async {
    backend.rejectUpdate = true;
    await expectLater(
      repository.uploadPhoto(photo),
      throwsA(isA<PostgrestException>()),
    );
    expect(backend.reference, isNull);
    expect(backend.objects, isEmpty);
  });

  test('ambiguous committed update preserves its uploaded object', () async {
    backend.ambiguousUpdate = true;
    final result = await repository.uploadPhoto(photo);
    expect(result.avatarUrl, isNotNull);
    expect(backend.objects.single, profilePhotoPath(backend.reference));
  });

  test(
    'failed deletion reports committed removal and supports cleanup retry',
    () async {
      await repository.uploadPhoto(photo);
      backend.rejectDelete = true;
      try {
        await repository.removePhoto();
        fail('Expected cleanup failure');
      } on ProfilePhotoCleanupException catch (error) {
        expect(error.profile.avatarUrl, isNull);
        expect(backend.reference, isNull);
        expect(backend.objects, contains(error.path));
        backend.rejectDelete = false;
        await repository.deletePhoto(error.path);
      }
      expect(backend.objects, isEmpty);
    },
  );
}
