import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tsuishin/core/storage/chat_database.dart';
import 'package:tsuishin/core/storage/local_account_cache.dart';
import 'package:tsuishin/core/storage/local_account_database.dart';
import 'package:tsuishin/features/direct_messages/data/cached_direct_message_repository.dart';
import 'package:tsuishin/features/direct_messages/data/direct_message_repository.dart';
import 'package:tsuishin/features/direct_messages/models/direct_message.dart';
import 'package:tsuishin/features/groups/cubit/group_cubit.dart';
import 'package:tsuishin/features/groups/data/group_repository.dart';
import 'package:tsuishin/features/groups/models/group_details.dart';
import 'package:tsuishin/features/profile/models/profile_photo.dart';

final class GroupFixture
    implements
        GroupRepository,
        DirectMessageRepository,
        GroupDetailsUpdates,
        ConversationCacheInvalidation {
  final calls = <String>[];
  var fail = false;
  var denied = false;
  Completer<void>? response;
  final updates = StreamController<void>.broadcast();
  final forgotten = <String>[];
  var name = 'Study';
  final members = <String>[];
  static const contact = DirectContact('peer', 'Peer', null);

  @override
  Future<List<DirectContact>> contacts(String accountId) async => [contact];

  @override
  Future<String> createGroup(String name, List<String> members) async {
    if (fail) throw Exception('offline');
    calls.add('create');
    this.name = name;
    this.members.addAll(members);
    return 'group';
  }

  @override
  Future<GroupDetails> groupDetails(String id) async {
    if (response case final gate?) await gate.future;
    if (denied) throw const GroupAccessDeniedException();
    return GroupDetails(id, name, null, [
      const GroupMember(DirectContact('self', 'Self', null), true),
      for (final id in members) GroupMember(DirectContact(id, id, null), false),
    ]);
  }

  @override
  Stream<void> watchGroupDetails(String id) => updates.stream;

  @override
  Future<void> forgetConversation(String id) async => forgotten.add(id);

  @override
  Future<void> updateGroup(String id, String name, List<String> members) async {
    calls.add('update');
    this.name = name;
    this.members.addAll(members);
  }

  @override
  Future<Uint8List?> pickGroupPhoto() async => null;

  @override
  Future<void> updateGroupPhoto(String id, ProfilePhoto? photo) async {
    calls.add('photo');
  }

  @override
  Future<void> manageMember(
    String id,
    String target,
    GroupMemberAction action,
  ) async {
    if (fail) throw Exception('forbidden');
    calls.add('${action.name}:$target');
    if (action == GroupMemberAction.add) members.add(target);
    if (action == GroupMemberAction.remove) members.remove(target);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  test(
    'group opens from this account, refreshes and clears on revocation',
    () async {
      final directory = await Directory.systemTemp.createTemp('group-cache-');
      addTearDown(() => directory.delete(recursive: true));
      final local = LocalAccountCache(
        (id) => LocalAccountDatabase.testing(
          NativeDatabase(File('${directory.path}/$id.sqlite')),
        ),
      );
      addTearDown(() => local.closeAccount('self'));
      final remote = GroupFixture();
      final repository = CachedDirectMessageRepository(
        remote,
        ChatDatabase.testing(NativeDatabase.memory()),
        accountId: 'self',
        localCache: local,
      );
      addTearDown(repository.close);
      addTearDown(remote.updates.close);
      final old = await repository.groupDetails('group');
      expect(repository.cachedGroupDetails('group'), same(old));
      await local.closeAccount('self');
      final other = local.snapshot('other', 'group')!;
      await other.pending;
      expect(other.group, isNull);
      await local.closeAccount('other');
      local.openAccount('self');
      remote.response = Completer<void>();
      remote.name = 'Updated';
      final cubit = GroupCubit(
        repository,
        repository,
        'self',
        groupId: 'group',
      );
      addTearDown(cubit.close);
      final refresh = cubit.load(includeContacts: false);
      final restored = await cubit.stream.firstWhere(
        (s) => s.status == GroupStatus.refreshing,
      );
      expect(restored.name, old.name);
      expect(restored.details!.ownedBy('self'), isTrue);
      remote.response!.complete();
      await refresh;
      expect(cubit.state.name, 'Updated');
      expect(repository.cachedGroupDetails('group')?.name, 'Updated');
      remote.denied = true;
      await cubit.load(includeContacts: false);
      expect(cubit.state.details, isNull);
      expect(repository.cachedGroupDetails('group'), isNull);
      await local.closeAccount('self');
      local.openAccount('self');
      final revoked = local.snapshot('self', 'group')!;
      await revoked.pending;
      expect(revoked.group, isNull);
    },
  );

  test(
    'revoked access clears details and invalidates the conversation cache',
    () async {
      final source = GroupFixture();
      final cubit = GroupCubit(source, source, 'self', groupId: 'group');
      cubit.watchThread();
      await cubit.stream.firstWhere(
        (state) => state.status == GroupStatus.success,
      );
      source.denied = true;
      source.updates.add(null);
      await cubit.stream.firstWhere(
        (state) => state.failure == GroupFailure.accessDenied,
      );
      await Future<void>.delayed(Duration.zero);
      expect(cubit.state.details, isNull);
      expect(source.forgotten, ['group']);
      await cubit.close();
      await source.updates.close();
    },
  );

  test(
    'member search excludes existing members and preserves edited names',
    () async {
      final source = GroupFixture()..members.add('peer');
      final cubit = GroupCubit(source, source, 'self', groupId: 'group');
      await cubit.load();
      expect(cubit.state.visibleContacts, isEmpty);
      cubit.rename('Draft');
      await cubit.load(includeContacts: false);
      expect(cubit.state.name, 'Draft');
      await cubit.close();
      await source.updates.close();
    },
  );
  test('member actions reload details and report failures', () async {
    final source = GroupFixture()..members.add('peer');
    final cubit = GroupCubit(source, source, 'self', groupId: 'group');
    await cubit.load();
    expect(await cubit.manageMember('peer', GroupMemberAction.remove), isTrue);
    expect(cubit.state.details!.members.length, 1);
    source.fail = true;
    expect(
      await cubit.manageMember('peer', GroupMemberAction.promote),
      isFalse,
    );
    expect(cubit.state.failure, GroupFailure.unavailable);
    await cubit.close();
  });
  test('create validates and submits selected members once', () async {
    final source = GroupFixture();
    final cubit = GroupCubit(source, source, 'self');
    await cubit.load();
    expect(await cubit.save(), isNull);
    expect(cubit.state.status, GroupStatus.error);
    expect(cubit.state.failure, GroupFailure.invalid);
    cubit.rename(' Study ');
    cubit.toggle('peer');
    expect(await cubit.save(), 'group');
    expect(source.name, 'Study');
    expect(source.members, ['peer']);
    expect(source.calls, ['create']);
    await cubit.close();
  });

  test('failed creation preserves the draft for retry', () async {
    final source = GroupFixture()..fail = true;
    final cubit = GroupCubit(source, source, 'self');
    await cubit.load();
    cubit.rename('Study');
    cubit.toggle('peer');
    expect(await cubit.save(), isNull);
    expect(cubit.state.status, GroupStatus.error);
    expect(cubit.state.selected, ['peer']);
    source.fail = false;
    expect(await cubit.save(), 'group');
    await cubit.close();
  });

  test('owner updates details and cancelled photo does not upload', () async {
    final source = GroupFixture();
    final cubit = GroupCubit(source, source, 'self', groupId: 'group');
    await cubit.load();
    expect(cubit.state.details!.ownedBy('self'), isTrue);
    expect(cubit.state.details!.ownedBy('peer'), isFalse);
    cubit.rename('  New name  ');
    cubit.toggle('peer');
    expect(await cubit.save(), 'group');
    await cubit.changePhoto();
    expect(source.calls, ['update']);
    expect(cubit.state.details!.name, 'New name');
    expect(cubit.state.name, 'New name');
    await cubit.close();
  });
}
