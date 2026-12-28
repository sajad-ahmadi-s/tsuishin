enum LastSeenUnit { now, minutes, hours, days, weeks, months, years }

({LastSeenUnit unit, int count}) lastSeenAge(DateTime lastSeen, DateTime now) {
  final seconds = now.difference(lastSeen).inSeconds;
  if (seconds < 60) return (unit: LastSeenUnit.now, count: 0);
  if (seconds < 3600) {
    return (unit: LastSeenUnit.minutes, count: seconds ~/ 60);
  }
  if (seconds < 86400) {
    return (unit: LastSeenUnit.hours, count: seconds ~/ 3600);
  }
  final days = seconds ~/ 86400;
  if (days < 7) return (unit: LastSeenUnit.days, count: days);
  if (days < 30) return (unit: LastSeenUnit.weeks, count: days ~/ 7);
  if (days < 365) return (unit: LastSeenUnit.months, count: days ~/ 30);
  return (unit: LastSeenUnit.years, count: days ~/ 365);
}
