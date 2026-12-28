import 'dart:async';
import 'dart:io';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'delivery.dart';

final class DevicePush {
  DevicePush(this._account, this._delivery);
  final String _account;
  final Delivery _delivery;
  final _preferences = SharedPreferencesAsync();
  String get _key => 'push_$_account';
  Future<bool> enabled() async => await _preferences.getBool(_key) ?? false;
  Stream<String> get refresh => FirebaseMessaging.instance.onTokenRefresh;
  Future<void> update(bool active, List<String> muted, {String? token}) async {
    if (!active) {
      await _delivery.syncPush(null, []);
      await _preferences.setBool(_key, false);
      return;
    }
    if (Firebase.apps.isEmpty) await Firebase.initializeApp();
    final messaging = FirebaseMessaging.instance;
    final settings = await messaging.requestPermission();
    if (settings.authorizationStatus == AuthorizationStatus.denied) {
      throw Exception('Permission denied');
    }
    if (Platform.isIOS) {
      for (var i = 0; i < 10 && await messaging.getAPNSToken() == null; i++) {
        await Future<void>.delayed(const Duration(milliseconds: 300));
      }
    }
    final device = token ?? await messaging.getToken();
    if (device == null) throw Exception('No device token');
    await _delivery.syncPush(device, muted);
    await _preferences.setBool(_key, true);
  }
}
