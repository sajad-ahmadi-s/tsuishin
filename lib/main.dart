import 'package:tsuishin/features/direct_messages/data/device_push.dart';
import 'package:tsuishin/features/presence/data/presence_repository.dart';
import 'package:http/http.dart' as http;
import 'package:tsuishin/features/attachments/data/attachment_picker.dart';
import 'package:tsuishin/features/attachments/data/attachment_repository.dart';
import 'package:tsuishin/features/profile/data/profile_repository.dart';
import 'package:tsuishin/core/storage/chat_database.dart';
import 'package:tsuishin/core/storage/avatar_cache.dart';
import 'package:tsuishin/core/storage/local_account_cache.dart';
import 'package:tsuishin/core/storage/local_account_database.dart';

import 'dart:async';

import 'package:tsuishin/features/profile/data/cached_profile_repository.dart';
import 'package:tsuishin/features/direct_messages/data/cached_direct_message_repository.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:tsuishin/app/config/app_config.dart';
import 'package:tsuishin/app/tsuishin_app.dart';
import 'package:tsuishin/features/authentication/data/authentication_repository.dart';
import 'package:tsuishin/features/authentication/data/demo_authentication_repository.dart';
import 'package:tsuishin/features/direct_messages/data/demo_direct_message_repository.dart';
import 'package:tsuishin/features/direct_messages/data/supabase_direct_message_repository.dart';
import 'package:tsuishin/features/settings/cubit/appearance_cubit.dart';
import 'package:tsuishin/features/settings/data/appearance_repository.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final appearance = AppearanceCubit(const AppearanceRepository());
  await appearance.restore();
  if (!kReleaseMode && const bool.fromEnvironment('TSUISHIN_DEMO')) {
    final profiles = <String, DemoProfileRepository>{};
    final presence = <String, DemoPresenceRepository>{};
    runApp(
      TsuishinApp(
        appearance: appearance,
        presence: (id) => presence.putIfAbsent(id, DemoPresenceRepository.new),
        repository: DemoAuthenticationRepository(),
        directMessages: DemoDirectMessageRepository.new,
        profiles: (id) =>
            profiles.putIfAbsent(id, () => DemoProfileRepository(id)),
      ),
    );
    return;
  }
  final config = AppConfig.fromEnvironment();
  if (config == null) {
    runApp(TsuishinApp(appearance: appearance));
    return;
  }
  runApp(TsuishinApp(starting: true, appearance: appearance));
  await _start(config, appearance);
}

Future<void> _start(AppConfig config, AppearanceCubit appearance) async {
  try {
    final supabase = await _initializeSupabase(config);
    final localCache = LocalAccountCache(
      (accountId) =>
          LocalAccountDatabase('${config.supabaseUrl.host}_$accountId'),
    );
    var cacheAccount = supabase.client.auth.currentSession?.user.id;
    supabase.client.auth.onAuthStateChange.listen(
      (event) {
        final next = event.session?.user.id;
        if (next == cacheAccount) return;
        final previous = cacheAccount;
        cacheAccount = next;
        if (previous != null) unawaited(localCache.closeAccount(previous));
        if (next != null) localCache.openAccount(next);
      },
      onError: (Object error, StackTrace stack) {
        FlutterError.reportError(
          FlutterErrorDetails(exception: error, stack: stack),
        );
      },
    );
    final attachments = SupabaseAttachmentRepository(
      supabase.client,
      AttachmentPicker(),
      http.Client(),
      localCache: localCache,
    );
    runApp(
      TsuishinApp(
        appearance: appearance,
        repository: SupabaseAuthenticationRepository(supabase.client),
        attachments: attachments,
        avatarCache: (accountId) => AvatarCache(
          AvatarDatabase('${config.supabaseUrl.host}_$accountId'),
          http.Client(),
        ),
        presence: (_) => SupabasePresenceRepository(supabase.client),
        profiles: (id) {
          final remote = SupabaseProfileRepository(supabase.client, id);
          return CachedProfileRepository(remote, remote, localCache, id);
        },
        directMessages: (accountId) {
          final source = SupabaseDirectMessageRepository(
            supabase.client,
            attachments: attachments,
          );
          return CachedDirectMessageRepository(
            source,
            ChatDatabase('${config.supabaseUrl.host}_$accountId'),
            localCache: localCache,
            accountId: accountId,
            push:
                defaultTargetPlatform == TargetPlatform.android &&
                    const bool.fromEnvironment(
                      'TSUISHIN_FCM',
                      defaultValue: true,
                    )
                ? DevicePush(accountId, source)
                : null,
          );
        },
      ),
    );
  } on Exception {
    runApp(
      TsuishinApp(
        appearance: appearance,
        retryStartup: () {
          runApp(TsuishinApp(starting: true, appearance: appearance));
          _start(config, appearance);
        },
      ),
    );
  }
}

Future<Supabase> _initializeSupabase(AppConfig config) async {
  try {
    return await Supabase.initialize(
      url: config.supabaseUrl.toString(),
      publishableKey: config.publishableKey,
      debug: false,
    );
  } on PlatformException {
    // The SDK creates its client before opening platform session storage.
    // Dispose that partial initialization so Retry can open storage again.
    await Supabase.instance.dispose();
    rethrow;
  }
}
