import 'package:ui_kit/ui_kit.dart';
import 'package:flutter/semantics.dart' show CustomSemanticsAction;
import 'package:flutter/widgets.dart';

class ReplyGesture extends StatefulWidget {
  const ReplyGesture({
    super.key,
    required this.messageId,
    required this.label,
    required this.onReply,
    required this.child,
    this.onQuickReaction,
    this.quickReactionLabel,
    this.onLongPress,
  });
  final String messageId;
  final String label;
  final VoidCallback? onReply;
  final Widget child;
  final VoidCallback? onQuickReaction;
  final String? quickReactionLabel;
  final VoidCallback? onLongPress;
  @override
  State<ReplyGesture> createState() => _ReplyGestureState();
}

class _ReplyGestureState extends State<ReplyGesture> {
  double _offset = 0;
  bool _dragging = false;
  bool _pressed = false;

  @override
  void didUpdateWidget(ReplyGesture oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.messageId != widget.messageId) {
      _offset = 0;
      _dragging = false;
    }
  }

  void _finish({bool cancelled = false}) {
    final reply = !cancelled && _offset >= 48;
    setState(() {
      _offset = 0;
      _dragging = false;
    });
    if (reply) widget.onReply?.call();
  }

  @override
  Widget build(BuildContext context) {
    final theme = UiTheme.of(context);
    final direction = Directionality.of(context) == TextDirection.rtl
        ? -1.0
        : 1.0;
    return Semantics(
      customSemanticsActions: {
        if (widget.onReply != null)
          CustomSemanticsAction(label: widget.label): widget.onReply!,
        if (widget.onQuickReaction != null && widget.quickReactionLabel != null)
          CustomSemanticsAction(label: widget.quickReactionLabel!):
              widget.onQuickReaction!,
      },
      child: Listener(
        onPointerDown: (_) {
          if (widget.onLongPress != null) setState(() => _pressed = true);
        },
        onPointerUp: (_) {
          if (_pressed) setState(() => _pressed = false);
        },
        onPointerCancel: (_) {
          if (_pressed) setState(() => _pressed = false);
        },
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onLongPress: widget.onLongPress,
          onSecondaryTap: widget.onLongPress,
          onHorizontalDragStart: widget.onReply == null
              ? null
              : (_) => setState(() => _dragging = true),
          onHorizontalDragUpdate: widget.onReply == null
              ? null
              : (details) => setState(() {
                  _offset = (_offset + details.delta.dx * direction).clamp(
                    0,
                    72,
                  );
                }),
          onHorizontalDragEnd: widget.onReply == null ? null : (_) => _finish(),
          onHorizontalDragCancel: widget.onReply == null
              ? null
              : () => _finish(cancelled: true),
          child: Stack(
            alignment: AlignmentDirectional.centerStart,
            children: [
              if (_offset >= 24)
                UiIcon(kind: UiIconKind.undo, color: theme.colors.primary),
              AnimatedContainer(
                duration: _dragging || MediaQuery.disableAnimationsOf(context)
                    ? Duration.zero
                    : theme.motion.fast,
                transform: Matrix4.translationValues(_offset * direction, 0, 0),
                child: AnimatedScale(
                  scale: _pressed ? .97 : 1,
                  duration: MediaQuery.disableAnimationsOf(context)
                      ? Duration.zero
                      : const Duration(milliseconds: 500),
                  curve: Curves.easeOutCubic,
                  child: widget.child,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
