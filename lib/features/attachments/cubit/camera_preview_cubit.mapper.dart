// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
// ignore_for_file: type=lint
// ignore_for_file: invalid_use_of_protected_member
// ignore_for_file: unused_element, unnecessary_cast, override_on_non_overriding_member
// ignore_for_file: strict_raw_type, inference_failure_on_untyped_parameter

part of 'camera_preview_cubit.dart';

class CameraPreviewStateMapper extends ClassMapperBase<CameraPreviewState> {
  CameraPreviewStateMapper._();

  static CameraPreviewStateMapper? _instance;
  static CameraPreviewStateMapper ensureInitialized() {
    if (_instance == null) {
      MapperContainer.globals.use(_instance = CameraPreviewStateMapper._());
    }
    return _instance!;
  }

  @override
  final String id = 'CameraPreviewState';

  static CameraPreviewStatus _$status(CameraPreviewState v) => v.status;
  static const Field<CameraPreviewState, CameraPreviewStatus> _f$status = Field(
    'status',
    _$status,
    opt: true,
    def: CameraPreviewStatus.initial,
  );
  static int? _$textureId(CameraPreviewState v) => v.textureId;
  static const Field<CameraPreviewState, int> _f$textureId = Field(
    'textureId',
    _$textureId,
    opt: true,
  );
  static int _$revision(CameraPreviewState v) => v.revision;
  static const Field<CameraPreviewState, int> _f$revision = Field(
    'revision',
    _$revision,
    opt: true,
    def: 0,
  );

  @override
  final MappableFields<CameraPreviewState> fields = const {
    #status: _f$status,
    #textureId: _f$textureId,
    #revision: _f$revision,
  };

  static CameraPreviewState _instantiate(DecodingData data) {
    return CameraPreviewState(
      status: data.dec(_f$status),
      textureId: data.dec(_f$textureId),
      revision: data.dec(_f$revision),
    );
  }

  @override
  final Function instantiate = _instantiate;

  static CameraPreviewState fromMap(Map<String, dynamic> map) {
    return ensureInitialized().decodeMap<CameraPreviewState>(map);
  }

  static CameraPreviewState fromJson(String json) {
    return ensureInitialized().decodeJson<CameraPreviewState>(json);
  }
}

mixin CameraPreviewStateMappable {
  String toJson() {
    return CameraPreviewStateMapper.ensureInitialized()
        .encodeJson<CameraPreviewState>(this as CameraPreviewState);
  }

  Map<String, dynamic> toMap() {
    return CameraPreviewStateMapper.ensureInitialized()
        .encodeMap<CameraPreviewState>(this as CameraPreviewState);
  }

  CameraPreviewStateCopyWith<
    CameraPreviewState,
    CameraPreviewState,
    CameraPreviewState
  >
  get copyWith =>
      _CameraPreviewStateCopyWithImpl<CameraPreviewState, CameraPreviewState>(
        this as CameraPreviewState,
        $identity,
        $identity,
      );
  @override
  String toString() {
    return CameraPreviewStateMapper.ensureInitialized().stringifyValue(
      this as CameraPreviewState,
    );
  }

  @override
  bool operator ==(Object other) {
    return CameraPreviewStateMapper.ensureInitialized().equalsValue(
      this as CameraPreviewState,
      other,
    );
  }

  @override
  int get hashCode {
    return CameraPreviewStateMapper.ensureInitialized().hashValue(
      this as CameraPreviewState,
    );
  }
}

extension CameraPreviewStateValueCopy<$R, $Out>
    on ObjectCopyWith<$R, CameraPreviewState, $Out> {
  CameraPreviewStateCopyWith<$R, CameraPreviewState, $Out>
  get $asCameraPreviewState => $base.as(
    (v, t, t2) => _CameraPreviewStateCopyWithImpl<$R, $Out>(v, t, t2),
  );
}

abstract class CameraPreviewStateCopyWith<
  $R,
  $In extends CameraPreviewState,
  $Out
>
    implements ClassCopyWith<$R, $In, $Out> {
  $R call({CameraPreviewStatus? status, int? textureId, int? revision});
  CameraPreviewStateCopyWith<$R2, $In, $Out2> $chain<$R2, $Out2>(
    Then<$Out2, $R2> t,
  );
}

class _CameraPreviewStateCopyWithImpl<$R, $Out>
    extends ClassCopyWithBase<$R, CameraPreviewState, $Out>
    implements CameraPreviewStateCopyWith<$R, CameraPreviewState, $Out> {
  _CameraPreviewStateCopyWithImpl(super.value, super.then, super.then2);

  @override
  late final ClassMapperBase<CameraPreviewState> $mapper =
      CameraPreviewStateMapper.ensureInitialized();
  @override
  $R call({
    CameraPreviewStatus? status,
    Object? textureId = $none,
    int? revision,
  }) => $apply(
    FieldCopyWithData({
      if (status != null) #status: status,
      if (textureId != $none) #textureId: textureId,
      if (revision != null) #revision: revision,
    }),
  );
  @override
  CameraPreviewState $make(CopyWithData data) => CameraPreviewState(
    status: data.get(#status, or: $value.status),
    textureId: data.get(#textureId, or: $value.textureId),
    revision: data.get(#revision, or: $value.revision),
  );

  @override
  CameraPreviewStateCopyWith<$R2, CameraPreviewState, $Out2> $chain<$R2, $Out2>(
    Then<$Out2, $R2> t,
  ) => _CameraPreviewStateCopyWithImpl<$R2, $Out2>($value, $cast, t);
}
