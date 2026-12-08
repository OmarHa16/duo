import 'package:duo/features/auth/domain/user_profile.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('isAtLeastAge', () {
    final today = DateTime(2026, 6, 15);

    test('exactly 18 on the birthday is allowed', () {
      expect(isAtLeastAge(DateTime(2008, 6, 15), today), isTrue);
    });

    test('one day short of 18 is not allowed', () {
      expect(isAtLeastAge(DateTime(2008, 6, 16), today), isFalse);
    });

    test('well over 18 is allowed', () {
      expect(isAtLeastAge(DateTime(1990), today), isTrue);
    });
  });

  group('isValidDisplayName', () {
    test('rejects empty and whitespace-only names', () {
      expect(isValidDisplayName(''), isFalse);
      expect(isValidDisplayName('   '), isFalse);
    });

    test('accepts up to 30 trimmed characters', () {
      expect(isValidDisplayName('  Ana  '), isTrue);
      expect(isValidDisplayName('a' * 30), isTrue);
      expect(isValidDisplayName('a' * 31), isFalse);
    });
  });
}
