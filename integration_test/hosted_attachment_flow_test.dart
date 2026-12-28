import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:integration_test/integration_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:tsuishin/app/config/app_config.dart';
import 'package:tsuishin/features/attachments/data/attachment_picker.dart';
import 'package:tsuishin/features/attachments/data/attachment_repository.dart';
import 'package:tsuishin/features/attachments/logic/attachment_id.dart';
import 'package:tsuishin/features/attachments/models/attachment_transfer.dart';
import 'package:tsuishin/features/attachments/models/picked_attachment.dart';
import 'package:tsuishin/features/direct_messages/data/supabase_direct_message_repository.dart';
import 'package:tsuishin/features/profile/models/shared_attachments.dart';

/// Run on the signed-in demo simulators in send, receive, cleanup order.
/// Requires explicit names and a unique tag. Never creates a conversation.
/// The Flutter integration runner may remove the app and its session after
/// each run. Reinstall and sign in again before running another phase.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  const phase = String.fromEnvironment('VERIFY_PHASE');
  const owner = String.fromEnvironment('VERIFY_OWNER');
  const peer = String.fromEnvironment('VERIFY_PEER');
  const tag = String.fromEnvironment('VERIFY_TAG');
  testWidgets('hosted attachment $phase', (tester) async {
    expect(['send', 'receive', 'cleanup'], contains(phase));
    expect(RegExp(r'^[a-z0-9]{8,32}$').hasMatch(tag), isTrue);
    expect(owner, isNotEmpty);
    expect(peer, isNotEmpty);
    expect(owner, isNot(peer));
    final config = AppConfig.fromEnvironment()!;
    const expectedHost = String.fromEnvironment('VERIFY_HOST');
    expect(expectedHost, isNotEmpty);
    expect(config.supabaseUrl.host, expectedHost);
    final supabase = await Supabase.initialize(
      url: config.supabaseUrl.toString(),
      publishableKey: config.publishableKey,
      debug: false,
    );
    final client = supabase.client;
    final transport = http.Client();
    addTearDown(transport.close);
    final session = client.auth.currentSession;
    expect(session, isNotNull, reason: 'Sign in to the demo app first.');
    final ownProfile = await client
        .from('profiles')
        .select('display_name')
        .eq('id', session!.user.id)
        .single();
    expect(ownProfile['display_name'], phase == 'receive' ? peer : owner);
    final attachments = SupabaseAttachmentRepository(
      client,
      AttachmentPicker(),
      transport,
    );
    final messages = SupabaseDirectMessageRepository(
      client,
      attachments: attachments,
    );
    final conversations = await messages.inbox();
    final matches = conversations
        .where(
          (item) => item.contact.name == (phase == 'receive' ? owner : peer),
        )
        .toList();
    expect(
      matches,
      hasLength(1),
      reason: 'An existing, unique demo chat is required.',
    );
    final thread = matches.single.id;
    final files = [
      PickedAttachment(
        name: 'milestone5-$tag.txt',
        contentType: 'text/plain',
        bytes: Uint8List.fromList(
          utf8.encode('Tsuishin attachment verification $tag'),
        ),
      ),
      PickedAttachment(
        name: 'milestone5-$tag.wav',
        contentType: 'audio/wav',
        bytes: _silentWav(),
      ),
    ];
    if (phase == 'send') {
      for (final file in files) {
        await attachments.upload(
          conversationId: thread,
          attachmentId: newAttachmentId(),
          file: file,
          cancellation: AttachmentCancellation(),
          onProgress: (_, _) {},
        );
      }
      return;
    }
    for (final (index, category) in [
      SharedAttachmentCategory.files,
      SharedAttachmentCategory.music,
    ].indexed) {
      final rows = await attachments.sharedAttachments(
        thread,
        category,
        offset: 0,
        limit: 40,
      );
      final matches = rows.where(
        (row) => row.attachment.fileName == files[index].name,
      );
      expect(matches, hasLength(1));
      final row = matches.single;
      if (phase == 'receive') {
        final bytes = await attachments.download(
          attachment: row.attachment,
          cancellation: AttachmentCancellation(),
          onProgress: (_, _) {},
        );
        expect(bytes, orderedEquals(files[index].bytes));
      } else {
        await messages.deleteMessage(thread, row.id);
        await attachments.cleanupDeleted(
          conversationId: thread,
          attachmentId: row.id,
        );
      }
    }
  });
}

Uint8List _silentWav() {
  const samples = 800;
  final bytes = Uint8List(44 + samples * 2);
  final data = ByteData.sublistView(bytes);
  void label(int offset, String text) =>
      bytes.setRange(offset, offset + text.length, ascii.encode(text));
  label(0, 'RIFF');
  data.setUint32(4, bytes.length - 8, Endian.little);
  label(8, 'WAVEfmt ');
  data.setUint32(16, 16, Endian.little);
  data.setUint16(20, 1, Endian.little);
  data.setUint16(22, 1, Endian.little);
  data.setUint32(24, 8000, Endian.little);
  data.setUint32(28, 16000, Endian.little);
  data.setUint16(32, 2, Endian.little);
  data.setUint16(34, 16, Endian.little);
  label(36, 'data');
  data.setUint32(40, samples * 2, Endian.little);
  return bytes;
}
