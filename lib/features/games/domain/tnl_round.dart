// Two Truths & a Lie, long distance: one round as the server stores it.
// Pure Dart.

/// Where a round is.
enum TnlStatus {
  /// Waiting for the guesser to pick the lie.
  guessing,

  /// The guess is in and the lie is revealed.
  done;

  /// Reads a stored status, or null when it is unknown.
  static TnlStatus? fromKey(String? key) => switch (key) {
    'guessing' => TnlStatus.guessing,
    'done' => TnlStatus.done,
    _ => null,
  };
}

/// One Two Truths & a Lie round for a couple.
class TnlRound {
  /// Creates a round.
  const TnlRound({
    required this.roundId,
    required this.status,
    required this.writerUid,
    required this.statements,
    this.guessedIndex,
    this.lieIndex,
  });

  /// Identifies the round, so a stale guess cannot land on a newer one.
  final String roundId;

  /// Whether the round is waiting for a guess or finished.
  final TnlStatus status;

  /// The partner who wrote the statements.
  final String writerUid;

  /// The three statements, in the order shown to the guesser.
  final List<String> statements;

  /// The guesser's pick. Set once the round is done.
  final int? guessedIndex;

  /// The index of the lie. Set once the round is done.
  final int? lieIndex;

  /// True when the guess matched the lie. False until the round is done.
  bool get isCorrect => guessedIndex != null && guessedIndex == lieIndex;
}
