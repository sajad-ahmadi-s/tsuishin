import 'package:tsuishin/features/attachments/widgets/avatar_image_adjustment.dart';
import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoSearchTextField;
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tsuishin/core/storage/avatar_cache.dart';
import 'package:tsuishin/features/direct_messages/models/direct_message.dart';
import 'package:tsuishin/features/groups/cubit/group_cubit.dart';
import 'package:tsuishin/l10n/app_localizations.dart';
import 'package:ui_kit/ui_kit.dart';

class NewGroupForm extends StatelessWidget {
  const NewGroupForm({super.key, this.controller});
  final ScrollController? controller;

  @override
  Widget build(BuildContext context) {
    final cubit = context.watch<GroupCubit>();
    final state = cubit.state;
    final strings = AppLocalizations.of(context)!;
    final colors = UiTheme.of(context).colors;
    final editable = !state.busy && state.createdGroupId == null;
    return CustomScrollView(
      controller: controller,
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      physics: const AlwaysScrollableScrollPhysics(),
      slivers: [
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 6, 20, 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const _PhotoPicker(),
                const SizedBox(height: 12),
                UiText.body(strings.groupName),
                const SizedBox(height: 6),
                Semantics(
                  label: strings.groupName,
                  child: TextField(
                    style: TextStyle(fontSize: 18, color: colors.ink0),
                    decoration: InputDecoration(
                      isDense: true,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 11,
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: BorderSide(
                          color: colors.ink0.withValues(alpha: .2),
                        ),
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    enabled: editable,
                    onChanged: cubit.rename,
                  ),
                ),
                if (state.selected.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final contact in state.contacts)
                        if (state.selected.contains(contact.id))
                          _MemberChip(
                            contact: contact,
                            onRemove: editable
                                ? () => cubit.toggle(contact.id)
                                : null,
                          ),
                    ],
                  ),
                ],
                const SizedBox(height: 16),
                CupertinoSearchTextField(
                  key: const ValueKey('group-contact-search'),
                  padding: const EdgeInsets.symmetric(
                    vertical: 10,
                    horizontal: 6,
                  ),
                  prefixIcon: UiIcon(
                    kind: UiIconKind.search,
                    size: 22,
                    color: colors.ink2,
                  ),
                  suffixIcon: Icon(Icons.close, size: 20, color: colors.ink2),
                  prefixInsets: const EdgeInsetsDirectional.only(start: 12),
                  backgroundColor: colors.ink0.withValues(alpha: .065),
                  borderRadius: BorderRadius.circular(12),
                  style: DefaultTextStyle.of(context).style
                      .copyWith(color: colors.ink0, fontSize: 17),
                  placeholderStyle: DefaultTextStyle.of(context).style
                      .copyWith(color: colors.ink2, fontSize: 17),
                  placeholder: strings.searchContacts,
                  onChanged: cubit.searchContacts,
                ),
                if (state.visibleContacts.isEmpty &&
                    !state.busy &&
                    state.failure == null)
                  Padding(
                    padding: const EdgeInsets.only(top: 20),
                    child: UiText.body(strings.emptyContacts),
                  ),
              ],
            ),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: 22),
          sliver: SliverList.builder(
            itemCount: state.visibleContacts.length,
            itemBuilder: (context, index) {
              final contact = state.visibleContacts[index];
              return _ContactOption(
                contact: contact,
                selected: state.selected.contains(contact.id),
                onTap: editable ? () => cubit.toggle(contact.id) : null,
              );
            },
          ),
        ),
      ],
    );
  }
}

class _PhotoPicker extends StatelessWidget {
  const _PhotoPicker();
  @override
  Widget build(BuildContext context) {
    final cubit = context.watch<GroupCubit>();
    final state = cubit.state;
    final photo = state.photo;
    final colors = UiTheme.of(context).colors;
    final strings = AppLocalizations.of(context)!;
    return Row(
      children: [
        Expanded(
          child: UiPressable(
            onTap: state.busy
                ? null
                : () => cubit.changePhoto(
                    adjust: (bytes) => adjustAvatar(context, bytes),
                  ),
            child: Row(
              spacing: 16,
              children: [
                Container(
                  width: 68,
                  height: 68,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: colors.ink0.withValues(alpha: .05),
                    border: Border.all(
                      color: colors.ink0.withValues(alpha: .10),
                    ),
                  ),
                  child: state.status == GroupStatus.updatingPhoto
                      ? const Center(
                          child: CircularProgressIndicator.adaptive(),
                        )
                      : photo == null
                      ? Center(
                          child: UiIcon(
                            kind: UiIconKind.camera,
                            size: 28,
                            color: colors.primaryFill,
                          ),
                        )
                      : ClipOval(
                          child: Image.memory(
                            photo.bytes,
                            fit: BoxFit.cover,
                            cacheWidth: 200,
                            errorBuilder: (_, _, _) =>
                                const UiIcon(kind: UiIconKind.camera),
                          ),
                        ),
                ),
                Expanded(
                  child: Text(
                    photo == null ? strings.groupAddPhoto : strings.groupPhoto,
                    style: TextStyle(color: colors.ink0, fontSize: 17),
                  ),
                ),
              ],
            ),
          ),
        ),
        if (photo != null)
          UiIconButton.plain(
            icon: UiIconKind.x,
            tooltip: strings.groupRemovePhoto,
            onPressed: state.busy
                ? null
                : () => cubit.changePhoto(remove: true),
          ),
      ],
    );
  }
}

