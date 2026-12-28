import 'package:tsuishin/features/attachments/widgets/attachment_gallery.dart';
import 'package:tsuishin/features/attachments/widgets/attachment_preview.dart';
import 'package:tsuishin/features/attachments/widgets/photo_attachment.dart';
import 'package:tsuishin/features/attachments/models/media_caption.dart';
import 'package:tsuishin/features/attachments/view/recent_file_picker.dart';
import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoPageRoute;
import 'package:tsuishin/features/attachments/view/attachment_caption_page.dart';
import 'package:tsuishin/features/attachments/view/attachment_camera_tab.dart';

import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:tsuishin/features/attachments/cubit/attachment_cubit.dart';
import 'package:tsuishin/features/attachments/cubit/attachment_batch_cubit.dart';
import 'package:tsuishin/features/attachments/cubit/camera_preview_cubit.dart';
import 'package:tsuishin/features/attachments/cubit/gallery_cubit.dart';
import 'package:tsuishin/features/attachments/data/camera_preview_repository.dart';
import 'package:tsuishin/features/attachments/data/gallery_repository.dart';
import 'package:tsuishin/features/attachments/models/gallery_photo.dart';
import 'package:tsuishin/features/attachments/models/picked_attachment.dart';
import 'package:tsuishin/features/attachments/view/camera_preview_scope.dart';
import 'package:tsuishin/l10n/app_localizations.dart';
import 'package:ui_kit/ui_kit.dart';

/// A preview-first attachment composer. The caller owns the enclosing route.
class AttachmentSheet extends StatelessWidget {
  const AttachmentSheet({
    super.key,
    required this.onDismiss,
    this.title,
    this.scrollController,
    this.sheetController,
    this.galleryHeight = 380,
    this.galleryRepository,
    this.cameraRepository,
  });

  /// True indicates that the attachment was published.
  final ValueChanged<bool> onDismiss;
  final Widget? title;
  final ScrollController? scrollController;
  final DraggableScrollableController? sheetController;
  final double galleryHeight;

  final GalleryRepository? galleryRepository;
  final CameraPreviewRepository? cameraRepository;

  @override
  Widget build(BuildContext context) => MultiBlocProvider(
    providers: [
      BlocProvider(
        create: (_) =>
            GalleryCubit(galleryRepository ?? const NativeGalleryRepository())
              ..load(),
      ),
      BlocProvider(
        create: (_) => CameraPreviewCubit(
          cameraRepository ?? NativeCameraPreviewRepository(),
        ),
      ),
    ],
    child: _AttachmentSheetContent(
      title: title,
      onDismiss: onDismiss,
      scrollController: scrollController,
      sheetController: sheetController,
      galleryHeight: galleryHeight,
    ),
  );
}

class _AttachmentSheetContent extends StatelessWidget {
  const _AttachmentSheetContent({
    required this.onDismiss,
    this.title,
    this.scrollController,
    this.sheetController,
    required this.galleryHeight,
  });
  final ValueChanged<bool> onDismiss;
  final Widget? title;
  final ScrollController? scrollController;
  final DraggableScrollableController? sheetController;
  final double galleryHeight;

  void _dragUpdate(BuildContext context, DragUpdateDetails details) {
    final controller = sheetController;
    if (controller == null || !controller.isAttached) return;
    final height = MediaQuery.sizeOf(context).height;
    controller.jumpTo(
      (controller.size - details.delta.dy / height).clamp(.45, 1),
    );
  }

  void _dragEnd(BuildContext context, DragEndDetails details) {
    final controller = sheetController;
    if (controller == null || !controller.isAttached) return;
    if (controller.size < .51) {
      unawaited(_cancel(context));
      return;
    }
    final velocity = details.primaryVelocity ?? 0;
    final target = velocity.abs() > 300
        ? (velocity < 0 ? 1.0 : .65)
        : (controller.size > .825 ? 1.0 : .65);
    unawaited(
      controller.animateTo(
        target,
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOut,
      ),
    );
  }

