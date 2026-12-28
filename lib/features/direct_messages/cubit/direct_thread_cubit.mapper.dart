// coverage:ignore-file
// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
// ignore_for_file: type=lint
// ignore_for_file: invalid_use_of_protected_member
// ignore_for_file: unused_element, unnecessary_cast, override_on_non_overriding_member
// ignore_for_file: strict_raw_type, inference_failure_on_untyped_parameter

part of 'direct_thread_cubit.dart';

class DirectThreadStateMapper extends ClassMapperBase<DirectThreadState> {
  DirectThreadStateMapper._();

  static DirectThreadStateMapper? _instance;
  static DirectThreadStateMapper ensureInitialized() {
    if (_instance == null) {
      MapperContainer.globals.use(_instance = DirectThreadStateMapper._());
      ScheduledTextMapper.ensureInitialized();
      DirectMessageMapper.ensureInitialized();
      MessageDraftMapper.ensureInitialized();
      MessageReplyMapper.ensureInitialized();
      FailedReactionMapper.ensureInitialized();
      ForwardDraftMapper.ensureInitialized();
    }
    return _instance!;
  }

  @override
  final String id = 'DirectThreadState';

  static ToolStatus _$toolStatus(DirectThreadState v) => v.toolStatus;
  static const Field<DirectThreadState, ToolStatus> _f$toolStatus = Field(
    'toolStatus',
    _$toolStatus,
    opt: true,
    def: ToolStatus.initial,
  );
  static List<ScheduledText> _$scheduled(DirectThreadState v) => v.scheduled;
  static const Field<DirectThreadState, List<ScheduledText>> _f$scheduled =
      Field('scheduled', _$scheduled, opt: true, def: const []);
  static String? _$languageResult(DirectThreadState v) => v.languageResult;
  static const Field<DirectThreadState, String> _f$languageResult = Field(
    'languageResult',
    _$languageResult,
    opt: true,
  );
  static bool _$editFailed(DirectThreadState v) => v.editFailed;
  static const Field<DirectThreadState, bool> _f$editFailed = Field(
    'editFailed',
    _$editFailed,
    opt: true,
    def: false,
  );
  static List<DirectMessage> _$stagedForwards(DirectThreadState v) =>
      v.stagedForwards;
  static const Field<DirectThreadState, List<DirectMessage>> _f$stagedForwards =
      Field('stagedForwards', _$stagedForwards, opt: true, def: const []);
  static String? _$forwardSource(DirectThreadState v) => v.forwardSource;
  static const Field<DirectThreadState, String> _f$forwardSource = Field(
    'forwardSource',
    _$forwardSource,
    opt: true,
  );
  static bool _$forwardSendFailed(DirectThreadState v) => v.forwardSendFailed;
  static const Field<DirectThreadState, bool> _f$forwardSendFailed = Field(
    'forwardSendFailed',
    _$forwardSendFailed,
    opt: true,
    def: false,
  );
  static List<DirectMessage> _$pinnedMessages(DirectThreadState v) =>
      v.pinnedMessages;
  static const Field<DirectThreadState, List<DirectMessage>> _f$pinnedMessages =
      Field('pinnedMessages', _$pinnedMessages, opt: true, def: const []);
  static bool _$pinBusy(DirectThreadState v) => v.pinBusy;
  static const Field<DirectThreadState, bool> _f$pinBusy = Field(
    'pinBusy',
    _$pinBusy,
    opt: true,
    def: false,
  );
  static int _$pinRevision(DirectThreadState v) => v.pinRevision;
  static const Field<DirectThreadState, int> _f$pinRevision = Field(
    'pinRevision',
    _$pinRevision,
    opt: true,
    def: 0,
  );
  static bool _$pinFailed(DirectThreadState v) => v.pinFailed;
  static const Field<DirectThreadState, bool> _f$pinFailed = Field(
    'pinFailed',
    _$pinFailed,
    opt: true,
    def: false,
  );
  static bool _$pinSyncFailed(DirectThreadState v) => v.pinSyncFailed;
  static const Field<DirectThreadState, bool> _f$pinSyncFailed = Field(
    'pinSyncFailed',
    _$pinSyncFailed,
    opt: true,
    def: false,
  );
  static bool _$cached(DirectThreadState v) => v.cached;
  static const Field<DirectThreadState, bool> _f$cached = Field(
    'cached',
    _$cached,
    opt: true,
    def: false,
  );
  static int _$peerReadThrough(DirectThreadState v) => v.peerReadThrough;
  static const Field<DirectThreadState, int> _f$peerReadThrough = Field(
    'peerReadThrough',
    _$peerReadThrough,
    opt: true,
    def: 0,
  );
  static DirectThreadStatus _$status(DirectThreadState v) => v.status;
  static const Field<DirectThreadState, DirectThreadStatus> _f$status = Field(
    'status',
    _$status,
    opt: true,
    def: DirectThreadStatus.initial,
  );
  static List<DirectMessage> _$messages(DirectThreadState v) => v.messages;
  static const Field<DirectThreadState, List<DirectMessage>> _f$messages =
      Field('messages', _$messages, opt: true, def: const []);
  static String? _$historyAnchor(DirectThreadState v) => v.historyAnchor;
  static const Field<DirectThreadState, String> _f$historyAnchor = Field(
    'historyAnchor',
    _$historyAnchor,
    opt: true,
  );
  static int _$windowRevision(DirectThreadState v) => v.windowRevision;
  static const Field<DirectThreadState, int> _f$windowRevision = Field(
    'windowRevision',
    _$windowRevision,
    opt: true,
    def: 0,
  );
  static bool _$hasNewer(DirectThreadState v) => v.hasNewer;
  static const Field<DirectThreadState, bool> _f$hasNewer = Field(
    'hasNewer',
    _$hasNewer,
    opt: true,
    def: false,
  );
  static bool _$loadingNewer(DirectThreadState v) => v.loadingNewer;
  static const Field<DirectThreadState, bool> _f$loadingNewer = Field(
    'loadingNewer',
    _$loadingNewer,
    opt: true,
    def: false,
  );
  static bool _$newerError(DirectThreadState v) => v.newerError;
  static const Field<DirectThreadState, bool> _f$newerError = Field(
    'newerError',
    _$newerError,
    opt: true,
    def: false,
  );
  static bool _$hasOlder(DirectThreadState v) => v.hasOlder;
  static const Field<DirectThreadState, bool> _f$hasOlder = Field(
    'hasOlder',
    _$hasOlder,
    opt: true,
    def: false,
  );
  static bool _$loadingOlder(DirectThreadState v) => v.loadingOlder;
  static const Field<DirectThreadState, bool> _f$loadingOlder = Field(
    'loadingOlder',
    _$loadingOlder,
    opt: true,
    def: false,
  );
  static bool _$olderError(DirectThreadState v) => v.olderError;
  static const Field<DirectThreadState, bool> _f$olderError = Field(
    'olderError',
    _$olderError,
    opt: true,
    def: false,
  );
  static List<MessageDraft> _$pendingDrafts(DirectThreadState v) =>
      v.pendingDrafts;
  static const Field<DirectThreadState, List<MessageDraft>> _f$pendingDrafts =
      Field('pendingDrafts', _$pendingDrafts, opt: true, def: const []);
  static List<MessageDraft> _$failedDrafts(DirectThreadState v) =>
      v.failedDrafts;
  static const Field<DirectThreadState, List<MessageDraft>> _f$failedDrafts =
      Field('failedDrafts', _$failedDrafts, opt: true, def: const []);
  static bool _$invalidDraft(DirectThreadState v) => v.invalidDraft;
  static const Field<DirectThreadState, bool> _f$invalidDraft = Field(
    'invalidDraft',
    _$invalidDraft,
    opt: true,
    def: false,
  );
  static MessageReply? _$replyTarget(DirectThreadState v) => v.replyTarget;
  static const Field<DirectThreadState, MessageReply> _f$replyTarget = Field(
    'replyTarget',
    _$replyTarget,
    opt: true,
  );
  static ReplyNavigationStatus _$replyNavigationStatus(DirectThreadState v) =>
      v.replyNavigationStatus;
  static const Field<DirectThreadState, ReplyNavigationStatus>
  _f$replyNavigationStatus = Field(
    'replyNavigationStatus',
    _$replyNavigationStatus,
    opt: true,
    def: ReplyNavigationStatus.initial,
  );
  static String? _$replyNavigationId(DirectThreadState v) =>
      v.replyNavigationId;
  static const Field<DirectThreadState, String> _f$replyNavigationId = Field(
    'replyNavigationId',
    _$replyNavigationId,
    opt: true,
  );
  static List<String> _$reactingMessageIds(DirectThreadState v) =>
      v.reactingMessageIds;
  static const Field<DirectThreadState, List<String>> _f$reactingMessageIds =
      Field(
        'reactingMessageIds',
        _$reactingMessageIds,
        opt: true,
        def: const [],
      );
  static List<FailedReaction> _$failedReactions(DirectThreadState v) =>
      v.failedReactions;
  static const Field<DirectThreadState, List<FailedReaction>>
  _f$failedReactions = Field(
    'failedReactions',
    _$failedReactions,
    opt: true,
    def: const [],
  );
  static int _$reactionRevision(DirectThreadState v) => v.reactionRevision;
  static const Field<DirectThreadState, int> _f$reactionRevision = Field(
    'reactionRevision',
    _$reactionRevision,
    opt: true,
    def: 0,
  );
  static List<String> _$deletingMessageIds(DirectThreadState v) =>
      v.deletingMessageIds;
  static const Field<DirectThreadState, List<String>> _f$deletingMessageIds =
      Field(
        'deletingMessageIds',
        _$deletingMessageIds,
        opt: true,
        def: const [],
      );
  static List<String> _$failedDeletionIds(DirectThreadState v) =>
      v.failedDeletionIds;
  static const Field<DirectThreadState, List<String>> _f$failedDeletionIds =
      Field('failedDeletionIds', _$failedDeletionIds, opt: true, def: const []);
  static List<String> _$failedAttachmentCleanupIds(DirectThreadState v) =>
      v.failedAttachmentCleanupIds;
  static const Field<DirectThreadState, List<String>>
  _f$failedAttachmentCleanupIds = Field(
    'failedAttachmentCleanupIds',
    _$failedAttachmentCleanupIds,
    opt: true,
    def: const [],
  );
  static List<String> _$deletedMessageIds(DirectThreadState v) =>
      v.deletedMessageIds;
  static const Field<DirectThreadState, List<String>> _f$deletedMessageIds =
      Field('deletedMessageIds', _$deletedMessageIds, opt: true, def: const []);
  static List<String> _$selectedMessageIds(DirectThreadState v) =>
      v.selectedMessageIds;
  static const Field<DirectThreadState, List<String>> _f$selectedMessageIds =
      Field(
        'selectedMessageIds',
        _$selectedMessageIds,
        opt: true,
        def: const [],
      );
  static List<ForwardDraft> _$failedForwards(DirectThreadState v) =>
      v.failedForwards;
  static const Field<DirectThreadState, List<ForwardDraft>> _f$failedForwards =
      Field('failedForwards', _$failedForwards, opt: true, def: const []);
  static bool _$forwarding(DirectThreadState v) => v.forwarding;
  static const Field<DirectThreadState, bool> _f$forwarding = Field(
    'forwarding',
    _$forwarding,
    opt: true,
    def: false,
  );
  static int _$forwardedCount(DirectThreadState v) => v.forwardedCount;
  static const Field<DirectThreadState, int> _f$forwardedCount = Field(
    'forwardedCount',
    _$forwardedCount,
    opt: true,
    def: 0,
  );
  static bool _$copyFailed(DirectThreadState v) => v.copyFailed;
  static const Field<DirectThreadState, bool> _f$copyFailed = Field(
    'copyFailed',
    _$copyFailed,
    opt: true,
    def: false,
  );

