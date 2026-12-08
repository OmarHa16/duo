import 'dart:async';

import 'package:duo/features/games/data/games_backend.dart';
import 'package:duo/features/games/domain/game_state.dart';
import 'package:duo/features/games/domain/round_access.dart';

/// Test and offline backend that keeps play state in memory.
class InMemoryGamesBackend implements GamesBackend {
  /// Creates the backend. [now] supplies the clock used for the "today"
  /// snapshot, so tests can pin it.
  InMemoryGamesBackend({DateTime Function()? now}) : _now = now ?? DateTime.now;

  final DateTime Function() _now;
  final Map<String, Set<GameId>> _freeUsed = {};
  final Map<String, Map<String, int>> _adsByDay = {};
  final Map<String, bool> _premium = {};
  final StreamController<String> _changes = StreamController.broadcast();

  /// Marks a couple as premium (for tests and dev toggles).
  void setPremium(String coupleId, {required bool premium}) {
    _premium[coupleId] = premium;
    _changes.add(coupleId);
  }

  GamesState _read(String coupleId) {
    final day = dayKey(_now());
    return GamesState(
      freeRoundsUsed: _freeUsed[coupleId] ?? const {},
      adCountToday: _adsByDay[coupleId]?[day] ?? 0,
      premium: _premium[coupleId] ?? false,
    );
  }

  @override
  Stream<GamesState> watchGamesState(String coupleId) async* {
    yield _read(coupleId);
    await for (final changed in _changes.stream) {
      if (changed == coupleId) yield _read(coupleId);
    }
  }

  @override
  Future<int> recordRewardedAd({
    required String coupleId,
    required String day,
  }) async {
    final days = _adsByDay.putIfAbsent(coupleId, () => {});
    final next = nextAdCount(days[day] ?? 0);
    days[day] = next;
    _changes.add(coupleId);
    return next;
  }

  @override
  Future<void> startRound({
    required String coupleId,
    required String uid,
    required GameId game,
    required String day,
  }) async {
    final access = _read(coupleId).accessFor(game);
    if (access == RoundAccess.needsUnlock) {
      throw RoundNotAllowedException(game);
    }
    if (access == RoundAccess.free) {
      _freeUsed.putIfAbsent(coupleId, () => {}).add(game);
      _changes.add(coupleId);
    }
  }
}
