// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
// ignore_for_file: type=lint
// ignore_for_file: invalid_use_of_protected_member
// ignore_for_file: unused_element, unnecessary_cast, override_on_non_overriding_member
// ignore_for_file: strict_raw_type, inference_failure_on_untyped_parameter

part of 'profile_details_cubit.dart';

class ProfileDetailsStateMapper extends ClassMapperBase<ProfileDetailsState> {
  ProfileDetailsStateMapper._();

  static ProfileDetailsStateMapper? _instance;
  static ProfileDetailsStateMapper ensureInitialized() {
    if (_instance == null) {
      MapperContainer.globals.use(_instance = ProfileDetailsStateMapper._());
    }
    return _instance!;
  }

  @override
  final String id = 'ProfileDetailsState';

  static ProfileDetailsStatus _$status(ProfileDetailsState v) => v.status;
  static const Field<ProfileDetailsState, ProfileDetailsStatus> _f$status =
      Field('status', _$status, opt: true, def: ProfileDetailsStatus.initial);
  static ProfileDetails? _$details(ProfileDetailsState v) => v.details;
  static const Field<ProfileDetailsState, ProfileDetails> _f$details = Field(
    'details',
    _$details,
    opt: true,
  );

  @override
  final MappableFields<ProfileDetailsState> fields = const {
    #status: _f$status,
    #details: _f$details,
  };

  static ProfileDetailsState _instantiate(DecodingData data) {
    return ProfileDetailsState(
      status: data.dec(_f$status),
      details: data.dec(_f$details),
    );
  }

  @override
  final Function instantiate = _instantiate;
}

mixin ProfileDetailsStateMappable {
  ProfileDetailsStateCopyWith<
    ProfileDetailsState,
    ProfileDetailsState,
    ProfileDetailsState
  >
  get copyWith =>
      _ProfileDetailsStateCopyWithImpl<
        ProfileDetailsState,
        ProfileDetailsState
      >(this as ProfileDetailsState, $identity, $identity);
}

extension ProfileDetailsStateValueCopy<$R, $Out>
    on ObjectCopyWith<$R, ProfileDetailsState, $Out> {
  ProfileDetailsStateCopyWith<$R, ProfileDetailsState, $Out>
  get $asProfileDetailsState => $base.as(
    (v, t, t2) => _ProfileDetailsStateCopyWithImpl<$R, $Out>(v, t, t2),
  );
}

abstract class ProfileDetailsStateCopyWith<
  $R,
  $In extends ProfileDetailsState,
  $Out
>
    implements ClassCopyWith<$R, $In, $Out> {
  $R call({ProfileDetailsStatus? status, ProfileDetails? details});
  ProfileDetailsStateCopyWith<$R2, $In, $Out2> $chain<$R2, $Out2>(
    Then<$Out2, $R2> t,
  );
}

class _ProfileDetailsStateCopyWithImpl<$R, $Out>
    extends ClassCopyWithBase<$R, ProfileDetailsState, $Out>
    implements ProfileDetailsStateCopyWith<$R, ProfileDetailsState, $Out> {
  _ProfileDetailsStateCopyWithImpl(super.value, super.then, super.then2);

  @override
  late final ClassMapperBase<ProfileDetailsState> $mapper =
      ProfileDetailsStateMapper.ensureInitialized();
  @override
  $R call({ProfileDetailsStatus? status, Object? details = $none}) => $apply(
    FieldCopyWithData({
      if (status != null) #status: status,
      if (details != $none) #details: details,
    }),
  );
  @override
  ProfileDetailsState $make(CopyWithData data) => ProfileDetailsState(
    status: data.get(#status, or: $value.status),
    details: data.get(#details, or: $value.details),
  );

  @override
  ProfileDetailsStateCopyWith<$R2, ProfileDetailsState, $Out2>
  $chain<$R2, $Out2>(Then<$Out2, $R2> t) =>
      _ProfileDetailsStateCopyWithImpl<$R2, $Out2>($value, $cast, t);
}
