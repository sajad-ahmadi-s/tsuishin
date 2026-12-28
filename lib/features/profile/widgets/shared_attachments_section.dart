import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoPageRoute;
import 'package:material_ui/material_ui.dart';
import 'package:tsuishin/features/attachments/data/attachment_repository.dart';
import 'package:tsuishin/features/attachments/logic/attachment_preview.dart';
import 'package:tsuishin/features/attachments/view/message_attachment.dart';
import 'package:tsuishin/features/profile/cubit/shared_attachments_cubit.dart';
import 'package:tsuishin/features/profile/models/shared_attachments.dart';
import 'package:tsuishin/l10n/app_localizations.dart';
import 'package:tsuishin/app/widgets/navigation/chat_navigation_bar.dart';
import 'package:ui_kit/ui_kit.dart';

class SharedAttachmentsLink extends StatelessWidget {
  const SharedAttachmentsLink({
    super.key,
    required this.repository,
    required this.attachments,
    required this.conversationId,
    required this.preview,
  });
  final SharedAttachmentRepository repository;
  final AttachmentRepository attachments;
  final String conversationId;
  final bool preview;

  void _open(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    Navigator.of(context).push<void>(
      CupertinoPageRoute(
        builder: (page) => Scaffold(
          appBar: ChatNavigationBar(
            title: UiText.h3(strings.sharedAttachments),
            onBack: () => Navigator.pop(page),
          ),
          body: ListView(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            children: [
              SharedAttachmentsSection(
                repository: repository,
                attachments: attachments,
                conversationId: conversationId,
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    final colors = UiTheme.of(context).colors;
    final link = UiSurface(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      child: UiPressable(
        onTap: () => _open(context),
        child: Row(
          spacing: 12,
          children: [
            UiIcon(kind: UiIconKind.attach, size: 24, color: colors.primary),
            Expanded(child: UiText.body(strings.sharedAttachments)),
            UiIcon(kind: UiIconKind.right, color: colors.ink3),
          ],
        ),
      ),
    );
    if (!preview) return link;
    return BlocProvider(
      create: (_) =>
          SharedAttachmentsCubit(repository, conversationId)..start(),
      child: BlocBuilder<SharedAttachmentsCubit, SharedAttachmentsState>(
        builder: (context, state) {
          if (state.status == SharedAttachmentsStatus.error &&
              state.items.isEmpty) {
            return UiInlineMessage(
              title: strings.sharedFailed,
              child: UiAction.quiet(
                label: strings.retry,
                onPressed: context.read<SharedAttachmentsCubit>().retry,
              ),
            );
          }
          if (state.items.isEmpty) return link;
          return Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: UiText.body(
                      state.hasMore
                          ? strings.sharedPhotoHeading
                          : '${strings.sharedPhotoHeading} (${state.items.length})',
                    ),
                  ),
                  UiAction.quiet(
                    label: strings.seeAll,
                    onPressed: () => _open(context),
                  ),
                ],
              ),
              Row(
                spacing: 5,
                children: [
                  for (int i = 0; i < 4; i++)
                    Expanded(
                      child: AspectRatio(
                        aspectRatio: 1,
                        child: i >= state.items.length
                            ? null
                            : _SharedPhotoTile(
                                item: state.items[i],
                                onOpen: () => _openAttachment(
                                  context,
                                  attachments,
                                  state.items[i],
                                ),
                              ),
                      ),
                    ),
                ],
              ),
            ],
          );
        },
      ),
    );
  }
}

class SharedAttachmentsSection extends StatelessWidget {
  const SharedAttachmentsSection({
    super.key,
    required this.repository,
    required this.attachments,
    required this.conversationId,
  });

  final SharedAttachmentRepository repository;
  final AttachmentRepository attachments;
  final String conversationId;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => SharedAttachmentsCubit(repository, conversationId)..start(),
    child: _SharedAttachmentsContent(attachments: attachments),
  );
}

class _SharedAttachmentsContent extends StatelessWidget {
  const _SharedAttachmentsContent({required this.attachments});

