// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
// ignore_for_file: type=lint
// ignore_for_file: invalid_use_of_protected_member
// ignore_for_file: unused_element, unnecessary_cast, override_on_non_overriding_member
// ignore_for_file: strict_raw_type, inference_failure_on_untyped_parameter

part of 'message_search_cubit.dart';

class MessageSearchStateMapper extends ClassMapperBase<MessageSearchState> {
  MessageSearchStateMapper._();

  static MessageSearchStateMapper? _instance;
  static MessageSearchStateMapper ensureInitialized() {
    if (_instance == null) {
      MapperContainer.globals.use(_instance = MessageSearchStateMapper._());
      DirectMessageMapper.ensureInitialized();
      MessageSearchSourceMapper.ensureInitialized();
    }
    return _instance!;
  }

  @override
  final String id = 'MessageSearchState';

  static MessageSearchStatus _$status(MessageSearchState v) => v.status;
  static const Field<MessageSearchState, MessageSearchStatus> _f$status = Field(
    'status',
    _$status,
    opt: true,
    def: MessageSearchStatus.initial,
  );
  static String _$query(MessageSearchState v) => v.query;
  static const Field<MessageSearchState, String> _f$query = Field(
    'query',
    _$query,
    opt: true,
    def: '',
  );
  static List<DirectMessage> _$results(MessageSearchState v) => v.results;
  static const Field<MessageSearchState, List<DirectMessage>> _f$results =
      Field('results', _$results, opt: true, def: const []);
  static MessageSearchSource _$source(MessageSearchState v) => v.source;
  static const Field<MessageSearchState, MessageSearchSource> _f$source = Field(
    'source',
    _$source,
    opt: true,
    def: MessageSearchSource.remote,
  );
  static bool _$hasMore(MessageSearchState v) => v.hasMore;
  static const Field<MessageSearchState, bool> _f$hasMore = Field(
    'hasMore',
    _$hasMore,
    opt: true,
    def: false,
  );
  static bool _$loadingMore(MessageSearchState v) => v.loadingMore;
  static const Field<MessageSearchState, bool> _f$loadingMore = Field(
    'loadingMore',
    _$loadingMore,
    opt: true,
    def: false,
  );
  static MessageSearchFailure? _$failure(MessageSearchState v) => v.failure;
  static const Field<MessageSearchState, MessageSearchFailure> _f$failure =
      Field('failure', _$failure, opt: true);
  static int _$revision(MessageSearchState v) => v.revision;
  static const Field<MessageSearchState, int> _f$revision = Field(
    'revision',
    _$revision,
    opt: true,
    def: 0,
  );

  @override
  final MappableFields<MessageSearchState> fields = const {
    #status: _f$status,
    #query: _f$query,
    #results: _f$results,
    #source: _f$source,
    #hasMore: _f$hasMore,
    #loadingMore: _f$loadingMore,
    #failure: _f$failure,
    #revision: _f$revision,
  };

  static MessageSearchState _instantiate(DecodingData data) {
    return MessageSearchState(
      status: data.dec(_f$status),
      query: data.dec(_f$query),
      results: data.dec(_f$results),
      source: data.dec(_f$source),
      hasMore: data.dec(_f$hasMore),
      loadingMore: data.dec(_f$loadingMore),
      failure: data.dec(_f$failure),
      revision: data.dec(_f$revision),
    );
  }

  @override
  final Function instantiate = _instantiate;

  static MessageSearchState fromMap(Map<String, dynamic> map) {
    return ensureInitialized().decodeMap<MessageSearchState>(map);
  }

  static MessageSearchState fromJson(String json) {
    return ensureInitialized().decodeJson<MessageSearchState>(json);
  }
}

