import 'package:duo/features/games/domain/same_brain_round.dart';

/// A refused Same Brain action. [key] is the server error key, for example
/// `lobbyExpired`, so the screen can show the right message.
class SameBrainException implements Exception {
  /// Creates the exception for [key].
  const SameBrainException(this.key);

  /// Machine-readable reason, matching the server's error messages.
  final String key;
}

/// The real-time Same Brain lobby and rounds for one couple.
///
/// Writes go through callables, which check membership, the lobby window and
/// the answer rules on the server. Clients only read the round document.
abstract interface class SameBrainBackend {
  /// Streams the couple's current round, or null when none has been started.
  Stream<SameBrainRound?> watchRound(String coupleId);

  /// Sends an invite with [questionIds] and joins it as the inviter. Refused
  /// with `roundInProgress` while another round is still open.
  Future<void> invite({
    required String coupleId,
    required String uid,
    required List<int> questionIds,
  });

  /// Joins the partner's open invite. Refused with `lobbyExpired` after the
  /// five-minute window.
  Future<void> join({required String coupleId, required String uid});

  /// Records [uid]'s pick for question [index]. A null [pick] means the timer
  /// ran out. Each question can be answered once.
  Future<void> submitPick({
    required String coupleId,
    required String uid,
    required int index,
    required int? pick,
  });
}
