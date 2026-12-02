import 'package:cobrago_restaurant/core/time/clock.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Clock', () {
    test('system clock returns utc now', () {
      const clock = SystemClock();
      final before = DateTime.now().toUtc();
      final now = clock.now();
      final after = DateTime.now().toUtc();

      expect(now.isUtc, isTrue);
      expect(
        now.isAfter(before.subtract(const Duration(seconds: 1))),
        isTrue,
      );
      expect(now.isBefore(after.add(const Duration(seconds: 1))), isTrue);
    });

    test('fixed clock returns controlled time', () {
      final fixed = DateTime.utc(2026, 12);
      final clock = FixedClock(fixed);

      expect(clock.now(), fixed);
    });
  });
}
