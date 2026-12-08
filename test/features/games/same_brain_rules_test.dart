import 'package:duo/features/games/data/content_repository.dart';
import 'package:duo/features/games/data/in_memory_same_brain_backend.dart';
import 'package:duo/features/games/data/same_brain_backend.dart';
import 'package:duo/features/games/domain/same_brain_phase.dart';
import 'package:duo/features/games/domain/same_brain_question.dart';
import 'package:duo/features/games/domain/same_brain_round.dart';
import 'package:flutter_test/flutter_test.dart';

const _me = 'me';
const _partner = 'partner';
const _couple = 'couple-1';
const _ids = [0, 1, 2, 3, 4, 5, 6, 7, 8, 9];

final DateTime _invitedAt = DateTime.utc(2026, 12, 8, 12);

SameBrainRound _lobby({String invitedBy = _me}) => SameBrainRound(
  status: SameBrainStatus.lobby,
  invitedBy: invitedBy,
  invitedAt: _invitedAt,
  joined: [invitedBy],
  questionIds: _ids,
  answers: const {},
);

SameBrainRound _playing({Map<String, Map<int, int?>> answers = const {}}) =>
    SameBrainRound(
      status: SameBrainStatus.playing,
      invitedBy: _me,
      invitedAt: _invitedAt,
      joined: const [_me, _partner],
      questionIds: _ids,
      answers: answers,
    );

Matcher _refused(String key) =>
    throwsA(isA<SameBrainException>().having((e) => e.key, 'key', key));

