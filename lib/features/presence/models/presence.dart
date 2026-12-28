import 'package:dart_mappable/dart_mappable.dart';
part 'presence.mapper.dart';

@MappableEnum()
enum PresenceVisibility { hidden, contacts }

@MappableEnum()
enum PresenceKind { unavailable, hidden, online, lastSeen }

@MappableClass()
final class PresenceSnapshot with PresenceSnapshotMappable {
  const PresenceSnapshot(this.kind, {this.lastSeen, this.observedAt});
  final PresenceKind kind;
  final DateTime? lastSeen;
  final DateTime? observedAt;
}
