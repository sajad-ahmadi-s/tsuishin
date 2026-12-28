import 'package:pro_image_editor/pro_image_editor.dart' show CropRotateEditor;
import 'package:tsuishin/features/attachments/widgets/image_adjustment_page.dart';
import 'package:tsuishin/features/attachments/data/attachment_repository.dart';
import 'package:tsuishin/features/profile/models/shared_attachments.dart';
import 'package:tsuishin/features/direct_messages/view/conversation_search_page.dart';
import 'package:tsuishin/app/widgets/navigation/chat_navigation_bar.dart';
import 'package:tsuishin/features/direct_messages/view/contact_profile_page.dart';
import 'package:tsuishin/features/profile/view/profile_page.dart';
import 'package:tsuishin/features/profile/data/profile_repository.dart';

import 'dart:convert';

import 'package:tsuishin/features/profile/models/profile_photo.dart';
import 'package:tsuishin/features/groups/cubit/group_cubit.dart';

import 'dart:typed_data';

import 'package:tsuishin/features/attachments/widgets/photo_viewer.dart';

import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tsuishin/app/tsuishin_app.dart';
import 'package:tsuishin/features/authentication/data/demo_authentication_repository.dart';
import 'package:tsuishin/features/direct_messages/data/direct_message_repository.dart';
import 'package:tsuishin/features/direct_messages/models/direct_message.dart';
import 'package:tsuishin/features/direct_messages/view/direct_thread_page.dart';
import 'package:tsuishin/features/groups/data/group_repository.dart';
import 'package:tsuishin/features/groups/view/group_page.dart';
import 'package:tsuishin/features/groups/models/group_details.dart';
import 'package:ui_kit/ui_kit.dart';

