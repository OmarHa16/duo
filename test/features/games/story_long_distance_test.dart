import 'package:duo/features/games/data/in_memory_story_backend.dart';
import 'package:duo/features/games/data/story_backend.dart';
import 'package:duo/features/games/domain/story_ld_phase.dart';
import 'package:duo/features/games/domain/story_round.dart';
import 'package:flutter_test/flutter_test.dart';

const _me = 'me';
const _partner = 'partner';
const _couple = 'couple-1';
const _options = ['A ship arrives.', 'A letter opens.', 'The lights go out.'];

StoryRound _round({
  StoryRoundStatus status = StoryRoundStatus.playing,
  int turns = 0,
}) => StoryRound(
  roundId: 'r1',
  status: status,
  players: const [_me, _partner],
  seedText: 'It started on a train.',
  options: _options,
  turns: [
    for (var i = 0; i < turns; i++)
      StoryRoundTurn(uid: i.isEven ? _me : _partner, text: 'Line ${i + 1}.'),
  ],
);

void main() {
  group('phase', () {
    test('no story means start', () {
      expect(storyLdPhaseFor(round: null, uid: _me), StoryLdPhase.start);
    });

    test('the first player writes the first turn', () {
      expect(storyLdPhaseFor(round: _round(), uid: _me), StoryLdPhase.myTurn);
      expect(
        storyLdPhaseFor(round: _round(), uid: _partner),
        StoryLdPhase.waiting,
      );
    });

    test('turns alternate after each line', () {
      expect(
        storyLdPhaseFor(round: _round(turns: 1), uid: _partner),
        StoryLdPhase.myTurn,
      );
      expect(
        storyLdPhaseFor(round: _round(turns: 1), uid: _me),
        StoryLdPhase.waiting,
      );
    });

    test('a finished story reveals for both partners', () {
      final done = _round(status: StoryRoundStatus.done, turns: 8);
      expect(storyLdPhaseFor(round: done, uid: _me), StoryLdPhase.reveal);
      expect(storyLdPhaseFor(round: done, uid: _partner), StoryLdPhase.reveal);
    });
  });

  test('status keys read back, unknown keys read as null', () {
    expect(StoryRoundStatus.fromKey('playing'), StoryRoundStatus.playing);
    expect(StoryRoundStatus.fromKey('done'), StoryRoundStatus.done);
    expect(StoryRoundStatus.fromKey('paused'), isNull);
  });

  group('in-memory backend', () {
    late InMemoryStoryBackend backend;

    setUp(() => backend = InMemoryStoryBackend());

    Future<void> start() => backend.startRound(
      coupleId: _couple,
      uid: _me,
      seedText: 'It started on a train.',
      genre: 'romance',
      options: _options,
    );

    test('refuses a second story while one is being written', () async {
      await start();
      expect(
        start,
        throwsA(
          isA<StoryException>().having((e) => e.key, 'key', 'roundInProgress'),
        ),
      );
    });

    test('refuses a turn from the partner who is not up', () async {
      await start();
      expect(
        () => backend.playTurn(
          coupleId: _couple,
          uid: _partner,
          sentence: 'Too early.',
          nextOptions: _options,
        ),
        throwsA(
          isA<StoryException>().having((e) => e.key, 'key', 'notYourTurn'),
        ),
      );
    });

    test('a picked option is stored as the line', () async {
      await start();
      await backend.playTurn(
        coupleId: _couple,
        uid: _me,
        branchIndex: 1,
        nextOptions: _options,
      );
      final round = await backend.watchRound(_couple).first;
      expect(round?.turns.single.text, 'A letter opens.');
      expect(round?.options, _options);
    });

    test('the eighth turn finishes the story and clears the options', () async {
      await start();
      for (var i = 0; i < 8; i++) {
        final uid = i.isEven ? _me : _partner;
        await backend.playTurn(
          coupleId: _couple,
          uid: uid,
          sentence: 'Line ${i + 1}.',
          nextOptions: i == 7 ? const [] : _options,
        );
      }
      final round = await backend.watchRound(_couple).first;
      expect(round?.status, StoryRoundStatus.done);
      expect(round?.turns.length, 8);
      expect(round?.options, isEmpty);
    });
  });
}
