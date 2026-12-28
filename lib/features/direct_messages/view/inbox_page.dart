import '../widgets/inbox_tools.dart';

import 'package:tsuishin/features/direct_messages/view/global_search_page.dart';
import 'package:tsuishin/features/direct_messages/cubit/global_search_cubit.dart';
import 'package:tsuishin/features/direct_messages/logic/chat_list.dart';
import 'package:tsuishin/features/direct_messages/widgets/chat_swipe.dart';
import 'package:tsuishin/app/widgets/navigation/root_navigation_bar.dart';
import 'package:tsuishin/features/direct_messages/widgets/conversation_row.dart';
import 'package:tsuishin/core/storage/avatar_cache.dart';
import 'package:tsuishin/features/presence/cubit/presence_cubit.dart';
import 'package:tsuishin/features/attachments/data/attachment_repository.dart';
import 'package:tsuishin/features/attachments/cubit/attachment_cleanup_cubit.dart';
import 'package:tsuishin/features/attachments/cubit/attachment_upload_sessions.dart';
import 'package:tsuishin/features/profile/data/profile_repository.dart';

import 'dart:ui' show ImageFilter;

import 'package:tsuishin/features/direct_messages/view/conversation_preview.dart';

import 'dart:async';

import 'package:cupertino_ui/cupertino_ui.dart'
    show showCupertinoSheet, CupertinoPageScaffold, CupertinoPageRoute;

import 'package:tsuishin/features/direct_messages/data/cached_direct_message_repository.dart';
import 'package:tsuishin/features/direct_messages/widgets/chat_loading.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tsuishin/features/authentication/cubit/authentication_cubit.dart';
import 'package:tsuishin/features/direct_messages/cubit/inbox_cubit.dart';
import 'package:tsuishin/features/direct_messages/data/direct_message_repository.dart';
import 'package:tsuishin/features/direct_messages/models/direct_message.dart';
import 'package:tsuishin/features/direct_messages/view/contact_picker.dart';
import 'package:tsuishin/features/direct_messages/view/contact_profile_page.dart';
import 'package:tsuishin/features/direct_messages/view/direct_thread_page.dart';
import 'package:tsuishin/l10n/app_localizations.dart';
import 'package:ui_kit/ui_kit.dart';
import 'package:tsuishin/features/settings/view/settings_page.dart';
import 'package:tsuishin/features/direct_messages/view/contacts_page.dart';

class InboxPage extends StatelessWidget {
  const InboxPage({
    super.key,
    required this.createRepository,
    required this.accountId,
    this.profiles,
    this.attachments,
  });

  final DirectMessageRepositoryFactory createRepository;
  final String accountId;
  final ProfileRepositoryFactory? profiles;
  final AttachmentRepository? attachments;

  @override
  Widget build(BuildContext context) {
    final content = RepositoryProvider<DirectMessageRepository>(
      create: (_) => createRepository(accountId),
      dispose: (repository) {
        if (repository is DirectMessageCache) {
          unawaited((repository as DirectMessageCache).close());
        }
      },
      child: MultiBlocProvider(
        providers: [
          BlocProvider(
            create: (context) =>
                InboxCubit(context.read<DirectMessageRepository>(), accountId)
                  ..start()
                  ..startDelivery(),
          ),
          if (attachments != null)
            BlocProvider(
              create: (_) => AttachmentCleanupCubit(attachments!)..run(),
            ),
        ],
        child: _MainNavigation(
          accountId: accountId,
          profiles: profiles,
          attachments: attachments,
        ),
      ),
    );
    final source = attachments;
    if (source == null) return content;
    return RepositoryProvider<AttachmentUploadSessions>(
      create: (_) => AttachmentUploadSessions(source),
      dispose: (sessions) => unawaited(sessions.close()),
      child: content,
    );
  }
}

class _InboxView extends StatelessWidget {
  const _InboxView({required this.accountId, this.profiles, this.attachments});

