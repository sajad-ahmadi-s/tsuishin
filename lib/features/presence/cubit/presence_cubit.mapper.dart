// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
// ignore_for_file: type=lint
// ignore_for_file: invalid_use_of_protected_member
// ignore_for_file: unused_element, unnecessary_cast, override_on_non_overriding_member
// ignore_for_file: strict_raw_type, inference_failure_on_untyped_parameter

part of 'presence_cubit.dart';

class PresenceStateMapper extends ClassMapperBase<PresenceState> {
  PresenceStateMapper._();

  static PresenceStateMapper? _instance;
  static PresenceStateMapper ensureInitialized() {
    if (_instance == null) {
      MapperContainer.globals.use(_instance = PresenceStateMapper._());
      PresenceVisibilityMapper.ensureInitialized();
      PresenceSnapshotMapper.ensureInitialized();
    }
    return _instance!;
  }

  @override
  final String id = 'PresenceState';

  static PresenceStatus _$status(PresenceState v) => v.status;
  static const Field<PresenceState, PresenceStatus> _f$status = Field(
    'status',
    _$status,
    opt: true,
    def: PresenceStatus.initial,
  );
  static PresenceVisibility _$visibility(PresenceState v) => v.visibility;
  static const Field<PresenceState, PresenceVisibility> _f$visibility = Field(
    'visibility',
    _$visibility,
    opt: true,
    def: PresenceVisibility.hidden,
  );
  static PresenceSnapshot _$snapshot(PresenceState v) => v.snapshot;
  static const Field<PresenceState, PresenceSnapshot> _f$snapshot = Field(
    'snapshot',
    _$snapshot,
    opt: true,
    def: const PresenceSnapshot(PresenceKind.unavailable),
  );
  static PresenceVisibility? _$failedVisibility(PresenceState v) =>
      v.failedVisibility;
  static const Field<PresenceState, PresenceVisibility> _f$failedVisibility =
      Field('failedVisibility', _$failedVisibility, opt: true);

  @override
  final MappableFields<PresenceState> fields = const {
    #status: _f$status,
    #visibility: _f$visibility,
    #snapshot: _f$snapshot,
    #failedVisibility: _f$failedVisibility,
  };

  static PresenceState _instantiate(DecodingData data) {
    return PresenceState(
      status: data.dec(_f$status),
      visibility: data.dec(_f$visibility),
      snapshot: data.dec(_f$snapshot),
      failedVisibility: data.dec(_f$failedVisibility),
    );
  }

  @override
  final Function instantiate = _instantiate;

  static PresenceState fromMap(Map<String, dynamic> map) {
    return ensureInitialized().decodeMap<PresenceState>(map);
  }

  static PresenceState fromJson(String json) {
    return ensureInitialized().decodeJson<PresenceState>(json);
  }
}

mixin PresenceStateMappable {
  String toJson() {
    return PresenceStateMapper.ensureInitialized().encodeJson<PresenceState>(
      this as PresenceState,
    );
  }

  Map<String, dynamic> toMap() {
    return PresenceStateMapper.ensureInitialized().encodeMap<PresenceState>(
      this as PresenceState,
    );
  }

  PresenceStateCopyWith<PresenceState, PresenceState, PresenceState>
  get copyWith => _PresenceStateCopyWithImpl<PresenceState, PresenceState>(
    this as PresenceState,
    $identity,
    $identity,
  );
  @override
  String toString() {
    return PresenceStateMapper.ensureInitialized().stringifyValue(
      this as PresenceState,
    );
  }

  @override
  bool operator ==(Object other) {
    return PresenceStateMapper.ensureInitialized().equalsValue(
      this as PresenceState,
      other,
    );
  }

  @override
  int get hashCode {
    return PresenceStateMapper.ensureInitialized().hashValue(
      this as PresenceState,
    );
  }
}

extension PresenceStateValueCopy<$R, $Out>
    on ObjectCopyWith<$R, PresenceState, $Out> {
  PresenceStateCopyWith<$R, PresenceState, $Out> get $asPresenceState =>
      $base.as((v, t, t2) => _PresenceStateCopyWithImpl<$R, $Out>(v, t, t2));
}

abstract class PresenceStateCopyWith<$R, $In extends PresenceState, $Out>
    implements ClassCopyWith<$R, $In, $Out> {
  PresenceSnapshotCopyWith<$R, PresenceSnapshot, PresenceSnapshot> get snapshot;
  $R call({
    PresenceStatus? status,
    PresenceVisibility? visibility,
    PresenceSnapshot? snapshot,
    PresenceVisibility? failedVisibility,
  });
  PresenceStateCopyWith<$R2, $In, $Out2> $chain<$R2, $Out2>(Then<$Out2, $R2> t);
}

class _PresenceStateCopyWithImpl<$R, $Out>
    extends ClassCopyWithBase<$R, PresenceState, $Out>
    implements PresenceStateCopyWith<$R, PresenceState, $Out> {
  _PresenceStateCopyWithImpl(super.value, super.then, super.then2);

  @override
  late final ClassMapperBase<PresenceState> $mapper =
      PresenceStateMapper.ensureInitialized();
  @override
  PresenceSnapshotCopyWith<$R, PresenceSnapshot, PresenceSnapshot>
  get snapshot => $value.snapshot.copyWith.$chain((v) => call(snapshot: v));
  @override
  $R call({
    PresenceStatus? status,
    PresenceVisibility? visibility,
    PresenceSnapshot? snapshot,
    Object? failedVisibility = $none,
  }) => $apply(
    FieldCopyWithData({
      if (status != null) #status: status,
      if (visibility != null) #visibility: visibility,
      if (snapshot != null) #snapshot: snapshot,
      if (failedVisibility != $none) #failedVisibility: failedVisibility,
    }),
  );
  @override
  PresenceState $make(CopyWithData data) => PresenceState(
    status: data.get(#status, or: $value.status),
    visibility: data.get(#visibility, or: $value.visibility),
    snapshot: data.get(#snapshot, or: $value.snapshot),
    failedVisibility: data.get(#failedVisibility, or: $value.failedVisibility),
  );

  @override
  PresenceStateCopyWith<$R2, PresenceState, $Out2> $chain<$R2, $Out2>(
    Then<$Out2, $R2> t,
  ) => _PresenceStateCopyWithImpl<$R2, $Out2>($value, $cast, t);
}

