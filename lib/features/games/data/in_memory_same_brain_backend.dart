import 'dart:async';

import 'package:duo/features/games/data/same_brain_backend.dart';
import 'package:duo/features/games/domain/same_brain.dart';
import 'package:duo/features/games/domain/same_brain_round.dart';

/// Test and offline backend for Same Brain. Applies the same rules as the
/// server callables, so widget tests exercise the real lobby logic.
class InMemorySameBrainBackend implements SameBrainBackend {
  /// Creates the backend. [now] supplies the clock for the lobby window.
  InMemorySameBrainBackend({DateTime Function()? now})
    : _now = now ?? DateTime.now;

  final DateTime Function() _now;
  final Map<String, SameBrainRound> _rounds = {};
  final StreamController<String> _changes = StreamController.broadcast();

  @override
  Stream<SameBrainRound?> watchRound(String coupleId) async* {
    yield _rounds[coupleId];
    await for (final changed in _changes.stream) {
      if (changed == coupleId) yield _rounds[coupleId];
    }
  }

  @override
  Future<void> invite({
    required String coupleId,
    required String uid,
    required List<int> questionIds,
  }) async {
    if (questionIds.length != sameBrainQuestionCount) {
      throw const SameBrainException('invalidQuestions');
    }
    final current = _rounds[coupleId];
    final now = _now();
    if (current != null &&
        current.status != SameBrainStatus.done &&
        (current.status == SameBrainStatus.playing ||
            current.isLobbyOpen(now))) {
      throw const SameBrainException('roundInProgress');
    }
    _store(
      coupleId,
      SameBrainRound(
        status: SameBrainStatus.lobby,
        invitedBy: uid,
        invitedAt: now,
        joined: [uid],
        questionIds: questionIds,
        answers: const {},
      ),
    );
  }

  @override
  Future<void> join({required String coupleId, required String uid}) async {
    final round = _rounds[coupleId];
    if (round == null) throw const SameBrainException('noInvite');
    if (round.status != SameBrainStatus.lobby) {
      throw const SameBrainException('notInLobby');
    }
    if (round.invitedBy == uid) throw const SameBrainException('ownInvite');
    if (round.hasJoined(uid)) throw const SameBrainException('alreadyJoined');
    if (!round.isLobbyOpen(_now())) {
      throw const SameBrainException('lobbyExpired');
    }
    _store(
      coupleId,
      SameBrainRound(
        status: SameBrainStatus.playing,
        invitedBy: round.invitedBy,
        invitedAt: round.invitedAt,
        joined: [...round.joined, uid],
        questionIds: round.questionIds,
        answers: const {},
      ),
    );
  }

  @override
  Future<void> submitPick({
    required String coupleId,
    required String uid,
    required int index,
    required int? pick,
  }) async {
    final round = _rounds[coupleId];
    if (round == null || round.status != SameBrainStatus.playing) {
      throw const SameBrainException('notPlaying');
    }
    if (!round.hasJoined(uid)) throw const SameBrainException('notMember');
    if (index < 0 || index >= round.questionIds.length) {
      throw const SameBrainException('invalidIndex');
    }
    if (pick != null && pick != 0 && pick != 1) {
      throw const SameBrainException('invalidPick');
    }
    if (round.hasAnswered(uid, index)) {
      throw const SameBrainException('alreadyAnswered');
    }

    final answers = {
      for (final entry in round.answers.entries) entry.key: {...entry.value},
    };
    answers[uid] = {...?answers[uid], index: pick};
    final next = SameBrainRound(
      status: SameBrainStatus.playing,
      invitedBy: round.invitedBy,
      invitedAt: round.invitedAt,
      joined: round.joined,
      questionIds: round.questionIds,
      answers: answers,
    );
    final finished = round.joined.every(
      (member) => List.generate(
        round.questionIds.length,
        (i) => i,
      ).every((i) => next.hasAnswered(member, i)),
    );
    _store(
      coupleId,
      finished
          ? SameBrainRound(
              status: SameBrainStatus.done,
              invitedBy: next.invitedBy,
              invitedAt: next.invitedAt,
              joined: next.joined,
              questionIds: next.questionIds,
              answers: next.answers,
            )
          : next,
    );
  }

  void _store(String coupleId, SameBrainRound round) {
    _rounds[coupleId] = round;
    _changes.add(coupleId);
  }
}
