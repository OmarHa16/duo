import 'package:duo/features/games/domain/story_round.dart';

/// A refused long-distance Story Builder action. [key] is the server error key.
class StoryException implements Exception {
  /// Creates the exception for [key].
  const StoryException(this.key);

  /// Machine-readable reason, matching the server's error messages.
  final String key;
}

/// The long-distance story for one couple.
///
/// The server checks turn order, the sentence rules and the offered options.
abstract interface class StoryBackend {
  /// Streams the couple's current story, or null when none has been started.
  Stream<StoryRound?> watchRound(String coupleId);

  /// Starts a story with [seedText] in [genre] and the first turn's [options].
  /// Refused with `roundInProgress` while a story is still being written.
  Future<void> startRound({
    required String coupleId,
    required String uid,
    required String seedText,
    required String genre,
    required List<String> options,
  });

  /// Plays the current turn: a typed [sentence], or the option at
  /// [branchIndex]. [nextOptions] are the next turn's choices, empty on the
  /// last turn.
  Future<void> playTurn({
    required String coupleId,
    required String uid,
    required List<String> nextOptions,
    String? sentence,
    int? branchIndex,
  });
}
