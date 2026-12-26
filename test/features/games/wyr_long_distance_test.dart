import 'package:duo/features/games/data/in_memory_wyr_backend.dart';
import 'package:duo/features/games/data/wyr_backend.dart';
import 'package:duo/features/games/domain/wyr_phase.dart';
import 'package:duo/features/games/domain/wyr_round.dart';
import 'package:flutter_test/flutter_test.dart';

const _me = 'me';
const _partner = 'partner';
const _couple = 'couple-1';

final List<String> _cards = [
  for (var i = 1; i <= wyrCardCount; i++) 'wyr_${i.toString().padLeft(3, '0')}',
];

final DateTime _invitedAt = DateTime.utc(2026, 12, 26, 12);

WyrRound _round({
  required WyrStatus status,
  String invitedBy = _me,
  List<String>? joined,
  Map<String, Map<int, int>> picks = const {},
}) => WyrRound(
  roundId: 'r1',
  status: status,
  invitedBy: invitedBy,
  invitedAt: _invitedAt,
  joined: joined ?? [invitedBy],
  cardIds: _cards,
  picks: picks,
);

Map<int, int> _all(int choice) => {
  for (var i = 0; i < wyrCardCount; i++) i: choice,
};

void main() {
  group('phase', () {
    test('no round offers an invite', () {
      expect(
        wyrPhaseFor(round: null, uid: _me, now: _invitedAt, myPickCount: 0),
        WyrPhase.idle,
      );
    });

    test('the inviter waits while the window is open', () {
      expect(
        wyrPhaseFor(
          round: _round(status: WyrStatus.lobby),
          uid: _me,
          now: _invitedAt,
          myPickCount: 0,
        ),
        WyrPhase.waitingForPartner,
      );
    });

    test('the partner can join while the window is open', () {
      expect(
        wyrPhaseFor(
          round: _round(status: WyrStatus.lobby),
          uid: _partner,
          now: _invitedAt.add(const Duration(minutes: 4)),
          myPickCount: 0,
        ),
        WyrPhase.joinInvite,
      );
    });

    test('an expired invite offers a new one', () {
      expect(
        wyrPhaseFor(
          round: _round(status: WyrStatus.lobby),
          uid: _partner,
          now: _invitedAt.add(const Duration(minutes: 6)),
          myPickCount: 0,
        ),
        WyrPhase.inviteExpired,
      );
    });

    test('playing shows cards until I have picked them all', () {
      final round = _round(
        status: WyrStatus.playing,
        joined: const [_me, _partner],
      );
      expect(
        wyrPhaseFor(round: round, uid: _me, now: _invitedAt, myPickCount: 9),
        WyrPhase.playing,
      );
      expect(
        wyrPhaseFor(round: round, uid: _me, now: _invitedAt, myPickCount: 10),
        WyrPhase.waitingForPartnerToFinish,
      );
    });

    test('done shows the reveal', () {
      expect(
        wyrPhaseFor(
          round: _round(status: WyrStatus.done, joined: const [_me, _partner]),
          uid: _me,
          now: _invitedAt,
          myPickCount: 10,
        ),
        WyrPhase.finished,
      );
    });
  });

  test('matches count cards where both picked the same option', () {
    final round = _round(
      status: WyrStatus.done,
      joined: const [_me, _partner],
      picks: {
        _me: {for (var i = 0; i < wyrCardCount; i++) i: i % 2},
        _partner: {for (var i = 0; i < wyrCardCount; i++) i: 0},
      },
    );
    // Even indices pick 0 for both, so 5 matches out of 10.
    expect(round.matchesBetween(_me, _partner), 5);
  });

  group('in-memory backend', () {
    late DateTime clock;
    late InMemoryWyrBackend backend;

    setUp(() {
      clock = _invitedAt;
      backend = InMemoryWyrBackend(now: () => clock);
    });

    test('a full round ends with both partners’ picks on the round', () async {
      await backend.invite(coupleId: _couple, uid: _me, cardIds: _cards);
      await backend.join(coupleId: _couple, uid: _partner);
      for (var i = 0; i < wyrCardCount; i++) {
        await backend.submitPick(
          coupleId: _couple,
          uid: _me,
          index: i,
          choice: 0,
        );
      }
      final before = await backend.watchRound(_couple).first;
      expect(before?.status, WyrStatus.playing);
      expect(before?.picks, isEmpty, reason: 'partner picks stay hidden');

      for (var i = 0; i < wyrCardCount; i++) {
        await backend.submitPick(
          coupleId: _couple,
          uid: _partner,
          index: i,
          choice: 1,
        );
      }
      final done = await backend.watchRound(_couple).first;
      expect(done?.status, WyrStatus.done);
      expect(done?.picks[_me], _all(0));
      expect(done?.picks[_partner], _all(1));
      expect(done?.matchesBetween(_me, _partner), 0);
    });

    test('my picks stream only shows my own picks', () async {
      await backend.invite(coupleId: _couple, uid: _me, cardIds: _cards);
      await backend.join(coupleId: _couple, uid: _partner);
      await backend.submitPick(
        coupleId: _couple,
        uid: _partner,
        index: 0,
        choice: 1,
      );
      final round = (await backend.watchRound(_couple).first)!;
      final mine = await backend
          .watchMyPicks(coupleId: _couple, roundId: round.roundId, uid: _me)
          .first;
      expect(mine, isEmpty);
    });

    test('refuses an invite while another is still open', () async {
      await backend.invite(coupleId: _couple, uid: _me, cardIds: _cards);
      expect(
        () => backend.invite(coupleId: _couple, uid: _me, cardIds: _cards),
        throwsA(
          isA<WyrException>().having((e) => e.key, 'key', 'roundInProgress'),
        ),
      );
    });

    test('refuses joining my own invite and joining late', () async {
      await backend.invite(coupleId: _couple, uid: _me, cardIds: _cards);
      expect(
        () => backend.join(coupleId: _couple, uid: _me),
        throwsA(isA<WyrException>().having((e) => e.key, 'key', 'ownInvite')),
      );
      clock = _invitedAt.add(const Duration(minutes: 6));
      expect(
        () => backend.join(coupleId: _couple, uid: _partner),
        throwsA(
          isA<WyrException>().having((e) => e.key, 'key', 'lobbyExpired'),
        ),
      );
    });

    test('refuses a second pick on the same card and bad input', () async {
      await backend.invite(coupleId: _couple, uid: _me, cardIds: _cards);
      await backend.join(coupleId: _couple, uid: _partner);
      await backend.submitPick(
        coupleId: _couple,
        uid: _me,
        index: 0,
        choice: 0,
      );
      expect(
        () => backend.submitPick(
          coupleId: _couple,
          uid: _me,
          index: 0,
          choice: 1,
        ),
        throwsA(
          isA<WyrException>().having((e) => e.key, 'key', 'alreadyAnswered'),
        ),
      );
      expect(
        () => backend.submitPick(
          coupleId: _couple,
          uid: _me,
          index: 1,
          choice: 2,
        ),
        throwsA(
          isA<WyrException>().having((e) => e.key, 'key', 'invalidChoice'),
        ),
      );
    });

    test('refuses an invite with the wrong number of cards', () async {
      expect(
        () => backend.invite(
          coupleId: _couple,
          uid: _me,
          cardIds: _cards.take(3).toList(),
        ),
        throwsA(
          isA<WyrException>().having((e) => e.key, 'key', 'invalidCards'),
        ),
      );
    });
  });
}
