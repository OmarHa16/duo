import 'package:duo/core/config/clock.dart';
import 'package:duo/core/localization/app_locale_controller.dart';
import 'package:duo/features/games/data/content_repository.dart';
import 'package:duo/features/games/data/games_backend.dart';
import 'package:duo/features/games/data/guess_round_backend.dart';
import 'package:duo/features/games/data/in_memory_games_backend.dart';
import 'package:duo/features/games/data/in_memory_guess_round_backend.dart';
import 'package:duo/features/games/data/in_memory_same_brain_backend.dart';
import 'package:duo/features/games/data/in_memory_story_backend.dart';
import 'package:duo/features/games/data/in_memory_tnl_backend.dart';
import 'package:duo/features/games/data/in_memory_wyr_backend.dart';
import 'package:duo/features/games/data/same_brain_backend.dart';
import 'package:duo/features/games/data/story_backend.dart';
import 'package:duo/features/games/data/tnl_backend.dart';
import 'package:duo/features/games/data/wyr_backend.dart';
import 'package:duo/features/games/domain/game_state.dart';
import 'package:duo/features/games/domain/guess_round.dart';
import 'package:duo/features/games/domain/same_brain_question.dart';
import 'package:duo/features/games/domain/same_brain_round.dart';
import 'package:duo/features/games/domain/story_round.dart';
import 'package:duo/features/games/domain/tnl_round.dart';
import 'package:duo/features/games/domain/wyr_round.dart';
import 'package:duo/features/home/application/home_providers.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Games backend. Still in memory until the Firebase games callables ship.
final gamesBackendProvider = Provider<GamesBackend>(
  (ref) => InMemoryGamesBackend(now: ref.watch(clockProvider)),
);

/// The couple's play state, live.
final gamesStateProvider = StreamProvider<GamesState>((ref) {
  final coupleId = ref.watch(coupleIdProvider);
  if (coupleId == null) return Stream.value(const GamesState());
  return ref.watch(gamesBackendProvider).watchGamesState(coupleId);
});

/// Both content banks in the active language.
final gamesContentProvider = FutureProvider<GamesContent>((ref) {
  final locale = ref.watch(appLocaleProvider);
  return loadGamesContent(rootBundle, locale.languageCode);
});

/// Same Brain lobby and rounds. Bootstrap swaps in the Firebase backend.
final sameBrainBackendProvider = Provider<SameBrainBackend>(
  (ref) => InMemorySameBrainBackend(now: ref.watch(clockProvider)),
);

/// The couple's current Same Brain round, live. Null when none has started.
final sameBrainRoundProvider = StreamProvider<SameBrainRound?>((ref) {
  final coupleId = ref.watch(coupleIdProvider);
  if (coupleId == null) return Stream.value(null);
  return ref.watch(sameBrainBackendProvider).watchRound(coupleId);
});

/// The Same Brain question bank in the active language.
final sameBrainQuestionsProvider = FutureProvider<List<SameBrainQuestion>>((
  ref,
) {
  final locale = ref.watch(appLocaleProvider);
  return loadSameBrainQuestions(rootBundle, locale.languageCode);
});

/// Long-distance Would You Rather. Bootstrap swaps in the Firebase backend.
final wyrBackendProvider = Provider<WyrBackend>(
  (ref) => InMemoryWyrBackend(now: ref.watch(clockProvider)),
);

/// Long-distance Two Truths & a Lie backend. Bootstrap swaps in Firebase.
final tnlBackendProvider = Provider<TnlBackend>((ref) => InMemoryTnlBackend());

/// Long-distance Story Builder backend. Bootstrap swaps in Firebase.
final storyBackendProvider = Provider<StoryBackend>(
  (ref) => InMemoryStoryBackend(),
);

/// The couple's current long-distance story, or null when none exists.
final storyRoundProvider = StreamProvider<StoryRound?>((ref) {
  final coupleId = ref.watch(coupleIdProvider);
  if (coupleId == null) return Stream.value(null);
  return ref.watch(storyBackendProvider).watchRound(coupleId);
});

/// The couple's current Two Truths & a Lie round, or null when none exists.
final tnlRoundProvider = StreamProvider<TnlRound?>((ref) {
  final coupleId = ref.watch(coupleIdProvider);
  if (coupleId == null) return Stream.value(null);
  return ref.watch(tnlBackendProvider).watchRound(coupleId);
});

/// The couple's current Would You Rather round, live. Null when none started.
final wyrRoundProvider = StreamProvider<WyrRound?>((ref) {
  final coupleId = ref.watch(coupleIdProvider);
  if (coupleId == null) return Stream.value(null);
  return ref.watch(wyrBackendProvider).watchRound(coupleId);
});

/// My own picks in the current Would You Rather round, keyed by card index.
final wyrMyPicksProvider = StreamProvider<Map<int, int>>((ref) {
  final coupleId = ref.watch(coupleIdProvider);
  final uid = ref.watch(selfUidProvider);
  final roundId = ref.watch(
    wyrRoundProvider.select((round) => round.value?.roundId),
  );
  if (coupleId == null || uid == null || roundId == null) {
    return Stream.value(const {});
  }
  return ref
      .watch(wyrBackendProvider)
      .watchMyPicks(coupleId: coupleId, roundId: roundId, uid: uid);
});

/// Long-distance Guess My Day. Bootstrap swaps in the Firebase backend.
final guessRoundBackendProvider = Provider<GuessRoundBackend>(
  (ref) => InMemoryGuessRoundBackend(),
);

/// The couple's current long-distance Guess My Day round, live.
final guessRoundProvider = StreamProvider<GuessRound?>((ref) {
  final coupleId = ref.watch(coupleIdProvider);
  if (coupleId == null) return Stream.value(null);
  return ref.watch(guessRoundBackendProvider).watchRound(coupleId);
});

/// The answers the answerer gave this round, or null until readable.
///
/// Only subscribes once the round is done. The guesser's read is refused
/// before then, and that refusal ends the listener. Re-watching the round
/// status here means a new round always opens a fresh listener instead of
/// keeping a stale value from an earlier round.
final guessAnswersProvider = StreamProvider.family<List<int>?, String>((
  ref,
  answererUid,
) {
  final coupleId = ref.watch(coupleIdProvider);
  final status = ref.watch(
    guessRoundProvider.select((round) => round.value?.status),
  );
  if (coupleId == null || status != GuessRoundStatus.done) {
    return Stream.value(null);
  }
  return ref
      .watch(guessRoundBackendProvider)
      .watchAnswers(coupleId: coupleId, answererUid: answererUid);
});
