// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
// ignore_for_file: type=lint
// ignore_for_file: invalid_use_of_protected_member
// ignore_for_file: unused_element, unnecessary_cast, override_on_non_overriding_member
// ignore_for_file: strict_raw_type, inference_failure_on_untyped_parameter

part of 'media_caption.dart';

class MediaEditMapper extends ClassMapperBase<MediaEdit> {
  MediaEditMapper._();

  static MediaEditMapper? _instance;
  static MediaEditMapper ensureInitialized() {
    if (_instance == null) {
      MapperContainer.globals.use(_instance = MediaEditMapper._());
    }
    return _instance!;
  }

  @override
  final String id = 'MediaEdit';

  static Uint8List? _$rendered(MediaEdit v) => v.rendered;
  static const Field<MediaEdit, Uint8List> _f$rendered = Field(
    'rendered',
    _$rendered,
    opt: true,
  );

  @override
  final MappableFields<MediaEdit> fields = const {#rendered: _f$rendered};

  static MediaEdit _instantiate(DecodingData data) {
    return MediaEdit(rendered: data.dec(_f$rendered));
  }

  @override
  final Function instantiate = _instantiate;
}

mixin MediaEditMappable {
  MediaEditCopyWith<MediaEdit, MediaEdit, MediaEdit> get copyWith =>
      _MediaEditCopyWithImpl<MediaEdit, MediaEdit>(
        this as MediaEdit,
        $identity,
        $identity,
      );
}

extension MediaEditValueCopy<$R, $Out> on ObjectCopyWith<$R, MediaEdit, $Out> {
  MediaEditCopyWith<$R, MediaEdit, $Out> get $asMediaEdit =>
      $base.as((v, t, t2) => _MediaEditCopyWithImpl<$R, $Out>(v, t, t2));
}

abstract class MediaEditCopyWith<$R, $In extends MediaEdit, $Out>
    implements ClassCopyWith<$R, $In, $Out> {
  $R call({Uint8List? rendered});
  MediaEditCopyWith<$R2, $In, $Out2> $chain<$R2, $Out2>(Then<$Out2, $R2> t);
}

class _MediaEditCopyWithImpl<$R, $Out>
    extends ClassCopyWithBase<$R, MediaEdit, $Out>
    implements MediaEditCopyWith<$R, MediaEdit, $Out> {
  _MediaEditCopyWithImpl(super.value, super.then, super.then2);

  @override
  late final ClassMapperBase<MediaEdit> $mapper =
      MediaEditMapper.ensureInitialized();
  @override
  $R call({Object? rendered = $none}) =>
      $apply(FieldCopyWithData({if (rendered != $none) #rendered: rendered}));
  @override
  MediaEdit $make(CopyWithData data) =>
      MediaEdit(rendered: data.get(#rendered, or: $value.rendered));

  @override
  MediaEditCopyWith<$R2, MediaEdit, $Out2> $chain<$R2, $Out2>(
    Then<$Out2, $R2> t,
  ) => _MediaEditCopyWithImpl<$R2, $Out2>($value, $cast, t);
}

