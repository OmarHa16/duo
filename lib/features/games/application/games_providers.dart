import 'package:duo/core/config/clock.dart';
import 'package:duo/core/localization/app_locale_controller.dart';
import 'package:duo/features/games/data/content_repository.dart';
import 'package:duo/features/games/data/games_backend.dart';
import 'package:duo/features/games/data/in_memory_games_backend.dart';
import 'package:duo/features/games/data/in_memory_same_brain_backend.dart';
import 'package:duo/features/games/data/same_brain_backend.dart';
import 'package:duo/features/games/domain/game_state.dart';
import 'package:duo/features/games/domain/same_brain_question.dart';
import 'package:duo/features/games/domain/same_brain_round.dart';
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
