import 'package:equatable/equatable.dart';

sealed class AuthEvent extends Equatable {
  const AuthEvent();

  @override
  List<Object?> get props => const [];
}

class AuthAppStarted extends AuthEvent {
  const AuthAppStarted();
}

class AuthSignInSubmitted extends AuthEvent {
  const AuthSignInSubmitted({
    required this.identifier,
    required this.password,
    this.deviceName,
  });

  final String identifier;
  final String password;
  final String? deviceName;

  @override
  List<Object?> get props => [identifier, password, deviceName];
}

class AuthSignOutRequested extends AuthEvent {
  const AuthSignOutRequested();
}

class AuthSessionExpiredSignalled extends AuthEvent {
  const AuthSessionExpiredSignalled();
}