  @override
  final MappableFields<DirectThreadState> fields = const {
    #toolStatus: _f$toolStatus,
    #scheduled: _f$scheduled,
    #languageResult: _f$languageResult,
    #editFailed: _f$editFailed,
    #stagedForwards: _f$stagedForwards,
    #forwardSource: _f$forwardSource,
    #forwardSendFailed: _f$forwardSendFailed,
    #pinnedMessages: _f$pinnedMessages,
    #pinBusy: _f$pinBusy,
    #pinRevision: _f$pinRevision,
    #pinFailed: _f$pinFailed,
    #pinSyncFailed: _f$pinSyncFailed,
    #cached: _f$cached,
    #peerReadThrough: _f$peerReadThrough,
    #status: _f$status,
    #messages: _f$messages,
    #historyAnchor: _f$historyAnchor,
    #windowRevision: _f$windowRevision,
    #hasNewer: _f$hasNewer,
    #loadingNewer: _f$loadingNewer,
    #newerError: _f$newerError,
    #hasOlder: _f$hasOlder,
    #loadingOlder: _f$loadingOlder,
    #olderError: _f$olderError,
    #pendingDrafts: _f$pendingDrafts,
    #failedDrafts: _f$failedDrafts,
    #invalidDraft: _f$invalidDraft,
    #replyTarget: _f$replyTarget,
    #replyNavigationStatus: _f$replyNavigationStatus,
    #replyNavigationId: _f$replyNavigationId,
    #reactingMessageIds: _f$reactingMessageIds,
    #failedReactions: _f$failedReactions,
    #reactionRevision: _f$reactionRevision,
    #deletingMessageIds: _f$deletingMessageIds,
    #failedDeletionIds: _f$failedDeletionIds,
    #failedAttachmentCleanupIds: _f$failedAttachmentCleanupIds,
    #deletedMessageIds: _f$deletedMessageIds,
    #selectedMessageIds: _f$selectedMessageIds,
    #failedForwards: _f$failedForwards,
    #forwarding: _f$forwarding,
    #forwardedCount: _f$forwardedCount,
    #copyFailed: _f$copyFailed,
  };

