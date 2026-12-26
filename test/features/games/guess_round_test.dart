import 'package:duo/features/games/data/guess_round_backend.dart';
import 'package:duo/features/games/data/in_memory_guess_round_backend.dart';
import 'package:duo/features/games/domain/guess_round.dart';
import 'package:flutter_test/flutter_test.dart';

const _answerer = 'uid-a';
const _guesser = 'uid-b';
const _couple = 'couple-1';
const _questions = [3, 7, 11, 19, 42];

GuessRound _round(GuessRoundStatus status, {List<int>? guesses}) {
  return GuessRound(
    status: status,
    invitedBy: _answerer,
    joined: const [_answerer, _guesser],
    questionIds: _questions,
    guesses: guesses,
  );
}

void main() {
  group('guessPhaseFor', () {
    test('no round means the idle invite screen for anyone', () {
      expect(guessPhaseFor(round: null, uid: _answerer), GuessPhase.idle);
    });

    test('the inviter waits in the lobby; the partner can join', () {
      final lobby = _round(GuessRoundStatus.lobby);
      expect(
        guessPhaseFor(round: lobby, uid: _answerer),
        GuessPhase.waitingForJoin,
      );
      expect(guessPhaseFor(round: lobby, uid: _guesser), GuessPhase.joinInvite);
    });

    test('answering splits the answerer from the waiting guesser', () {
      final answering = _round(GuessRoundStatus.answering);
      expect(
        guessPhaseFor(round: answering, uid: _answerer),
        GuessPhase.answering,
      );
      expect(
        guessPhaseFor(round: answering, uid: _guesser),
        GuessPhase.waitingForAnswers,
      );
    });

    test('guessing splits the waiting answerer from the guesser', () {
      final guessing = _round(GuessRoundStatus.guessing);
      expect(
        guessPhaseFor(round: guessing, uid: _answerer),
        GuessPhase.waitingForGuesses,
      );
      expect(
        guessPhaseFor(round: guessing, uid: _guesser),
        GuessPhase.guessing,
      );
    });

    test('done shows the result to both partners', () {
      final done = _round(
        GuessRoundStatus.done,
        guesses: const [1, 2, 3, 4, 5],
      );
      expect(guessPhaseFor(round: done, uid: _answerer), GuessPhase.result);
      expect(guessPhaseFor(round: done, uid: _guesser), GuessPhase.result);
    });
  });

  group('guessRoundScore', () {
    test('counts positions where the guess matches the answer', () {
      expect(guessRoundScore([1, 2, 3, 4, 5], [1, 0, 3, 0, 5]), 3);
    });

    test('a zero score when nothing matches', () {
      expect(guessRoundScore([1, 1, 1, 1, 1], [2, 2, 2, 2, 2]), 0);
    });
  });

  group('InMemoryGuessRoundBackend flow', () {
    late InMemoryGuessRoundBackend backend;

    setUp(() => backend = InMemoryGuessRoundBackend());

    test('runs invite, join, answers, guesses and reaches done', () async {
      await backend.invite(
        coupleId: _couple,
        uid: _answerer,
        questionIds: _questions,
      );
      await backend.join(coupleId: _couple, uid: _guesser);
      await backend.submitAnswers(
        coupleId: _couple,
        uid: _answerer,
        values: const [1, 2, 3, 4, 5],
      );
      await backend.submitGuesses(
        coupleId: _couple,
        uid: _guesser,
        values: const [1, 2, 0, 4, 0],
      );

      final round = await backend.watchRound(_couple).first;
      expect(round?.status, GuessRoundStatus.done);
      expect(round?.guesses, [1, 2, 0, 4, 0]);
    });

    test('refuses a second invite while a round is still open', () async {
      await backend.invite(
        coupleId: _couple,
        uid: _answerer,
        questionIds: _questions,
      );
      expect(
        () => backend.invite(
          coupleId: _couple,
          uid: _answerer,
          questionIds: _questions,
        ),
        throwsA(
          isA<GuessRoundException>().having(
            (e) => e.key,
            'key',
            'roundInProgress',
          ),
        ),
      );
    });

    test('the inviter cannot join their own invite', () async {
      await backend.invite(
        coupleId: _couple,
        uid: _answerer,
        questionIds: _questions,
      );
      expect(
        () => backend.join(coupleId: _couple, uid: _answerer),
        throwsA(isA<GuessRoundException>()),
      );
    });

    test('the answerer cannot submit guesses', () async {
      await backend.invite(
        coupleId: _couple,
        uid: _answerer,
        questionIds: _questions,
      );
      await backend.join(coupleId: _couple, uid: _guesser);
      await backend.submitAnswers(
        coupleId: _couple,
        uid: _answerer,
        values: const [1, 2, 3, 4, 5],
      );
      expect(
        () => backend.submitGuesses(
          coupleId: _couple,
          uid: _answerer,
          values: const [1, 2, 3, 4, 5],
        ),
        throwsA(isA<GuessRoundException>()),
      );
    });

    test('answers are readable by the answerer once submitted', () async {
      await backend.invite(
        coupleId: _couple,
        uid: _answerer,
        questionIds: _questions,
      );
      await backend.join(coupleId: _couple, uid: _guesser);
      await backend.submitAnswers(
        coupleId: _couple,
        uid: _answerer,
        values: const [1, 2, 3, 4, 5],
      );
      final answers = await backend
          .watchAnswers(coupleId: _couple, answererUid: _answerer)
          .first;
      expect(answers, [1, 2, 3, 4, 5]);
    });
  });
}
