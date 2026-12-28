// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
// ignore_for_file: type=lint
// ignore_for_file: invalid_use_of_protected_member
// ignore_for_file: unused_element, unnecessary_cast, override_on_non_overriding_member
// ignore_for_file: strict_raw_type, inference_failure_on_untyped_parameter

part of 'inbox_cubit.dart';

class InboxStateMapper extends ClassMapperBase<InboxState> {
  InboxStateMapper._();

  static InboxStateMapper? _instance;
  static InboxStateMapper ensureInitialized() {
    if (_instance == null) {
      MapperContainer.globals.use(_instance = InboxStateMapper._());
      OutgoingTextMapper.ensureInitialized();
      ChatPreferencesMapper.ensureInitialized();
      DirectConversationMapper.ensureInitialized();
      DirectContactMapper.ensureInitialized();
    }
    return _instance!;
  }

  @override
  final String id = 'InboxState';

  static bool _$pushEnabled(InboxState v) => v.pushEnabled;
  static const Field<InboxState, bool> _f$pushEnabled = Field(
    'pushEnabled',
    _$pushEnabled,
    opt: true,
    def: false,
  );
  static bool _$pushBusy(InboxState v) => v.pushBusy;
  static const Field<InboxState, bool> _f$pushBusy = Field(
    'pushBusy',
    _$pushBusy,
    opt: true,
    def: false,
  );
  static bool _$pushError(InboxState v) => v.pushError;
  static const Field<InboxState, bool> _f$pushError = Field(
    'pushError',
    _$pushError,
    opt: true,
    def: false,
  );
  static String _$folder(InboxState v) => v.folder;
  static const Field<InboxState, String> _f$folder = Field(
    'folder',
    _$folder,
    opt: true,
    def: "",
  );
  static bool _$queueError(InboxState v) => v.queueError;
  static const Field<InboxState, bool> _f$queueError = Field(
    'queueError',
    _$queueError,
    opt: true,
    def: false,
  );
  static List<OutgoingText> _$queued(InboxState v) => v.queued;
  static const Field<InboxState, List<OutgoingText>> _f$queued = Field(
    'queued',
    _$queued,
    opt: true,
    def: const [],
  );
  static List<String> _$typingIds(InboxState v) => v.typingIds;
  static const Field<InboxState, List<String>> _f$typingIds = Field(
    'typingIds',
    _$typingIds,
    opt: true,
    def: const [],
  );
  static bool _$typingUnavailable(InboxState v) => v.typingUnavailable;
  static const Field<InboxState, bool> _f$typingUnavailable = Field(
    'typingUnavailable',
    _$typingUnavailable,
    opt: true,
    def: false,
  );
  static Map<String, ChatPreferences> _$preferences(InboxState v) =>
      v.preferences;
  static const Field<InboxState, Map<String, ChatPreferences>> _f$preferences =
      Field('preferences', _$preferences, opt: true, def: const {});
  static bool _$showArchived(InboxState v) => v.showArchived;
  static const Field<InboxState, bool> _f$showArchived = Field(
    'showArchived',
    _$showArchived,
    opt: true,
    def: false,
  );
  static bool _$preferenceError(InboxState v) => v.preferenceError;
  static const Field<InboxState, bool> _f$preferenceError = Field(
    'preferenceError',
    _$preferenceError,
    opt: true,
    def: false,
  );
  static bool _$readError(InboxState v) => v.readError;
  static const Field<InboxState, bool> _f$readError = Field(
    'readError',
    _$readError,
    opt: true,
    def: false,
  );
  static bool _$cached(InboxState v) => v.cached;
  static const Field<InboxState, bool> _f$cached = Field(
    'cached',
    _$cached,
    opt: true,
    def: false,
  );
  static bool _$searching(InboxState v) => v.searching;
  static const Field<InboxState, bool> _f$searching = Field(
    'searching',
    _$searching,
    opt: true,
    def: false,
  );
  static String _$query(InboxState v) => v.query;
  static const Field<InboxState, String> _f$query = Field(
    'query',
    _$query,
    opt: true,
    def: '',
  );
  static InboxStatus _$status(InboxState v) => v.status;
  static const Field<InboxState, InboxStatus> _f$status = Field(
    'status',
    _$status,
    opt: true,
    def: InboxStatus.initial,
  );
  static List<DirectConversation> _$conversations(InboxState v) =>
      v.conversations;
  static const Field<InboxState, List<DirectConversation>> _f$conversations =
      Field('conversations', _$conversations, opt: true, def: const []);
  static List<DirectContact> _$contacts(InboxState v) => v.contacts;
  static const Field<InboxState, List<DirectContact>> _f$contacts = Field(
    'contacts',
    _$contacts,
    opt: true,
    def: const [],
  );
  static bool _$loadingContacts(InboxState v) => v.loadingContacts;
  static const Field<InboxState, bool> _f$loadingContacts = Field(
    'loadingContacts',
    _$loadingContacts,
    opt: true,
    def: false,
  );
  static bool _$openingContact(InboxState v) => v.openingContact;
  static const Field<InboxState, bool> _f$openingContact = Field(
    'openingContact',
    _$openingContact,
    opt: true,
    def: false,
  );
  static bool _$contactError(InboxState v) => v.contactError;
  static const Field<InboxState, bool> _f$contactError = Field(
    'contactError',
    _$contactError,
    opt: true,
    def: false,
  );

