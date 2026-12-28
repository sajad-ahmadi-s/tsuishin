import 'package:tsuishin/features/direct_messages/models/direct_message.dart';

final class GroupMember {
  const GroupMember(this.contact, this.isOwner, {this.isAdmin = false});
  final DirectContact contact;
  final bool isOwner;
  final bool isAdmin;
}

enum GroupMemberAction { add, remove, promote, demote, transfer, leave }

final class GroupDetails {
  const GroupDetails(this.id, this.name, this.photoUrl, this.members);
  final String id;
  final String name;
  final String? photoUrl;
  final List<GroupMember> members;

  bool ownedBy(String accountId) =>
      members.any((member) => member.isOwner && member.contact.id == accountId);

  bool administeredBy(String accountId) => members.any(
    (member) =>
        member.contact.id == accountId && (member.isOwner || member.isAdmin),
  );
}
