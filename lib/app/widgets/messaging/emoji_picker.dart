import 'package:emojis/emoji.dart';
import 'package:material_ui/material_ui.dart' show Icons;
import 'package:flutter/widgets.dart';
import 'package:tsuishin/l10n/app_localizations.dart';
import 'package:ui_kit/ui_kit.dart';

/// An empty replacement deletes the selection or the preceding grapheme.
TextSelection editEmoji(
  TextEditingController controller,
  TextSelection? selection,
  String replacement,
) {
  final text = controller.text;
  final valid =
      selection != null && selection.isValid && selection.end <= text.length;
  final end = valid ? selection.end : text.length;
  var start = valid ? selection.start : end;
  if (replacement.isEmpty && start == end && start > 0) {
    start -= text.substring(0, start).characters.last.length;
  }
  final next = TextSelection.collapsed(offset: start + replacement.length);
  controller.value = TextEditingValue(
    text: text.replaceRange(start, end, replacement),
    selection: next,
  );
  return next;
}

class EmojiPicker extends StatefulWidget {
  const EmojiPicker({
    super.key,
    required this.onSelected,
    required this.searchLabel,
    this.onDelete,
  });
  final ValueChanged<String> onSelected;
  final String searchLabel;
  final VoidCallback? onDelete;
  @override
  State<EmojiPicker> createState() => _EmojiPickerState();
}

class _EmojiPickerState extends State<EmojiPicker> {
  final _query = TextEditingController();
  static final _catalog = Emoji.all();
  static final _favorites = '😀 😄 😂 🤣 😊 😇 😍 😘 😁 😅 🥹 😋 😎 😜 🤗 😴 😭 😱 😮 😕 😡 🥺 😏 😝 👍 👌 ✌️ 👋 🙏 💙 ❤️ 💕 🔥 ✨ 🌈 ☕ 🍵 🍜 🍣 🌸 🗼 🏯 ⛰️ 🗻 🍁 🍃 ☂️'
      .split(' ');
  final _recent = <String>[];
  int _category = 0;
  static const _groups = [
    <EmojiGroup>{},
    {EmojiGroup.smileysEmotion, EmojiGroup.peopleBody, EmojiGroup.component},
    {EmojiGroup.animalsNature},
    {EmojiGroup.foodDrink},
    {EmojiGroup.activities},
    {EmojiGroup.travelPlaces},
    {EmojiGroup.objects},
    {EmojiGroup.symbols, EmojiGroup.flags},
  ];
  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = UiTheme.of(context).colors;
    final strings = AppLocalizations.of(context);
    return Column(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(22),
          child: UiSearchField(
            controller: _query,
            placeholder: widget.searchLabel,
            variant: UiSearchFieldVariant.compact,
          ),
        ),
        const SizedBox(height: 4),
        Expanded(
          child: ValueListenableBuilder<TextEditingValue>(
            valueListenable: _query,
            builder: (context, value, _) {
              final query = value.text.trim().toLowerCase();
              final popular =
                  widget.onDelete != null && _category == 0 && query.isEmpty;
              final rows = popular
                  ? <String>{..._recent, ..._favorites}.toList()
                  : _catalog
                        .where(
                          (e) => query.isNotEmpty
                              ? e.char == query ||
                                    e.name.toLowerCase().contains(query) ||
                                    e.keywords.any(
                                      (word) => word.contains(query),
                                    )
                              : _category == 0 ||
                                    _groups[_category].contains(e.emojiGroup),
                        )
                        .map((e) => e.char)
                        .toList();
              return GridView.builder(
                key: ValueKey((_category, query)),
                padding: EdgeInsets.zero,
                gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                  maxCrossAxisExtent: 52,
                  mainAxisExtent: 36,
                ),
                itemCount: rows.length,
                itemBuilder: (context, index) => UiPressable(
                  onTap: () {
                    final glyph = rows[index];
                    _recent.remove(glyph);
                    _recent.insert(0, glyph);
                    widget.onSelected(glyph);
                  },
                  child: Center(
                    child: Text(
                      rows[index],
                      style: TextStyle(fontSize: 25, color: colors.ink0),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
        if (widget.onDelete != null && strings != null)
          Row(
            children: [
              for (final (index, (icon, label)) in [
                (Icons.history, strings.emojiRecent),
                (Icons.sentiment_satisfied_alt_outlined, strings.emojiFaces),
                (Icons.pets_outlined, strings.emojiAnimals),
                (Icons.lunch_dining_outlined, strings.emojiFood),
                (Icons.sports_soccer, strings.emojiActivities),
                (Icons.directions_car_outlined, strings.emojiTravel),
                (Icons.lightbulb_outline, strings.emojiObjects),
                (Icons.tag, strings.emojiSymbols),
                (Icons.backspace_outlined, strings.emojiDelete),
              ].indexed)
                Expanded(
                  child: Semantics(
                    selected: _category == index,
                    child: UiPressable(
                      semanticLabel: label,
                      onTap: index == _groups.length
                          ? widget.onDelete
                          : () {
                              _query.clear();
                              setState(() => _category = index);
                            },
                      child: SizedBox(
                        height: 40,
                        child: Center(
                          child: Container(
                            padding: const EdgeInsets.all(6),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: _category == index
                                  ? colors.primary.withValues(alpha: .12)
                                  : null,
                            ),
                            child: Icon(
                              icon,
                              size: 20,
                              color: _category == index
                                  ? colors.primary
                                  : colors.ink1,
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