  @override
  final MappableFields<InboxState> fields = const {
    #pushEnabled: _f$pushEnabled,
    #pushBusy: _f$pushBusy,
    #pushError: _f$pushError,
    #folder: _f$folder,
    #queueError: _f$queueError,
    #queued: _f$queued,
    #typingIds: _f$typingIds,
    #typingUnavailable: _f$typingUnavailable,
    #preferences: _f$preferences,
    #showArchived: _f$showArchived,
    #preferenceError: _f$preferenceError,
    #readError: _f$readError,
    #cached: _f$cached,
    #searching: _f$searching,
    #query: _f$query,
    #status: _f$status,
    #conversations: _f$conversations,
    #contacts: _f$contacts,
    #loadingContacts: _f$loadingContacts,
    #openingContact: _f$openingContact,
    #contactError: _f$contactError,
  };

  static InboxState _instantiate(DecodingData data) {
    return InboxState(
      pushEnabled: data.dec(_f$pushEnabled),
      pushBusy: data.dec(_f$pushBusy),
      pushError: data.dec(_f$pushError),
      folder: data.dec(_f$folder),
      queueError: data.dec(_f$queueError),
      queued: data.dec(_f$queued),
      typingIds: data.dec(_f$typingIds),
      typingUnavailable: data.dec(_f$typingUnavailable),
      preferences: data.dec(_f$preferences),
      showArchived: data.dec(_f$showArchived),
      preferenceError: data.dec(_f$preferenceError),
      readError: data.dec(_f$readError),
      cached: data.dec(_f$cached),
      searching: data.dec(_f$searching),
      query: data.dec(_f$query),
      status: data.dec(_f$status),
      conversations: data.dec(_f$conversations),
      contacts: data.dec(_f$contacts),
      loadingContacts: data.dec(_f$loadingContacts),
      openingContact: data.dec(_f$openingContact),
      contactError: data.dec(_f$contactError),
    );
  }

  @override
  final Function instantiate = _instantiate;

  static InboxState fromMap(Map<String, dynamic> map) {
    return ensureInitialized().decodeMap<InboxState>(map);
  }

  static InboxState fromJson(String json) {
    return ensureInitialized().decodeJson<InboxState>(json);
  }
}

