import 'package:duo/features/games/domain/daily_seed.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('dailySeed', () {
    test('is the same for the same couple on the same day', () {
      expect(
        dailySeed('couple-1', '2026-12-26'),
        dailySeed('couple-1', '2026-12-26'),
      );
    });

    test('changes when the day changes', () {
      expect(
        dailySeed('couple-1', '2026-12-26'),
        isNot(dailySeed('couple-1', '2026-12-27')),
      );
    });

    test('differs between couples on the same day', () {
      expect(
        dailySeed('couple-1', '2026-12-26'),
        isNot(dailySeed('couple-2', '2026-12-26')),
      );
    });

    test('stays within a non-negative 31-bit range', () {
      final seed = dailySeed('a very long couple id', '2026-12-26');
      expect(seed, inInclusiveRange(0, 0x7fffffff));
    });
  });
}
