import 'package:flutter/widgets.dart';
import 'package:ui_kit/ui_kit.dart';

/// English brush lettering filled with the selected theme's accent gradient.
class TsuishinWordmark extends StatelessWidget {
  const TsuishinWordmark({super.key, required this.semanticLabel});

  final String semanticLabel;

  @override
  Widget build(BuildContext context) {
    final colors = UiTheme.of(context).colors;
    return Semantics(
      header: true,
      label: semanticLabel,
      child: ExcludeSemantics(
        child: ShaderMask(
          blendMode: BlendMode.srcIn,
          shaderCallback: (bounds) =>
              LinearGradient(colors: [colors.ai3, colors.ai4, colors.ai5])
                  .createShader(bounds),
          child: Image.asset(
            'assets/branding/tsuishin-wordmark.png',

            fit: BoxFit.contain,
            filterQuality: FilterQuality.high,
          ),
        ),
      ),
    );
  }
}
