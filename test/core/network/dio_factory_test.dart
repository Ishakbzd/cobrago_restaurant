import 'package:cobrago_restaurant/core/config/app_environment.dart';
import 'package:cobrago_restaurant/core/logging/app_logger.dart';
import 'package:cobrago_restaurant/core/network/dio_factory.dart';
import 'package:cobrago_restaurant/core/network/interceptors/auth_interceptor.dart';
import 'package:cobrago_restaurant/core/network/interceptors/envelope_interceptor.dart';
import 'package:cobrago_restaurant/core/network/interceptors/idempotency_interceptor.dart';
import 'package:cobrago_restaurant/core/network/interceptors/logging_interceptor.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('DioFactory', () {
    test('creates dio with base url, prefix, https and explicit timeouts', () {
      final env = AppEnvironment(
        name: 'dev',
        apiBaseUrl: 'https://dev.api.cobrago.example/api/v1/restaurant',
      );
      final factory = DioFactory(
        environment: env,
        tokenProvider: () async => null,
        logger: AppLogger.noop(),
      );

      final dio = factory.create();

      expect(
        dio.options.baseUrl,
        'https://dev.api.cobrago.example/api/v1/restaurant',
      );
      expect(dio.options.connectTimeout, const Duration(seconds: 10));
      expect(dio.options.sendTimeout, const Duration(seconds: 15));
      expect(dio.options.receiveTimeout, const Duration(seconds: 20));
    });

    test('registers interceptors in required order', () {
      final env = AppEnvironment(
        name: 'dev',
        apiBaseUrl: 'https://dev.api.cobrago.example/api/v1/restaurant',
      );
      final factory = DioFactory(
        environment: env,
        tokenProvider: () async => null,
        logger: AppLogger.noop(),
      );

      final dio = factory.create();
      final appInterceptors = dio.interceptors.where(
        (i) =>
            i is AuthInterceptor ||
            i is IdempotencyInterceptor ||
            i is EnvelopeInterceptor ||
            i is NetworkLoggingInterceptor,
      );

      expect(
        appInterceptors,
        containsAllInOrder(<Matcher>[
          isA<AuthInterceptor>(),
          isA<IdempotencyInterceptor>(),
          isA<EnvelopeInterceptor>(),
          isA<NetworkLoggingInterceptor>(),
        ]),
      );
    });
  });
}
