import 'package:duo/features/games/domain/wyr_round.dart';

/// A refused Would You Rather action. [key] is the server error key, for
/// example `lobbyExpired`, so the screen can show the right message.
class WyrException implements Exception {
  /// Creates the exception for [key].
  const WyrException(this.key);

  /// Machine-readable reason, matching the server's error messages.
  final String key;
}

/// The long-distance Would You Rather lobby and round for one couple.
///
/// Writes go through callables, which check membership, the lobby window and
/// the pick rules on the server.
abstract interface class WyrBackend {
  /// Streams the couple's current round, or null when none has been started.
  Stream<WyrRound?> watchRound(String coupleId);

  /// Streams [uid]'s own picks for [roundId], keyed by card index. Each
  /// partner can read only their own picks until the round is done.
  Stream<Map<int, int>> watchMyPicks({
    required String coupleId,
    required String roundId,
    required String uid,
  });

  /// Sends an invite with [cardIds] and joins it as the inviter. Refused with
  /// `roundInProgress` while another round is still open.
  Future<void> invite({
    required String coupleId,
    required String uid,
    required List<String> cardIds,
  });

  /// Joins the partner's open invite. Refused with `lobbyExpired` after the
  /// window.
  Future<void> join({required String coupleId, required String uid});

  /// Records [uid]'s pick for card [index]: 0 for option A, 1 for option B.
  Future<void> submitPick({
    required String coupleId,
    required String uid,
    required int index,
    required int choice,
  });
}
