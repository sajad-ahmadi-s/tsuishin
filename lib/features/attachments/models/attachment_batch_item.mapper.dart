// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
// ignore_for_file: type=lint
// ignore_for_file: invalid_use_of_protected_member
// ignore_for_file: unused_element, unnecessary_cast, override_on_non_overriding_member
// ignore_for_file: strict_raw_type, inference_failure_on_untyped_parameter

part of 'attachment_batch_item.dart';

class AttachmentBatchItemMapper extends ClassMapperBase<AttachmentBatchItem> {
  AttachmentBatchItemMapper._();

  static AttachmentBatchItemMapper? _instance;
  static AttachmentBatchItemMapper ensureInitialized() {
    if (_instance == null) {
      MapperContainer.globals.use(_instance = AttachmentBatchItemMapper._());
    }
    return _instance!;
  }

  @override
  final String id = 'AttachmentBatchItem';

  static String _$sourceId(AttachmentBatchItem v) => v.sourceId;
  static const Field<AttachmentBatchItem, String> _f$sourceId = Field(
    'sourceId',
    _$sourceId,
  );
  static String _$id(AttachmentBatchItem v) => v.id;
  static const Field<AttachmentBatchItem, String> _f$id = Field('id', _$id);
  static PickedAttachment? _$file(AttachmentBatchItem v) => v.file;
  static const Field<AttachmentBatchItem, PickedAttachment> _f$file = Field(
    'file',
    _$file,
    opt: true,
  );
  static AttachmentBatchItemStatus _$status(AttachmentBatchItem v) => v.status;
  static const Field<AttachmentBatchItem, AttachmentBatchItemStatus> _f$status =
      Field(
        'status',
        _$status,
        opt: true,
        def: AttachmentBatchItemStatus.pending,
      );
  static bool _$attempted(AttachmentBatchItem v) => v.attempted;
  static const Field<AttachmentBatchItem, bool> _f$attempted = Field(
    'attempted',
    _$attempted,
    opt: true,
    def: false,
  );
  static int _$transferred(AttachmentBatchItem v) => v.transferred;
  static const Field<AttachmentBatchItem, int> _f$transferred = Field(
    'transferred',
    _$transferred,
    opt: true,
    def: 0,
  );
  static Uint8List? _$thumbnail(AttachmentBatchItem v) => v.thumbnail;
  static const Field<AttachmentBatchItem, Uint8List> _f$thumbnail = Field(
    'thumbnail',
    _$thumbnail,
    opt: true,
  );
  static bool _$cleanupFailed(AttachmentBatchItem v) => v.cleanupFailed;
  static const Field<AttachmentBatchItem, bool> _f$cleanupFailed = Field(
    'cleanupFailed',
    _$cleanupFailed,
    opt: true,
    def: false,
  );
  static String? _$fileName(AttachmentBatchItem v) => v.fileName;
  static const Field<AttachmentBatchItem, String> _f$fileName = Field(
    'fileName',
    _$fileName,
    opt: true,
  );
  static bool _$isPhoto(AttachmentBatchItem v) => v.isPhoto;
  static const Field<AttachmentBatchItem, bool> _f$isPhoto = Field(
    'isPhoto',
    _$isPhoto,
    opt: true,
    def: false,
  );
  static int? _$width(AttachmentBatchItem v) => v.width;
  static const Field<AttachmentBatchItem, int> _f$width = Field(
    'width',
    _$width,
    opt: true,
  );
  static int? _$height(AttachmentBatchItem v) => v.height;
  static const Field<AttachmentBatchItem, int> _f$height = Field(
    'height',
    _$height,
    opt: true,
  );
  static String? _$caption(AttachmentBatchItem v) => v.caption;
  static const Field<AttachmentBatchItem, String> _f$caption = Field(
    'caption',
    _$caption,
    opt: true,
  );

  @override
  final MappableFields<AttachmentBatchItem> fields = const {
    #sourceId: _f$sourceId,
    #id: _f$id,
    #file: _f$file,
    #status: _f$status,
    #attempted: _f$attempted,
    #transferred: _f$transferred,
    #thumbnail: _f$thumbnail,
    #cleanupFailed: _f$cleanupFailed,
    #fileName: _f$fileName,
    #isPhoto: _f$isPhoto,
    #width: _f$width,
    #height: _f$height,
    #caption: _f$caption,
  };

