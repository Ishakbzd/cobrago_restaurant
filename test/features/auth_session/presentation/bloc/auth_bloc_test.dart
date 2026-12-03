import 'package:bloc_test/bloc_test.dart';
import 'package:cobrago_restaurant/core/error/failures.dart';
import 'package:cobrago_restaurant/core/error/result.dart';
import 'package:cobrago_restaurant/features/auth_session/domain/usecases/restore_session.dart';
import 'package:cobrago_restaurant/features/auth_session/domain/usecases/sign_in.dart';
import 'package:cobrago_restaurant/features/auth_session/domain/usecases/sign_out.dart';
import 'package:cobrago_restaurant/features/auth_session/presentation/bloc/auth_bloc.dart';
import 'package:cobrago_restaurant/features/auth_session/presentation/bloc/auth_event.dart';
import 'package:cobrago_restaurant/features/auth_session/presentation/bloc/auth_state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockSignIn extends Mock implements SignIn {}

class _MockSignOut extends Mock implements SignOut {}

class _MockRestoreSession extends Mock implements RestoreSession {}

void main() {
  group('AuthBloc', () {
    late _MockSignIn signIn;
    late _MockSignOut signOut;
    late _MockRestoreSession restoreSession;

    setUp(() {
      signIn = _MockSignIn();
      signOut = _MockSignOut();
      restoreSession = _MockRestoreSession();
    });

    AuthBloc buildBloc() => AuthBloc(
      signIn: signIn,
      signOut: signOut,
      restoreSession: restoreSession,
    );

    blocTest<AuthBloc, AuthState>(
      'AppStarted emits authenticated when token exists',
      build: () {
        when(
          () => restoreSession(),
        ).thenAnswer((_) async => const Success(true));
        return buildBloc();
      },
      act: (bloc) => bloc.add(const AuthAppStarted()),
      expect: () => const [AuthAuthenticated()],
    );

    blocTest<AuthBloc, AuthState>(
      'AppStarted emits signed out when no token',
      build: () {
        when(
          () => restoreSession(),
        ).thenAnswer((_) async => const Success(false));
        return buildBloc();
      },
      act: (bloc) => bloc.add(const AuthAppStarted()),
      expect: () => const [AuthSignedOut()],
    );

    blocTest<AuthBloc, AuthState>(
      'SignInSubmitted emits loading then authenticated on success',
      build: () {
        when(
          () => signIn(
            identifier: any(named: 'identifier'),
            password: any(named: 'password'),
            deviceName: any(named: 'deviceName'),
          ),
        ).thenAnswer((_) async => const Success<void>(null));
        return buildBloc();
      },
      act: (bloc) => bloc.add(
        const AuthSignInSubmitted(identifier: 'a@b.com', password: 'secret'),
      ),
      expect: () => const [AuthSigningIn(), AuthAuthenticated()],
    );

    blocTest<AuthBloc, AuthState>(
      'SignInSubmitted emits failure on bad credentials',
      build: () {
        when(
          () => signIn(
            identifier: any(named: 'identifier'),
            password: any(named: 'password'),
            deviceName: any(named: 'deviceName'),
          ),
        ).thenAnswer(
          (_) async => const FailureResult<void>(UnauthenticatedFailure()),
        );
        return buildBloc();
      },
      act: (bloc) => bloc.add(
        const AuthSignInSubmitted(identifier: 'a@b.com', password: 'bad'),
      ),
      expect: () => const [
        AuthSigningIn(),
        AuthFailure(UnauthenticatedFailure()),
      ],
    );

    blocTest<AuthBloc, AuthState>(
      'SignOutRequested emits signed out even when remote fails',
      build: () {
        when(() => signOut()).thenAnswer(
          (_) async => const FailureResult<void>(NetworkFailure()),
        );
        return buildBloc();
      },
      act: (bloc) => bloc.add(const AuthSignOutRequested()),
      expect: () => const [AuthSignedOut()],
    );
  });
}