  Future<void> _cancel(BuildContext context) async {
    final cubit = context.read<AttachmentCubit>();
    await cubit.cancel();
    if (!context.mounted || cubit.isClosed) return;
    if (cubit.state.file == null &&
        cubit.state.status == AttachmentStatus.initial) {
      await WidgetsBinding.instance.endOfFrame;
      if (!context.mounted || cubit.isClosed) return;
      onDismiss(false);
    }
  }

  void _showTab(BuildContext context, AttachmentTab tab) =>
      context.read<AttachmentCubit>().showTab(tab);

  Future<void> _capturePhoto(BuildContext context) async {
    final camera = context.read<CameraPreviewCubit>();
    final batch = context.read<AttachmentBatchCubit?>();
    if (batch == null) return;
    final file = await camera.capture();
    if (!context.mounted || camera.isClosed || batch.isClosed || file == null) {
      return;
    }
    await camera.stop();
    if (!context.mounted || camera.isClosed || batch.isClosed) return;
    final sent = await _confirmFile(context, batch, file);
    if (!sent && context.mounted && !camera.isClosed) {
      unawaited(camera.start());
    }
  }

  void _sendSelectedFiles(BuildContext context, String caption) {
    final batch = context.read<AttachmentBatchCubit?>();
    final files = context.read<AttachmentCubit>().state.selectedFiles;
    if (batch == null || files.isEmpty) return;
    batch.enqueueFiles([
      for (var i = 0; i < files.length; i++)
        i == 0 && caption.isNotEmpty ? files[i].withCaption(caption) : files[i],
    ]);
    onDismiss(false);
  }

  Future<void> _pickSource(
    BuildContext context,
    AttachmentSource source,
  ) async {
    final camera = context.read<CameraPreviewCubit>();
    final cubit = context.read<AttachmentCubit>();
    final batch = context.read<AttachmentBatchCubit?>();
    if (source == AttachmentSource.file &&
        batch != null &&
        cubit.supportsMultipleFiles) {
      await camera.stop();
      if (!context.mounted || cubit.isClosed || batch.isClosed) return;
      final files = await cubit.pickFiles();
      if (!context.mounted ||
          cubit.isClosed ||
          batch.isClosed ||
          files.isEmpty) {
        return;
      }
      batch.enqueueFiles(files);
      onDismiss(false);
      return;
    }
    if (source == AttachmentSource.camera) {
      await camera.stop();
    } else {
      unawaited(camera.stop());
    }
    if (context.mounted && !cubit.isClosed) {
      await cubit.pick(source);
    }
  }

  Future<void> _sendPhotos(
    BuildContext context,
    List<GalleryPhoto> photos,
  ) async {
    final batch = context.read<AttachmentBatchCubit>();
    final cubit = context.read<AttachmentCubit>();
    final files = cubit.loadPhotos([for (final photo in photos) photo.id]);
    final theme = UiTheme.of(context);
    final result = await Navigator.of(context).push<MediaCaption>(
      CupertinoPageRoute(
        builder: (_) => UiTheme(
          data: theme,
          child: Material(
            type: MaterialType.transparency,
            child: AttachmentCaptionPage(
              title: title,
              fullFiles: files,
              videoIndices: {
                for (var i = 0; i < photos.length; i++)
                  if (photos[i].isVideo) i,
              },
              previews: [
                for (final photo in photos)
                  photo.thumbnail == null
                      ? null
                      : MemoryImage(photo.thumbnail!),
              ],
            ),
          ),
        ),
      ),
    );
    if (!context.mounted || batch.isClosed || result == null) return;
    if (result.edits.any((edit) => edit.changed)) {
      final edited = await cubit.applyEdits(await files, result);
      if (!context.mounted || batch.isClosed || edited == null) return;
      batch.enqueueFiles(edited);
    } else {
      batch.enqueuePhotos(
        photos,
        caption: result.caption.isEmpty ? null : result.caption,
      );
    }
    onDismiss(false);
  }

  void _sendFile(BuildContext context, PickedAttachment file) {
    final batch = context.read<AttachmentBatchCubit?>();
    if (batch == null) {
      unawaited(context.read<AttachmentCubit>().send());
      return;
    }
    unawaited(_confirmFile(context, batch, file));
  }

