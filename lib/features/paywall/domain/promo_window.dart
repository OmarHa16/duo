/// The launch-offer window (spec §2.9), read from Remote Config
/// (`promo_start_epoch`, `promo_duration_days`).
class PromoWindow {
  /// Creates a window that starts at [start] and lasts [duration].
  const PromoWindow({required this.start, required this.duration});

  /// When the offer begins.
  final DateTime start;

  /// How long the offer lasts.
  final Duration duration;

  /// When the offer ends.
  DateTime get end => start.add(duration);

  /// Whether the offer is running at [now].
  bool isActiveAt(DateTime now) => !now.isBefore(start) && now.isBefore(end);

  /// Time left at [now], or zero once the offer has ended.
  Duration remainingAt(DateTime now) {
    final left = end.difference(now);
    return left.isNegative ? Duration.zero : left;
  }
}

/// Builds a window from Remote Config values. Returns null when the start is
/// missing or the duration is not positive, so the promo stays hidden.
PromoWindow? promoWindowFrom({
  required int? startEpochSeconds,
  required int durationDays,
}) {
  if (startEpochSeconds == null || startEpochSeconds <= 0) return null;
  if (durationDays <= 0) return null;
  return PromoWindow(
    start: DateTime.fromMillisecondsSinceEpoch(
      startEpochSeconds * 1000,
      isUtc: true,
    ),
    duration: Duration(days: durationDays),
  );
}
