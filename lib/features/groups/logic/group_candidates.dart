import 'package:tsuishin/features/direct_messages/models/direct_message.dart';
import 'package:tsuishin/features/groups/models/group_details.dart';

List<DirectContact> groupCandidates(
  List<DirectContact> contacts,
  GroupDetails? details,
  String query,
) {
  final members =
      details?.members.map((member) => member.contact.id).toSet() ?? {};
  final term = query.trim().toLowerCase();
  return contacts
      .where(
        (contact) =>
            !members.contains(contact.id) &&
            contact.name.toLowerCase().contains(term),
      )
      .toList();
}
