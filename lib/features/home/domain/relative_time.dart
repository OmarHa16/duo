/// Coarse units for "updated 2 hours ago" style text.
enum RelativeUnit {
  /// Less than a minute ago, or in the future.
  justNow,

  /// Whole minutes.
  minutes,

  /// Whole hours.
  hours,

  /// Whole days.
  days,
}

/// How long ago something happened, in one [unit] with a [count].
class RelativeAge {
  /// Creates the age. [count] is 0 for [RelativeUnit.justNow].
  const RelativeAge(this.unit, this.count);

  /// The unit to show.
  final RelativeUnit unit;

  /// How many of [unit] have passed.
  final int count;
}

/// Describes how long ago [since] was, as seen from [now]. Times in the
/// future count as just now, which covers small clock differences.
RelativeAge relativeAge({required DateTime since, required DateTime now}) {
  final elapsed = now.difference(since);
  if (elapsed.isNegative || elapsed < const Duration(minutes: 1)) {
    return const RelativeAge(RelativeUnit.justNow, 0);
  }
  if (elapsed < const Duration(hours: 1)) {
    return RelativeAge(RelativeUnit.minutes, elapsed.inMinutes);
  }
  if (elapsed < const Duration(days: 1)) {
    return RelativeAge(RelativeUnit.hours, elapsed.inHours);
  }
  return RelativeAge(RelativeUnit.days, elapsed.inDays);
}
