// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
// ignore_for_file: type=lint
// ignore_for_file: invalid_use_of_protected_member
// ignore_for_file: unused_element, unnecessary_cast, override_on_non_overriding_member
// ignore_for_file: strict_raw_type, inference_failure_on_untyped_parameter

part of 'attachment_cubit.dart';

class AttachmentStateMapper extends ClassMapperBase<AttachmentState> {
  AttachmentStateMapper._();

  static AttachmentStateMapper? _instance;
  static AttachmentStateMapper ensureInitialized() {
    if (_instance == null) {
      MapperContainer.globals.use(_instance = AttachmentStateMapper._());
    }
    return _instance!;
  }

  @override
  final String id = 'AttachmentState';

  static AttachmentStatus _$status(AttachmentState v) => v.status;
  static const Field<AttachmentState, AttachmentStatus> _f$status = Field(
    'status',
    _$status,
    opt: true,
    def: AttachmentStatus.initial,
  );
  static AttachmentOperation _$operation(AttachmentState v) => v.operation;
  static const Field<AttachmentState, AttachmentOperation> _f$operation = Field(
    'operation',
    _$operation,
    opt: true,
    def: AttachmentOperation.none,
  );
  static PickedAttachment? _$file(AttachmentState v) => v.file;
  static const Field<AttachmentState, PickedAttachment> _f$file = Field(
    'file',
    _$file,
    opt: true,
  );
  static String? _$id(AttachmentState v) => v.id;
  static const Field<AttachmentState, String> _f$id = Field(
    'id',
    _$id,
    opt: true,
  );
  static int _$transferred(AttachmentState v) => v.transferred;
  static const Field<AttachmentState, int> _f$transferred = Field(
    'transferred',
    _$transferred,
    opt: true,
    def: 0,
  );
  static bool _$attempted(AttachmentState v) => v.attempted;
  static const Field<AttachmentState, bool> _f$attempted = Field(
    'attempted',
    _$attempted,
    opt: true,
    def: false,
  );
  static AttachmentFailure? _$failure(AttachmentState v) => v.failure;
  static const Field<AttachmentState, AttachmentFailure> _f$failure = Field(
    'failure',
    _$failure,
    opt: true,
  );
  static int _$revision(AttachmentState v) => v.revision;
  static const Field<AttachmentState, int> _f$revision = Field(
    'revision',
    _$revision,
    opt: true,
    def: 0,
  );
  static AttachmentTab _$tab(AttachmentState v) => v.tab;
  static const Field<AttachmentState, AttachmentTab> _f$tab = Field(
    'tab',
    _$tab,
    opt: true,
    def: AttachmentTab.gallery,
  );
  static List<PickedAttachment> _$selectedFiles(AttachmentState v) =>
      v.selectedFiles;
  static const Field<AttachmentState, List<PickedAttachment>> _f$selectedFiles =
      Field('selectedFiles', _$selectedFiles, opt: true, def: const []);

  @override
  final MappableFields<AttachmentState> fields = const {
    #status: _f$status,
    #operation: _f$operation,
    #file: _f$file,
    #id: _f$id,
    #transferred: _f$transferred,
    #attempted: _f$attempted,
    #failure: _f$failure,
    #revision: _f$revision,
    #tab: _f$tab,
    #selectedFiles: _f$selectedFiles,
  };

  static AttachmentState _instantiate(DecodingData data) {
    return AttachmentState(
      status: data.dec(_f$status),
      operation: data.dec(_f$operation),
      file: data.dec(_f$file),
      id: data.dec(_f$id),
      transferred: data.dec(_f$transferred),
      attempted: data.dec(_f$attempted),
      failure: data.dec(_f$failure),
      revision: data.dec(_f$revision),
      tab: data.dec(_f$tab),
      selectedFiles: data.dec(_f$selectedFiles),
    );
  }

  @override
  final Function instantiate = _instantiate;
}

