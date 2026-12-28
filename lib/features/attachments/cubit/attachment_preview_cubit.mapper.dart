// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
// ignore_for_file: type=lint
// ignore_for_file: invalid_use_of_protected_member
// ignore_for_file: unused_element, unnecessary_cast, override_on_non_overriding_member
// ignore_for_file: strict_raw_type, inference_failure_on_untyped_parameter

part of 'attachment_preview_cubit.dart';

class AttachmentPreviewStateMapper
    extends ClassMapperBase<AttachmentPreviewState> {
  AttachmentPreviewStateMapper._();

  static AttachmentPreviewStateMapper? _instance;
  static AttachmentPreviewStateMapper ensureInitialized() {
    if (_instance == null) {
      MapperContainer.globals.use(_instance = AttachmentPreviewStateMapper._());
    }
    return _instance!;
  }

  @override
  final String id = 'AttachmentPreviewState';

  static AttachmentPreviewStatus _$status(AttachmentPreviewState v) => v.status;
  static const Field<AttachmentPreviewState, AttachmentPreviewStatus>
  _f$status = Field(
    'status',
    _$status,
    opt: true,
    def: AttachmentPreviewStatus.initial,
  );
  static Uint8List? _$bytes(AttachmentPreviewState v) => v.bytes;
  static const Field<AttachmentPreviewState, Uint8List> _f$bytes = Field(
    'bytes',
    _$bytes,
    opt: true,
  );
  static int _$received(AttachmentPreviewState v) => v.received;
  static const Field<AttachmentPreviewState, int> _f$received = Field(
    'received',
    _$received,
    opt: true,
    def: 0,
  );
  static int _$total(AttachmentPreviewState v) => v.total;
  static const Field<AttachmentPreviewState, int> _f$total = Field(
    'total',
    _$total,
    opt: true,
    def: 0,
  );
  static int _$revision(AttachmentPreviewState v) => v.revision;
  static const Field<AttachmentPreviewState, int> _f$revision = Field(
    'revision',
    _$revision,
    opt: true,
    def: 0,
  );
  static bool _$saving(AttachmentPreviewState v) => v.saving;
  static const Field<AttachmentPreviewState, bool> _f$saving = Field(
    'saving',
    _$saving,
    opt: true,
    def: false,
  );
  static bool _$saveFailed(AttachmentPreviewState v) => v.saveFailed;
  static const Field<AttachmentPreviewState, bool> _f$saveFailed = Field(
    'saveFailed',
    _$saveFailed,
    opt: true,
    def: false,
  );

  @override
  final MappableFields<AttachmentPreviewState> fields = const {
    #status: _f$status,
    #bytes: _f$bytes,
    #received: _f$received,
    #total: _f$total,
    #revision: _f$revision,
    #saving: _f$saving,
    #saveFailed: _f$saveFailed,
  };

  static AttachmentPreviewState _instantiate(DecodingData data) {
    return AttachmentPreviewState(
      status: data.dec(_f$status),
      bytes: data.dec(_f$bytes),
      received: data.dec(_f$received),
      total: data.dec(_f$total),
      revision: data.dec(_f$revision),
      saving: data.dec(_f$saving),
      saveFailed: data.dec(_f$saveFailed),
    );
  }

  @override
  final Function instantiate = _instantiate;
}

mixin AttachmentPreviewStateMappable {
  AttachmentPreviewStateCopyWith<
    AttachmentPreviewState,
    AttachmentPreviewState,
    AttachmentPreviewState
  >
  get copyWith =>
      _AttachmentPreviewStateCopyWithImpl<
        AttachmentPreviewState,
        AttachmentPreviewState
      >(this as AttachmentPreviewState, $identity, $identity);
}

extension AttachmentPreviewStateValueCopy<$R, $Out>
    on ObjectCopyWith<$R, AttachmentPreviewState, $Out> {
  AttachmentPreviewStateCopyWith<$R, AttachmentPreviewState, $Out>
  get $asAttachmentPreviewState => $base.as(
    (v, t, t2) => _AttachmentPreviewStateCopyWithImpl<$R, $Out>(v, t, t2),
  );
}

abstract class AttachmentPreviewStateCopyWith<
  $R,
  $In extends AttachmentPreviewState,
  $Out
>
    implements ClassCopyWith<$R, $In, $Out> {
  $R call({
    AttachmentPreviewStatus? status,
    Uint8List? bytes,
    int? received,
    int? total,
    int? revision,
    bool? saving,
    bool? saveFailed,
  });
  AttachmentPreviewStateCopyWith<$R2, $In, $Out2> $chain<$R2, $Out2>(
    Then<$Out2, $R2> t,
  );
}

class _AttachmentPreviewStateCopyWithImpl<$R, $Out>
    extends ClassCopyWithBase<$R, AttachmentPreviewState, $Out>
    implements
        AttachmentPreviewStateCopyWith<$R, AttachmentPreviewState, $Out> {
  _AttachmentPreviewStateCopyWithImpl(super.value, super.then, super.then2);

  @override
  late final ClassMapperBase<AttachmentPreviewState> $mapper =
      AttachmentPreviewStateMapper.ensureInitialized();
  @override
  $R call({
    AttachmentPreviewStatus? status,
    Object? bytes = $none,
    int? received,
    int? total,
    int? revision,
    bool? saving,
    bool? saveFailed,
  }) => $apply(
    FieldCopyWithData({
      if (status != null) #status: status,
      if (bytes != $none) #bytes: bytes,
      if (received != null) #received: received,
      if (total != null) #total: total,
      if (revision != null) #revision: revision,
      if (saving != null) #saving: saving,
      if (saveFailed != null) #saveFailed: saveFailed,
    }),
  );
  @override
  AttachmentPreviewState $make(CopyWithData data) => AttachmentPreviewState(
    status: data.get(#status, or: $value.status),
    bytes: data.get(#bytes, or: $value.bytes),
    received: data.get(#received, or: $value.received),
    total: data.get(#total, or: $value.total),
    revision: data.get(#revision, or: $value.revision),
    saving: data.get(#saving, or: $value.saving),
    saveFailed: data.get(#saveFailed, or: $value.saveFailed),
  );

  @override
  AttachmentPreviewStateCopyWith<$R2, AttachmentPreviewState, $Out2>
  $chain<$R2, $Out2>(Then<$Out2, $R2> t) =>
      _AttachmentPreviewStateCopyWithImpl<$R2, $Out2>($value, $cast, t);
}
