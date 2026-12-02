import 'package:cobrago_restaurant/core/network/interceptors/auth_interceptor.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('AuthInterceptor', () {
    test('adds bearer token when token provider returns token', () async {
      final interceptor = AuthInterceptor(tokenProvider: () async => 'abc123');
      final options = RequestOptions(path: '/orders');
      final handler = _FakeRequestHandler();

      await interceptor.onRequest(options, handler);

      expect(options.headers['Authorization'], 'Bearer abc123');
      expect(handler.nextCalled, isTrue);
    });

    test('omits authorization when no token', () async {
      final interceptor = AuthInterceptor(tokenProvider: () async => null);
      final options = RequestOptions(path: '/auth/login');
      final handler = _FakeRequestHandler();

      await interceptor.onRequest(options, handler);

      expect(options.headers.containsKey('Authorization'), isFalse);
      expect(handler.nextCalled, isTrue);
    });
  });
}

class _FakeRequestHandler extends RequestInterceptorHandler {
  bool nextCalled = false;

  @override
  void next(RequestOptions requestOptions) {
    nextCalled = true;
  }
}
