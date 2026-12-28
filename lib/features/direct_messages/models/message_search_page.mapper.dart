// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
// ignore_for_file: type=lint
// ignore_for_file: invalid_use_of_protected_member
// ignore_for_file: unused_element, unnecessary_cast, override_on_non_overriding_member
// ignore_for_file: strict_raw_type, inference_failure_on_untyped_parameter

part of 'message_search_page.dart';

class MessageSearchSourceMapper extends EnumMapper<MessageSearchSource> {
  MessageSearchSourceMapper._();

  static MessageSearchSourceMapper? _instance;
  static MessageSearchSourceMapper ensureInitialized() {
    if (_instance == null) {
      MapperContainer.globals.use(_instance = MessageSearchSourceMapper._());
    }
    return _instance!;
  }

  static MessageSearchSource fromValue(dynamic value) {
    ensureInitialized();
    return MapperContainer.globals.fromValue(value);
  }

  @override
  MessageSearchSource decode(dynamic value) {
    switch (value) {
      case r'remote':
        return MessageSearchSource.remote;
      case r'cache':
        return MessageSearchSource.cache;
      default:
        throw MapperException.unknownEnumValue(value);
    }
  }

  @override
  dynamic encode(MessageSearchSource self) {
    switch (self) {
      case MessageSearchSource.remote:
        return r'remote';
      case MessageSearchSource.cache:
        return r'cache';
    }
  }
}

extension MessageSearchSourceMapperExtension on MessageSearchSource {
  String toValue() {
    MessageSearchSourceMapper.ensureInitialized();
    return MapperContainer.globals.toValue<MessageSearchSource>(this) as String;
  }
}

class MessageSearchPageMapper extends ClassMapperBase<MessageSearchPage> {
  MessageSearchPageMapper._();

  static MessageSearchPageMapper? _instance;
  static MessageSearchPageMapper ensureInitialized() {
    if (_instance == null) {
      MapperContainer.globals.use(_instance = MessageSearchPageMapper._());
      DirectMessageMapper.ensureInitialized();
      MessageSearchSourceMapper.ensureInitialized();
    }
    return _instance!;
  }

  @override
  final String id = 'MessageSearchPage';

  static List<DirectMessage> _$messages(MessageSearchPage v) => v.messages;
  static const Field<MessageSearchPage, List<DirectMessage>> _f$messages =
      Field('messages', _$messages);
  static bool _$hasMore(MessageSearchPage v) => v.hasMore;
  static const Field<MessageSearchPage, bool> _f$hasMore = Field(
    'hasMore',
    _$hasMore,
  );
  static MessageSearchSource _$source(MessageSearchPage v) => v.source;
  static const Field<MessageSearchPage, MessageSearchSource> _f$source = Field(
    'source',
    _$source,
  );

  @override
  final MappableFields<MessageSearchPage> fields = const {
    #messages: _f$messages,
    #hasMore: _f$hasMore,
    #source: _f$source,
  };

  static MessageSearchPage _instantiate(DecodingData data) {
    return MessageSearchPage(
      data.dec(_f$messages),
      data.dec(_f$hasMore),
      data.dec(_f$source),
    );
  }

  @override
  final Function instantiate = _instantiate;

  static MessageSearchPage fromMap(Map<String, dynamic> map) {
    return ensureInitialized().decodeMap<MessageSearchPage>(map);
  }

  static MessageSearchPage fromJson(String json) {
    return ensureInitialized().decodeJson<MessageSearchPage>(json);
  }
}

mixin MessageSearchPageMappable {
  String toJson() {
    return MessageSearchPageMapper.ensureInitialized()
        .encodeJson<MessageSearchPage>(this as MessageSearchPage);
  }

  Map<String, dynamic> toMap() {
    return MessageSearchPageMapper.ensureInitialized()
        .encodeMap<MessageSearchPage>(this as MessageSearchPage);
  }

  MessageSearchPageCopyWith<
    MessageSearchPage,
    MessageSearchPage,
    MessageSearchPage
  >
  get copyWith =>
      _MessageSearchPageCopyWithImpl<MessageSearchPage, MessageSearchPage>(
        this as MessageSearchPage,
        $identity,
        $identity,
      );
  @override
  String toString() {
    return MessageSearchPageMapper.ensureInitialized().stringifyValue(
      this as MessageSearchPage,
    );
  }

  @override
  bool operator ==(Object other) {
    return MessageSearchPageMapper.ensureInitialized().equalsValue(
      this as MessageSearchPage,
      other,
    );
  }

  @override
  int get hashCode {
    return MessageSearchPageMapper.ensureInitialized().hashValue(
      this as MessageSearchPage,
    );
  }
}

extension MessageSearchPageValueCopy<$R, $Out>
    on ObjectCopyWith<$R, MessageSearchPage, $Out> {
  MessageSearchPageCopyWith<$R, MessageSearchPage, $Out>
  get $asMessageSearchPage => $base.as(
    (v, t, t2) => _MessageSearchPageCopyWithImpl<$R, $Out>(v, t, t2),
  );
}

abstract class MessageSearchPageCopyWith<
  $R,
  $In extends MessageSearchPage,
  $Out
>
    implements ClassCopyWith<$R, $In, $Out> {
  ListCopyWith<
    $R,
    DirectMessage,
    DirectMessageCopyWith<$R, DirectMessage, DirectMessage>
  >
  get messages;
  $R call({
    List<DirectMessage>? messages,
    bool? hasMore,
    MessageSearchSource? source,
  });
  MessageSearchPageCopyWith<$R2, $In, $Out2> $chain<$R2, $Out2>(
    Then<$Out2, $R2> t,
  );
}

class _MessageSearchPageCopyWithImpl<$R, $Out>
    extends ClassCopyWithBase<$R, MessageSearchPage, $Out>
    implements MessageSearchPageCopyWith<$R, MessageSearchPage, $Out> {
  _MessageSearchPageCopyWithImpl(super.value, super.then, super.then2);

  @override
  late final ClassMapperBase<MessageSearchPage> $mapper =
      MessageSearchPageMapper.ensureInitialized();
  @override
  ListCopyWith<
    $R,
    DirectMessage,
    DirectMessageCopyWith<$R, DirectMessage, DirectMessage>
  >
  get messages => ListCopyWith(
    $value.messages,
    (v, t) => v.copyWith.$chain(t),
    (v) => call(messages: v),
  );
  @override
  $R call({
    List<DirectMessage>? messages,
    bool? hasMore,
    MessageSearchSource? source,
  }) => $apply(
    FieldCopyWithData({
      if (messages != null) #messages: messages,
      if (hasMore != null) #hasMore: hasMore,
      if (source != null) #source: source,
    }),
  );
  @override
  MessageSearchPage $make(CopyWithData data) => MessageSearchPage(
    data.get(#messages, or: $value.messages),
    data.get(#hasMore, or: $value.hasMore),
    data.get(#source, or: $value.source),
  );

  @override
  MessageSearchPageCopyWith<$R2, MessageSearchPage, $Out2> $chain<$R2, $Out2>(
    Then<$Out2, $R2> t,
  ) => _MessageSearchPageCopyWithImpl<$R2, $Out2>($value, $cast, t);
}