mixin MessageSearchStateMappable {
  String toJson() {
    return MessageSearchStateMapper.ensureInitialized()
        .encodeJson<MessageSearchState>(this as MessageSearchState);
  }

  Map<String, dynamic> toMap() {
    return MessageSearchStateMapper.ensureInitialized()
        .encodeMap<MessageSearchState>(this as MessageSearchState);
  }

  MessageSearchStateCopyWith<
    MessageSearchState,
    MessageSearchState,
    MessageSearchState
  >
  get copyWith =>
      _MessageSearchStateCopyWithImpl<MessageSearchState, MessageSearchState>(
        this as MessageSearchState,
        $identity,
        $identity,
      );
  @override
  String toString() {
    return MessageSearchStateMapper.ensureInitialized().stringifyValue(
      this as MessageSearchState,
    );
  }

  @override
  bool operator ==(Object other) {
    return MessageSearchStateMapper.ensureInitialized().equalsValue(
      this as MessageSearchState,
      other,
    );
  }

  @override
  int get hashCode {
    return MessageSearchStateMapper.ensureInitialized().hashValue(
      this as MessageSearchState,
    );
  }
}

extension MessageSearchStateValueCopy<$R, $Out>
    on ObjectCopyWith<$R, MessageSearchState, $Out> {
  MessageSearchStateCopyWith<$R, MessageSearchState, $Out>
  get $asMessageSearchState => $base.as(
    (v, t, t2) => _MessageSearchStateCopyWithImpl<$R, $Out>(v, t, t2),
  );
}

abstract class MessageSearchStateCopyWith<
  $R,
  $In extends MessageSearchState,
  $Out
>
    implements ClassCopyWith<$R, $In, $Out> {
  ListCopyWith<
    $R,
    DirectMessage,
    DirectMessageCopyWith<$R, DirectMessage, DirectMessage>
  >
  get results;
  $R call({
    MessageSearchStatus? status,
    String? query,
    List<DirectMessage>? results,
    MessageSearchSource? source,
    bool? hasMore,
    bool? loadingMore,
    MessageSearchFailure? failure,
    int? revision,
  });
  MessageSearchStateCopyWith<$R2, $In, $Out2> $chain<$R2, $Out2>(
    Then<$Out2, $R2> t,
  );
}

class _MessageSearchStateCopyWithImpl<$R, $Out>
    extends ClassCopyWithBase<$R, MessageSearchState, $Out>
    implements MessageSearchStateCopyWith<$R, MessageSearchState, $Out> {
  _MessageSearchStateCopyWithImpl(super.value, super.then, super.then2);

  @override
  late final ClassMapperBase<MessageSearchState> $mapper =
      MessageSearchStateMapper.ensureInitialized();
  @override
  ListCopyWith<
    $R,
    DirectMessage,
    DirectMessageCopyWith<$R, DirectMessage, DirectMessage>
  >
  get results => ListCopyWith(
    $value.results,
    (v, t) => v.copyWith.$chain(t),
    (v) => call(results: v),
  );
  @override
  $R call({
    MessageSearchStatus? status,
    String? query,
    List<DirectMessage>? results,
    MessageSearchSource? source,
    bool? hasMore,
    bool? loadingMore,
    Object? failure = $none,
    int? revision,
  }) => $apply(
    FieldCopyWithData({
      if (status != null) #status: status,
      if (query != null) #query: query,
      if (results != null) #results: results,
      if (source != null) #source: source,
      if (hasMore != null) #hasMore: hasMore,
      if (loadingMore != null) #loadingMore: loadingMore,
      if (failure != $none) #failure: failure,
      if (revision != null) #revision: revision,
    }),
  );
  @override
  MessageSearchState $make(CopyWithData data) => MessageSearchState(
    status: data.get(#status, or: $value.status),
    query: data.get(#query, or: $value.query),
    results: data.get(#results, or: $value.results),
    source: data.get(#source, or: $value.source),
    hasMore: data.get(#hasMore, or: $value.hasMore),
    loadingMore: data.get(#loadingMore, or: $value.loadingMore),
    failure: data.get(#failure, or: $value.failure),
    revision: data.get(#revision, or: $value.revision),
  );

  @override
  MessageSearchStateCopyWith<$R2, MessageSearchState, $Out2> $chain<$R2, $Out2>(
    Then<$Out2, $R2> t,
  ) => _MessageSearchStateCopyWithImpl<$R2, $Out2>($value, $cast, t);
}

