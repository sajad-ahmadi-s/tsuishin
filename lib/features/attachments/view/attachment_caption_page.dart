import 'package:tsuishin/features/attachments/widgets/image_adjustment_page.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tsuishin/features/attachments/cubit/media_caption_cubit.dart';
import 'package:tsuishin/features/attachments/models/media_caption.dart';
import 'package:tsuishin/features/attachments/models/picked_attachment.dart';
import 'package:tsuishin/features/attachments/view/video_attachment.dart';
import 'package:tsuishin/l10n/app_localizations.dart';
import 'package:tsuishin/features/attachments/widgets/media_caption_field.dart';
import 'package:ui_kit/ui_kit.dart';

final class AttachmentCaptionPage extends StatefulWidget {
  const AttachmentCaptionPage({
    super.key,
    required this.previews,
    this.title,
    this.fileName,
    this.fullFiles,
    this.videoIndices = const {},
  });

  final List<ImageProvider?> previews;
  final Widget? title;
  final String? fileName;
  final Future<List<PickedAttachment?>>? fullFiles;
  final Set<int> videoIndices;

  @override
  State<AttachmentCaptionPage> createState() => _AttachmentCaptionPageState();
}

final class _AttachmentCaptionPageState extends State<AttachmentCaptionPage> {
  final _caption = TextEditingController();
  final _pages = PageController();

  @override
  void dispose() {
    _pages.dispose();
    _caption.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => MediaCaptionCubit(widget.previews.length),
    child: BlocBuilder<MediaCaptionCubit, MediaCaptionState>(
      builder: (context, state) {
        final strings = AppLocalizations.of(context)!;
        final cubit = context.read<MediaCaptionCubit>();
        final colors = UiTheme.of(context).colors;
        return Scaffold(
          backgroundColor: colors.cream0,
          body: SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14),
              child: Column(
                children: [
                  SizedBox(
                    height: 64,
                    child: Row(
                      children: [
                        UiIconButton.plain(
                          icon: UiIconKind.left,
                          tooltip: MaterialLocalizations.of(context)
                              .backButtonTooltip,
                          onPressed: () => Navigator.of(context).pop(),
                        ),
                        Expanded(
                          child: widget.title ?? const SizedBox.shrink(),
                        ),
                        if (widget.previews.isNotEmpty &&
                            !widget.videoIndices.contains(state.index)) ...[
                          if (state.edits[state.index].changed)
                            UiIconButton.plain(
                              icon: UiIconKind.refresh,
                              tooltip: strings.resetImage,
                              onPressed: () =>
                                  cubit.adjust(state.index, const MediaEdit()),
                            ),
                          FutureBuilder<List<PickedAttachment?>>(
                            future: widget.fullFiles,
                            builder: (context, snapshot) {
                              final files = snapshot.data;
                              final index = state.index;
                              final bytes =
                                  state.edits[index].rendered ??
                                  (files != null && index < files.length
                                      ? files[index]?.bytes
                                      : null);
                              return UiAction.quiet(
                                label: strings.editPhoto,
                                leadingIcon: UiIconKind.pencil,
                                isLoading:
                                    snapshot.connectionState ==
                                    ConnectionState.waiting,
                                onPressed: () async {
                                  if (bytes == null) {
                                    await showImageEditFailure(context);
                                    return;
                                  }
                                  FocusScope.of(context).unfocus();
                                  final result = await adjustImage(
                                    context,
                                    bytes,
                                  );
                                  if (result != null && !cubit.isClosed) {
                                    cubit.adjust(
                                      index,
                                      MediaEdit(
                                        rendered: result.asUnmodifiableView(),
                                      ),
                                    );
                                  }
                                },
                              );
                            },
                          ),
                        ],
                      ],
                    ),
                  ),
                  Expanded(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(18),
                      child: FutureBuilder<List<PickedAttachment?>>(
                        future: widget.fullFiles,
                        builder: (context, snapshot) {
                          final files = snapshot.data;
                          final loaded =
                              files != null &&
                              files.length == widget.previews.length;
                          if (widget.previews.isEmpty) {
                            return Center(
                              child: UiText.body(
                                widget.fileName ?? strings.attachFile,
                                color: colors.ink0,
                              ),
                            );
                          }
                          return PageView(
                            controller: _pages,
                            onPageChanged: cubit.select,
                            children: [
                              for (var i = 0; i < widget.previews.length; i++)
                                if (widget.videoIndices.contains(i) &&
                                    loaded &&
                                    files[i] != null)
                                  Center(
                                    child: VideoAttachmentView(
                                      bytes: files[i]!.bytes,
                                      contentType: files[i]!.contentType,
                                      label: strings.attachCamera,
                                    ),
                                  )
                                else
                                  _CaptionImage(
                                    image:
                                        loaded &&
                                            files[i] != null &&
                                            !widget.videoIndices.contains(i)
                                        ? MemoryImage(files[i]!.bytes)
                                        : widget.previews[i],
                                    edit: state.edits[i],
                                  ),
                            ],
                          );
                        },
                      ),
                    ),
                  ),
                  if (widget.previews.length > 1 &&
                      MediaQuery.viewInsetsOf(context).bottom == 0)
                    SizedBox(
                      height: 104,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        separatorBuilder: (_, _) => const SizedBox(width: 6),
                        itemCount: widget.previews.length,
                        itemBuilder: (context, i) => Center(
                          child: UiPressable(
                            onTap: () => _pages.jumpToPage(i),
                            semanticLabel:
                                '${i + 1} / ${widget.previews.length}',
                            child: Container(
                              width: 80,
                              height: 80,
                              padding: const EdgeInsets.all(2),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(
                                  color: i == state.index
                                      ? colors.primary
                                      : Colors.transparent,
                                  width: 2,
                                ),
                              ),
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(10),
                                child:
                                    widget.previews[i] == null &&
                                        !state.edits[i].changed
                                    ? UiIcon(
                                        kind: UiIconKind.image,
                                        color: colors.ink2,
                                      )
                                    : Image(
                                        image: state.edits[i].rendered == null
                                            ? widget.previews[i]!
                                            : MemoryImage(
                                                state.edits[i].rendered!,
                                              ),
                                        fit: BoxFit.cover,
                                        errorBuilder: (_, _, _) => UiIcon(
                                          kind: UiIconKind.image,
                                          color: colors.ink2,
                                        ),
                                      ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    child: MediaCaptionField(
                      controller: _caption,
                      placeholder: strings.attachmentCaption,
                      onSend: () => Navigator.of(context)
                          .pop(MediaCaption(_caption.text.trim(), state.edits)),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    ),
  );
}

final class _CaptionImage extends StatelessWidget {
  const _CaptionImage({required this.image, required this.edit});
  final ImageProvider? image;
  final MediaEdit edit;

  @override
  Widget build(BuildContext context) {
    final provider = edit.rendered == null
        ? image
        : MemoryImage(edit.rendered!);
    if (provider == null) {
      return const Center(
        child: UiIcon(
          kind: UiIconKind.image,
          color: Color(0xFF838383),
          size: 40,
        ),
      );
    }
    final photo = Image(
      image: provider,
      fit: BoxFit.contain,
      errorBuilder: (_, _, _) => const UiIcon(
        kind: UiIconKind.image,
        color: Color(0xFF838383),
        size: 40,
      ),
    );
    return Center(
      child: ClipRRect(borderRadius: BorderRadius.circular(16), child: photo),
    );
  }
}
