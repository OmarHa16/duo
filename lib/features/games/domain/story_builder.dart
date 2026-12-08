// Co-op Story Builder rules (Section 4). Pure Dart.

/// Turns before a story is finished and can produce a story card.
const int storyBuilderTurnCount = 8;

/// Longest single sentence a partner may write, in characters.
const int storySentenceMaxLength = 200;

/// Story prompt genres.
enum StoryGenre {
  /// Romance.
  romance('romance'),

  /// Funny.
  funny('funny'),

  /// Sci-fi.
  sciFi('sci_fi'),

  /// Future us.
  futureUs('future_us'),

  /// Worst date.
  worstDate('worst_date');

  StoryGenre(this.key);

  /// Stable key used in content files.
  final String key;
}

/// One completed turn: who played it, and either a typed sentence or the
/// index of the pre-written branch option that was picked.
class StoryTurn {
  /// Creates a turn.
  const StoryTurn({required this.uid, required this.text});

  /// The player who took this turn.
  final String uid;

  /// The sentence that was added to the story.
  final String text;
}

/// Why a turn was refused.
enum StoryTurnError {
  /// It is not this player's turn.
  notYourTurn,

  /// The story already has [storyBuilderTurnCount] turns.
  storyComplete,

  /// The sentence is blank or too long.
  invalidSentence,

  /// The branch index is not one of the offered options.
  badBranch,
}

/// The state of a co-op story. Every change returns a new object.
class StoryBuilder {
  /// Creates a story for [players], who alternate turns, starting with the
  /// first player.
  StoryBuilder({
    required this.players,
    required this.genre,
    List<StoryTurn> turns = const [],
  }) : turns = List.unmodifiable(turns);

  /// The two partners' uids, in turn order.
  final List<String> players;

  /// The genre the seed was drawn from.
  final StoryGenre genre;

  /// Completed turns, oldest first.
  final List<StoryTurn> turns;

  /// Whether all turns have been played.
  bool get isComplete => turns.length >= storyBuilderTurnCount;

  /// The uid whose turn it is, or null when the story is complete.
  String? get currentTurnUid {
    if (isComplete) return null;
    return players[turns.length % players.length];
  }

  /// Plays a turn for [uid]. Returns `(story, null)` on success, or
  /// `(null, error)` with the reason the turn was refused.
  ///
  /// [branchOptions] are the three pre-written choices shown this turn. When
  /// [branchIndex] is set, that option is used as the sentence; otherwise
  /// [sentence] is used.
  (StoryBuilder?, StoryTurnError?) play({
    required String uid,
    String? sentence,
    int? branchIndex,
    List<String> branchOptions = const [],
  }) {
    if (isComplete) return (null, StoryTurnError.storyComplete);
    if (uid != currentTurnUid) return (null, StoryTurnError.notYourTurn);

    final String text;
    if (branchIndex != null) {
      if (branchIndex < 0 || branchIndex >= branchOptions.length) {
        return (null, StoryTurnError.badBranch);
      }
      text = branchOptions[branchIndex];
    } else {
      final trimmed = (sentence ?? '').trim();
      if (trimmed.isEmpty || trimmed.length > storySentenceMaxLength) {
        return (null, StoryTurnError.invalidSentence);
      }
      text = trimmed;
    }

    final next = StoryBuilder(
      players: players,
      genre: genre,
      turns: [
        ...turns,
        StoryTurn(uid: uid, text: text),
      ],
    );
    return (next, null);
  }
}
