import 'package:cobrago_restaurant/core/error/failures.dart';
import 'package:cobrago_restaurant/core/error/result.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Result', () {
    test('Success carries value', () {
      const result = Success<int>(42);

      expect(result.value, 42);
    });

    test('FailureResult carries domain failure', () {
      const failure = NetworkFailure();
      const result = FailureResult<int>(failure);

      expect(result.failure, failure);
    });
  });
}