final class _MemberFiles
    implements AttachmentRepository, SharedAttachmentRepository {
  final requests = <(String, SharedAttachmentCategory)>[];
  @override
  Future<void> cleanupExpired() async {}
  @override
  Future<List<SharedAttachment>> sharedAttachments(
    String conversationId,
    SharedAttachmentCategory category, {
    required int offset,
    required int limit,
  }) async {
    requests.add((conversationId, category));
    return [];
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

final class GroupInboxFixture
    implements DirectMessageRepository, GroupRepository {
  GroupInboxFixture({this.owner = true, this.admin = false});
  final bool owner;
  final bool admin;
  final changes = StreamController<void>.broadcast();
  final photo = Completer<Uint8List?>();
  @override
  Future<Uint8List?> pickGroupPhoto() => photo.future;
  String groupName = 'Study';
  @override
  Future<void> updateGroup(String id, String name, List<String> members) async {
    expect(id, 'group');
    expect(members, isEmpty);
    groupName = name;
  }

  final opened = <String>[];
  @override
  Future<String> openDirect(String peerId) async {
    opened.add(peerId);
    return 'direct';
  }

  int creates = 0;
  int uploads = 0;
  bool rejectUpload = false;
  String? uploadedGroupId;
  ProfilePhoto? uploadedPhoto;

  @override
  Future<void> updateGroupPhoto(String id, ProfilePhoto? image) async {
    uploadedGroupId = id;
    uploadedPhoto = image;
    uploads++;
    if (rejectUpload) throw Exception('offline');
  }

  final now = DateTime.now();
  static const peer = DirectContact('peer', 'Mina', null);
  static const group = DirectContact('group', 'Study', null);
  final thread = <DirectMessage>[
    DirectMessage('one', 1, 'peer', 'Hello group', DateTime(2026)),
  ];

  @override
  Stream<void> watchChanges({String? conversationId}) => changes.stream;

  @override
  Future<List<DirectConversation>> inbox() async => [
    DirectConversation('direct', peer, 'Hello', now, 0),
    DirectConversation('group', group, 'Hello group', now, 1, isGroup: true),
  ];

  @override
  Future<List<DirectContact>> contacts(String accountId) async => [peer];

  @override
  Future<String> createGroup(String name, List<String> members) async {
    creates++;
    expect(name, 'Study');
    expect(members, ['peer']);
    return 'group';
  }

  @override
  Future<GroupDetails> groupDetails(String id) async =>
      GroupDetails('group', groupName, null, [
        GroupMember(
          const DirectContact('demo-account', 'Me', null),
          owner,
          isAdmin: admin,
        ),
        GroupMember(peer, !owner),
      ]);

  @override
  Future<List<DirectMessage>> messages(
    String conversationId, {
    int? before,
    int? after,
  }) async => thread.reversed.toList();

  @override
  Future<DirectMessage> send(
    String conversationId,
    String messageId,
    String body,
  ) async {
    final message = DirectMessage(
      messageId,
      thread.length + 1,
      'self',
      body,
      now,
    );
    thread.add(message);
    changes.add(null);
    return message;
  }

  @override
  Future<void> markRead(String conversationId, int sequence) async {}

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  final png = base64Decode(
    'iVBORw0KGgoAAAANSUhEUgAAACAAAAAQCAIAAAD4YuoOAAAAHUlEQVR4nGNQMnahKWIYtWDUglELRi0YtWAoWAAAiGEyEIs/dBIAAAAASUVORK5CYII=',
  );

  test('retrying the group photo does not create another group', () async {
    final repository = GroupInboxFixture()..rejectUpload = true;
    addTearDown(repository.changes.close);
    repository.photo.complete(png);
    final cubit = GroupCubit(repository, repository, 'demo-account');
    addTearDown(cubit.close);
    await cubit.load();
    cubit.rename('Study');
    cubit.toggle('peer');
    await cubit.changePhoto();
    expect(repository.uploads, 0);
    expect(await cubit.save(), isNull);
    expect(cubit.state.failure, GroupFailure.photoUpload);
    repository.rejectUpload = false;
    expect(await cubit.save(), 'group');
    expect(repository.creates, 1);
    expect(repository.uploads, 2);
    expect(repository.uploadedGroupId, 'group');
    expect(repository.uploadedPhoto?.bytes, png);
  });

  testWidgets('group creation opens the shared thread', (tester) async {
    final auth = DemoAuthenticationRepository();
    await auth.signIn(
      DemoAuthenticationRepository.email,
      DemoAuthenticationRepository.password,
    );
    final repository = GroupInboxFixture();
    addTearDown(repository.changes.close);
    await tester.pumpWidget(
      TsuishinApp(repository: auth, directMessages: (_) => repository),
    );
    await tester.pumpAndSettle();
    await tester.tap(
      find.byWidgetPredicate(
        (widget) =>
            widget is UiIconButton && widget.icon == UiIconKind.squarePencil,
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('New group'));
    await tester.pumpAndSettle();
    final header = find.descendant(
      of: find.byType(GroupPage),
      matching: find.byType(UiSheetHeader),
    );
    final close = find.descendant(
      of: header,
      matching: find.byType(UiIconButton),
    );
    final title = find.descendant(of: header, matching: find.text('New group'));
    expect(
      tester.getTopLeft(close).dx,
      closeTo(tester.getTopLeft(header).dx, .5),
    );
    expect(
      tester.getCenter(title).dx,
      closeTo(tester.getCenter(header).dx, .5),
    );
    await tester.tap(close);
    await tester.pumpAndSettle();
    expect(find.byType(GroupPage), findsNothing);
    await tester.tap(find.text('New group'));
    await tester.pumpAndSettle();
    final fields = find.descendant(
      of: find.byType(GroupPage),
      matching: find.byType(EditableText),
    );
    expect(find.text('Add members'), findsNothing);
    repository.photo.complete(png);
    await tester.tap(find.text('Add group photo'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    Navigator.of(tester.element(find.byType(ImageAdjustmentPage))).pop(png);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    Navigator.of(tester.element(find.byType(CropRotateEditor))).pop(png);
    await tester.pumpAndSettle();
    await tester.tap(
      find.byWidgetPredicate(
        (w) => w is UiIconButton && w.tooltip == 'Remove group photo',
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Add group photo'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    Navigator.of(tester.element(find.byType(ImageAdjustmentPage))).pop(png);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    Navigator.of(tester.element(find.byType(CropRotateEditor))).pop(png);
    await tester.pumpAndSettle();
    await tester.enterText(fields.first, 'Study');
    final member = find.descendant(
      of: find.byType(GroupPage),
      matching: find.text('Mina'),
    );
    await tester.tap(member.last);
    await tester.pumpAndSettle();
    expect(member, findsNWidgets(2));
    await tester.enterText(fields.last, 'other');
    await tester.pumpAndSettle();
    expect(member, findsOneWidget);
    await tester.tap(member);
    await tester.pumpAndSettle();
    expect(member, findsNothing);
    await tester.enterText(fields.last, 'min');
    await tester.pumpAndSettle();
    await tester.tap(member);
    await tester.pumpAndSettle();
    await tester.tap(
      find.descendant(
        of: find.byType(GroupPage),
        matching: find.text('Save group'),
      ),
    );
    await tester.pumpAndSettle();
    expect(repository.uploads, 1);
    expect(repository.uploadedGroupId, 'group');
    expect(repository.uploadedPhoto?.bytes, png);
    expect(find.byType(DirectThreadPage), findsOneWidget);
    expect(find.text('Hello group'), findsOneWidget);
  });

  for (final admin in [false, true]) {
    testWidgets('non-owner group details with admin rights $admin', (
      tester,
    ) async {
      final auth = DemoAuthenticationRepository();
      await auth.signIn(
        DemoAuthenticationRepository.email,
        DemoAuthenticationRepository.password,
      );
      final repository = GroupInboxFixture(owner: false, admin: admin);
      addTearDown(repository.changes.close);
      await tester.pumpWidget(
        TsuishinApp(repository: auth, directMessages: (_) => repository),
      );
      await tester.pumpAndSettle();
      for (var i = 0; i < 2; i++) {
        await tester.tap(find.text('Study'));
        await tester.pumpAndSettle();
      }
      expect(find.text('Group name'), admin ? findsNothing : findsOneWidget);
      expect(find.text('Group photo'), admin ? findsNothing : findsOneWidget);
      expect(find.text('Edit group'), admin ? findsOneWidget : findsNothing);
      expect(find.text('Add members'), admin ? findsOneWidget : findsNothing);
      expect(find.text('Leave group'), findsOneWidget);
      if (!admin) return;
      await tester.tap(find.text('Edit group'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), 'New study group');
      repository.photo.complete(png);
      await tester.tap(find.text('Change group photo'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.byType(ImageAdjustmentPage), findsOneWidget);
      Navigator.of(tester.element(find.byType(ImageAdjustmentPage))).pop();
      await tester.pumpAndSettle();
      expect(repository.uploads, 0);
      await tester.tap(find.text('Save group'));
      await tester.pumpAndSettle();
      expect(repository.groupName, 'New study group');
      expect(find.text('New study group'), findsOneWidget);
      expect(find.text('Leave group'), findsOneWidget);
    });
  }

  testWidgets('member names open profiles and keep management separate', (
    tester,
  ) async {
    final auth = DemoAuthenticationRepository();
    await auth.signIn(
      DemoAuthenticationRepository.email,
      DemoAuthenticationRepository.password,
    );
    final repository = GroupInboxFixture();
    final files = _MemberFiles();
    addTearDown(repository.changes.close);
    await tester.pumpWidget(
      TsuishinApp(
        repository: auth,
        directMessages: (_) => repository,
        profiles: DemoProfileRepository.new,
        attachments: files,
      ),
    );
    await tester.pumpAndSettle();
    Future<void> tap(Finder target) async {
      await tester.tap(target);
      await tester.pumpAndSettle();
    }

    await tap(find.text('Study'));
    await tap(find.text('Study'));
    await tap(find.text('Me'));
    expect(find.byType(ProfilePage), findsOneWidget);
    await tap(find.byType(ChatBackButton));
    await tap(
      find.byWidgetPredicate(
        (w) => w is UiIconButton && w.icon == UiIconKind.dots,
      ),
    );
    expect(find.text('Make admin'), findsOneWidget);
    await tap(find.text('Cancel'));
    files.requests.clear();
    await tap(find.text('Mina'));
    expect(find.text('Shared attachments'), findsOneWidget);
    expect(find.text('Photos'), findsOneWidget);
    await tap(find.text('Files'));
    expect(
      files.requests,
      contains(('direct', SharedAttachmentCategory.files)),
    );
    expect(files.requests.every((request) => request.$1 == 'direct'), isTrue);
    await tap(find.text('Search messages'));
    expect(
      tester
          .widget<ConversationSearchPage>(find.byType(ConversationSearchPage))
          .conversationId,
      'direct',
    );
    await tap(find.byType(ChatBackButton));
    expect(find.byType(ContactProfilePage), findsOneWidget);
    expect(repository.opened, isEmpty);
    await tap(find.text('Message'));
    expect(repository.opened, isEmpty);
    expect(
      tester
          .widget<DirectThreadPage>(find.byType(DirectThreadPage))
          .conversation
          .id,
      'direct',
    );
    await tap(find.byType(ChatBackButton));
    expect(find.byType(GroupPage), findsOneWidget);
  });

  testWidgets('direct and group chats share the inbox and thread page', (
    tester,
  ) async {
    final auth = DemoAuthenticationRepository();
    await auth.signIn(
      DemoAuthenticationRepository.email,
      DemoAuthenticationRepository.password,
    );
    final repository = GroupInboxFixture();
    addTearDown(repository.changes.close);
    await tester.pumpWidget(
      TsuishinApp(repository: auth, directMessages: (_) => repository),
    );
    await tester.pumpAndSettle();
    expect(find.text('Mina'), findsOneWidget);
    expect(find.text('Study'), findsOneWidget);
    expect(find.byType(TabBar), findsNothing);
    await tester.tap(find.text('Study'));
    await tester.pumpAndSettle();
    expect(find.byType(DirectThreadPage), findsOneWidget);
    expect(find.text('Hello group'), findsOneWidget);
    expect(find.text('Mina'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'Group reply');
    await tester.pumpAndSettle();
    await tester.tap(
      find.byWidgetPredicate(
        (widget) => widget is UiIconButton && widget.icon == UiIconKind.send,
      ),
    );
    await tester.pumpAndSettle();
    expect(repository.thread.last.body, 'Group reply');
    await tester.tap(find.text('Study'));
    await tester.pumpAndSettle();
    expect(find.byType(GroupPage), findsOneWidget);
    await tester.tap(find.byType(UiAvatar).first);
    await tester.pumpAndSettle();
    expect(find.byType(PhotoViewer), findsOneWidget);
    await tester.tap(
      find.byWidgetPredicate(
        (widget) => widget is UiIconButton && widget.icon == UiIconKind.x,
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Add members'));
    await tester.pumpAndSettle();
    final header = find.byType(UiSheetHeader);
    final close = find.descendant(
      of: header,
      matching: find.byType(UiIconButton),
    );
    expect(
      tester.getTopLeft(close).dx,
      closeTo(tester.getTopLeft(header).dx, .5),
    );
    expect(
      tester
          .getCenter(
            find.descendant(of: header, matching: find.text('Add members')),
          )
          .dx,
      closeTo(tester.getCenter(header).dx, .5),
    );
    await tester.tap(close);
    await tester.pumpAndSettle();
    expect(header, findsNothing);
    await tester.tap(find.text('Edit group'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Study draft');
    await tester.tap(find.text('Change group photo'));
    await tester.pump();
    expect(find.byType(UiSkeleton), findsNothing);
    expect(find.text('Study draft'), findsOneWidget);
    repository.photo.complete(png);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.byType(ImageAdjustmentPage), findsOneWidget);
    Navigator.of(tester.element(find.byType(ImageAdjustmentPage))).pop();
    await tester.pumpAndSettle();
    expect(repository.uploads, 0);
    expect(find.text('Study draft'), findsOneWidget);
    await tester.tap(find.text('Save group'));
    await tester.pumpAndSettle();
    expect(repository.groupName, 'Study draft');
    expect(find.text('Study draft'), findsOneWidget);
  });
}
