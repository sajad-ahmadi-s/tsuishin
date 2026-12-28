import 'package:ui_kit/ui_kit.dart';

import 'package:flutter/widgets.dart';

enum AttachmentPickerTab { gallery, file, camera }

final class AttachmentTabBar extends StatelessWidget {
  const AttachmentTabBar({
    super.key,
    required this.selected,
    required this.galleryLabel,
    required this.fileLabel,
    required this.cameraLabel,
    this.onGallery,
    this.onFile,
    this.onCamera,
  });

  final AttachmentPickerTab selected;
  final String galleryLabel;
  final String fileLabel;
  final String cameraLabel;
  final VoidCallback? onGallery;
  final VoidCallback? onFile;
  final VoidCallback? onCamera;

  @override
  Widget build(BuildContext context) {
    final colors = UiTheme.of(context).colors;
    return Container(
      height: 42,
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: colors.ink0.withValues(alpha: .05),
        border: Border.all(color: colors.ink0.withValues(alpha: .09)),
        borderRadius: BorderRadius.circular(26),
      ),
      child: Row(
        children: [
          for (final (tab, label, tap) in [
            (AttachmentPickerTab.gallery, galleryLabel, onGallery),
            (AttachmentPickerTab.file, fileLabel, onFile),
            (AttachmentPickerTab.camera, cameraLabel, onCamera),
          ])
            Expanded(
              child: Semantics(
                selected: selected == tab,
                child: UiPressable(
                  semanticLabel: label,
                  onTap: tap,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: selected == tab ? colors.primaryFill : null,
                      borderRadius: BorderRadius.circular(22),
                    ),
                    child: Center(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          label,
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w500,
                            color: selected == tab
                                ? colors.onPrimary
                                : colors.ink0,
                            decoration: TextDecoration.none,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

final class AttachmentGallery extends StatelessWidget {
  const AttachmentGallery({
    super.key,
    required this.photos,
    required this.onPhoto,
    this.onOpenPhoto,
    required this.galleryLabel,
    this.selectedIndices = const [],
    this.videoIndices = const {},
    this.scrollController,
    this.loading = false,
  });

  final List<ImageProvider?> photos;
  final ValueChanged<int>? onPhoto;
  final ValueChanged<int>? onOpenPhoto;

  final String galleryLabel;

  final List<int> selectedIndices;
  final Set<int> videoIndices;
  final ScrollController? scrollController;
  final bool loading;

  @override
  Widget build(BuildContext context) {
    final theme = UiTheme.of(context);
    final grid = GridView.builder(
      controller: scrollController,
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(14, 4, 14, 6),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        mainAxisSpacing: 5,
        crossAxisSpacing: 5,
      ),
      itemCount: loading ? 9 : photos.length,
      itemBuilder: (context, index) {
        if (loading) {
          return const UiSkeleton(
            width: double.infinity,
            height: double.infinity,
            radius: 10,
          );
        }
        final image = photos[index];
        return ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: Semantics(
            selected: selectedIndices.contains(index),
            child: UiPressable(
              key: ValueKey('photo-open-$index'),
              onTap: onOpenPhoto != null
                  ? () => onOpenPhoto!(index)
                  : onPhoto == null
                  ? null
                  : () => onPhoto!(index),
              semanticLabel: '$galleryLabel ${index + 1}',
              child: Stack(
                fit: StackFit.expand,
                children: [
                  if (image == null)
                    ColoredBox(
                      color: theme.colors.cream2,
                      child: Center(
                        child: UiIcon(
                          kind: UiIconKind.image,
                          color: theme.colors.ink2,
                        ),
                      ),
                    )
                  else
                    Image(image: image, fit: BoxFit.cover),
                  if (videoIndices.contains(index))
                    const Center(
                      child: UiIcon(
                        kind: UiIconKind.play,
                        size: 28,
                        color: Color(0xFFFFFFFF),
                      ),
                    ),
                  PositionedDirectional(
                    top: 0,
                    end: 0,
                    child: UiPressable(
                      key: ValueKey('photo-select-$index'),
                      variant: UiPressableVariant.subtle,
                      semanticLabel: '$galleryLabel ${index + 1}',
                      onTap: onPhoto == null ? null : () => onPhoto!(index),
                      child: Padding(
                        padding: const EdgeInsets.all(8),
                        child: Container(
                          width: 24,
                          height: 24,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: selectedIndices.contains(index)
                                ? theme.colors.primaryFill
                                : const Color(0x66000000),
                            border: Border.all(
                              color: const Color(0xFFFFFFFF),
                              width: 2,
                            ),
                          ),
                          child: selectedIndices.contains(index)
                              ? Center(
                                  child: Text(
                                    '${selectedIndices.indexOf(index) + 1}',
                                    style: TextStyle(
                                      color: theme.colors.onPrimary,
                                      fontSize: 12,
                                      decoration: TextDecoration.none,
                                    ),
                                  ),
                                )
                              : null,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
    return loading ? UiSkeletonGroup(child: grid) : grid;
  }
}