  static AttachmentBatchItem _instantiate(DecodingData data) {
    return AttachmentBatchItem(
      sourceId: data.dec(_f$sourceId),
      id: data.dec(_f$id),
      file: data.dec(_f$file),
      status: data.dec(_f$status),
      attempted: data.dec(_f$attempted),
      transferred: data.dec(_f$transferred),
      thumbnail: data.dec(_f$thumbnail),
      cleanupFailed: data.dec(_f$cleanupFailed),
      fileName: data.dec(_f$fileName),
      isPhoto: data.dec(_f$isPhoto),
      width: data.dec(_f$width),
      height: data.dec(_f$height),
      caption: data.dec(_f$caption),
    );
  }

  @override
  final Function instantiate = _instantiate;
}

mixin AttachmentBatchItemMappable {
  AttachmentBatchItemCopyWith<
    AttachmentBatchItem,
    AttachmentBatchItem,
    AttachmentBatchItem
  >
  get copyWith =>
      _AttachmentBatchItemCopyWithImpl<
        AttachmentBatchItem,
        AttachmentBatchItem
      >(this as AttachmentBatchItem, $identity, $identity);
}

extension AttachmentBatchItemValueCopy<$R, $Out>
    on ObjectCopyWith<$R, AttachmentBatchItem, $Out> {
  AttachmentBatchItemCopyWith<$R, AttachmentBatchItem, $Out>
  get $asAttachmentBatchItem => $base.as(
    (v, t, t2) => _AttachmentBatchItemCopyWithImpl<$R, $Out>(v, t, t2),
  );
}

abstract class AttachmentBatchItemCopyWith<
  $R,
  $In extends AttachmentBatchItem,
  $Out
>
    implements ClassCopyWith<$R, $In, $Out> {
  $R call({
    String? sourceId,
    String? id,
    PickedAttachment? file,
    AttachmentBatchItemStatus? status,
    bool? attempted,
    int? transferred,
    Uint8List? thumbnail,
    bool? cleanupFailed,
    String? fileName,
    bool? isPhoto,
    int? width,
    int? height,
    String? caption,
  });
  AttachmentBatchItemCopyWith<$R2, $In, $Out2> $chain<$R2, $Out2>(
    Then<$Out2, $R2> t,
  );
}

class _AttachmentBatchItemCopyWithImpl<$R, $Out>
    extends ClassCopyWithBase<$R, AttachmentBatchItem, $Out>
    implements AttachmentBatchItemCopyWith<$R, AttachmentBatchItem, $Out> {
  _AttachmentBatchItemCopyWithImpl(super.value, super.then, super.then2);

  @override
  late final ClassMapperBase<AttachmentBatchItem> $mapper =
      AttachmentBatchItemMapper.ensureInitialized();
  @override
  $R call({
    String? sourceId,
    String? id,
    Object? file = $none,
    AttachmentBatchItemStatus? status,
    bool? attempted,
    int? transferred,
    Object? thumbnail = $none,
    bool? cleanupFailed,
    Object? fileName = $none,
    bool? isPhoto,
    Object? width = $none,
    Object? height = $none,
    Object? caption = $none,
  }) => $apply(
    FieldCopyWithData({
      if (sourceId != null) #sourceId: sourceId,
      if (id != null) #id: id,
      if (file != $none) #file: file,
      if (status != null) #status: status,
      if (attempted != null) #attempted: attempted,
      if (transferred != null) #transferred: transferred,
      if (thumbnail != $none) #thumbnail: thumbnail,
      if (cleanupFailed != null) #cleanupFailed: cleanupFailed,
      if (fileName != $none) #fileName: fileName,
      if (isPhoto != null) #isPhoto: isPhoto,
      if (width != $none) #width: width,
      if (height != $none) #height: height,
      if (caption != $none) #caption: caption,
    }),
  );
  @override
  AttachmentBatchItem $make(CopyWithData data) => AttachmentBatchItem(
    sourceId: data.get(#sourceId, or: $value.sourceId),
    id: data.get(#id, or: $value.id),
    file: data.get(#file, or: $value.file),
    status: data.get(#status, or: $value.status),
    attempted: data.get(#attempted, or: $value.attempted),
    transferred: data.get(#transferred, or: $value.transferred),
    thumbnail: data.get(#thumbnail, or: $value.thumbnail),
    cleanupFailed: data.get(#cleanupFailed, or: $value.cleanupFailed),
    fileName: data.get(#fileName, or: $value.fileName),
    isPhoto: data.get(#isPhoto, or: $value.isPhoto),
    width: data.get(#width, or: $value.width),
    height: data.get(#height, or: $value.height),
    caption: data.get(#caption, or: $value.caption),
  );

  @override
  AttachmentBatchItemCopyWith<$R2, AttachmentBatchItem, $Out2>
  $chain<$R2, $Out2>(Then<$Out2, $R2> t) =>
      _AttachmentBatchItemCopyWithImpl<$R2, $Out2>($value, $cast, t);
}
