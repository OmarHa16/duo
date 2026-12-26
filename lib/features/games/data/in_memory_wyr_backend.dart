import 'dart:async';

import 'package:duo/features/games/data/wyr_backend.dart';
import 'package:duo/features/games/domain/wyr_round.dart';

/// Test and offline backend for long-distance Would You Rather. Applies the
/// same rules as the server callables, so tests exercise the real flow.
class InMemoryWyrBackend implements WyrBackend {
  /// Creates the backend. [now] supplies the clock for the lobby window.
  InMemoryWyrBackend({DateTime Function()? now}) : _now = now ?? DateTime.now;

  final DateTime Function() _now;
  final Map<String, WyrRound> _rounds = {};

  /// Picks per couple, per round id, per uid, keyed by card index.
  final Map<String, Map<String, Map<String, Map<int, int>>>> _picks = {};
  final StreamController<String> _changes = StreamController.broadcast();
  int _roundCount = 0;

  @override
  Stream<WyrRound?> watchRound(String coupleId) async* {
    yield _rounds[coupleId];
    await for (final changed in _changes.stream) {
      if (changed == coupleId) yield _rounds[coupleId];
    }
  }

  @override
  Stream<Map<int, int>> watchMyPicks({
    required String coupleId,
    required String roundId,
    required String uid,
  }) async* {
    yield _myPicks(coupleId, roundId, uid);
    await for (final changed in _changes.stream) {
      if (changed == coupleId) yield _myPicks(coupleId, roundId, uid);
    }
  }

  Map<int, int> _myPicks(String coupleId, String roundId, String uid) =>
      _picks[coupleId]?[roundId]?[uid] ?? const {};

  @override
  Future<void> invite({
    required String coupleId,
    required String uid,
    required List<String> cardIds,
  }) async {
    if (cardIds.length != wyrCardCount) {
      throw const WyrException('invalidCards');
    }
    final current = _rounds[coupleId];
    final now = _now();
    if (current != null &&
        current.status != WyrStatus.done &&
        (current.status == WyrStatus.playing || current.isLobbyOpen(now))) {
      throw const WyrException('roundInProgress');
    }
    _roundCount++;
    _store(
      coupleId,
      WyrRound(
        roundId: 'round-$_roundCount',
        status: WyrStatus.lobby,
        invitedBy: uid,
        invitedAt: now,
        joined: [uid],
        cardIds: cardIds,
        picks: const {},
      ),
    );
  }

  @override
  Future<void> join({required String coupleId, required String uid}) async {
    final round = _rounds[coupleId];
    if (round == null) throw const WyrException('noInvite');
    if (round.status != WyrStatus.lobby) {
      throw const WyrException('notInLobby');
    }
    if (round.invitedBy == uid) throw const WyrException('ownInvite');
    if (round.hasJoined(uid)) throw const WyrException('alreadyJoined');
    if (!round.isLobbyOpen(_now())) throw const WyrException('lobbyExpired');
    _store(
      coupleId,
      WyrRound(
        roundId: round.roundId,
        status: WyrStatus.playing,
        invitedBy: round.invitedBy,
        invitedAt: round.invitedAt,
        joined: [...round.joined, uid],
        cardIds: round.cardIds,
        picks: const {},
      ),
    );
  }

  @override
  Future<void> submitPick({
    required String coupleId,
    required String uid,
    required int index,
    required int choice,
  }) async {
    final round = _rounds[coupleId];
    if (round == null || round.status != WyrStatus.playing) {
      throw const WyrException('notPlaying');
    }
    if (!round.hasJoined(uid)) throw const WyrException('notMember');
    if (index < 0 || index >= round.cardIds.length) {
      throw const WyrException('invalidIndex');
    }
    if (choice != 0 && choice != 1) throw const WyrException('invalidChoice');

    final roundPicks = _picks
        .putIfAbsent(coupleId, () => {})
        .putIfAbsent(round.roundId, () => {});
    final mine = roundPicks.putIfAbsent(uid, () => {});
    if (mine.containsKey(index)) throw const WyrException('alreadyAnswered');
    mine[index] = choice;

    final complete = round.joined.every(
      (member) => (roundPicks[member]?.length ?? 0) >= round.cardIds.length,
    );
    if (complete) {
      _store(
        coupleId,
        WyrRound(
          roundId: round.roundId,
          status: WyrStatus.done,
          invitedBy: round.invitedBy,
          invitedAt: round.invitedAt,
          joined: round.joined,
          cardIds: round.cardIds,
          picks: {
            for (final member in round.joined)
              member: roundPicks[member] ?? const {},
          },
        ),
      );
    } else {
      _changes.add(coupleId);
    }
  }

  void _store(String coupleId, WyrRound round) {
    _rounds[coupleId] = round;
    _changes.add(coupleId);
  }
}
