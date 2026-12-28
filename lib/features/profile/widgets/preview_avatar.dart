import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoPageRoute;
import 'package:material_ui/material_ui.dart';
import 'package:tsuishin/features/attachments/widgets/photo_viewer.dart';
import 'package:ui_kit/ui_kit.dart';

class PreviewAvatar extends StatelessWidget {
  const PreviewAvatar({
    super.key,
    required this.name,
    required this.size,
    this.image,
  });
  final String name;
  final double size;
  final ImageProvider? image;

  static Future<void> open(
    BuildContext context, {
    required String name,
    ImageProvider? image,
  }) => Navigator.of(context).push<void>(
    CupertinoPageRoute(
      fullscreenDialog: true,
      builder: (page) => PhotoViewer(
        image: image,
        label: name,
        closeLabel: MaterialLocalizations.of(page).closeButtonTooltip,
        onClose: () => Navigator.pop(page),
        fallback: UiAvatar(
          name: name,
          size: MediaQuery.sizeOf(page).shortestSide * .7,
          color: const Color(0xff303d80),
        ),
      ),
    ),
  );
  @override
  Widget build(BuildContext context) => UiPressable(
    semanticLabel: name,
    onTap: () => open(context, name: name, image: image),
    child: UiAvatar(
      name: name,
      image: image,
      size: size,
      color: UiTheme.of(context).colors.ink0.computeLuminance() > .5
          ? const Color(0xff354784)
          : null,
    ),
  );
}