  static DirectThreadState _instantiate(DecodingData data) {
    return DirectThreadState(
      toolStatus: data.dec(_f$toolStatus),
      scheduled: data.dec(_f$scheduled),
      languageResult: data.dec(_f$languageResult),
      editFailed: data.dec(_f$editFailed),
      stagedForwards: data.dec(_f$stagedForwards),
      forwardSource: data.dec(_f$forwardSource),
      forwardSendFailed: data.dec(_f$forwardSendFailed),
      pinnedMessages: data.dec(_f$pinnedMessages),
      pinBusy: data.dec(_f$pinBusy),
      pinRevision: data.dec(_f$pinRevision),
      pinFailed: data.dec(_f$pinFailed),
      pinSyncFailed: data.dec(_f$pinSyncFailed),
      cached: data.dec(_f$cached),
      peerReadThrough: data.dec(_f$peerReadThrough),
      status: data.dec(_f$status),
      messages: data.dec(_f$messages),
      historyAnchor: data.dec(_f$historyAnchor),
      windowRevision: data.dec(_f$windowRevision),
      hasNewer: data.dec(_f$hasNewer),
      loadingNewer: data.dec(_f$loadingNewer),
      newerError: data.dec(_f$newerError),
      hasOlder: data.dec(_f$hasOlder),
      loadingOlder: data.dec(_f$loadingOlder),
      olderError: data.dec(_f$olderError),
      pendingDrafts: data.dec(_f$pendingDrafts),
      failedDrafts: data.dec(_f$failedDrafts),
      invalidDraft: data.dec(_f$invalidDraft),
      replyTarget: data.dec(_f$replyTarget),
      replyNavigationStatus: data.dec(_f$replyNavigationStatus),
      replyNavigationId: data.dec(_f$replyNavigationId),
      reactingMessageIds: data.dec(_f$reactingMessageIds),
      failedReactions: data.dec(_f$failedReactions),
      reactionRevision: data.dec(_f$reactionRevision),
      deletingMessageIds: data.dec(_f$deletingMessageIds),
      failedDeletionIds: data.dec(_f$failedDeletionIds),
      failedAttachmentCleanupIds: data.dec(_f$failedAttachmentCleanupIds),
      deletedMessageIds: data.dec(_f$deletedMessageIds),
      selectedMessageIds: data.dec(_f$selectedMessageIds),
      failedForwards: data.dec(_f$failedForwards),
      forwarding: data.dec(_f$forwarding),
      forwardedCount: data.dec(_f$forwardedCount),
      copyFailed: data.dec(_f$copyFailed),
    );
  }

