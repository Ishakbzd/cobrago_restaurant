import 'package:cobrago_restaurant/core/error/failures.dart';
import 'package:cobrago_restaurant/core/error/result.dart';
import 'package:cobrago_restaurant/core/storage/token_store.dart';
import 'package:cobrago_restaurant/features/auth_session/data/datasources/auth_remote_data_source.dart';
import 'package:cobrago_restaurant/features/auth_session/data/models/device_session_model.dart';
import 'package:cobrago_restaurant/features/auth_session/data/repositories/auth_repository_impl.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockRemote extends Mock implements AuthRemoteDataSource {}

class _MockTokenStore extends Mock implements TokenStore {}

void main() {
  group('AuthRepositoryImpl', () {
    late _MockRemote remote;
    late _MockTokenStore tokenStore;
    late AuthRepositoryImpl repository;

    setUp(() {
      remote = _MockRemote();
      tokenStore = _MockTokenStore();
      repository = AuthRepositoryImpl(remote: remote, tokenStore: tokenStore);
      when(() => tokenStore.write(any())).thenAnswer((_) async {});
      when(() => tokenStore.clear()).thenAnswer((_) async {});
    });

    test('signIn stores token and ignores account', () async {
      when(
        () => remote.signIn(
          identifier: any(named: 'identifier'),
          password: any(named: 'password'),
          deviceName: any(named: 'deviceName'),
        ),
      ).thenAnswer((_) async => 'tok_123');

      final result = await repository.signIn(
        identifier: 'r@x.com',
        password: 'secret',
      );

      expect(result, isA<Success<void>>());
      verify(() => tokenStore.write('tok_123')).called(1);
    });

    test('signIn maps 401 to UnauthenticatedFailure', () async {
      when(
        () => remote.signIn(
          identifier: any(named: 'identifier'),
          password: any(named: 'password'),
          deviceName: any(named: 'deviceName'),
        ),
      ).thenThrow(
        DioException(
          requestOptions: RequestOptions(path: '/auth/login'),
          response: Response(
            requestOptions: RequestOptions(path: '/auth/login'),
            statusCode: 401,
            data: {'error_code': 'UNAUTHENTICATED'},
          ),
          type: DioExceptionType.badResponse,
        ),
      );

      final result = await repository.signIn(identifier: 'a', password: 'b');

      expect(result, isA<FailureResult<void>>());
      expect(
        (result as FailureResult<void>).failure,
        isA<UnauthenticatedFailure>(),
      );
    });

    test('signOut clears local session even when remote fails', () async {
      when(() => remote.signOut()).thenThrow(Exception('offline'));

      final result = await repository.signOut();

      expect(result, isA<FailureResult<void>>());
      verify(() => tokenStore.clear()).called(1);
    });

    test('listSessions returns domain sessions', () async {
      when(() => remote.listSessions()).thenAnswer(
        (_) async => const [
          DeviceSessionModel(id: '1', name: 'Tablet'),
        ],
      );

      final result = await repository.listSessions();

      expect(result, isA<Success<List<dynamic>>>());
    });
  });
}
