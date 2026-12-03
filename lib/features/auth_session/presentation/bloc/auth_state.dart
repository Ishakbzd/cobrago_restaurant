import 'package:cobrago_restaurant/core/error/failures.dart';
import 'package:equatable/equatable.dart';

sealed class AuthState extends Equatable {
  const AuthState();

  @override
  List<Object?> get props => const [];
}

class AuthInitial extends AuthState {
  const AuthInitial();
}

class AuthSigningIn extends AuthState {
  const AuthSigningIn();
}

class AuthAuthenticated extends AuthState {
  const AuthAuthenticated();
}

class AuthSignedOut extends AuthState {
  const AuthSignedOut();
}

class AuthSessionExpired extends AuthState {
  const AuthSessionExpired();
}

class AuthFailure extends AuthState {
  const AuthFailure(this.failure);

  final Failure failure;

  @override
  List<Object?> get props => [failure];
}