  @override
  final Function instantiate = _instantiate;

  static DirectThreadState fromMap(Map<String, dynamic> map) {
    return ensureInitialized().decodeMap<DirectThreadState>(map);
  }

  static DirectThreadState fromJson(String json) {
    return ensureInitialized().decodeJson<DirectThreadState>(json);
  }
}

mixin DirectThreadStateMappable {
  String toJson() {
    return DirectThreadStateMapper.ensureInitialized()
        .encodeJson<DirectThreadState>(this as DirectThreadState);
  }

  Map<String, dynamic> toMap() {
    return DirectThreadStateMapper.ensureInitialized()
        .encodeMap<DirectThreadState>(this as DirectThreadState);
  }

  DirectThreadStateCopyWith<
    DirectThreadState,
    DirectThreadState,
    DirectThreadState
  >
  get copyWith =>
      _DirectThreadStateCopyWithImpl<DirectThreadState, DirectThreadState>(
        this as DirectThreadState,
        $identity,
        $identity,
      );
  @override
  String toString() {
    return DirectThreadStateMapper.ensureInitialized().stringifyValue(
      this as DirectThreadState,
    );
  }

  @override
  bool operator ==(Object other) {
    return DirectThreadStateMapper.ensureInitialized().equalsValue(
      this as DirectThreadState,
      other,
    );
  }

  @override
  int get hashCode {
    return DirectThreadStateMapper.ensureInitialized().hashValue(
      this as DirectThreadState,
    );
  }
}

