// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
// ignore_for_file: type=lint
// ignore_for_file: invalid_use_of_protected_member
// ignore_for_file: unused_element, unnecessary_cast, override_on_non_overriding_member
// ignore_for_file: strict_raw_type, inference_failure_on_untyped_parameter

part of 'group_cubit.dart';

class GroupStateMapper extends ClassMapperBase<GroupState> {
  GroupStateMapper._();

  static GroupStateMapper? _instance;
  static GroupStateMapper ensureInitialized() {
    if (_instance == null) {
      MapperContainer.globals.use(_instance = GroupStateMapper._());
      DirectContactMapper.ensureInitialized();
    }
    return _instance!;
  }

  @override
  final String id = 'GroupState';

  static GroupStatus _$status(GroupState v) => v.status;
  static const Field<GroupState, GroupStatus> _f$status = Field(
    'status',
    _$status,
    opt: true,
    def: GroupStatus.initial,
  );
  static GroupFailure? _$failure(GroupState v) => v.failure;
  static const Field<GroupState, GroupFailure> _f$failure = Field(
    'failure',
    _$failure,
    opt: true,
  );
  static String _$name(GroupState v) => v.name;
  static const Field<GroupState, String> _f$name = Field(
    'name',
    _$name,
    opt: true,
    def: '',
  );
  static List<DirectContact> _$contacts(GroupState v) => v.contacts;
  static const Field<GroupState, List<DirectContact>> _f$contacts = Field(
    'contacts',
    _$contacts,
    opt: true,
    def: const [],
  );
  static List<DirectContact> _$visibleContacts(GroupState v) =>
      v.visibleContacts;
  static const Field<GroupState, List<DirectContact>> _f$visibleContacts =
      Field('visibleContacts', _$visibleContacts, opt: true, def: const []);
  static String _$query(GroupState v) => v.query;
  static const Field<GroupState, String> _f$query = Field(
    'query',
    _$query,
    opt: true,
    def: '',
  );
  static List<String> _$selected(GroupState v) => v.selected;
  static const Field<GroupState, List<String>> _f$selected = Field(
    'selected',
    _$selected,
    opt: true,
    def: const [],
  );
  static GroupDetails? _$details(GroupState v) => v.details;
  static const Field<GroupState, GroupDetails> _f$details = Field(
    'details',
    _$details,
    opt: true,
  );
  static ProfilePhoto? _$photo(GroupState v) => v.photo;
  static const Field<GroupState, ProfilePhoto> _f$photo = Field(
    'photo',
    _$photo,
    opt: true,
  );
  static String? _$createdGroupId(GroupState v) => v.createdGroupId;
  static const Field<GroupState, String> _f$createdGroupId = Field(
    'createdGroupId',
    _$createdGroupId,
    opt: true,
  );

  @override
  final MappableFields<GroupState> fields = const {
    #status: _f$status,
    #failure: _f$failure,
    #name: _f$name,
    #contacts: _f$contacts,
    #visibleContacts: _f$visibleContacts,
    #query: _f$query,
    #selected: _f$selected,
    #details: _f$details,
    #photo: _f$photo,
    #createdGroupId: _f$createdGroupId,
  };

  static GroupState _instantiate(DecodingData data) {
    return GroupState(
      status: data.dec(_f$status),
      failure: data.dec(_f$failure),
      name: data.dec(_f$name),
      contacts: data.dec(_f$contacts),
      visibleContacts: data.dec(_f$visibleContacts),
      query: data.dec(_f$query),
      selected: data.dec(_f$selected),
      details: data.dec(_f$details),
      photo: data.dec(_f$photo),
      createdGroupId: data.dec(_f$createdGroupId),
    );
  }

  @override
  final Function instantiate = _instantiate;
}

mixin GroupStateMappable {
  GroupStateCopyWith<GroupState, GroupState, GroupState> get copyWith =>
      _GroupStateCopyWithImpl<GroupState, GroupState>(
        this as GroupState,
        $identity,
        $identity,
      );
}

extension GroupStateValueCopy<$R, $Out>
    on ObjectCopyWith<$R, GroupState, $Out> {
  GroupStateCopyWith<$R, GroupState, $Out> get $asGroupState =>
      $base.as((v, t, t2) => _GroupStateCopyWithImpl<$R, $Out>(v, t, t2));
}

