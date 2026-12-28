import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:tsuishin/features/direct_messages/data/supabase_direct_message_repository.dart';
import 'package:tsuishin/features/direct_messages/logic/message_draft.dart';

void main() {
  test(
    'local accounts exchange messages and outsiders cannot read the thread',
    () async {
      final env = Platform.environment;
      final url = env['TSUISHIN_LOCAL_SUPABASE_URL']!;
      expect(Uri.parse(url).host, isIn(['127.0.0.1', 'localhost', '::1']));
      final publicKey = env['TSUISHIN_LOCAL_SUPABASE_PUBLIC_KEY']!;
      final admin = SupabaseClient(
        url,
        env['TSUISHIN_LOCAL_SUPABASE_ADMIN_KEY']!,
      );
      final clients = List.generate(3, (_) => SupabaseClient(url, publicKey));
      final ids = <String>[];
      const names = ['Aya Tanaka', 'Mina Rahimi', 'Synthetic outsider'];
      final nonce = DateTime.now().microsecondsSinceEpoch;
      const password = 'Tsuishin-local-fixture-42';
      StreamIterator<void>? minaChanges;
      StreamIterator<void>? ayaChanges;
      addTearDown(() async {
        await minaChanges?.cancel();
        await ayaChanges?.cancel();
        for (final client in clients) {
          await client.dispose();
        }
        for (final id in ids) {
          await admin.auth.admin.deleteUser(id);
        }
        await admin.dispose();
      });

      for (var i = 0; i < clients.length; i++) {
        final email = 'tsuishin-$nonce-$i@example.com';
        final created = await admin.auth.admin.createUser(
          AdminUserAttributes(
            email: email,
            password: password,
            emailConfirm: true,
          ),
        );
        final id = created.user!.id;
        ids.add(id);
        await admin.from('profiles').insert({
          'id': id,
          'display_name': names[i],
        });
        await clients[i].auth.signInWithPassword(
          email: email,
          password: password,
        );
      }

      final aya = SupabaseDirectMessageRepository(clients[0]);
      final mina = SupabaseDirectMessageRepository(clients[1]);
      final outsider = SupabaseDirectMessageRepository(clients[2]);
      expect(
        (await aya.contacts(ids[0])).map((item) => item.id),
        contains(ids[1]),
      );
      final pair = await Future.wait([
        aya.openDirect(ids[1]),
        mina.openDirect(ids[0]),
      ]);
      expect(pair[0], pair[1]);
      final thread = pair[0];
      minaChanges = StreamIterator(mina.watchChanges(conversationId: thread));
      ayaChanges = StreamIterator(aya.watchChanges(conversationId: thread));
      const realtimeTimeout = Duration(seconds: 15);
      await Future.wait([
        minaChanges.moveNext().timeout(
          realtimeTimeout,
          onTimeout: () =>
              throw StateError("Mina subscription did not initialize"),
        ),
        ayaChanges.moveNext().timeout(
          realtimeTimeout,
          onTimeout: () =>
              throw StateError("Aya subscription did not initialize"),
        ),
      ]);

      final initial = MessageDraft.prepare('Hello Mina')!;
      final first = await aya.send(thread, initial.id, initial.body);
      expect(
        await minaChanges.moveNext().timeout(
          realtimeTimeout,
          onTimeout: () =>
              throw StateError("Mina did not receive Aya’s delivery"),
        ),
        isTrue,
      );
      final replay = await aya.send(thread, initial.id, initial.body);
      expect(replay.sequence, first.sequence);
      await expectLater(
        aya.send(thread, initial.id, 'Different body'),
        throwsA(isA<PostgrestException>()),
      );
      expect((await mina.messages(thread)).single.body, initial.body);
      final minaInbox = (await mina.inbox()).single;
      expect(minaInbox.contact.name, names[0]);
      expect(minaInbox.preview, initial.body);
      expect(minaInbox.activityAt, first.sentAt);
      expect(minaInbox.unreadCount, 1);
      await mina.markRead(thread, first.sequence);
      expect((await mina.inbox()).single.unreadCount, 0);

      // Consume Aya's first receipt before checking the reply.
      expect(
        await ayaChanges.moveNext().timeout(
          realtimeTimeout,
          onTimeout: () => throw StateError("Aya did not receive a delivery"),
        ),
        isTrue,
      );
      final response = MessageDraft.prepare('Hello Aya')!;
      final second = await mina.send(thread, response.id, response.body);
      expect(
        await ayaChanges.moveNext().timeout(
          realtimeTimeout,
          onTimeout: () => throw StateError("Aya did not receive a delivery"),
        ),
        isTrue,
      );
      expect((await aya.inbox()).single.preview, response.body);
      expect(
        (await aya.messages(thread, before: second.sequence)).single.id,
        first.id,
      );
      expect(
        (await aya.messages(thread, after: first.sequence)).single.id,
        second.id,
      );
      expect(await outsider.inbox(), isEmpty);
      expect(await outsider.messages(thread), isEmpty);
      await expectLater(
        outsider.send(thread, MessageDraft.prepare('Blocked')!.id, 'Blocked'),
        throwsA(isA<PostgrestException>()),
      );
    },
    timeout: const Timeout(Duration(minutes: 2)),
  );
}
