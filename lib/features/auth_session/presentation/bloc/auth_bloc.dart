import 'package:cobrago_restaurant/core/error/result.dart';
import 'package:cobrago_restaurant/features/auth_session/domain/usecases/restore_session.dart';
import 'package:cobrago_restaurant/features/auth_session/domain/usecases/sign_in.dart';
import 'package:cobrago_restaurant/features/auth_session/domain/usecases/sign_out.dart';
import 'package:cobrago_restaurant/features/auth_session/presentation/bloc/auth_event.dart';
import 'package:cobrago_restaurant/features/auth_session/presentation/bloc/auth_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  AuthBloc({
    required SignIn signIn,
    required SignOut signOut,
    required RestoreSession restoreSession,
  }) : _signIn = signIn,
       _signOut = signOut,
       _restoreSession = restoreSession,
       super(const AuthInitial()) {
    on<AuthAppStarted>(_onAppStarted);
    on<AuthSignInSubmitted>(_onSignInSubmitted);
    on<AuthSignOutRequested>(_onSignOutRequested);
    on<AuthSessionExpiredSignalled>(_onSessionExpired);
  }

  final SignIn _signIn;
  final SignOut _signOut;
  final RestoreSession _restoreSession;

  Future<void> _onAppStarted(
    AuthAppStarted event,
    Emitter<AuthState> emit,
  ) async {
    final result = await _restoreSession();
    switch (result) {
      case Success<bool>(:final value):
        emit(value ? const AuthAuthenticated() : const AuthSignedOut());
      case FailureResult<bool>():
        emit(const AuthSignedOut());
    }
  }

  Future<void> _onSignInSubmitted(
    AuthSignInSubmitted event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthSigningIn());
    final result = await _signIn(
      identifier: event.identifier,
      password: event.password,
      deviceName: event.deviceName,
    );
    switch (result) {
      case Success<void>():
        emit(const AuthAuthenticated());
      case FailureResult<void>(:final failure):
        emit(AuthFailure(failure));
    }
  }

  Future<void> _onSignOutRequested(
    AuthSignOutRequested event,
    Emitter<AuthState> emit,
  ) async {
    await _signOut();
    emit(const AuthSignedOut());
  }

  void _onSessionExpired(
    AuthSessionExpiredSignalled event,
    Emitter<AuthState> emit,
  ) {
    emit(const AuthSessionExpired());
  }
}
