/// How long after a meetup's time the card still says it is time to meet up.
const Duration meetupStaleAfter = Duration(hours: 3);

/// True once [now] is more than [meetupStaleAfter] past the meetup time [at].
bool isMeetupStale({required DateTime at, required DateTime now}) =>
    now.isAfter(at.add(meetupStaleAfter));

/// Days, hours, minutes and seconds left until a meetup (spec §2.3).
class CountdownParts {
  /// Creates the parts. Each value is already within its unit's range.
  const CountdownParts({
    required this.days,
    required this.hours,
    required this.minutes,
    required this.seconds,
  });

  /// Whole days left.
  final int days;

  /// Hours within the day, 0 to 23.
  final int hours;

  /// Minutes within the hour, 0 to 59.
  final int minutes;

  /// Seconds within the minute, 0 to 59.
  final int seconds;
}

/// Splits [remaining] into countdown parts. A negative duration (a meetup
/// that has already started) counts as zero.
CountdownParts countdownParts(Duration remaining) {
  final totalSeconds = remaining.isNegative ? 0 : remaining.inSeconds;
  return CountdownParts(
    days: totalSeconds ~/ Duration.secondsPerDay,
    hours: (totalSeconds ~/ Duration.secondsPerHour) % 24,
    minutes: (totalSeconds ~/ Duration.secondsPerMinute) % 60,
    seconds: totalSeconds % Duration.secondsPerMinute,
  );
}
