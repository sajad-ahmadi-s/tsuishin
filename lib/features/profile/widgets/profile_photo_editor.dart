import 'package:tsuishin/features/profile/widgets/preview_avatar.dart';
import 'package:flutter/widgets.dart';
import 'package:ui_kit/ui_kit.dart';

/// Photo controls with host-owned selection, upload and removal behavior.
class ProfilePhotoEditor extends StatelessWidget {
  const ProfilePhotoEditor({
    super.key,
    required this.name,
    required this.changeLabel,
    required this.removeLabel,
    required this.onChange,
    this.image,
    this.onRemove,
    this.busy = false,
  });
  final String name;
  final String changeLabel;
  final String removeLabel;
  final ImageProvider? image;
  final VoidCallback? onChange;
  final VoidCallback? onRemove;
  final bool busy;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    spacing: UiTheme.of(context).spacing.sp3,
    children: [
      PreviewAvatar(name: name, image: image, size: 152),
      Wrap(
        alignment: WrapAlignment.center,
        spacing: UiTheme.of(context).spacing.sp2,
        children: [
          UiAction.secondary(
            label: changeLabel,
            foregroundColor: UiTheme.of(context).colors.ink0,
            leadingIcon: UiIconKind.image,
            isLoading: busy,
            onPressed: onChange,
          ),
          if (image != null)
            UiAction.quiet(
              label: removeLabel,
              foregroundColor: UiTheme.of(context).colors.terracotta,
              leadingIcon: UiIconKind.trash,
              onPressed: busy ? null : onRemove,
            ),
        ],
      ),
    ],
  );
}
