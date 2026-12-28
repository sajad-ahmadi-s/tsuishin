import 'package:dart_mappable/dart_mappable.dart';

part 'app_accent.mapper.dart';

@MappableEnum()
enum AppAccent {
  themeDefault(null),
  blue(0xFF356FC7),
  teal(0xFF167F83),
  green(0xFF388454),
  amber(0xFFA86B17),
  coral(0xFFC95D46),
  rose(0xFFBB4774),
  violet(0xFF8052C5);

  const AppAccent(this.argb);
  final int? argb;

  static AppAccent restore(String? value) =>
      values.where((accent) => accent.name == value).firstOrNull ??
      themeDefault;
}
