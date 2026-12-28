import 'dart:io';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tsuishin/features/direct_messages/widgets/delivery_dialogs.dart';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tsuishin/app/app_theme_data.dart';
import 'package:tsuishin/core/storage/chat_database.dart' show ChatDatabase;
import 'package:tsuishin/features/direct_messages/cubit/direct_thread_cubit.dart';
import 'package:tsuishin/features/direct_messages/cubit/inbox_cubit.dart';
import 'package:tsuishin/features/direct_messages/data/cached_direct_message_repository.dart';
import 'package:tsuishin/features/direct_messages/data/delivery.dart';
import 'package:tsuishin/features/direct_messages/data/direct_message_repository.dart';
import 'package:tsuishin/features/direct_messages/data/demo_direct_message_repository.dart';
import 'package:tsuishin/features/direct_messages/models/direct_message.dart';
import 'package:tsuishin/features/direct_messages/logic/chat_list.dart';
import 'package:tsuishin/features/direct_messages/widgets/inbox_tools.dart';
import 'package:tsuishin/features/direct_messages/widgets/message_composer.dart';
import 'package:tsuishin/features/settings/models/app_theme.dart';
import 'package:tsuishin/l10n/app_localizations.dart';
import 'package:ui_kit/ui_kit.dart';

class _Remote implements DirectMessageRepository, Delivery {
  final source = DemoDirectMessageRepository('me');
  @override
  Future<DirectMessage> send(String chat, String id, String body) async {
    await source.send(chat, id, body);
    throw const SocketException('Lost confirmation');
  }

  @override
  Future<void> schedule(String chat, String body, DateTime at) async {
    throw const SocketException('offline');
  }

  @override
  Future<String> language(String id, {String? target}) async =>
      target ?? 'transcript';
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  testWidgets('language tools require consent for each request', (
    tester,
  ) async {
    final cubit = DirectThreadCubit(_Remote(), 'chat');
    addTearDown(cubit.close);
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        builder: (_, child) =>
            UiTheme(data: const UiThemeData.paper(), child: child!),
        home: BlocProvider.value(
          value: cubit,
          child: Scaffold(
            body: Builder(
              builder: (context) => UiAction.primary(
                label: 'Start',
                onPressed: () => languageDialog(context, 'id', false),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Start'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(cubit.state.toolStatus, ToolStatus.initial);
    await tester.tap(find.text('Start'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Japanese');
    await tester.tap(find.text('Translate').last);
    await tester.pumpAndSettle();
    expect(cubit.state.languageResult, 'Japanese');
    expect(tester.takeException(), isNull);
  });

  test(
    'lost confirmation survives restart and retry never duplicates the send',
    () async {
      final dir = await Directory.systemTemp.createTemp('ts-outbox');
      addTearDown(() => dir.delete(recursive: true));
      final file = File('${dir.path}/cache.sqlite');
      final remote = _Remote();
      final cache = CachedDirectMessageRepository(
        remote,
        ChatDatabase.testing(NativeDatabase(file)),
      );
      await expectLater(
        cache.send('demo-thread', 'original', 'Hello'),
        throwsA(isA<SocketException>()),
      );
      await cache.close();
      final reopened = CachedDirectMessageRepository(
        remote.source,
        ChatDatabase.testing(NativeDatabase(file)),
      );
      addTearDown(reopened.close);
      final item = (await reopened.queuedTexts().first).single;
      expect(item.draft.body, 'Hello');
      final inbox = InboxCubit(reopened, 'me');
      addTearDown(inbox.close);
      inbox.startDelivery();
      await reopened.queuedTexts().firstWhere((items) => items.isEmpty);
      expect(
        (await remote.source.messages('demo-thread'))
            .where((row) => row.id == 'original'),
        hasLength(1),
      );
    },
  );
  test('cancelled outbox item is never replayed', () async {
    final repo = CachedDirectMessageRepository(
      _Remote(),
      ChatDatabase.testing(NativeDatabase.memory()),
    );
    addTearDown(repo.close);
    await expectLater(
      repo.send('demo-thread', 'id', 'Hi'),
      throwsA(isA<SocketException>()),
    );
    final item = (await repo.queuedTexts().first).single;
    await repo.discardText('id');
    await expectLater(
      repo.deliver(item, replay: true),
      throwsA(isA<ReplyUnavailableException>()),
    );
  });
  test(
    'scheduled send errors preserve the draft and language actions recover',
    () async {
      final cubit = DirectThreadCubit(_Remote(), 'chat');
      addTearDown(cubit.close);
      expect(
        await cubit.schedule(
          'text',
          DateTime.now().add(const Duration(hours: 1)),
        ),
        isFalse,
      );
      expect(cubit.state.toolStatus, ToolStatus.error);
      await cubit.language('id', target: 'French');
      expect(cubit.state.languageResult, 'French');
      expect(cubit.state.toolStatus, ToolStatus.success);
    },
  );
  testWidgets('folder filter and send long press work across Paper palettes', (
    tester,
  ) async {
    final inbox = InboxCubit(DemoDirectMessageRepository('me'), 'me');
    addTearDown(inbox.close);
    await inbox.refresh();
    final chat = inbox.state.conversations.first;
    await inbox.moveToFolder(chat.id, ' Work ');
    expect(
      visibleChats(
        [chat],
        inbox.state.preferences,
        folder: 'Other',
        query: '',
        archived: false,
      ),
      isEmpty,
    );
    final controller = TextEditingController(text: 'Hi');
    addTearDown(controller.dispose);
    for (final palette in AppTheme.values) {
      var scheduled = false;
      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          home: UiTheme(
            data: appThemeData(palette),
            child: Scaffold(
              body: SizedBox(
                width: 320,
                child: Column(
                  children: [
                    InboxTools(inbox: inbox),
                    MessageComposer(
                      controller: controller,
                      messageLabel: 'Message',
                      sendLabel: 'Send',
                      onSend: () => fail('sent too early'),
                      onSchedule: () => scheduled = true,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Work'));
      expect(inbox.state.activeFolder, 'Work');
      await tester.longPress(
        find.byWidgetPredicate(
          (w) => w is UiIconButton && w.icon == UiIconKind.send,
        ),
      );
      await tester.pumpAndSettle();
      expect(scheduled, isTrue);
      expect(tester.takeException(), isNull);
    }
  });
}
