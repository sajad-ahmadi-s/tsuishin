import 'package:tsuishin/features/attachments/widgets/avatar_image_adjustment.dart';
import 'package:tsuishin/features/direct_messages/cubit/inbox_cubit.dart';
import 'package:tsuishin/features/direct_messages/models/direct_message.dart';
import 'package:tsuishin/features/direct_messages/view/contact_profile_page.dart';
import 'package:tsuishin/features/profile/data/profile_repository.dart';
import 'package:tsuishin/features/profile/models/profile_details.dart';
import 'package:tsuishin/features/profile/view/profile_page.dart';
import 'package:tsuishin/features/attachments/data/attachment_repository.dart';
import 'package:tsuishin/features/profile/models/shared_attachments.dart';
import 'package:tsuishin/features/profile/widgets/shared_attachments_section.dart';
import 'package:tsuishin/features/groups/widgets/new_group_form.dart';
import 'package:tsuishin/features/profile/widgets/profile_photo_editor.dart';
import 'package:tsuishin/features/profile/widgets/preview_avatar.dart';
import 'package:tsuishin/app/widgets/messaging/contact_row.dart';
import 'package:tsuishin/app/widgets/messaging/conversation_header.dart';
import 'package:tsuishin/app/widgets/navigation/chat_navigation_bar.dart';
import 'package:tsuishin/core/storage/avatar_cache.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:cupertino_ui/cupertino_ui.dart'
    show
        CupertinoActionSheet,
        CupertinoActionSheetAction,
        showCupertinoModalPopup,
        CupertinoDialogAction,
        CupertinoAlertDialog,
        showCupertinoDialog,
        CupertinoPageScaffold,
        CupertinoPageRoute,
        showCupertinoSheet;
import 'package:material_ui/material_ui.dart';
import 'package:tsuishin/features/direct_messages/data/direct_message_repository.dart';
import 'package:tsuishin/features/groups/cubit/group_cubit.dart';
import 'package:tsuishin/features/groups/data/group_repository.dart';
import 'package:tsuishin/features/groups/models/group_details.dart';
import 'package:tsuishin/l10n/app_localizations.dart';
import 'package:ui_kit/ui_kit.dart';

class GroupPage extends StatelessWidget {
  const GroupPage({
    super.key,
    this.inbox,
    required this.groups,
    required this.messages,
    required this.accountId,
    this.groupId,
    this.profileRepository,
    this.onConversation,
    this.attachments,
    this.scrollController,
  });

  final InboxCubit? inbox;
  final GroupRepository groups;
  final DirectMessageRepository messages;
  final String accountId;
  final String? groupId;
  final ProfileRepository? profileRepository;
  final void Function(DirectConversation, DirectMessage?)? onConversation;
  final AttachmentRepository? attachments;
  final ScrollController? scrollController;

  @override
  Widget build(BuildContext context) => MultiBlocProvider(
    providers: [
      BlocProvider(
        create: (_) => GroupCubit(groups, messages, accountId, groupId: groupId)
          ..load()
          ..watchThread(),
      ),
      if (groupId != null)
        if (inbox case final current?)
          BlocProvider.value(value: current)
        else
          BlocProvider(create: (_) => InboxCubit(messages, accountId)..start()),
    ],
    child: groupId == null
        ? _GroupPageContent(
            accountId: accountId,
            creating: true,
            scrollController: scrollController,
          )
        : _GroupDetailsView(
            messages: messages,
            accountId: accountId,
            attachments: attachments,
            profileRepository: profileRepository,
            onConversation: onConversation,
          ),
  );
}

