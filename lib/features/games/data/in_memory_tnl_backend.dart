import 'dart:async';

import 'package:duo/features/games/data/tnl_backend.dart';
import 'package:duo/features/games/domain/tnl_round.dart';

/// Test and offline backend. It mirrors the server rules: one round at a time,
/// no guessing your own round, and the lie is kept back until the guess.
class InMemoryTnlBackend implements TnlBackend {
  TnlRound? _round;
  int _lieIndex = 0;
  int _counter = 0;
  final StreamController<TnlRound?> _changes =
      StreamController<TnlRound?>.broadcast();

  @override
  Stream<TnlRound?> watchRound(String coupleId) async* {
    yield _round;
    yield* _changes.stream;
  }

  @override
  Future<void> submit({
    required String coupleId,
    required String uid,
    required List<String> statements,
    required int lieIndex,
  }) async {
    if (_round?.status == TnlStatus.guessing) {
      throw const TnlException('roundInProgress');
    }
    _counter++;
    _lieIndex = lieIndex;
    _round = TnlRound(
      roundId: 'round-$_counter',
      status: TnlStatus.guessing,
      writerUid: uid,
      statements: List.unmodifiable([for (final s in statements) s.trim()]),
    );
    _changes.add(_round);
  }

  @override
  Future<void> guess({
    required String coupleId,
    required String uid,
    required int index,
  }) async {
    final round = _round;
    if (round == null || round.status != TnlStatus.guessing) {
      throw const TnlException('notGuessing');
    }
    if (round.writerUid == uid) {
      throw const TnlException('ownRound');
    }
    _round = TnlRound(
      roundId: round.roundId,
      status: TnlStatus.done,
      writerUid: round.writerUid,
      statements: round.statements,
      guessedIndex: index,
      lieIndex: _lieIndex,
    );
    _changes.add(_round);
  }
}
