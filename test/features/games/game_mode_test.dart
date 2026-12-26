import 'package:duo/features/games/domain/game_mode.dart';
import 'package:duo/features/games/domain/game_state.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('gameModesFor', () {
    test('Same Brain offers only long distance', () {
      expect(gameModesFor(GameId.sameBrain), [GameMode.longDistance]);
    });

    test('the other games offer together and long distance', () {
      for (final game in GameId.values.where((g) => g != GameId.sameBrain)) {
        expect(gameModesFor(game), [
          GameMode.together,
          GameMode.longDistance,
        ], reason: game.name);
      }
    });
  });

  group('isGameModeReady', () {
    test('together is always ready', () {
      for (final game in GameId.values) {
        expect(
          isGameModeReady(game, GameMode.together),
          isTrue,
          reason: game.name,
        );
      }
    });

    test('long distance is ready for the five built games', () {
      for (final game in GameId.values) {
        expect(
          isGameModeReady(game, GameMode.longDistance),
          game == GameId.sameBrain ||
              game == GameId.guessMyDay ||
              game == GameId.wouldYouRather ||
              game == GameId.twoTruths ||
              game == GameId.storyBuilder,
          reason: game.name,
        );
      }
    });
  });
}