void main() {
  late DateTime clock;
  late InMemorySameBrainBackend backend;

  setUp(() {
    clock = DateTime.utc(2026, 12, 8, 12);
    backend = InMemorySameBrainBackend(now: () => clock);
  });

  group('phase', () {
    test('no round offers an invite', () {
      expect(
        sameBrainPhaseFor(round: null, uid: _me, now: _invitedAt),
        SameBrainPhase.idle,
      );
    });

    test('the inviter waits while the window is open', () {
      expect(
        sameBrainPhaseFor(round: _lobby(), uid: _me, now: _invitedAt),
        SameBrainPhase.waitingForPartner,
      );
    });

    test('the partner is offered the join while the window is open', () {
      expect(
        sameBrainPhaseFor(
          round: _lobby(invitedBy: _partner),
          uid: _me,
          now: _invitedAt.add(const Duration(minutes: 4)),
        ),
        SameBrainPhase.joinInvite,
      );
    });

    test('an invite older than five minutes is expired', () {
      expect(
        sameBrainPhaseFor(
          round: _lobby(),
          uid: _me,
          now: _invitedAt.add(const Duration(minutes: 6)),
        ),
        SameBrainPhase.inviteExpired,
      );
    });

    test('a round with both partners in is playing, then finished', () {
      expect(
        sameBrainPhaseFor(round: _playing(), uid: _me, now: _invitedAt),
        SameBrainPhase.playing,
      );
      final done = SameBrainRound(
        status: SameBrainStatus.done,
        invitedBy: _me,
        invitedAt: _invitedAt,
        joined: const [_me, _partner],
        questionIds: _ids,
        answers: const {},
      );
      expect(
        sameBrainPhaseFor(round: done, uid: _me, now: _invitedAt),
        SameBrainPhase.finished,
      );
    });
  });

  group('round scoring', () {
    test(
      'a question counts as a match only when both picked the same option',
      () {
        final round = _playing(
          answers: {
            _me: {0: 1, 1: 0, 2: null},
            _partner: {0: 1, 1: 1, 2: null},
          },
        );
        expect(round.matchesBetween(_me, _partner), 1);
      },
    );

    test('timeouts never match and still count as answered', () {
      final round = _playing(
        answers: {
          _me: {0: null},
          _partner: {0: null},
        },
      );
      expect(round.hasAnswered(_me, 0), isTrue);
      expect(round.matchesBetween(_me, _partner), 0);
    });

    test('the current question is the first one not yet answered by both', () {
      final round = _playing(
        answers: {
          _me: {0: 0, 1: 1},
          _partner: {0: 0},
        },
      );
      expect(round.currentIndex(_me, _partner), 1);
      expect(round.bothAnswered(0, _me, _partner), isTrue);
    });
  });

  group('backend rules', () {
    test('a second invite is refused while the first lobby is open', () async {
      await backend.invite(coupleId: _couple, uid: _me, questionIds: _ids);
      await expectLater(
        backend.invite(coupleId: _couple, uid: _partner, questionIds: _ids),
        _refused('roundInProgress'),
      );
    });

    test('the partner joins inside the window and the round starts', () async {
      await backend.invite(coupleId: _couple, uid: _me, questionIds: _ids);
      await backend.join(coupleId: _couple, uid: _partner);
      final round = await backend.watchRound(_couple).first;
      expect(round?.status, SameBrainStatus.playing);
      expect(round?.joined, [_me, _partner]);
    });

    test('joining after five minutes is refused', () async {
      await backend.invite(coupleId: _couple, uid: _me, questionIds: _ids);
      clock = clock.add(const Duration(minutes: 6));
      await expectLater(
        backend.join(coupleId: _couple, uid: _partner),
        _refused('lobbyExpired'),
      );
    });

    test('the inviter cannot join their own invite', () async {
      await backend.invite(coupleId: _couple, uid: _me, questionIds: _ids);
      await expectLater(
        backend.join(coupleId: _couple, uid: _me),
        _refused('ownInvite'),
      );
    });

    test('a question can be answered only once', () async {
      await backend.invite(coupleId: _couple, uid: _me, questionIds: _ids);
      await backend.join(coupleId: _couple, uid: _partner);
      await backend.submitPick(coupleId: _couple, uid: _me, index: 0, pick: 1);
      await expectLater(
        backend.submitPick(coupleId: _couple, uid: _me, index: 0, pick: 0),
        _refused('alreadyAnswered'),
      );
    });

    test('bad options and out-of-range indices are refused', () async {
      await backend.invite(coupleId: _couple, uid: _me, questionIds: _ids);
      await backend.join(coupleId: _couple, uid: _partner);
      await expectLater(
        backend.submitPick(coupleId: _couple, uid: _me, index: 0, pick: 2),
        _refused('invalidPick'),
      );
      await expectLater(
        backend.submitPick(coupleId: _couple, uid: _me, index: 10, pick: 0),
        _refused('invalidIndex'),
      );
    });

    test(
      'the round is done once both partners answered all ten questions',
      () async {
        await backend.invite(coupleId: _couple, uid: _me, questionIds: _ids);
        await backend.join(coupleId: _couple, uid: _partner);
        for (var i = 0; i < 10; i++) {
          await backend.submitPick(
            coupleId: _couple,
            uid: _me,
            index: i,
            pick: 0,
          );
          await backend.submitPick(
            coupleId: _couple,
            uid: _partner,
            index: i,
            pick: i.isEven ? 0 : 1,
          );
        }
        final round = await backend.watchRound(_couple).first;
        expect(round?.status, SameBrainStatus.done);
        expect(round?.matchesBetween(_me, _partner), 5);
      },
    );
  });

  group('content', () {
    test('a question parses with its two options', () {
      final question = parseSameBrainQuestions(
        '{"questions":[{"id":"sbr_001","category":"playful",'
        '"question":"Cats or dogs?","options":["Cats","Dogs"]}]}',
      ).single;
      expect(question.id, 'sbr_001');
      expect(question.options, ['Cats', 'Dogs']);
    });

    test('a question without exactly two options is refused', () {
      expect(
        () => SameBrainQuestion.fromJson({
          'id': 'sbr_x',
          'category': 'playful',
          'question': 'Three?',
          'options': ['a', 'b', 'c'],
        }),
        throwsFormatException,
      );
    });
  });
}
