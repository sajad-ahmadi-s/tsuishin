import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tsuishin/core/storage/local_account_database.dart';
import 'package:tsuishin/core/storage/local_account_cache.dart';
import 'package:tsuishin/features/profile/cubit/profile_cubit.dart';
import 'package:tsuishin/features/profile/cubit/profile_details_cubit.dart';
import 'package:tsuishin/features/profile/data/cached_profile_repository.dart';
import 'package:tsuishin/features/profile/data/profile_repository.dart';
import 'package:tsuishin/features/profile/models/profile_details.dart';
import 'package:tsuishin/features/profile/models/user_profile.dart';
import 'package:tsuishin/features/profile/models/shared_attachments.dart';

class _ProfileSource implements ProfileRepository, ProfileDetailsRepository {
  final profile = Completer<UserProfile>();
  final details = Completer<ProfileDetails>();

  @override
  Future<UserProfile> read() => profile.future;

  @override
  Future<ProfileDetails> readDetails(String accountId) => details.future;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  late Directory directory;
  late LocalAccountCache cache;

  setUp(() async {
    directory = await Directory.systemTemp.createTemp('local-account-cache-');
    cache = LocalAccountCache(
      (id) => LocalAccountDatabase.testing(
        NativeDatabase(File('${directory.path}/$id.sqlite')),
      ),
    );
  });
  tearDown(() async {
    await cache.closeAccount('a');
    await cache.closeAccount('b');
    await directory.delete(recursive: true);
  });

  test(
    'v1 upgrade preserves profiles and bytes alongside persistent listings',
    () async {
      final file = File('${directory.path}/a.sqlite');
      final previous = LocalAccountDatabase.testing(NativeDatabase(file));
      const profile = UserProfile('a', 'Alice', null);
      await previous.customStatement('DROP TABLE cached_conversations');
      await previous.customStatement('PRAGMA user_version = 1');
      await previous.customStatement(
        'INSERT INTO cached_local_profiles (id, payload) VALUES (?, ?)',
        ['profile', profile.toJson()],
      );
      await previous.customStatement(
        'INSERT INTO cached_attachment_files (path, bytes, saved_at) VALUES (?, ?, ?)',
        [
          'path',
          Uint8List.fromList([1, 2]),
          1,
        ],
      );
      await previous.close();

      expect((await cache.profile('a'))?.displayName, 'Alice');
      expect(await cache.attachment('a', 'path'), [1, 2]);
      final value = cache.snapshot('a', 'thread')!;
      await value.pending;
      value.pages[(SharedAttachmentCategory.photos, 40)] = const [];
      await cache.saveSnapshot('a', 'thread', value);
      await cache.closeAccount('a');
      cache.openAccount('a');
      final restored = cache.snapshot('a', 'thread')!;
      await restored.pending;
      expect(restored.pages[(SharedAttachmentCategory.photos, 40)], isEmpty);
    },
  );

  test(
    'profile and details restore first and unchanged live data does not emit',
    () async {
      const url = 'https://example.com/storage/v1/object/sign/photos/a.jpg';
      const profile = UserProfile('a', 'Alice', '$url?token=old');
      const details = ProfileDetails(
        email: 'alice@example.com',
        bio: 'Hello',
        shareBio: true,
      );
      await cache.saveProfile('a', profile);
      await cache.saveDetails('a', details);
      final source = _ProfileSource();
      final repository = CachedProfileRepository(source, source, cache, 'a');
      final profileCubit = ProfileCubit(repository);
      final detailsCubit = ProfileDetailsCubit(repository, 'a');
      final profileStates = <ProfileState>[];
      final detailStates = <ProfileDetailsState>[];
      final pSub = profileCubit.stream.listen(profileStates.add);
      final dSub = detailsCubit.stream.listen(detailStates.add);
      final pLoad = profileCubit.load();
      final dLoad = detailsCubit.load();
      await Future.wait([
        profileCubit.stream.firstWhere(
          (s) => s.status == ProfileStatus.success,
        ),
        detailsCubit.stream.firstWhere(
          (s) => s.status == ProfileDetailsStatus.success,
        ),
      ]);
      final pCount = profileStates.length;
      final dCount = detailStates.length;
      source.profile.complete(
        const UserProfile('a', 'Alice', '$url?token=new'),
      );
      source.details.complete(
        const ProfileDetails(
          email: 'alice@example.com',
          bio: 'Hello',
          shareBio: true,
        ),
      );
      await Future.wait([pLoad, dLoad]);
      await Future<void>.delayed(Duration.zero);
      expect(profileStates.length, pCount);
      expect(detailStates.length, dCount);
      expect(profileCubit.state.profile!.avatarUrl, '$url?token=old');
      await pSub.cancel();
      await dSub.cancel();
      await profileCubit.close();
      await detailsCubit.close();
    },
  );

  test(
    'cached details survive offline and are never reused for another user',
    () async {
      const details = ProfileDetails(bio: 'Private', shareBio: false);
      await cache.saveDetails('a', details);
      final source = _ProfileSource();
      final repository = CachedProfileRepository(source, source, cache, 'a');
      expect(await repository.cachedDetails('other'), isNull);
      final cubit = ProfileDetailsCubit(repository, 'a');
      final load = cubit.load();
      await cubit.stream.firstWhere(
        (s) => s.status == ProfileDetailsStatus.success,
      );
      source.details.completeError(const SocketException('offline'));
      await load;
      expect(cubit.state.details, details);
      expect(cubit.state.status, ProfileDetailsStatus.success);
      await cubit.close();
    },
  );

  test('shared details are removed when live access fails', () async {
    const details = ProfileDetails(bio: 'Shared', shareBio: true);
    await cache.saveSharedDetails('a', 'peer', details);
    final source = _ProfileSource();
    final repository = CachedProfileRepository(source, source, cache, 'a');
    final cubit = ProfileDetailsCubit(repository, 'peer');
    final load = cubit.load();
    await cubit.stream.firstWhere(
      (s) => s.status == ProfileDetailsStatus.success,
    );
    source.details.completeError(const SocketException('offline'));
    await load;
    expect(cubit.state.status, ProfileDetailsStatus.error);
    expect(cubit.state.details, isNull);
    expect(await repository.cachedDetails('peer'), isNull);
    await cubit.close();
  });

  test(
    'full attachments persist per account and deletion removes them',
    () async {
      final bytes = Uint8List.fromList([1, 2, 3, 4]);
      await cache.saveAttachment('a', 'thread/sender/file-id', bytes);
      expect(await cache.attachment('a', 'thread/sender/file-id'), bytes);
      await cache.closeAccount('a');
      expect(await cache.attachment('b', 'thread/sender/file-id'), isNull);
      await cache.closeAccount('b');
      cache.openAccount('a');
      await cache.removeAttachment('a', 'file-id');
      expect(await cache.attachment('a', 'thread/sender/file-id'), isNull);
    },
  );
}
