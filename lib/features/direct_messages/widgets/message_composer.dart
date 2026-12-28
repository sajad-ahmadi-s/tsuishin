import 'package:tsuishin/app/widgets/messaging/emoji_picker.dart';
import 'package:tsuishin/l10n/app_localizations.dart';
import 'package:ui_kit/ui_kit.dart';
import 'package:material_ui/material_ui.dart' show TextField, Icons, IconButton;
import 'package:flutter/widgets.dart';

final class MessageComposer extends StatefulWidget {
  const MessageComposer({
    super.key,
    required this.controller,
    required this.messageLabel,
    required this.sendLabel,
    required this.onSend,
    this.onSchedule,
    this.enabled = true,
    this.sending = false,
    this.showSend = false,
    this.failureLabel,
    this.retryLabel,
    this.onRetry,
    this.reply,
    this.cancelReplyLabel,
    this.onCancelReply,
    this.focusNode,
    this.attachLabel,
    this.onAttach,
    this.onRecord,
    this.recordLabel,
  }) : assert(onRetry == null || (failureLabel != null && retryLabel != null));

  final TextEditingController controller;
  final String messageLabel;
  final String sendLabel;
  final VoidCallback? onSend;
  final VoidCallback? onSchedule;
  final bool enabled;
  final bool sending;
  final bool showSend;
  final String? failureLabel;
  final String? retryLabel;
  final VoidCallback? onRetry;
  final Widget? reply;
  final String? cancelReplyLabel;
  final VoidCallback? onCancelReply;
  final FocusNode? focusNode;
  final String? attachLabel;
  final VoidCallback? onAttach;
  final VoidCallback? onRecord;
  final String? recordLabel;

  @override
  State<MessageComposer> createState() => _MessageComposerState();
}

class _MessageComposerState extends State<MessageComposer> {
  bool _emoji = false;
  bool _searchFocused = false;
  TextSelection? _selection;
  late final FocusNode _localFocus = FocusNode();
  FocusNode get _focus => widget.focusNode ?? _localFocus;

  void _keyboard() {
    setState(() => _emoji = false);
    _focus.requestFocus();
  }

  void _toggle() {
    if (_emoji) return _keyboard();
    _selection = widget.controller.selection;
    _focus.unfocus();
    setState(() => _emoji = true);
  }

  void _insert(String emoji) {
    if (!widget.enabled || widget.sending) return;
    _selection = editEmoji(widget.controller, _selection, emoji);
  }

