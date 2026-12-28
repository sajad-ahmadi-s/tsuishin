import '../widgets/delivery_dialogs.dart';

import 'package:tsuishin/features/profile/widgets/preview_avatar.dart';
import 'package:tsuishin/app/widgets/branding/paper_background.dart';
import 'package:tsuishin/app/widgets/navigation/chat_navigation_bar.dart';
import 'package:tsuishin/features/direct_messages/widgets/floating_date.dart';
import 'package:tsuishin/features/direct_messages/widgets/message_composer.dart';
import 'package:tsuishin/features/direct_messages/widgets/reply_quote.dart';
import 'package:tsuishin/features/direct_messages/widgets/message_timeline.dart';
import 'package:tsuishin/core/storage/avatar_cache.dart';
import 'package:tsuishin/features/voice_messages/cubit/voice_recording_cubit.dart';
import 'package:tsuishin/features/voice_messages/cubit/voice_playback_cubit.dart';
import 'package:tsuishin/features/voice_messages/data/voice_recording_repository.dart';
import 'package:tsuishin/features/voice_messages/data/voice_playback_repository.dart';
import 'package:tsuishin/features/voice_messages/view/voice_recording_composer.dart';
import 'package:tsuishin/features/groups/cubit/group_cubit.dart';
import 'package:tsuishin/features/groups/models/group_details.dart';
import 'package:tsuishin/features/groups/data/group_repository.dart';
import 'package:tsuishin/features/groups/view/group_page.dart';
import 'package:tsuishin/features/direct_messages/widgets/direct_chat_title.dart';
import 'package:tsuishin/features/profile/data/profile_repository.dart';
import 'package:tsuishin/features/profile/models/profile_details.dart';
import 'package:tsuishin/features/attachments/data/attachment_repository.dart';
import 'package:tsuishin/features/attachments/cubit/attachment_batch_cubit.dart';
import 'package:tsuishin/features/attachments/models/attachment_batch_item.dart';
import 'package:tsuishin/features/attachments/view/attachment_draggable_sheet.dart';
import 'package:tsuishin/features/presence/cubit/presence_cubit.dart';
import 'package:tsuishin/features/direct_messages/widgets/message_actions.dart';
import 'package:tsuishin/features/direct_messages/widgets/forward_message_quote.dart';
import 'package:tsuishin/features/direct_messages/cubit/inbox_cubit.dart';
import 'package:tsuishin/features/direct_messages/view/contact_picker.dart';
import 'package:tsuishin/features/direct_messages/view/contact_profile_page.dart';
import 'package:tsuishin/features/direct_messages/view/conversation_search_page.dart';
import 'package:tsuishin/features/direct_messages/logic/message_selection.dart';

import 'package:scroll_to_index/scroll_to_index.dart';
import 'package:tsuishin/features/direct_messages/widgets/chat_loading.dart';
import 'package:tsuishin/features/direct_messages/widgets/pinned_message_banner.dart';

import 'dart:async';

import 'package:cupertino_ui/cupertino_ui.dart'
    show showCupertinoSheet, CupertinoPageScaffold, CupertinoPageRoute;

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tsuishin/features/direct_messages/cubit/direct_thread_cubit.dart';
import 'package:tsuishin/features/direct_messages/data/direct_message_repository.dart';
import 'package:tsuishin/features/direct_messages/models/direct_message.dart';
import 'package:tsuishin/l10n/app_localizations.dart';
import 'package:ui_kit/ui_kit.dart';

class DirectThreadPage extends StatelessWidget {
  const DirectThreadPage({
    super.key,
    required this.repository,
    required this.accountId,
    required this.conversation,
    this.presence,
    this.attachments,
    this.transfers,
    this.profileRepository,
    this.initialMessage,
    this.forwardSource,
    this.forwardAuthor,
    this.forwardMessages = const [],
  });

  final DirectMessageRepository repository;
  final String accountId;
  final DirectConversation conversation;
  final PresenceCubit? presence;
  final AttachmentRepository? attachments;
  final AttachmentBatchCubit? transfers;
  final ProfileRepository? profileRepository;
  final DirectMessage? initialMessage;
  final String? forwardSource;
  final String? forwardAuthor;
  final List<DirectMessage> forwardMessages;

