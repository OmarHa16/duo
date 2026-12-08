import 'package:duo/features/games/domain/round_access.dart';

/// The games a couple can play.
enum GameId {
  /// Guess My Day: one partner answers, the other guesses.
  guessMyDay('guess_my_day'),

  /// Would You Rather: both answer, then compare.
  wouldYouRather('would_you_rather'),

  /// Two Truths & a Lie: one partner hides the lie, the other finds it.
  twoTruths('two_truths'),

  /// Co-op Story Builder: partners take turns writing a story.
  storyBuilder('story_builder'),

  /// Same Brain: both partners answer the same rapid questions live.
  sameBrain('same_brain');

  GameId(this.key);

  /// Stable key used in storage and content files.
  final String key;
}

/// What the games hub needs to know about the couple's play state.
class GamesState {
  /// Creates a snapshot of the couple's play state.
  const GamesState({
    this.freeRoundsUsed = const {},
    this.adCountToday = 0,
    this.premium = false,
  });

  /// Games whose lifetime free round has been used.
  final Set<GameId> freeRoundsUsed;

  /// Rewarded ads watched today.
  final int adCountToday;

  /// Whether the couple has premium.
  final bool premium;

  /// Whether today is unlocked by ads.
  bool get dayUnlocked => isDayUnlocked(adCountToday);

  /// How [game] may be started right now.
  RoundAccess accessFor(GameId game) => roundAccess(
    freeRoundUsed: freeRoundsUsed.contains(game),
    dayUnlocked: dayUnlocked,
    premium: premium,
  );
}
