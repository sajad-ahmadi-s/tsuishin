import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tsuishin/app/widgets/navigation/chat_navigation_bar.dart';
import 'package:tsuishin/app/widgets/messaging/contact_row.dart';
import 'package:tsuishin/features/direct_messages/cubit/global_search_cubit.dart';
import 'package:tsuishin/features/direct_messages/cubit/inbox_cubit.dart';
import 'package:tsuishin/features/direct_messages/data/chat_tools.dart';
import 'package:tsuishin/features/direct_messages/models/direct_message.dart';
import 'package:tsuishin/l10n/app_localizations.dart';
import 'package:ui_kit/ui_kit.dart';

typedef SearchDestination = ({DirectConversation chat, DirectMessage? message});

class GlobalSearchPage extends StatefulWidget {
  const GlobalSearchPage({
    super.key,
    required this.initial,
    required this.accountId,
  });
  final String initial;
  final String accountId;
  @override
  State<GlobalSearchPage> createState() => _GlobalSearchPageState();
}

class _GlobalSearchPageState extends State<GlobalSearchPage> {
  late final _text = TextEditingController(text: widget.initial);
  Timer? _delay;
  @override
  void initState() {
    super.initState();
    context.read<InboxCubit>().loadContacts();
    _search();
  }

  void _search({
    SearchKind? kind,
    String? author,
    DateTime? day,
    bool clearAuthor = false,
    bool clearDay = false,
  }) {
    _delay?.cancel();
    final cubit = context.read<GlobalSearchCubit>();
    final state = cubit.state;
    cubit.search((
      term: _text.text.trim(),
      kind: kind ?? state.kind,
      author: clearAuthor ? null : author ?? state.author,
      day: clearDay ? null : day ?? state.day,
    ));
  }

  @override
  void dispose() {
    _delay?.cancel();
    _text.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context)!;
    final theme = UiTheme.of(context);
    final inbox = context.watch<InboxCubit>();
    final cubit = context.watch<GlobalSearchCubit>();
    final state = cubit.state;
    final locale = MaterialLocalizations.of(context);
    final chats = {for (final c in inbox.state.conversations) c.id: c};
    final people = {
      widget.accountId: s.you,
      for (final c in inbox.state.contacts) c.id: c.name,
    };
    final names = state.term.toLowerCase();
    final showNames =
        names.isNotEmpty &&
        state.kind == SearchKind.all &&
        state.author == null &&
        state.day == null;
    final matches = chats.values.where(
      (c) => c.contact.name.toLowerCase().contains(names),
    );
    final contacts = inbox.state.contacts.where(
      (c) =>
          c.name.toLowerCase().contains(names) &&
          inbox.state.conversationFor(c) == null,
    );
    return Scaffold(
      backgroundColor: theme.colors.cream0,
      appBar: ChatNavigationBar(
        title: UiText.h3(s.globalSearch),
        onBack: () => Navigator.pop(context),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          children: [
            UiSearchField(
              controller: _text,
              variant: UiSearchFieldVariant.rounded,
              placeholder: s.globalSearch,
              onChanged: (_) {
                _delay?.cancel();
                _delay = Timer(const Duration(milliseconds: 250), _search);
              },
              onSubmitted: (_) => _search(),
            ),
            const SizedBox(height: 12),
            UiSegmentedChoice(
              filled: true,
              height: 44,
              value: state.kind.name,
              options: [
                for (final kind in SearchKind.values)
                  UiSegmentedChoiceOption(
                    value: kind.name,
                    label: switch (kind) {
                      SearchKind.all => s.allResults,
                      SearchKind.media => s.mediaResults,
                      SearchKind.files => s.sharedFiles,
                      SearchKind.links => s.linkResults,
                    },
                  ),
              ],
              onChanged: (name) =>
                  _search(kind: SearchKind.values.byName(name)),
            ),
            Wrap(
              children: [
                UiAction.quiet(
                  leadingIcon: state.author == null
                      ? UiIconKind.user
                      : UiIconKind.x,
                  label: people[state.author] ?? s.senderFilter,
                  onPressed: () async {
                    if (state.author != null) {
                      _search(clearAuthor: true);
                      return;
                    }
                    final id = await showModalBottomSheet<String>(
                      context: context,
                      backgroundColor: theme.colors.cream1,
                      builder: (sheet) => SafeArea(
                        child: ListView(
                          padding: const EdgeInsets.all(16),
                          children: [
                            UiText.h3(s.senderFilter),
                            for (final entry in people.entries)
                              ContactRow(
                                name: entry.value,
                                onPressed: () =>
                                    Navigator.pop(sheet, entry.key),
                              ),
                          ],
                        ),
                      ),
                    );
                    if (mounted && id != null) _search(author: id);
                  },
                ),
                UiAction.quiet(
                  leadingIcon: state.day == null
                      ? UiIconKind.calendar
                      : UiIconKind.x,
                  label: state.day == null
                      ? s.dateFilter
                      : locale.formatShortDate(state.day!),
                  onPressed: () async {
                    if (state.day != null) {
                      _search(clearDay: true);
                      return;
                    }
                    final day = await showDatePicker(
                      context: context,
                      firstDate: DateTime(2000),
                      lastDate: DateTime.now(),
                    );
                    if (mounted && day != null) _search(day: day);
                  },
                ),
              ],
            ),
            if (inbox.state.contactError)
              UiInlineMessage(title: s.contactUnavailable),
            if (showNames) ...[
              for (final chat in matches)
                ContactRow(
                  name: chat.contact.name,
                  subtitle: s.chats,
                  onPressed: () => Navigator.pop<SearchDestination>(context, (
                    chat: chat,
                    message: null,
                  )),
                ),
              for (final contact in contacts)
                ContactRow(
                  name: contact.name,
                  subtitle: s.contacts,
                  onPressed: () async {
                    final chat = await inbox.open(contact);
                    if (context.mounted && chat != null) {
                      Navigator.pop<SearchDestination>(context, (
                        chat: chat,
                        message: null,
                      ));
                    }
                  },
                ),
            ],
            for (final row in state.rows)
              if (chats[state.chats[row.id]] case final chat?) ...[
                const UiHairline(),
                UiPressable(
                  onTap: () => Navigator.pop<SearchDestination>(context, (
                    chat: chat,
                    message: row,
                  )),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        UiText.small(
                          '${chat.contact.name} · ${locale.formatMediumDate(row.sentAt.toLocal())}',
                          color: theme.colors.primary,
                        ),
                        UiText.body(
                          row.body,
                          maxLines: 3,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            if (state.status == GlobalSearchStatus.loading)
              const UiLoadingIndicator(size: 24)
            else if (state.status == GlobalSearchStatus.error)
              UiInlineMessage(
                title: s.messageSearchFailed,
                child: UiAction.quiet(label: s.retry, onPressed: _search),
              )
            else if (state.more)
              UiAction.quiet(
                label: s.moreSearchResults,
                onPressed: () => cubit.search(state.query, append: true),
              )
            else if (state.rows.isEmpty &&
                !(showNames && (matches.isNotEmpty || contacts.isNotEmpty)))
              UiText.body(s.messageSearchEmpty),
          ],
        ),
      ),
    );
  }
}