  final AttachmentRepository attachments;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    final spacing = UiTheme.of(context).spacing;
    final cubit = context.watch<SharedAttachmentsCubit>();
    final state = cubit.state;
    return Padding(
      padding: EdgeInsets.only(top: spacing.sp4),
      child: UiSurface(
        padding: EdgeInsets.all(spacing.sp3),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            UiText.h3(strings.sharedAttachments),
            SizedBox(height: spacing.sp2),
            UiSegmentedChoice(
              filled: true,
              height: 48,
              value: state.category.name,
              options: [
                UiSegmentedChoiceOption(
                  value: SharedAttachmentCategory.photos.name,
                  label: strings.sharedPhotos,
                ),
                UiSegmentedChoiceOption(
                  value: SharedAttachmentCategory.files.name,
                  label: strings.sharedFiles,
                ),
                if (state.hasMusic)
                  UiSegmentedChoiceOption(
                    value: SharedAttachmentCategory.music.name,
                    label: strings.sharedMusic,
                  ),
              ],
              onChanged: (value) =>
                  cubit.select(SharedAttachmentCategory.values.byName(value)),
            ),
            SizedBox(height: spacing.sp3),
            if (state.status == SharedAttachmentsStatus.loading &&
                state.items.isEmpty)
              if (state.category == SharedAttachmentCategory.photos)
                const _PhotoGridSkeleton()
              else
                const UiSkeletonGroup(
                  child: Column(
                    children: [
                      UiSkeleton(height: 52),
                      SizedBox(height: 8),
                      UiSkeleton(height: 52),
                    ],
                  ),
                ),
            if (state.status == SharedAttachmentsStatus.error)
              UiInlineMessage(
                title: strings.sharedFailed,
                tone: UiFeedbackTone.danger,
                child: UiAction.quiet(
                  label: strings.retry,
                  onPressed: cubit.retry,
                ),
              ),
            if ((state.status == SharedAttachmentsStatus.success ||
                    state.status == SharedAttachmentsStatus.refreshing) &&
                state.items.isEmpty)
              UiText.body(strings.sharedEmpty),
            if (state.category == SharedAttachmentCategory.photos)
              GridView.builder(
                padding: EdgeInsets.zero,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  mainAxisSpacing: 6,
                  crossAxisSpacing: 6,
                ),
                itemCount: state.items.length,
                itemBuilder: (context, index) => _SharedPhotoTile(
                  item: state.items[index],
                  onOpen: () =>
                      _openAttachment(context, attachments, state.items[index]),
                ),
              )
            else
              for (final (index, item) in state.items.indexed) ...[
                if (index > 0) const UiHairline(inset: 64),
                UiPressable(
                  onTap: () => _openAttachment(context, attachments, item),
                  child: UiListItem(
                    decorated: false,
                    title: item.attachment.fileName,
                    icon: state.category == SharedAttachmentCategory.music
                        ? UiIconKind.headphones
                        : UiIconKind.doc,
                  ),
                ),
              ],
            if (state.hasMore)
              UiAction.quiet(
                label: strings.sharedLoadMore,
                onPressed: state.status == SharedAttachmentsStatus.loading
                    ? null
                    : cubit.loadMore,
              ),
          ],
        ),
      ),
    );
  }
}

void _openAttachment(
  BuildContext context,
  AttachmentRepository attachments,
  SharedAttachment item,
) {
  Navigator.of(context).push<void>(
    CupertinoPageRoute(
      builder: (context) => Scaffold(
        appBar: ChatNavigationBar(
          title: UiText.h3(item.attachment.fileName),
          onBack: () => Navigator.of(context).pop(),
        ),
        body: Center(
          child: MessageAttachmentView(
            repository: attachments,
            attachment: item.attachment,
          ),
        ),
      ),
    ),
  );
}

class _SharedPhotoTile extends StatelessWidget {
  const _SharedPhotoTile({required this.item, required this.onOpen});

  final SharedAttachment item;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final theme = UiTheme.of(context);
    final preview = decodeAttachmentPreview(item.attachment.preview);
    return UiPressable(
      semanticLabel: item.attachment.fileName,
      onTap: onOpen,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(theme.radius.md),
        child: preview == null
            ? ColoredBox(
                color: theme.colors.cream2,
                child: Center(
                  child: UiIcon(
                    kind: UiIconKind.image,
                    color: theme.colors.ink2,
                  ),
                ),
              )
            : Image.memory(
                preview,
                fit: BoxFit.cover,
                excludeFromSemantics: true,
              ),
      ),
    );
  }
}

class _PhotoGridSkeleton extends StatelessWidget {
  const _PhotoGridSkeleton();

  @override
  Widget build(BuildContext context) => UiSkeletonGroup(
    child: GridView.count(
      padding: EdgeInsets.zero,
      crossAxisCount: 3,
      mainAxisSpacing: 6,
      crossAxisSpacing: 6,
      shrinkWrap: true,
      physics: NeverScrollableScrollPhysics(),
      children: [
        for (int i = 0; i < 6; i++)
          UiSkeleton(
            width: double.infinity,
            height: double.infinity,
            radius: 6,
          ),
      ],
    ),
  );
}
