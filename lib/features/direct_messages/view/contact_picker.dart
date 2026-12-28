import 'package:tsuishin/app/widgets/messaging/conversation_header.dart';
import 'package:tsuishin/app/widgets/messaging/contact_row.dart';
import 'package:tsuishin/features/direct_messages/widgets/picker_row.dart';
import 'package:tsuishin/core/storage/avatar_cache.dart';
import 'package:tsuishin/features/groups/data/group_repository.dart';
import 'package:tsuishin/features/groups/view/group_page.dart';
import 'package:tsuishin/features/direct_messages/widgets/chat_loading.dart';
import 'package:tsuishin/features/attachments/data/attachment_repository.dart';
import 'package:tsuishin/features/profile/data/profile_repository.dart';
import 'package:tsuishin/features/profile/models/profile_details.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:cupertino_ui/cupertino_ui.dart'
    show CupertinoPageScaffold, showCupertinoSheet;
import 'package:material_ui/material_ui.dart';
import 'package:tsuishin/features/direct_messages/cubit/inbox_cubit.dart';
import 'package:tsuishin/features/direct_messages/logic/direct_message_order.dart';
import 'package:tsuishin/features/direct_messages/models/direct_message.dart';
import 'package:tsuishin/features/direct_messages/data/direct_message_repository.dart';
import 'package:tsuishin/features/direct_messages/view/contact_profile_page.dart';
import 'package:tsuishin/l10n/app_localizations.dart';
import 'package:ui_kit/ui_kit.dart';

class ContactPicker extends StatefulWidget {
  const ContactPicker({
    super.key,
    this.title,
    this.attachments,
    this.profileRepository,
    this.repository,
    this.accountId,
    this.includeGroups = false,
    this.sheet = false,
    this.scrollController,
  });
  final String? title;
  final AttachmentRepository? attachments;
  final ProfileRepository? profileRepository;
  final DirectMessageRepository? repository;
  final String? accountId;
  final bool includeGroups;
  final bool sheet;
  final ScrollController? scrollController;

  @override
  State<ContactPicker> createState() => _ContactPickerState();
}