extension DirectThreadStateValueCopy<$R, $Out>
    on ObjectCopyWith<$R, DirectThreadState, $Out> {
  DirectThreadStateCopyWith<$R, DirectThreadState, $Out>
  get $asDirectThreadState => $base.as(
    (v, t, t2) => _DirectThreadStateCopyWithImpl<$R, $Out>(v, t, t2),
  );
}

abstract class DirectThreadStateCopyWith<
  $R,
  $In extends DirectThreadState,
  $Out
>
    implements ClassCopyWith<$R, $In, $Out> {
  ListCopyWith<
    $R,
    ScheduledText,
    ScheduledTextCopyWith<$R, ScheduledText, ScheduledText>
  >
  get scheduled;
  ListCopyWith<
    $R,
    DirectMessage,
    DirectMessageCopyWith<$R, DirectMessage, DirectMessage>
  >
  get stagedForwards;
  ListCopyWith<
    $R,
    DirectMessage,
    DirectMessageCopyWith<$R, DirectMessage, DirectMessage>
  >
  get pinnedMessages;
  ListCopyWith<
    $R,
    DirectMessage,
    DirectMessageCopyWith<$R, DirectMessage, DirectMessage>
  >
  get messages;
  ListCopyWith<
    $R,
    MessageDraft,
    MessageDraftCopyWith<$R, MessageDraft, MessageDraft>
  >
  get pendingDrafts;
  ListCopyWith<
    $R,
    MessageDraft,
    MessageDraftCopyWith<$R, MessageDraft, MessageDraft>
  >
  get failedDrafts;
  MessageReplyCopyWith<$R, MessageReply, MessageReply>? get replyTarget;
  ListCopyWith<$R, String, ObjectCopyWith<$R, String, String>>
  get reactingMessageIds;
  ListCopyWith<
    $R,
    FailedReaction,
    FailedReactionCopyWith<$R, FailedReaction, FailedReaction>
  >
  get failedReactions;
  ListCopyWith<$R, String, ObjectCopyWith<$R, String, String>>
  get deletingMessageIds;
  ListCopyWith<$R, String, ObjectCopyWith<$R, String, String>>
  get failedDeletionIds;
  ListCopyWith<$R, String, ObjectCopyWith<$R, String, String>>
  get failedAttachmentCleanupIds;
  ListCopyWith<$R, String, ObjectCopyWith<$R, String, String>>
  get deletedMessageIds;
  ListCopyWith<$R, String, ObjectCopyWith<$R, String, String>>
  get selectedMessageIds;
  ListCopyWith<
    $R,
    ForwardDraft,
    ForwardDraftCopyWith<$R, ForwardDraft, ForwardDraft>
  >
  get failedForwards;
  $R call({
    ToolStatus? toolStatus,
    List<ScheduledText>? scheduled,
    String? languageResult,
    bool? editFailed,
    List<DirectMessage>? stagedForwards,
    String? forwardSource,
    bool? forwardSendFailed,
    List<DirectMessage>? pinnedMessages,
    bool? pinBusy,
    int? pinRevision,
    bool? pinFailed,
    bool? pinSyncFailed,
    bool? cached,
    int? peerReadThrough,
    DirectThreadStatus? status,
    List<DirectMessage>? messages,
    String? historyAnchor,
    int? windowRevision,
    bool? hasNewer,
    bool? loadingNewer,
    bool? newerError,
    bool? hasOlder,
    bool? loadingOlder,
    bool? olderError,
    List<MessageDraft>? pendingDrafts,
    List<MessageDraft>? failedDrafts,
    bool? invalidDraft,
    MessageReply? replyTarget,
    ReplyNavigationStatus? replyNavigationStatus,
    String? replyNavigationId,
    List<String>? reactingMessageIds,
    List<FailedReaction>? failedReactions,
    int? reactionRevision,
    List<String>? deletingMessageIds,
    List<String>? failedDeletionIds,
    List<String>? failedAttachmentCleanupIds,
    List<String>? deletedMessageIds,
    List<String>? selectedMessageIds,
    List<ForwardDraft>? failedForwards,
    bool? forwarding,
    int? forwardedCount,
    bool? copyFailed,
  });
  DirectThreadStateCopyWith<$R2, $In, $Out2> $chain<$R2, $Out2>(
    Then<$Out2, $R2> t,
  );
}

