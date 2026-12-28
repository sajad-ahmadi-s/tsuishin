import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:tsuishin/features/presence/cubit/presence_cubit.dart';
import 'package:tsuishin/features/presence/data/presence_repository.dart';
import 'package:tsuishin/features/presence/logic/presence_age.dart';
import 'package:tsuishin/features/presence/models/presence.dart';

class PresenceFixture implements PresenceRepository {
  PresenceVisibility saved = PresenceVisibility.hidden;
  final updates = <bool>[];
  final requests = <String, Completer<PresenceSnapshot>>{};
  bool fail = false;
  @override
  Future<PresenceVisibility> visibility() async {
    if (fail) throw Exception('offline');
    return saved;
  }

  @override
  Future<void> setVisibility(PresenceVisibility value) async {
    if (fail) throw Exception('offline');
    saved = value;
  }

  @override
  Future<void> updateSession(
    String sessionId,
    bool active,
    int revision,
  ) async {
    if (fail) throw Exception('offline');
    updates.add(active);
  }

  @override
  Future<PresenceSnapshot> peer(String id) async {
    if (fail) throw Exception('offline');
    return requests[id]?.future ??
        PresenceSnapshot(
          PresenceKind.hidden,
          observedAt: DateTime.now().toUtc(),
        );
  }
}

void main() {
  test('stale or clock-skewed observations become unavailable', () {
    final now = DateTime.utc(2026);
    expect(
      currentPresence(
        PresenceSnapshot(PresenceKind.online, observedAt: now),
        now,
      ).kind,
      PresenceKind.online,
    );
    expect(
      currentPresence(
        PresenceSnapshot(
          PresenceKind.online,
          observedAt: now.subtract(const Duration(seconds: 76)),
        ),
        now,
      ).kind,
      PresenceKind.unavailable,
    );
    expect(
      currentPresence(
        PresenceSnapshot(
          PresenceKind.online,
          observedAt: now.add(const Duration(seconds: 1)),
        ),
        now,
      ).kind,
      PresenceKind.unavailable,
    );
  });
  test(
    'privacy defaults hidden, opt-in heartbeats and background stop',
    () async {
      final repository = PresenceFixture();
      final cubit = PresenceCubit(repository, 'session');
      addTearDown(cubit.close);
      await cubit.start();
      await cubit.setActive(true);
      expect(repository.updates, isEmpty);
      await cubit.setVisibility(PresenceVisibility.contacts);
      expect(repository.updates, [true]);
      await cubit.setActive(false);
      expect(repository.updates, [true, false]);
      expect(cubit.state.snapshot.kind, PresenceKind.unavailable);
      await cubit.setVisibility(PresenceVisibility.hidden);
      expect(repository.saved, PresenceVisibility.hidden);
    },
  );
  test(
    'late response cannot leak the previous conversation or survive background',
    () async {
      final repository = PresenceFixture();
      final cubit = PresenceCubit(repository, 'session');
      addTearDown(cubit.close);
      await cubit.start();
      await cubit.setActive(true);
      final stale = Completer<PresenceSnapshot>();
      repository.requests['old'] = stale;
      final pending = cubit.watchThread('old');
      await cubit.watchThread('new');
      stale.complete(
        PresenceSnapshot(
          PresenceKind.online,
          observedAt: DateTime.now().toUtc(),
        ),
      );
      await pending;
      expect(cubit.state.snapshot.kind, PresenceKind.hidden);
      await cubit.setActive(false);
      expect(cubit.state.snapshot.kind, PresenceKind.unavailable);
    },
  );
  test(
    'failed privacy change preserves previous choice and reports error',
    () async {
      final repository = PresenceFixture();
      final cubit = PresenceCubit(repository, 'session');
      addTearDown(cubit.close);
      await cubit.start();
      repository.fail = true;
      await cubit.setVisibility(PresenceVisibility.contacts);
      expect(cubit.state.visibility, PresenceVisibility.hidden);
      expect(cubit.state.status, PresenceStatus.error);
    },
  );
}
