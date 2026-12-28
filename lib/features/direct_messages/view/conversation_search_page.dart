import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tsuishin/features/direct_messages/cubit/message_search_cubit.dart';
import 'package:tsuishin/features/direct_messages/data/direct_message_repository.dart';
import 'package:tsuishin/features/direct_messages/models/direct_message.dart';
import 'package:tsuishin/features/direct_messages/models/message_search_page.dart';
import 'package:tsuishin/features/direct_messages/widgets/chat_loading.dart';
import 'package:tsuishin/l10n/app_localizations.dart';
import 'package:tsuishin/app/widgets/navigation/chat_navigation_bar.dart';
import 'package:tsuishin/core/storage/avatar_cache.dart';
import 'package:ui_kit/ui_kit.dart';

class ConversationSearchPage extends StatelessWidget {
  const ConversationSearchPage({
    super.key,
    required this.repository,
    required this.conversationId,
    required this.accountId,
    required this.contact,
  });
  final DirectMessageRepository repository;
  final String conversationId;
  final String accountId;
  final DirectContact contact;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => MessageSearchCubit(repository, conversationId),
    child: _ConversationSearchView(accountId: accountId, contact: contact),
  );
}

class _ConversationSearchView extends StatefulWidget {
  const _ConversationSearchView({
    required this.accountId,
    required this.contact,
  });
  final String accountId;
  final DirectContact contact;
  @override
  State<_ConversationSearchView> createState() =>
      _ConversationSearchViewState();
}

class _ConversationSearchViewState extends State<_ConversationSearchView> {
  final _query = TextEditingController();
  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    final cubit = context.watch<MessageSearchCubit>();
    final state = cubit.state;
    final spacing = UiTheme.of(context).spacing.sp3;
    return Scaffold(
      appBar: ChatNavigationBar(
        onBack: () => Navigator.of(context).maybePop(),
        title: Row(
          mainAxisSize: MainAxisSize.min,
          spacing: 10,
          children: [
            UiAvatar(
              name: widget.contact.name,
              size: 38,
              image: widget.contact.avatarUrl == null
                  ? null
                  : cachedAvatarImage(context, widget.contact.avatarUrl!),
            ),
            Flexible(
              child: UiText.h3(
                widget.contact.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
      body: SafeArea(
        top: false,
        child: Column(
          children: [
            Padding(
              padding: EdgeInsets.all(spacing),
              child: UiSearchField(
                controller: _query,
                variant: UiSearchFieldVariant.rounded,
                autofocus: true,
                placeholder: strings.searchMessages,
                onChanged: cubit.updateQuery,
                onSubmitted: cubit.search,
              ),
            ),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: spacing),
              child: UiText.small(
                state.results.isNotEmpty && !state.hasMore
                    ? strings.searchMatchCount(state.results.length)
                    : strings.messageSearchScope(widget.contact.name),
              ),
            ),
            if (state.source == MessageSearchSource.cache)
              UiInlineMessage(title: strings.messageSearchCached),
            if (state.failure != null)
              UiInlineMessage(
                title: state.failure == MessageSearchFailure.queryTooLong
                    ? strings.messageSearchTooLong
                    : strings.messageSearchFailed,
                tone: UiFeedbackTone.danger,
                child: state.failure == MessageSearchFailure.queryTooLong
                    ? null
                    : UiIconButton(
                        icon: UiIconKind.refresh,
                        tooltip: strings.retry,
                        onPressed: state.results.isEmpty
                            ? () => cubit.search(_query.text)
                            : cubit.loadMore,
                      ),
              ),
            Expanded(
              child: NotificationListener<ScrollNotification>(
                onNotification: (notification) {
                  if (notification.metrics.extentAfter < 160 &&
                      state.failure == null) {
                    cubit.loadMore();
                  }
                  return false;
                },
                child: ListView(
                  key: ValueKey(state.revision),
                  keyboardDismissBehavior:
                      ScrollViewKeyboardDismissBehavior.onDrag,
                  padding: EdgeInsets.all(spacing),
                  children: [
                    if (state.status == MessageSearchStatus.loading)
                      const ChatLoading(),
                    if (state.status == MessageSearchStatus.success &&
                        state.results.isEmpty)
                      UiEmptyState(
                        title: strings.messageSearchEmpty,
                        icon: UiIconKind.search,
                      ),
                    for (final (index, message) in state.results.indexed) ...[
                      if (index == 0 ||
                          !DateUtils.isSameDay(
                            message.sentAt.toLocal(),
                            state.results[index - 1].sentAt.toLocal(),
                          ))
                        Padding(
                          padding: const EdgeInsets.only(top: 12, bottom: 6),
                          child: UiText.caption(
                            MaterialLocalizations.of(context)
                                .formatMediumDate(message.sentAt.toLocal()),
                          ),
                        )
                      else
                        const UiHairline(),
                      UiPressable(
                        key: ValueKey(message.id),
                        onTap: () => Navigator.of(context).pop(message),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          child: Row(
                            spacing: 12,
                            children: [
                              Expanded(
                                child: Semantics(
                                  label: message.senderId == widget.accountId
                                      ? strings.you
                                      : widget.contact.name,
                                  child: UiText.body(
                                    message.body,
                                    maxLines: 3,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ),
                              UiText.caption(
                                MaterialLocalizations.of(context)
                                    .formatTimeOfDay(
                                      TimeOfDay.fromDateTime(
                                        message.sentAt.toLocal(),
                                      ),
                                      alwaysUse24HourFormat:
                                          MediaQuery.alwaysUse24HourFormatOf(
                                            context,
                                          ),
                                    ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                    if (state.loadingMore) const ChatLoading(),
                    if (state.hasMore &&
                        !state.loadingMore &&
                        state.failure == null)
                      Center(
                        child: UiIconButton(
                          icon: UiIconKind.down,
                          tooltip: strings.moreSearchResults,
                          onPressed: cubit.loadMore,
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
