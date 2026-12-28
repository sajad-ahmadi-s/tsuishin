// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
// ignore_for_file: type=lint
// ignore_for_file: invalid_use_of_protected_member
// ignore_for_file: unused_element, unnecessary_cast, override_on_non_overriding_member
// ignore_for_file: strict_raw_type, inference_failure_on_untyped_parameter

part of 'global_search_cubit.dart';

class GlobalSearchStateMapper extends ClassMapperBase<GlobalSearchState> {
  GlobalSearchStateMapper._();

  static GlobalSearchStateMapper? _instance;
  static GlobalSearchStateMapper ensureInitialized() {
    if (_instance == null) {
      MapperContainer.globals.use(_instance = GlobalSearchStateMapper._());
      DirectMessageMapper.ensureInitialized();
    }
    return _instance!;
  }

  @override
  final String id = 'GlobalSearchState';

  static String _$term(GlobalSearchState v) => v.term;
  static const Field<GlobalSearchState, String> _f$term = Field(
    'term',
    _$term,
    opt: true,
    def: '',
  );
  static SearchKind _$kind(GlobalSearchState v) => v.kind;
  static const Field<GlobalSearchState, SearchKind> _f$kind = Field(
    'kind',
    _$kind,
    opt: true,
    def: SearchKind.all,
  );
  static String? _$author(GlobalSearchState v) => v.author;
  static const Field<GlobalSearchState, String> _f$author = Field(
    'author',
    _$author,
    opt: true,
  );
  static DateTime? _$day(GlobalSearchState v) => v.day;
  static const Field<GlobalSearchState, DateTime> _f$day = Field(
    'day',
    _$day,
    opt: true,
  );
  static List<DirectMessage> _$rows(GlobalSearchState v) => v.rows;
  static const Field<GlobalSearchState, List<DirectMessage>> _f$rows = Field(
    'rows',
    _$rows,
    opt: true,
    def: const [],
  );
  static Map<String, String> _$chats(GlobalSearchState v) => v.chats;
  static const Field<GlobalSearchState, Map<String, String>> _f$chats = Field(
    'chats',
    _$chats,
    opt: true,
    def: const {},
  );
  static bool _$more(GlobalSearchState v) => v.more;
  static const Field<GlobalSearchState, bool> _f$more = Field(
    'more',
    _$more,
    opt: true,
    def: false,
  );
  static GlobalSearchStatus _$status(GlobalSearchState v) => v.status;
  static const Field<GlobalSearchState, GlobalSearchStatus> _f$status = Field(
    'status',
    _$status,
    opt: true,
    def: GlobalSearchStatus.initial,
  );

  @override
  final MappableFields<GlobalSearchState> fields = const {
    #term: _f$term,
    #kind: _f$kind,
    #author: _f$author,
    #day: _f$day,
    #rows: _f$rows,
    #chats: _f$chats,
    #more: _f$more,
    #status: _f$status,
  };

  static GlobalSearchState _instantiate(DecodingData data) {
    return GlobalSearchState(
      term: data.dec(_f$term),
      kind: data.dec(_f$kind),
      author: data.dec(_f$author),
      day: data.dec(_f$day),
      rows: data.dec(_f$rows),
      chats: data.dec(_f$chats),
      more: data.dec(_f$more),
      status: data.dec(_f$status),
    );
  }

  @override
  final Function instantiate = _instantiate;

  static GlobalSearchState fromMap(Map<String, dynamic> map) {
    return ensureInitialized().decodeMap<GlobalSearchState>(map);
  }

  static GlobalSearchState fromJson(String json) {
    return ensureInitialized().decodeJson<GlobalSearchState>(json);
  }
}

