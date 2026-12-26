import 'package:duo/features/home/domain/countdown.dart';
import 'package:duo/features/home/domain/relative_time.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('countdownParts', () {
    test('splits a duration into days, hours, minutes and seconds', () {
      final parts = countdownParts(
        const Duration(days: 1, hours: 2, minutes: 3, seconds: 4),
      );

      expect(parts.days, 1);
      expect(parts.hours, 2);
      expect(parts.minutes, 3);
      expect(parts.seconds, 4);
    });

    test('keeps hours, minutes and seconds within their ranges', () {
      final parts = countdownParts(const Duration(hours: 25, minutes: 61));

      expect(parts.days, 1);
      expect(parts.hours, 2);
      expect(parts.minutes, 1);
      expect(parts.seconds, 0);
    });

    test('counts a negative duration as zero', () {
      final parts = countdownParts(const Duration(hours: -3));

      expect(parts.days, 0);
      expect(parts.hours, 0);
      expect(parts.minutes, 0);
      expect(parts.seconds, 0);
    });
  });

  group('isMeetupStale', () {
    final meetupAt = DateTime(2026, 6, 1, 19);

    test('is false while the meetup is still upcoming', () {
      expect(
        isMeetupStale(
          at: meetupAt,
          now: meetupAt.subtract(const Duration(hours: 1)),
        ),
        isFalse,
      );
    });

    test('is false within the grace window after the meetup starts', () {
      expect(
        isMeetupStale(
          at: meetupAt,
          now: meetupAt.add(const Duration(hours: 2)),
        ),
        isFalse,
      );
    });

    test('is true once the grace window has passed', () {
      expect(
        isMeetupStale(
          at: meetupAt,
          now: meetupAt.add(const Duration(hours: 4)),
        ),
        isTrue,
      );
    });
  });

  group('relativeAge', () {
    final now = DateTime(2026, 6, 1, 12);

    test('reads anything under a minute as just now', () {
      final age = relativeAge(
        since: now.subtract(const Duration(seconds: 40)),
        now: now,
      );

      expect(age.unit, RelativeUnit.justNow);
    });

    test('counts whole minutes under an hour', () {
      final age = relativeAge(
        since: now.subtract(const Duration(minutes: 42)),
        now: now,
      );

      expect(age.unit, RelativeUnit.minutes);
      expect(age.count, 42);
    });

    test('counts whole hours under a day', () {
      final age = relativeAge(
        since: now.subtract(const Duration(hours: 2, minutes: 30)),
        now: now,
      );

      expect(age.unit, RelativeUnit.hours);
      expect(age.count, 2);
    });

    test('counts whole days from a day on', () {
      final age = relativeAge(
        since: now.subtract(const Duration(days: 3, hours: 5)),
        now: now,
      );

      expect(age.unit, RelativeUnit.days);
      expect(age.count, 3);
    });

    test('treats a future timestamp as just now', () {
      final age = relativeAge(
        since: now.add(const Duration(minutes: 5)),
        now: now,
      );

      expect(age.unit, RelativeUnit.justNow);
    });
  });
}
