import 'package:duo/features/games/data/in_memory_tnl_backend.dart';
import 'package:duo/features/games/data/tnl_backend.dart';
import 'package:duo/features/games/domain/tnl_phase.dart';
import 'package:duo/features/games/domain/tnl_round.dart';
import 'package:flutter_test/flutter_test.dart';

const _me = 'me';
const _partner = 'partner';
const _couple = 'couple-1';
const _statements = [
  'I speak three languages',
  'I have been to Japan',
  'I can juggle',
];

TnlRound _round({
  required TnlStatus status,
  String writer = _me,
  int? guessed,
  int? lie,
}) => TnlRound(
  roundId: 'r1',
  status: status,
  writerUid: writer,
  statements: _statements,
  guessedIndex: guessed,
  lieIndex: lie,
);

void main() {
  group('phase', () {
    test('no round means write', () {
      expect(tnlPhaseFor(round: null, uid: _me), TnlPhase.write);
    });

    test('the writer waits while the partner guesses', () {
      expect(
        tnlPhaseFor(
          round: _round(status: TnlStatus.guessing),
          uid: _me,
        ),
        TnlPhase.waitingForGuess,
      );
    });

    test('the partner guesses', () {
      expect(
        tnlPhaseFor(
          round: _round(status: TnlStatus.guessing),
          uid: _partner,
        ),
        TnlPhase.guess,
      );
    });

    test('a done round reveals for both partners', () {
      final done = _round(status: TnlStatus.done, guessed: 1, lie: 1);
      expect(tnlPhaseFor(round: done, uid: _me), TnlPhase.reveal);
      expect(tnlPhaseFor(round: done, uid: _partner), TnlPhase.reveal);
    });
  });

  test('isCorrect is true only when the guess matches the lie', () {
    expect(
      _round(status: TnlStatus.done, guessed: 2, lie: 2).isCorrect,
      isTrue,
    );
    expect(
      _round(status: TnlStatus.done, guessed: 0, lie: 2).isCorrect,
      isFalse,
    );
    expect(_round(status: TnlStatus.guessing).isCorrect, isFalse);
  });

  test('status keys read back, unknown keys read as null', () {
    expect(TnlStatus.fromKey('guessing'), TnlStatus.guessing);
    expect(TnlStatus.fromKey('done'), TnlStatus.done);
    expect(TnlStatus.fromKey('lobby'), isNull);
    expect(TnlStatus.fromKey(null), isNull);
  });

  group('in-memory backend', () {
    late InMemoryTnlBackend backend;

    setUp(() => backend = InMemoryTnlBackend());

    test('a guess finishes the round and reveals the lie', () async {
      await backend.submit(
        coupleId: _couple,
        uid: _me,
        statements: _statements,
        lieIndex: 1,
      );
      await backend.guess(coupleId: _couple, uid: _partner, index: 1);
      final round = await backend.watchRound(_couple).first;
      expect(round?.status, TnlStatus.done);
      expect(round?.lieIndex, 1);
      expect(round?.isCorrect, isTrue);
    });

    test('the lie stays hidden until the guess is in', () async {
      await backend.submit(
        coupleId: _couple,
        uid: _me,
        statements: _statements,
        lieIndex: 2,
      );
      final round = await backend.watchRound(_couple).first;
      expect(round?.status, TnlStatus.guessing);
      expect(round?.lieIndex, isNull);
    });

    test('refuses a second round while one is waiting for its guess', () async {
      await backend.submit(
        coupleId: _couple,
        uid: _me,
        statements: _statements,
        lieIndex: 0,
      );
      expect(
        () => backend.submit(
          coupleId: _couple,
          uid: _partner,
          statements: _statements,
          lieIndex: 0,
        ),
        throwsA(
          isA<TnlException>().having((e) => e.key, 'key', 'roundInProgress'),
        ),
      );
    });

    test('refuses guessing your own round', () async {
      await backend.submit(
        coupleId: _couple,
        uid: _me,
        statements: _statements,
        lieIndex: 0,
      );
      expect(
        () => backend.guess(coupleId: _couple, uid: _me, index: 0),
        throwsA(isA<TnlException>().having((e) => e.key, 'key', 'ownRound')),
      );
    });

    test('a new round can start after the last one is done', () async {
      await backend.submit(
        coupleId: _couple,
        uid: _me,
        statements: _statements,
        lieIndex: 0,
      );
      await backend.guess(coupleId: _couple, uid: _partner, index: 0);
      await backend.submit(
        coupleId: _couple,
        uid: _partner,
        statements: _statements,
        lieIndex: 2,
      );
      final round = await backend.watchRound(_couple).first;
      expect(round?.writerUid, _partner);
      expect(round?.status, TnlStatus.guessing);
    });
  });
}
