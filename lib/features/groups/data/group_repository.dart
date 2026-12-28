import 'dart:typed_data';

import 'package:tsuishin/features/groups/models/group_details.dart';
import 'package:tsuishin/features/profile/models/profile_photo.dart';

abstract interface class GroupRepository {
  Future<Uint8List?> pickGroupPhoto();
  Future<String> createGroup(String name, List<String> members);
  Future<GroupDetails> groupDetails(String id);
  Future<void> updateGroup(String id, String name, List<String> members);
  Future<void> updateGroupPhoto(String id, ProfilePhoto? photo);
  Future<void> manageMember(String id, String target, GroupMemberAction action);
}

abstract interface class GroupDetailsCache {
  GroupDetails? cachedGroupDetails(String id);
}

abstract interface class GroupDetailsUpdates {
  Stream<void> watchGroupDetails(String id);
}

final class GroupAccessDeniedException implements Exception {
  const GroupAccessDeniedException();
}