mixin AttachmentStateMappable {
  AttachmentStateCopyWith<AttachmentState, AttachmentState, AttachmentState>
  get copyWith =>
      _AttachmentStateCopyWithImpl<AttachmentState, AttachmentState>(
        this as AttachmentState,
        $identity,
        $identity,
      );
}

extension AttachmentStateValueCopy<$R, $Out>
    on ObjectCopyWith<$R, AttachmentState, $Out> {
  AttachmentStateCopyWith<$R, AttachmentState, $Out> get $asAttachmentState =>
      $base.as((v, t, t2) => _AttachmentStateCopyWithImpl<$R, $Out>(v, t, t2));
}

abstract class AttachmentStateCopyWith<$R, $In extends AttachmentState, $Out>
    implements ClassCopyWith<$R, $In, $Out> {
  ListCopyWith<
    $R,
    PickedAttachment,
    ObjectCopyWith<$R, PickedAttachment, PickedAttachment>
  >
  get selectedFiles;
  $R call({
    AttachmentStatus? status,
    AttachmentOperation? operation,
    PickedAttachment? file,
    String? id,
    int? transferred,
    bool? attempted,
    AttachmentFailure? failure,
    int? revision,
    AttachmentTab? tab,
    List<PickedAttachment>? selectedFiles,
  });
  AttachmentStateCopyWith<$R2, $In, $Out2> $chain<$R2, $Out2>(
    Then<$Out2, $R2> t,
  );
}

class _AttachmentStateCopyWithImpl<$R, $Out>
    extends ClassCopyWithBase<$R, AttachmentState, $Out>
    implements AttachmentStateCopyWith<$R, AttachmentState, $Out> {
  _AttachmentStateCopyWithImpl(super.value, super.then, super.then2);

  @override
  late final ClassMapperBase<AttachmentState> $mapper =
      AttachmentStateMapper.ensureInitialized();
  @override
  ListCopyWith<
    $R,
    PickedAttachment,
    ObjectCopyWith<$R, PickedAttachment, PickedAttachment>
  >
  get selectedFiles => ListCopyWith(
    $value.selectedFiles,
    (v, t) => ObjectCopyWith(v, $identity, t),
    (v) => call(selectedFiles: v),
  );
  @override
  $R call({
    AttachmentStatus? status,
    AttachmentOperation? operation,
    Object? file = $none,
    Object? id = $none,
    int? transferred,
    bool? attempted,
    Object? failure = $none,
    int? revision,
    AttachmentTab? tab,
    List<PickedAttachment>? selectedFiles,
  }) => $apply(
    FieldCopyWithData({
      if (status != null) #status: status,
      if (operation != null) #operation: operation,
      if (file != $none) #file: file,
      if (id != $none) #id: id,
      if (transferred != null) #transferred: transferred,
      if (attempted != null) #attempted: attempted,
      if (failure != $none) #failure: failure,
      if (revision != null) #revision: revision,
      if (tab != null) #tab: tab,
      if (selectedFiles != null) #selectedFiles: selectedFiles,
    }),
  );
  @override
  AttachmentState $make(CopyWithData data) => AttachmentState(
    status: data.get(#status, or: $value.status),
    operation: data.get(#operation, or: $value.operation),
    file: data.get(#file, or: $value.file),
    id: data.get(#id, or: $value.id),
    transferred: data.get(#transferred, or: $value.transferred),
    attempted: data.get(#attempted, or: $value.attempted),
    failure: data.get(#failure, or: $value.failure),
    revision: data.get(#revision, or: $value.revision),
    tab: data.get(#tab, or: $value.tab),
    selectedFiles: data.get(#selectedFiles, or: $value.selectedFiles),
  );

  @override
  AttachmentStateCopyWith<$R2, AttachmentState, $Out2> $chain<$R2, $Out2>(
    Then<$Out2, $R2> t,
  ) => _AttachmentStateCopyWithImpl<$R2, $Out2>($value, $cast, t);
}
