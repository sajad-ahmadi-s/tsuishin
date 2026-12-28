// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
// ignore_for_file: type=lint
// ignore_for_file: invalid_use_of_protected_member
// ignore_for_file: unused_element, unnecessary_cast, override_on_non_overriding_member
// ignore_for_file: strict_raw_type, inference_failure_on_untyped_parameter

part of 'voice_recording_cubit.dart';

class VoiceRecordingStateMapper extends ClassMapperBase<VoiceRecordingState> {
  VoiceRecordingStateMapper._();

  static VoiceRecordingStateMapper? _instance;
  static VoiceRecordingStateMapper ensureInitialized() {
    if (_instance == null) {
      MapperContainer.globals.use(_instance = VoiceRecordingStateMapper._());
    }
    return _instance!;
  }

  @override
  final String id = 'VoiceRecordingState';

  static VoiceRecordingStatus _$status(VoiceRecordingState v) => v.status;
  static const Field<VoiceRecordingState, VoiceRecordingStatus> _f$status =
      Field('status', _$status, opt: true, def: VoiceRecordingStatus.initial);
  static int _$seconds(VoiceRecordingState v) => v.seconds;
  static const Field<VoiceRecordingState, int> _f$seconds = Field(
    'seconds',
    _$seconds,
    opt: true,
    def: 0,
  );

  @override
  final MappableFields<VoiceRecordingState> fields = const {
    #status: _f$status,
    #seconds: _f$seconds,
  };

  static VoiceRecordingState _instantiate(DecodingData data) {
    return VoiceRecordingState(
      status: data.dec(_f$status),
      seconds: data.dec(_f$seconds),
    );
  }

  @override
  final Function instantiate = _instantiate;

  static VoiceRecordingState fromMap(Map<String, dynamic> map) {
    return ensureInitialized().decodeMap<VoiceRecordingState>(map);
  }

  static VoiceRecordingState fromJson(String json) {
    return ensureInitialized().decodeJson<VoiceRecordingState>(json);
  }
}

mixin VoiceRecordingStateMappable {
  String toJson() {
    return VoiceRecordingStateMapper.ensureInitialized()
        .encodeJson<VoiceRecordingState>(this as VoiceRecordingState);
  }

  Map<String, dynamic> toMap() {
    return VoiceRecordingStateMapper.ensureInitialized()
        .encodeMap<VoiceRecordingState>(this as VoiceRecordingState);
  }

  VoiceRecordingStateCopyWith<
    VoiceRecordingState,
    VoiceRecordingState,
    VoiceRecordingState
  >
  get copyWith =>
      _VoiceRecordingStateCopyWithImpl<
        VoiceRecordingState,
        VoiceRecordingState
      >(this as VoiceRecordingState, $identity, $identity);
  @override
  String toString() {
    return VoiceRecordingStateMapper.ensureInitialized().stringifyValue(
      this as VoiceRecordingState,
    );
  }

  @override
  bool operator ==(Object other) {
    return VoiceRecordingStateMapper.ensureInitialized().equalsValue(
      this as VoiceRecordingState,
      other,
    );
  }

  @override
  int get hashCode {
    return VoiceRecordingStateMapper.ensureInitialized().hashValue(
      this as VoiceRecordingState,
    );
  }
}

extension VoiceRecordingStateValueCopy<$R, $Out>
    on ObjectCopyWith<$R, VoiceRecordingState, $Out> {
  VoiceRecordingStateCopyWith<$R, VoiceRecordingState, $Out>
  get $asVoiceRecordingState => $base.as(
    (v, t, t2) => _VoiceRecordingStateCopyWithImpl<$R, $Out>(v, t, t2),
  );
}

abstract class VoiceRecordingStateCopyWith<
  $R,
  $In extends VoiceRecordingState,
  $Out
>
    implements ClassCopyWith<$R, $In, $Out> {
  $R call({VoiceRecordingStatus? status, int? seconds});
  VoiceRecordingStateCopyWith<$R2, $In, $Out2> $chain<$R2, $Out2>(
    Then<$Out2, $R2> t,
  );
}

class _VoiceRecordingStateCopyWithImpl<$R, $Out>
    extends ClassCopyWithBase<$R, VoiceRecordingState, $Out>
    implements VoiceRecordingStateCopyWith<$R, VoiceRecordingState, $Out> {
  _VoiceRecordingStateCopyWithImpl(super.value, super.then, super.then2);

  @override
  late final ClassMapperBase<VoiceRecordingState> $mapper =
      VoiceRecordingStateMapper.ensureInitialized();
  @override
  $R call({VoiceRecordingStatus? status, int? seconds}) => $apply(
    FieldCopyWithData({
      if (status != null) #status: status,
      if (seconds != null) #seconds: seconds,
    }),
  );
  @override
  VoiceRecordingState $make(CopyWithData data) => VoiceRecordingState(
    status: data.get(#status, or: $value.status),
    seconds: data.get(#seconds, or: $value.seconds),
  );

  @override
  VoiceRecordingStateCopyWith<$R2, VoiceRecordingState, $Out2>
  $chain<$R2, $Out2>(Then<$Out2, $R2> t) =>
      _VoiceRecordingStateCopyWithImpl<$R2, $Out2>($value, $cast, t);
}

