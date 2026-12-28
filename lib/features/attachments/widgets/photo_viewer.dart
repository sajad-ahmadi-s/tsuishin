import 'package:flutter/widgets.dart';
import 'package:ui_kit/ui_kit.dart';

/// Full-screen photo viewing with pinch-to-zoom and an explicit close action.
class PhotoViewer extends StatelessWidget {
  const PhotoViewer({
    super.key,
    required this.image,
    this.fallback,
    required this.label,
    required this.closeLabel,
    required this.onClose,
  });

  final ImageProvider? image;
  final Widget? fallback;
  final String label;
  final String closeLabel;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: const Color(0xff101010),
      child: SafeArea(
        child: Stack(
          fit: StackFit.expand,
          children: [
            InteractiveViewer(
              minScale: 1,
              maxScale: 4,
              child: Center(
                child: image == null
                    ? fallback
                    : Image(
                        image: image!,
                        width: double.infinity,
                        height: double.infinity,
                        semanticLabel: label,
                        fit: BoxFit.contain,
                        errorBuilder: (_, _, _) =>
                            fallback ??
                            UiIcon(
                              kind: UiIconKind.image,
                              size: 48,
                              color: const Color(0xffffffff),
                            ),
                      ),
              ),
            ),
            PositionedDirectional(
              top: 12,
              start: 12,
              child: UiIconButton.plain(
                icon: UiIconKind.x,
                foregroundColor: const Color(0xffffffff),
                tooltip: closeLabel,
                onPressed: onClose,
                size: 44,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
