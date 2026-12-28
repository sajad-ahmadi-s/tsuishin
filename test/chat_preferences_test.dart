import 'package:tsuishin/app/app_theme_data.dart';
import 'package:tsuishin/features/settings/models/app_theme.dart';
import 'package:tsuishin/features/direct_messages/widgets/chat_swipe.dart';
import 'package:tsuishin/features/direct_messages/widgets/pinned_message_banner.dart';
import 'package:tsuishin/l10n/app_localizations.dart';
import 'package:ui_kit/ui_kit.dart';

import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tsuishin/app/tsuishin_app.dart';
import 'package:tsuishin/app/widgets/navigation/chat_navigation_bar.dart';
import 'package:tsuishin/core/storage/chat_database.dart';
import 'package:tsuishin/features/authentication/data/demo_authentication_repository.dart';
import 'package:tsuishin/features/direct_messages/cubit/inbox_cubit.dart';
import 'package:tsuishin/features/direct_messages/data/cached_direct_message_repository.dart';
import 'package:tsuishin/features/direct_messages/data/demo_direct_message_repository.dart';
import 'package:tsuishin/features/direct_messages/logic/message_window.dart';
import 'package:tsuishin/features/direct_messages/models/chat_preferences.dart';
import 'package:tsuishin/features/direct_messages/models/direct_message.dart';
import 'package:tsuishin/features/direct_messages/widgets/conversation_row.dart';
import 'package:tsuishin/features/direct_messages/widgets/reply_gesture.dart';
import 'package:tsuishin/features/direct_messages/widgets/reply_quote.dart';

void main() {
  testWidgets('all palettes keep compact pins and 76 point swipe rows', (
    tester,
  ) async {
    for (final palette in AppTheme.values) {
      final theme = appThemeData(palette);
      const prefs = ChatPreferences(draft: 'Hello', muted: true, pinned: true);
      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          home: UiTheme(
            data: theme,
            child: Scaffold(
              body: SizedBox(
                width: 320,
                child: Column(
                  children: [
                    PinnedMessageBanner(
                      messages: [
                        DirectMessage('1', 1, 'a', 'Pinned', DateTime(2026)),
                      ],
                      onOpen: (_) {},
                      onUnpin: null,
                    ),
                    ChatSwipe(
                      settings: prefs,
                      unread: true,
                      onAction: (_) {},
                      child: ConversationRow(
                        name: 'Aya',
                        preview: 'Preview',
                        timestamp: '12:00',
                        unreadCount: '12',
                        settings: prefs,
                        onPressed: () {},
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.getSize(find.byType(PinnedMessageBanner)).height, 48);
      expect(tester.getSize(find.byType(ChatSwipe)).height, 76);
      expect(
        tester.widget<Text>(find.text('Draft: Hello')).style!.color,
        theme.colors.primary,
      );
      expect(tester.takeException(), isNull);
    }
  });

  test('local actions and a quoted draft survive database reopen', () async {
    final dir = await Directory.systemTemp.createTemp('draft-');
    addTearDown(() => dir.delete(recursive: true));
    CachedDirectMessageRepository open() => CachedDirectMessageRepository(
      DemoDirectMessageRepository('me'),
      ChatDatabase.testing(NativeDatabase(File('${dir.path}/chats.db'))),
    );
    final first = open();
    final original = InboxCubit(first, 'me');
    await original.refresh();
    final chat = original.state.conversations.single;
    for (final action in [
      ChatAction.pin,
      ChatAction.mute,
      ChatAction.archive,
    ]) {
      await original.act(chat, action);
    }
    const quote = MessageReply('welcome', 1, 'aya', 'Hello');
    await original.saveDraft(chat.id, '  draft 👋', quote);
    await original.close();
    await first.close();
    final second = open();
    final restored = InboxCubit(second, 'me')..start();
    await restored.stream.firstWhere(
      (s) => s.conversations.isNotEmpty && !s.cached,
    );
    final prefs = restored.state.settings(chat.id);
    expect(prefs.draft, '  draft 👋');
    expect(prefs.reply, quote);
    expect(prefs.pinned && prefs.archived && prefs.muted, isTrue);
    await restored.saveDraft(chat.id, '', null);
    expect((await second.localChats()).single.settings.hasDraft, isFalse);
    await second.forgetConversation(chat.id);
    expect(await second.localChats(), isEmpty);
    await restored.close();
    await second.close();
  });

  test(
    'unread divider skips own and deleted rows and waits for the latest page',
    () {
      final rows = [
        for (var i = 5; i > 0; i--)
          DirectMessage(
            '$i',
            i,
            i == 4 ? 'me' : 'peer',
            'message',
            DateTime(2026),
            deleted: i == 3,
          ),
      ];
      expect(firstUnreadId(rows, 'me', 2, hasNewer: true), isNull);
      expect(firstUnreadId(rows, 'me', 2, hasNewer: false), '2');
      expect(firstUnreadId(rows, 'me', 2, hasNewer: false, through: 4), '1');
    },
  );

  testWidgets(
    'swipes reveal actions, archive can be reversed and reply drafts reopen',
    (tester) async {
      final auth = DemoAuthenticationRepository();
      await auth.signIn(
        DemoAuthenticationRepository.email,
        DemoAuthenticationRepository.password,
      );
      await tester.pumpWidget(
        TsuishinApp(
          repository: auth,
          directMessages: DemoDirectMessageRepository.new,
        ),
      );
      await tester.pumpAndSettle();
      final row = find.byType(ConversationRow);
      Future<void> swipe(double distance, String label) async {
        await tester.drag(row, Offset(distance, 0));
        await tester.pumpAndSettle();
        await tester.tap(find.text(label));
        await tester.pumpAndSettle();
      }

      await swipe(180, 'Pin');
      await swipe(180, 'Unpin');
      await swipe(-180, 'Mute');
      await swipe(-180, 'Unmute');
      await swipe(-180, 'Archive');
      expect(row, findsNothing);
      await tester.tap(find.text('Archived chats'));
      await tester.pumpAndSettle();
      await swipe(-180, 'Unarchive');
      await tester.tap(find.text('Chats').first);
      await tester.pumpAndSettle();
      await swipe(180, 'Mark read');
      await swipe(180, 'Mark unread');
      await tester.tap(row);
      await tester.pumpAndSettle();
      await tester.drag(find.byType(ReplyGesture).first, const Offset(130, 0));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), 'unfinished');
      await tester.tap(find.byType(ChatBackButton));
      await tester.pumpAndSettle();
      expect(find.text('Draft: unfinished'), findsOneWidget);
      await tester.tap(row);
      await tester.pumpAndSettle();
      expect(find.byType(ReplyQuote), findsOneWidget);
      expect(
        tester.widget<TextField>(find.byType(TextField)).controller!.text,
        'unfinished',
      );
    },
  );
}
