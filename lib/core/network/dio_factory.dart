import 'package:cobrago_restaurant/core/config/app_environment.dart';
import 'package:cobrago_restaurant/core/logging/app_logger.dart';
import 'package:cobrago_restaurant/core/network/interceptors/auth_interceptor.dart';
import 'package:cobrago_restaurant/core/network/interceptors/envelope_interceptor.dart';
import 'package:cobrago_restaurant/core/network/interceptors/idempotency_interceptor.dart';
import 'package:cobrago_restaurant/core/network/interceptors/logging_interceptor.dart';
import 'package:dio/dio.dart';

typedef AuthTokenProvider = Future<String?> Function();

class DioFactory {
  DioFactory({
    required AppEnvironment environment,
    required AuthTokenProvider tokenProvider,
    required AppLogger logger,
  }) : _environment = environment,
       _tokenProvider = tokenProvider,
       _logger = logger;

  final AppEnvironment _environment;
  final AuthTokenProvider _tokenProvider;
  final AppLogger _logger;

  Dio create() {
    final dio = Dio(
      BaseOptions(
        baseUrl: _environment.apiBaseUrl,
        connectTimeout: const Duration(seconds: 10),
        sendTimeout: const Duration(seconds: 15),
        receiveTimeout: const Duration(seconds: 20),
        headers: const {
          'Accept': 'application/json',
          'Content-Type': 'application/json',
        },
      ),
    );

    dio.interceptors.addAll([
      AuthInterceptor(tokenProvider: _tokenProvider),
      IdempotencyInterceptor(),
      EnvelopeInterceptor(),
      NetworkLoggingInterceptor(logger: _logger),
    ]);

    return dio;
  }
}
