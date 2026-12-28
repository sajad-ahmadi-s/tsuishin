import 'package:supabase_flutter/supabase_flutter.dart';

enum RegistrationResult { signedIn, confirmationRequired }

abstract interface class AuthenticationRepository {
  Stream<String?> watchAccount();
  Future<void> signIn(String email, String password);
  Future<RegistrationResult> register(
    String name,
    String email,
    String password,
  );
  Future<void> signOut();
}

final class SupabaseAuthenticationRepository
    implements AuthenticationRepository {
  SupabaseAuthenticationRepository(this._client);

  final SupabaseClient _client;

  @override
  Stream<String?> watchAccount() => Stream<String?>.multi((controller) {
    final subscription = _client.auth.onAuthStateChange.listen(
      (event) => controller.add(event.session?.user.id),
      onError: controller.addError,
      onDone: controller.close,
    );
    controller.add(_client.auth.currentSession?.user.id);
    controller.onCancel = subscription.cancel;
  }).distinct();

  @override
  Future<void> signIn(String email, String password) async {
    await _client.auth.signInWithPassword(email: email, password: password);
  }

  @override
  Future<RegistrationResult> register(
    String name,
    String email,
    String password,
  ) async {
    final result = await _client.auth.signUp(
      email: email,
      password: password,
      data: {'display_name': name},
    );
    return result.session == null
        ? RegistrationResult.confirmationRequired
        : RegistrationResult.signedIn;
  }

  @override
  Future<void> signOut() => _client.auth.signOut(scope: SignOutScope.local);
}
