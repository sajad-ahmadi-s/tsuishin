import 'package:flutter/widgets.dart';
import 'package:ui_kit/ui_kit.dart';

class PaperBackground extends StatelessWidget {
  const PaperBackground({super.key, this.bottom = 0});
  final double bottom;
  @override
  Widget build(BuildContext context) {
    final colors = UiTheme.of(context).colors;
    final size = MediaQuery.sizeOf(context);
    final width = size.width.clamp(0.0, size.height * 1.65).toDouble();
    final dark = colors.cream0.computeLuminance() < .5;
    return IgnorePointer(
      child: ExcludeSemantics(
        child: RepaintBoundary(
          child: ColoredBox(
            color: colors.cream0,
            child: MediaQuery.highContrastOf(context)
                ? const SizedBox.expand()
                : Stack(
                    fit: StackFit.expand,
                    children: [
                      Image.asset(
                        'assets/branding/fibers.png',
                        repeat: ImageRepeat.repeat,
                        fit: BoxFit.none,
                        scale: 3,
                        cacheWidth: 768,
                        opacity: const AlwaysStoppedAnimation(.04),
                        errorBuilder: (_, _, _) => const SizedBox.shrink(),
                      ),
                      Positioned(
                        bottom: bottom,
                        right: 0,
                        child: Image.asset(
                          'assets/branding/landscape.png',
                          width: width,
                          height: width / 3,
                          cacheWidth:
                              (width * MediaQuery.devicePixelRatioOf(context))
                                  .clamp(1, 2172)
                                  .round(),
                          opacity: AlwaysStoppedAnimation(dark ? .55 : .8),
                          errorBuilder: (_, _, _) => const SizedBox.shrink(),
                        ),
                      ),
                    ],
                  ),
          ),
        ),
      ),
    );
  }
}