  @override
  void dispose() {
    _localFocus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = UiTheme.of(context);
    final strings = AppLocalizations.of(context);
    final enabled = widget.enabled;
    final sending = widget.sending;
    final controller = widget.controller;
    final showSend = widget.showSend;
    final onRecord = widget.onRecord;
    final onSend = widget.onSend;
    final onAttach = widget.onAttach;
    final onRetry = widget.onRetry;
    final reply = widget.reply;
    final failureLabel = widget.failureLabel;

    final spacing = theme.spacing;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final content = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _ComposerPanel(
          child: reply == null
              ? null
              : DecoratedBox(
                  decoration: BoxDecoration(
                    color: theme.colors.cream0,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(child: reply),
                      UiIconButton.plain(
                        icon: UiIconKind.x,
                        iconSize: 20,
                        foregroundColor: theme.colors.primary,
                        tooltip: widget.cancelReplyLabel,
                        onPressed: widget.onCancelReply,
                      ),
                    ],
                  ),
                ),
        ),
        _ComposerPanel(
          child: failureLabel == null
              ? null
              : UiInlineMessage(
                  title: failureLabel,
                  tone: UiFeedbackTone.danger,
                  child: onRetry == null
                      ? null
                      : Align(
                          alignment: AlignmentDirectional.centerStart,
                          child: UiAction.quiet(
                            label: widget.retryLabel!,
                            onPressed: enabled && !sending ? onRetry : null,
                          ),
                        ),
                ),
        ),
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            if (onAttach != null) ...[
              UiIconButton.plain(
                icon: UiIconKind.plusCircle,
                iconSize: 29,
                foregroundColor: theme.colors.primary,
                tooltip: widget.attachLabel,
                size: 44,
                onPressed: enabled && !sending
                    ? () {
                        if (_emoji) setState(() => _emoji = false);
                        onAttach();
                      }
                    : null,
              ),
              SizedBox(width: spacing.sp2),
            ],
            Expanded(
              child: TextField(
                decoration:
                    uiRoundedInputDecoration(
                      theme,
                      hintText: widget.messageLabel,
                    ).copyWith(
                      fillColor: theme.colors.cream1,
                      isDense: true,
                      contentPadding: const EdgeInsetsDirectional.fromSTEB(
                        15,
                        8,
                        4,
                        8,
                      ),
                      suffixIconConstraints: const BoxConstraints.tightFor(
                        width: 44,
                        height: 44,
                      ),
                      suffixIcon: strings == null
                          ? null
                          : IconButton(
                              tooltip: _emoji
                                  ? strings.showKeyboard
                                  : strings.moreEmojis,
                              onPressed: enabled && !sending ? _toggle : null,
                              icon: Icon(
                                _emoji
                                    ? Icons.keyboard_outlined
                                    : Icons.sentiment_satisfied_alt_outlined,
                                size: 24,
                                color: theme.colors.ink2,
                              ),
                            ),
                    ),
                style: TextStyle(
                  fontSize: 17,
                  height: 22 / 17,
                  color: theme.colors.ink0,
                ),
                onTap: _emoji ? _keyboard : null,
                controller: controller,
                focusNode: _focus,
                keyboardType: TextInputType.multiline,
                minLines: 1,
                maxLines: 5,
                enabled: enabled && !sending,
              ),
            ),
            SizedBox(width: spacing.sp2),
            ValueListenableBuilder<TextEditingValue>(
              valueListenable: controller,
              child: UiIconButton(
                icon: UiIconKind.send,
                tooltip: widget.sendLabel,
                onLongPress: enabled && !sending ? widget.onSchedule : null,
                size: 44,
                active: enabled && (onSend != null || sending),
                isLoading: sending,
                onPressed: enabled ? onSend : null,
              ),
              builder: (context, draft, button) {
                final visible =
                    sending || showSend || draft.text.trim().isNotEmpty;
                return Stack(
                  alignment: Alignment.center,
                  children: [
                    if (onRecord != null)
                      IgnorePointer(
                        ignoring: visible,
                        child: ExcludeSemantics(
                          excluding: visible,
                          child: AnimatedScale(
                            scale: visible ? 0 : 1,
                            duration: reduceMotion
                                ? Duration.zero
                                : theme.motion.fast * 2,
                            curve: Curves.easeInOut,
                            child: UiIconButton(
                              icon: UiIconKind.mic,
                              tooltip: widget.recordLabel,
                              active: true,
                              size: 44,
                              onPressed: enabled && !visible ? onRecord : null,
                            ),
                          ),
                        ),
                      ),
                    IgnorePointer(
                      ignoring: !visible,
                      child: ExcludeSemantics(
                        excluding: !visible,
                        child: TextFieldTapRegion(
                          child: AnimatedScale(
                            scale: visible ? 1 : 0,
                            duration: reduceMotion
                                ? Duration.zero
                                : theme.motion.fast * 2,
                            curve: Curves.easeInOut,
                            child: button,
                          ),
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ],
        ),
        // During a keyboard swap only the taller surface reserves space.
        // Searching the emoji catalogue needs both surfaces at once.
        Stack(
          alignment: Alignment.topCenter,
          children: [
            SizedBox(height: MediaQuery.viewInsetsOf(context).bottom),
            Padding(
              padding: EdgeInsets.only(
                bottom: _emoji && _searchFocused
                    ? MediaQuery.viewInsetsOf(context).bottom
                    : 0,
              ),
              child: _ComposerPanel(
                belowField: true,
                child: !_emoji || strings == null || !enabled
                    ? null
                    : SizedBox(
                        height:
                            (MediaQuery.sizeOf(context).height -
                                    (_searchFocused
                                        ? MediaQuery.viewInsetsOf(context)
                                              .bottom
                                        : 0))
                                .clamp(350, 780) *
                            .39,
                        child: Focus(
                          canRequestFocus: false,
                          onFocusChange: (focused) {
                            if (mounted) {
                              setState(() => _searchFocused = focused);
                            }
                          },
                          child: EmojiPicker(
                            searchLabel: strings.searchEmojis,
                            onSelected: _insert,
                            onDelete: () => _insert(''),
                          ),
                        ),
                      ),
              ),
            ),
          ],
        ),
      ],
    );
    return TapRegion(
      behavior: HitTestBehavior.opaque,
      onTapOutside: _emoji ? (_) => setState(() => _emoji = false) : null,
      child: content,
    );
  }
}

class _ComposerPanel extends StatelessWidget {
  const _ComposerPanel({required this.child, this.belowField = false});

  final Widget? child;
  final bool belowField;

  @override
  Widget build(BuildContext context) {
    final theme = UiTheme.of(context);
    final gap = theme.spacing.sp2;
    final panel = child == null
        ? const SizedBox.shrink()
        : Padding(
            padding: belowField
                ? EdgeInsets.only(top: gap)
                : EdgeInsets.only(bottom: gap),
            child: child,
          );
    if (MediaQuery.disableAnimationsOf(context)) return panel;
    return AnimatedSwitcher(
      duration: theme.motion.fast * 2,
      switchInCurve: Curves.easeOutCubic,
      switchOutCurve: Curves.easeInCubic,
      transitionBuilder: _transition,
      layoutBuilder: _layout,
      child: panel,
    );
  }

  static Widget _transition(Widget child, Animation<double> animation) =>
      SizeTransition(
        sizeFactor: animation,
        child: FadeTransition(opacity: animation, child: child),
      );

  static Widget _layout(Widget? current, List<Widget> outgoing) => Stack(
    fit: StackFit.passthrough,
    children: [
      for (final panel in [...outgoing, ?current])
        ExcludeFocus(
          key: panel.key,
          excluding: panel != current,
          child: IgnorePointer(ignoring: panel != current, child: panel),
        ),
    ],
  );
}