class _GroupPageContent extends StatelessWidget {
  const _GroupPageContent({
    required this.accountId,
    required this.creating,
    this.scrollController,
  });
  final String accountId;
  final bool creating;
  final ScrollController? scrollController;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    final cubit = context.watch<GroupCubit>();
    final state = cubit.state;
    final details = state.details;
    final editable = creating || (details?.administeredBy(accountId) ?? false);
    final busy = state.busy;
    return CupertinoPageScaffold(
      backgroundColor: creating
          ? UiTheme.of(context).colors.cream1
          : UiTheme.of(context).colors.cream0,
      navigationBar: creating
          ? null
          : ChatNavigationBar(
              title: UiText.h3(strings.groupEdit),
              onBack: () => Navigator.of(context).maybePop(),
            ),
      child: Material(
        type: MaterialType.transparency,
        child: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (creating) ...[
                Center(
                  child: Container(
                    margin: const EdgeInsets.only(top: 8),
                    width: 40,
                    height: 5,
                    decoration: BoxDecoration(
                      color: UiTheme.of(context).colors.ink4
                          .withValues(alpha: .55),
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ),
                _GroupSheetHeader(title: strings.newGroup),
              ],
              Expanded(
                child: creating
                    ? NewGroupForm(controller: scrollController)
                    : ListView(
                        padding: const EdgeInsets.fromLTRB(16, 20, 16, 24),
                        children: [
                          if (busy && details == null)
                            const UiSkeleton(width: 180, height: 44),
                          if (state.status == GroupStatus.error &&
                              state.failure != GroupFailure.invalid)
                            UiInlineMessage(
                              title: state.failure == GroupFailure.accessDenied
                                  ? strings.groupAccessDenied
                                  : strings.groupFailed,
                              child: UiAction.quiet(
                                label: strings.retry,
                                onPressed: cubit.load,
                              ),
                            ),
                          if (state.status == GroupStatus.error &&
                              state.failure == GroupFailure.invalid)
                            UiInlineMessage(title: strings.groupEditInvalid),
                          if (editable)
                            UiSurface(
                              child: Column(
                                spacing: 20,
                                children: [
                                  if (details != null)
                                    ProfilePhotoEditor(
                                      name: details.name,
                                      image: details.photoUrl == null
                                          ? null
                                          : cachedAvatarImage(
                                              context,
                                              details.photoUrl!,
                                            ),
                                      changeLabel: strings.groupPhoto,
                                      removeLabel: strings.groupRemovePhoto,
                                      onChange: busy
                                          ? null
                                          : () => cubit.changePhoto(
                                              adjust: (bytes) =>
                                                  adjustAvatar(context, bytes),
                                            ),
                                      onRemove: busy
                                          ? null
                                          : () =>
                                                cubit.changePhoto(remove: true),
                                      busy:
                                          state.status ==
                                          GroupStatus.updatingPhoto,
                                    ),
                                  _GroupNameField(
                                    initial: state.name,
                                    onChanged: cubit.rename,
                                  ),
                                ],
                              ),
                            ),
                          if (details != null && !editable)
                            UiInlineMessage(title: strings.groupEditDenied),
                        ],
                      ),
              ),
              if (editable)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                  child: creating
                      ? const NewGroupSaveButton()
                      : UiAction.primary(
                          label: strings.groupSave,
                          isLoading: state.status == GroupStatus.loading,
                          onPressed: busy
                              ? null
                              : () async {
                                  final id = await cubit.save();
                                  if (context.mounted && id != null) {
                                    Navigator.of(context).pop();
                                  }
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

class _GroupDetailsView extends StatelessWidget {
  final DirectMessageRepository messages;
  const _GroupDetailsView({
    required this.messages,
    required this.accountId,
    required this.attachments,
    required this.profileRepository,
    required this.onConversation,
  });
  final ProfileRepository? profileRepository;
  final void Function(DirectConversation, DirectMessage?)? onConversation;
  final AttachmentRepository? attachments;
  final String accountId;

  Future<void> _openMember(BuildContext context, DirectContact contact) async {
    final source = profileRepository;
    final self = contact.id == accountId;
    if (self && source != null) {
      await Navigator.of(context).push<void>(
        CupertinoPageRoute(builder: (_) => ProfilePage(repository: source)),
      );
      if (context.mounted) {
        await context.read<GroupCubit>().load(includeContacts: false);
      }
      return;
    }
    final message = await showContactProfile(
      context,
      contact: contact,
      repository: messages,
      accountId: accountId,
      attachments: attachments,
      canMessage: !self && onConversation != null,
      details: source is ProfileDetailsRepository
          ? source as ProfileDetailsRepository
          : null,
    );
    if (!context.mounted || self) return;
    if (message is ContactProfileSearchResult) {
      onConversation?.call(message.conversation, message.message);
      return;
    }
    if (message != true) return;
    final conversation = await context.read<InboxCubit>().open(contact);
    if (context.mounted &&
        conversation != null &&
        ModalRoute.isCurrentOf(context) == true) {
      onConversation?.call(conversation, null);
    }
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    final cubit = context.watch<GroupCubit>();
    final state = cubit.state;
    final details = state.details;
    final colors = UiTheme.of(context).colors;
    final owner = details?.ownedBy(accountId) ?? false;
    final files = attachments;
    final inbox = context.watch<InboxCubit>().state;
    return CupertinoPageScaffold(
      backgroundColor: colors.cream0,
      navigationBar: ChatNavigationBar(
        title: UiText.h3(strings.groupDetails),
        onBack: () => Navigator.of(context).maybePop(),
      ),
      child: Material(
        type: MaterialType.transparency,
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(14, 14, 14, 24),
            children: [
              if (state.status == GroupStatus.error)
                UiInlineMessage(
                  title: state.failure == GroupFailure.accessDenied
                      ? strings.groupAccessDenied
                      : strings.groupFailed,
                  child: UiAction.quiet(
                    label: strings.retry,
                    onPressed: cubit.load,
                  ),
                ),
              if (inbox.contactError)
                UiInlineMessage(title: strings.contactUnavailable),
              if (inbox.openingContact)
                const Center(child: UiLoadingIndicator()),
              if (details == null && state.busy)
                const UiSkeleton(width: 180, height: 80),
              if (details != null) ...[
                _GroupIdentity(
                  details: details,
                  editable: details.administeredBy(accountId),
                  onEdit: state.busy ? null : () => _edit(context, cubit),
                ),
                if (details.administeredBy(accountId)) ...[
                  const SizedBox(height: 12),
                  UiSurface(
                    padding: EdgeInsets.zero,
                    child: _GroupAction(
                      icon: UiIconKind.team,
                      label: strings.groupAddMembers,
                      onTap: state.busy
                          ? null
                          : () => _addMembers(context, cubit),
                    ),
                  ),
                ],
                Padding(
                  padding: const EdgeInsets.fromLTRB(10, 16, 8, 9),
                  child: Text(
                    '${strings.groupMembers} (${details.members.length})',
                    style: TextStyle(
                      color: colors.ink1,
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
                UiSurface(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: Column(
                    children: [
                      for (final (index, member)
                          in details.members.indexed) ...[
                        if (index > 0) const UiHairline(inset: 50),
                        _GroupMemberRow(
                          member: member,
                          onProfile: inbox.openingContact
                              ? null
                              : () => _openMember(context, member.contact),
                          accountId: accountId,
                          details: details,
                          busy: state.busy,
                        ),
                      ],
                    ],
                  ),
                ),
                if (files is SharedAttachmentRepository && files != null) ...[
                  const SizedBox(height: 16),
                  SharedAttachmentsLink(
                    repository: files as SharedAttachmentRepository,
                    attachments: files,
                    conversationId: details.id,
                    preview: owner,
                  ),
                ],
                if (!owner) ...[
                  const SizedBox(height: 16),
                  UiSurface(
                    padding: EdgeInsets.zero,
                    child: _GroupAction(
                      icon: UiIconKind.logout,
                      label: strings.groupLeave,
                      destructive: true,
                      onTap: state.busy
                          ? null
                          : () async {
                              if (!await _confirmGroupAction(
                                    context,
                                    strings.groupLeave,
                                    details.name,
                                  ) ||
                                  !context.mounted) {
                                return;
                              }
                              final left = await cubit.manageMember(
                                accountId,
                                GroupMemberAction.leave,
                              );
                              if (context.mounted && left) {
                                Navigator.of(context).pop(true);
                              }
                            },
                    ),
                  ),
                ] else
                  Padding(
                    padding: const EdgeInsets.all(12),
                    child: UiText.caption(strings.groupOwnerLeave),
                  ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _edit(BuildContext context, GroupCubit cubit) async {
    await Navigator.of(context).push<void>(
      CupertinoPageRoute(
        builder: (_) => BlocProvider.value(
          value: cubit,
          child: PopScope(
            onPopInvokedWithResult: (didPop, _) {
              final name = cubit.state.details?.name;
              if (didPop && !cubit.isClosed && name != null) cubit.rename(name);
            },
            child: _GroupPageContent(accountId: accountId, creating: false),
          ),
        ),
      ),
    );
  }

  Future<void> _addMembers(BuildContext context, GroupCubit cubit) async {
    cubit.clearMemberSelection();
    await showCupertinoSheet<void>(
      context: context,
      scrollableBuilder: (_, controller) => BlocProvider.value(
        value: cubit,
        child: _GroupMemberPicker(controller: controller),
      ),
    );
    if (!cubit.isClosed) cubit.clearMemberSelection();
  }
}

class _GroupIdentity extends StatelessWidget {
  const _GroupIdentity({
    required this.details,
    required this.editable,
    required this.onEdit,
  });
  final GroupDetails details;
  final bool editable;
  final VoidCallback? onEdit;
  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    final image = details.photoUrl == null
        ? null
        : cachedAvatarImage(context, details.photoUrl!);
    final identity = Row(
      spacing: 16,
      children: [
        PreviewAvatar(
          name: details.name,
          size: editable ? 104 : 80,
          image: image,
        ),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 6,
            children: [
              UiText.h3(details.name),
              UiText.body(strings.groupMemberCount(details.members.length)),
              if (editable)
                UiAction.secondary(label: strings.groupEdit, onPressed: onEdit),
            ],
          ),
        ),
      ],
    );
    if (editable) {
      return UiSurface(padding: const EdgeInsets.all(14), child: identity);
    }
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(10, 4, 10, 18),
          child: identity,
        ),
        UiSurface(
          padding: EdgeInsets.zero,
          child: Column(
            children: [
              _GroupAction(
                icon: UiIconKind.team,
                label: strings.groupName,
                value: details.name,
              ),
              const UiHairline(inset: 54),
              _GroupAction(
                icon: UiIconKind.image,
                label: strings.groupPhotoLabel,
                onTap: () => PreviewAvatar.open(
                  context,
                  name: details.name,
                  image: image,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _GroupAction extends StatelessWidget {
  const _GroupAction({
    required this.label,
    required this.icon,
    this.onTap,
    this.value,
    this.destructive = false,
  });
  final String label;
  final UiIconKind icon;
  final VoidCallback? onTap;
  final String? value;
  final bool destructive;
  @override
  Widget build(BuildContext context) {
    final colors = UiTheme.of(context).colors;
    return UiPressable(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 14),
        child: Row(
          spacing: 12,
          children: [
            UiIcon(
              kind: icon,
              size: 24,
              color: destructive ? colors.terracotta : colors.primary,
            ),
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 16,
                  color: destructive ? colors.terracotta : colors.ink0,
                ),
              ),
            ),
            if (value != null)
              Flexible(
                child: UiText.body(
                  value!,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            if (!destructive && onTap != null)
              UiIcon(kind: UiIconKind.right, color: colors.ink3),
          ],
        ),
      ),
    );
  }
}

class _GroupMemberPicker extends StatelessWidget {
  const _GroupMemberPicker({required this.controller});
  final ScrollController controller;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    final cubit = context.watch<GroupCubit>();
    final state = cubit.state;
    return CupertinoPageScaffold(
      backgroundColor: UiTheme.of(context).colors.cream0,

      child: Material(
        type: MaterialType.transparency,
        child: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _GroupSheetHeader(title: strings.groupAddMembers),
              Expanded(
                child: ListView.separated(
                  separatorBuilder: (_, index) => index == 0
                      ? const SizedBox.shrink()
                      : const UiHairline(inset: ConversationHeader.textInset),
                  controller: controller,
                  padding: const EdgeInsets.fromLTRB(16, 20, 16, 24),
                  itemCount: state.visibleContacts.length + 1,
                  itemBuilder: (context, index) {
                    if (index == 0) {
                      return Column(
                        children: [
                          UiSearchField(
                            placeholder: strings.searchContacts,
                            variant: UiSearchFieldVariant.rounded,
                            onChanged: cubit.searchContacts,
                          ),
                          const SizedBox(height: 12),
                          if (state.selected.isNotEmpty)
                            UiText.caption(
                              strings.selectedMessages(state.selected.length),
                            ),

                          if (state.status == GroupStatus.error)
                            UiInlineMessage(title: strings.groupFailed),
                        ],
                      );
                    }
                    final contact = state.visibleContacts[index - 1];
                    return ContactRow(
                      name: contact.name,
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      image: contact.avatarUrl == null
                          ? null
                          : cachedAvatarImage(context, contact.avatarUrl!),
                      selected: state.selected.contains(contact.id),
                      onPressed: () {
                        if (!state.busy) cubit.toggle(contact.id);
                      },
                    );
                  },
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                child: UiAction.primary(
                  label: strings.groupAddMembers,
                  onPressed: state.busy || state.selected.isEmpty
                      ? null
                      : () async {
                          final added = await cubit.addSelectedMembers();
                          if (context.mounted && added) {
                            Navigator.of(context).pop();
                          }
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

Future<bool> _confirmGroupAction(
  BuildContext context,
  String title,
  String subject,
) async {
  return await showCupertinoDialog<bool>(
        context: context,
        builder: (dialogContext) => CupertinoAlertDialog(
          title: Text(title),
          content: Text(subject),
          actions: [
            CupertinoDialogAction(
              child: Text(
                MaterialLocalizations.of(dialogContext).cancelButtonLabel,
              ),
              onPressed: () => Navigator.of(dialogContext).pop(false),
            ),
            CupertinoDialogAction(
              isDestructiveAction: true,
              child: Text(title),
              onPressed: () => Navigator.of(dialogContext).pop(true),
            ),
          ],
        ),
      ) ??
      false;
}

class _GroupMemberRow extends StatelessWidget {
  const _GroupMemberRow({
    required this.member,
    required this.onProfile,
    required this.accountId,
    required this.details,
    required this.busy,
  });

  final GroupMember member;
  final VoidCallback? onProfile;
  final String accountId;
  final GroupDetails details;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    final owner = details.ownedBy(accountId);
    final admin = details.administeredBy(accountId);
    final actions = <GroupMemberAction>[
      if (member.contact.id != accountId &&
          !member.isOwner &&
          admin &&
          (owner || !member.isAdmin))
        GroupMemberAction.remove,
      if (owner && member.contact.id != accountId && !member.isOwner) ...[
        if (member.isAdmin)
          GroupMemberAction.demote
        else
          GroupMemberAction.promote,
        GroupMemberAction.transfer,
      ],
    ];
    return Row(
      children: [
        Expanded(
          child: UiPressable(
            enabled: onProfile != null,
            onTap: onProfile,
            child: ConversationHeader(
              name: member.contact.name,
              size: 38,
              padding: const EdgeInsets.symmetric(vertical: 6),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                spacing: 6,
                children: [
                  if (member.isOwner || member.isAdmin)
                    DecoratedBox(
                      decoration: BoxDecoration(
                        color: UiTheme.of(context).colors.primary
                            .withValues(alpha: .09),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        child: UiText.caption(
                          member.isOwner
                              ? strings.groupOwner
                              : strings.groupAdmin,
                          color: UiTheme.of(context).colors.primary,
                        ),
                      ),
                    ),
                ],
              ),
              image: member.contact.avatarUrl == null
                  ? null
                  : cachedAvatarImage(context, member.contact.avatarUrl!),
            ),
          ),
        ),
        if (actions.isNotEmpty)
          UiIconButton.plain(
            icon: UiIconKind.dots,
            tooltip: MaterialLocalizations.of(context).moreButtonTooltip,
            onPressed: busy
                ? null
                : () async {
                    final action =
                        await showCupertinoModalPopup<GroupMemberAction>(
                          context: context,
                          builder: (dialogContext) => CupertinoActionSheet(
                            title: Text(member.contact.name),
                            cancelButton: CupertinoActionSheetAction(
                              onPressed: () => Navigator.pop(dialogContext),
                              child: Text(
                                MaterialLocalizations.of(dialogContext)
                                    .cancelButtonLabel,
                              ),
                            ),
                            actions: [
                              for (final action in actions)
                                CupertinoActionSheetAction(
                                  isDestructiveAction:
                                      action == GroupMemberAction.remove ||
                                      action == GroupMemberAction.transfer,
                                  child: Text(switch (action) {
                                    GroupMemberAction.remove =>
                                      strings.groupRemoveMember,
                                    GroupMemberAction.promote =>
                                      strings.groupPromote,
                                    GroupMemberAction.demote =>
                                      strings.groupDemote,
                                    GroupMemberAction.transfer =>
                                      strings.groupTransfer,
                                    _ => throw StateError(
                                      'Unsupported member action',
                                    ),
                                  }),
                                  onPressed: () =>
                                      Navigator.of(dialogContext).pop(action),
                                ),
                            ],
                          ),
                        );
                    if (!context.mounted || action == null) return;
                    final cubit = context.read<GroupCubit>();
                    if (action == GroupMemberAction.remove ||
                        action == GroupMemberAction.transfer) {
                      final confirmed = await _confirmGroupAction(
                        context,
                        action == GroupMemberAction.remove
                            ? strings.groupRemoveMember
                            : strings.groupTransfer,
                        member.contact.name,
                      );
                      if (!context.mounted || !confirmed) return;
                    }
                    await cubit.manageMember(member.contact.id, action);
                  },
          ),
      ],
    );
  }
}

class _GroupNameField extends StatefulWidget {
  const _GroupNameField({required this.initial, required this.onChanged});
  final String initial;
  final ValueChanged<String> onChanged;

  @override
  State<_GroupNameField> createState() => _GroupNameFieldState();
}

class _GroupNameFieldState extends State<_GroupNameField> {
  late final _controller = TextEditingController(text: widget.initial);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => UiTextEntry(
    controller: _controller,
    label: AppLocalizations.of(context)!.groupName,
    onChanged: widget.onChanged,
  );
}

class _GroupSheetHeader extends StatelessWidget {
  const _GroupSheetHeader({required this.title});
  final String title;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
    child: UiSheetHeader(
      title: UiText.h3(title),
      leading: UiIconButton.plain(
        icon: UiIconKind.x,
        foregroundColor: UiTheme.of(context).colors.primary,
        tooltip: MaterialLocalizations.of(context).closeButtonLabel,
        onPressed: () => Navigator.of(context).maybePop(),
      ),
      trailing: const SizedBox.shrink(),
    ),
  );
}
