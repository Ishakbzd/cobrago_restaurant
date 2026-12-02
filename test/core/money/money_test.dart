import 'package:cobrago_restaurant/core/money/money.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Money', () {
    test('stores integer cents and currency without double', () {
      const money = Money(cents: 1250);

      expect(money.cents, 1250);
      expect(money.currency, 'CAD');
    });

    test('value equality compares cents and currency', () {
      const a = Money(cents: 500);
      const b = Money(cents: 500);
      const c = Money(cents: 501);
      const d = Money(cents: 500, currency: 'USD');

      expect(a, equals(b));
      expect(a, isNot(equals(c)));
      expect(a, isNot(equals(d)));
    });

    test('defaults currency to CAD', () {
      const money = Money(cents: 100);

      expect(money.currency, 'CAD');
    });
  });
}
