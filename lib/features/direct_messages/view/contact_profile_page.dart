import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoPageRoute;
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tsuishin/features/direct_messages/cubit/inbox_cubit.dart';
import 'package:tsuishin/features/direct_messages/data/direct_message_repository.dart';
import 'package:tsuishin/features/direct_messages/view/conversation_search_page.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tsuishin/core/storage/avatar_cache.dart';
import 'package:tsuishin/features/attachments/data/attachment_repository.dart';
import 'package:tsuishin/features/direct_messages/models/direct_message.dart';
import 'package:tsuishin/features/profile/models/profile_details.dart';
import 'package:tsuishin/features/profile/models/shared_attachments.dart';
import 'package:tsuishin/features/profile/widgets/profile_details_section.dart';
import 'package:tsuishin/features/profile/widgets/shared_attachments_section.dart';
import 'package:tsuishin/l10n/app_localizations.dart';
import 'package:tsuishin/app/widgets/navigation/chat_navigation_bar.dart';
import 'package:tsuishin/features/profile/widgets/contact_profile_header.dart';
import 'package:ui_kit/ui_kit.dart';

typedef ContactProfileSearchResult = ({
  DirectConversation conversation,
  DirectMessage message,
});

/// Resolve only the private conversation, without creating a chat on preview.
Future<Object?> showContactProfile(
  BuildContext context, {
  required DirectContact contact,
  required DirectMessageRepository? repository,
  required String? accountId,
  AttachmentRepository? attachments,
  ProfileDetailsRepository? details,
  bool canMessage = true,
}) {
  final inbox = context.read<InboxCubit>();
  return Navigator.of(context).push<Object?>(
    CupertinoPageRoute(
      builder: (_) => BlocBuilder<InboxCubit, InboxState>(
        bloc: inbox,
        builder: (profileContext, state) {
          final existing = state.conversationFor(contact);
          return ContactProfilePage(
            contact: contact,
            conversationId: existing?.id,
            attachments: attachments,
            details: details,
            canMessage: canMessage,
            onSearch:
                existing == null || repository == null || accountId == null
                ? null
                : () async {
                    final result = await Navigator.of(profileContext)
                        .push<DirectMessage>(
                          CupertinoPageRoute(
                            builder: (_) => ConversationSearchPage(
                              repository: repository,
                              conversationId: existing.id,
                              accountId: accountId,
                              contact: contact,
                            ),
                          ),
                        );
                    if (profileContext.mounted && result != null) {
                      Navigator.of(profileContext)
                          .pop((conversation: existing, message: result));
                    }
                  },
          );
        },
      ),
    ),
  );
}

/// Displays the contact already associated with an open conversation.
class ContactProfilePage extends StatelessWidget {
  const ContactProfilePage({
    super.key,
    required this.contact,
    this.conversationId,
    this.attachments,
    this.details,
    this.onSearch,
    this.inConversation = false,
    this.canMessage = true,
  });

  final DirectContact contact;
  final String? conversationId;
  final AttachmentRepository? attachments;
  final ProfileDetailsRepository? details;
  final VoidCallback? onSearch;
  final bool inConversation;
  final bool canMessage;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    final spacing = UiTheme.of(context).spacing;
    return Scaffold(
      appBar: ChatNavigationBar(
        title: UiText.h3(strings.profile),
        onBack: () => Navigator.of(context).pop(),
      ),
      body: SafeArea(
        child: ListView(
          padding: EdgeInsets.all(spacing.sp4),
          children: [
            ContactProfileHeader(
              name: contact.name,
              image: contact.avatarUrl == null
                  ? null
                  : cachedAvatarImage(context, contact.avatarUrl!),
              messageLabel: strings.messageField,
              onMessage: !canMessage
                  ? null
                  : () =>
                        Navigator.of(context).pop(inConversation ? null : true),
              onSearch: onSearch,
              searchLabel: strings.searchMessages,
            ),
            if (details case final source?)
              ProfileDetailsSection(repository: source, accountId: contact.id),
            if (conversationId != null &&
                attachments is SharedAttachmentRepository)
              SharedAttachmentsSection(
                repository: attachments! as SharedAttachmentRepository,
                attachments: attachments!,
                conversationId: conversationId!,
              ),
          ],
        ),
      ),
    );
  }
}
