// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
// ignore_for_file: type=lint
// ignore_for_file: invalid_use_of_protected_member
// ignore_for_file: unused_element, unnecessary_cast, override_on_non_overriding_member
// ignore_for_file: strict_raw_type, inference_failure_on_untyped_parameter

part of 'direct_message.dart';

class DirectContactMapper extends ClassMapperBase<DirectContact> {
  DirectContactMapper._();

  static DirectContactMapper? _instance;
  static DirectContactMapper ensureInitialized() {
    if (_instance == null) {
      MapperContainer.globals.use(_instance = DirectContactMapper._());
    }
    return _instance!;
  }

  @override
  final String id = 'DirectContact';

  static String _$id(DirectContact v) => v.id;
  static const Field<DirectContact, String> _f$id = Field('id', _$id);
  static String _$name(DirectContact v) => v.name;
  static const Field<DirectContact, String> _f$name = Field('name', _$name);
  static String? _$avatarUrl(DirectContact v) => v.avatarUrl;
  static const Field<DirectContact, String> _f$avatarUrl = Field(
    'avatarUrl',
    _$avatarUrl,
  );

  @override
  final MappableFields<DirectContact> fields = const {
    #id: _f$id,
    #name: _f$name,
    #avatarUrl: _f$avatarUrl,
  };

  static DirectContact _instantiate(DecodingData data) {
    return DirectContact(
      data.dec(_f$id),
      data.dec(_f$name),
      data.dec(_f$avatarUrl),
    );
  }

  @override
  final Function instantiate = _instantiate;

  static DirectContact fromMap(Map<String, dynamic> map) {
    return ensureInitialized().decodeMap<DirectContact>(map);
  }

  static DirectContact fromJson(String json) {
    return ensureInitialized().decodeJson<DirectContact>(json);
  }
}

mixin DirectContactMappable {
  String toJson() {
    return DirectContactMapper.ensureInitialized().encodeJson<DirectContact>(
      this as DirectContact,
    );
  }

  Map<String, dynamic> toMap() {
    return DirectContactMapper.ensureInitialized().encodeMap<DirectContact>(
      this as DirectContact,
    );
  }

  DirectContactCopyWith<DirectContact, DirectContact, DirectContact>
  get copyWith => _DirectContactCopyWithImpl<DirectContact, DirectContact>(
    this as DirectContact,
    $identity,
    $identity,
  );
  @override
  String toString() {
    return DirectContactMapper.ensureInitialized().stringifyValue(
      this as DirectContact,
    );
  }

  @override
  bool operator ==(Object other) {
    return DirectContactMapper.ensureInitialized().equalsValue(
      this as DirectContact,
      other,
    );
  }

  @override
  int get hashCode {
    return DirectContactMapper.ensureInitialized().hashValue(
      this as DirectContact,
    );
  }
}

extension DirectContactValueCopy<$R, $Out>
    on ObjectCopyWith<$R, DirectContact, $Out> {
  DirectContactCopyWith<$R, DirectContact, $Out> get $asDirectContact =>
      $base.as((v, t, t2) => _DirectContactCopyWithImpl<$R, $Out>(v, t, t2));
}

abstract class DirectContactCopyWith<$R, $In extends DirectContact, $Out>
    implements ClassCopyWith<$R, $In, $Out> {
  $R call({String? id, String? name, String? avatarUrl});
  DirectContactCopyWith<$R2, $In, $Out2> $chain<$R2, $Out2>(Then<$Out2, $R2> t);
}

