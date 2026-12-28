import 'dart:async';
import 'dart:developer' as developer;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:http/http.dart' as http;
import 'package:tsuishin/core/storage/local_account_database.dart';

typedef AvatarCacheFactory = AvatarCache Function(String accountId);

/// Signed storage URLs change their token over time. The object path identifies
/// the photo, while other URLs retain their query parameters as part of the key.
String avatarCacheKey(String url) {
  final uri = Uri.tryParse(url);
  if (uri == null || !uri.path.contains('/object/sign/')) return url;
  return Uri(
    scheme: uri.scheme,
    host: uri.host,
    port: uri.hasPort ? uri.port : null,
    path: uri.path,
  ).toString();
}

final class AvatarCache {
  AvatarCache(this.database, this.client);

  final AvatarDatabase database;
  final http.Client client;
  final _pending = <String, Future<Uint8List>>{};
  bool _closed = false;

  Future<Uint8List> read(String url) {
    if (_closed) return Future.error(StateError('Avatar cache is closed'));
    final key = avatarCacheKey(url);
    return _pending.putIfAbsent(
      key,
      () => _read(key, url).whenComplete(() {
        _pending.remove(key);
      }),
    );
  }

  Future<Uint8List> _read(String key, String url) async {
    CachedAvatar? cached;
    try {
      cached = await (database.select(
        database.cachedAvatars,
      )..where((row) => row.id.equals(key))).getSingleOrNull();
    } on Exception catch (error, stack) {
      developer.log(
        'Reading avatar cache failed',
        error: error,
        stackTrace: stack,
      );
    }
    if (cached != null &&
        DateTime.now().difference(cached.savedAt) < const Duration(days: 7)) {
      return cached.bytes;
    }
    try {
      final response = await client
          .get(Uri.parse(url))
          .timeout(const Duration(seconds: 20));
      if (response.statusCode != 200 ||
          response.bodyBytes.isEmpty ||
          response.bodyBytes.length > 5 * 1024 * 1024) {
        throw http.ClientException('Avatar response unavailable');
      }
      final bytes = response.bodyBytes;
      if (!_closed) {
        try {
          await database.transaction(() async {
            await database
                .into(database.cachedAvatars)
                .insertOnConflictUpdate(
                  CachedAvatarsCompanion.insert(
                    id: key,
                    bytes: bytes,
                    savedAt: DateTime.now(),
                  ),
                );
            final entries = await database
                .customSelect(
                  'SELECT id, length(bytes) AS size FROM cached_avatars '
                  'ORDER BY saved_at DESC, id',
                )
                .get();
            var total = 0;
            final expired = <String>[];
            for (var i = 0; i < entries.length; i++) {
              final entry = entries[i];
              total += entry.read<int>('size');
              if (i >= 200 || total > 64 * 1024 * 1024) {
                expired.add(entry.read<String>('id'));
              }
            }
            if (expired.isNotEmpty) {
              await (database.delete(
                database.cachedAvatars,
              )..where((row) => row.id.isIn(expired))).go();
            }
          });
        } on Exception catch (error, stack) {
          developer.log(
            'Writing avatar cache failed',
            error: error,
            stackTrace: stack,
          );
        }
      }
      return bytes;
    } on Exception {
      if (cached != null) return cached.bytes;
      rethrow;
    }
  }

  Future<void> close() async {
    _closed = true;
    client.close();
    await Future.wait(
      _pending.values.map(
        (request) => request.then<void>(
          (_) {},
          onError: (Object error, StackTrace stack) {
            developer.log(
              'Avatar request ended',
              error: error,
              stackTrace: stack,
            );
          },
        ),
      ),
    );
    await database.close();
  }
}

final class CachedAvatarImage extends ImageProvider<CachedAvatarImage> {
  const CachedAvatarImage(this.cache, this.url);
  final AvatarCache cache;
  final String url;

  @override
  Future<CachedAvatarImage> obtainKey(ImageConfiguration configuration) =>
      SynchronousFuture(this);

  @override
  ImageStreamCompleter loadImage(
    CachedAvatarImage key,
    ImageDecoderCallback decode,
  ) => MultiFrameImageStreamCompleter(
    codec: _codec(decode),
    scale: 1,
    debugLabel: 'Cached avatar',
  );

  Future<ui.Codec> _codec(ImageDecoderCallback decode) async {
    final bytes = await cache.read(url);
    return decode(await ui.ImmutableBuffer.fromUint8List(bytes));
  }

  @override
  bool operator ==(Object other) =>
      other is CachedAvatarImage &&
      identical(cache, other.cache) &&
      avatarCacheKey(url) == avatarCacheKey(other.url);

  @override
  int get hashCode => Object.hash(cache, avatarCacheKey(url));
}

final class AvatarCacheScope extends StatefulWidget {
  const AvatarCacheScope({
    super.key,
    required this.create,
    required this.child,
  });
  final AvatarCache Function() create;
  final Widget child;

  @override
  State<AvatarCacheScope> createState() => _AvatarCacheScopeState();
}

final class _AvatarCacheScopeState extends State<AvatarCacheScope> {
  late final AvatarCache cache = widget.create();

  @override
  void dispose() {
    unawaited(cache.close());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      _AvatarCacheInherited(cache: cache, child: widget.child);
}

final class _AvatarCacheInherited extends InheritedWidget {
  const _AvatarCacheInherited({required this.cache, required super.child});
  final AvatarCache cache;

  @override
  bool updateShouldNotify(_AvatarCacheInherited oldWidget) =>
      cache != oldWidget.cache;
}

ImageProvider<Object> cachedAvatarImage(BuildContext context, String url) {
  final cache = context
      .dependOnInheritedWidgetOfExactType<_AvatarCacheInherited>()
      ?.cache;
  return cache == null ? NetworkImage(url) : CachedAvatarImage(cache, url);
}
