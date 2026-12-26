// How a game is played: both partners on one phone, or each on their own phone.
// Pure Dart; the hub uses it to decide which choices to offer.

import 'package:duo/features/games/domain/game_state.dart';

/// Where the two partners are when they play.
enum GameMode {
  /// Both partners sit together and share one phone.
  together,

  /// The partners are apart and each plays on their own phone.
  longDistance,
}

/// The modes a game offers. Same Brain is played on two phones by design, so
/// it offers only [GameMode.longDistance].
List<GameMode> gameModesFor(GameId game) => switch (game) {
  GameId.sameBrain => const [GameMode.longDistance],
  _ => const [GameMode.together, GameMode.longDistance],
};

/// Whether [mode] of [game] can be played today. Long-distance play is built
/// game by game; until a game has it, its choice is shown as coming soon.
bool isGameModeReady(GameId game, GameMode mode) {
  if (mode == GameMode.together) return true;
  return game == GameId.sameBrain ||
      game == GameId.guessMyDay ||
      game == GameId.wouldYouRather ||
      game == GameId.twoTruths ||
      game == GameId.storyBuilder;
}
