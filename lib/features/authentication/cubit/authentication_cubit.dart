import 'dart:async';

import 'package:dart_mappable/dart_mappable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:tsuishin/features/authentication/data/authentication_repository.dart';
import 'package:tsuishin/features/authentication/logic/registration.dart';

part 'authentication_state.dart';
part 'authentication_cubit.mapper.dart';

class AuthenticationCubit extends Cubit<AuthenticationState> {
  AuthenticationCubit(this._repository) : super(const AuthenticationState()) {
    restore();
  }

  final AuthenticationRepository _repository;
  StreamSubscription<String?>? _subscription;

  Future<void> restore() async {
    emit(state.copyWith(status: AuthenticationStatus.loading));
    await _subscription?.cancel();
    if (isClosed) return;
    _subscription = _repository.watchAccount().listen(
      (accountId) => emit(
        AuthenticationState(
          status: AuthenticationStatus.success,
          accountId: accountId,
          hasRestored: true,
        ),
      ),
      onError: (Object error) =>
          emit(state.copyWith(status: AuthenticationStatus.error)),
    );
  }

  void selectMode(bool registering) {
    if (state.status == AuthenticationStatus.loading ||
        registering == state.registering) {
      return;
    }
    emit(
      state.copyWith(
        registering: registering,
        status: AuthenticationStatus.success,
        invalidRegistration: false,
        confirmationPending: false,
      ),
    );
  }

  Future<void> register(String name, String email, String password) async {
    if (state.status == AuthenticationStatus.loading || !state.registering) {
      return;
    }
    if (!validRegistration(name, email, password)) {
      emit(
        state.copyWith(
          status: AuthenticationStatus.error,
          invalidRegistration: true,
          confirmationPending: false,
        ),
      );
      return;
    }
    await _run(() async {
      final result = await _repository.register(
        name.trim(),
        email.trim(),
        password,
      );
      if (!isClosed &&
          state.accountId == null &&
          result == RegistrationResult.confirmationRequired) {
        emit(
          state.copyWith(
            status: AuthenticationStatus.success,
            confirmationPending: true,
            registering: false,
          ),
        );
      }
    });
  }

  Future<void> signIn(String email, String password) =>
      _run(() => _repository.signIn(email, password));

  Future<void> signOut() => _run(_repository.signOut);

  Future<void> _run(Future<void> Function() action) async {
    if (state.status == AuthenticationStatus.loading) return;
    final accountId = state.accountId;
    emit(
      state.copyWith(
        status: AuthenticationStatus.loading,
        invalidRegistration: false,
        confirmationPending: false,
      ),
    );
    try {
      await action();
      if (!isClosed && state.status == AuthenticationStatus.loading) {
        emit(state.copyWith(status: AuthenticationStatus.success));
      }
    } on Exception {
      if (!isClosed && state.accountId == accountId) {
        emit(state.copyWith(status: AuthenticationStatus.error));
      }
    }
  }

  @override
  Future<void> close() async {
    await _subscription?.cancel();
    await super.close();
  }
}
