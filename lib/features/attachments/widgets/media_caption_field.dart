import 'package:material_ui/material_ui.dart';
import 'package:tsuishin/app/widgets/messaging/emoji_picker.dart';
import 'package:tsuishin/l10n/app_localizations.dart';
import 'package:ui_kit/ui_kit.dart';

final class MediaCaptionField extends StatefulWidget {
  const MediaCaptionField({
    super.key,
    required this.controller,
    required this.placeholder,
    required this.onSend,
  });
  final TextEditingController controller;
  final String placeholder;
  final VoidCallback onSend;
  @override
  State<MediaCaptionField> createState() => _MediaCaptionFieldState();
}

class _MediaCaptionFieldState extends State<MediaCaptionField> {
  final _focus = FocusNode();
  bool _emoji = false;
  TextSelection? _selection;
  @override
  void dispose() {
    _focus.dispose();
    super.dispose();
  }

  void _toggle() {
    if (_emoji) {
      _focus.requestFocus();
    } else {
      _selection = widget.controller.selection;
      _focus.unfocus();
    }
    setState(() => _emoji = !_emoji);
  }

  void _insert(String char) {
    _selection = editEmoji(widget.controller, _selection, char);
  }

  @override
  Widget build(BuildContext context) {
    final theme = UiTheme.of(context);
    final strings = AppLocalizations.of(context)!;
    final content = Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          spacing: 10,
          children: [
            Expanded(
              child: TextField(
                controller: widget.controller,
                focusNode: _focus,
                onTap: _emoji ? _toggle : null,
                minLines: 1,
                maxLines: 3,
                decoration:
                    uiRoundedInputDecoration(
                      theme,
                      hintText: widget.placeholder,
                    ).copyWith(
                      isDense: true,
                      suffixIcon: IconButton(
                        tooltip: _emoji
                            ? strings.showKeyboard
                            : strings.moreEmojis,
                        onPressed: _toggle,
                        icon: Icon(
                          _emoji
                              ? Icons.keyboard_outlined
                              : Icons.sentiment_satisfied_alt_outlined,
                          color: theme.colors.ink2,
                        ),
                      ),
                    ),
              ),
            ),
            UiIconButton(
              icon: UiIconKind.send,
              active: true,
              size: 44,
              tooltip: strings.sendMessage,
              onPressed: widget.onSend,
            ),
          ],
        ),
        if (_emoji)
          SizedBox(
            height:
                (MediaQuery.sizeOf(context).height -
                    MediaQuery.viewInsetsOf(context).bottom) *
                .36,
            child: EmojiPicker(
              searchLabel: strings.searchEmojis,
              onSelected: _insert,
              onDelete: () => _insert(''),
            ),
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