mixin InboxStateMappable {
  String toJson() {
    return InboxStateMapper.ensureInitialized().encodeJson<InboxState>(
      this as InboxState,
    );
  }

  Map<String, dynamic> toMap() {
    return InboxStateMapper.ensureInitialized().encodeMap<InboxState>(
      this as InboxState,
    );
  }

  InboxStateCopyWith<InboxState, InboxState, InboxState> get copyWith =>
      _InboxStateCopyWithImpl<InboxState, InboxState>(
        this as InboxState,
        $identity,
        $identity,
      );
  @override
  String toString() {
    return InboxStateMapper.ensureInitialized().stringifyValue(
      this as InboxState,
    );
  }

  @override
  bool operator ==(Object other) {
    return InboxStateMapper.ensureInitialized().equalsValue(
      this as InboxState,
      other,
    );
  }

  @override
  int get hashCode {
    return InboxStateMapper.ensureInitialized().hashValue(this as InboxState);
  }
}

extension InboxStateValueCopy<$R, $Out>
    on ObjectCopyWith<$R, InboxState, $Out> {
  InboxStateCopyWith<$R, InboxState, $Out> get $asInboxState =>
      $base.as((v, t, t2) => _InboxStateCopyWithImpl<$R, $Out>(v, t, t2));
}

abstract class InboxStateCopyWith<$R, $In extends InboxState, $Out>
    implements ClassCopyWith<$R, $In, $Out> {
  ListCopyWith<
    $R,
    OutgoingText,
    OutgoingTextCopyWith<$R, OutgoingText, OutgoingText>
  >
  get queued;
  ListCopyWith<$R, String, ObjectCopyWith<$R, String, String>> get typingIds;
  MapCopyWith<
    $R,
    String,
    ChatPreferences,
    ChatPreferencesCopyWith<$R, ChatPreferences, ChatPreferences>
  >
  get preferences;
  ListCopyWith<
    $R,
    DirectConversation,
    DirectConversationCopyWith<$R, DirectConversation, DirectConversation>
  >
  get conversations;
  ListCopyWith<
    $R,
    DirectContact,
    DirectContactCopyWith<$R, DirectContact, DirectContact>
  >
  get contacts;
  $R call({
    bool? pushEnabled,
    bool? pushBusy,
    bool? pushError,
    String? folder,
    bool? queueError,
    List<OutgoingText>? queued,
    List<String>? typingIds,
    bool? typingUnavailable,
    Map<String, ChatPreferences>? preferences,
    bool? showArchived,
    bool? preferenceError,
    bool? readError,
    bool? cached,
    bool? searching,
    String? query,
    InboxStatus? status,
    List<DirectConversation>? conversations,
    List<DirectContact>? contacts,
    bool? loadingContacts,
    bool? openingContact,
    bool? contactError,
  });
  InboxStateCopyWith<$R2, $In, $Out2> $chain<$R2, $Out2>(Then<$Out2, $R2> t);
}

