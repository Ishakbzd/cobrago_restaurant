import 'package:cobrago_restaurant/core/network/api_request_options.dart';
import 'package:dio/dio.dart';

class IdempotencyInterceptor extends Interceptor {
  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    final key = options.extra[ApiRequestOptions.idempotencyKey];
    if (key is String && key.isNotEmpty) {
      options.headers.putIfAbsent('Idempotency-Key', () => key);
    }
    handler.next(options);
  }
}
