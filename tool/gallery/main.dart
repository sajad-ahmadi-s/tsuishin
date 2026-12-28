import 'package:material_ui/material_ui.dart';
import 'package:ui_kit/gallery.dart';
import 'package:tsuishin/app/paper_theme.dart';

import 'src/sections/messaging_section.dart';
import 'src/sections/profile_section.dart';

void main() {
  runApp(
    const ReferenceApp(
      title: 'The Tsuishin Era UI kit',
      brand: 'Tsuishin',
      rtlBrand: 'تسویشین',
      description: 'Preview Tsuishin branding, profiles, messages and attachments. Switch themes or text direction to compare layouts.',
      paper: paperLight,
      sections: [ProfileSection(), MessagingSection()],
    ),
  );
}
