// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
// ignore_for_file: type=lint
// ignore_for_file: invalid_use_of_protected_member
// ignore_for_file: unused_element, unnecessary_cast, override_on_non_overriding_member
// ignore_for_file: strict_raw_type, inference_failure_on_untyped_parameter

part of 'presence.dart';

class PresenceVisibilityMapper extends EnumMapper<PresenceVisibility> {
  PresenceVisibilityMapper._();

  static PresenceVisibilityMapper? _instance;
  static PresenceVisibilityMapper ensureInitialized() {
    if (_instance == null) {
      MapperContainer.globals.use(_instance = PresenceVisibilityMapper._());
    }
    return _instance!;
  }

  static PresenceVisibility fromValue(dynamic value) {
    ensureInitialized();
    return MapperContainer.globals.fromValue(value);
  }

  @override
  PresenceVisibility decode(dynamic value) {
    switch (value) {
      case r'hidden':
        return PresenceVisibility.hidden;
      case r'contacts':
        return PresenceVisibility.contacts;
      default:
        throw MapperException.unknownEnumValue(value);
    }
  }

  @override
  dynamic encode(PresenceVisibility self) {
    switch (self) {
      case PresenceVisibility.hidden:
        return r'hidden';
      case PresenceVisibility.contacts:
        return r'contacts';
    }
  }
}

extension PresenceVisibilityMapperExtension on PresenceVisibility {
  String toValue() {
    PresenceVisibilityMapper.ensureInitialized();
    return MapperContainer.globals.toValue<PresenceVisibility>(this) as String;
  }
}

class PresenceKindMapper extends EnumMapper<PresenceKind> {
  PresenceKindMapper._();

  static PresenceKindMapper? _instance;
  static PresenceKindMapper ensureInitialized() {
    if (_instance == null) {
      MapperContainer.globals.use(_instance = PresenceKindMapper._());
    }
    return _instance!;
  }

  static PresenceKind fromValue(dynamic value) {
    ensureInitialized();
    return MapperContainer.globals.fromValue(value);
  }

  @override
  PresenceKind decode(dynamic value) {
    switch (value) {
      case r'unavailable':
        return PresenceKind.unavailable;
      case r'hidden':
        return PresenceKind.hidden;
      case r'online':
        return PresenceKind.online;
      case r'lastSeen':
        return PresenceKind.lastSeen;
      default:
        throw MapperException.unknownEnumValue(value);
    }
  }

  @override
  dynamic encode(PresenceKind self) {
    switch (self) {
      case PresenceKind.unavailable:
        return r'unavailable';
      case PresenceKind.hidden:
        return r'hidden';
      case PresenceKind.online:
        return r'online';
      case PresenceKind.lastSeen:
        return r'lastSeen';
    }
  }
}

extension PresenceKindMapperExtension on PresenceKind {
  String toValue() {
    PresenceKindMapper.ensureInitialized();
    return MapperContainer.globals.toValue<PresenceKind>(this) as String;
  }
}

class PresenceSnapshotMapper extends ClassMapperBase<PresenceSnapshot> {
  PresenceSnapshotMapper._();

  static PresenceSnapshotMapper? _instance;
  static PresenceSnapshotMapper ensureInitialized() {
    if (_instance == null) {
      MapperContainer.globals.use(_instance = PresenceSnapshotMapper._());
      PresenceKindMapper.ensureInitialized();
    }
    return _instance!;
  }

  @override
  final String id = 'PresenceSnapshot';

  static PresenceKind _$kind(PresenceSnapshot v) => v.kind;
  static const Field<PresenceSnapshot, PresenceKind> _f$kind = Field(
    'kind',
    _$kind,
  );
  static DateTime? _$lastSeen(PresenceSnapshot v) => v.lastSeen;
  static const Field<PresenceSnapshot, DateTime> _f$lastSeen = Field(
    'lastSeen',
    _$lastSeen,
    opt: true,
  );
  static DateTime? _$observedAt(PresenceSnapshot v) => v.observedAt;
  static const Field<PresenceSnapshot, DateTime> _f$observedAt = Field(
    'observedAt',
    _$observedAt,
    opt: true,
  );

