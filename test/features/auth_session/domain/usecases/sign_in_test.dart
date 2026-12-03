import 'package:cobrago_restaurant/core/error/failures.dart';
import 'package:cobrago_restaurant/core/error/result.dart';
import 'package:cobrago_restaurant/features/auth_session/domain/repositories/auth_repository.dart';
import 'package:cobrago_restaurant/features/auth_session/domain/usecases/sign_in.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockAuthRepository extends Mock implements AuthRepository {}

void main() {
  group('SignIn', () {
    late _MockAuthRepository repository;
    late SignIn useCase;

    setUp(() {
      repository = _MockAuthRepository();
      useCase = SignIn(repository);
    });

    test('returns Success when repository signs in', () async {
      when(
        () => repository.signIn(
          identifier: any(named: 'identifier'),
          password: any(named: 'password'),
          deviceName: any(named: 'deviceName'),
        ),
      ).thenAnswer((_) async => const Success<void>(null));

      final result = await useCase(
        identifier: 'resto@example.com',
        password: 'secret',
        deviceName: 'Counter Tablet',
      );

      expect(result, isA<Success<void>>());
      verify(
        () => repository.signIn(
          identifier: 'resto@example.com',
          password: 'secret',
          deviceName: 'Counter Tablet',
        ),
      ).called(1);
    });

    test('returns Failure when repository fails', () async {
      const failure = ValidationFailure();
      when(
        () => repository.signIn(
          identifier: any(named: 'identifier'),
          password: any(named: 'password'),
          deviceName: any(named: 'deviceName'),
        ),
      ).thenAnswer((_) async => const FailureResult<void>(failure));

      final result = await useCase(
        identifier: 'resto@example.com',
        password: 'bad',
      );

      expect(result, isA<FailureResult<void>>());
      expect((result as FailureResult<void>).failure, failure);
    });
  });
}
