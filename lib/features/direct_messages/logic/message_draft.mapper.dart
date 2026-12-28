// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
// ignore_for_file: type=lint
// ignore_for_file: invalid_use_of_protected_member
// ignore_for_file: unused_element, unnecessary_cast, override_on_non_overriding_member
// ignore_for_file: strict_raw_type, inference_failure_on_untyped_parameter

part of 'message_draft.dart';

class OutgoingTextMapper extends ClassMapperBase<OutgoingText> {
  OutgoingTextMapper._();

  static OutgoingTextMapper? _instance;
  static OutgoingTextMapper ensureInitialized() {
    if (_instance == null) {
      MapperContainer.globals.use(_instance = OutgoingTextMapper._());
      MessageDraftMapper.ensureInitialized();
    }
    return _instance!;
  }

  @override
  final String id = 'OutgoingText';

  static String _$chatId(OutgoingText v) => v.chatId;
  static const Field<OutgoingText, String> _f$chatId = Field(
    'chatId',
    _$chatId,
  );
  static MessageDraft _$draft(OutgoingText v) => v.draft;
  static const Field<OutgoingText, MessageDraft> _f$draft = Field(
    'draft',
    _$draft,
  );

  @override
  final MappableFields<OutgoingText> fields = const {
    #chatId: _f$chatId,
    #draft: _f$draft,
  };

  static OutgoingText _instantiate(DecodingData data) {
    return OutgoingText(data.dec(_f$chatId), data.dec(_f$draft));
  }

  @override
  final Function instantiate = _instantiate;

  static OutgoingText fromMap(Map<String, dynamic> map) {
    return ensureInitialized().decodeMap<OutgoingText>(map);
  }

  static OutgoingText fromJson(String json) {
    return ensureInitialized().decodeJson<OutgoingText>(json);
  }
}

mixin OutgoingTextMappable {
  String toJson() {
    return OutgoingTextMapper.ensureInitialized().encodeJson<OutgoingText>(
      this as OutgoingText,
    );
  }

  Map<String, dynamic> toMap() {
    return OutgoingTextMapper.ensureInitialized().encodeMap<OutgoingText>(
      this as OutgoingText,
    );
  }

  OutgoingTextCopyWith<OutgoingText, OutgoingText, OutgoingText> get copyWith =>
      _OutgoingTextCopyWithImpl<OutgoingText, OutgoingText>(
        this as OutgoingText,
        $identity,
        $identity,
      );
  @override
  String toString() {
    return OutgoingTextMapper.ensureInitialized().stringifyValue(
      this as OutgoingText,
    );
  }

  @override
  bool operator ==(Object other) {
    return OutgoingTextMapper.ensureInitialized().equalsValue(
      this as OutgoingText,
      other,
    );
  }

  @override
  int get hashCode {
    return OutgoingTextMapper.ensureInitialized().hashValue(
      this as OutgoingText,
    );
  }
}

extension OutgoingTextValueCopy<$R, $Out>
    on ObjectCopyWith<$R, OutgoingText, $Out> {
  OutgoingTextCopyWith<$R, OutgoingText, $Out> get $asOutgoingText =>
      $base.as((v, t, t2) => _OutgoingTextCopyWithImpl<$R, $Out>(v, t, t2));
}

abstract class OutgoingTextCopyWith<$R, $In extends OutgoingText, $Out>
    implements ClassCopyWith<$R, $In, $Out> {
  MessageDraftCopyWith<$R, MessageDraft, MessageDraft> get draft;
  $R call({String? chatId, MessageDraft? draft});
  OutgoingTextCopyWith<$R2, $In, $Out2> $chain<$R2, $Out2>(Then<$Out2, $R2> t);
}

