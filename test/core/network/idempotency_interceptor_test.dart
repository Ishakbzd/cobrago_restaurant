import 'package:cobrago_restaurant/core/network/api_request_options.dart';
import 'package:cobrago_restaurant/core/network/interceptors/idempotency_interceptor.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('IdempotencyInterceptor', () {
    test('adds Idempotency-Key when caller supplies key', () async {
      final interceptor = IdempotencyInterceptor();
      final options = RequestOptions(
        path: '/orders/1/accept',
        method: 'POST',
        extra: {ApiRequestOptions.idempotencyKey: 'idem-123'},
      );
      final handler = _FakeRequestHandler();

      interceptor.onRequest(options, handler);

      expect(options.headers['Idempotency-Key'], 'idem-123');
      expect(handler.nextCalled, isTrue);
    });

    test(
      'does not add Idempotency-Key when caller did not supply one',
      () async {
        final interceptor = IdempotencyInterceptor();
        final options = RequestOptions(path: '/orders', method: 'GET');
        final handler = _FakeRequestHandler();

        interceptor.onRequest(options, handler);

        expect(options.headers.containsKey('Idempotency-Key'), isFalse);
        expect(handler.nextCalled, isTrue);
      },
    );
  });
}

class _FakeRequestHandler extends RequestInterceptorHandler {
  bool nextCalled = false;

  @override
  void next(RequestOptions requestOptions) {
    nextCalled = true;
  }
}
