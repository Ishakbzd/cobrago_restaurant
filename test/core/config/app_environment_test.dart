import 'package:cobrago_restaurant/core/config/app_environment.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('AppEnvironment', () {
    test('creates dev environment from values', () {
      final env = AppEnvironment(
        name: 'dev',
        apiBaseUrl: 'https://dev.api.cobrago.example/api/v1/restaurant',
      );

      expect(env.name, 'dev');
      expect(
        env.apiBaseUrl,
        'https://dev.api.cobrago.example/api/v1/restaurant',
      );
    });

    test('rejects non-https api base url', () {
      expect(
        () => AppEnvironment(
          name: 'dev',
          apiBaseUrl: 'http://dev.api.cobrago.example/api/v1/restaurant',
        ),
        throwsArgumentError,
      );
    });

    test('exposes expected dart-define keys', () {
      expect(AppEnvironment.nameKey, 'APP_ENV');
      expect(AppEnvironment.apiBaseUrlKey, 'API_BASE_URL');
    });
  });
}
