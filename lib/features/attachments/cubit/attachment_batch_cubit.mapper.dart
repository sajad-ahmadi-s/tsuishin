// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
// ignore_for_file: type=lint
// ignore_for_file: invalid_use_of_protected_member
// ignore_for_file: unused_element, unnecessary_cast, override_on_non_overriding_member
// ignore_for_file: strict_raw_type, inference_failure_on_untyped_parameter

part of 'attachment_batch_cubit.dart';

class AttachmentBatchStateMapper extends ClassMapperBase<AttachmentBatchState> {
  AttachmentBatchStateMapper._();

  static AttachmentBatchStateMapper? _instance;
  static AttachmentBatchStateMapper ensureInitialized() {
    if (_instance == null) {
      MapperContainer.globals.use(_instance = AttachmentBatchStateMapper._());
      AttachmentBatchItemMapper.ensureInitialized();
    }
    return _instance!;
  }

  @override
  final String id = 'AttachmentBatchState';

  static AttachmentBatchStatus _$status(AttachmentBatchState v) => v.status;
  static const Field<AttachmentBatchState, AttachmentBatchStatus> _f$status =
      Field('status', _$status, opt: true, def: AttachmentBatchStatus.initial);
  static List<AttachmentBatchItem> _$items(AttachmentBatchState v) => v.items;
  static const Field<AttachmentBatchState, List<AttachmentBatchItem>> _f$items =
      Field('items', _$items, opt: true, def: const []);

  @override
  final MappableFields<AttachmentBatchState> fields = const {
    #status: _f$status,
    #items: _f$items,
  };

  static AttachmentBatchState _instantiate(DecodingData data) {
    return AttachmentBatchState(
      status: data.dec(_f$status),
      items: data.dec(_f$items),
    );
  }

  @override
  final Function instantiate = _instantiate;
}

mixin AttachmentBatchStateMappable {
  AttachmentBatchStateCopyWith<
    AttachmentBatchState,
    AttachmentBatchState,
    AttachmentBatchState
  >
  get copyWith =>
      _AttachmentBatchStateCopyWithImpl<
        AttachmentBatchState,
        AttachmentBatchState
      >(this as AttachmentBatchState, $identity, $identity);
}

extension AttachmentBatchStateValueCopy<$R, $Out>
    on ObjectCopyWith<$R, AttachmentBatchState, $Out> {
  AttachmentBatchStateCopyWith<$R, AttachmentBatchState, $Out>
  get $asAttachmentBatchState => $base.as(
    (v, t, t2) => _AttachmentBatchStateCopyWithImpl<$R, $Out>(v, t, t2),
  );
}

abstract class AttachmentBatchStateCopyWith<
  $R,
  $In extends AttachmentBatchState,
  $Out
>
    implements ClassCopyWith<$R, $In, $Out> {
  ListCopyWith<
    $R,
    AttachmentBatchItem,
    AttachmentBatchItemCopyWith<$R, AttachmentBatchItem, AttachmentBatchItem>
  >
  get items;
  $R call({AttachmentBatchStatus? status, List<AttachmentBatchItem>? items});
  AttachmentBatchStateCopyWith<$R2, $In, $Out2> $chain<$R2, $Out2>(
    Then<$Out2, $R2> t,
  );
}

class _AttachmentBatchStateCopyWithImpl<$R, $Out>
    extends ClassCopyWithBase<$R, AttachmentBatchState, $Out>
    implements AttachmentBatchStateCopyWith<$R, AttachmentBatchState, $Out> {
  _AttachmentBatchStateCopyWithImpl(super.value, super.then, super.then2);

  @override
  late final ClassMapperBase<AttachmentBatchState> $mapper =
      AttachmentBatchStateMapper.ensureInitialized();
  @override
  ListCopyWith<
    $R,
    AttachmentBatchItem,
    AttachmentBatchItemCopyWith<$R, AttachmentBatchItem, AttachmentBatchItem>
  >
  get items => ListCopyWith(
    $value.items,
    (v, t) => v.copyWith.$chain(t),
    (v) => call(items: v),
  );
  @override
  $R call({AttachmentBatchStatus? status, List<AttachmentBatchItem>? items}) =>
      $apply(
        FieldCopyWithData({
          if (status != null) #status: status,
          if (items != null) #items: items,
        }),
      );
  @override
  AttachmentBatchState $make(CopyWithData data) => AttachmentBatchState(
    status: data.get(#status, or: $value.status),
    items: data.get(#items, or: $value.items),
  );

  @override
  AttachmentBatchStateCopyWith<$R2, AttachmentBatchState, $Out2>
  $chain<$R2, $Out2>(Then<$Out2, $R2> t) =>
      _AttachmentBatchStateCopyWithImpl<$R2, $Out2>($value, $cast, t);
}
