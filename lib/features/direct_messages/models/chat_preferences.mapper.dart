// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
// ignore_for_file: type=lint
// ignore_for_file: invalid_use_of_protected_member
// ignore_for_file: unused_element, unnecessary_cast, override_on_non_overriding_member
// ignore_for_file: strict_raw_type, inference_failure_on_untyped_parameter

part of 'chat_preferences.dart';

class ChatPreferencesMapper extends ClassMapperBase<ChatPreferences> {
  ChatPreferencesMapper._();

  static ChatPreferencesMapper? _instance;
  static ChatPreferencesMapper ensureInitialized() {
    if (_instance == null) {
      MapperContainer.globals.use(_instance = ChatPreferencesMapper._());
      MessageReplyMapper.ensureInitialized();
    }
    return _instance!;
  }

  @override
  final String id = 'ChatPreferences';

  static String _$folder(ChatPreferences v) => v.folder;
  static const Field<ChatPreferences, String> _f$folder = Field(
    'folder',
    _$folder,
    opt: true,
    def: "",
  );
  static String _$draft(ChatPreferences v) => v.draft;
  static const Field<ChatPreferences, String> _f$draft = Field(
    'draft',
    _$draft,
    opt: true,
    def: '',
  );
  static MessageReply? _$reply(ChatPreferences v) => v.reply;
  static const Field<ChatPreferences, MessageReply> _f$reply = Field(
    'reply',
    _$reply,
    opt: true,
  );
  static bool _$pinned(ChatPreferences v) => v.pinned;
  static const Field<ChatPreferences, bool> _f$pinned = Field(
    'pinned',
    _$pinned,
    opt: true,
    def: false,
  );
  static bool _$archived(ChatPreferences v) => v.archived;
  static const Field<ChatPreferences, bool> _f$archived = Field(
    'archived',
    _$archived,
    opt: true,
    def: false,
  );
  static bool _$muted(ChatPreferences v) => v.muted;
  static const Field<ChatPreferences, bool> _f$muted = Field(
    'muted',
    _$muted,
    opt: true,
    def: false,
  );
  static bool _$markedUnread(ChatPreferences v) => v.markedUnread;
  static const Field<ChatPreferences, bool> _f$markedUnread = Field(
    'markedUnread',
    _$markedUnread,
    opt: true,
    def: false,
  );

  @override
  final MappableFields<ChatPreferences> fields = const {
    #folder: _f$folder,
    #draft: _f$draft,
    #reply: _f$reply,
    #pinned: _f$pinned,
    #archived: _f$archived,
    #muted: _f$muted,
    #markedUnread: _f$markedUnread,
  };

  static ChatPreferences _instantiate(DecodingData data) {
    return ChatPreferences(
      folder: data.dec(_f$folder),
      draft: data.dec(_f$draft),
      reply: data.dec(_f$reply),
      pinned: data.dec(_f$pinned),
      archived: data.dec(_f$archived),
      muted: data.dec(_f$muted),
      markedUnread: data.dec(_f$markedUnread),
    );
  }

  @override
  final Function instantiate = _instantiate;

  static ChatPreferences fromMap(Map<String, dynamic> map) {
    return ensureInitialized().decodeMap<ChatPreferences>(map);
  }

  static ChatPreferences fromJson(String json) {
    return ensureInitialized().decodeJson<ChatPreferences>(json);
  }
}

mixin ChatPreferencesMappable {
  String toJson() {
    return ChatPreferencesMapper.ensureInitialized()
        .encodeJson<ChatPreferences>(this as ChatPreferences);
  }

  Map<String, dynamic> toMap() {
    return ChatPreferencesMapper.ensureInitialized().encodeMap<ChatPreferences>(
      this as ChatPreferences,
    );
  }

  ChatPreferencesCopyWith<ChatPreferences, ChatPreferences, ChatPreferences>
  get copyWith =>
      _ChatPreferencesCopyWithImpl<ChatPreferences, ChatPreferences>(
        this as ChatPreferences,
        $identity,
        $identity,
      );
  @override
  String toString() {
    return ChatPreferencesMapper.ensureInitialized().stringifyValue(
      this as ChatPreferences,
    );
  }

  @override
  bool operator ==(Object other) {
    return ChatPreferencesMapper.ensureInitialized().equalsValue(
      this as ChatPreferences,
      other,
    );
  }

  @override
  int get hashCode {
    return ChatPreferencesMapper.ensureInitialized().hashValue(
      this as ChatPreferences,
    );
  }
}

extension ChatPreferencesValueCopy<$R, $Out>
    on ObjectCopyWith<$R, ChatPreferences, $Out> {
  ChatPreferencesCopyWith<$R, ChatPreferences, $Out> get $asChatPreferences =>
      $base.as((v, t, t2) => _ChatPreferencesCopyWithImpl<$R, $Out>(v, t, t2));
}

abstract class ChatPreferencesCopyWith<$R, $In extends ChatPreferences, $Out>
    implements ClassCopyWith<$R, $In, $Out> {
  MessageReplyCopyWith<$R, MessageReply, MessageReply>? get reply;
  $R call({
    String? folder,
    String? draft,
    MessageReply? reply,
    bool? pinned,
    bool? archived,
    bool? muted,
    bool? markedUnread,
  });
  ChatPreferencesCopyWith<$R2, $In, $Out2> $chain<$R2, $Out2>(
    Then<$Out2, $R2> t,
  );
}

class _ChatPreferencesCopyWithImpl<$R, $Out>
    extends ClassCopyWithBase<$R, ChatPreferences, $Out>
    implements ChatPreferencesCopyWith<$R, ChatPreferences, $Out> {
  _ChatPreferencesCopyWithImpl(super.value, super.then, super.then2);

  @override
  late final ClassMapperBase<ChatPreferences> $mapper =
      ChatPreferencesMapper.ensureInitialized();
  @override
  MessageReplyCopyWith<$R, MessageReply, MessageReply>? get reply =>
      $value.reply?.copyWith.$chain((v) => call(reply: v));
  @override
  $R call({
    String? folder,
    String? draft,
    Object? reply = $none,
    bool? pinned,
    bool? archived,
    bool? muted,
    bool? markedUnread,
  }) => $apply(
    FieldCopyWithData({
      if (folder != null) #folder: folder,
      if (draft != null) #draft: draft,
      if (reply != $none) #reply: reply,
      if (pinned != null) #pinned: pinned,
      if (archived != null) #archived: archived,
      if (muted != null) #muted: muted,
      if (markedUnread != null) #markedUnread: markedUnread,
    }),
  );
  @override
  ChatPreferences $make(CopyWithData data) => ChatPreferences(
    folder: data.get(#folder, or: $value.folder),
    draft: data.get(#draft, or: $value.draft),
    reply: data.get(#reply, or: $value.reply),
    pinned: data.get(#pinned, or: $value.pinned),
    archived: data.get(#archived, or: $value.archived),
    muted: data.get(#muted, or: $value.muted),
    markedUnread: data.get(#markedUnread, or: $value.markedUnread),
  );

  @override
  ChatPreferencesCopyWith<$R2, ChatPreferences, $Out2> $chain<$R2, $Out2>(
    Then<$Out2, $R2> t,
  ) => _ChatPreferencesCopyWithImpl<$R2, $Out2>($value, $cast, t);
}
