import 'dart:async';

import 'package:tsuishin/features/authentication/data/authentication_repository.dart';

final class DemoAuthenticationRepository implements AuthenticationRepository {
  static const email = 'demo@example.test';
  static const password = 'tsuishin-demo';

  final _accounts = StreamController<String?>.broadcast();
  String? _accountId;

  @override
  Stream<String?> watchAccount() => Stream<String?>.multi((controller) {
    final subscription = _accounts.stream.listen(controller.add);
    controller.add(_accountId);
    controller.onCancel = subscription.cancel;
  });

  @override
  Future<void> signIn(String email, String password) async {
    if (email.trim().toLowerCase() != DemoAuthenticationRepository.email ||
        password != DemoAuthenticationRepository.password) {
      throw const FormatException('Invalid demo credentials');
    }
    _accountId = 'demo-account';
    _accounts.add(_accountId);
  }

  @override
  Future<RegistrationResult> register(
    String name,
    String email,
    String password,
  ) async => RegistrationResult.confirmationRequired;
  @override
  Future<void> signOut() async {
    _accountId = null;
    _accounts.add(null);
  }
}
