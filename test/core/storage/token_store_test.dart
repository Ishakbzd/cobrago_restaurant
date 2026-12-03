import 'package:cobrago_restaurant/core/storage/token_store.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('InMemoryTokenStore', () {
    test('writes, reads and clears token', () async {
      final store = InMemoryTokenStore();

      expect(await store.read(), isNull);
      await store.write('token-123');
      expect(await store.read(), 'token-123');
      await store.clear();
      expect(await store.read(), isNull);
    });
  });
}
