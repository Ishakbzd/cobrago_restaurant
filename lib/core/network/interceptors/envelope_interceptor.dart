import 'package:cobrago_restaurant/core/error/exceptions.dart';
import 'package:dio/dio.dart';

class EnvelopeInterceptor extends Interceptor {
  @override
  void onResponse(
    Response<dynamic> response,
    ResponseInterceptorHandler handler,
  ) {
    final data = response.data;
    if (data is! Map<String, dynamic>) {
      handler.next(response);
      return;
    }

    final success = data['success'];
    if (success == true) {
      response
        ..data = data['data']
        ..extra = {
          ...response.extra,
          'envelope_meta': data['meta'],
          'envelope_message': data['message'],
        };
      handler.next(response);
      return;
    }

    if (success == false) {
      final exception = ApiException(
        statusCode: response.statusCode,
        errorCode: data['error_code'] as String?,
        errors: (data['errors'] as Map?)?.cast<String, dynamic>() ?? const {},
        message: data['message'] as String?,
      );
      handler.reject(
        DioException(
          requestOptions: response.requestOptions,
          response: response,
          type: DioExceptionType.badResponse,
          error: exception,
        ),
      );
      return;
    }

    handler.next(response);
  }
}
