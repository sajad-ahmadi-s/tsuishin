import 'package:material_ui/material_ui.dart';
import 'package:tsuishin/app/widgets/branding/postscript_logo.dart';
import 'package:tsuishin/app/widgets/branding/tsuishin_wordmark.dart';
import 'package:tsuishin/features/attachments/widgets/attachment_preview.dart';
import 'package:tsuishin/features/profile/widgets/contact_profile_header.dart';
import 'package:ui_kit/gallery.dart';
import 'package:ui_kit/ui_kit.dart';

final class ProfileSection extends StatefulWidget {
  const ProfileSection({super.key});

  @override
  State<ProfileSection> createState() => _ProfileSectionState();
}

final class _ProfileSectionState extends State<ProfileSection> {
  double _progress = .6;

  void _preview() {
    final theme = UiTheme.of(context);
    showDialog<void>(
      context: context,
      builder: (context) => UiTheme(
        data: theme,
        child: UiRevealMotion(
          child: UiDialogShell(
            title: 'Conversation preview',
            message: 'Review this conversation before opening it.',
            onClose: () => Navigator.of(context).pop(),
            actions: [
              UiAction.secondary(
                label: 'Close',
                onPressed: () => Navigator.of(context).pop(),
              ),
              UiAction.primary(
                label: 'Continue',
                onPressed: () => Navigator.of(context).pop(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => ReferenceSection(
    number: '01',
    title: 'Branding, profile and media',
    child: ReferenceGrid(
      children: [
        const Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            PostscriptLogo(),
            SizedBox(
              height: 64,
              child: TsuishinWordmark(semanticLabel: 'Tsuishin'),
            ),
          ],
        ),
        ContactProfileHeader(
          name: 'Marcus Bell',
          messageLabel: 'Message',
          onMessage: _preview,
        ),
        Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AttachmentPreview(
              name: 'Draft.pdf',
              details: 'Uploading · ${(_progress * 100).round()}%',
              progress: _progress,
            ),
            UiSlider(
              value: _progress,
              onChanged: (value) => setState(() => _progress = value),
            ),
          ],
        ),
      ],
    ),
  );
}
