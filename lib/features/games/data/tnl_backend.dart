import 'package:duo/features/games/domain/tnl_round.dart';

/// A refused Two Truths & a Lie action. [key] is the server error key, for
/// example `roundInProgress`, so the screen can show the right message.
class TnlException implements Exception {
  /// Creates the exception for [key].
  const TnlException(this.key);

  /// Machine-readable reason, matching the server's error messages.
  final String key;
}

/// The long-distance Two Truths & a Lie round for one couple.
///
/// Writes go through callables, which check that the writer and guesser are
/// different partners and that no round is still waiting for its guess.
abstract interface class TnlBackend {
  /// Streams the couple's current round, or null when none has been written.
  Stream<TnlRound?> watchRound(String coupleId);

  /// Writes a round: three [statements] and the index of the lie.
  Future<void> submit({
    required String coupleId,
    required String uid,
    required List<String> statements,
    required int lieIndex,
  });

  /// Records the guesser's pick at [index].
  Future<void> guess({
    required String coupleId,
    required String uid,
    required int index,
  });
}
