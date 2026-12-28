import 'package:tsuishin/app/widgets/messaging/emoji_message.dart';
import 'package:tsuishin/app/widgets/messaging/message_text.dart';
import 'package:flutter/widgets.dart';
import 'package:tsuishin/app/paper_theme.dart';
import 'package:ui_kit/ui_kit.dart';

enum MessageStatus { pending, sent, read, failed }

final class MessageBubble extends StatelessWidget {
  const MessageBubble({
    super.key,
    required this.body,
    required this.timestamp,
    required this.outgoing,
    this.status,
    this.statusLabel,
    this.quote,
    this.showTail = true,
    this.reactions,
    this.forwardedLabel,
    this.senderLabel,
    this.mediaOverlay = false,
    this.mediaCaption,
  });

  final Widget body;
  final String timestamp;
  final bool outgoing;
  final MessageStatus? status;
  final String? statusLabel;
  final Widget? quote;
  final bool showTail;
  final Widget? reactions;
  final String? forwardedLabel;
  final String? senderLabel;
  final bool mediaOverlay;
  final String? mediaCaption;

  @override
  Widget build(BuildContext context) {
    final theme = UiTheme.of(context);
    final colors = theme.colors;
    final indigo = outgoing && MessageColors.usesIndigo(context);
    final fill = outgoing ? MessageColors.outgoingOf(context) : colors.cream1;
    final ink = indigo ? MessageColors.onIndigo : colors.ink0;
    final muted = indigo
        ? MessageColors.secondary
        : UiColors.readableAccent(colors.ink2, fill);
    final textStyle = TextStyle(color: ink, fontSize: 17, height: 22 / 17);
    final content = MessageInk(
      foreground: ink,
      secondary: muted,
      child: DefaultTextStyle.merge(style: textStyle, child: body),
    );
    final stamp = _MessageTimestamp(
      timestamp: timestamp,
      status: status,
      statusLabel: statusLabel,
      color: muted,
      iconColor: indigo
          ? MessageColors.onIndigo
          : status == MessageStatus.read
          ? UiColors.readableAccent(colors.primary, fill)
          : colors.ink1,
    );
    final captioned = mediaOverlay && (mediaCaption?.isNotEmpty ?? false);
    final inline =
        (timestamp.isNotEmpty || status != null) &&
        quote == null &&
        reactions == null &&
        (captioned || body is Text || body is MessageText);

    final emojiSize = switch (body) {
      MessageText(:final text) when !mediaOverlay => emojiMessageSize(
        text.characters,
      ),
      _ => null,
    };
    if (emojiSize != null || (mediaOverlay && !captioned)) {
      final badge = DecoratedBox(
        decoration: BoxDecoration(
          color: const Color(0x99000000),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
          child: _MessageTimestamp(
            timestamp: timestamp,
            status: status,
            statusLabel: statusLabel,
            color: const Color(0xFFFFFFFF),
            iconColor: const Color(0xFFFFFFFF),
          ),
        ),
      );
      return LayoutBuilder(
        builder: (context, constraints) => Align(
          alignment: outgoing
              ? AlignmentDirectional.centerEnd
              : AlignmentDirectional.centerStart,
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: constraints.maxWidth.isFinite
                  ? constraints.maxWidth * .84
                  : 420,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: outgoing
                  ? CrossAxisAlignment.end
                  : CrossAxisAlignment.start,
              children: [
                if (senderLabel != null)
                  UiText.small(senderLabel!, color: colors.ink1),
                if (forwardedLabel != null)
                  UiText.small(forwardedLabel!, color: colors.ink1),
                ?quote,
                if (emojiSize != null) ...[
                  DefaultTextStyle.merge(
                    style: TextStyle(fontSize: emojiSize, height: 1.2),
                    textAlign: outgoing ? TextAlign.end : TextAlign.start,
                    child: body,
                  ),
                  if (timestamp.isNotEmpty || status != null) badge,
                ] else
                  Stack(
                    children: [
                      body,
                      if (timestamp.isNotEmpty)
                        PositionedDirectional(bottom: 6, end: 6, child: badge),
                    ],
                  ),
                ?reactions,
              ],
            ),
          ),
        ),
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) => Align(
        alignment: outgoing
            ? AlignmentDirectional.centerEnd
            : AlignmentDirectional.centerStart,
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: constraints.maxWidth.isFinite
                ? constraints.maxWidth * 0.84
                : 420,
          ),
          child: CustomPaint(
            painter: _MessageBubblePainter(
              fill: fill,
              border: status == MessageStatus.failed
                  ? colors.terracotta
                  : outgoing
                  ? const Color(0x00000000)
                  : colors.cream2,
              shadow: !outgoing,
              radius: 19,
              showTail: showTail,
              tailOnRight:
                  outgoing != (Directionality.of(context) == TextDirection.rtl),
            ),
            child: Padding(
              padding: captioned
                  ? const EdgeInsets.all(4)
                  : const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
              child: IntrinsicWidth(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: theme.spacing.sp1,
                  children: [
                    if (senderLabel != null)
                      UiText.small(senderLabel!, color: muted),
                    if (forwardedLabel != null)
                      UiText.small(forwardedLabel!, color: muted),
                    ?quote,
                    if (!inline || captioned) content,
                    if (inline && captioned)
                      Padding(
                        padding: const EdgeInsets.fromLTRB(9, 4, 9, 6),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          spacing: 8,
                          children: [
                            Expanded(
                              // Reserve room for text on narrow portraits without
                              // letting a long caption widen the media bubble.
                              child: SizedBox(
                                width: 80,
                                child: Text(mediaCaption!, style: textStyle),
                              ),
                            ),
                            stamp,
                          ],
                        ),
                      )
                    else if (inline)
                      Wrap(
                        alignment: WrapAlignment.end,
                        crossAxisAlignment: WrapCrossAlignment.end,
                        // Wrap excludes spacing from its intrinsic width.
                        runSpacing: 4,
                        children: [
                          content,
                          Padding(
                            padding: const EdgeInsetsDirectional.only(start: 8),
                            child: stamp,
                          ),
                        ],
                      )
                    else ...[
                      if (mediaCaption case final caption?
                          when caption.isNotEmpty)
                        Text(caption, style: textStyle),
                      ?reactions,
                      Align(
                        alignment: AlignmentDirectional.centerEnd,
                        child: stamp,
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

final class _MessageTimestamp extends StatelessWidget {
  const _MessageTimestamp({
    required this.timestamp,
    this.status,
    this.statusLabel,
    required this.color,
    required this.iconColor,
  });
  final String timestamp;
  final MessageStatus? status;
  final String? statusLabel;
  final Color color;
  final Color iconColor;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: AlignmentDirectional.centerEnd,
      widthFactor: 1,
      heightFactor: 1,
      child: Semantics(
        liveRegion: status == MessageStatus.failed,
        label: statusLabel,
        child: Wrap(
          alignment: WrapAlignment.end,

          children: [
            if (timestamp.isNotEmpty)
              Text(
                timestamp,
                style: TextStyle(fontSize: 12, height: 1, color: color),
              ),
            if (status case final receipt?)
              Padding(
                padding: const EdgeInsetsDirectional.only(start: 3),
                child: ExcludeSemantics(
                  child: SizedBox(
                    width: receipt == MessageStatus.read ? 18 : 12,
                    height: 12,
                    child: Stack(
                      children: [
                        UiIcon(
                          kind: switch (receipt) {
                            MessageStatus.pending => UiIconKind.clock,
                            MessageStatus.failed => UiIconKind.alert,
                            _ => UiIconKind.check,
                          },
                          size: 12,
                          color: iconColor,
                        ),
                        if (receipt == MessageStatus.read)
                          PositionedDirectional(
                            start: 5,
                            child: UiIcon(
                              kind: UiIconKind.check,
                              size: 12,
                              color: iconColor,
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// The body and tail share one path, fill and outline. This also avoids
/// compositing translucent outgoing colors twice where the tail meets the body.
class _MessageBubblePainter extends CustomPainter {
  const _MessageBubblePainter({
    required this.fill,
    required this.shadow,
    required this.border,
    required this.radius,
    required this.showTail,
    required this.tailOnRight,
  });
  final Color fill;
  final bool shadow;
  final Color border;
  final double radius;
  final bool showTail;
  final bool tailOnRight;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final r = radius.clamp(0.0, (w < h ? w : h) / 2);
    final path = Path();
    if (!showTail) {
      path.addRRect(
        RRect.fromRectAndRadius(Offset.zero & size, Radius.circular(r)),
      );
    } else {
      path.moveTo(r, 0);
      path.lineTo(w - r, 0);
      path.quadraticBezierTo(w, 0, w, r);
      path.lineTo(w, h - 16);
      path.quadraticBezierTo(w, h - 6, w + 7, h);
      path.quadraticBezierTo(w + 1, h, w - 4, h - 3);
      path.quadraticBezierTo(w - 7, h, w - 12, h);
      path.lineTo(r, h);
      path.quadraticBezierTo(0, h, 0, h - r);
      path.lineTo(0, r);
      path.quadraticBezierTo(0, 0, r, 0);
      path.close();
    }
    canvas.save();
    if (showTail && !tailOnRight) {
      canvas.translate(w, 0);
      canvas.scale(-1, 1);
    }
    if (shadow) canvas.drawShadow(path, const Color(0x442F2014), 2, false);
    canvas.drawPath(path, Paint()..color = fill);
    canvas.drawPath(
      path,
      Paint()
        ..color = border
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1,
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(_MessageBubblePainter oldDelegate) =>
      shadow != oldDelegate.shadow ||
      fill != oldDelegate.fill ||
      border != oldDelegate.border ||
      radius != oldDelegate.radius ||
      showTail != oldDelegate.showTail ||
      tailOnRight != oldDelegate.tailOnRight;
}
