import 'dart:async';

import 'package:duo/features/games/data/guess_round_backend.dart';
import 'package:duo/features/games/domain/guess_round.dart';

/// In-memory long-distance Guess My Day. Applies the same rules as the
/// server, so tests and previews behave like the real round. One instance
/// holds one couple's round.
class InMemoryGuessRoundBackend implements GuessRoundBackend {
  GuessRound? _round;
  final Map<String, List<int>> _answers = {};
  final _changes = StreamController<void>.broadcast();

  void _set(GuessRound round) {
    _round = round;
    _changes.add(null);
  }

  Stream<T> _watch<T>(T Function() read) async* {
    yield read();
    await for (final _ in _changes.stream) {
      yield read();
    }
  }

  @override
  Stream<GuessRound?> watchRound(String coupleId) => _watch(() => _round);

  @override
  Stream<List<int>?> watchAnswers({
    required String coupleId,
    required String answererUid,
  }) => _watch(() => _answers[answererUid]);

  @override
  Future<void> invite({
    required String coupleId,
    required String uid,
    required List<int> questionIds,
  }) async {
    final current = _round;
    if (current != null && current.status != GuessRoundStatus.done) {
      throw const GuessRoundException('roundInProgress');
    }
    _answers.clear();
    _set(
      GuessRound(
        status: GuessRoundStatus.lobby,
        invitedBy: uid,
        joined: [uid],
        questionIds: questionIds,
      ),
    );
  }

  @override
  Future<void> join({required String coupleId, required String uid}) async {
    final current = _round;
    if (current == null) throw const GuessRoundException('noInvite');
    if (current.status != GuessRoundStatus.lobby) {
      throw const GuessRoundException('notInLobby');
    }
    if (current.invitedBy == uid) {
      throw const GuessRoundException('ownInvite');
    }
    _set(
      GuessRound(
        status: GuessRoundStatus.answering,
        invitedBy: current.invitedBy,
        joined: [...current.joined, uid],
        questionIds: current.questionIds,
      ),
    );
  }

  @override
  Future<void> submitAnswers({
    required String coupleId,
    required String uid,
    required List<int> values,
  }) async {
    final current = _round;
    if (current == null || current.status != GuessRoundStatus.answering) {
      throw const GuessRoundException('notAnswering');
    }
    if (current.invitedBy != uid) {
      throw const GuessRoundException('notAnswerer');
    }
    _answers[uid] = List.unmodifiable(values);
    _set(
      GuessRound(
        status: GuessRoundStatus.guessing,
        invitedBy: current.invitedBy,
        joined: current.joined,
        questionIds: current.questionIds,
      ),
    );
  }

  @override
  Future<void> submitGuesses({
    required String coupleId,
    required String uid,
    required List<int> values,
  }) async {
    final current = _round;
    if (current == null || current.status != GuessRoundStatus.guessing) {
      throw const GuessRoundException('notGuessing');
    }
    if (current.invitedBy == uid || !current.joined.contains(uid)) {
      throw const GuessRoundException('notGuesser');
    }
    _set(
      GuessRound(
        status: GuessRoundStatus.done,
        invitedBy: current.invitedBy,
        joined: current.joined,
        questionIds: current.questionIds,
        guesses: List.unmodifiable(values),
      ),
    );
  }
}
