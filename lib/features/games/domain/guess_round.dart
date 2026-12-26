// A long-distance Guess My Day round and what each partner should see. Pure
// Dart. The inviter is always the answerer; the partner is the guesser.

/// Where a round is in its life.
enum GuessRoundStatus {
  /// Invited; waiting for the partner to join.
  lobby('lobby'),

  /// Joined; the answerer is writing answers.
  answering('answering'),

  /// Answers are in; the guesser is guessing.
  guessing('guessing'),

  /// Guesses are in; both partners can see the score.
  done('done');

  GuessRoundStatus(this.key);

  /// The value stored in Firestore.
  final String key;

  /// Parses a stored status, or null for an unknown value.
  static GuessRoundStatus? fromKey(String? key) {
    for (final status in values) {
      if (status.key == key) return status;
    }
    return null;
  }
}

/// One long-distance Guess My Day round.
class GuessRound {
  /// Creates a round snapshot.
  const GuessRound({
    required this.status,
    required this.invitedBy,
    required this.joined,
    required this.questionIds,
    this.guesses,
  });

  /// Where the round is.
  final GuessRoundStatus status;

  /// The inviter, who is the answerer.
  final String invitedBy;

  /// Members who have joined (the inviter, then the partner).
  final List<String> joined;

  /// Indices into the question bank, one per question in the round.
  final List<int> questionIds;

  /// The guesser's guesses, once the round is done.
  final List<int>? guesses;
}

/// What one partner should see right now.
enum GuessPhase {
  /// No round yet: offer to invite the partner.
  idle,

  /// I invited; the partner has not joined yet.
  waitingForJoin,

  /// The partner invited me; offer to join.
  joinInvite,

  /// I am the answerer and need to answer.
  answering,

  /// I am the answerer and my answers are with the partner.
  waitingForGuesses,

  /// I am the guesser and the partner is still answering.
  waitingForAnswers,

  /// I am the guesser and need to guess.
  guessing,

  /// Both are done; show the score.
  result,
}

/// The screen a partner should see for [round] as [uid].
GuessPhase guessPhaseFor({required GuessRound? round, required String uid}) {
  if (round == null) return GuessPhase.idle;
  final isAnswerer = round.invitedBy == uid;
  return switch (round.status) {
    GuessRoundStatus.lobby =>
      isAnswerer ? GuessPhase.waitingForJoin : GuessPhase.joinInvite,
    GuessRoundStatus.answering =>
      isAnswerer ? GuessPhase.answering : GuessPhase.waitingForAnswers,
    GuessRoundStatus.guessing =>
      isAnswerer ? GuessPhase.waitingForGuesses : GuessPhase.guessing,
    GuessRoundStatus.done => GuessPhase.result,
  };
}

/// Number of questions where the guesser matched the answerer.
int guessRoundScore(List<int> answers, List<int> guesses) {
  var score = 0;
  for (var i = 0; i < answers.length && i < guesses.length; i++) {
    if (answers[i] == guesses[i]) score++;
  }
  return score;
}
