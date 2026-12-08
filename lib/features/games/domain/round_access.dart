/// How a couple may start a game round right now.
enum RoundAccess {
  /// The game's one lifetime free round has not been used yet.
  free,

  /// The couple unlocked today with rewarded ads.
  unlockedToday,

  /// Premium couples play without limits.
  premium,

  /// The couple must watch ads or upgrade before playing.
  needsUnlock,
}

/// Rewarded ads that unlock all games for one calendar day.
const int adsToUnlockDay = 3;

/// Decides how a round may start.
RoundAccess roundAccess({
  required bool freeRoundUsed,
  required bool dayUnlocked,
  required bool premium,
}) {
  if (premium) return RoundAccess.premium;
  if (!freeRoundUsed) return RoundAccess.free;
  if (dayUnlocked) return RoundAccess.unlockedToday;
  return RoundAccess.needsUnlock;
}

/// Ad count after one more rewarded ad, capped at [adsToUnlockDay].
int nextAdCount(int current) {
  final next = current + 1;
  return next > adsToUnlockDay ? adsToUnlockDay : next;
}

/// Whether [adCount] rewarded ads unlock the day.
bool isDayUnlocked(int adCount) => adCount >= adsToUnlockDay;

/// Local calendar key for daily resets, such as 2026-12-08.
String dayKey(DateTime now) {
  final month = now.month.toString().padLeft(2, '0');
  final day = now.day.toString().padLeft(2, '0');
  return '${now.year}-$month-$day';
}
