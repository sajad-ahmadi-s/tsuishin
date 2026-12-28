// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
// ignore_for_file: type=lint
// ignore_for_file: invalid_use_of_protected_member
// ignore_for_file: unused_element, unnecessary_cast, override_on_non_overriding_member
// ignore_for_file: strict_raw_type, inference_failure_on_untyped_parameter

part of 'profile_cubit.dart';

class ProfileStateMapper extends ClassMapperBase<ProfileState> {
  ProfileStateMapper._();

  static ProfileStateMapper? _instance;
  static ProfileStateMapper ensureInitialized() {
    if (_instance == null) {
      MapperContainer.globals.use(_instance = ProfileStateMapper._());
      UserProfileMapper.ensureInitialized();
    }
    return _instance!;
  }

  @override
  final String id = 'ProfileState';

  static ProfileStatus _$status(ProfileState v) => v.status;
  static const Field<ProfileState, ProfileStatus> _f$status = Field(
    'status',
    _$status,
    opt: true,
    def: ProfileStatus.initial,
  );
  static UserProfile? _$profile(ProfileState v) => v.profile;
  static const Field<ProfileState, UserProfile> _f$profile = Field(
    'profile',
    _$profile,
    opt: true,
  );
  static bool _$invalidName(ProfileState v) => v.invalidName;
  static const Field<ProfileState, bool> _f$invalidName = Field(
    'invalidName',
    _$invalidName,
    opt: true,
    def: false,
  );
  static bool _$saved(ProfileState v) => v.saved;
  static const Field<ProfileState, bool> _f$saved = Field(
    'saved',
    _$saved,
    opt: true,
    def: false,
  );
  static ProfilePhotoStatus _$photoStatus(ProfileState v) => v.photoStatus;
  static const Field<ProfileState, ProfilePhotoStatus> _f$photoStatus = Field(
    'photoStatus',
    _$photoStatus,
    opt: true,
    def: ProfilePhotoStatus.initial,
  );
  static ProfilePhotoError? _$photoError(ProfileState v) => v.photoError;
  static const Field<ProfileState, ProfilePhotoError> _f$photoError = Field(
    'photoError',
    _$photoError,
    opt: true,
  );
  static String? _$cleanupPath(ProfileState v) => v.cleanupPath;
  static const Field<ProfileState, String> _f$cleanupPath = Field(
    'cleanupPath',
    _$cleanupPath,
    opt: true,
  );

  @override
  final MappableFields<ProfileState> fields = const {
    #status: _f$status,
    #profile: _f$profile,
    #invalidName: _f$invalidName,
    #saved: _f$saved,
    #photoStatus: _f$photoStatus,
    #photoError: _f$photoError,
    #cleanupPath: _f$cleanupPath,
  };

  static ProfileState _instantiate(DecodingData data) {
    return ProfileState(
      status: data.dec(_f$status),
      profile: data.dec(_f$profile),
      invalidName: data.dec(_f$invalidName),
      saved: data.dec(_f$saved),
      photoStatus: data.dec(_f$photoStatus),
      photoError: data.dec(_f$photoError),
      cleanupPath: data.dec(_f$cleanupPath),
    );
  }

  @override
  final Function instantiate = _instantiate;

  static ProfileState fromMap(Map<String, dynamic> map) {
    return ensureInitialized().decodeMap<ProfileState>(map);
  }

  static ProfileState fromJson(String json) {
    return ensureInitialized().decodeJson<ProfileState>(json);
  }
}

mixin ProfileStateMappable {
  String toJson() {
    return ProfileStateMapper.ensureInitialized().encodeJson<ProfileState>(
      this as ProfileState,
    );
  }

  Map<String, dynamic> toMap() {
    return ProfileStateMapper.ensureInitialized().encodeMap<ProfileState>(
      this as ProfileState,
    );
  }

  ProfileStateCopyWith<ProfileState, ProfileState, ProfileState> get copyWith =>
      _ProfileStateCopyWithImpl<ProfileState, ProfileState>(
        this as ProfileState,
        $identity,
        $identity,
      );
  @override
  String toString() {
    return ProfileStateMapper.ensureInitialized().stringifyValue(
      this as ProfileState,
    );
  }

  @override
  bool operator ==(Object other) {
    return ProfileStateMapper.ensureInitialized().equalsValue(
      this as ProfileState,
      other,
    );
  }

  @override
  int get hashCode {
    return ProfileStateMapper.ensureInitialized().hashValue(
      this as ProfileState,
    );
  }
}

extension ProfileStateValueCopy<$R, $Out>
    on ObjectCopyWith<$R, ProfileState, $Out> {
  ProfileStateCopyWith<$R, ProfileState, $Out> get $asProfileState =>
      $base.as((v, t, t2) => _ProfileStateCopyWithImpl<$R, $Out>(v, t, t2));
}

abstract class ProfileStateCopyWith<$R, $In extends ProfileState, $Out>
    implements ClassCopyWith<$R, $In, $Out> {
  UserProfileCopyWith<$R, UserProfile, UserProfile>? get profile;
  $R call({
    ProfileStatus? status,
    UserProfile? profile,
    bool? invalidName,
    bool? saved,
    ProfilePhotoStatus? photoStatus,
    ProfilePhotoError? photoError,
    String? cleanupPath,
  });
  ProfileStateCopyWith<$R2, $In, $Out2> $chain<$R2, $Out2>(Then<$Out2, $R2> t);
}

class _ProfileStateCopyWithImpl<$R, $Out>
    extends ClassCopyWithBase<$R, ProfileState, $Out>
    implements ProfileStateCopyWith<$R, ProfileState, $Out> {
  _ProfileStateCopyWithImpl(super.value, super.then, super.then2);

  @override
  late final ClassMapperBase<ProfileState> $mapper =
      ProfileStateMapper.ensureInitialized();
  @override
  UserProfileCopyWith<$R, UserProfile, UserProfile>? get profile =>
      $value.profile?.copyWith.$chain((v) => call(profile: v));
  @override
  $R call({
    ProfileStatus? status,
    Object? profile = $none,
    bool? invalidName,
    bool? saved,
    ProfilePhotoStatus? photoStatus,
    Object? photoError = $none,
    Object? cleanupPath = $none,
  }) => $apply(
    FieldCopyWithData({
      if (status != null) #status: status,
      if (profile != $none) #profile: profile,
      if (invalidName != null) #invalidName: invalidName,
      if (saved != null) #saved: saved,
      if (photoStatus != null) #photoStatus: photoStatus,
      if (photoError != $none) #photoError: photoError,
      if (cleanupPath != $none) #cleanupPath: cleanupPath,
    }),
  );
  @override
  ProfileState $make(CopyWithData data) => ProfileState(
    status: data.get(#status, or: $value.status),
    profile: data.get(#profile, or: $value.profile),
    invalidName: data.get(#invalidName, or: $value.invalidName),
    saved: data.get(#saved, or: $value.saved),
    photoStatus: data.get(#photoStatus, or: $value.photoStatus),
    photoError: data.get(#photoError, or: $value.photoError),
    cleanupPath: data.get(#cleanupPath, or: $value.cleanupPath),
  );

  @override
  ProfileStateCopyWith<$R2, ProfileState, $Out2> $chain<$R2, $Out2>(
    Then<$Out2, $R2> t,
  ) => _ProfileStateCopyWithImpl<$R2, $Out2>($value, $cast, t);
}

