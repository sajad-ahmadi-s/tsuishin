// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
// ignore_for_file: type=lint
// ignore_for_file: invalid_use_of_protected_member
// ignore_for_file: unused_element, unnecessary_cast, override_on_non_overriding_member
// ignore_for_file: strict_raw_type, inference_failure_on_untyped_parameter

part of 'delivery.dart';

class ScheduledTextMapper extends ClassMapperBase<ScheduledText> {
  ScheduledTextMapper._();

  static ScheduledTextMapper? _instance;
  static ScheduledTextMapper ensureInitialized() {
    if (_instance == null) {
      MapperContainer.globals.use(_instance = ScheduledTextMapper._());
    }
    return _instance!;
  }

  @override
  final String id = 'ScheduledText';

  static String _$id(ScheduledText v) => v.id;
  static const Field<ScheduledText, String> _f$id = Field('id', _$id);
  static String _$body(ScheduledText v) => v.body;
  static const Field<ScheduledText, String> _f$body = Field('body', _$body);
  static DateTime _$at(ScheduledText v) => v.at;
  static const Field<ScheduledText, DateTime> _f$at = Field('at', _$at);

  @override
  final MappableFields<ScheduledText> fields = const {
    #id: _f$id,
    #body: _f$body,
    #at: _f$at,
  };

  static ScheduledText _instantiate(DecodingData data) {
    return ScheduledText(data.dec(_f$id), data.dec(_f$body), data.dec(_f$at));
  }

  @override
  final Function instantiate = _instantiate;

  static ScheduledText fromMap(Map<String, dynamic> map) {
    return ensureInitialized().decodeMap<ScheduledText>(map);
  }

  static ScheduledText fromJson(String json) {
    return ensureInitialized().decodeJson<ScheduledText>(json);
  }
}

mixin ScheduledTextMappable {
  String toJson() {
    return ScheduledTextMapper.ensureInitialized().encodeJson<ScheduledText>(
      this as ScheduledText,
    );
  }

  Map<String, dynamic> toMap() {
    return ScheduledTextMapper.ensureInitialized().encodeMap<ScheduledText>(
      this as ScheduledText,
    );
  }

  ScheduledTextCopyWith<ScheduledText, ScheduledText, ScheduledText>
  get copyWith => _ScheduledTextCopyWithImpl<ScheduledText, ScheduledText>(
    this as ScheduledText,
    $identity,
    $identity,
  );
  @override
  String toString() {
    return ScheduledTextMapper.ensureInitialized().stringifyValue(
      this as ScheduledText,
    );
  }

  @override
  bool operator ==(Object other) {
    return ScheduledTextMapper.ensureInitialized().equalsValue(
      this as ScheduledText,
      other,
    );
  }

  @override
  int get hashCode {
    return ScheduledTextMapper.ensureInitialized().hashValue(
      this as ScheduledText,
    );
  }
}

extension ScheduledTextValueCopy<$R, $Out>
    on ObjectCopyWith<$R, ScheduledText, $Out> {
  ScheduledTextCopyWith<$R, ScheduledText, $Out> get $asScheduledText =>
      $base.as((v, t, t2) => _ScheduledTextCopyWithImpl<$R, $Out>(v, t, t2));
}

abstract class ScheduledTextCopyWith<$R, $In extends ScheduledText, $Out>
    implements ClassCopyWith<$R, $In, $Out> {
  $R call({String? id, String? body, DateTime? at});
  ScheduledTextCopyWith<$R2, $In, $Out2> $chain<$R2, $Out2>(Then<$Out2, $R2> t);
}

class _ScheduledTextCopyWithImpl<$R, $Out>
    extends ClassCopyWithBase<$R, ScheduledText, $Out>
    implements ScheduledTextCopyWith<$R, ScheduledText, $Out> {
  _ScheduledTextCopyWithImpl(super.value, super.then, super.then2);

  @override
  late final ClassMapperBase<ScheduledText> $mapper =
      ScheduledTextMapper.ensureInitialized();
  @override
  $R call({String? id, String? body, DateTime? at}) => $apply(
    FieldCopyWithData({
      if (id != null) #id: id,
      if (body != null) #body: body,
      if (at != null) #at: at,
    }),
  );
  @override
  ScheduledText $make(CopyWithData data) => ScheduledText(
    data.get(#id, or: $value.id),
    data.get(#body, or: $value.body),
    data.get(#at, or: $value.at),
  );

  @override
  ScheduledTextCopyWith<$R2, ScheduledText, $Out2> $chain<$R2, $Out2>(
    Then<$Out2, $R2> t,
  ) => _ScheduledTextCopyWithImpl<$R2, $Out2>($value, $cast, t);
}