  @override
  Widget build(BuildContext context) => MultiBlocProvider(
    providers: [
      if (conversation.isGroup && repository is GroupRepository)
        BlocProvider<GroupCubit>(
          create: (_) => GroupCubit(
            repository as GroupRepository,
            repository,
            accountId,
            groupId: conversation.id,
          )..watchThread(),
        ),
      BlocProvider(
        create: (_) {
          final cubit = DirectThreadCubit(
            repository,
            conversation.id,
            initialReply: forwardSource == null
                ? context
                      .read<InboxCubit?>()
                      ?.state
                      .settings(conversation.id)
                      .reply
                : null,
            attachments: attachments,
          );
          if (forwardSource case final source?) {
            cubit.stageForwards(source, forwardMessages);
          }
          unawaited(cubit.start(initialMessage: initialMessage));
          return cubit;
        },
      ),
      if (attachments != null) ...[
        BlocProvider(
          create: (_) => VoiceRecordingCubit(DeviceVoiceRecordingRepository()),
        ),
        BlocProvider(
          create: (_) =>
              VoicePlaybackCubit(DeviceVoicePlaybackRepository(attachments!)),
        ),
      ],
      if (transfers case final shared?)
        BlocProvider<AttachmentBatchCubit>.value(value: shared)
      else if (attachments != null)
        BlocProvider(
          create: (_) => AttachmentBatchCubit(attachments!, conversation.id),
        ),
    ],
    child: _DirectThreadView(
      repository: repository,
      conversationId: conversation.id,
      initialUnread: conversation.unreadCount,
      accountId: accountId,
      contact: conversation.contact,
      isGroup: conversation.isGroup,
      presence: presence,
      attachments: attachments,
      profileRepository: profileRepository,
      forwardAuthor: forwardAuthor,
    ),
  );
}

class _DirectThreadView extends StatefulWidget {
  const _DirectThreadView({
    required this.repository,
    required this.conversationId,
    required this.initialUnread,
    required this.accountId,
    required this.contact,
    required this.isGroup,
    this.presence,
    this.attachments,
    this.profileRepository,
    this.forwardAuthor,
  });

  final DirectMessageRepository repository;
  final String conversationId;
  final int initialUnread;

  final String accountId;
  final DirectContact contact;
  final bool isGroup;
  final PresenceCubit? presence;
  final AttachmentRepository? attachments;
  final ProfileRepository? profileRepository;
  final String? forwardAuthor;

  @override
  State<_DirectThreadView> createState() => _DirectThreadViewState();
}

class _DirectThreadViewState extends State<_DirectThreadView> {
  final _composer = TextEditingController();
  late final InboxCubit? _inbox;
  late final DirectThreadCubit _thread;
  Timer? _draftTimer;
  DateTime? _lastTyping;
  String _lastInput = '';
  void _typing(bool active) {
    if (widget.contact.id == widget.accountId ||
        _inbox == null ||
        _inbox.isClosed) {
      return;
    }
    final now = DateTime.now();
    if (active &&
        _lastTyping != null &&
        now.difference(_lastTyping!) < const Duration(seconds: 2)) {
      return;
    }
    if (!active && _lastTyping == null) return;
    _lastTyping = active ? now : null;
    unawaited(_inbox.sendTyping(widget.conversationId, active));
  }

  void _focusChanged() {
    if (!_composerFocus.hasFocus) _typing(false);
  }

  void _draftChanged() {
    if (_composer.text != _lastInput) {
      _lastInput = _composer.text;
      _typing(_composerFocus.hasFocus && _composer.text.trim().isNotEmpty);
    }
    _draftTimer?.cancel();
    if (_composer.text.isEmpty) {
      _saveDraft();
    } else {
      _draftTimer = Timer(const Duration(milliseconds: 300), _saveDraft);
    }
  }

  void _saveDraft() {
    _draftTimer?.cancel();
    if (_thread.state.stagedForwards.isNotEmpty) return;
    unawaited(
      _inbox?.saveDraft(
        widget.conversationId,
        _composer.text,
        _thread.state.replyTarget,
      ),
    );
  }