class _DirectContactCopyWithImpl<$R, $Out>
    extends ClassCopyWithBase<$R, DirectContact, $Out>
    implements DirectContactCopyWith<$R, DirectContact, $Out> {
  _DirectContactCopyWithImpl(super.value, super.then, super.then2);

  @override
  late final ClassMapperBase<DirectContact> $mapper =
      DirectContactMapper.ensureInitialized();
  @override
  $R call({String? id, String? name, Object? avatarUrl = $none}) => $apply(
    FieldCopyWithData({
      if (id != null) #id: id,
      if (name != null) #name: name,
      if (avatarUrl != $none) #avatarUrl: avatarUrl,
    }),
  );
  @override
  DirectContact $make(CopyWithData data) => DirectContact(
    data.get(#id, or: $value.id),
    data.get(#name, or: $value.name),
    data.get(#avatarUrl, or: $value.avatarUrl),
  );

  @override
  DirectContactCopyWith<$R2, DirectContact, $Out2> $chain<$R2, $Out2>(
    Then<$Out2, $R2> t,
  ) => _DirectContactCopyWithImpl<$R2, $Out2>($value, $cast, t);
}

class DirectConversationMapper extends ClassMapperBase<DirectConversation> {
  DirectConversationMapper._();

  static DirectConversationMapper? _instance;
  static DirectConversationMapper ensureInitialized() {
    if (_instance == null) {
      MapperContainer.globals.use(_instance = DirectConversationMapper._());
      DirectContactMapper.ensureInitialized();
    }
    return _instance!;
  }

  @override
  final String id = 'DirectConversation';

  static String _$id(DirectConversation v) => v.id;
  static const Field<DirectConversation, String> _f$id = Field('id', _$id);
  static DirectContact _$contact(DirectConversation v) => v.contact;
  static const Field<DirectConversation, DirectContact> _f$contact = Field(
    'contact',
    _$contact,
  );
  static String? _$preview(DirectConversation v) => v.preview;
  static const Field<DirectConversation, String> _f$preview = Field(
    'preview',
    _$preview,
  );
  static DateTime _$activityAt(DirectConversation v) => v.activityAt;
  static const Field<DirectConversation, DateTime> _f$activityAt = Field(
    'activityAt',
    _$activityAt,
  );
  static int _$unreadCount(DirectConversation v) => v.unreadCount;
  static const Field<DirectConversation, int> _f$unreadCount = Field(
    'unreadCount',
    _$unreadCount,
  );
  static String? _$previewContentType(DirectConversation v) =>
      v.previewContentType;
  static const Field<DirectConversation, String> _f$previewContentType = Field(
    'previewContentType',
    _$previewContentType,
    opt: true,
  );
  static bool _$isGroup(DirectConversation v) => v.isGroup;
  static const Field<DirectConversation, bool> _f$isGroup = Field(
    'isGroup',
    _$isGroup,
    opt: true,
    def: false,
  );

  @override
  final MappableFields<DirectConversation> fields = const {
    #id: _f$id,
    #contact: _f$contact,
    #preview: _f$preview,
    #activityAt: _f$activityAt,
    #unreadCount: _f$unreadCount,
    #previewContentType: _f$previewContentType,
    #isGroup: _f$isGroup,
  };

  static DirectConversation _instantiate(DecodingData data) {
    return DirectConversation(
      data.dec(_f$id),
      data.dec(_f$contact),
      data.dec(_f$preview),
      data.dec(_f$activityAt),
      data.dec(_f$unreadCount),
      previewContentType: data.dec(_f$previewContentType),
      isGroup: data.dec(_f$isGroup),
    );
  }

  @override
  final Function instantiate = _instantiate;

  static DirectConversation fromMap(Map<String, dynamic> map) {
    return ensureInitialized().decodeMap<DirectConversation>(map);
  }

  static DirectConversation fromJson(String json) {
    return ensureInitialized().decodeJson<DirectConversation>(json);
  }
}

mixin DirectConversationMappable {
  String toJson() {
    return DirectConversationMapper.ensureInitialized()
        .encodeJson<DirectConversation>(this as DirectConversation);
  }

  Map<String, dynamic> toMap() {
    return DirectConversationMapper.ensureInitialized()
        .encodeMap<DirectConversation>(this as DirectConversation);
  }

  DirectConversationCopyWith<
    DirectConversation,
    DirectConversation,
    DirectConversation
  >
  get copyWith =>
      _DirectConversationCopyWithImpl<DirectConversation, DirectConversation>(
        this as DirectConversation,
        $identity,
        $identity,
      );
  @override
  String toString() {
    return DirectConversationMapper.ensureInitialized().stringifyValue(
      this as DirectConversation,
    );
  }

  @override
  bool operator ==(Object other) {
    return DirectConversationMapper.ensureInitialized().equalsValue(
      this as DirectConversation,
      other,
    );
  }

  @override
  int get hashCode {
    return DirectConversationMapper.ensureInitialized().hashValue(
      this as DirectConversation,
    );
  }
}

extension DirectConversationValueCopy<$R, $Out>
    on ObjectCopyWith<$R, DirectConversation, $Out> {
  DirectConversationCopyWith<$R, DirectConversation, $Out>
  get $asDirectConversation => $base.as(
    (v, t, t2) => _DirectConversationCopyWithImpl<$R, $Out>(v, t, t2),
  );
}

abstract class DirectConversationCopyWith<
  $R,
  $In extends DirectConversation,
  $Out
>
    implements ClassCopyWith<$R, $In, $Out> {
  DirectContactCopyWith<$R, DirectContact, DirectContact> get contact;
  $R call({
    String? id,
    DirectContact? contact,
    String? preview,
    DateTime? activityAt,
    int? unreadCount,
    String? previewContentType,
    bool? isGroup,
  });
  DirectConversationCopyWith<$R2, $In, $Out2> $chain<$R2, $Out2>(
    Then<$Out2, $R2> t,
  );
}

class _DirectConversationCopyWithImpl<$R, $Out>
    extends ClassCopyWithBase<$R, DirectConversation, $Out>
    implements DirectConversationCopyWith<$R, DirectConversation, $Out> {
  _DirectConversationCopyWithImpl(super.value, super.then, super.then2);

  @override
  late final ClassMapperBase<DirectConversation> $mapper =
      DirectConversationMapper.ensureInitialized();
  @override
  DirectContactCopyWith<$R, DirectContact, DirectContact> get contact =>
      $value.contact.copyWith.$chain((v) => call(contact: v));
  @override
  $R call({
    String? id,
    DirectContact? contact,
    Object? preview = $none,
    DateTime? activityAt,
    int? unreadCount,
    Object? previewContentType = $none,
    bool? isGroup,
  }) => $apply(
    FieldCopyWithData({
      if (id != null) #id: id,
      if (contact != null) #contact: contact,
      if (preview != $none) #preview: preview,
      if (activityAt != null) #activityAt: activityAt,
      if (unreadCount != null) #unreadCount: unreadCount,
      if (previewContentType != $none) #previewContentType: previewContentType,
      if (isGroup != null) #isGroup: isGroup,
    }),
  );
  @override
  DirectConversation $make(CopyWithData data) => DirectConversation(
    data.get(#id, or: $value.id),
    data.get(#contact, or: $value.contact),
    data.get(#preview, or: $value.preview),
    data.get(#activityAt, or: $value.activityAt),
    data.get(#unreadCount, or: $value.unreadCount),
    previewContentType: data.get(
      #previewContentType,
      or: $value.previewContentType,
    ),
    isGroup: data.get(#isGroup, or: $value.isGroup),
  );

  @override
  DirectConversationCopyWith<$R2, DirectConversation, $Out2> $chain<$R2, $Out2>(
    Then<$Out2, $R2> t,
  ) => _DirectConversationCopyWithImpl<$R2, $Out2>($value, $cast, t);
}

class DirectAttachmentMapper extends ClassMapperBase<DirectAttachment> {
  DirectAttachmentMapper._();

  static DirectAttachmentMapper? _instance;
  static DirectAttachmentMapper ensureInitialized() {
    if (_instance == null) {
      MapperContainer.globals.use(_instance = DirectAttachmentMapper._());
    }
    return _instance!;
  }

  @override
  final String id = 'DirectAttachment';

  static String _$objectPath(DirectAttachment v) => v.objectPath;
  static const Field<DirectAttachment, String> _f$objectPath = Field(
    'objectPath',
    _$objectPath,
  );
  static String _$fileName(DirectAttachment v) => v.fileName;
  static const Field<DirectAttachment, String> _f$fileName = Field(
    'fileName',
    _$fileName,
  );
  static String _$contentType(DirectAttachment v) => v.contentType;
  static const Field<DirectAttachment, String> _f$contentType = Field(
    'contentType',
    _$contentType,
  );
  static int _$sizeBytes(DirectAttachment v) => v.sizeBytes;
  static const Field<DirectAttachment, int> _f$sizeBytes = Field(
    'sizeBytes',
    _$sizeBytes,
  );
  static int? _$width(DirectAttachment v) => v.width;
  static const Field<DirectAttachment, int> _f$width = Field(
    'width',
    _$width,
    opt: true,
  );
  static int? _$height(DirectAttachment v) => v.height;
  static const Field<DirectAttachment, int> _f$height = Field(
    'height',
    _$height,
    opt: true,
  );
  static String? _$preview(DirectAttachment v) => v.preview;
  static const Field<DirectAttachment, String> _f$preview = Field(
    'preview',
    _$preview,
    opt: true,
  );

  @override
  final MappableFields<DirectAttachment> fields = const {
    #objectPath: _f$objectPath,
    #fileName: _f$fileName,
    #contentType: _f$contentType,
    #sizeBytes: _f$sizeBytes,
    #width: _f$width,
    #height: _f$height,
    #preview: _f$preview,
  };

  static DirectAttachment _instantiate(DecodingData data) {
    return DirectAttachment(
      objectPath: data.dec(_f$objectPath),
      fileName: data.dec(_f$fileName),
      contentType: data.dec(_f$contentType),
      sizeBytes: data.dec(_f$sizeBytes),
      width: data.dec(_f$width),
      height: data.dec(_f$height),
      preview: data.dec(_f$preview),
    );
  }

  @override
  final Function instantiate = _instantiate;

  static DirectAttachment fromMap(Map<String, dynamic> map) {
    return ensureInitialized().decodeMap<DirectAttachment>(map);
  }

  static DirectAttachment fromJson(String json) {
    return ensureInitialized().decodeJson<DirectAttachment>(json);
  }
}

mixin DirectAttachmentMappable {
  String toJson() {
    return DirectAttachmentMapper.ensureInitialized()
        .encodeJson<DirectAttachment>(this as DirectAttachment);
  }

  Map<String, dynamic> toMap() {
    return DirectAttachmentMapper.ensureInitialized()
        .encodeMap<DirectAttachment>(this as DirectAttachment);
  }

  DirectAttachmentCopyWith<DirectAttachment, DirectAttachment, DirectAttachment>
  get copyWith =>
      _DirectAttachmentCopyWithImpl<DirectAttachment, DirectAttachment>(
        this as DirectAttachment,
        $identity,
        $identity,
      );
  @override
  String toString() {
    return DirectAttachmentMapper.ensureInitialized().stringifyValue(
      this as DirectAttachment,
    );
  }

  @override
  bool operator ==(Object other) {
    return DirectAttachmentMapper.ensureInitialized().equalsValue(
      this as DirectAttachment,
      other,
    );
  }

  @override
  int get hashCode {
    return DirectAttachmentMapper.ensureInitialized().hashValue(
      this as DirectAttachment,
    );
  }
}

extension DirectAttachmentValueCopy<$R, $Out>
    on ObjectCopyWith<$R, DirectAttachment, $Out> {
  DirectAttachmentCopyWith<$R, DirectAttachment, $Out>
  get $asDirectAttachment =>
      $base.as((v, t, t2) => _DirectAttachmentCopyWithImpl<$R, $Out>(v, t, t2));
}

abstract class DirectAttachmentCopyWith<$R, $In extends DirectAttachment, $Out>
    implements ClassCopyWith<$R, $In, $Out> {
  $R call({
    String? objectPath,
    String? fileName,
    String? contentType,
    int? sizeBytes,
    int? width,
    int? height,
    String? preview,
  });
  DirectAttachmentCopyWith<$R2, $In, $Out2> $chain<$R2, $Out2>(
    Then<$Out2, $R2> t,
  );
}

class _DirectAttachmentCopyWithImpl<$R, $Out>
    extends ClassCopyWithBase<$R, DirectAttachment, $Out>
    implements DirectAttachmentCopyWith<$R, DirectAttachment, $Out> {
  _DirectAttachmentCopyWithImpl(super.value, super.then, super.then2);

  @override
  late final ClassMapperBase<DirectAttachment> $mapper =
      DirectAttachmentMapper.ensureInitialized();
  @override
  $R call({
    String? objectPath,
    String? fileName,
    String? contentType,
    int? sizeBytes,
    Object? width = $none,
    Object? height = $none,
    Object? preview = $none,
  }) => $apply(
    FieldCopyWithData({
      if (objectPath != null) #objectPath: objectPath,
      if (fileName != null) #fileName: fileName,
      if (contentType != null) #contentType: contentType,
      if (sizeBytes != null) #sizeBytes: sizeBytes,
      if (width != $none) #width: width,
      if (height != $none) #height: height,
      if (preview != $none) #preview: preview,
    }),
  );
  @override
  DirectAttachment $make(CopyWithData data) => DirectAttachment(
    objectPath: data.get(#objectPath, or: $value.objectPath),
    fileName: data.get(#fileName, or: $value.fileName),
    contentType: data.get(#contentType, or: $value.contentType),
    sizeBytes: data.get(#sizeBytes, or: $value.sizeBytes),
    width: data.get(#width, or: $value.width),
    height: data.get(#height, or: $value.height),
    preview: data.get(#preview, or: $value.preview),
  );

  @override
  DirectAttachmentCopyWith<$R2, DirectAttachment, $Out2> $chain<$R2, $Out2>(
    Then<$Out2, $R2> t,
  ) => _DirectAttachmentCopyWithImpl<$R2, $Out2>($value, $cast, t);
}

class DirectMessageMapper extends ClassMapperBase<DirectMessage> {
  DirectMessageMapper._();

  static DirectMessageMapper? _instance;
  static DirectMessageMapper ensureInitialized() {
    if (_instance == null) {
      MapperContainer.globals.use(_instance = DirectMessageMapper._());
      MessageReplyMapper.ensureInitialized();
      MessageReactionMapper.ensureInitialized();
      DirectAttachmentMapper.ensureInitialized();
    }
    return _instance!;
  }

  @override
  final String id = 'DirectMessage';

  static String _$id(DirectMessage v) => v.id;
  static const Field<DirectMessage, String> _f$id = Field('id', _$id);
  static int _$sequence(DirectMessage v) => v.sequence;
  static const Field<DirectMessage, int> _f$sequence = Field(
    'sequence',
    _$sequence,
  );
  static String _$senderId(DirectMessage v) => v.senderId;
  static const Field<DirectMessage, String> _f$senderId = Field(
    'senderId',
    _$senderId,
  );
  static String _$body(DirectMessage v) => v.body;
  static const Field<DirectMessage, String> _f$body = Field('body', _$body);
  static DateTime _$sentAt(DirectMessage v) => v.sentAt;
  static const Field<DirectMessage, DateTime> _f$sentAt = Field(
    'sentAt',
    _$sentAt,
  );
  static MessageReply? _$reply(DirectMessage v) => v.reply;
  static const Field<DirectMessage, MessageReply> _f$reply = Field(
    'reply',
    _$reply,
    opt: true,
  );
  static List<MessageReaction> _$reactions(DirectMessage v) => v.reactions;
  static const Field<DirectMessage, List<MessageReaction>> _f$reactions = Field(
    'reactions',
    _$reactions,
    opt: true,
    def: const [],
  );
  static bool _$deleted(DirectMessage v) => v.deleted;
  static const Field<DirectMessage, bool> _f$deleted = Field(
    'deleted',
    _$deleted,
    opt: true,
    def: false,
  );
  static DateTime? _$editedAt(DirectMessage v) => v.editedAt;
  static const Field<DirectMessage, DateTime> _f$editedAt = Field(
    'editedAt',
    _$editedAt,
    opt: true,
  );
  static String? _$forwardedFrom(DirectMessage v) => v.forwardedFrom;
  static const Field<DirectMessage, String> _f$forwardedFrom = Field(
    'forwardedFrom',
    _$forwardedFrom,
    opt: true,
  );
  static DirectAttachment? _$attachment(DirectMessage v) => v.attachment;
  static const Field<DirectMessage, DirectAttachment> _f$attachment = Field(
    'attachment',
    _$attachment,
    opt: true,
  );

  @override
  final MappableFields<DirectMessage> fields = const {
    #id: _f$id,
    #sequence: _f$sequence,
    #senderId: _f$senderId,
    #body: _f$body,
    #sentAt: _f$sentAt,
    #reply: _f$reply,
    #reactions: _f$reactions,
    #deleted: _f$deleted,
    #editedAt: _f$editedAt,
    #forwardedFrom: _f$forwardedFrom,
    #attachment: _f$attachment,
  };

  static DirectMessage _instantiate(DecodingData data) {
    return DirectMessage(
      data.dec(_f$id),
      data.dec(_f$sequence),
      data.dec(_f$senderId),
      data.dec(_f$body),
      data.dec(_f$sentAt),
      reply: data.dec(_f$reply),
      reactions: data.dec(_f$reactions),
      deleted: data.dec(_f$deleted),
      editedAt: data.dec(_f$editedAt),
      forwardedFrom: data.dec(_f$forwardedFrom),
      attachment: data.dec(_f$attachment),
    );
  }

  @override
  final Function instantiate = _instantiate;

  static DirectMessage fromMap(Map<String, dynamic> map) {
    return ensureInitialized().decodeMap<DirectMessage>(map);
  }

  static DirectMessage fromJson(String json) {
    return ensureInitialized().decodeJson<DirectMessage>(json);
  }
}

mixin DirectMessageMappable {
  String toJson() {
    return DirectMessageMapper.ensureInitialized().encodeJson<DirectMessage>(
      this as DirectMessage,
    );
  }

  Map<String, dynamic> toMap() {
    return DirectMessageMapper.ensureInitialized().encodeMap<DirectMessage>(
      this as DirectMessage,
    );
  }

  DirectMessageCopyWith<DirectMessage, DirectMessage, DirectMessage>
  get copyWith => _DirectMessageCopyWithImpl<DirectMessage, DirectMessage>(
    this as DirectMessage,
    $identity,
    $identity,
  );
  @override
  String toString() {
    return DirectMessageMapper.ensureInitialized().stringifyValue(
      this as DirectMessage,
    );
  }

  @override
  bool operator ==(Object other) {
    return DirectMessageMapper.ensureInitialized().equalsValue(
      this as DirectMessage,
      other,
    );
  }

  @override
  int get hashCode {
    return DirectMessageMapper.ensureInitialized().hashValue(
      this as DirectMessage,
    );
  }
}

extension DirectMessageValueCopy<$R, $Out>
    on ObjectCopyWith<$R, DirectMessage, $Out> {
  DirectMessageCopyWith<$R, DirectMessage, $Out> get $asDirectMessage =>
      $base.as((v, t, t2) => _DirectMessageCopyWithImpl<$R, $Out>(v, t, t2));
}

abstract class DirectMessageCopyWith<$R, $In extends DirectMessage, $Out>
    implements ClassCopyWith<$R, $In, $Out> {
  MessageReplyCopyWith<$R, MessageReply, MessageReply>? get reply;
  ListCopyWith<
    $R,
    MessageReaction,
    MessageReactionCopyWith<$R, MessageReaction, MessageReaction>
  >
  get reactions;
  DirectAttachmentCopyWith<$R, DirectAttachment, DirectAttachment>?
  get attachment;
  $R call({
    String? id,
    int? sequence,
    String? senderId,
    String? body,
    DateTime? sentAt,
    MessageReply? reply,
    List<MessageReaction>? reactions,
    bool? deleted,
    DateTime? editedAt,
    String? forwardedFrom,
    DirectAttachment? attachment,
  });
  DirectMessageCopyWith<$R2, $In, $Out2> $chain<$R2, $Out2>(Then<$Out2, $R2> t);
}

class _DirectMessageCopyWithImpl<$R, $Out>
    extends ClassCopyWithBase<$R, DirectMessage, $Out>
    implements DirectMessageCopyWith<$R, DirectMessage, $Out> {
  _DirectMessageCopyWithImpl(super.value, super.then, super.then2);

  @override
  late final ClassMapperBase<DirectMessage> $mapper =
      DirectMessageMapper.ensureInitialized();
  @override
  MessageReplyCopyWith<$R, MessageReply, MessageReply>? get reply =>
      $value.reply?.copyWith.$chain((v) => call(reply: v));
  @override
  ListCopyWith<
    $R,
    MessageReaction,
    MessageReactionCopyWith<$R, MessageReaction, MessageReaction>
  >
  get reactions => ListCopyWith(
    $value.reactions,
    (v, t) => v.copyWith.$chain(t),
    (v) => call(reactions: v),
  );
  @override
  DirectAttachmentCopyWith<$R, DirectAttachment, DirectAttachment>?
  get attachment =>
      $value.attachment?.copyWith.$chain((v) => call(attachment: v));
  @override
  $R call({
    String? id,
    int? sequence,
    String? senderId,
    String? body,
    DateTime? sentAt,
    Object? reply = $none,
    List<MessageReaction>? reactions,
    bool? deleted,
    Object? editedAt = $none,
    Object? forwardedFrom = $none,
    Object? attachment = $none,
  }) => $apply(
    FieldCopyWithData({
      if (id != null) #id: id,
      if (sequence != null) #sequence: sequence,
      if (senderId != null) #senderId: senderId,
      if (body != null) #body: body,
      if (sentAt != null) #sentAt: sentAt,
      if (reply != $none) #reply: reply,
      if (reactions != null) #reactions: reactions,
      if (deleted != null) #deleted: deleted,
      if (editedAt != $none) #editedAt: editedAt,
      if (forwardedFrom != $none) #forwardedFrom: forwardedFrom,
      if (attachment != $none) #attachment: attachment,
    }),
  );
  @override
  DirectMessage $make(CopyWithData data) => DirectMessage(
    data.get(#id, or: $value.id),
    data.get(#sequence, or: $value.sequence),
    data.get(#senderId, or: $value.senderId),
    data.get(#body, or: $value.body),
    data.get(#sentAt, or: $value.sentAt),
    reply: data.get(#reply, or: $value.reply),
    reactions: data.get(#reactions, or: $value.reactions),
    deleted: data.get(#deleted, or: $value.deleted),
    editedAt: data.get(#editedAt, or: $value.editedAt),
    forwardedFrom: data.get(#forwardedFrom, or: $value.forwardedFrom),
    attachment: data.get(#attachment, or: $value.attachment),
  );

  @override
  DirectMessageCopyWith<$R2, DirectMessage, $Out2> $chain<$R2, $Out2>(
    Then<$Out2, $R2> t,
  ) => _DirectMessageCopyWithImpl<$R2, $Out2>($value, $cast, t);
}

class MessageReplyMapper extends ClassMapperBase<MessageReply> {
  MessageReplyMapper._();

  static MessageReplyMapper? _instance;
  static MessageReplyMapper ensureInitialized() {
    if (_instance == null) {
      MapperContainer.globals.use(_instance = MessageReplyMapper._());
    }
    return _instance!;
  }

  @override
  final String id = 'MessageReply';

  static String _$id(MessageReply v) => v.id;
  static const Field<MessageReply, String> _f$id = Field('id', _$id);
  static int _$sequence(MessageReply v) => v.sequence;
  static const Field<MessageReply, int> _f$sequence = Field(
    'sequence',
    _$sequence,
  );
  static String _$senderId(MessageReply v) => v.senderId;
  static const Field<MessageReply, String> _f$senderId = Field(
    'senderId',
    _$senderId,
  );
  static String _$body(MessageReply v) => v.body;
  static const Field<MessageReply, String> _f$body = Field('body', _$body);
  static bool _$deleted(MessageReply v) => v.deleted;
  static const Field<MessageReply, bool> _f$deleted = Field(
    'deleted',
    _$deleted,
    opt: true,
    def: false,
  );

  @override
  final MappableFields<MessageReply> fields = const {
    #id: _f$id,
    #sequence: _f$sequence,
    #senderId: _f$senderId,
    #body: _f$body,
    #deleted: _f$deleted,
  };

  static MessageReply _instantiate(DecodingData data) {
    return MessageReply(
      data.dec(_f$id),
      data.dec(_f$sequence),
      data.dec(_f$senderId),
      data.dec(_f$body),
      deleted: data.dec(_f$deleted),
    );
  }

  @override
  final Function instantiate = _instantiate;

  static MessageReply fromMap(Map<String, dynamic> map) {
    return ensureInitialized().decodeMap<MessageReply>(map);
  }

  static MessageReply fromJson(String json) {
    return ensureInitialized().decodeJson<MessageReply>(json);
  }
}

mixin MessageReplyMappable {
  String toJson() {
    return MessageReplyMapper.ensureInitialized().encodeJson<MessageReply>(
      this as MessageReply,
    );
  }

  Map<String, dynamic> toMap() {
    return MessageReplyMapper.ensureInitialized().encodeMap<MessageReply>(
      this as MessageReply,
    );
  }

  MessageReplyCopyWith<MessageReply, MessageReply, MessageReply> get copyWith =>
      _MessageReplyCopyWithImpl<MessageReply, MessageReply>(
        this as MessageReply,
        $identity,
        $identity,
      );
  @override
  String toString() {
    return MessageReplyMapper.ensureInitialized().stringifyValue(
      this as MessageReply,
    );
  }

  @override
  bool operator ==(Object other) {
    return MessageReplyMapper.ensureInitialized().equalsValue(
      this as MessageReply,
      other,
    );
  }

  @override
  int get hashCode {
    return MessageReplyMapper.ensureInitialized().hashValue(
      this as MessageReply,
    );
  }
}

extension MessageReplyValueCopy<$R, $Out>
    on ObjectCopyWith<$R, MessageReply, $Out> {
  MessageReplyCopyWith<$R, MessageReply, $Out> get $asMessageReply =>
      $base.as((v, t, t2) => _MessageReplyCopyWithImpl<$R, $Out>(v, t, t2));
}

abstract class MessageReplyCopyWith<$R, $In extends MessageReply, $Out>
    implements ClassCopyWith<$R, $In, $Out> {
  $R call({
    String? id,
    int? sequence,
    String? senderId,
    String? body,
    bool? deleted,
  });
  MessageReplyCopyWith<$R2, $In, $Out2> $chain<$R2, $Out2>(Then<$Out2, $R2> t);
}

class _MessageReplyCopyWithImpl<$R, $Out>
    extends ClassCopyWithBase<$R, MessageReply, $Out>
    implements MessageReplyCopyWith<$R, MessageReply, $Out> {
  _MessageReplyCopyWithImpl(super.value, super.then, super.then2);

  @override
  late final ClassMapperBase<MessageReply> $mapper =
      MessageReplyMapper.ensureInitialized();
  @override
  $R call({
    String? id,
    int? sequence,
    String? senderId,
    String? body,
    bool? deleted,
  }) => $apply(
    FieldCopyWithData({
      if (id != null) #id: id,
      if (sequence != null) #sequence: sequence,
      if (senderId != null) #senderId: senderId,
      if (body != null) #body: body,
      if (deleted != null) #deleted: deleted,
    }),
  );
  @override
  MessageReply $make(CopyWithData data) => MessageReply(
    data.get(#id, or: $value.id),
    data.get(#sequence, or: $value.sequence),
    data.get(#senderId, or: $value.senderId),
    data.get(#body, or: $value.body),
    deleted: data.get(#deleted, or: $value.deleted),
  );

  @override
  MessageReplyCopyWith<$R2, MessageReply, $Out2> $chain<$R2, $Out2>(
    Then<$Out2, $R2> t,
  ) => _MessageReplyCopyWithImpl<$R2, $Out2>($value, $cast, t);
}

class MessageReactionMapper extends ClassMapperBase<MessageReaction> {
  MessageReactionMapper._();

  static MessageReactionMapper? _instance;
  static MessageReactionMapper ensureInitialized() {
    if (_instance == null) {
      MapperContainer.globals.use(_instance = MessageReactionMapper._());
    }
    return _instance!;
  }

  @override
  final String id = 'MessageReaction';

  static String _$messageId(MessageReaction v) => v.messageId;
  static const Field<MessageReaction, String> _f$messageId = Field(
    'messageId',
    _$messageId,
  );
  static String _$emoji(MessageReaction v) => v.emoji;
  static const Field<MessageReaction, String> _f$emoji = Field(
    'emoji',
    _$emoji,
  );
  static int _$count(MessageReaction v) => v.count;
  static const Field<MessageReaction, int> _f$count = Field('count', _$count);
  static bool _$selected(MessageReaction v) => v.selected;
  static const Field<MessageReaction, bool> _f$selected = Field(
    'selected',
    _$selected,
  );

  @override
  final MappableFields<MessageReaction> fields = const {
    #messageId: _f$messageId,
    #emoji: _f$emoji,
    #count: _f$count,
    #selected: _f$selected,
  };

  static MessageReaction _instantiate(DecodingData data) {
    return MessageReaction(
      data.dec(_f$messageId),
      data.dec(_f$emoji),
      data.dec(_f$count),
      data.dec(_f$selected),
    );
  }

  @override
  final Function instantiate = _instantiate;

  static MessageReaction fromMap(Map<String, dynamic> map) {
    return ensureInitialized().decodeMap<MessageReaction>(map);
  }

  static MessageReaction fromJson(String json) {
    return ensureInitialized().decodeJson<MessageReaction>(json);
  }
}

mixin MessageReactionMappable {
  String toJson() {
    return MessageReactionMapper.ensureInitialized()
        .encodeJson<MessageReaction>(this as MessageReaction);
  }

  Map<String, dynamic> toMap() {
    return MessageReactionMapper.ensureInitialized().encodeMap<MessageReaction>(
      this as MessageReaction,
    );
  }

  MessageReactionCopyWith<MessageReaction, MessageReaction, MessageReaction>
  get copyWith =>
      _MessageReactionCopyWithImpl<MessageReaction, MessageReaction>(
        this as MessageReaction,
        $identity,
        $identity,
      );
  @override
  String toString() {
    return MessageReactionMapper.ensureInitialized().stringifyValue(
      this as MessageReaction,
    );
  }

  @override
  bool operator ==(Object other) {
    return MessageReactionMapper.ensureInitialized().equalsValue(
      this as MessageReaction,
      other,
    );
  }

  @override
  int get hashCode {
    return MessageReactionMapper.ensureInitialized().hashValue(
      this as MessageReaction,
    );
  }
}

extension MessageReactionValueCopy<$R, $Out>
    on ObjectCopyWith<$R, MessageReaction, $Out> {
  MessageReactionCopyWith<$R, MessageReaction, $Out> get $asMessageReaction =>
      $base.as((v, t, t2) => _MessageReactionCopyWithImpl<$R, $Out>(v, t, t2));
}

abstract class MessageReactionCopyWith<$R, $In extends MessageReaction, $Out>
    implements ClassCopyWith<$R, $In, $Out> {
  $R call({String? messageId, String? emoji, int? count, bool? selected});
  MessageReactionCopyWith<$R2, $In, $Out2> $chain<$R2, $Out2>(
    Then<$Out2, $R2> t,
  );
}

class _MessageReactionCopyWithImpl<$R, $Out>
    extends ClassCopyWithBase<$R, MessageReaction, $Out>
    implements MessageReactionCopyWith<$R, MessageReaction, $Out> {
  _MessageReactionCopyWithImpl(super.value, super.then, super.then2);

  @override
  late final ClassMapperBase<MessageReaction> $mapper =
      MessageReactionMapper.ensureInitialized();
  @override
  $R call({String? messageId, String? emoji, int? count, bool? selected}) =>
      $apply(
        FieldCopyWithData({
          if (messageId != null) #messageId: messageId,
          if (emoji != null) #emoji: emoji,
          if (count != null) #count: count,
          if (selected != null) #selected: selected,
        }),
      );
  @override
  MessageReaction $make(CopyWithData data) => MessageReaction(
    data.get(#messageId, or: $value.messageId),
    data.get(#emoji, or: $value.emoji),
    data.get(#count, or: $value.count),
    data.get(#selected, or: $value.selected),
  );

  @override
  MessageReactionCopyWith<$R2, MessageReaction, $Out2> $chain<$R2, $Out2>(
    Then<$Out2, $R2> t,
  ) => _MessageReactionCopyWithImpl<$R2, $Out2>($value, $cast, t);
}

class FailedReactionMapper extends ClassMapperBase<FailedReaction> {
  FailedReactionMapper._();

  static FailedReactionMapper? _instance;
  static FailedReactionMapper ensureInitialized() {
    if (_instance == null) {
      MapperContainer.globals.use(_instance = FailedReactionMapper._());
    }
    return _instance!;
  }

  @override
  final String id = 'FailedReaction';

  static String _$messageId(FailedReaction v) => v.messageId;
  static const Field<FailedReaction, String> _f$messageId = Field(
    'messageId',
    _$messageId,
  );
  static String _$emoji(FailedReaction v) => v.emoji;
  static const Field<FailedReaction, String> _f$emoji = Field('emoji', _$emoji);
  static bool _$selected(FailedReaction v) => v.selected;
  static const Field<FailedReaction, bool> _f$selected = Field(
    'selected',
    _$selected,
  );

  @override
  final MappableFields<FailedReaction> fields = const {
    #messageId: _f$messageId,
    #emoji: _f$emoji,
    #selected: _f$selected,
  };

  static FailedReaction _instantiate(DecodingData data) {
    return FailedReaction(
      data.dec(_f$messageId),
      data.dec(_f$emoji),
      data.dec(_f$selected),
    );
  }

  @override
  final Function instantiate = _instantiate;

  static FailedReaction fromMap(Map<String, dynamic> map) {
    return ensureInitialized().decodeMap<FailedReaction>(map);
  }

  static FailedReaction fromJson(String json) {
    return ensureInitialized().decodeJson<FailedReaction>(json);
  }
}

mixin FailedReactionMappable {
  String toJson() {
    return FailedReactionMapper.ensureInitialized().encodeJson<FailedReaction>(
      this as FailedReaction,
    );
  }

  Map<String, dynamic> toMap() {
    return FailedReactionMapper.ensureInitialized().encodeMap<FailedReaction>(
      this as FailedReaction,
    );
  }

  FailedReactionCopyWith<FailedReaction, FailedReaction, FailedReaction>
  get copyWith => _FailedReactionCopyWithImpl<FailedReaction, FailedReaction>(
    this as FailedReaction,
    $identity,
    $identity,
  );
  @override
  String toString() {
    return FailedReactionMapper.ensureInitialized().stringifyValue(
      this as FailedReaction,
    );
  }

  @override
  bool operator ==(Object other) {
    return FailedReactionMapper.ensureInitialized().equalsValue(
      this as FailedReaction,
      other,
    );
  }

  @override
  int get hashCode {
    return FailedReactionMapper.ensureInitialized().hashValue(
      this as FailedReaction,
    );
  }
}

extension FailedReactionValueCopy<$R, $Out>
    on ObjectCopyWith<$R, FailedReaction, $Out> {
  FailedReactionCopyWith<$R, FailedReaction, $Out> get $asFailedReaction =>
      $base.as((v, t, t2) => _FailedReactionCopyWithImpl<$R, $Out>(v, t, t2));
}

abstract class FailedReactionCopyWith<$R, $In extends FailedReaction, $Out>
    implements ClassCopyWith<$R, $In, $Out> {
  $R call({String? messageId, String? emoji, bool? selected});
  FailedReactionCopyWith<$R2, $In, $Out2> $chain<$R2, $Out2>(
    Then<$Out2, $R2> t,
  );
}

class _FailedReactionCopyWithImpl<$R, $Out>
    extends ClassCopyWithBase<$R, FailedReaction, $Out>
    implements FailedReactionCopyWith<$R, FailedReaction, $Out> {
  _FailedReactionCopyWithImpl(super.value, super.then, super.then2);

  @override
  late final ClassMapperBase<FailedReaction> $mapper =
      FailedReactionMapper.ensureInitialized();
  @override
  $R call({String? messageId, String? emoji, bool? selected}) => $apply(
    FieldCopyWithData({
      if (messageId != null) #messageId: messageId,
      if (emoji != null) #emoji: emoji,
      if (selected != null) #selected: selected,
    }),
  );
  @override
  FailedReaction $make(CopyWithData data) => FailedReaction(
    data.get(#messageId, or: $value.messageId),
    data.get(#emoji, or: $value.emoji),
    data.get(#selected, or: $value.selected),
  );

  @override
  FailedReactionCopyWith<$R2, FailedReaction, $Out2> $chain<$R2, $Out2>(
    Then<$Out2, $R2> t,
  ) => _FailedReactionCopyWithImpl<$R2, $Out2>($value, $cast, t);
}

