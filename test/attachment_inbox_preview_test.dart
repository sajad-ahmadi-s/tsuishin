import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:tsuishin/app/tsuishin_app.dart';
import 'package:tsuishin/features/authentication/data/demo_authentication_repository.dart';
import 'package:tsuishin/features/direct_messages/data/direct_message_repository.dart';
import 'package:tsuishin/features/direct_messages/models/direct_message.dart';

final class PhotoInboxFixture implements DirectMessageRepository {
  @override
  Future<List<DirectConversation>> inbox() async => [
    DirectConversation(
      'thread',
      const DirectContact('peer', 'Mina', null),
      'image_picker_generated_name.jpg',
      DateTime.now(),
      0,
      previewContentType: 'image/jpeg',
    ),
  ];
  @override
  Stream<void> watchChanges({String? conversationId}) => const Stream.empty();
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  test('older cached inbox entries remain readable', () {
    final existing = DirectConversation(
      'thread',
      const DirectContact('peer', 'Mina', null),
      'hello',
      DateTime.utc(2026),
      0,
    );
    final oldCache = jsonDecode(existing.toJson()) as Map<String, dynamic>;
    oldCache.remove('previewContentType');
    final decoded = DirectConversationMapper.fromJson(jsonEncode(oldCache));
    expect(decoded.previewContentType, isNull);
    expect(decoded.preview, 'hello');
  });

  testWidgets(
    'the inbox identifies a photo without displaying its generated filename',
    (tester) async {
      final auth = DemoAuthenticationRepository();
      await auth.signIn(
        DemoAuthenticationRepository.email,
        DemoAuthenticationRepository.password,
      );
      await tester.pumpWidget(
        TsuishinApp(
          repository: auth,
          directMessages: (_) => PhotoInboxFixture(),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Photo'), findsOneWidget);
      expect(find.text('image_picker_generated_name.jpg'), findsNothing);
    },
  );
}
