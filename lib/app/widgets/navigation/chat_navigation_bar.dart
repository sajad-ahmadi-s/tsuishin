import 'package:ui_kit/ui_kit.dart';

import 'package:cupertino_ui/cupertino_ui.dart';

/// A translucent chat bar whose background stays constant while scrolling.
class ChatNavigationBar extends StatelessWidget
    implements ObstructingPreferredSizeWidget {
  const ChatNavigationBar({
    super.key,
    required this.title,
    required this.onBack,
    this.trailing,
    this.thread = false,
  });
  final Widget title;
  final VoidCallback onBack;
  final Widget? trailing;
  final bool thread;

  @override
  bool shouldFullyObstruct(BuildContext context) => false;

  @override
  Size get preferredSize => Size.fromHeight(thread ? threadHeight : 52);
  static const double threadHeight = 64;

  @override
  Widget build(BuildContext context) {
    final colors = UiTheme.of(context).colors;
    if (thread) {
      return DecoratedBox(
        decoration: BoxDecoration(
          color: colors.cream1,
          border: Border(bottom: BorderSide(width: 0, color: colors.cream2)),
        ),
        child: SafeArea(
          bottom: false,
          child: SizedBox(
            height: threadHeight,
            child: Padding(
              padding: const EdgeInsetsDirectional.only(end: 12),
              child: Row(
                children: [
                  ChatBackButton(onPressed: onBack),
                  Expanded(child: title),
                  ?trailing,
                ],
              ),
            ),
          ),
        ),
      );
    }
    return CupertinoTheme(
      data: CupertinoThemeData(
        brightness: colors.cream0.computeLuminance() < .179
            ? Brightness.dark
            : Brightness.light,
        primaryColor: colors.primary,
      ),
      child: CupertinoNavigationBar(
        backgroundColor: colors.cream0.withValues(alpha: .82),
        automaticBackgroundVisibility: false,
        enableBackgroundFilterBlur: true,
        transitionBetweenRoutes: false,
        border: Border(
          bottom: BorderSide(
            color: colors.cream2.withValues(alpha: .6),
            width: .5,
          ),
        ),
        leading: ChatBackButton(onPressed: onBack),
        middle: title,
        trailing: trailing,
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(8),
          child: SizedBox(height: 8),
        ),
      ),
    );
  }
}

class ChatBackButton extends StatelessWidget {
  const ChatBackButton({super.key, required this.onPressed});
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => UiPressable(
    onTap: onPressed,
    semanticLabel: CupertinoLocalizations.of(context).backButtonLabel,
    child: SizedBox.square(
      dimension: 44,
      child: Center(
        child: UiIcon(
          kind: Directionality.of(context) == TextDirection.rtl
              ? UiIconKind.right
              : UiIconKind.left,
          size: 28,
          stroke: 2,
          color: UiTheme.of(context).colors.primary,
        ),
      ),
    ),
  );
}

/// Conversation identity with a distinct presence style.
class ChatTitle extends StatelessWidget {
  const ChatTitle({
    super.key,
    required this.name,
    this.status,
    this.online = false,
    this.centered = false,
  });
  final String name;
  final String? status;
  final bool online;
  final bool centered;
  @override
  Widget build(BuildContext context) {
    final colors = UiTheme.of(context).colors;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: centered
          ? CrossAxisAlignment.center
          : CrossAxisAlignment.start,
      children: [
        Flexible(
          child: Text(
            name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: colors.ink0,
              fontSize: 19,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        if (status != null)
          Flexible(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (online) ...[
                  DecoratedBox(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: colors.success,
                    ),
                    child: const SizedBox.square(dimension: 8),
                  ),
                  const SizedBox(width: 5),
                ],
                Flexible(
                  child: Text(
                    status!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: online ? colors.primary : colors.ink2,
                      fontSize: 14,
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