class _OutgoingTextCopyWithImpl<$R, $Out>
    extends ClassCopyWithBase<$R, OutgoingText, $Out>
    implements OutgoingTextCopyWith<$R, OutgoingText, $Out> {
  _OutgoingTextCopyWithImpl(super.value, super.then, super.then2);

  @override
  late final ClassMapperBase<OutgoingText> $mapper =
      OutgoingTextMapper.ensureInitialized();
  @override
  MessageDraftCopyWith<$R, MessageDraft, MessageDraft> get draft =>
      $value.draft.copyWith.$chain((v) => call(draft: v));
  @override
  $R call({String? chatId, MessageDraft? draft}) => $apply(
    FieldCopyWithData({
      if (chatId != null) #chatId: chatId,
      if (draft != null) #draft: draft,
    }),
  );
  @override
  OutgoingText $make(CopyWithData data) => OutgoingText(
    data.get(#chatId, or: $value.chatId),
    data.get(#draft, or: $value.draft),
  );

  @override
  OutgoingTextCopyWith<$R2, OutgoingText, $Out2> $chain<$R2, $Out2>(
    Then<$Out2, $R2> t,
  ) => _OutgoingTextCopyWithImpl<$R2, $Out2>($value, $cast, t);
}

class MessageDraftMapper extends ClassMapperBase<MessageDraft> {
  MessageDraftMapper._();

  static MessageDraftMapper? _instance;
  static MessageDraftMapper ensureInitialized() {
    if (_instance == null) {
      MapperContainer.globals.use(_instance = MessageDraftMapper._());
      MessageReplyMapper.ensureInitialized();
    }
    return _instance!;
  }

  @override
  final String id = 'MessageDraft';

  static String _$id(MessageDraft v) => v.id;
  static const Field<MessageDraft, String> _f$id = Field('id', _$id);
  static String _$body(MessageDraft v) => v.body;
  static const Field<MessageDraft, String> _f$body = Field('body', _$body);
  static MessageReply? _$reply(MessageDraft v) => v.reply;
  static const Field<MessageDraft, MessageReply> _f$reply = Field(
    'reply',
    _$reply,
    opt: true,
  );

  @override
  final MappableFields<MessageDraft> fields = const {
    #id: _f$id,
    #body: _f$body,
    #reply: _f$reply,
  };

  static MessageDraft _instantiate(DecodingData data) {
    return MessageDraft(
      data.dec(_f$id),
      data.dec(_f$body),
      reply: data.dec(_f$reply),
    );
  }

  @override
  final Function instantiate = _instantiate;

  static MessageDraft fromMap(Map<String, dynamic> map) {
    return ensureInitialized().decodeMap<MessageDraft>(map);
  }

  static MessageDraft fromJson(String json) {
    return ensureInitialized().decodeJson<MessageDraft>(json);
  }
}

mixin MessageDraftMappable {
  String toJson() {
    return MessageDraftMapper.ensureInitialized().encodeJson<MessageDraft>(
      this as MessageDraft,
    );
  }

  Map<String, dynamic> toMap() {
    return MessageDraftMapper.ensureInitialized().encodeMap<MessageDraft>(
      this as MessageDraft,
    );
  }

  MessageDraftCopyWith<MessageDraft, MessageDraft, MessageDraft> get copyWith =>
      _MessageDraftCopyWithImpl<MessageDraft, MessageDraft>(
        this as MessageDraft,
        $identity,
        $identity,
      );
  @override
  String toString() {
    return MessageDraftMapper.ensureInitialized().stringifyValue(
      this as MessageDraft,
    );
  }

  @override
  bool operator ==(Object other) {
    return MessageDraftMapper.ensureInitialized().equalsValue(
      this as MessageDraft,
      other,
    );
  }

  @override
  int get hashCode {
    return MessageDraftMapper.ensureInitialized().hashValue(
      this as MessageDraft,
    );
  }
}

extension MessageDraftValueCopy<$R, $Out>
    on ObjectCopyWith<$R, MessageDraft, $Out> {
  MessageDraftCopyWith<$R, MessageDraft, $Out> get $asMessageDraft =>
      $base.as((v, t, t2) => _MessageDraftCopyWithImpl<$R, $Out>(v, t, t2));
}

abstract class MessageDraftCopyWith<$R, $In extends MessageDraft, $Out>
    implements ClassCopyWith<$R, $In, $Out> {
  MessageReplyCopyWith<$R, MessageReply, MessageReply>? get reply;
  $R call({String? id, String? body, MessageReply? reply});
  MessageDraftCopyWith<$R2, $In, $Out2> $chain<$R2, $Out2>(Then<$Out2, $R2> t);
}

class _MessageDraftCopyWithImpl<$R, $Out>
    extends ClassCopyWithBase<$R, MessageDraft, $Out>
    implements MessageDraftCopyWith<$R, MessageDraft, $Out> {
  _MessageDraftCopyWithImpl(super.value, super.then, super.then2);

  @override
  late final ClassMapperBase<MessageDraft> $mapper =
      MessageDraftMapper.ensureInitialized();
  @override
  MessageReplyCopyWith<$R, MessageReply, MessageReply>? get reply =>
      $value.reply?.copyWith.$chain((v) => call(reply: v));
  @override
  $R call({String? id, String? body, Object? reply = $none}) => $apply(
    FieldCopyWithData({
      if (id != null) #id: id,
      if (body != null) #body: body,
      if (reply != $none) #reply: reply,
    }),
  );
  @override
  MessageDraft $make(CopyWithData data) => MessageDraft(
    data.get(#id, or: $value.id),
    data.get(#body, or: $value.body),
    reply: data.get(#reply, or: $value.reply),
  );

  @override
  MessageDraftCopyWith<$R2, MessageDraft, $Out2> $chain<$R2, $Out2>(
    Then<$Out2, $R2> t,
  ) => _MessageDraftCopyWithImpl<$R2, $Out2>($value, $cast, t);
}

class ForwardDraftMapper extends ClassMapperBase<ForwardDraft> {
  ForwardDraftMapper._();

  static ForwardDraftMapper? _instance;
  static ForwardDraftMapper ensureInitialized() {
    if (_instance == null) {
      MapperContainer.globals.use(_instance = ForwardDraftMapper._());
      MessageDraftMapper.ensureInitialized();
    }
    return _instance!;
  }

  @override
  final String id = 'ForwardDraft';

  static String _$conversationId(ForwardDraft v) => v.conversationId;
  static const Field<ForwardDraft, String> _f$conversationId = Field(
    'conversationId',
    _$conversationId,
  );
  static String _$sourceId(ForwardDraft v) => v.sourceId;
  static const Field<ForwardDraft, String> _f$sourceId = Field(
    'sourceId',
    _$sourceId,
  );
  static MessageDraft _$draft(ForwardDraft v) => v.draft;
  static const Field<ForwardDraft, MessageDraft> _f$draft = Field(
    'draft',
    _$draft,
  );

  @override
  final MappableFields<ForwardDraft> fields = const {
    #conversationId: _f$conversationId,
    #sourceId: _f$sourceId,
    #draft: _f$draft,
  };

  static ForwardDraft _instantiate(DecodingData data) {
    return ForwardDraft(
      data.dec(_f$conversationId),
      data.dec(_f$sourceId),
      data.dec(_f$draft),
    );
  }

  @override
  final Function instantiate = _instantiate;

  static ForwardDraft fromMap(Map<String, dynamic> map) {
    return ensureInitialized().decodeMap<ForwardDraft>(map);
  }

  static ForwardDraft fromJson(String json) {
    return ensureInitialized().decodeJson<ForwardDraft>(json);
  }
}

mixin ForwardDraftMappable {
  String toJson() {
    return ForwardDraftMapper.ensureInitialized().encodeJson<ForwardDraft>(
      this as ForwardDraft,
    );
  }

  Map<String, dynamic> toMap() {
    return ForwardDraftMapper.ensureInitialized().encodeMap<ForwardDraft>(
      this as ForwardDraft,
    );
  }

  ForwardDraftCopyWith<ForwardDraft, ForwardDraft, ForwardDraft> get copyWith =>
      _ForwardDraftCopyWithImpl<ForwardDraft, ForwardDraft>(
        this as ForwardDraft,
        $identity,
        $identity,
      );
  @override
  String toString() {
    return ForwardDraftMapper.ensureInitialized().stringifyValue(
      this as ForwardDraft,
    );
  }

  @override
  bool operator ==(Object other) {
    return ForwardDraftMapper.ensureInitialized().equalsValue(
      this as ForwardDraft,
      other,
    );
  }

  @override
  int get hashCode {
    return ForwardDraftMapper.ensureInitialized().hashValue(
      this as ForwardDraft,
    );
  }
}

extension ForwardDraftValueCopy<$R, $Out>
    on ObjectCopyWith<$R, ForwardDraft, $Out> {
  ForwardDraftCopyWith<$R, ForwardDraft, $Out> get $asForwardDraft =>
      $base.as((v, t, t2) => _ForwardDraftCopyWithImpl<$R, $Out>(v, t, t2));
}

abstract class ForwardDraftCopyWith<$R, $In extends ForwardDraft, $Out>
    implements ClassCopyWith<$R, $In, $Out> {
  MessageDraftCopyWith<$R, MessageDraft, MessageDraft> get draft;
  $R call({String? conversationId, String? sourceId, MessageDraft? draft});
  ForwardDraftCopyWith<$R2, $In, $Out2> $chain<$R2, $Out2>(Then<$Out2, $R2> t);
}

class _ForwardDraftCopyWithImpl<$R, $Out>
    extends ClassCopyWithBase<$R, ForwardDraft, $Out>
    implements ForwardDraftCopyWith<$R, ForwardDraft, $Out> {
  _ForwardDraftCopyWithImpl(super.value, super.then, super.then2);

  @override
  late final ClassMapperBase<ForwardDraft> $mapper =
      ForwardDraftMapper.ensureInitialized();
  @override
  MessageDraftCopyWith<$R, MessageDraft, MessageDraft> get draft =>
      $value.draft.copyWith.$chain((v) => call(draft: v));
  @override
  $R call({String? conversationId, String? sourceId, MessageDraft? draft}) =>
      $apply(
        FieldCopyWithData({
          if (conversationId != null) #conversationId: conversationId,
          if (sourceId != null) #sourceId: sourceId,
          if (draft != null) #draft: draft,
        }),
      );
  @override
  ForwardDraft $make(CopyWithData data) => ForwardDraft(
    data.get(#conversationId, or: $value.conversationId),
    data.get(#sourceId, or: $value.sourceId),
    data.get(#draft, or: $value.draft),
  );

  @override
  ForwardDraftCopyWith<$R2, ForwardDraft, $Out2> $chain<$R2, $Out2>(
    Then<$Out2, $R2> t,
  ) => _ForwardDraftCopyWithImpl<$R2, $Out2>($value, $cast, t);
}
