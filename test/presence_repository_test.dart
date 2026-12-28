import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:tsuishin/features/presence/data/presence_repository.dart';
import 'package:tsuishin/features/presence/models/presence.dart';

void main() {
  test(
    'Supabase presence calls send the session revision and decode peer privacy',
    () async {
      final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      final calls = <String, Object?>{};
      var visible = false;
      server.listen((request) async {
        final raw = await utf8.decoder.bind(request).join();
        final path = request.uri.path;
        calls[path] = raw.isEmpty ? null : jsonDecode(raw);
        request.response.headers.contentType = ContentType.json;
        Object? result;
        if (path.endsWith('/own_presence_visibility')) {
          result = visible;
        }
        if (path.endsWith('/set_presence_visibility')) {
          visible = (calls[path] as Map<String, dynamic>)['enabled'] as bool;
          result = visible;
        }
        if (path.endsWith('/direct_presence')) {
          result = {'visible': visible, 'online': visible, 'last_seen': null};
        }
        request.response.write(jsonEncode(result));
        await request.response.close();
      });
      final client = SupabaseClient(
        'http://127.0.0.1:${server.port}',
        'fixture',
      );
      addTearDown(() async {
        await client.dispose();
        await server.close(force: true);
      });
      final repository = SupabasePresenceRepository(client);
      expect(await repository.visibility(), PresenceVisibility.hidden);
      expect((await repository.peer('thread')).kind, PresenceKind.hidden);
      await repository.setVisibility(PresenceVisibility.contacts);
      await repository.updateSession('device', true, 7);
      expect(calls['/rest/v1/rpc/update_presence_session'], {
        'device_session': 'device',
        'is_active': true,
        'session_revision': 7,
      });
      expect((await repository.peer('thread')).kind, PresenceKind.online);
    },
  );
}
