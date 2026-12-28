import 'package:tsuishin/features/presence/logic/last_seen_age.dart';
import 'package:tsuishin/l10n/app_localizations.dart';

String lastSeenLabel(
  AppLocalizations strings,
  DateTime lastSeen,
  DateTime now,
) {
  final age = lastSeenAge(lastSeen, now);
  return switch (age.unit) {
    LastSeenUnit.now => strings.presenceLastSeenNow,
    LastSeenUnit.minutes => strings.presenceLastSeenMinutes(age.count),
    LastSeenUnit.hours => strings.presenceLastSeenHours(age.count),
    LastSeenUnit.days => strings.presenceLastSeenDays(age.count),
    LastSeenUnit.weeks => strings.presenceLastSeenWeeks(age.count),
    LastSeenUnit.months => strings.presenceLastSeenMonths(age.count),
    LastSeenUnit.years => strings.presenceLastSeenYears(age.count),
  };
}