mixin GlobalSearchStateMappable {
  String toJson() {
    return GlobalSearchStateMapper.ensureInitialized()
        .encodeJson<GlobalSearchState>(this as GlobalSearchState);
  }

  Map<String, dynamic> toMap() {
    return GlobalSearchStateMapper.ensureInitialized()
        .encodeMap<GlobalSearchState>(this as GlobalSearchState);
  }

  GlobalSearchStateCopyWith<
    GlobalSearchState,
    GlobalSearchState,
    GlobalSearchState
  >
  get copyWith =>
      _GlobalSearchStateCopyWithImpl<GlobalSearchState, GlobalSearchState>(
        this as GlobalSearchState,
        $identity,
        $identity,
      );
  @override
  String toString() {
    return GlobalSearchStateMapper.ensureInitialized().stringifyValue(
      this as GlobalSearchState,
    );
  }

  @override
  bool operator ==(Object other) {
    return GlobalSearchStateMapper.ensureInitialized().equalsValue(
      this as GlobalSearchState,
      other,
    );
  }

  @override
  int get hashCode {
    return GlobalSearchStateMapper.ensureInitialized().hashValue(
      this as GlobalSearchState,
    );
  }
}

extension GlobalSearchStateValueCopy<$R, $Out>
    on ObjectCopyWith<$R, GlobalSearchState, $Out> {
  GlobalSearchStateCopyWith<$R, GlobalSearchState, $Out>
  get $asGlobalSearchState => $base.as(
    (v, t, t2) => _GlobalSearchStateCopyWithImpl<$R, $Out>(v, t, t2),
  );
}

abstract class GlobalSearchStateCopyWith<
  $R,
  $In extends GlobalSearchState,
  $Out
>
    implements ClassCopyWith<$R, $In, $Out> {
  ListCopyWith<
    $R,
    DirectMessage,
    DirectMessageCopyWith<$R, DirectMessage, DirectMessage>
  >
  get rows;
  MapCopyWith<$R, String, String, ObjectCopyWith<$R, String, String>> get chats;
  $R call({
    String? term,
    SearchKind? kind,
    String? author,
    DateTime? day,
    List<DirectMessage>? rows,
    Map<String, String>? chats,
    bool? more,
    GlobalSearchStatus? status,
  });
  GlobalSearchStateCopyWith<$R2, $In, $Out2> $chain<$R2, $Out2>(
    Then<$Out2, $R2> t,
  );
}

class _GlobalSearchStateCopyWithImpl<$R, $Out>
    extends ClassCopyWithBase<$R, GlobalSearchState, $Out>
    implements GlobalSearchStateCopyWith<$R, GlobalSearchState, $Out> {
  _GlobalSearchStateCopyWithImpl(super.value, super.then, super.then2);

  @override
  late final ClassMapperBase<GlobalSearchState> $mapper =
      GlobalSearchStateMapper.ensureInitialized();
  @override
  ListCopyWith<
    $R,
    DirectMessage,
    DirectMessageCopyWith<$R, DirectMessage, DirectMessage>
  >
  get rows => ListCopyWith(
    $value.rows,
    (v, t) => v.copyWith.$chain(t),
    (v) => call(rows: v),
  );
  @override
  MapCopyWith<$R, String, String, ObjectCopyWith<$R, String, String>>
  get chats => MapCopyWith(
    $value.chats,
    (v, t) => ObjectCopyWith(v, $identity, t),
    (v) => call(chats: v),
  );
  @override
  $R call({
    String? term,
    SearchKind? kind,
    Object? author = $none,
    Object? day = $none,
    List<DirectMessage>? rows,
    Map<String, String>? chats,
    bool? more,
    GlobalSearchStatus? status,
  }) => $apply(
    FieldCopyWithData({
      if (term != null) #term: term,
      if (kind != null) #kind: kind,
      if (author != $none) #author: author,
      if (day != $none) #day: day,
      if (rows != null) #rows: rows,
      if (chats != null) #chats: chats,
      if (more != null) #more: more,
      if (status != null) #status: status,
    }),
  );
  @override
  GlobalSearchState $make(CopyWithData data) => GlobalSearchState(
    term: data.get(#term, or: $value.term),
    kind: data.get(#kind, or: $value.kind),
    author: data.get(#author, or: $value.author),
    day: data.get(#day, or: $value.day),
    rows: data.get(#rows, or: $value.rows),
    chats: data.get(#chats, or: $value.chats),
    more: data.get(#more, or: $value.more),
    status: data.get(#status, or: $value.status),
  );

  @override
  GlobalSearchStateCopyWith<$R2, GlobalSearchState, $Out2> $chain<$R2, $Out2>(
    Then<$Out2, $R2> t,
  ) => _GlobalSearchStateCopyWithImpl<$R2, $Out2>($value, $cast, t);
}

