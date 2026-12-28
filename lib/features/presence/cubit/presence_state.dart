part of 'presence_cubit.dart';

enum PresenceStatus { initial, loading, success, error }

@MappableClass()
final class PresenceState with PresenceStateMappable {
  const PresenceState({
    this.status = PresenceStatus.initial,
    this.visibility = PresenceVisibility.hidden,
    this.snapshot = const PresenceSnapshot(PresenceKind.unavailable),
    this.failedVisibility,
  });
  final PresenceStatus status;
  final PresenceVisibility visibility;
  final PresenceSnapshot snapshot;
  final PresenceVisibility? failedVisibility;
}
