// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
// ignore_for_file: type=lint
// ignore_for_file: invalid_use_of_protected_member
// ignore_for_file: unused_element, unnecessary_cast, override_on_non_overriding_member
// ignore_for_file: strict_raw_type, inference_failure_on_untyped_parameter

part of 'attachment_cleanup_cubit.dart';

class AttachmentCleanupStateMapper
    extends ClassMapperBase<AttachmentCleanupState> {
  AttachmentCleanupStateMapper._();

  static AttachmentCleanupStateMapper? _instance;
  static AttachmentCleanupStateMapper ensureInitialized() {
    if (_instance == null) {
      MapperContainer.globals.use(_instance = AttachmentCleanupStateMapper._());
    }
    return _instance!;
  }

  @override
  final String id = 'AttachmentCleanupState';

  static AttachmentCleanupStatus _$status(AttachmentCleanupState v) => v.status;
  static const Field<AttachmentCleanupState, AttachmentCleanupStatus>
  _f$status = Field(
    'status',
    _$status,
    opt: true,
    def: AttachmentCleanupStatus.initial,
  );

  @override
  final MappableFields<AttachmentCleanupState> fields = const {
    #status: _f$status,
  };

  static AttachmentCleanupState _instantiate(DecodingData data) {
    return AttachmentCleanupState(status: data.dec(_f$status));
  }

  @override
  final Function instantiate = _instantiate;

  static AttachmentCleanupState fromMap(Map<String, dynamic> map) {
    return ensureInitialized().decodeMap<AttachmentCleanupState>(map);
  }

  static AttachmentCleanupState fromJson(String json) {
    return ensureInitialized().decodeJson<AttachmentCleanupState>(json);
  }
}

mixin AttachmentCleanupStateMappable {
  String toJson() {
    return AttachmentCleanupStateMapper.ensureInitialized()
        .encodeJson<AttachmentCleanupState>(this as AttachmentCleanupState);
  }

  Map<String, dynamic> toMap() {
    return AttachmentCleanupStateMapper.ensureInitialized()
        .encodeMap<AttachmentCleanupState>(this as AttachmentCleanupState);
  }

  AttachmentCleanupStateCopyWith<
    AttachmentCleanupState,
    AttachmentCleanupState,
    AttachmentCleanupState
  >
  get copyWith =>
      _AttachmentCleanupStateCopyWithImpl<
        AttachmentCleanupState,
        AttachmentCleanupState
      >(this as AttachmentCleanupState, $identity, $identity);
  @override
  String toString() {
    return AttachmentCleanupStateMapper.ensureInitialized().stringifyValue(
      this as AttachmentCleanupState,
    );
  }

  @override
  bool operator ==(Object other) {
    return AttachmentCleanupStateMapper.ensureInitialized().equalsValue(
      this as AttachmentCleanupState,
      other,
    );
  }

  @override
  int get hashCode {
    return AttachmentCleanupStateMapper.ensureInitialized().hashValue(
      this as AttachmentCleanupState,
    );
  }
}

extension AttachmentCleanupStateValueCopy<$R, $Out>
    on ObjectCopyWith<$R, AttachmentCleanupState, $Out> {
  AttachmentCleanupStateCopyWith<$R, AttachmentCleanupState, $Out>
  get $asAttachmentCleanupState => $base.as(
    (v, t, t2) => _AttachmentCleanupStateCopyWithImpl<$R, $Out>(v, t, t2),
  );
}

abstract class AttachmentCleanupStateCopyWith<
  $R,
  $In extends AttachmentCleanupState,
  $Out
>
    implements ClassCopyWith<$R, $In, $Out> {
  $R call({AttachmentCleanupStatus? status});
  AttachmentCleanupStateCopyWith<$R2, $In, $Out2> $chain<$R2, $Out2>(
    Then<$Out2, $R2> t,
  );
}

class _AttachmentCleanupStateCopyWithImpl<$R, $Out>
    extends ClassCopyWithBase<$R, AttachmentCleanupState, $Out>
    implements
        AttachmentCleanupStateCopyWith<$R, AttachmentCleanupState, $Out> {
  _AttachmentCleanupStateCopyWithImpl(super.value, super.then, super.then2);

  @override
  late final ClassMapperBase<AttachmentCleanupState> $mapper =
      AttachmentCleanupStateMapper.ensureInitialized();
  @override
  $R call({AttachmentCleanupStatus? status}) =>
      $apply(FieldCopyWithData({if (status != null) #status: status}));
  @override
  AttachmentCleanupState $make(CopyWithData data) =>
      AttachmentCleanupState(status: data.get(#status, or: $value.status));

  @override
  AttachmentCleanupStateCopyWith<$R2, AttachmentCleanupState, $Out2>
  $chain<$R2, $Out2>(Then<$Out2, $R2> t) =>
      _AttachmentCleanupStateCopyWithImpl<$R2, $Out2>($value, $cast, t);
}