class _DirectThreadStateCopyWithImpl<$R, $Out>
    extends ClassCopyWithBase<$R, DirectThreadState, $Out>
    implements DirectThreadStateCopyWith<$R, DirectThreadState, $Out> {
  _DirectThreadStateCopyWithImpl(super.value, super.then, super.then2);

  @override
  late final ClassMapperBase<DirectThreadState> $mapper =
      DirectThreadStateMapper.ensureInitialized();
  @override
  ListCopyWith<
    $R,
    ScheduledText,
    ScheduledTextCopyWith<$R, ScheduledText, ScheduledText>
  >
  get scheduled => ListCopyWith(
    $value.scheduled,
    (v, t) => v.copyWith.$chain(t),
    (v) => call(scheduled: v),
  );
  @override
  ListCopyWith<
    $R,
    DirectMessage,
    DirectMessageCopyWith<$R, DirectMessage, DirectMessage>
  >
  get stagedForwards => ListCopyWith(
    $value.stagedForwards,
    (v, t) => v.copyWith.$chain(t),
    (v) => call(stagedForwards: v),
  );
  @override
  ListCopyWith<
    $R,
    DirectMessage,
    DirectMessageCopyWith<$R, DirectMessage, DirectMessage>
  >
  get pinnedMessages => ListCopyWith(
    $value.pinnedMessages,
    (v, t) => v.copyWith.$chain(t),
    (v) => call(pinnedMessages: v),
  );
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
  ListCopyWith<
    $R,
    MessageDraft,
    MessageDraftCopyWith<$R, MessageDraft, MessageDraft>
  >
  get pendingDrafts => ListCopyWith(
    $value.pendingDrafts,
    (v, t) => v.copyWith.$chain(t),
    (v) => call(pendingDrafts: v),
  );
  @override
  ListCopyWith<
    $R,
    MessageDraft,
    MessageDraftCopyWith<$R, MessageDraft, MessageDraft>
  >
  get failedDrafts => ListCopyWith(
    $value.failedDrafts,
    (v, t) => v.copyWith.$chain(t),
    (v) => call(failedDrafts: v),
  );
  @override
  MessageReplyCopyWith<$R, MessageReply, MessageReply>? get replyTarget =>
      $value.replyTarget?.copyWith.$chain((v) => call(replyTarget: v));
  @override
  ListCopyWith<$R, String, ObjectCopyWith<$R, String, String>>
  get reactingMessageIds => ListCopyWith(
    $value.reactingMessageIds,
    (v, t) => ObjectCopyWith(v, $identity, t),
    (v) => call(reactingMessageIds: v),
  );
  @override
  ListCopyWith<
    $R,
    FailedReaction,
    FailedReactionCopyWith<$R, FailedReaction, FailedReaction>
  >
  get failedReactions => ListCopyWith(
    $value.failedReactions,
    (v, t) => v.copyWith.$chain(t),
    (v) => call(failedReactions: v),
  );
  @override
  ListCopyWith<$R, String, ObjectCopyWith<$R, String, String>>
  get deletingMessageIds => ListCopyWith(
    $value.deletingMessageIds,
    (v, t) => ObjectCopyWith(v, $identity, t),
    (v) => call(deletingMessageIds: v),
  );
  @override
  ListCopyWith<$R, String, ObjectCopyWith<$R, String, String>>
  get failedDeletionIds => ListCopyWith(
    $value.failedDeletionIds,
    (v, t) => ObjectCopyWith(v, $identity, t),
    (v) => call(failedDeletionIds: v),
  );
  @override
  ListCopyWith<$R, String, ObjectCopyWith<$R, String, String>>
  get failedAttachmentCleanupIds => ListCopyWith(
    $value.failedAttachmentCleanupIds,
    (v, t) => ObjectCopyWith(v, $identity, t),
    (v) => call(failedAttachmentCleanupIds: v),
  );
  @override
  ListCopyWith<$R, String, ObjectCopyWith<$R, String, String>>
  get deletedMessageIds => ListCopyWith(
    $value.deletedMessageIds,
    (v, t) => ObjectCopyWith(v, $identity, t),
    (v) => call(deletedMessageIds: v),
  );
  @override
  ListCopyWith<$R, String, ObjectCopyWith<$R, String, String>>
  get selectedMessageIds => ListCopyWith(
    $value.selectedMessageIds,
    (v, t) => ObjectCopyWith(v, $identity, t),
    (v) => call(selectedMessageIds: v),
  );
  @override
  ListCopyWith<
    $R,
    ForwardDraft,
    ForwardDraftCopyWith<$R, ForwardDraft, ForwardDraft>
  >
  get failedForwards => ListCopyWith(
    $value.failedForwards,
    (v, t) => v.copyWith.$chain(t),
    (v) => call(failedForwards: v),
  );
  @override
  $R call({
    ToolStatus? toolStatus,
    List<ScheduledText>? scheduled,
    Object? languageResult = $none,
    bool? editFailed,
    List<DirectMessage>? stagedForwards,
    Object? forwardSource = $none,
    bool? forwardSendFailed,
    List<DirectMessage>? pinnedMessages,
    bool? pinBusy,
    int? pinRevision,
    bool? pinFailed,
    bool? pinSyncFailed,
    bool? cached,
    int? peerReadThrough,
    DirectThreadStatus? status,
    List<DirectMessage>? messages,
    Object? historyAnchor = $none,
    int? windowRevision,
    bool? hasNewer,
    bool? loadingNewer,
    bool? newerError,
    bool? hasOlder,
    bool? loadingOlder,
    bool? olderError,
    List<MessageDraft>? pendingDrafts,
    List<MessageDraft>? failedDrafts,
    bool? invalidDraft,
    Object? replyTarget = $none,
    ReplyNavigationStatus? replyNavigationStatus,
    Object? replyNavigationId = $none,
    List<String>? reactingMessageIds,
    List<FailedReaction>? failedReactions,
    int? reactionRevision,
    List<String>? deletingMessageIds,
    List<String>? failedDeletionIds,
    List<String>? failedAttachmentCleanupIds,
    List<String>? deletedMessageIds,
    List<String>? selectedMessageIds,
    List<ForwardDraft>? failedForwards,
    bool? forwarding,
    int? forwardedCount,
    bool? copyFailed,
  }) => $apply(
    FieldCopyWithData({
      if (toolStatus != null) #toolStatus: toolStatus,
      if (scheduled != null) #scheduled: scheduled,
      if (languageResult != $none) #languageResult: languageResult,
      if (editFailed != null) #editFailed: editFailed,
      if (stagedForwards != null) #stagedForwards: stagedForwards,
      if (forwardSource != $none) #forwardSource: forwardSource,
      if (forwardSendFailed != null) #forwardSendFailed: forwardSendFailed,
      if (pinnedMessages != null) #pinnedMessages: pinnedMessages,
      if (pinBusy != null) #pinBusy: pinBusy,
      if (pinRevision != null) #pinRevision: pinRevision,
      if (pinFailed != null) #pinFailed: pinFailed,
      if (pinSyncFailed != null) #pinSyncFailed: pinSyncFailed,
      if (cached != null) #cached: cached,
      if (peerReadThrough != null) #peerReadThrough: peerReadThrough,
      if (status != null) #status: status,
      if (messages != null) #messages: messages,
      if (historyAnchor != $none) #historyAnchor: historyAnchor,
      if (windowRevision != null) #windowRevision: windowRevision,
      if (hasNewer != null) #hasNewer: hasNewer,
      if (loadingNewer != null) #loadingNewer: loadingNewer,
      if (newerError != null) #newerError: newerError,
      if (hasOlder != null) #hasOlder: hasOlder,
      if (loadingOlder != null) #loadingOlder: loadingOlder,
      if (olderError != null) #olderError: olderError,
      if (pendingDrafts != null) #pendingDrafts: pendingDrafts,
      if (failedDrafts != null) #failedDrafts: failedDrafts,
      if (invalidDraft != null) #invalidDraft: invalidDraft,
      if (replyTarget != $none) #replyTarget: replyTarget,
      if (replyNavigationStatus != null)
        #replyNavigationStatus: replyNavigationStatus,
      if (replyNavigationId != $none) #replyNavigationId: replyNavigationId,
      if (reactingMessageIds != null) #reactingMessageIds: reactingMessageIds,
      if (failedReactions != null) #failedReactions: failedReactions,
      if (reactionRevision != null) #reactionRevision: reactionRevision,
      if (deletingMessageIds != null) #deletingMessageIds: deletingMessageIds,
      if (failedDeletionIds != null) #failedDeletionIds: failedDeletionIds,
      if (failedAttachmentCleanupIds != null)
        #failedAttachmentCleanupIds: failedAttachmentCleanupIds,
      if (deletedMessageIds != null) #deletedMessageIds: deletedMessageIds,
      if (selectedMessageIds != null) #selectedMessageIds: selectedMessageIds,
      if (failedForwards != null) #failedForwards: failedForwards,
      if (forwarding != null) #forwarding: forwarding,
      if (forwardedCount != null) #forwardedCount: forwardedCount,
      if (copyFailed != null) #copyFailed: copyFailed,
    }),
  );
  @override
  DirectThreadState $make(CopyWithData data) => DirectThreadState(
    toolStatus: data.get(#toolStatus, or: $value.toolStatus),
    scheduled: data.get(#scheduled, or: $value.scheduled),
    languageResult: data.get(#languageResult, or: $value.languageResult),
    editFailed: data.get(#editFailed, or: $value.editFailed),
    stagedForwards: data.get(#stagedForwards, or: $value.stagedForwards),
    forwardSource: data.get(#forwardSource, or: $value.forwardSource),
    forwardSendFailed: data.get(
      #forwardSendFailed,
      or: $value.forwardSendFailed,
    ),
    pinnedMessages: data.get(#pinnedMessages, or: $value.pinnedMessages),
    pinBusy: data.get(#pinBusy, or: $value.pinBusy),
    pinRevision: data.get(#pinRevision, or: $value.pinRevision),
    pinFailed: data.get(#pinFailed, or: $value.pinFailed),
    pinSyncFailed: data.get(#pinSyncFailed, or: $value.pinSyncFailed),
    cached: data.get(#cached, or: $value.cached),
    peerReadThrough: data.get(#peerReadThrough, or: $value.peerReadThrough),
    status: data.get(#status, or: $value.status),
    messages: data.get(#messages, or: $value.messages),
    historyAnchor: data.get(#historyAnchor, or: $value.historyAnchor),
    windowRevision: data.get(#windowRevision, or: $value.windowRevision),
    hasNewer: data.get(#hasNewer, or: $value.hasNewer),
    loadingNewer: data.get(#loadingNewer, or: $value.loadingNewer),
    newerError: data.get(#newerError, or: $value.newerError),
    hasOlder: data.get(#hasOlder, or: $value.hasOlder),
    loadingOlder: data.get(#loadingOlder, or: $value.loadingOlder),
    olderError: data.get(#olderError, or: $value.olderError),
    pendingDrafts: data.get(#pendingDrafts, or: $value.pendingDrafts),
    failedDrafts: data.get(#failedDrafts, or: $value.failedDrafts),
    invalidDraft: data.get(#invalidDraft, or: $value.invalidDraft),
    replyTarget: data.get(#replyTarget, or: $value.replyTarget),
    replyNavigationStatus: data.get(
      #replyNavigationStatus,
      or: $value.replyNavigationStatus,
    ),
    replyNavigationId: data.get(
      #replyNavigationId,
      or: $value.replyNavigationId,
    ),
    reactingMessageIds: data.get(
      #reactingMessageIds,
      or: $value.reactingMessageIds,
    ),
    failedReactions: data.get(#failedReactions, or: $value.failedReactions),
    reactionRevision: data.get(#reactionRevision, or: $value.reactionRevision),
    deletingMessageIds: data.get(
      #deletingMessageIds,
      or: $value.deletingMessageIds,
    ),
    failedDeletionIds: data.get(
      #failedDeletionIds,
      or: $value.failedDeletionIds,
    ),
    failedAttachmentCleanupIds: data.get(
      #failedAttachmentCleanupIds,
      or: $value.failedAttachmentCleanupIds,
    ),
    deletedMessageIds: data.get(
      #deletedMessageIds,
      or: $value.deletedMessageIds,
    ),
    selectedMessageIds: data.get(
      #selectedMessageIds,
      or: $value.selectedMessageIds,
    ),
    failedForwards: data.get(#failedForwards, or: $value.failedForwards),
    forwarding: data.get(#forwarding, or: $value.forwarding),
    forwardedCount: data.get(#forwardedCount, or: $value.forwardedCount),
    copyFailed: data.get(#copyFailed, or: $value.copyFailed),
  );

  @override
  DirectThreadStateCopyWith<$R2, DirectThreadState, $Out2> $chain<$R2, $Out2>(
    Then<$Out2, $R2> t,
  ) => _DirectThreadStateCopyWithImpl<$R2, $Out2>($value, $cast, t);
}
