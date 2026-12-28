// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
// ignore_for_file: type=lint
// ignore_for_file: invalid_use_of_protected_member
// ignore_for_file: unused_element, unnecessary_cast, override_on_non_overriding_member
// ignore_for_file: strict_raw_type, inference_failure_on_untyped_parameter

part of 'media_caption_cubit.dart';

class MediaCaptionStateMapper extends ClassMapperBase<MediaCaptionState> {
  MediaCaptionStateMapper._();

  static MediaCaptionStateMapper? _instance;
  static MediaCaptionStateMapper ensureInitialized() {
    if (_instance == null) {
      MapperContainer.globals.use(_instance = MediaCaptionStateMapper._());
      MediaEditMapper.ensureInitialized();
    }
    return _instance!;
  }

  @override
  final String id = 'MediaCaptionState';

  static List<MediaEdit> _$edits(MediaCaptionState v) => v.edits;
  static const Field<MediaCaptionState, List<MediaEdit>> _f$edits = Field(
    'edits',
    _$edits,
  );
  static int _$index(MediaCaptionState v) => v.index;
  static const Field<MediaCaptionState, int> _f$index = Field(
    'index',
    _$index,
    opt: true,
    def: 0,
  );

  @override
  final MappableFields<MediaCaptionState> fields = const {
    #edits: _f$edits,
    #index: _f$index,
  };

  static MediaCaptionState _instantiate(DecodingData data) {
    return MediaCaptionState(
      edits: data.dec(_f$edits),
      index: data.dec(_f$index),
    );
  }

  @override
  final Function instantiate = _instantiate;
}

mixin MediaCaptionStateMappable {
  MediaCaptionStateCopyWith<
    MediaCaptionState,
    MediaCaptionState,
    MediaCaptionState
  >
  get copyWith =>
      _MediaCaptionStateCopyWithImpl<MediaCaptionState, MediaCaptionState>(
        this as MediaCaptionState,
        $identity,
        $identity,
      );
}

extension MediaCaptionStateValueCopy<$R, $Out>
    on ObjectCopyWith<$R, MediaCaptionState, $Out> {
  MediaCaptionStateCopyWith<$R, MediaCaptionState, $Out>
  get $asMediaCaptionState => $base.as(
    (v, t, t2) => _MediaCaptionStateCopyWithImpl<$R, $Out>(v, t, t2),
  );
}

abstract class MediaCaptionStateCopyWith<
  $R,
  $In extends MediaCaptionState,
  $Out
>
    implements ClassCopyWith<$R, $In, $Out> {
  ListCopyWith<$R, MediaEdit, MediaEditCopyWith<$R, MediaEdit, MediaEdit>>
  get edits;
  $R call({List<MediaEdit>? edits, int? index});
  MediaCaptionStateCopyWith<$R2, $In, $Out2> $chain<$R2, $Out2>(
    Then<$Out2, $R2> t,
  );
}

class _MediaCaptionStateCopyWithImpl<$R, $Out>
    extends ClassCopyWithBase<$R, MediaCaptionState, $Out>
    implements MediaCaptionStateCopyWith<$R, MediaCaptionState, $Out> {
  _MediaCaptionStateCopyWithImpl(super.value, super.then, super.then2);

  @override
  late final ClassMapperBase<MediaCaptionState> $mapper =
      MediaCaptionStateMapper.ensureInitialized();
  @override
  ListCopyWith<$R, MediaEdit, MediaEditCopyWith<$R, MediaEdit, MediaEdit>>
  get edits => ListCopyWith(
    $value.edits,
    (v, t) => v.copyWith.$chain(t),
    (v) => call(edits: v),
  );
  @override
  $R call({List<MediaEdit>? edits, int? index}) => $apply(
    FieldCopyWithData({
      if (edits != null) #edits: edits,
      if (index != null) #index: index,
    }),
  );
  @override
  MediaCaptionState $make(CopyWithData data) => MediaCaptionState(
    edits: data.get(#edits, or: $value.edits),
    index: data.get(#index, or: $value.index),
  );

  @override
  MediaCaptionStateCopyWith<$R2, MediaCaptionState, $Out2> $chain<$R2, $Out2>(
    Then<$Out2, $R2> t,
  ) => _MediaCaptionStateCopyWithImpl<$R2, $Out2>($value, $cast, t);
}

