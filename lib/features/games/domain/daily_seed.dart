import 'dart:math';

import 'package:duo/features/games/domain/round_access.dart';

/// A seed for today's question picks. It changes every local calendar day,
/// so the questions refresh daily, and it is the same for everyone in one
/// couple, so both partners see the same set on the same day.
///
/// Uses FNV-1a rather than [String.hashCode], which is not stable across runs.
int dailySeed(String coupleId, String dayKey) {
  const offsetBasis = 0x811c9dc5;
  const prime = 0x01000193;
  const mask = 0x7fffffff;
  var hash = offsetBasis;
  for (final unit in '$coupleId|$dayKey'.codeUnits) {
    hash = ((hash ^ unit) * prime) & mask;
  }
  return hash;
}

/// Random source for today's round, seeded by the couple and the day.
Random dailyRandom({required String coupleId, required DateTime now}) =>
    Random(dailySeed(coupleId, dayKey(now)));