  Future<bool> _confirmFile(
    BuildContext context,
    AttachmentBatchCubit batch,
    PickedAttachment file,
  ) async {
    final theme = UiTheme.of(context);
    final result = await Navigator.of(context).push<MediaCaption>(
      CupertinoPageRoute(
        builder: (_) => UiTheme(
          data: theme,
          child: Material(
            type: MaterialType.transparency,
            child: AttachmentCaptionPage(
              title: title,
              previews: file.contentType.startsWith('image/')
                  ? [MemoryImage(file.bytes)]
                  : file.contentType.startsWith('video/')
                  ? [null]
                  : const [],
              fullFiles: Future.value([file]),
              videoIndices: file.contentType.startsWith('video/')
                  ? const {0}
                  : const {},
              fileName: file.name,
            ),
          ),
        ),
      ),
    );
    if (!context.mounted || batch.isClosed || result == null) return false;
    final edited = file.contentType.startsWith('image/')
        ? await context.read<AttachmentCubit>().applyEdits([file], result)
        : [result.caption.isEmpty ? file : file.withCaption(result.caption)];
    if (!context.mounted || batch.isClosed || edited == null) return false;
    batch.enqueueFile(edited.first);
    onDismiss(false);
    return true;
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    final content = BlocConsumer<AttachmentCubit, AttachmentState>(
      listenWhen: (previous, next) =>
          previous.status != next.status &&
          next.status == AttachmentStatus.success &&
          next.operation == AttachmentOperation.uploading,
      listener: (context, _) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (context.mounted) onDismiss(true);
        });
      },
      builder: (context, state) {
        final batch = context.watch<AttachmentBatchCubit?>();
        final galleryStatus = context.watch<GalleryCubit>().state.status;
        final busy = state.status == AttachmentStatus.loading;
        final file = state.file;
        final uploading =
            state.operation == AttachmentOperation.uploading && busy;
        final progress = uploading && file != null
            ? state.transferred / file.bytes.length
            : null;
        return CameraPreviewScope(
          enabled:
              file == null &&
              !busy &&
              state.tab == AttachmentTab.camera &&
              galleryStatus != GalleryStatus.initial &&
              galleryStatus != GalleryStatus.loading,
          child: PopScope(
            canPop:
                !state.attempted ||
                (state.status == AttachmentStatus.success &&
                    state.operation == AttachmentOperation.uploading),
            onPopInvokedWithResult: (didPop, _) {
              if (!didPop) unawaited(_cancel(context));
            },
            child: UiBottomSheet(
              maxHeightFactor: 1,
              showCloseButton: false,
              showHandle: false,
              bodyPadding: file == null
                  ? EdgeInsets.zero
                  : const EdgeInsets.fromLTRB(16, 8, 16, 24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (file == null)
                    Flexible(
                      child: SizedBox(
                        height: sheetController == null
                            ? galleryHeight + 56
                            : double.infinity,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            GestureDetector(
                              behavior: HitTestBehavior.opaque,
                              onVerticalDragUpdate: sheetController == null
                                  ? null
                                  : (details) => _dragUpdate(context, details),
                              onVerticalDragEnd: sheetController == null
                                  ? null
                                  : (details) => _dragEnd(context, details),
                              child: Column(
                                children: [
                                  Semantics(
                                    button: true,
                                    label: strings.attachClose,
                                    child: GestureDetector(
                                      key: const ValueKey(
                                        'ui-bottom-sheet-handle',
                                      ),
                                      behavior: HitTestBehavior.opaque,
                                      onTap: () => unawaited(_cancel(context)),
                                      child: SizedBox(
                                        height: 28,
                                        child: Center(
                                          child: Container(
                                            width: 40,
                                            height: 5,
                                            decoration: BoxDecoration(
                                              color: UiTheme.of(context)
                                                  .colors
                                                  .ink4
                                                  .withValues(alpha: .6),
                                              borderRadius:
                                                  BorderRadius.circular(3),
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                  Padding(
                                    padding: const EdgeInsets.fromLTRB(
                                      20,
                                      2,
                                      20,
                                      10,
                                    ),
                                    child: AttachmentTabBar(
                                      selected: switch (state.tab) {
                                        AttachmentTab.gallery =>
                                          AttachmentPickerTab.gallery,
                                        AttachmentTab.file =>
                                          AttachmentPickerTab.file,
                                        AttachmentTab.camera =>
                                          AttachmentPickerTab.camera,
                                      },
                                      galleryLabel: strings.attachGallery,
                                      fileLabel: strings.attachFile,
                                      cameraLabel: strings.attachCamera,
                                      onGallery: busy
                                          ? null
                                          : () =>
                                                state.tab ==
                                                    AttachmentTab.gallery
                                                ? _pickSource(
                                                    context,
                                                    AttachmentSource.gallery,
                                                  )
                                                : _showTab(
                                                    context,
                                                    AttachmentTab.gallery,
                                                  ),
                                      onFile: busy
                                          ? null
                                          : () => _showTab(
                                              context,
                                              AttachmentTab.file,
                                            ),
                                      onCamera: busy
                                          ? null
                                          : () => _showTab(
                                              context,
                                              AttachmentTab.camera,
                                            ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Expanded(
                              child: switch (state.tab) {
                                AttachmentTab.file => RecentFilePicker(
                                  cached: context
                                      .read<AttachmentCubit>()
                                      .cachedRecentFiles,
                                  loadRecent: context
                                      .read<AttachmentCubit>()
                                      .recentFiles,
                                  selected: state.selectedFiles,
                                  busy: busy,
                                  scrollController: scrollController,
                                  onPick: () => unawaited(
                                    context
                                        .read<AttachmentCubit>()
                                        .selectFiles(),
                                  ),
                                  onRecent: (file) => unawaited(
                                    context
                                        .read<AttachmentCubit>()
                                        .selectRecentFile(file),
                                  ),
                                  onRemove: context
                                      .read<AttachmentCubit>()
                                      .removeSelectedFile,
                                  onSend: (caption) =>
                                      _sendSelectedFiles(context, caption),
                                ),
                                AttachmentTab.camera =>
                                  BlocBuilder<
                                    CameraPreviewCubit,
                                    CameraPreviewState
                                  >(
                                    builder: (context, preview) =>
                                        AttachmentCameraTab(
                                          preview: preview,
                                          scrollController: scrollController,
                                          onCapture:
                                              preview.status ==
                                                  CameraPreviewStatus.success
                                              ? () => unawaited(
                                                  _capturePhoto(context),
                                                )
                                              : null,
                                          onRetry: () => unawaited(
                                            context
                                                .read<CameraPreviewCubit>()
                                                .start(),
                                          ),
                                        ),
                                  ),
                                AttachmentTab.gallery =>
                                  BlocBuilder<GalleryCubit, GalleryState>(
                                    builder: (context, gallery) => Column(
                                      children: [
                                        if (gallery.status ==
                                                GalleryStatus.denied ||
                                            gallery.status ==
                                                GalleryStatus.error)
                                          Padding(
                                            padding: const EdgeInsets.all(12),
                                            child: UiText.caption(
                                              strings.attachGalleryUnavailable,
                                            ),
                                          ),
                                        if (gallery.selectionLimitReached)
                                          UiInlineMessage(
                                            title: strings
                                                .attachmentSelectionLimit,
                                          ),
                                        if (gallery.photos.isEmpty &&
                                            gallery.status !=
                                                GalleryStatus.initial &&
                                            gallery.status !=
                                                GalleryStatus.loading)
                                          UiAction.quiet(
                                            label: strings.selectFromGallery,
                                            onPressed: busy
                                                ? null
                                                : () => _pickSource(
                                                    context,
                                                    AttachmentSource.gallery,
                                                  ),
                                          ),
                                        Expanded(
                                          child: AttachmentGallery(
                                            loading:
                                                gallery.status ==
                                                    GalleryStatus.initial ||
                                                gallery.status ==
                                                    GalleryStatus.loading,
                                            scrollController: scrollController,
                                            photos: gallery.photos
                                                .map(
                                                  (photo) =>
                                                      photo.thumbnail == null
                                                      ? null
                                                      : MemoryImage(
                                                          photo.thumbnail!,
                                                        ),
                                                )
                                                .toList(),
                                            galleryLabel: strings.attachPhoto,
                                            videoIndices: {
                                              for (
                                                var i = 0;
                                                i < gallery.photos.length;
                                                i++
                                              )
                                                if (gallery.photos[i].isVideo)
                                                  i,
                                            },
                                            selectedIndices: [
                                              for (final id
                                                  in gallery.selectedIds)
                                                gallery.photos.indexWhere(
                                                  (photo) => photo.id == id,
                                                ),
                                            ],
                                            onOpenPhoto: busy || batch == null
                                                ? null
                                                : (index) => _sendPhotos(
                                                    context,
                                                    [gallery.photos[index]],
                                                  ),
                                            onPhoto: busy
                                                ? null
                                                : (index) => context
                                                      .read<GalleryCubit>()
                                                      .toggle(
                                                        gallery
                                                            .photos[index]
                                                            .id,
                                                      ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                              },
                            ),

                            if (state.tab == AttachmentTab.gallery &&
                                batch != null)
                              BlocBuilder<GalleryCubit, GalleryState>(
                                builder: (context, gallery) {
                                  if (gallery.selectedIds.isEmpty) {
                                    return const SizedBox.shrink();
                                  }
                                  return Padding(
                                    padding: const EdgeInsets.fromLTRB(
                                      16,
                                      6,
                                      16,
                                      10,
                                    ),
                                    child: UiAction.primary(
                                      label: strings.continuePhotos(
                                        gallery.selectedIds.length,
                                      ),
                                      onPressed: busy
                                          ? null
                                          : () => _sendPhotos(context, [
                                              for (final id
                                                  in gallery.selectedIds)
                                                gallery.photos.firstWhere(
                                                  (photo) => photo.id == id,
                                                ),
                                            ]),
                                    ),
                                  );
                                },
                              ),
                          ],
                        ),
                      ),
                    )
                  else ...[
                    UiSheetHeader.endAction(
                      title: UiText.h3(strings.attachmentPreview),
                      trailing: UiIconButton.plain(
                        icon: UiIconKind.x,
                        tooltip: strings.attachClose,
                        onPressed: () => unawaited(_cancel(context)),
                      ),
                    ),
                    if (file.contentType.startsWith('image/'))
                      Center(
                        child: PhotoAttachment(
                          image: MemoryImage(file.bytes),
                          label: strings.attachmentPreview,
                          onOpen: null,
                          progress: progress,
                        ),
                      )
                    else
                      AttachmentPreview(
                        name: file.name,
                        thumbnail: UiIcon(
                          kind: UiIconKind.doc,
                          color: UiTheme.of(context).colors.ink1,
                        ),
                        progress: progress,
                      ),
                    SizedBox(height: UiTheme.of(context).spacing.sp3),
                    UiAction.primary(
                      label: strings.sendMessage,
                      isLoading: uploading,
                      onPressed:
                          busy || state.failure == AttachmentFailure.cleanup
                          ? null
                          : () => _sendFile(context, file),
                    ),
                  ],
                  if (state.failure case final failure?) ...[
                    SizedBox(height: UiTheme.of(context).spacing.sp3),
                    UiInlineMessage(
                      title: switch (failure) {
                        AttachmentFailure.empty => strings.attachmentEmpty,
                        AttachmentFailure.tooLarge =>
                          strings.attachmentTooLarge,
                        AttachmentFailure.invalidName =>
                          strings.attachmentInvalidName,
                        AttachmentFailure.picker =>
                          strings.attachmentPickerFailed,
                        AttachmentFailure.upload =>
                          strings.attachmentUploadFailed,
                        AttachmentFailure.cleanup =>
                          strings.attachmentCleanupFailed,
                      },
                      tone: UiFeedbackTone.danger,
                      child: failure == AttachmentFailure.cleanup
                          ? UiAction.quiet(
                              label: strings.retry,
                              onPressed: () => _cancel(context),
                            )
                          : null,
                    ),
                  ],
                ],
              ),
            ),
          ),
        );
      },
    );
    if (sheetController == null) return content;
    return TapRegion(
      behavior: HitTestBehavior.opaque,
      consumeOutsideTaps: true,
      onTapOutside: (_) => unawaited(_cancel(context)),
      child: content,
    );
  }
}