  final _composerFocus = FocusNode();
  final _scroll = AutoScrollController(
    axis: Axis.vertical,
    keepScrollOffset: false,
  );
  final _latestVisible = ValueNotifier(true);
  final _visibleDate = ValueNotifier<DateTime?>(null);
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    _inbox = context.read<InboxCubit?>();
    _thread = context.read<DirectThreadCubit>();
    final saved = _inbox?.state.settings(widget.conversationId);
    if (saved != null && _thread.state.stagedForwards.isEmpty) {
      _composer.text = saved.draft;
    }
    _lastInput = _composer.text;
    _composerFocus.addListener(_focusChanged);
    _composer.addListener(_draftChanged);
    if (saved?.markedUnread == true) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _inbox?.clearUnreadFlag(widget.conversationId);
      });
    }
    _scroll.addListener(_onScroll);
    if (!widget.isGroup && widget.contact.id != widget.accountId) {
      widget.presence?.watchThread(widget.conversationId);
    }
    _lifecycle = AppLifecycleListener(
      onResume: _markLatest,
      onPause: () {
        _saveDraft();
        _typing(false);
        unawaited(context.read<VoiceRecordingCubit?>()?.cancel());
        unawaited(context.read<VoicePlaybackCubit?>()?.pause());
      },
    );
  }

  void _onScroll() {
    if (!_scroll.hasClients) return;
    final wasVisible = _latestVisible.value;
    _latestVisible.value = _scroll.position.extentBefore < 24;
    if (!wasVisible && _latestVisible.value) _markLatest();
  }

  void _markLatest() {
    if (!_latestVisible.value ||
        WidgetsBinding.instance.lifecycleState != AppLifecycleState.resumed) {
      return;
    }
    final cubit = context.read<DirectThreadCubit>();
    if (cubit.state.hasNewer ||
        !_scroll.hasClients ||
        _scroll.position.extentBefore >= 24) {
      return;
    }
    final latest = cubit.state.messages.firstOrNull;
    if (latest != null && ModalRoute.of(context)?.isCurrent == true) {
      unawaited(
        cubit.markRead(
          latest.sequence,
          onRead: () => _inbox?.acknowledgeRead(widget.conversationId),
        ),
      );
    }
  }

  Future<void> _send(String body) async {
    final cubit = context.read<DirectThreadCubit>();
    final inHistory = cubit.state.historyAnchor != null;
    final sending = cubit.send(body);
    if (!cubit.state.invalidDraft && _composer.text.trim() == body.trim()) {
      _composer.clear();
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (inHistory || !mounted || !_scroll.hasClients) return;
        if (MediaQuery.disableAnimationsOf(context)) {
          _scroll.jumpTo(0);
        } else {
          _scroll.animateTo(
            0,
            duration: const Duration(milliseconds: 240),
            curve: Curves.easeOut,
          );
        }
      });
    }
    await sending;
  }

  Future<void> _sendForward() async {
    final cubit = context.read<DirectThreadCubit>();
    if (cubit.state.historyAnchor != null) await cubit.jumpLatest();
    if (!mounted) return;
    final text = _composer.text.trim();
    if (text.isNotEmpty) {
      _composer.clear();
      unawaited(cubit.send(text));
    }
    await cubit.sendStagedForwards();
    if (!mounted || !_scroll.hasClients) return;
    _scroll.jumpTo(0);
  }

  Future<void> _startVoiceRecording() async {
    await context.read<VoicePlaybackCubit>().pause();
    if (!mounted) return;
    await context.read<VoiceRecordingCubit>().start();
  }

  Future<void> _attach(Widget identity) async {
    final repository = widget.attachments;
    if (repository == null) return;
    final cubit = context.read<DirectThreadCubit>();
    final batch = context.read<AttachmentBatchCubit?>();
    _composerFocus.unfocus();
    final sent = await showCupertinoSheet<bool>(
      context: context,
      enableDrag: false,
      topGap:
          ((MediaQuery.viewPaddingOf(context).top + 4) /
                  MediaQuery.sizeOf(context).height)
              .clamp(0.0, 0.9),
      scrollableBuilder: (sheetContext, _) => AttachmentDraggableSheet(
        title: IgnorePointer(child: identity),
        repository: repository,
        conversationId: widget.conversationId,
        batchCubit: batch,
        onDismiss: (sent) => Navigator.of(sheetContext).pop(sent),
      ),
    );
    if (!mounted || cubit.isClosed || sent != true) return;
    await cubit.refresh();
    if (!mounted || !_scroll.hasClients) return;
    _scroll.jumpTo(0);
  }

  Future<void> _openProfile() async {
    if (widget.isGroup) {
      final groups = widget.repository;
      final group = context.read<GroupCubit?>();
      if (groups is! GroupRepository || group == null) return;
      final left = await Navigator.of(context).push<bool>(
        CupertinoPageRoute(
          builder: (_) => GroupPage(
            inbox: context.read<InboxCubit?>(),
            attachments: widget.attachments,
            groups: groups as GroupRepository,
            messages: widget.repository,
            accountId: widget.accountId,
            groupId: widget.conversationId,
            profileRepository: widget.profileRepository,
            onConversation: (conversation, initialMessage) =>
                Navigator.of(context).push<void>(
                  CupertinoPageRoute(
                    builder: (_) => BlocProvider<InboxCubit>.value(
                      value: context.read<InboxCubit>(),
                      child: DirectThreadPage(
                        repository: widget.repository,
                        accountId: widget.accountId,
                        conversation: conversation,
                        initialMessage: initialMessage,
                        presence: widget.presence,
                        attachments: widget.attachments,
                        profileRepository: widget.profileRepository,
                      ),
                    ),
                  ),
                ),
          ),
        ),
      );
      if (mounted && left == true) {
        Navigator.of(context).pop();
        return;
      }
      if (mounted && !group.isClosed) await group.load(includeContacts: false);
      return;
    }
    final cubit = context.read<DirectThreadCubit>();
    final source = widget.profileRepository;
    final result = await Navigator.of(context).push<Object?>(
      CupertinoPageRoute(
        builder: (profileContext) => ContactProfilePage(
          contact: widget.contact,
          conversationId: widget.conversationId,
          attachments: widget.attachments,
          details: source is ProfileDetailsRepository
              ? source as ProfileDetailsRepository
              : null,
          inConversation: true,
          onSearch: () async {
            final message = await Navigator.of(profileContext)
                .push<DirectMessage>(
                  CupertinoPageRoute(
                    builder: (_) => ConversationSearchPage(
                      repository: widget.repository,
                      conversationId: widget.conversationId,
                      accountId: widget.accountId,
                      contact: widget.contact,
                    ),
                  ),
                );
            if (profileContext.mounted && message != null) {
              Navigator.of(profileContext).pop(message);
            }
          },
        ),
      ),
    );
    if (mounted && result is DirectMessage && !cubit.isClosed) {
      await cubit.revealSearchResult(result);
    }
  }

  Future<void> _forward(List<String> ids) async {
    final cubit = context.read<DirectThreadCubit>();
    final target = await showCupertinoSheet<DirectConversation>(
      context: context,
      scrollableBuilder: (sheetContext, controller) => BlocProvider(
        create: (_) => InboxCubit(widget.repository, widget.accountId)..start(),
        child: ContactPicker(
          sheet: true,
          scrollController: controller,
          title: AppLocalizations.of(sheetContext)!.forwardMessage,
          includeGroups: true,
        ),
      ),
    );
    if (mounted && target != null && !cubit.isClosed) {
      final messages = selectedMessages(cubit.state.messages, ids);
      if (messages.isEmpty) return;
      cubit.clearSelection();
      await Navigator.of(context).push<void>(
        CupertinoPageRoute(
          builder: (_) => DirectThreadPage(
            repository: widget.repository,
            accountId: widget.accountId,
            conversation: target,
            presence: widget.presence,
            attachments: widget.attachments,
            profileRepository: widget.profileRepository,
            forwardSource: widget.conversationId,
            forwardAuthor:
                messages.every(
                  (message) => message.senderId == widget.accountId,
                )
                ? AppLocalizations.of(context)!.you
                : widget.contact.name,
            forwardMessages: messages,
          ),
        ),
      );
    }
  }

  Future<void> _deleteSelected() async {
    final cubit = context.read<DirectThreadCubit>();
    final ids = List<String>.of(cubit.state.selectedMessageIds);
    final confirmed = await confirmMessageDeletion(context, multiple: true);
    if (confirmed != true || cubit.isClosed) return;
    for (final id in ids) {
      await cubit.deleteMessage(id);
    }
    cubit.clearSelection();
  }

  @override
  void dispose() {
    if (!widget.isGroup) widget.presence?.watchThread(null);
    _saveDraft();
    _typing(false);
    _lifecycle.dispose();
    _scroll.dispose();
    _latestVisible.dispose();
    _visibleDate.dispose();
    _composerFocus.dispose();
    _composer.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    final cubit = context.watch<DirectThreadCubit>();
    final state = cubit.state;
    final unread = context.select<InboxCubit?, int>(
      (inbox) =>
          inbox?.state.conversations
              .where((chat) => chat.id == widget.conversationId)
              .firstOrNull
              ?.unreadCount ??
          widget.initialUnread,
    );
    context.select<
      AttachmentBatchCubit?,
      List<
        (
          String,
          AttachmentBatchItemStatus,
          Object?,
          Object?,
          bool,
          int?,
          int?,
          bool,
          String?,
        )
      >
    >(
      (batch) => [
        for (final item in batch?.state.items ?? const <AttachmentBatchItem>[])
          (
            item.id,
            item.status,
            item.file,
            item.thumbnail,
            item.isPhoto,
            item.width,
            item.height,
            item.cleanupFailed,
            item.fileName,
          ),
      ],
    );
    final transfers =
        context.read<AttachmentBatchCubit?>()?.state.items ??
        const <AttachmentBatchItem>[];
    final group = context.select<GroupCubit?, GroupDetails?>(
      (cubit) => cubit?.state.details,
    );
    final groupAccessDenied = context.select<GroupCubit?, bool>(
      (cubit) => cubit?.state.failure == GroupFailure.accessDenied,
    );
    if (groupAccessDenied) {
      return CupertinoPageScaffold(
        backgroundColor: UiTheme.of(context).colors.cream0,
        navigationBar: ChatNavigationBar(
          title: UiText.h3(strings.groupDetails),
          onBack: () => Navigator.of(context).maybePop(),
        ),
        child: Center(child: UiInlineMessage(title: strings.groupAccessDenied)),
      );
    }
    final contact = group == null
        ? widget.contact
        : DirectContact(group.id, group.name, group.photoUrl);
    final colors = UiTheme.of(context).colors;
    final avatar = PreviewAvatar(
      name: contact.name,
      size: 46,
      image: contact.avatarUrl == null
          ? null
          : cachedAvatarImage(context, contact.avatarUrl!),
    );
    final typing = context.select<InboxCubit?, bool>(
      (inbox) =>
          inbox?.state.typingIds.contains(widget.conversationId) ?? false,
    );
    final self = contact.id == widget.accountId && !widget.isGroup;
    final identity = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        avatar,
        const SizedBox(width: 10),
        Flexible(
          child: UiPressable(
            semanticLabel: widget.isGroup
                ? strings.groupDetails
                : strings.profile,
            onTap: self ? null : _openProfile,
            child: AnimatedSwitcher(
              duration: MediaQuery.disableAnimationsOf(context)
                  ? Duration.zero
                  : UiTheme.of(context).motion.fast,
              child: self
                  ? ChatTitle(
                      name: strings.savedMessages,
                      status: strings.personalNotes,
                    )
                  : typing
                  ? ChatTitle(
                      key: const ValueKey('typing'),
                      name: contact.name,
                      status: strings.typingStatus,
                    )
                  : widget.isGroup
                  ? ChatTitle(
                      name: contact.name,
                      status: group == null
                          ? strings.groupConversation
                          : strings.groupMemberCount(group.members.length),
                    )
                  : DirectChatTitle(
                      name: contact.name,
                      presence: widget.presence,
                    ),
            ),
          ),
        ),
      ],
    );
    final headerInset =
        MediaQuery.viewPaddingOf(context).top + ChatNavigationBar.threadHeight;
    return MultiBlocListener(
      listeners: [
        if (widget.attachments != null)
          BlocListener<AttachmentBatchCubit, AttachmentBatchState>(
            listenWhen: (previous, next) =>
                next.items.length > previous.items.length,
            listener: (context, state) {
              if (cubit.state.historyAnchor != null) {
                unawaited(cubit.jumpLatest());
                return;
              }
              WidgetsBinding.instance.addPostFrameCallback((_) {
                if (mounted && _scroll.hasClients) _scroll.jumpTo(0);
              });
            },
          ),
        if (widget.attachments != null)
          BlocListener<AttachmentBatchCubit, AttachmentBatchState>(
            listenWhen: (previous, next) =>
                previous.items
                    .where(
                      (item) => item.status == AttachmentBatchItemStatus.sent,
                    )
                    .length <
                next.items
                    .where(
                      (item) => item.status == AttachmentBatchItemStatus.sent,
                    )
                    .length,
            listener: (context, state) {
              final batch = context.read<AttachmentBatchCubit>();
              batch.acknowledge(
                cubit.state.messages.map((message) => message.id),
              );
              if (state.items.any(
                (item) => item.status == AttachmentBatchItemStatus.sent,
              )) {
                unawaited(cubit.refresh());
              }
            },
          ),
        BlocListener<DirectThreadCubit, DirectThreadState>(
          listenWhen: (previous, next) =>
              previous.replyTarget != next.replyTarget,
          listener: (_, state) {
            _saveDraft();
            if (state.replyTarget == null) return;
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (mounted) _composerFocus.requestFocus();
            });
          },
        ),
        BlocListener<DirectThreadCubit, DirectThreadState>(
          listenWhen: (previous, next) =>
              previous.replyNavigationStatus != next.replyNavigationStatus,
          listener: (context, state) async {
            final id = state.replyNavigationId;
            if (state.replyNavigationStatus != ReplyNavigationStatus.success ||
                id == null) {
              return;
            }
            final reduceMotion = MediaQuery.disableAnimationsOf(context);
            await WidgetsBinding.instance.endOfFrame;
            if (!mounted || !context.mounted) return;
            for (var attempt = 0; attempt < 2; attempt++) {
              if (!mounted || !_scroll.hasClients) return;
              final current = cubit.state;
              if (current.replyNavigationId != id ||
                  current.replyNavigationStatus !=
                      ReplyNavigationStatus.success) {
                return;
              }
              final messageIndex = current.messages.indexWhere(
                (message) => message.id == id,
              );
              if (messageIndex < 0) return;
              final drafts = [...current.pendingDrafts, ...current.failedDrafts]
                  .where(
                    (draft) => !current.messages.any(
                      (message) => message.id == draft.id,
                    ),
                  )
                  .length;
              final pendingTransfers =
                  (context.read<AttachmentBatchCubit?>()?.state.items ??
                          const <AttachmentBatchItem>[])
                      .where(
                        (item) => !current.messages.any(
                          (message) => message.id == item.id,
                        ),
                      )
                      .length;
              final index = messageIndex + drafts + pendingTransfers;
              if (current.historyAnchor == id) {
                final position = _scroll.position;
                final center = 0.0.clamp(
                  position.minScrollExtent,
                  position.maxScrollExtent,
                );
                if (position.pixels != center) _scroll.jumpTo(center);
              } else {
                await _scroll.scrollToIndex(
                  index,
                  duration: reduceMotion
                      ? const Duration(milliseconds: 1)
                      : const Duration(milliseconds: 240),
                  preferPosition: AutoScrollPosition.middle,
                );
              }
              if (!mounted || !context.mounted) return;
              final latest = cubit.state;
              final latestIndex = latest.messages.indexWhere(
                (message) => message.id == id,
              );
              final latestDrafts =
                  [...latest.pendingDrafts, ...latest.failedDrafts]
                      .where(
                        (draft) => !latest.messages.any(
                          (message) => message.id == draft.id,
                        ),
                      )
                      .length;
              final latestTransfers =
                  context
                      .read<AttachmentBatchCubit?>()
                      ?.state
                      .items
                      .where(
                        (item) => !latest.messages.any(
                          (message) => message.id == item.id,
                        ),
                      )
                      .length ??
                  0;
              if (latest.replyNavigationId != id || latestIndex < 0) return;
              if (latestIndex + latestDrafts + latestTransfers != index) {
                continue;
              }
              unawaited(
                _scroll.highlight(
                  index,
                  animated: !reduceMotion,
                  highlightDuration: const Duration(milliseconds: 900),
                ),
              );
              return;
            }
          },
        ),
        if (widget.attachments != null)
          BlocListener<DirectThreadCubit, DirectThreadState>(
            listenWhen: (previous, next) => previous.messages != next.messages,
            listener: (context, state) => context
                .read<AttachmentBatchCubit>()
                .acknowledge(state.messages.map((message) => message.id)),
          ),
        BlocListener<DirectThreadCubit, DirectThreadState>(
          listenWhen: (previous, next) =>
              previous.historyAnchor != next.historyAnchor ||
              previous.hasNewer != next.hasNewer ||
              previous.messages.firstOrNull?.id !=
                  next.messages.firstOrNull?.id,
          listener: (context, state) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (!mounted || !_scroll.hasClients) return;
              _onScroll();
              if (_latestVisible.value) _markLatest();
            });
          },
        ),
      ],
      child: PopScope(
        canPop: state.selectedMessageIds.isEmpty,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop) cubit.clearSelection();
        },
        child: CupertinoPageScaffold(
          backgroundColor: UiTheme.of(context).colors.cream0,
          resizeToAvoidBottomInset: false,
          child: Scaffold(
            backgroundColor: Colors.transparent,
            extendBody: true,
            resizeToAvoidBottomInset: false,
            bottomNavigationBar: state.selectedMessageIds.isNotEmpty
                ? null
                : DecoratedBox(
                    decoration: BoxDecoration(
                      color: colors.cream1,
                      border: Border(
                        top: BorderSide(color: colors.cream2, width: 0),
                      ),
                    ),
                    child: SafeArea(
                      top: false,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 8,
                        ),
                        child: VoiceRecordingComposer(
                          onSend: (file) {
                            context.read<AttachmentBatchCubit>().enqueueFile(
                              file,
                            );
                            WidgetsBinding.instance.addPostFrameCallback((_) {
                              if (mounted && _scroll.hasClients) {
                                _scroll.jumpTo(0);
                              }
                            });
                          },
                          child: ValueListenableBuilder<TextEditingValue>(
                            valueListenable: _composer,
                            builder: (_, value, _) => MessageComposer(
                              controller: _composer,
                              focusNode: _composerFocus,
                              messageLabel: strings.messageField,
                              sendLabel: strings.sendMessage,
                              attachLabel: strings.attachTitle,
                              onAttach: widget.attachments == null
                                  ? null
                                  : () => _attach(identity),
                              onRecord: widget.attachments == null
                                  ? null
                                  : () {
                                      _composerFocus.unfocus();
                                      unawaited(_startVoiceRecording());
                                    },
                              recordLabel: strings.recordVoice,
                              sending: false,
                              showSend: state.stagedForwards.isNotEmpty,
                              reply: state.stagedForwards.isNotEmpty
                                  ? ForwardMessageQuote(
                                      message: state.stagedForwards.first,
                                      count: state.stagedForwards.length,
                                      attachments: widget.attachments,
                                      author: widget.forwardAuthor == null
                                          ? strings.forwardMessage
                                          : strings.forwardedFrom(
                                              widget.forwardAuthor!,
                                            ),
                                    )
                                  : state.replyTarget == null
                                  ? null
                                  : ReplyQuote(
                                      author:
                                          state.replyTarget!.senderId ==
                                              widget.accountId
                                          ? strings.you
                                          : contact.name,
                                      preview: state.replyTarget!.body,
                                    ),
                              cancelReplyLabel: strings.cancelReply,
                              onCancelReply: state.stagedForwards.isNotEmpty
                                  ? cubit.cancelStagedForwards
                                  : cubit.cancelReply,
                              onSchedule:
                                  cubit.supportsDelivery &&
                                      state.stagedForwards.isEmpty &&
                                      state.replyTarget == null &&
                                      value.text.trim().isNotEmpty
                                  ? () => pickDelivery(context, _composer)
                                  : null,
                              onSend: state.stagedForwards.isNotEmpty
                                  ? (state.forwarding
                                        ? null
                                        : () => _sendForward())
                                  : value.text.trim().isEmpty
                                  ? null
                                  : () => _send(value.text),
                              failureLabel: state.invalidDraft
                                  ? strings.invalidDraft
                                  : null,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
            extendBodyBehindAppBar: true,
            appBar: ChatNavigationBar(
              thread: true,
              trailing: state.selectedMessageIds.isNotEmpty
                  ? Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        UiIconButton(
                          icon: UiIconKind.copy,
                          size: 40,
                          tooltip: strings.copyMessage,
                          onPressed: () =>
                              copyMessages(context, state.selectedMessageIds),
                        ),
                        UiIconButton(
                          icon: UiIconKind.arrowR,
                          size: 40,
                          tooltip: strings.forwardMessage,
                          onPressed: state.forwarding
                              ? null
                              : () => _forward(state.selectedMessageIds),
                        ),
                        if (canDeleteSelection(
                          state.messages,
                          state.selectedMessageIds,
                          widget.accountId,
                        ))
                          UiIconButton(
                            icon: UiIconKind.trash,
                            size: 40,
                            tooltip: strings.deleteMessageAction,
                            onPressed: _deleteSelected,
                          ),
                      ],
                    )
                  : cubit.supportsDelivery
                  ? UiIconButton.plain(
                      icon: UiIconKind.clock,
                      tooltip: strings.scheduledTexts,
                      onPressed: () => scheduledDialog(context),
                    )
                  : null,
              onBack: state.selectedMessageIds.isNotEmpty
                  ? cubit.clearSelection
                  : () => Navigator.of(context).maybePop(),
              title: state.selectedMessageIds.isNotEmpty
                  ? UiText.h3(
                      strings.selectedMessages(state.selectedMessageIds.length),
                    )
                  : identity,
            ),
            body: SafeArea(
              top: false,
              bottom: false,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  // extendBody includes the measured bottom bar in the body's padding.
                  Builder(
                    builder: (bodyContext) => PaperBackground(
                      bottom: state.selectedMessageIds.isEmpty
                          ? MediaQuery.paddingOf(bodyContext).bottom
                          : 0,
                    ),
                  ),
                  Stack(
                    fit: StackFit.expand,
                    children: [
                      if ((state.status == DirectThreadStatus.initial ||
                              state.status == DirectThreadStatus.loading) &&
                          state.messages.isEmpty &&
                          transfers.isEmpty)
                        const SingleChildScrollView(
                          child: ChatLoading(thread: true),
                        )
                      else
                        MessageTimeline(
                          initialUnread: widget.initialUnread,
                          unread: unread,
                          state: state,
                          accountId: widget.accountId,
                          peerName: contact.name,
                          senderNames: {
                            if (group != null)
                              for (final member in group.members)
                                member.contact.id: member.contact.name,
                          },
                          controller: _scroll,
                          loadOlder: cubit.loadOlder,
                          loadNewer: cubit.loadNewer,
                          visibleDate: _visibleDate,
                          headerInset:
                              headerInset +
                              (state.pinnedMessages.isEmpty
                                  ? 0
                                  : PinnedMessageBanner.heightOf(context) + 4),
                          onForward: _forward,
                          attachments: widget.attachments,
                          transfers: transfers,
                        ),
                      JumpLatest(
                        unread: unread,
                        latestVisible: _latestVisible,
                        hasNewer: state.hasNewer,
                        onJump: () {
                          if (state.historyAnchor != null) {
                            unawaited(cubit.jumpLatest());
                          } else if (_scroll.hasClients) {
                            _scroll.jumpTo(0);
                          }
                        },
                      ),
                    ],
                  ),
                  if (state.pinnedMessages.isNotEmpty)
                    PositionedDirectional(
                      top: headerInset,
                      start: 0,
                      end: 0,
                      child: PinnedMessageBanner(
                        messages: state.pinnedMessages,
                        onOpen: cubit.revealSearchResult,
                        onUnpin: state.pinBusy
                            ? null
                            : (message) => cubit.setMessagePin(message, false),
                      ),
                    ),
                  PositionedDirectional(
                    top:
                        headerInset +
                        (state.pinnedMessages.isEmpty
                            ? 0
                            : PinnedMessageBanner.heightOf(context) + 4),
                    start: 12,
                    end: 12,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (state.editFailed)
                          UiInlineMessage(
                            title: strings.editFailed,
                            tone: UiFeedbackTone.danger,
                          ),
                        if (state.pinFailed)
                          UiInlineMessage(
                            title: strings.pinFailed,
                            tone: UiFeedbackTone.danger,
                            child: Align(
                              alignment: AlignmentDirectional.centerEnd,
                              child: UiIconButton.plain(
                                icon: UiIconKind.x,
                                tooltip: MaterialLocalizations.of(context)
                                    .closeButtonLabel,
                                onPressed: cubit.dismissPinFailure,
                              ),
                            ),
                          ),
                        if (state.copyFailed)
                          UiInlineMessage(title: strings.copyFailed),
                        if (state.forwardSendFailed)
                          UiInlineMessage(
                            title: strings.forwardFailed,
                            tone: UiFeedbackTone.danger,
                          ),
                        if (state.forwardedCount > 0)
                          UiInlineMessage(
                            title: strings.messagesForwarded,
                            child: Align(
                              alignment: AlignmentDirectional.centerEnd,
                              child: UiIconButton.plain(
                                icon: UiIconKind.x,
                                tooltip: MaterialLocalizations.of(context)
                                    .closeButtonLabel,
                                onPressed: cubit.dismissForwardFeedback,
                              ),
                            ),
                          ),
                        if (state.failedForwards.isNotEmpty)
                          UiInlineMessage(
                            title: strings.forwardFailed,
                            child: UiIconButton(
                              icon: UiIconKind.refresh,
                              tooltip: strings.retry,
                              onPressed: state.forwarding
                                  ? null
                                  : cubit.retryForwards,
                            ),
                          ),
                        if (state.replyNavigationStatus ==
                            ReplyNavigationStatus.error)
                          UiInlineMessage(title: strings.replyUnavailable),

                        if (state.status == DirectThreadStatus.error)
                          UiInlineMessage(
                            title: strings.directUnavailable,
                            tone: UiFeedbackTone.danger,
                            child: UiAction.quiet(
                              label: strings.retry,
                              onPressed: () async {
                                await cubit.refresh();
                                if (mounted && _latestVisible.value) {
                                  _markLatest();
                                }
                              },
                            ),
                          ),
                      ],
                    ),
                  ),
                  PositionedDirectional(
                    top:
                        headerInset +
                        (state.pinnedMessages.isEmpty
                            ? 0
                            : PinnedMessageBanner.heightOf(context) + 4) +
                        UiTheme.of(context).spacing.sp3,
                    start: 0,
                    end: 0,
                    child: IgnorePointer(
                      child: Center(
                        child: ValueListenableBuilder<DateTime?>(
                          valueListenable: _visibleDate,
                          builder: (context, date, _) {
                            final value =
                                date ?? state.messages.firstOrNull?.sentAt;
                            return value == null
                                ? const SizedBox.shrink()
                                : FloatingDate(
                                    label: messageDateLabel(context, value),
                                  );
                          },
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
