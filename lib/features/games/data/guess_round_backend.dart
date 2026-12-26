import 'package:duo/features/games/domain/guess_round.dart';

/// A refused long-distance Guess My Day action. [key] is the server error key.
class GuessRoundException implements Exception {
  /// Creates the exception for [key].
  const GuessRoundException(this.key);

  /// Machine-readable reason, matching the server's error messages.
  final String key;
}

/// The long-distance Guess My Day round for one couple.
///
/// Writes go through callables, which check who may act and when. Clients only
/// read the round document and, after the round is done, both answer sets.
abstract interface class GuessRoundBackend {
  /// Streams the couple's current round, or null when none has started.
  Stream<GuessRound?> watchRound(String coupleId);

  /// Streams the answers [answererUid] submitted this round, or null until
  /// they are readable (the answerer always can; the guesser only once done).
  Stream<List<int>?> watchAnswers({
    required String coupleId,
    required String answererUid,
  });

  /// Starts a round with [questionIds] and notifies the partner.
  Future<void> invite({
    required String coupleId,
    required String uid,
    required List<int> questionIds,
  });

  /// Joins the partner's open invite as the guesser.
  Future<void> join({required String coupleId, required String uid});

  /// The answerer submits all five answers at once.
  Future<void> submitAnswers({
    required String coupleId,
    required String uid,
    required List<int> values,
  });

  /// The guesser submits all five guesses at once. The round is then done.
  Future<void> submitGuesses({
    required String coupleId,
    required String uid,
    required List<int> values,
  });
}
