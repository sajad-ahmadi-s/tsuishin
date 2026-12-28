import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:tsuishin/features/presence/models/presence.dart';

abstract interface class PresenceRepository {
  Future<PresenceVisibility> visibility();
  Future<void> setVisibility(PresenceVisibility value);
  Future<void> updateSession(String sessionId, bool active, int revision);
  Future<PresenceSnapshot> peer(String conversationId);
}

typedef PresenceRepositoryFactory = PresenceRepository Function(
  String accountId,
);

final class SupabasePresenceRepository implements PresenceRepository {
  SupabasePresenceRepository(this._client);
  final SupabaseClient _client;
  @override
  Future<PresenceVisibility> visibility() async =>
      await _client.rpc<bool>('own_presence_visibility')
      ? PresenceVisibility.contacts
      : PresenceVisibility.hidden;
  @override
  Future<void> setVisibility(PresenceVisibility value) async {
    await _client.rpc<bool>(
      'set_presence_visibility',
      params: {'enabled': value == PresenceVisibility.contacts},
    );
  }

  @override
  Future<void> updateSession(
    String sessionId,
    bool active,
    int revision,
  ) async {
    await _client.rpc<void>(
      'update_presence_session',
      params: {
        'device_session': sessionId,
        'is_active': active,
        'session_revision': revision,
      },
    );
  }

  @override
  Future<PresenceSnapshot> peer(String conversationId) async {
    final row = await _client
        .rpc('direct_presence', params: {'thread_id': conversationId})
        .single();
    final now = DateTime.now().toUtc();
    if (!(row['visible'] as bool)) {
      return PresenceSnapshot(PresenceKind.hidden, observedAt: now);
    }
    final last = row['last_seen'] as String?;
    return PresenceSnapshot(
      row['online'] as bool
          ? PresenceKind.online
          : last == null
          ? PresenceKind.unavailable
          : PresenceKind.lastSeen,
      lastSeen: last == null ? null : DateTime.parse(last),
      observedAt: now,
    );
  }
}

final class DemoPresenceRepository implements PresenceRepository {
  PresenceVisibility _visibility = PresenceVisibility.hidden;
  @override
  Future<PresenceVisibility> visibility() async => _visibility;
  @override
  Future<void> setVisibility(PresenceVisibility value) async {
    _visibility = value;
  }

  @override
  Future<void> updateSession(
    String sessionId,
    bool active,
    int revision,
  ) async {}
  @override
  Future<PresenceSnapshot> peer(String conversationId) async =>
      PresenceSnapshot(PresenceKind.hidden, observedAt: DateTime.now().toUtc());
}
