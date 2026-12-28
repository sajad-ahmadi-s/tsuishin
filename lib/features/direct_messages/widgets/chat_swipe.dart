import 'package:flutter/semantics.dart' show CustomSemanticsAction;
import 'package:flutter/widgets.dart';
import 'package:tsuishin/features/direct_messages/models/chat_preferences.dart';
import 'package:tsuishin/l10n/app_localizations.dart';
import 'package:ui_kit/ui_kit.dart';

class ChatSwipe extends StatefulWidget {
  const ChatSwipe({
    super.key,
    required this.settings,
    required this.unread,
    required this.onAction,
    required this.child,
  });
  final ChatPreferences settings;
  final bool unread;
  final ValueChanged<ChatAction> onAction;
  final Widget child;

  @override
  State<ChatSwipe> createState() => _ChatSwipeState();
}

class _ChatSwipeState extends State<ChatSwipe>
    with SingleTickerProviderStateMixin {
  late final _slide = AnimationController(
    vsync: this,
    lowerBound: -1,
    value: 0,
  );
  @override
  void dispose() {
    _slide.dispose();
    super.dispose();
  }

  void _settle(double target) {
    _slide.animateTo(
      target,
      duration: MediaQuery.disableAnimationsOf(context)
          ? Duration.zero
          : UiTheme.of(context).motion.fast,
      curve: Curves.easeOut,
    );
  }

  void _choose(ChatAction action) {
    _slide.value = 0;
    widget.onAction(action);
  }

  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context)!;
    final prefs = widget.settings;
    final actions = {
      ChatAction.pin: (prefs.pinned ? s.unpin : s.pinChat, UiIconKind.pin),
      ChatAction.unread: (
        widget.unread ? s.markRead : s.markUnread,
        UiIconKind.mail,
      ),
      ChatAction.mute: (
        prefs.muted ? s.unmuteChat : s.muteChat,
        UiIconKind.bell,
      ),
      ChatAction.archive: (
        prefs.archived ? s.restoreChat : s.archiveChat,
        UiIconKind.folder,
      ),
    };
    final colors = UiTheme.of(context).colors;
    final direction = Directionality.of(context) == TextDirection.ltr ? 1 : -1;
    final width = (MediaQuery.sizeOf(context).width * .56).clamp(152.0, 202.0);
    return Semantics(
      customSemanticsActions: {
        for (final entry in actions.entries)
          CustomSemanticsAction(label: entry.value.$1): () =>
              _choose(entry.key),
      },
      child: TapRegion(
        onTapOutside: (_) {
          if (_slide.value != 0) _settle(0);
        },
        child: GestureDetector(
          onHorizontalDragStart: (_) => _slide.stop(),
          onHorizontalDragUpdate: (event) =>
              _slide.value += direction * event.delta.dx / width,
          onHorizontalDragEnd: (event) {
            final projected =
                _slide.value +
                direction * event.velocity.pixelsPerSecond.dx / 2000;
            _settle(
              projected.abs() > .32 && projected.sign == _slide.value.sign
                  ? projected.sign
                  : 0,
            );
          },
          onHorizontalDragCancel: () => _settle(0),
          child: AnimatedBuilder(
            animation: _slide,
            child: ColoredBox(color: colors.cream0, child: widget.child),
            builder: (context, child) {
              final start = _slide.value > 0;
              return ClipRect(
                child: Stack(
                  children: [
                    if (_slide.value != 0)
                      PositionedDirectional(
                        top: 0,
                        bottom: 0,
                        start: start ? 0 : null,
                        end: start ? null : 0,
                        width: width,
                        child: Row(
                          children: [
                            for (final entry
                                in actions.entries.skip(start ? 0 : 2).take(2))
                              Expanded(
                                child: UiPressable(
                                  onTap: () => _choose(entry.key),
                                  child: DecoratedBox(
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(14),
                                      color: colors.primary.withValues(
                                        alpha:
                                            entry.key == ChatAction.pin ||
                                                entry.key == ChatAction.archive
                                            ? .13
                                            : .06,
                                      ),
                                    ),
                                    child: Center(
                                      child: Column(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          UiIcon(
                                            kind: entry.value.$2,
                                            color: colors.primary,
                                          ),
                                          const SizedBox(height: 4),
                                          FittedBox(
                                            fit: BoxFit.scaleDown,
                                            child: UiText.small(
                                              entry.value.$1,
                                              color: colors.primary,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    Transform.translate(
                      offset: Offset(direction * width * _slide.value, 0),
                      child: GestureDetector(
                        onTap: _slide.value == 0 ? null : () => _settle(0),
                        child: AbsorbPointer(
                          absorbing: _slide.value != 0,
                          child: child,
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
