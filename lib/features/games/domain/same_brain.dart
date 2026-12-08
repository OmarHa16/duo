// Same Brain: Synchronize rules (Section 4). Pure Dart.

/// Rapid-fire questions in one Same Brain round.
const int sameBrainQuestionCount = 10;

/// Time allowed per question, in whole seconds.
const int sameBrainSecondsPerQuestion = 10;

/// How long after an invite both partners may still join the lobby.
const Duration sameBrainLobbyWindow = Duration(minutes: 5);

/// Whether a player may still join a lobby invited at [invitedAt].
bool isInsideLobbyWindow({required DateTime invitedAt, required DateTime now}) {
  return !now.isAfter(invitedAt.add(sameBrainLobbyWindow));
}

/// Whether two answers match. An unanswered question (null, for example after
/// the timer ran out) never counts as a match.
bool isSameBrainMatch(int? mine, int? theirs) {
  return mine != null && theirs != null && mine == theirs;
}

/// Matches across a round, one entry per question. Lists must be the same
/// length; the caller guarantees that.
int countSameBrainMatches(List<int?> mine, List<int?> theirs) {
  var matches = 0;
  for (var i = 0; i < mine.length; i++) {
    if (isSameBrainMatch(mine[i], theirs[i])) matches++;
  }
  return matches;
}

/// The "Same Brain %" shown on the score card, rounded to the nearest whole
/// percent. Uses [sameBrainQuestionCount] as the denominator so a round with
/// timeouts scores lower.
int sameBrainPercent(int matches) {
  final clamped = matches.clamp(0, sameBrainQuestionCount);
  return (clamped * 100 / sameBrainQuestionCount).round();
}
