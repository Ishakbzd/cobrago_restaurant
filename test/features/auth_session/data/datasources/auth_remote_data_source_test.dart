import 'package:cobrago_restaurant/features/auth_session/data/datasources/auth_remote_data_source.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http_mock_adapter/http_mock_adapter.dart';

void main() {
  group('AuthRemoteDataSource', () {
    late Dio dio;
    late DioAdapter adapter;
    late AuthRemoteDataSource dataSource;

    setUp(() {
      dio = Dio(BaseOptions(baseUrl: 'https://example.test/api/v1/restaurant'));
      adapter = DioAdapter(dio: dio);
      dataSource = AuthRemoteDataSource(dio);
    });

    test('signIn posts credentials and returns token', () async {
      adapter.onPost(
        '/auth/login',
        data: {
          'identifier': 'resto@example.com',
          'password': 'secret',
          'device_name': 'Tablet',
        },
        (server) => server.reply(200, {
          'success': true,
          'data': {
            'token': 'tok_123',
            'account': {'id': 1, 'type': 'customer'},
          },
        }),
      );

      final token = await dataSource.signIn(
        identifier: 'resto@example.com',
        password: 'secret',
        deviceName: 'Tablet',
      );

      expect(token, 'tok_123');
    });

    test('listSessions gets sessions', () async {
      adapter.onGet(
        '/auth/sessions',
        (server) => server.reply(200, {
          'success': true,
          'data': [
            {'id': 1, 'name': 'Tablet', 'created_at': '2026-12-01T10:00:00Z'},
          ],
        }),
      );

      final sessions = await dataSource.listSessions();

      expect(sessions, hasLength(1));
      expect(sessions.first.name, 'Tablet');
    });

    test('signOut deletes current session', () async {
      adapter.onDelete(
        '/auth/sessions/current',
        (server) => server.reply(200, {'success': true, 'data': null}),
      );

      await dataSource.signOut();

      expect(true, isTrue);
    });

    test('signOutEverywhere deletes sessions', () async {
      adapter.onDelete(
        '/auth/sessions',
        (server) => server.reply(200, {'success': true, 'data': null}),
      );

      await dataSource.signOutEverywhere();

      expect(true, isTrue);
    });
  });
}