class _InboxStateCopyWithImpl<$R, $Out>
    extends ClassCopyWithBase<$R, InboxState, $Out>
    implements InboxStateCopyWith<$R, InboxState, $Out> {
  _InboxStateCopyWithImpl(super.value, super.then, super.then2);

  @override
  late final ClassMapperBase<InboxState> $mapper =
      InboxStateMapper.ensureInitialized();
  @override
  ListCopyWith<
    $R,
    OutgoingText,
    OutgoingTextCopyWith<$R, OutgoingText, OutgoingText>
  >
  get queued => ListCopyWith(
    $value.queued,
    (v, t) => v.copyWith.$chain(t),
    (v) => call(queued: v),
  );
  @override
  ListCopyWith<$R, String, ObjectCopyWith<$R, String, String>> get typingIds =>
      ListCopyWith(
        $value.typingIds,
        (v, t) => ObjectCopyWith(v, $identity, t),
        (v) => call(typingIds: v),
      );
  @override
  MapCopyWith<
    $R,
    String,
    ChatPreferences,
    ChatPreferencesCopyWith<$R, ChatPreferences, ChatPreferences>
  >
  get preferences => MapCopyWith(
    $value.preferences,
    (v, t) => v.copyWith.$chain(t),
    (v) => call(preferences: v),
  );
  @override
  ListCopyWith<
    $R,
    DirectConversation,
    DirectConversationCopyWith<$R, DirectConversation, DirectConversation>
  >
  get conversations => ListCopyWith(
    $value.conversations,
    (v, t) => v.copyWith.$chain(t),
    (v) => call(conversations: v),
  );
  @override
  ListCopyWith<
    $R,
    DirectContact,
    DirectContactCopyWith<$R, DirectContact, DirectContact>
  >
  get contacts => ListCopyWith(
    $value.contacts,
    (v, t) => v.copyWith.$chain(t),
    (v) => call(contacts: v),
  );
  @override
  $R call({
    bool? pushEnabled,
    bool? pushBusy,
    bool? pushError,
    String? folder,
    bool? queueError,
    List<OutgoingText>? queued,
    List<String>? typingIds,
    bool? typingUnavailable,
    Map<String, ChatPreferences>? preferences,
    bool? showArchived,
    bool? preferenceError,
    bool? readError,
    bool? cached,
    bool? searching,
    String? query,
    InboxStatus? status,
    List<DirectConversation>? conversations,
    List<DirectContact>? contacts,
    bool? loadingContacts,
    bool? openingContact,
    bool? contactError,
  }) => $apply(
    FieldCopyWithData({
      if (pushEnabled != null) #pushEnabled: pushEnabled,
      if (pushBusy != null) #pushBusy: pushBusy,
      if (pushError != null) #pushError: pushError,
      if (folder != null) #folder: folder,
      if (queueError != null) #queueError: queueError,
      if (queued != null) #queued: queued,
      if (typingIds != null) #typingIds: typingIds,
      if (typingUnavailable != null) #typingUnavailable: typingUnavailable,
      if (preferences != null) #preferences: preferences,
      if (showArchived != null) #showArchived: showArchived,
      if (preferenceError != null) #preferenceError: preferenceError,
      if (readError != null) #readError: readError,
      if (cached != null) #cached: cached,
      if (searching != null) #searching: searching,
      if (query != null) #query: query,
      if (status != null) #status: status,
      if (conversations != null) #conversations: conversations,
      if (contacts != null) #contacts: contacts,
      if (loadingContacts != null) #loadingContacts: loadingContacts,
      if (openingContact != null) #openingContact: openingContact,
      if (contactError != null) #contactError: contactError,
    }),
  );
  @override
  InboxState $make(CopyWithData data) => InboxState(
    pushEnabled: data.get(#pushEnabled, or: $value.pushEnabled),
    pushBusy: data.get(#pushBusy, or: $value.pushBusy),
    pushError: data.get(#pushError, or: $value.pushError),
    folder: data.get(#folder, or: $value.folder),
    queueError: data.get(#queueError, or: $value.queueError),
    queued: data.get(#queued, or: $value.queued),
    typingIds: data.get(#typingIds, or: $value.typingIds),
    typingUnavailable: data.get(
      #typingUnavailable,
      or: $value.typingUnavailable,
    ),
    preferences: data.get(#preferences, or: $value.preferences),
    showArchived: data.get(#showArchived, or: $value.showArchived),
    preferenceError: data.get(#preferenceError, or: $value.preferenceError),
    readError: data.get(#readError, or: $value.readError),
    cached: data.get(#cached, or: $value.cached),
    searching: data.get(#searching, or: $value.searching),
    query: data.get(#query, or: $value.query),
    status: data.get(#status, or: $value.status),
    conversations: data.get(#conversations, or: $value.conversations),
    contacts: data.get(#contacts, or: $value.contacts),
    loadingContacts: data.get(#loadingContacts, or: $value.loadingContacts),
    openingContact: data.get(#openingContact, or: $value.openingContact),
    contactError: data.get(#contactError, or: $value.contactError),
  );

  @override
  InboxStateCopyWith<$R2, InboxState, $Out2> $chain<$R2, $Out2>(
    Then<$Out2, $R2> t,
  ) => _InboxStateCopyWithImpl<$R2, $Out2>($value, $cast, t);
}