class _ContactPickerState extends State<ContactPicker> {
  final _query = TextEditingController();
  final _recent = ValueNotifier(true);
  final _sortKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    context.read<InboxCubit>().loadContacts();
  }

  Future<void> _newGroup() async {
    final messages = widget.repository;
    final account = widget.accountId;
    if (messages == null || messages is! GroupRepository || account == null) {
      return;
    }
    final group = await showCupertinoSheet<DirectConversation>(
      context: context,
      scrollableBuilder: (context, scrollController) => GroupPage(
        groups: messages as GroupRepository,
        messages: messages,
        accountId: account,
        scrollController: scrollController,
      ),
    );
    if (mounted && group != null) Navigator.of(context).pop(group);
  }

  Future<void> _openProfile(DirectContact contact) async {
    final inbox = context.read<InboxCubit>();
    final message = await showContactProfile(
      context,
      contact: contact,
      repository: widget.repository,
      accountId: widget.accountId,
      attachments: widget.attachments,
      details: widget.profileRepository is ProfileDetailsRepository
          ? widget.profileRepository as ProfileDetailsRepository
          : null,
    );
    if (!mounted) return;
    if (message is ContactProfileSearchResult) {
      Navigator.of(context).pop(message);
      return;
    }
    if (message != true) return;
    final conversation = await inbox.open(contact);
    if (mounted && conversation != null) {
      Navigator.of(context).pop(conversation);
    }
  }

  @override
  void dispose() {
    _query.dispose();
    _recent.dispose();
    super.dispose();
  }

  Future<void> _sort() async {
    final strings = AppLocalizations.of(context)!;
    final button = _sortKey.currentContext!.findRenderObject() as RenderBox;
    final overlay =
        Navigator.of(context).overlay!.context.findRenderObject() as RenderBox;
    final colors = UiTheme.of(context).colors;
    final selected = await showMenu<bool>(
      context: context,
      color: colors.cream1,
      surfaceTintColor: Colors.transparent,
      elevation: 4,
      shadowColor: Colors.black.withValues(alpha: .18),
      shape: RoundedRectangleBorder(
        side: BorderSide(color: colors.cream2, width: .6),
        borderRadius: BorderRadius.circular(16),
      ),
      position: RelativeRect.fromRect(
        button.localToGlobal(Offset(0, button.size.height), ancestor: overlay) &
            Size(button.size.width, 0),
        Offset.zero & overlay.size,
      ),
      items: [
        for (final recent in [false, true])
          PopupMenuItem(
            value: recent,
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    recent ? strings.sortByRecent : strings.sortByName,
                    style: TextStyle(color: colors.ink0),
                  ),
                ),
                if (_recent.value == recent)
                  UiIcon(kind: UiIconKind.check, color: colors.primary),
              ],
            ),
          ),
      ],
    );
    if (mounted && selected != null) _recent.value = selected;
  }

  Future<void> _openContact(DirectContact contact) async {
    final conversation = await context.read<InboxCubit>().open(contact);
    if (mounted && conversation != null) {
      Navigator.of(context).pop(conversation);
    }
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    final close = UiIconButton.plain(
      icon: UiIconKind.x,
      foregroundColor: UiTheme.of(context).colors.primary,
      tooltip: MaterialLocalizations.of(context).closeButtonLabel,
      onPressed: () => Navigator.of(context).maybePop(),
    );
    final inbox = context.watch<InboxCubit>();
    final state = inbox.state;
    return CupertinoPageScaffold(
      backgroundColor: UiTheme.of(context).colors.cream1,
      child: Material(
        type: MaterialType.transparency,
        child: SafeArea(
          top: !widget.sheet,
          child: Column(
            children: [
              if (widget.sheet)
                Center(
                  child: Container(
                    margin: const EdgeInsets.only(top: 8),
                    width: 42,
                    height: 5,
                    decoration: BoxDecoration(
                      color: UiTheme.of(context).colors.ink4
                          .withValues(alpha: .55),
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ),
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                child: UiSheetHeader(
                  title: UiText.h3(widget.title ?? strings.newMessage),
                  leading: widget.includeGroups ? null : close,
                  trailing: widget.includeGroups
                      ? close
                      : UiIconButton.plain(
                          key: _sortKey,
                          icon: UiIconKind.sortLines,
                          foregroundColor: UiTheme.of(context).colors.primary,
                          tooltip: strings.sortContacts,
                          onPressed: _sort,
                        ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
                child: UiSearchField(
                  controller: _query,
                  placeholder: strings.searchContacts,
                  variant: UiSearchFieldVariant.rounded,
                ),
              ),
              Expanded(
                child: ListenableBuilder(
                  listenable: Listenable.merge([_query, _recent]),
                  builder: (context, _) {
                    final contacts = orderPickerContacts(
                      filterContacts(state.contacts, _query.text),
                      state.conversations,
                      recent: _recent.value,
                    );
                    final groups = widget.includeGroups
                        ? state.conversations
                              .where(
                                (conversation) =>
                                    conversation.isGroup &&
                                    conversation.contact.name
                                        .toLowerCase()
                                        .contains(
                                          _query.text.trim().toLowerCase(),
                                        ),
                              )
                              .toList()
                        : const <DirectConversation>[];
                    return ListView(
                      controller: widget.scrollController,
                      physics: widget.sheet
                          ? const AlwaysScrollableScrollPhysics()
                          : null,
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      children: [
                        if (inbox.supportsTools &&
                            strings.savedMessages.toLowerCase().contains(
                              _query.text.trim().toLowerCase(),
                            ))
                          PickerActionRow(
                            icon: UiIconKind.book,
                            label: strings.savedMessages,
                            onPressed: () async {
                              final saved = await inbox.saved(
                                strings.savedMessages,
                              );
                              if (context.mounted && saved != null) {
                                Navigator.of(context).pop(saved);
                              }
                            },
                          ),
                        if (widget.title == null &&
                            widget.repository is GroupRepository &&
                            _query.text.isEmpty) ...[
                          PickerActionRow(
                            icon: UiIconKind.team,
                            label: strings.newGroup,
                            onPressed: _newGroup,
                          ),
                          if (contacts.isNotEmpty)
                            Padding(
                              padding: const EdgeInsets.fromLTRB(6, 14, 0, 6),
                              child: Text(
                                _recent.value
                                    ? strings.recentContacts
                                    : strings.contacts,
                                style: TextStyle(
                                  color: UiTheme.of(context).colors.ink1,
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                        ],
                        if (state.loadingContacts && state.contacts.isEmpty)
                          const ChatLoading(compact: true),
                        if (state.contactError)
                          UiInlineMessage(
                            title: strings.contactUnavailable,
                            tone: UiFeedbackTone.danger,
                            child: UiAction.quiet(
                              label: strings.retry,
                              onPressed: inbox.loadContacts,
                            ),
                          ),
                        if (!state.loadingContacts ||
                            state.contacts.isNotEmpty) ...[
                          for (final (index, group) in groups.indexed) ...[
                            if (index > 0)
                              const UiHairline(
                                inset: ConversationHeader.textInset,
                              ),
                            ContactRow(
                              name: group.contact.name,
                              image: group.contact.avatarUrl == null
                                  ? null
                                  : cachedAvatarImage(
                                      context,
                                      group.contact.avatarUrl!,
                                    ),
                              onPressed: () => Navigator.of(context).pop(group),
                            ),
                          ],
                          for (final (index, contact) in contacts.indexed) ...[
                            if (index > 0 || groups.isNotEmpty)
                              const UiHairline(
                                inset: ConversationHeader.textInset,
                              ),
                            ContactRow(
                              name: contact.name,
                              image: contact.avatarUrl == null
                                  ? null
                                  : cachedAvatarImage(
                                      context,
                                      contact.avatarUrl!,
                                    ),
                              onPressed: () => _openContact(contact),
                              onLongPress: widget.title == null
                                  ? () => _openProfile(contact)
                                  : null,
                              longPressLabel: strings.profile,
                            ),
                          ],
                          if (contacts.isEmpty && groups.isEmpty)
                            Padding(
                              padding: const EdgeInsets.all(16),
                              child: UiText.body(strings.emptyContacts),
                            ),
                        ],
                      ],
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
