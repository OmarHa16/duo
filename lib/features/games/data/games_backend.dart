import 'package:duo/features/games/domain/game_state.dart';

/// Thrown when a round is started without access.
class RoundNotAllowedException implements Exception {
  /// Creates the exception for [game].
  const RoundNotAllowedException(this.game);

  /// The game that could not be started.
  final GameId game;
}

/// Play state and round control for the games hub.
abstract interface class GamesBackend {
  /// Streams the couple's play state (free rounds, ads today, premium).
  Stream<GamesState> watchGamesState(String coupleId);

  /// Records one rewarded ad watched on [day] and returns the new count for
  /// that day. Dev builds use a mock ad.
  Future<int> recordRewardedAd({required String coupleId, required String day});

  /// Starts a round of [game]. Consumes the free round when that is the
  /// access used. Throws [RoundNotAllowedException] when locked.
  Future<void> startRound({
    required String coupleId,
    required String uid,
    required GameId game,
    required String day,
  });
}