class _MemberChip extends StatelessWidget {
  const _MemberChip({required this.contact, required this.onRemove});
  final DirectContact contact;
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) {
    final colors = UiTheme.of(context).colors;
    return UiPressable(
      onTap: onRemove,
      semanticLabel:
          '${MaterialLocalizations.of(context).deleteButtonTooltip} ${contact.name}',
      child: Container(
        decoration: BoxDecoration(
          color: colors.ink0.withValues(alpha: .035),
          border: Border.all(color: colors.ink0.withValues(alpha: .12)),
          borderRadius: BorderRadius.circular(24),
        ),
        padding: const EdgeInsets.fromLTRB(6, 3, 10, 3),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          spacing: 8,
          children: [
            UiAvatar(
              name: contact.name,
              size: 32,
              image: contact.avatarUrl == null
                  ? null
                  : cachedAvatarImage(context, contact.avatarUrl!),
            ),
            Flexible(
              child: Text(
                contact.name,
                style: TextStyle(fontSize: 16, color: colors.ink0),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            UiIcon(kind: UiIconKind.x, size: 18, color: colors.ink0),
          ],
        ),
      ),
    );
  }
}

class _ContactOption extends StatelessWidget {
  const _ContactOption({
    required this.contact,
    required this.selected,
    required this.onTap,
  });
  final DirectContact contact;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = UiTheme.of(context).colors;
    return Semantics(
      selected: selected,
      child: UiPressable(
        onTap: onTap,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Row(
                spacing: 16,
                children: [
                  UiAvatar(
                    name: contact.name,
                    size: 56,
                    image: contact.avatarUrl == null
                        ? null
                        : cachedAvatarImage(context, contact.avatarUrl!),
                  ),
                  Expanded(
                    child: Text(
                      contact.name,
                      style: TextStyle(
                        color: colors.ink0,
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  Container(
                    width: 26,
                    height: 26,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: selected ? colors.primaryFill : null,
                      border: selected
                          ? null
                          : Border.all(color: colors.ink4, width: 1.5),
                    ),
                    child: selected
                        ? Center(
                            child: UiIcon(
                              kind: UiIconKind.check,
                              color: colors.onPrimary,
                              size: 18,
                            ),
                          )
                        : null,
                  ),
                ],
              ),
            ),
            const UiHairline(),
          ],
        ),
      ),
    );
  }
}

class NewGroupSaveButton extends StatelessWidget {
  const NewGroupSaveButton({super.key});

  @override
  Widget build(BuildContext context) {
    final cubit = context.watch<GroupCubit>();
    final state = cubit.state;
    final colors = UiTheme.of(context).colors;
    final strings = AppLocalizations.of(context)!;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (state.failure != null)
          UiInlineMessage(
            title: switch (state.failure) {
              GroupFailure.invalid => strings.groupInvalid,
              GroupFailure.photoUpload => strings.groupUploadFailed,
              _ => strings.groupFailed,
            },
            child:
                state.failure == GroupFailure.unavailable &&
                    state.contacts.isEmpty
                ? UiAction.quiet(label: strings.retry, onPressed: cubit.load)
                : null,
          ),
        FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: colors.primaryFill,
            foregroundColor: colors.onPrimary,
            minimumSize: const Size.fromHeight(52),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
          ),
          onPressed: state.busy
              ? null
              : () async {
                  final id = await cubit.save();
                  if (!context.mounted || id == null) return;
                  Navigator.of(context).pop(
                    DirectConversation(
                      id,
                      DirectContact(id, cubit.state.name.trim(), null),
                      null,
                      DateTime.now(),
                      0,
                      isGroup: true,
                    ),
                  );
                },
          child: state.status == GroupStatus.loading
              ? const SizedBox.square(
                  dimension: 22,
                  child: CircularProgressIndicator.adaptive(),
                )
              : Text(
                  strings.groupSave,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                  ),
                ),
        ),
      ],
    );
  }
}
