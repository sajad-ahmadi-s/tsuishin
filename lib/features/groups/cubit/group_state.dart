part of 'group_cubit.dart';

enum GroupStatus { initial, loading, updatingPhoto, refreshing, success, error }

enum GroupFailure { invalid, photoUpload, unavailable, accessDenied }

@MappableClass(generateMethods: GenerateMethods.copy)
final class GroupState with GroupStateMappable {
  const GroupState({
    this.status = GroupStatus.initial,
    this.failure,
    this.name = '',
    this.contacts = const [],
    this.visibleContacts = const [],
    this.query = '',
    this.selected = const [],
    this.details,
    this.photo,
    this.createdGroupId,
  });

  final GroupStatus status;
  final GroupFailure? failure;
  final String name;
  final List<DirectContact> contacts;
  final List<DirectContact> visibleContacts;
  final String query;
  final List<String> selected;
  final GroupDetails? details;
  final ProfilePhoto? photo;
  final String? createdGroupId;
  bool get busy =>
      status == GroupStatus.loading ||
      status == GroupStatus.updatingPhoto ||
      status == GroupStatus.refreshing;
}
