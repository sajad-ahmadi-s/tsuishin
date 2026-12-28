// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
// ignore_for_file: type=lint
// ignore_for_file: invalid_use_of_protected_member
// ignore_for_file: unused_element, unnecessary_cast, override_on_non_overriding_member
// ignore_for_file: strict_raw_type, inference_failure_on_untyped_parameter

part of 'shared_attachments_cubit.dart';

class SharedAttachmentsStateMapper
    extends ClassMapperBase<SharedAttachmentsState> {
  SharedAttachmentsStateMapper._();

  static SharedAttachmentsStateMapper? _instance;
  static SharedAttachmentsStateMapper ensureInitialized() {
    if (_instance == null) {
      MapperContainer.globals.use(_instance = SharedAttachmentsStateMapper._());
    }
    return _instance!;
  }

  @override
  final String id = 'SharedAttachmentsState';

  static SharedAttachmentsStatus _$status(SharedAttachmentsState v) => v.status;
  static const Field<SharedAttachmentsState, SharedAttachmentsStatus>
  _f$status = Field(
    'status',
    _$status,
    opt: true,
    def: SharedAttachmentsStatus.initial,
  );
  static SharedAttachmentCategory _$category(SharedAttachmentsState v) =>
      v.category;
  static const Field<SharedAttachmentsState, SharedAttachmentCategory>
  _f$category = Field(
    'category',
    _$category,
    opt: true,
    def: SharedAttachmentCategory.photos,
  );
  static List<SharedAttachment> _$items(SharedAttachmentsState v) => v.items;
  static const Field<SharedAttachmentsState, List<SharedAttachment>> _f$items =
      Field('items', _$items, opt: true, def: const []);
  static bool _$hasMusic(SharedAttachmentsState v) => v.hasMusic;
  static const Field<SharedAttachmentsState, bool> _f$hasMusic = Field(
    'hasMusic',
    _$hasMusic,
    opt: true,
    def: false,
  );
  static bool _$hasMore(SharedAttachmentsState v) => v.hasMore;
  static const Field<SharedAttachmentsState, bool> _f$hasMore = Field(
    'hasMore',
    _$hasMore,
    opt: true,
    def: false,
  );
  static bool _$initialized(SharedAttachmentsState v) => v.initialized;
  static const Field<SharedAttachmentsState, bool> _f$initialized = Field(
    'initialized',
    _$initialized,
    opt: true,
    def: false,
  );

  @override
  final MappableFields<SharedAttachmentsState> fields = const {
    #status: _f$status,
    #category: _f$category,
    #items: _f$items,
    #hasMusic: _f$hasMusic,
    #hasMore: _f$hasMore,
    #initialized: _f$initialized,
  };

  static SharedAttachmentsState _instantiate(DecodingData data) {
    return SharedAttachmentsState(
      status: data.dec(_f$status),
      category: data.dec(_f$category),
      items: data.dec(_f$items),
      hasMusic: data.dec(_f$hasMusic),
      hasMore: data.dec(_f$hasMore),
      initialized: data.dec(_f$initialized),
    );
  }

  @override
  final Function instantiate = _instantiate;
}

mixin SharedAttachmentsStateMappable {
  SharedAttachmentsStateCopyWith<
    SharedAttachmentsState,
    SharedAttachmentsState,
    SharedAttachmentsState
  >
  get copyWith =>
      _SharedAttachmentsStateCopyWithImpl<
        SharedAttachmentsState,
        SharedAttachmentsState
      >(this as SharedAttachmentsState, $identity, $identity);
}

extension SharedAttachmentsStateValueCopy<$R, $Out>
    on ObjectCopyWith<$R, SharedAttachmentsState, $Out> {
  SharedAttachmentsStateCopyWith<$R, SharedAttachmentsState, $Out>
  get $asSharedAttachmentsState => $base.as(
    (v, t, t2) => _SharedAttachmentsStateCopyWithImpl<$R, $Out>(v, t, t2),
  );
}

abstract class SharedAttachmentsStateCopyWith<
  $R,
  $In extends SharedAttachmentsState,
  $Out
>
    implements ClassCopyWith<$R, $In, $Out> {
  ListCopyWith<
    $R,
    SharedAttachment,
    ObjectCopyWith<$R, SharedAttachment, SharedAttachment>
  >
  get items;
  $R call({
    SharedAttachmentsStatus? status,
    SharedAttachmentCategory? category,
    List<SharedAttachment>? items,
    bool? hasMusic,
    bool? hasMore,
    bool? initialized,
  });
  SharedAttachmentsStateCopyWith<$R2, $In, $Out2> $chain<$R2, $Out2>(
    Then<$Out2, $R2> t,
  );
}

class _SharedAttachmentsStateCopyWithImpl<$R, $Out>
    extends ClassCopyWithBase<$R, SharedAttachmentsState, $Out>
    implements
        SharedAttachmentsStateCopyWith<$R, SharedAttachmentsState, $Out> {
  _SharedAttachmentsStateCopyWithImpl(super.value, super.then, super.then2);

  @override
  late final ClassMapperBase<SharedAttachmentsState> $mapper =
      SharedAttachmentsStateMapper.ensureInitialized();
  @override
  ListCopyWith<
    $R,
    SharedAttachment,
    ObjectCopyWith<$R, SharedAttachment, SharedAttachment>
  >
  get items => ListCopyWith(
    $value.items,
    (v, t) => ObjectCopyWith(v, $identity, t),
    (v) => call(items: v),
  );
  @override
  $R call({
    SharedAttachmentsStatus? status,
    SharedAttachmentCategory? category,
    List<SharedAttachment>? items,
    bool? hasMusic,
    bool? hasMore,
    bool? initialized,
  }) => $apply(
    FieldCopyWithData({
      if (status != null) #status: status,
      if (category != null) #category: category,
      if (items != null) #items: items,
      if (hasMusic != null) #hasMusic: hasMusic,
      if (hasMore != null) #hasMore: hasMore,
      if (initialized != null) #initialized: initialized,
    }),
  );
  @override
  SharedAttachmentsState $make(CopyWithData data) => SharedAttachmentsState(
    status: data.get(#status, or: $value.status),
    category: data.get(#category, or: $value.category),
    items: data.get(#items, or: $value.items),
    hasMusic: data.get(#hasMusic, or: $value.hasMusic),
    hasMore: data.get(#hasMore, or: $value.hasMore),
    initialized: data.get(#initialized, or: $value.initialized),
  );

  @override
  SharedAttachmentsStateCopyWith<$R2, SharedAttachmentsState, $Out2>
  $chain<$R2, $Out2>(Then<$Out2, $R2> t) =>
      _SharedAttachmentsStateCopyWithImpl<$R2, $Out2>($value, $cast, t);
}
