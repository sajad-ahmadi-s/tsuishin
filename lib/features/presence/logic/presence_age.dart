import 'package:tsuishin/features/presence/models/presence.dart';

PresenceSnapshot currentPresence(PresenceSnapshot value, DateTime now) {
  final observed = value.observedAt;
  if (observed == null ||
      now.difference(observed).isNegative ||
      now.difference(observed) > const Duration(seconds: 75)) {
    return const PresenceSnapshot(PresenceKind.unavailable);
  }
  return value;
}
