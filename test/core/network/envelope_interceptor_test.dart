import 'package:cobrago_restaurant/core/error/exceptions.dart';
import 'package:cobrago_restaurant/core/network/interceptors/envelope_interceptor.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('EnvelopeInterceptor', () {
    test('unwraps success envelope data', () {
      final interceptor = EnvelopeInterceptor();
      final response = Response<dynamic>(
        requestOptions: RequestOptions(path: '/profile'),
        statusCode: 200,
        data: {
          'success': true,
          'message': 'ok',
          'data': {'id': 1},
          'meta': {'page': 1},
        },
      );
      final handler = _FakeResponseHandler();

      interceptor.onResponse(response, handler);

      expect(handler.response?.data, {'id': 1});
      expect(handler.response?.extra['envelope_meta'], {'page': 1});
    });

    test('rejects error envelope as ApiException', () {
      final interceptor = EnvelopeInterceptor();
      final response = Response<dynamic>(
        requestOptions: RequestOptions(path: '/orders/1/accept'),
        statusCode: 409,
        data: {
          'success': false,
          'message': 'Conflict',
          'error_code': 'INVALID_STATE',
          'errors': <String, dynamic>{},
        },
      );
      final handler = _FakeResponseHandler();

      interceptor.onResponse(response, handler);

      expect(handler.error, isA<DioException>());
      final err = handler.error!;
      expect(err.error, isA<ApiException>());
      final api = err.error! as ApiException;
      expect(api.errorCode, 'INVALID_STATE');
      expect(api.statusCode, 409);
    });
  });
}

class _FakeResponseHandler extends ResponseInterceptorHandler {
  Response<dynamic>? response;
  DioException? error;

  @override
  void next(Response<dynamic> response) {
    this.response = response;
  }

  @override
  void reject(
    DioException error, [
    bool callFollowingErrorInterceptor = false,
  ]) {
    this.error = error;
  }
}
