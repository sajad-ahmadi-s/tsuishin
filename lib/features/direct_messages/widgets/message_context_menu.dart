import 'package:tsuishin/app/widgets/messaging/emoji_picker.dart';
import 'package:ui_kit/ui_kit.dart';

import 'dart:math' as math;
import 'dart:ui' show ImageFilter;

import 'package:flutter/widgets.dart';

/// Full-screen message focus, independent of its position in the conversation.
class MessageContextMenu extends StatefulWidget {
  const MessageContextMenu({
    super.key,
    required this.emojis,
    required this.actions,
    required this.onEmoji,
    required this.searchLabel,
    required this.expandLabel,
    this.anchor,
    this.outgoing = false,
    this.preview,
  });
  final List<String> emojis;
  final List<Widget> actions;
  final ValueChanged<String> onEmoji;
  final String searchLabel;
  final String expandLabel;
  final Rect? anchor;
  final bool outgoing;
  final Widget? preview;
  @override
  State<MessageContextMenu> createState() => _MessageContextMenuState();
}

class _MessageContextMenuState extends State<MessageContextMenu> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) => SizedBox.expand(
    child: Stack(
      children: [
        Positioned.fill(
          child: IgnorePointer(
            child: ClipRect(
              key: const ValueKey('message-menu-backdrop'),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 24, sigmaY: 24),
                child: const ColoredBox(color: Color(0x40000000)),
              ),
            ),
          ),
        ),
        SafeArea(
          minimum: EdgeInsets.only(
            bottom: MediaQuery.viewInsetsOf(context).bottom,
          ),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final width = math.min(384.0, constraints.maxWidth);
                final scale = MediaQuery.textScalerOf(context).scale(16) / 16;
                final actionWidth = _expanded
                    ? width
                    : math.min(width, math.max(200.0, width * .64 * scale));
                final right =
                    widget.outgoing !=
                    (Directionality.of(context) == TextDirection.rtl);
                return CustomMultiChildLayout(
                  delegate: _FocusedMessageLayout(
                    width: width,
                    actionWidth: actionWidth,
                    right: right,
                    desiredTop: widget.anchor == null
                        ? null
                        : widget.anchor!.top -
                              MediaQuery.viewPaddingOf(context).top -
                              12,
                  ),
                  children: [
                    LayoutId(
                      id: _MenuPart.reactions,
                      child: _ReactionStrip(
                        key: const ValueKey('message-menu-emoji-strip'),
                        emojis: widget.emojis,
                        onEmoji: widget.onEmoji,
                        expanded: _expanded,
                        expandLabel: widget.expandLabel,
                        onExpand: () => setState(() => _expanded = !_expanded),
                      ),
                    ),
                    LayoutId(
                      id: _MenuPart.preview,
                      child: SingleChildScrollView(
                        key: const ValueKey('message-menu-preview'),
                        primary: false,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                          child: IgnorePointer(
                            child: widget.preview ?? const SizedBox.shrink(),
                          ),
                        ),
                      ),
                    ),
                    LayoutId(
                      id: _MenuPart.gap,
                      child: SizedBox(
                        key: ValueKey('message-menu-gap'),
                        height: 12,
                      ),
                    ),
                    LayoutId(
                      id: _MenuPart.actions,
                      child: SingleChildScrollView(
                        primary: false,
                        child: UiMenuShell(
                          key: const ValueKey('message-menu-actions'),
                          width: actionWidth,
                          translucent: true,
                          radius: 24,
                          children: _expanded
                              ? [
                                  SizedBox(
                                    height: 300,
                                    child: EmojiPicker(
                                      searchLabel: widget.searchLabel,
                                      onSelected: widget.onEmoji,
                                    ),
                                  ),
                                ]
                              : [...widget.actions],
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      ],
    ),
  );
}

enum _MenuPart { reactions, preview, gap, actions }

/// Measure all three surfaces before placing the bubble at the viewport center.
/// Compact viewports cap scrollable content instead of clipping the menu offscreen.
class _FocusedMessageLayout extends MultiChildLayoutDelegate {
  _FocusedMessageLayout({
    required this.width,
    required this.actionWidth,
    required this.right,
    this.desiredTop,
  });
  final double width;
  final double actionWidth;
  final bool right;
  final double? desiredTop;
  @override
  void performLayout(Size size) {
    final strip = layoutChild(
      _MenuPart.reactions,
      BoxConstraints.tightFor(width: width),
    );
    final panelBudget = math.max(0.0, size.height - strip.height - 68);
    final panel = layoutChild(
      _MenuPart.actions,
      BoxConstraints(
        minWidth: actionWidth,
        maxWidth: actionWidth,
        maxHeight: math.min(size.height * .66, panelBudget),
      ),
    );
    final previewBudget = math.max(
      0.0,
      size.height - strip.height - panel.height - 20,
    );
    final preview = layoutChild(
      _MenuPart.preview,
      BoxConstraints(
        minWidth: width,
        maxWidth: width,
        maxHeight: math.min(size.height * .38, previewBudget),
      ),
    );
    layoutChild(
      _MenuPart.gap,
      BoxConstraints.tightFor(width: width, height: 12),
    );
    final minTop = strip.height + 8;
    final maxTop = math.max(
      minTop,
      size.height - panel.height - 12 - preview.height,
    );
    final top = (desiredTop ?? (size.height / 2 - preview.height / 2)).clamp(
      minTop,
      maxTop,
    );
    final left = (size.width - width) / 2;
    positionChild(_MenuPart.reactions, Offset(left, top - strip.height - 8));
    positionChild(_MenuPart.preview, Offset(left, top));
    positionChild(_MenuPart.gap, Offset(left, top + preview.height));
    positionChild(
      _MenuPart.actions,
      Offset(
        right ? left + width - panel.width : left,
        top + preview.height + 12,
      ),
    );
  }

  @override
  bool shouldRelayout(_FocusedMessageLayout oldDelegate) =>
      width != oldDelegate.width ||
      actionWidth != oldDelegate.actionWidth ||
      right != oldDelegate.right ||
      desiredTop != oldDelegate.desiredTop;
}

class _ReactionStrip extends StatelessWidget {
  const _ReactionStrip({
    super.key,
    required this.emojis,
    required this.onEmoji,
    required this.expanded,
    required this.expandLabel,
    required this.onExpand,
  });
  final List<String> emojis;
  final ValueChanged<String> onEmoji;
  final bool expanded;
  final String expandLabel;
  final VoidCallback onExpand;
  @override
  Widget build(BuildContext context) {
    final colors = UiTheme.of(context).colors;
    final dark = colors.cream0.computeLuminance() < .179;
    return UiMenuShell(
      translucent: true,
      radius: 32,
      padding: const EdgeInsets.all(2),
      children: [
        Row(
          children: [
            Expanded(
              child: SizedBox(
                height: 44,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  children: [
                    for (final emoji in emojis)
                      UiPressable(
                        semanticLabel: emoji,
                        onTap: () => onEmoji(emoji),
                        child: SizedBox.square(
                          dimension: 44,
                          child: Center(
                            child: Text(
                              emoji,
                              style: const TextStyle(fontSize: 30),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            UiPressable(
              semanticLabel: expandLabel,
              onTap: onExpand,
              child: SizedBox.square(
                dimension: 44,
                child: Center(
                  child: DecoratedBox(
                    key: const ValueKey('message-menu-chevron-background'),
                    decoration: BoxDecoration(
                      color: colors.ink0.withValues(alpha: dark ? .24 : .10),
                      shape: BoxShape.circle,
                    ),
                    child: SizedBox.square(
                      dimension: 32,
                      child: Center(
                        child: UiIcon(
                          kind: expanded ? UiIconKind.up : UiIconKind.down,
                          color: colors.ink0,
                          size: 20,
                          stroke: 2.5,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class SelectableMessage extends StatelessWidget {
  const SelectableMessage({
    super.key,
    required this.selecting,
    required this.selected,
    required this.onToggle,
    required this.label,
    required this.child,
  });
  final bool selecting;
  final bool selected;
  final VoidCallback onToggle;
  final String label;
  final Widget child;
  @override
  Widget build(BuildContext context) {
    if (!selecting) return child;
    final colors = UiTheme.of(context).colors;
    return Semantics(
      label: label,
      excludeSemantics: true,
      checked: selected,
      onTap: onToggle,
      child: UiPressable(
        onTap: onToggle,
        excludeFromSemantics: true,
        child: ColoredBox(
          color: selected ? colors.aiTint : const Color(0x00000000),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: IgnorePointer(
              child: Row(
                children: [
                  UiIcon(
                    kind: selected ? UiIconKind.checkCircle : UiIconKind.circle,
                    color: selected ? colors.primary : colors.ink3,
                    size: 24,
                  ),
                  const SizedBox(width: 8),
                  Expanded(child: child),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
