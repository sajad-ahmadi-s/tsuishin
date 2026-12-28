import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tsuishin/l10n/app_localizations.dart';
import 'package:ui_kit/ui_kit.dart';

import '../cubit/inbox_cubit.dart';

class InboxTools extends StatelessWidget {
  const InboxTools({super.key, required this.inbox});
  final InboxCubit inbox;
  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context)!;
    final state = inbox.state;
    if (state.conversations.isEmpty &&
        state.queued.isEmpty &&
        !state.queueError) {
      return const SizedBox.shrink();
    }
    return Column(
      children: [
        if (state.queueError)
          UiInlineMessage(
            title: state.queued.isEmpty ? s.toolFailed : s.queuedRetry,
          ),
        Row(
          children: [
            UiIconButton.plain(
              icon: UiIconKind.folder,
              tooltip: s.chatFolders,
              onPressed: () => showModalBottomSheet<void>(
                context: context,
                showDragHandle: true,
                isScrollControlled: true,
                useSafeArea: true,
                backgroundColor: UiTheme.of(context).colors.cream1,
                builder: (_) => BlocProvider.value(
                  value: inbox,
                  child: const _FolderEditor(),
                ),
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: UiTabs(
                  tabs: [
                    UiTabItem(value: '', label: s.allChats),
                    for (final name in state.folders)
                      UiTabItem(value: name, label: name),
                  ],
                  value: state.activeFolder,
                  onChanged: inbox.selectFolder,
                ),
              ),
            ),
            if (state.queued.isNotEmpty)
              UiAction.quiet(
                label: '${s.outbox} (${state.queued.length})',
                onPressed: () => showModalBottomSheet<void>(
                  context: context,
                  showDragHandle: true,
                  backgroundColor: UiTheme.of(context).colors.cream1,
                  builder: (_) =>
                      BlocProvider.value(value: inbox, child: const _Outbox()),
                ),
              ),
          ],
        ),
      ],
    );
  }
}

class _FolderEditor extends StatefulWidget {
  const _FolderEditor();
  @override
  State<_FolderEditor> createState() => _FolderEditorState();
}

class _FolderEditorState extends State<_FolderEditor> {
  final name = TextEditingController();
  @override
  void dispose() {
    name.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final inbox = context.watch<InboxCubit>();
    final s = AppLocalizations.of(context)!;
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          16,
          0,
          16,
          MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: ListView(
          children: [
            UiText.h3(s.chatFolders),
            UiText.small(s.folderInstructions),
            const SizedBox(height: 12),
            UiTextEntry(controller: name, label: s.folderName),
            if (inbox.state.folders.isNotEmpty) ...[
              const SizedBox(height: 12),
              UiText.small(s.existingFolders),
              Wrap(
                children: [
                  for (final folder in inbox.state.folders)
                    UiAction.quiet(
                      label: folder,
                      onPressed: () => name.text = folder,
                    ),
                ],
              ),
            ],
            const SizedBox(height: 16),
            ValueListenableBuilder<TextEditingValue>(
              valueListenable: name,
              builder: (_, value, _) => Column(
                children: [
                  for (final chat in inbox.state.conversations)
                    _FolderChatRow(
                      name: chat.contact.name,
                      folder: inbox.state.settings(chat.id).folder,
                      target: value.text.trim(),
                      onChanged: (folder) =>
                          inbox.moveToFolder(chat.id, folder),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FolderChatRow extends StatelessWidget {
  const _FolderChatRow({
    required this.name,
    required this.folder,
    required this.target,
    required this.onChanged,
  });

  final String name;
  final String folder;
  final String target;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context)!;
    final selected = target.isNotEmpty && folder == target;
    return CheckboxListTile(
      value: selected,
      controlAffinity: ListTileControlAffinity.trailing,
      title: UiText.body(name),
      subtitle: UiText.small(
        folder.isEmpty ? s.noChatFolder : s.chatFolderCurrent(folder),
      ),
      onChanged: target.isEmpty
          ? null
          : (checked) => onChanged(checked == true ? target : ''),
    );
  }
}

class _Outbox extends StatelessWidget {
  const _Outbox();
  @override
  Widget build(BuildContext context) {
    final inbox = context.watch<InboxCubit>();
    final s = AppLocalizations.of(context)!;
    final chats = {
      for (final c in inbox.state.conversations) c.id: c.contact.name,
    };
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          UiText.h3(s.outbox),
          for (final row in inbox.state.queued)
            ListTile(
              title: UiText.body(chats[row.chatId] ?? s.chats),
              subtitle: UiText.small(row.draft.body),
              trailing: UiIconButton.plain(
                icon: UiIconKind.x,
                tooltip: s.cancelDelivery,
                onPressed: () => inbox.discard(row.draft.id),
              ),
            ),
          if (inbox.state.queued.isNotEmpty)
            UiAction.primary(label: s.retry, onPressed: inbox.retryDelivery),
        ],
      ),
    );
  }
}
