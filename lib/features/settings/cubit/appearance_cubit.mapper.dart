// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
// ignore_for_file: type=lint
// ignore_for_file: invalid_use_of_protected_member
// ignore_for_file: unused_element, unnecessary_cast, override_on_non_overriding_member
// ignore_for_file: strict_raw_type, inference_failure_on_untyped_parameter

part of 'appearance_cubit.dart';

class AppearanceStateMapper extends ClassMapperBase<AppearanceState> {
  AppearanceStateMapper._();

  static AppearanceStateMapper? _instance;
  static AppearanceStateMapper ensureInitialized() {
    if (_instance == null) {
      MapperContainer.globals.use(_instance = AppearanceStateMapper._());
      AppAccentMapper.ensureInitialized();
    }
    return _instance!;
  }

  @override
  final String id = 'AppearanceState';

  static AppTheme _$theme(AppearanceState v) => v.theme;
  static const Field<AppearanceState, AppTheme> _f$theme = Field(
    'theme',
    _$theme,
    opt: true,
    def: AppTheme.system,
  );
  static AppAccent _$accent(AppearanceState v) => v.accent;
  static const Field<AppearanceState, AppAccent> _f$accent = Field(
    'accent',
    _$accent,
    opt: true,
    def: AppAccent.themeDefault,
  );
  static AppTheme? _$failedTheme(AppearanceState v) => v.failedTheme;
  static const Field<AppearanceState, AppTheme> _f$failedTheme = Field(
    'failedTheme',
    _$failedTheme,
    opt: true,
  );
  static AppAccent? _$failedAccent(AppearanceState v) => v.failedAccent;
  static const Field<AppearanceState, AppAccent> _f$failedAccent = Field(
    'failedAccent',
    _$failedAccent,
    opt: true,
  );
  static AppearanceStatus _$status(AppearanceState v) => v.status;
  static const Field<AppearanceState, AppearanceStatus> _f$status = Field(
    'status',
    _$status,
    opt: true,
    def: AppearanceStatus.initial,
  );

  @override
  final MappableFields<AppearanceState> fields = const {
    #theme: _f$theme,
    #accent: _f$accent,
    #failedTheme: _f$failedTheme,
    #failedAccent: _f$failedAccent,
    #status: _f$status,
  };

  static AppearanceState _instantiate(DecodingData data) {
    return AppearanceState(
      theme: data.dec(_f$theme),
      accent: data.dec(_f$accent),
      failedTheme: data.dec(_f$failedTheme),
      failedAccent: data.dec(_f$failedAccent),
      status: data.dec(_f$status),
    );
  }

  @override
  final Function instantiate = _instantiate;

  static AppearanceState fromMap(Map<String, dynamic> map) {
    return ensureInitialized().decodeMap<AppearanceState>(map);
  }

  static AppearanceState fromJson(String json) {
    return ensureInitialized().decodeJson<AppearanceState>(json);
  }
}

mixin AppearanceStateMappable {
  String toJson() {
    return AppearanceStateMapper.ensureInitialized()
        .encodeJson<AppearanceState>(this as AppearanceState);
  }

  Map<String, dynamic> toMap() {
    return AppearanceStateMapper.ensureInitialized().encodeMap<AppearanceState>(
      this as AppearanceState,
    );
  }

  AppearanceStateCopyWith<AppearanceState, AppearanceState, AppearanceState>
  get copyWith =>
      _AppearanceStateCopyWithImpl<AppearanceState, AppearanceState>(
        this as AppearanceState,
        $identity,
        $identity,
      );
  @override
  String toString() {
    return AppearanceStateMapper.ensureInitialized().stringifyValue(
      this as AppearanceState,
    );
  }

  @override
  bool operator ==(Object other) {
    return AppearanceStateMapper.ensureInitialized().equalsValue(
      this as AppearanceState,
      other,
    );
  }

  @override
  int get hashCode {
    return AppearanceStateMapper.ensureInitialized().hashValue(
      this as AppearanceState,
    );
  }
}

extension AppearanceStateValueCopy<$R, $Out>
    on ObjectCopyWith<$R, AppearanceState, $Out> {
  AppearanceStateCopyWith<$R, AppearanceState, $Out> get $asAppearanceState =>
      $base.as((v, t, t2) => _AppearanceStateCopyWithImpl<$R, $Out>(v, t, t2));
}

abstract class AppearanceStateCopyWith<$R, $In extends AppearanceState, $Out>
    implements ClassCopyWith<$R, $In, $Out> {
  $R call({
    AppTheme? theme,
    AppAccent? accent,
    AppTheme? failedTheme,
    AppAccent? failedAccent,
    AppearanceStatus? status,
  });
  AppearanceStateCopyWith<$R2, $In, $Out2> $chain<$R2, $Out2>(
    Then<$Out2, $R2> t,
  );
}

class _AppearanceStateCopyWithImpl<$R, $Out>
    extends ClassCopyWithBase<$R, AppearanceState, $Out>
    implements AppearanceStateCopyWith<$R, AppearanceState, $Out> {
  _AppearanceStateCopyWithImpl(super.value, super.then, super.then2);

  @override
  late final ClassMapperBase<AppearanceState> $mapper =
      AppearanceStateMapper.ensureInitialized();
  @override
  $R call({
    AppTheme? theme,
    AppAccent? accent,
    Object? failedTheme = $none,
    Object? failedAccent = $none,
    AppearanceStatus? status,
  }) => $apply(
    FieldCopyWithData({
      if (theme != null) #theme: theme,
      if (accent != null) #accent: accent,
      if (failedTheme != $none) #failedTheme: failedTheme,
      if (failedAccent != $none) #failedAccent: failedAccent,
      if (status != null) #status: status,
    }),
  );
  @override
  AppearanceState $make(CopyWithData data) => AppearanceState(
    theme: data.get(#theme, or: $value.theme),
    accent: data.get(#accent, or: $value.accent),
    failedTheme: data.get(#failedTheme, or: $value.failedTheme),
    failedAccent: data.get(#failedAccent, or: $value.failedAccent),
    status: data.get(#status, or: $value.status),
  );

  @override
  AppearanceStateCopyWith<$R2, AppearanceState, $Out2> $chain<$R2, $Out2>(
    Then<$Out2, $R2> t,
  ) => _AppearanceStateCopyWithImpl<$R2, $Out2>($value, $cast, t);
}

