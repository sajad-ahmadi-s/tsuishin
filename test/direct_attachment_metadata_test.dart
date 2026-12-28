import 'package:flutter_test/flutter_test.dart';
import 'package:tsuishin/features/direct_messages/logic/message_deletion.dart';
import 'package:tsuishin/features/direct_messages/models/direct_message.dart';

void main() {
  test(
    'attachment metadata survives cache serialization without a signed URL',
    () {
      const attachment = DirectAttachment(
        objectPath: 'thread/owner/object',
        fileName: 'photo.png',
        contentType: 'image/png',
        sizeBytes: 12,
      );
      final message = DirectMessage(
        'id',
        1,
        'owner',
        'photo.png',
        DateTime.utc(2026),
        attachment: attachment,
      );
      final payload = message.toJson();
      expect(payload, isNot(contains('https://')));
      final restored = DirectMessageMapper.fromJson(payload);
      expect(restored.attachment, attachment);
      final deleted = withDeletedMessages([restored], ['id']).single;
      expect(deleted.attachment, isNull);
      expect(deleted.body, isEmpty);
    },
  );

  test('older cached messages without attachments remain readable', () {
    final message = DirectMessageMapper.fromJson(
      '{"id":"old","sequence":1,"senderId":"owner",'
      '"body":"hello","sentAt":"2026-01-01T00:00:00.000Z"}',
    );
    expect(message.attachment, isNull);
  });
}
