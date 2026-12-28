import 'package:tsuishin/features/groups/models/group_details.dart';

bool sameGroupDetails(GroupDetails? previous, GroupDetails current) {
  if (previous == null ||
      previous.id != current.id ||
      previous.name != current.name ||
      previous.photoUrl != current.photoUrl ||
      previous.members.length != current.members.length) {
    return false;
  }
  for (var i = 0; i < current.members.length; i++) {
    final a = previous.members[i];
    final b = current.members[i];
    if (a.contact.id != b.contact.id ||
        a.contact.name != b.contact.name ||
        a.contact.avatarUrl != b.contact.avatarUrl ||
        a.isOwner != b.isOwner ||
        a.isAdmin != b.isAdmin) {
      return false;
    }
  }
  return true;
}
