import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tsuishin/core/storage/avatar_cache.dart';
import 'package:tsuishin/features/direct_messages/cubit/inbox_cubit.dart';
import 'package:tsuishin/features/direct_messages/logic/direct_message_order.dart';
import 'package:tsuishin/features/direct_messages/models/direct_message.dart';
import 'package:tsuishin/features/direct_messages/widgets/chat_loading.dart';
import 'package:tsuishin/l10n/app_localizations.dart';
import 'package:tsuishin/app/widgets/messaging/contact_row.dart';
import 'package:tsuishin/app/widgets/navigation/root_navigation_bar.dart';
import 'package:tsuishin/app/widgets/messaging/conversation_header.dart';
import 'package:ui_kit/ui_kit.dart';

class ContactsPage extends StatefulWidget {
  const ContactsPage({super.key, required this.onContact});
  final ValueChanged<DirectContact> onContact;

  @override
  State<ContactsPage> createState() => _ContactsPageState();
}

class _ContactsPageState extends State<ContactsPage> {
  final _query = TextEditingController();

  @override
  void initState() {
    super.initState();
    context.read<InboxCubit>().loadContacts();
  }

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    final inbox = context.watch<InboxCubit>();
    final state = inbox.state;
    return Scaffold(
      appBar: RootNavigationBar(
        brand: strings.appName,
        title: UiText.h3(strings.contacts),
      ),
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: UiSearchField(
                controller: _query,
                placeholder: strings.searchContacts,
                variant: UiSearchFieldVariant.rounded,
              ),
            ),
            Expanded(
              child: ListenableBuilder(
                listenable: _query,
                builder: (context, _) {
                  final contacts = orderPickerContacts(
                    filterContacts(state.contacts, _query.text),
                    state.conversations,
                    recent: false,
                  );
                  if (state.loadingContacts && state.contacts.isEmpty) {
                    return const SingleChildScrollView(
                      padding: EdgeInsets.symmetric(horizontal: 16),
                      child: ChatLoading(compact: true),
                    );
                  }
                  if (state.contactError && state.contacts.isEmpty) {
                    return UiInlineMessage(
                      title: strings.contactUnavailable,
                      tone: UiFeedbackTone.danger,
                      child: UiAction.quiet(
                        label: strings.retry,
                        onPressed: inbox.loadContacts,
                      ),
                    );
                  }
                  if (contacts.isEmpty) {
                    return Center(child: UiText.body(strings.emptyContacts));
                  }
                  return ListView(
                    padding: EdgeInsets.fromLTRB(
                      16,
                      0,
                      16,
                      16 + MediaQuery.paddingOf(context).bottom,
                    ),
                    children: [
                      if (state.contactError)
                        UiInlineMessage(
                          title: strings.contactUnavailable,
                          tone: UiFeedbackTone.danger,
                          child: UiAction.quiet(
                            label: strings.retry,
                            onPressed: inbox.loadContacts,
                          ),
                        ),
                      for (final (index, contact) in contacts.indexed) ...[
                        if (index == 0 ||
                            _initial(contacts[index - 1]) != _initial(contact))
                          Padding(
                            padding: const EdgeInsets.only(top: 10, bottom: 2),
                            child: UiText.small(
                              _initial(contact),
                              color: UiTheme.of(context).colors.ink1,
                            ),
                          )
                        else
                          const UiHairline(inset: ConversationHeader.textInset),
                        ContactRow(
                          name: contact.name,
                          image: contact.avatarUrl == null
                              ? null
                              : cachedAvatarImage(context, contact.avatarUrl!),
                          onPressed: () => widget.onContact(contact),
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
    );
  }
}

String _initial(DirectContact contact) =>
    contact.name.trim().characters.firstOrNull?.toUpperCase() ?? '#';