  final String accountId;
  final ProfileRepositoryFactory? profiles;
  final AttachmentRepository? attachments;

  Future<void> _chooseContact(BuildContext context) async {
    final inbox = context.read<InboxCubit>();
    final messages = context.read<DirectMessageRepository>();
    final profile = profiles?.call(accountId);
    final result = await showCupertinoSheet<Object?>(
      context: context,
      scrollableBuilder: (sheetContext, scrollController) => BlocProvider.value(
        value: inbox,
        child: ContactPicker(
          sheet: true,
          scrollController: scrollController,
          attachments: attachments,
          profileRepository: profile,
          repository: messages,
          accountId: accountId,
        ),
      ),
    );
    if (!context.mounted) return;
    if (result is DirectConversation) {
      await _openConversation(
        context,
        result,
        accountId: accountId,
        profiles: profiles,
        attachments: attachments,
      );
    } else if (result is ContactProfileSearchResult) {
      await _openConversation(
        context,
        result.conversation,
        accountId: accountId,
        profiles: profiles,
        attachments: attachments,
        initialMessage: result.message,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    final inbox = context.watch<InboxCubit>();
    final auth = context.watch<AuthenticationCubit>();
    final state = inbox.state;
    final cleanup = context.watch<AttachmentCleanupCubit?>();
    final localizations = MaterialLocalizations.of(context);
    final today = DateTime.now();
    final visible = visibleChats(
      state.conversations,
      state.preferences,
      folder: state.activeFolder,
      query: state.query,
      archived: state.showArchived,
    );
    return CupertinoPageScaffold(
      backgroundColor: UiTheme.of(context).colors.cream0,
      navigationBar: RootNavigationBar(
        brand: strings.appName,
        title: UiText.h3(
          state.showArchived ? strings.archivedChats : strings.chats,
        ),
        trailing: UiIconButton(
          icon: UiIconKind.squarePencil,
          active: true,
          cornerRadius: 13,
          tooltip: strings.newMessage,
          size: 44,
          onPressed: () => _chooseContact(context),
        ),
      ),
      child: Material(
        type: MaterialType.transparency,
        child: SafeArea(
          bottom: false,
          child: RefreshIndicator(
            onRefresh: inbox.refresh,
            child: _PullDownSearchList(
              onSearch: inbox.search,
              onGlobal: !inbox.supportsTools
                  ? null
                  : () async {
                      final result = await Navigator.of(context)
                          .push<SearchDestination>(
                            CupertinoPageRoute(
                              builder: (_) => BlocProvider.value(
                                value: inbox,
                                child: BlocProvider(
                                  create: (_) =>
                                      GlobalSearchCubit(inbox.tools!),
                                  child: GlobalSearchPage(
                                    initial: state.query,
                                    accountId: accountId,
                                  ),
                                ),
                              ),
                            ),
                          );
                      if (context.mounted && result != null) {
                        await _openConversation(
                          context,
                          result.chat,
                          accountId: accountId,
                          profiles: profiles,
                          attachments: attachments,
                          initialMessage: result.message,
                        );
                      }
                    },
              children: [
                InboxTools(inbox: inbox),
                if (cleanup?.state.status == AttachmentCleanupStatus.error)
                  UiInlineMessage(
                    title: strings.attachmentRemovalFailed,
                    child: UiAction.quiet(
                      label: strings.retry,
                      onPressed: cleanup!.run,
                    ),
                  ),
                if (auth.state.status == AuthenticationStatus.error)
                  UiInlineMessage(
                    title: strings.authFailed,
                    tone: UiFeedbackTone.danger,
                  ),
                if (state.preferenceError || state.readError)
                  UiInlineMessage(
                    title: state.readError
                        ? strings.chatReadError
                        : strings.chatSaveError,
                    tone: UiFeedbackTone.danger,
                  ),
                if (state.showArchived ||
                    state.preferences.values.any((entry) => entry.archived))
                  Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: UiAction.quiet(
                      label: state.showArchived
                          ? strings.chats
                          : strings.archivedChats,
                      leadingIcon: state.showArchived
                          ? UiIconKind.left
                          : UiIconKind.folder,
                      onPressed: inbox.toggleArchive,
                    ),
                  ),
                if (state.status == InboxStatus.loading) const ChatLoading(),
                if (state.status == InboxStatus.error)
                  UiInlineMessage(
                    title: strings.directUnavailable,
                    tone: UiFeedbackTone.danger,
                    child: UiAction.quiet(
                      label: strings.retry,
                      onPressed: inbox.refresh,
                    ),
                  ),
                if (state.status == InboxStatus.success &&
                    state.conversations.isEmpty)
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: UiText.body(strings.emptyInbox),
                  ),
                for (final (index, conversation) in visible.indexed) ...[
                  if (index > 0)
                    const UiHairline(inset: ConversationRow.textInset),
                  ChatSwipe(
                    key: ValueKey(conversation.id),
                    settings: state.settings(conversation.id),
                    unread:
                        conversation.unreadCount > 0 ||
                        state.settings(conversation.id).markedUnread,
                    onAction: (action) => inbox.act(conversation, action),
                    child: ConversationRow(
                      settings: state.settings(conversation.id),
                      name: conversation.contact.name,
                      image: conversation.contact.avatarUrl == null
                          ? null
                          : cachedAvatarImage(
                              context,
                              conversation.contact.avatarUrl!,
                            ),
                      preview: state.typingIds.contains(conversation.id)
                          ? strings.typingStatus
                          : conversation.previewContentType?.startsWith(
                                  'image/',
                                ) ==
                                true
                          ? strings.attachPhoto
                          : conversation.previewContentType == 'audio/mp4' &&
                                conversation.preview == 'voice-message.m4a'
                          ? strings.voiceMessage
                          : conversation.preview == ''
                          ? strings.messageDeleted
                          : conversation.preview ?? strings.emptyThread,
                      timestamp:
                          DateUtils.isSameDay(
                            today,
                            conversation.activityAt.toLocal(),
                          )
                          ? localizations.formatTimeOfDay(
                              TimeOfDay.fromDateTime(
                                conversation.activityAt.toLocal(),
                              ),
                              alwaysUse24HourFormat:
                                  MediaQuery.alwaysUse24HourFormatOf(context),
                            )
                          : localizations.formatShortDate(
                              conversation.activityAt.toLocal(),
                            ),
                      unreadCount: conversation.unreadCount == 0
                          ? null
                          : localizations.formatDecimal(
                              conversation.unreadCount,
                            ),
                      semanticLabel: conversation.unreadCount == 0
                          ? null
                          : '${conversation.contact.name}, ${strings.unreadMessages(conversation.unreadCount)}',
                      onPressed: () => _openConversation(
                        context,
                        conversation,
                        accountId: accountId,
                        profiles: profiles,
                        attachments: attachments,
                      ),
                      onLongPress: () async {
                        final repository = context
                            .read<DirectMessageRepository>();
                        final presence = conversation.isGroup
                            ? null
                            : context.read<PresenceCubit?>();
                        unawaited(presence?.watchThread(conversation.id));
                        try {
                          await showGeneralDialog<void>(
                            context: context,
                            barrierDismissible: true,
                            barrierLabel: MaterialLocalizations.of(context)
                                .modalBarrierDismissLabel,
                            barrierColor: const Color(0x40000000),
                            transitionDuration:
                                MediaQuery.disableAnimationsOf(context)
                                ? Duration.zero
                                : const Duration(milliseconds: 220),
                            transitionBuilder: (_, animation, _, child) =>
                                FadeTransition(
                                  opacity: animation,
                                  child: ScaleTransition(
                                    scale: Tween<double>(begin: .88, end: 1)
                                        .animate(
                                          CurvedAnimation(
                                            parent: animation,
                                            curve: Curves.easeOutCubic,
                                          ),
                                        ),
                                    child: child,
                                  ),
                                ),
                            pageBuilder: (_, _, _) => BackdropFilter(
                              filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
                              child: Material(
                                type: MaterialType.transparency,
                                child: ConversationPreview(
                                  presence: presence,
                                  repository: repository,
                                  conversation: conversation,
                                  accountId: accountId,
                                  attachments: attachments,
                                ),
                              ),
                            ),
                          );
                        } finally {
                          unawaited(presence?.watchThread(null));
                        }
                      },
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Keeps search above the initial scroll position, ready to reveal on pull-down.
class _PullDownSearchList extends StatefulWidget {
  const _PullDownSearchList({
    required this.onSearch,
    required this.children,
    this.onGlobal,
  });
  final VoidCallback? onGlobal;

  final ValueChanged<String> onSearch;
  final List<Widget> children;

  @override
  State<_PullDownSearchList> createState() => _PullDownSearchListState();
}

class _PullDownSearchListState extends State<_PullDownSearchList> {
  static const _searchHeight = 64.0;
  final _scroll = ScrollController(
    initialScrollOffset: _searchHeight,
    keepScrollOffset: false,
  );
  final _query = TextEditingController();

  @override
  void dispose() {
    _scroll.dispose();
    _query.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => CustomScrollView(
    controller: _scroll,
    physics: const AlwaysScrollableScrollPhysics(),
    keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
    slivers: [
      SliverLayoutBuilder(
        builder: (context, constraints) {
          final reveal = (1 - constraints.scrollOffset / _searchHeight).clamp(
            0.0,
            1.0,
          );
          return SliverToBoxAdapter(
            child: SizedBox(
              height: _searchHeight,
              child: IgnorePointer(
                ignoring: reveal == 0,
                child: ExcludeSemantics(
                  excluding: reveal == 0,
                  child: Transform.scale(
                    scaleY: reveal,
                    alignment: Alignment.bottomCenter,
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                      child: Row(
                        children: [
                          Expanded(
                            child: UiSearchField(
                              variant: UiSearchFieldVariant.centered,
                              controller: _query,
                              placeholder: AppLocalizations.of(context)!
                                  .searchChats,
                              onChanged: widget.onSearch,
                            ),
                          ),
                          if (widget.onGlobal != null)
                            UiIconButton.plain(
                              icon: UiIconKind.filter,
                              tooltip: AppLocalizations.of(context)!
                                  .globalSearch,
                              onPressed: widget.onGlobal,
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
      SliverPadding(
        padding: EdgeInsets.fromLTRB(
          16,
          16,
          16,
          16 + MediaQuery.paddingOf(context).bottom,
        ),
        sliver: SliverList.list(children: widget.children),
      ),
      // Allow the search area to be revealed even when there are few chats.
      SliverLayoutBuilder(
        builder: (context, constraints) => SliverToBoxAdapter(
          child: SizedBox(
            height:
                (constraints.viewportMainAxisExtent +
                        _searchHeight -
                        constraints.precedingScrollExtent)
                    .clamp(0.0, double.infinity),
          ),
        ),
      ),
    ],
  );
}

Future<void> _openConversation(
  BuildContext context,
  DirectConversation conversation, {
  required String accountId,
  required ProfileRepositoryFactory? profiles,
  required AttachmentRepository? attachments,
  DirectMessage? initialMessage,
}) async {
  final inbox = context.read<InboxCubit>();
  final repository = context.read<DirectMessageRepository>();
  await Navigator.of(context).push<void>(
    CupertinoPageRoute(
      builder: (_) => BlocProvider.value(
        value: inbox,
        child: DirectThreadPage(
          repository: repository,
          accountId: accountId,
          conversation: conversation,
          initialMessage: initialMessage,
          presence: context.read<PresenceCubit?>(),
          attachments: attachments,
          profileRepository: profiles?.call(accountId),
          transfers: context.read<AttachmentUploadSessions?>()?.forConversation(
            conversation.id,
          ),
        ),
      ),
    ),
  );
  if (context.mounted) await inbox.refresh();
}

enum _MainTab { contacts, chats, settings }

final class _MainNavigationCubit
    extends Cubit<({_MainTab active, Set<_MainTab> visited})> {
  _MainNavigationCubit()
    : super((active: _MainTab.chats, visited: const {_MainTab.chats}));

  void select(int index) {
    final tab = _MainTab.values[index];
    if (state.active == tab) return;
    emit((active: tab, visited: {...state.visited, tab}));
  }
}

class _MainNavigation extends StatelessWidget {
  const _MainNavigation({
    required this.accountId,
    required this.profiles,
    required this.attachments,
  });

  final String accountId;
  final ProfileRepositoryFactory? profiles;
  final AttachmentRepository? attachments;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => _MainNavigationCubit(),
    child: _MainNavigationView(
      accountId: accountId,
      profiles: profiles,
      attachments: attachments,
    ),
  );
}

class _MainNavigationView extends StatelessWidget {
  const _MainNavigationView({
    required this.accountId,
    required this.profiles,
    required this.attachments,
  });

  final String accountId;
  final ProfileRepositoryFactory? profiles;
  final AttachmentRepository? attachments;

  Future<void> _openContact(BuildContext context, DirectContact contact) async {
    final conversation = await context.read<InboxCubit>().open(contact);
    if (!context.mounted || conversation == null) return;
    if (context.read<_MainNavigationCubit>().state.active !=
        _MainTab.contacts) {
      return;
    }
    await _openConversation(
      context,
      conversation,
      accountId: accountId,
      profiles: profiles,
      attachments: attachments,
    );
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    final navigation = context.watch<_MainNavigationCubit>().state;
    final tab = navigation.active;
    final pages = <Widget>[
      navigation.visited.contains(_MainTab.contacts)
          ? ContactsPage(onContact: (contact) => _openContact(context, contact))
          : const SizedBox.shrink(),
      _InboxView(
        accountId: accountId,
        profiles: profiles,
        attachments: attachments,
      ),
      if (navigation.visited.contains(_MainTab.settings))
        SettingsPage(
          embedded: true,
          profile: profiles?.call(accountId),
          presence: context.read<PresenceCubit?>(),
          onSignOut: () async {
            final auth = context.read<AuthenticationCubit>();
            await context.read<PresenceCubit?>()?.setActive(false);
            if (context.mounted) await auth.signOut();
          },
        )
      else
        const SizedBox.shrink(),
    ];
    final duration = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : const Duration(milliseconds: 160);
    return Scaffold(
      extendBody: true,
      body: IndexedStack(
        index: tab.index,
        children: [
          for (final (index, page) in pages.indexed)
            AnimatedOpacity(
              opacity: index == tab.index ? 1 : .55,
              duration: duration,
              curve: Curves.easeOutCubic,
              child: page,
            ),
        ],
      ),
      bottomNavigationBar: UiFloatingNavigation(
        docked: true,
        selectedIndex: tab.index,
        onSelected: context.read<_MainNavigationCubit>().select,
        items: [
          UiNavigationItem(
            label: strings.contacts,
            icon: UiIconKind.user,
            selectedIcon: UiIconKind.userFilled,
          ),
          UiNavigationItem(
            label: strings.chats,
            icon: UiIconKind.chat,
            selectedIcon: UiIconKind.chatFilled,
          ),
          UiNavigationItem(
            label: strings.settings,
            icon: UiIconKind.cog,
            selectedIcon: UiIconKind.cogFilled,
          ),
        ],
      ),
    );
  }
}
