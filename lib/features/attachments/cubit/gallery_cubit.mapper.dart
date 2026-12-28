// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
// ignore_for_file: type=lint
// ignore_for_file: invalid_use_of_protected_member
// ignore_for_file: unused_element, unnecessary_cast, override_on_non_overriding_member
// ignore_for_file: strict_raw_type, inference_failure_on_untyped_parameter

part of 'gallery_cubit.dart';

class GalleryStateMapper extends ClassMapperBase<GalleryState> {
  GalleryStateMapper._();

  static GalleryStateMapper? _instance;
  static GalleryStateMapper ensureInitialized() {
    if (_instance == null) {
      MapperContainer.globals.use(_instance = GalleryStateMapper._());
    }
    return _instance!;
  }

  @override
  final String id = 'GalleryState';

  static GalleryStatus _$status(GalleryState v) => v.status;
  static const Field<GalleryState, GalleryStatus> _f$status = Field(
    'status',
    _$status,
    opt: true,
    def: GalleryStatus.initial,
  );
  static List<GalleryPhoto> _$photos(GalleryState v) => v.photos;
  static const Field<GalleryState, List<GalleryPhoto>> _f$photos = Field(
    'photos',
    _$photos,
    opt: true,
    def: const [],
  );
  static List<String> _$selectedIds(GalleryState v) => v.selectedIds;
  static const Field<GalleryState, List<String>> _f$selectedIds = Field(
    'selectedIds',
    _$selectedIds,
    opt: true,
    def: const [],
  );
  static bool _$selectionLimitReached(GalleryState v) =>
      v.selectionLimitReached;
  static const Field<GalleryState, bool> _f$selectionLimitReached = Field(
    'selectionLimitReached',
    _$selectionLimitReached,
    opt: true,
    def: false,
  );

  @override
  final MappableFields<GalleryState> fields = const {
    #status: _f$status,
    #photos: _f$photos,
    #selectedIds: _f$selectedIds,
    #selectionLimitReached: _f$selectionLimitReached,
  };

  static GalleryState _instantiate(DecodingData data) {
    return GalleryState(
      status: data.dec(_f$status),
      photos: data.dec(_f$photos),
      selectedIds: data.dec(_f$selectedIds),
      selectionLimitReached: data.dec(_f$selectionLimitReached),
    );
  }

  @override
  final Function instantiate = _instantiate;
}

mixin GalleryStateMappable {
  GalleryStateCopyWith<GalleryState, GalleryState, GalleryState> get copyWith =>
      _GalleryStateCopyWithImpl<GalleryState, GalleryState>(
        this as GalleryState,
        $identity,
        $identity,
      );
}

extension GalleryStateValueCopy<$R, $Out>
    on ObjectCopyWith<$R, GalleryState, $Out> {
  GalleryStateCopyWith<$R, GalleryState, $Out> get $asGalleryState =>
      $base.as((v, t, t2) => _GalleryStateCopyWithImpl<$R, $Out>(v, t, t2));
}

abstract class GalleryStateCopyWith<$R, $In extends GalleryState, $Out>
    implements ClassCopyWith<$R, $In, $Out> {
  ListCopyWith<$R, GalleryPhoto, ObjectCopyWith<$R, GalleryPhoto, GalleryPhoto>>
  get photos;
  ListCopyWith<$R, String, ObjectCopyWith<$R, String, String>> get selectedIds;
  $R call({
    GalleryStatus? status,
    List<GalleryPhoto>? photos,
    List<String>? selectedIds,
    bool? selectionLimitReached,
  });
  GalleryStateCopyWith<$R2, $In, $Out2> $chain<$R2, $Out2>(Then<$Out2, $R2> t);
}

class _GalleryStateCopyWithImpl<$R, $Out>
    extends ClassCopyWithBase<$R, GalleryState, $Out>
    implements GalleryStateCopyWith<$R, GalleryState, $Out> {
  _GalleryStateCopyWithImpl(super.value, super.then, super.then2);

  @override
  late final ClassMapperBase<GalleryState> $mapper =
      GalleryStateMapper.ensureInitialized();
  @override
  ListCopyWith<$R, GalleryPhoto, ObjectCopyWith<$R, GalleryPhoto, GalleryPhoto>>
  get photos => ListCopyWith(
    $value.photos,
    (v, t) => ObjectCopyWith(v, $identity, t),
    (v) => call(photos: v),
  );
  @override
  ListCopyWith<$R, String, ObjectCopyWith<$R, String, String>>
  get selectedIds => ListCopyWith(
    $value.selectedIds,
    (v, t) => ObjectCopyWith(v, $identity, t),
    (v) => call(selectedIds: v),
  );
  @override
  $R call({
    GalleryStatus? status,
    List<GalleryPhoto>? photos,
    List<String>? selectedIds,
    bool? selectionLimitReached,
  }) => $apply(
    FieldCopyWithData({
      if (status != null) #status: status,
      if (photos != null) #photos: photos,
      if (selectedIds != null) #selectedIds: selectedIds,
      if (selectionLimitReached != null)
        #selectionLimitReached: selectionLimitReached,
    }),
  );
  @override
  GalleryState $make(CopyWithData data) => GalleryState(
    status: data.get(#status, or: $value.status),
    photos: data.get(#photos, or: $value.photos),
    selectedIds: data.get(#selectedIds, or: $value.selectedIds),
    selectionLimitReached: data.get(
      #selectionLimitReached,
      or: $value.selectionLimitReached,
    ),
  );

  @override
  GalleryStateCopyWith<$R2, GalleryState, $Out2> $chain<$R2, $Out2>(
    Then<$Out2, $R2> t,
  ) => _GalleryStateCopyWithImpl<$R2, $Out2>($value, $cast, t);
}
