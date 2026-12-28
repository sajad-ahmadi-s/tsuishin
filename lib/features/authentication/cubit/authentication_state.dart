part of 'authentication_cubit.dart';

enum AuthenticationStatus { initial, loading, success, error }

@MappableClass()
final class AuthenticationState with AuthenticationStateMappable {
  const AuthenticationState({
    this.status = AuthenticationStatus.initial,
    this.accountId,
    this.hasRestored = false,
    this.registering = false,
    this.confirmationPending = false,
    this.invalidRegistration = false,
  });

  final AuthenticationStatus status;
  final String? accountId;
  final bool hasRestored;
  final bool registering;
  final bool confirmationPending;
  final bool invalidRegistration;
}
