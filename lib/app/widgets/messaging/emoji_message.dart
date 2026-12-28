import 'package:emojis/emoji.dart';

// Match whole graphemes so joined families, flags and skin tones count once.
final _emojiBases = Emoji.all().map((emoji) => emoji.char.runes.first).toSet();
final _keycapBase = RegExp(r'^[0-9#*]');

double? emojiMessageSize(Iterable<String> graphemes) {
  var count = 0;
  for (final glyph in graphemes) {
    if (glyph.trim().isEmpty) continue;
    if (!_emojiBases.contains(glyph.runes.first) ||
        (_keycapBase.hasMatch(glyph) && !glyph.endsWith('\u20E3')) ||
        glyph.contains('\uFE0E') ||
        glyph == '©' ||
        glyph == '®' ||
        glyph == '™') {
      return null;
    }
    count++;
  }
  return switch (count) {
    0 => null,
    1 => 76,
    2 => 56,
    3 => 46,
    <= 6 => 36,
    _ => 28,
  };
}