abstract class GroupStateCopyWith<$R, $In extends GroupState, $Out>
    implements ClassCopyWith<$R, $In, $Out> {
  ListCopyWith<
    $R,
    DirectContact,
    DirectContactCopyWith<$R, DirectContact, DirectContact>
  >
  get contacts;
  ListCopyWith<
    $R,
    DirectContact,
    DirectContactCopyWith<$R, DirectContact, DirectContact>
  >
  get visibleContacts;
  ListCopyWith<$R, String, ObjectCopyWith<$R, String, String>> get selected;
  $R call({
    GroupStatus? status,
    GroupFailure? failure,
    String? name,
    List<DirectContact>? contacts,
    List<DirectContact>? visibleContacts,
    String? query,
    List<String>? selected,
    GroupDetails? details,
    ProfilePhoto? photo,
    String? createdGroupId,
  });
  GroupStateCopyWith<$R2, $In, $Out2> $chain<$R2, $Out2>(Then<$Out2, $R2> t);
}

class _GroupStateCopyWithImpl<$R, $Out>
    extends ClassCopyWithBase<$R, GroupState, $Out>
    implements GroupStateCopyWith<$R, GroupState, $Out> {
  _GroupStateCopyWithImpl(super.value, super.then, super.then2);

  @override
  late final ClassMapperBase<GroupState> $mapper =
      GroupStateMapper.ensureInitialized();
  @override
  ListCopyWith<
    $R,
    DirectContact,
    DirectContactCopyWith<$R, DirectContact, DirectContact>
  >
  get contacts => ListCopyWith(
    $value.contacts,
    (v, t) => v.copyWith.$chain(t),
    (v) => call(contacts: v),
  );
  @override
  ListCopyWith<
    $R,
    DirectContact,
    DirectContactCopyWith<$R, DirectContact, DirectContact>
  >
  get visibleContacts => ListCopyWith(
    $value.visibleContacts,
    (v, t) => v.copyWith.$chain(t),
    (v) => call(visibleContacts: v),
  );
  @override
  ListCopyWith<$R, String, ObjectCopyWith<$R, String, String>> get selected =>
      ListCopyWith(
        $value.selected,
        (v, t) => ObjectCopyWith(v, $identity, t),
        (v) => call(selected: v),
      );
  @override
  $R call({
    GroupStatus? status,
    Object? failure = $none,
    String? name,
    List<DirectContact>? contacts,
    List<DirectContact>? visibleContacts,
    String? query,
    List<String>? selected,
    Object? details = $none,
    Object? photo = $none,
    Object? createdGroupId = $none,
  }) => $apply(
    FieldCopyWithData({
      if (status != null) #status: status,
      if (failure != $none) #failure: failure,
      if (name != null) #name: name,
      if (contacts != null) #contacts: contacts,
      if (visibleContacts != null) #visibleContacts: visibleContacts,
      if (query != null) #query: query,
      if (selected != null) #selected: selected,
      if (details != $none) #details: details,
      if (photo != $none) #photo: photo,
      if (createdGroupId != $none) #createdGroupId: createdGroupId,
    }),
  );
  @override
  GroupState $make(CopyWithData data) => GroupState(
    status: data.get(#status, or: $value.status),
    failure: data.get(#failure, or: $value.failure),
    name: data.get(#name, or: $value.name),
    contacts: data.get(#contacts, or: $value.contacts),
    visibleContacts: data.get(#visibleContacts, or: $value.visibleContacts),
    query: data.get(#query, or: $value.query),
    selected: data.get(#selected, or: $value.selected),
    details: data.get(#details, or: $value.details),
    photo: data.get(#photo, or: $value.photo),
    createdGroupId: data.get(#createdGroupId, or: $value.createdGroupId),
  );

  @override
  GroupStateCopyWith<$R2, GroupState, $Out2> $chain<$R2, $Out2>(
    Then<$Out2, $R2> t,
  ) => _GroupStateCopyWithImpl<$R2, $Out2>($value, $cast, t);
}
