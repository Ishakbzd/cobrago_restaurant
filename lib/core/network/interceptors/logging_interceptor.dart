import 'package:cobrago_restaurant/core/logging/app_logger.dart';
import 'package:dio/dio.dart';

class NetworkLoggingInterceptor extends Interceptor {
  NetworkLoggingInterceptor({required AppLogger logger}) : _logger = logger;

  final AppLogger _logger;

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    _logger.info(
      'http_request',
      context: {
        'method': options.method,
        'path': options.path,
      },
    );
    handler.next(options);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    _logger.warning(
      'http_error',
      context: {
        'method': err.requestOptions.method,
        'path': err.requestOptions.path,
        'status': err.response?.statusCode,
      },
    );
    handler.next(err);
  }

  @override
  void onResponse(
    Response<dynamic> response,
    ResponseInterceptorHandler handler,
  ) {
    _logger.info(
      'http_response',
      context: {
        'method': response.requestOptions.method,
        'path': response.requestOptions.path,
        'status': response.statusCode,
      },
    );
    handler.next(response);
  }
}
