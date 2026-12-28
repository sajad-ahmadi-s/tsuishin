import 'package:material_ui/material_ui.dart';
import 'package:tsuishin/features/attachments/cubit/camera_preview_cubit.dart';
import 'package:tsuishin/l10n/app_localizations.dart';
import 'package:ui_kit/ui_kit.dart';

final class AttachmentCameraTab extends StatelessWidget {
  const AttachmentCameraTab({
    super.key,
    required this.preview,
    this.scrollController,
    required this.onCapture,
    required this.onRetry,
  });

  final CameraPreviewState preview;
  final ScrollController? scrollController;
  final VoidCallback? onCapture;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    final textureId = preview.textureId;
    return LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        controller: scrollController,
        physics: const AlwaysScrollableScrollPhysics(),
        child: SizedBox(
          height: constraints.maxHeight,
          child: Column(
            children: [
              Expanded(
                child: Center(
                  child: textureId != null
                      ? AspectRatio(
                          aspectRatio: .75,
                          child: Texture(textureId: textureId),
                        )
                      : preview.status == CameraPreviewStatus.error
                      ? UiAction.quiet(label: strings.retry, onPressed: onRetry)
                      : const UiSkeleton(height: 180),
                ),
              ),
              UiIconButton(
                icon: UiIconKind.camera,
                tooltip: strings.attachCamera,
                size: 48,
                active: true,
                onPressed: onCapture,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
