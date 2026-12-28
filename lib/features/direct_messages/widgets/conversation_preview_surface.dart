import 'package:flutter/widgets.dart';
import 'package:tsuishin/app/widgets/branding/paper_background.dart';
import 'package:ui_kit/ui_kit.dart';

/// Floating chat preview with a distinct header.
class ConversationPreviewSurface extends StatelessWidget {
  const ConversationPreviewSurface({
    super.key,
    required this.header,
    required this.child,
  });
  final Widget header;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = UiTheme.of(context);
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: theme.colors.cream1,
        borderRadius: BorderRadius.circular(24),
        boxShadow: const [
          BoxShadow(
            color: Color(0x33000000),
            blurRadius: 32,
            offset: Offset(0, 12),
          ),
        ],
      ),
      child: Column(
        children: [
          header,
          const UiHairline(),
          Expanded(
            child: Stack(
              fit: StackFit.expand,
              children: [const PaperBackground(), child],
            ),
          ),
        ],
      ),
    );
  }
}
