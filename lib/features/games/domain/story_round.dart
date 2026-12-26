// Long-distance Story Builder: one story as the server stores it. Pure Dart.

/// One written or chosen line, with who wrote it.
class StoryRoundTurn {
  /// Creates a turn.
  const StoryRoundTurn({required this.uid, required this.text});

  /// The partner who took this turn.
  final String uid;

  /// The line added to the story.
  final String text;
}

/// Whether a story is still being written or finished.
enum StoryRoundStatus {
  /// Turns are still being played.
  playing,

  /// All turns are played.
  done;

  /// Reads a stored status, or null when unknown.
  static StoryRoundStatus? fromKey(String? key) => switch (key) {
    'playing' => StoryRoundStatus.playing,
    'done' => StoryRoundStatus.done,
    _ => null,
  };
}

/// One long-distance story for a couple.
class StoryRound {
  /// Creates a round.
  const StoryRound({
    required this.roundId,
    required this.status,
    required this.players,
    required this.seedText,
    required this.options,
    required this.turns,
  });

  /// Identifies the story.
  final String roundId;

  /// Whether the story is being written or finished.
  final StoryRoundStatus status;

  /// The two partners' uids, in turn order.
  final List<String> players;

  /// The opening line.
  final String seedText;

  /// The three choices offered on the current turn. Empty once done.
  final List<String> options;

  /// Lines written so far, oldest first.
  final List<StoryRoundTurn> turns;
}
