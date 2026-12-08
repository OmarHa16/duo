import 'package:duo/features/games/data/games_backend.dart';
import 'package:duo/features/games/data/in_memory_games_backend.dart';
import 'package:duo/features/games/domain/game_state.dart';
import 'package:duo/features/games/domain/round_access.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('roundAccess', () {
    test('first round of a game is free', () {
      expect(
        roundAccess(freeRoundUsed: false, dayUnlocked: false, premium: false),
        RoundAccess.free,
      );
    });

    test('later rounds need the day unlocked', () {
      expect(
        roundAccess(freeRoundUsed: true, dayUnlocked: false, premium: false),
        RoundAccess.needsUnlock,
      );
    });

    test('an unlocked day allows rounds of every game', () {
      expect(
        roundAccess(freeRoundUsed: true, dayUnlocked: true, premium: false),
        RoundAccess.unlockedToday,
      );
    });

    test('premium plays without limits', () {
      expect(
        roundAccess(freeRoundUsed: true, dayUnlocked: false, premium: true),
        RoundAccess.premium,
      );
    });
  });

  group('ad unlock', () {
    test('three ads unlock the day and no more are counted', () {
      var count = 0;
      for (var i = 0; i < 5; i++) {
        count = nextAdCount(count);
      }
      expect(count, adsToUnlockDay);
      expect(isDayUnlocked(2), isFalse);
      expect(isDayUnlocked(3), isTrue);
    });
  });

  group('dayKey', () {
    test('formats the local date with zero padding', () {
      expect(dayKey(DateTime(2026, 3, 4, 23, 59)), '2026-03-04');
    });
  });

  group('GamesState', () {
    test('a game whose free round is used is locked until ads', () {
      const state = GamesState(freeRoundsUsed: {GameId.guessMyDay});
      expect(state.accessFor(GameId.guessMyDay), RoundAccess.needsUnlock);
      expect(state.accessFor(GameId.wouldYouRather), RoundAccess.free);
    });
  });

  group('InMemoryGamesBackend', () {
    const couple = 'c1';
    const day = '2026-12-08';

    test('the first round uses the free round for that game only', () async {
      final backend = InMemoryGamesBackend();
      await backend.startRound(
        coupleId: couple,
        uid: 'a',
        game: GameId.guessMyDay,
        day: day,
      );
      final state = await backend
          .watchGamesState(couple)
          .firstWhere((s) => s.freeRoundsUsed.isNotEmpty);
      expect(state.freeRoundsUsed, {GameId.guessMyDay});
    });

    test('a second round without ads is rejected', () async {
      final backend = InMemoryGamesBackend();
      await backend.startRound(
        coupleId: couple,
        uid: 'a',
        game: GameId.guessMyDay,
        day: day,
      );
      await expectLater(
        backend.startRound(
          coupleId: couple,
          uid: 'a',
          game: GameId.guessMyDay,
          day: day,
        ),
        throwsA(isA<RoundNotAllowedException>()),
      );
    });

    test('three ads let a second round start', () async {
      final backend = InMemoryGamesBackend();
      await backend.startRound(
        coupleId: couple,
        uid: 'a',
        game: GameId.wouldYouRather,
        day: day,
      );
      for (var i = 0; i < adsToUnlockDay; i++) {
        await backend.recordRewardedAd(coupleId: couple, day: day);
      }
      await backend.startRound(
        coupleId: couple,
        uid: 'a',
        game: GameId.guessMyDay,
        day: day,
      );
    });
  });
}
