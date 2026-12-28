// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
// ignore_for_file: type=lint
// ignore_for_file: invalid_use_of_protected_member
// ignore_for_file: unused_element, unnecessary_cast, override_on_non_overriding_member
// ignore_for_file: strict_raw_type, inference_failure_on_untyped_parameter

part of 'voice_playback_cubit.dart';

class VoicePlaybackStateMapper extends ClassMapperBase<VoicePlaybackState> {
  VoicePlaybackStateMapper._();

  static VoicePlaybackStateMapper? _instance;
  static VoicePlaybackStateMapper ensureInitialized() {
    if (_instance == null) {
      MapperContainer.globals.use(_instance = VoicePlaybackStateMapper._());
    }
    return _instance!;
  }

  @override
  final String id = 'VoicePlaybackState';

  static double _$speed(VoicePlaybackState v) => v.speed;
  static const Field<VoicePlaybackState, double> _f$speed = Field(
    'speed',
    _$speed,
    opt: true,
    def: 1,
  );
  static List<double> _$peaks(VoicePlaybackState v) => v.peaks;
  static const Field<VoicePlaybackState, List<double>> _f$peaks = Field(
    'peaks',
    _$peaks,
    opt: true,
    def: const [],
  );
  static String? _$messageId(VoicePlaybackState v) => v.messageId;
  static const Field<VoicePlaybackState, String> _f$messageId = Field(
    'messageId',
    _$messageId,
    opt: true,
  );
  static VoicePlaybackStatus _$status(VoicePlaybackState v) => v.status;
  static const Field<VoicePlaybackState, VoicePlaybackStatus> _f$status = Field(
    'status',
    _$status,
    opt: true,
    def: VoicePlaybackStatus.initial,
  );
  static int _$positionMs(VoicePlaybackState v) => v.positionMs;
  static const Field<VoicePlaybackState, int> _f$positionMs = Field(
    'positionMs',
    _$positionMs,
    opt: true,
    def: 0,
  );
  static int _$durationMs(VoicePlaybackState v) => v.durationMs;
  static const Field<VoicePlaybackState, int> _f$durationMs = Field(
    'durationMs',
    _$durationMs,
    opt: true,
    def: 0,
  );

  @override
  final MappableFields<VoicePlaybackState> fields = const {
    #speed: _f$speed,
    #peaks: _f$peaks,
    #messageId: _f$messageId,
    #status: _f$status,
    #positionMs: _f$positionMs,
    #durationMs: _f$durationMs,
  };

  static VoicePlaybackState _instantiate(DecodingData data) {
    return VoicePlaybackState(
      speed: data.dec(_f$speed),
      peaks: data.dec(_f$peaks),
      messageId: data.dec(_f$messageId),
      status: data.dec(_f$status),
      positionMs: data.dec(_f$positionMs),
      durationMs: data.dec(_f$durationMs),
    );
  }

  @override
  final Function instantiate = _instantiate;

  static VoicePlaybackState fromMap(Map<String, dynamic> map) {
    return ensureInitialized().decodeMap<VoicePlaybackState>(map);
  }

  static VoicePlaybackState fromJson(String json) {
    return ensureInitialized().decodeJson<VoicePlaybackState>(json);
  }
}

mixin VoicePlaybackStateMappable {
  String toJson() {
    return VoicePlaybackStateMapper.ensureInitialized()
        .encodeJson<VoicePlaybackState>(this as VoicePlaybackState);
  }

  Map<String, dynamic> toMap() {
    return VoicePlaybackStateMapper.ensureInitialized()
        .encodeMap<VoicePlaybackState>(this as VoicePlaybackState);
  }

  VoicePlaybackStateCopyWith<
    VoicePlaybackState,
    VoicePlaybackState,
    VoicePlaybackState
  >
  get copyWith =>
      _VoicePlaybackStateCopyWithImpl<VoicePlaybackState, VoicePlaybackState>(
        this as VoicePlaybackState,
        $identity,
        $identity,
      );
  @override
  String toString() {
    return VoicePlaybackStateMapper.ensureInitialized().stringifyValue(
      this as VoicePlaybackState,
    );
  }

  @override
  bool operator ==(Object other) {
    return VoicePlaybackStateMapper.ensureInitialized().equalsValue(
      this as VoicePlaybackState,
      other,
    );
  }

  @override
  int get hashCode {
    return VoicePlaybackStateMapper.ensureInitialized().hashValue(
      this as VoicePlaybackState,
    );
  }
}

extension VoicePlaybackStateValueCopy<$R, $Out>
    on ObjectCopyWith<$R, VoicePlaybackState, $Out> {
  VoicePlaybackStateCopyWith<$R, VoicePlaybackState, $Out>
  get $asVoicePlaybackState => $base.as(
    (v, t, t2) => _VoicePlaybackStateCopyWithImpl<$R, $Out>(v, t, t2),
  );
}

abstract class VoicePlaybackStateCopyWith<
  $R,
  $In extends VoicePlaybackState,
  $Out
>
    implements ClassCopyWith<$R, $In, $Out> {
  ListCopyWith<$R, double, ObjectCopyWith<$R, double, double>> get peaks;
  $R call({
    double? speed,
    List<double>? peaks,
    String? messageId,
    VoicePlaybackStatus? status,
    int? positionMs,
    int? durationMs,
  });
  VoicePlaybackStateCopyWith<$R2, $In, $Out2> $chain<$R2, $Out2>(
    Then<$Out2, $R2> t,
  );
}

class _VoicePlaybackStateCopyWithImpl<$R, $Out>
    extends ClassCopyWithBase<$R, VoicePlaybackState, $Out>
    implements VoicePlaybackStateCopyWith<$R, VoicePlaybackState, $Out> {
  _VoicePlaybackStateCopyWithImpl(super.value, super.then, super.then2);

  @override
  late final ClassMapperBase<VoicePlaybackState> $mapper =
      VoicePlaybackStateMapper.ensureInitialized();
  @override
  ListCopyWith<$R, double, ObjectCopyWith<$R, double, double>> get peaks =>
      ListCopyWith(
        $value.peaks,
        (v, t) => ObjectCopyWith(v, $identity, t),
        (v) => call(peaks: v),
      );
  @override
  $R call({
    double? speed,
    List<double>? peaks,
    Object? messageId = $none,
    VoicePlaybackStatus? status,
    int? positionMs,
    int? durationMs,
  }) => $apply(
    FieldCopyWithData({
      if (speed != null) #speed: speed,
      if (peaks != null) #peaks: peaks,
      if (messageId != $none) #messageId: messageId,
      if (status != null) #status: status,
      if (positionMs != null) #positionMs: positionMs,
      if (durationMs != null) #durationMs: durationMs,
    }),
  );
  @override
  VoicePlaybackState $make(CopyWithData data) => VoicePlaybackState(
    speed: data.get(#speed, or: $value.speed),
    peaks: data.get(#peaks, or: $value.peaks),
    messageId: data.get(#messageId, or: $value.messageId),
    status: data.get(#status, or: $value.status),
    positionMs: data.get(#positionMs, or: $value.positionMs),
    durationMs: data.get(#durationMs, or: $value.durationMs),
  );

  @override
  VoicePlaybackStateCopyWith<$R2, VoicePlaybackState, $Out2> $chain<$R2, $Out2>(
    Then<$Out2, $R2> t,
  ) => _VoicePlaybackStateCopyWithImpl<$R2, $Out2>($value, $cast, t);
}

