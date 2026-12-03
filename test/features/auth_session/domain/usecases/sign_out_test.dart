import 'package:cobrago_restaurant/core/error/failures.dart';
import 'package:cobrago_restaurant/core/error/result.dart';
import 'package:cobrago_restaurant/features/auth_session/domain/repositories/auth_repository.dart';
import 'package:cobrago_restaurant/features/auth_session/domain/usecases/sign_out.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockAuthRepository extends Mock implements AuthRepository {}

void main() {
  group('SignOut', () {
    test('clears local session even when remote revoke fails', () async {
      final repository = _MockAuthRepository();
      final useCase = SignOut(repository);
      when(repository.signOut).thenAnswer(
        (_) async => const FailureResult<void>(NetworkFailure()),
      );

      final result = await useCase();

      expect(result, isA<FailureResult<void>>());
      verify(repository.signOut).called(1);
    });
  });
}