  @override
  final MappableFields<PresenceSnapshot> fields = const {
    #kind: _f$kind,
    #lastSeen: _f$lastSeen,
    #observedAt: _f$observedAt,
  };

  static PresenceSnapshot _instantiate(DecodingData data) {
    return PresenceSnapshot(
      data.dec(_f$kind),
      lastSeen: data.dec(_f$lastSeen),
      observedAt: data.dec(_f$observedAt),
    );
  }

  @override
  final Function instantiate = _instantiate;

  static PresenceSnapshot fromMap(Map<String, dynamic> map) {
    return ensureInitialized().decodeMap<PresenceSnapshot>(map);
  }

  static PresenceSnapshot fromJson(String json) {
    return ensureInitialized().decodeJson<PresenceSnapshot>(json);
  }
}

mixin PresenceSnapshotMappable {
  String toJson() {
    return PresenceSnapshotMapper.ensureInitialized()
        .encodeJson<PresenceSnapshot>(this as PresenceSnapshot);
  }

  Map<String, dynamic> toMap() {
    return PresenceSnapshotMapper.ensureInitialized()
        .encodeMap<PresenceSnapshot>(this as PresenceSnapshot);
  }

  PresenceSnapshotCopyWith<PresenceSnapshot, PresenceSnapshot, PresenceSnapshot>
  get copyWith =>
      _PresenceSnapshotCopyWithImpl<PresenceSnapshot, PresenceSnapshot>(
        this as PresenceSnapshot,
        $identity,
        $identity,
      );
  @override
  String toString() {
    return PresenceSnapshotMapper.ensureInitialized().stringifyValue(
      this as PresenceSnapshot,
    );
  }

  @override
  bool operator ==(Object other) {
    return PresenceSnapshotMapper.ensureInitialized().equalsValue(
      this as PresenceSnapshot,
      other,
    );
  }

  @override
  int get hashCode {
    return PresenceSnapshotMapper.ensureInitialized().hashValue(
      this as PresenceSnapshot,
    );
  }
}

extension PresenceSnapshotValueCopy<$R, $Out>
    on ObjectCopyWith<$R, PresenceSnapshot, $Out> {
  PresenceSnapshotCopyWith<$R, PresenceSnapshot, $Out>
  get $asPresenceSnapshot =>
      $base.as((v, t, t2) => _PresenceSnapshotCopyWithImpl<$R, $Out>(v, t, t2));
}

abstract class PresenceSnapshotCopyWith<$R, $In extends PresenceSnapshot, $Out>
    implements ClassCopyWith<$R, $In, $Out> {
  $R call({PresenceKind? kind, DateTime? lastSeen, DateTime? observedAt});
  PresenceSnapshotCopyWith<$R2, $In, $Out2> $chain<$R2, $Out2>(
    Then<$Out2, $R2> t,
  );
}

class _PresenceSnapshotCopyWithImpl<$R, $Out>
    extends ClassCopyWithBase<$R, PresenceSnapshot, $Out>
    implements PresenceSnapshotCopyWith<$R, PresenceSnapshot, $Out> {
  _PresenceSnapshotCopyWithImpl(super.value, super.then, super.then2);

  @override
  late final ClassMapperBase<PresenceSnapshot> $mapper =
      PresenceSnapshotMapper.ensureInitialized();
  @override
  $R call({
    PresenceKind? kind,
    Object? lastSeen = $none,
    Object? observedAt = $none,
  }) => $apply(
    FieldCopyWithData({
      if (kind != null) #kind: kind,
      if (lastSeen != $none) #lastSeen: lastSeen,
      if (observedAt != $none) #observedAt: observedAt,
    }),
  );
  @override
  PresenceSnapshot $make(CopyWithData data) => PresenceSnapshot(
    data.get(#kind, or: $value.kind),
    lastSeen: data.get(#lastSeen, or: $value.lastSeen),
    observedAt: data.get(#observedAt, or: $value.observedAt),
  );

  @override
  PresenceSnapshotCopyWith<$R2, PresenceSnapshot, $Out2> $chain<$R2, $Out2>(
    Then<$Out2, $R2> t,
  ) => _PresenceSnapshotCopyWithImpl<$R2, $Out2>($value, $cast, t);
}

