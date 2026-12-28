import 'dart:async';

import 'package:drift/native.dart';
import 'package:tsuishin/core/storage/chat_database.dart';
import 'package:tsuishin/features/direct_messages/cubit/inbox_cubit.dart';
import 'package:tsuishin/features/direct_messages/data/cached_direct_message_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tsuishin/app/tsuishin_app.dart';
import 'package:tsuishin/app/widgets/messaging/message_text.dart';
import 'package:tsuishin/features/authentication/data/demo_authentication_repository.dart';
import 'package:tsuishin/features/direct_messages/cubit/global_search_cubit.dart';
import 'package:tsuishin/features/direct_messages/data/chat_tools.dart';
import 'package:tsuishin/features/direct_messages/data/demo_direct_message_repository.dart';
import 'package:tsuishin/features/direct_messages/data/direct_message_repository.dart';
import 'package:tsuishin/features/direct_messages/logic/chat_tools.dart';
import 'package:tsuishin/features/direct_messages/models/direct_message.dart';
import 'package:tsuishin/features/direct_messages/view/global_search_page.dart';
import 'package:tsuishin/features/voice_messages/logic/voice_progress.dart';
import 'package:ui_kit/ui_kit.dart';

Future<DemoDirectMessageRepository> open(WidgetTester tester) async {
  final auth = DemoAuthenticationRepository();
  await auth.signIn(
    DemoAuthenticationRepository.email,
    DemoAuthenticationRepository.password,
  );
  final source = DemoDirectMessageRepository('demo-account');
  await tester.pumpWidget(
    TsuishinApp(repository: auth, directMessages: (_) => source),
  );
  await tester.pumpAndSettle();
  return source;
}

class _TypingFixture implements DirectMessageRepository, ChatTools {
  final events = StreamController<Set<String>>();
  @override
  Stream<Set<String>> typingChats() => events.stream;
  @override
  Stream<void> watchChanges({String? conversationId}) => const Stream.empty();
  @override
  Future<List<DirectConversation>> inbox() async => [];
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  test('typing subscriptions show and clear active chats', () async {
    final source = _TypingFixture();
    final inbox = InboxCubit(source, 'me')..start();
    source.events.add({'one', 'two'});
    await inbox.stream.firstWhere((s) => s.typingIds.length == 2);
    source.events.add({});
    await inbox.stream.firstWhere((s) => s.typingIds.isEmpty);
    await inbox.close();
    expect(source.events.hasListener, isFalse);
    await source.events.close();
  });
  test('edits retain identity and replace cached text', () async {
    final source = CachedDirectMessageRepository(
      DemoDirectMessageRepository('me'),
      ChatDatabase.testing(NativeDatabase.memory()),
    );
    addTearDown(source.close);
    final note = await source.openSaved();
    final sent = await source.send(note, 'private', 'Original');
    final edit = await source.editText(note, sent.id, 'Updated');
    final cached = (await source.cachedMessages(note)).single;
    expect(cached.body, 'Updated');
    expect(cached.editedAt!.toUtc(), edit.editedAt!.toUtc());
    expect(cached.sequence, sent.sequence);
  });

  test('saved notes, forwards and filtered pagination remain separate from direct chats', () async {
    final source = DemoDirectMessageRepository('me');
    final id = await source.openSaved();
    expect(await source.openSaved(), id);
    for (var i = 0; i < 34; i++) {
      await source.send(id, 'note$i', 'https://example.test/$i');
    }
    final copy = await source.forwardMessage(
      'demo-thread',
      'welcome',
      id,
      'copy',
    );
    expect(copy.forwardedFrom, 'Aya Tanaka');
    await expectLater(
      source.editText(id, 'copy', 'changed'),
      throwsA(isA<DirectMessageConflictException>()),
    );
    await expectLater(
      source.editText('demo-thread', 'welcome', 'changed'),
      throwsA(isA<DirectMessageConflictException>()),
    );
    expect(await source.messages('demo-thread'), hasLength(1));
    final cubit = GlobalSearchCubit(source);
    final query = (
      term: 'example',
      kind: SearchKind.links,
      author: 'me',
      day: DateTime.now(),
    );
    await cubit.search(query);
    expect(cubit.state.rows, hasLength(30));
    expect(cubit.state.more, isTrue);
    await cubit.search(query, append: true);
    expect(cubit.state.rows.map((row) => row.id).toSet(), hasLength(34));
    expect(cubit.state.more, isFalse);
    await cubit.close();
  });
  test('media and file filters respect captions and deleted rows', () {
    final row = DirectMessage(
      'id',
      1,
      'me',
      'caption',
      DateTime(2026),
      attachment: const DirectAttachment(
        objectPath: 'path',
        fileName: 'photo.png',
        contentType: 'image/png',
        sizeBytes: 45,
      ),
    );
    final query = (
      term: 'photo',
      kind: SearchKind.media,
      author: null,
      day: null,
    );
    expect(matchesChatQuery(row, query), isTrue);
    expect(matchesChatQuery(row.copyWith(deleted: true), query), isFalse);
    expect(
      matchesChatQuery(row, (
        term: 'caption',
        kind: SearchKind.files,
        author: null,
        day: null,
      )),
      isFalse,
    );
    expect(voicePeaks([-100, 10, 50]).first, 1);
  });
  testWidgets(
    'new message opens private notes and editing preserves the message id',
    (tester) async {
      final source = await open(tester);
      await tester.tap(
        find.byWidgetPredicate(
          (w) => w is UiIconButton && w.tooltip == 'New message',
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Saved Messages'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), 'Private memo');
      await tester.pumpAndSettle();
      await tester.tap(
        find.byWidgetPredicate(
          (w) => w is UiIconButton && w.icon == UiIconKind.send,
        ),
      );
      await tester.pumpAndSettle();
      final note = (await source.messages('saved')).single;
      await tester.longPress(find.widgetWithText(MessageText, 'Private memo'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Edit message'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField).last, 'Updated memo');
      await tester.pumpAndSettle();
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();
      expect(find.text('Updated memo'), findsOneWidget);
      final result = (await source.messages('saved')).single;
      expect(result.id, note.id);
      expect(result.editedAt, isNotNull);
    },
  );
  testWidgets('global search opens the original conversation at a match', (
    tester,
  ) async {
    await open(tester);
    await tester.drag(find.byType(CustomScrollView), const Offset(0, 120));
    await tester.pumpAndSettle();
    await tester.tap(
      find.byWidgetPredicate(
        (w) => w is UiIconButton && w.tooltip == 'Search all chats',
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byType(GlobalSearchPage), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'demo thread');
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pumpAndSettle();
    await tester.tap(find.textContaining('Hi! Try'));
    await tester.pumpAndSettle();
    expect(find.byType(MessageText), findsWidgets);
    expect(
      find.byKey(const ValueKey('message-highlight-welcome')),
      findsOneWidget,
    );
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
  });
}
