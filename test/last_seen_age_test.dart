import 'package:flutter_test/flutter_test.dart';
import 'package:tsuishin/features/presence/logic/last_seen_age.dart';
import 'package:tsuishin/features/presence/widgets/last_seen_label.dart';
import 'package:tsuishin/l10n/app_localizations_en.dart';

void main() {
  test(
    'last seen uses compact, pluralized age and clamps future timestamps',
    () {
      final now = DateTime.utc(2026, 12, 20);
      final strings = AppLocalizationsEn();
      for (final (age, expected) in <(Duration, String)>[
        (const Duration(seconds: -5), 'Last seen just now'),
        (const Duration(seconds: 59), 'Last seen just now'),
        (const Duration(minutes: 1), 'Last seen 1 minute ago'),
        (const Duration(minutes: 12), 'Last seen 12 minutes ago'),
        (const Duration(hours: 1), 'Last seen 1 hour ago'),
        (const Duration(days: 2), 'Last seen 2 days ago'),
        (const Duration(days: 14), 'Last seen 2 weeks ago'),
        (const Duration(days: 60), 'Last seen 2 months ago'),
        (const Duration(days: 730), 'Last seen 2 years ago'),
      ]) {
        expect(lastSeenLabel(strings, now.subtract(age), now), expected);
      }
      expect(lastSeenAge(now, now).unit, LastSeenUnit.now);
    },
  );
}
