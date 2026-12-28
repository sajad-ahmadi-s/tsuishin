import 'package:flutter/widgets.dart';
import 'package:ui_kit/ui_kit.dart';

/// Brush calligraphy of 追伸, colored with the selected theme's ink.
class PostscriptLogo extends StatelessWidget {
  const PostscriptLogo({super.key, this.size = 80});

  final double size;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: Image.asset(
      'assets/branding/tsuishin-calligraphy.png',

      width: size,
      height: size,
      fit: BoxFit.contain,
      color: UiTheme.of(context).colors.ink0,
      colorBlendMode: BlendMode.srcIn,
      filterQuality: FilterQuality.high,
    ),
  );
}
