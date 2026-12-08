import 'package:duo/features/games/domain/same_brain.dart';
import 'package:duo/features/games/domain/story_builder.dart';
import 'package:duo/features/games/domain/two_truths.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Two Truths', () {
    test('accepts three statements and a lie index in range', () {
      final error = validateTwoTruths(
        statements: const [
          'I ran a marathon',
          'I hate pizza',
          'I met you in May',
        ],
        lieIndex: 1,
      );
      expect(error, isNull);
    });

    test('rejects a submission without exactly three statements', () {
      expect(
        validateTwoTruths(statements: const ['a', 'b'], lieIndex: 0),
        TwoTruthsError.wrongCount,
      );
    });

    test('rejects a blank statement after trimming', () {
      expect(
        validateTwoTruths(statements: const ['a', '   ', 'c'], lieIndex: 0),
        TwoTruthsError.emptyStatement,
      );
    });

    test('rejects a lie index outside the statements', () {
      expect(
        validateTwoTruths(statements: const ['a', 'b', 'c'], lieIndex: 3),
        TwoTruthsError.badLieIndex,
      );
    });

    test('a guess is correct only for the lie', () {
      final submission = TwoTruthsSubmission(
        statements: const ['a', 'b', 'c'],
        lieIndex: 2,
      );
      expect(isTwoTruthsGuessCorrect(submission, 2), isTrue);
      expect(isTwoTruthsGuessCorrect(submission, 0), isFalse);
    });

    test('story must be non-blank and within the length limit', () {
      expect(isValidTwoTruthsStory('   '), isFalse);
      expect(isValidTwoTruthsStory('We laughed the whole way.'), isTrue);
      expect(
        isValidTwoTruthsStory('x' * (twoTruthsStoryMaxLength + 1)),
        isFalse,
      );
    });
  });

  group('Story Builder', () {
    const players = ['ana', 'ben'];

    StoryBuilder fresh() =>
        StoryBuilder(players: players, genre: StoryGenre.romance);

    test('the first player starts and turns alternate', () {
      final story = fresh();
      expect(story.currentTurnUid, 'ana');

      final (afterAna, anaError) = story.play(uid: 'ana', sentence: 'Hi.');
      expect(anaError, isNull);
      expect(afterAna!.currentTurnUid, 'ben');
    });

    test('refuses a turn from the partner whose turn it is not', () {
      final (_, error) = fresh().play(uid: 'ben', sentence: 'Hi.');
      expect(error, StoryTurnError.notYourTurn);
    });

    test('refuses blank or over-long sentences', () {
      expect(
        fresh().play(uid: 'ana', sentence: '  ').$2,
        StoryTurnError.invalidSentence,
      );
      expect(
        fresh()
            .play(uid: 'ana', sentence: 'x' * (storySentenceMaxLength + 1))
            .$2,
        StoryTurnError.invalidSentence,
      );
    });

    test('a branch pick uses the chosen option as the sentence', () {
      final options = ['They vanished.', 'A dragon arrived.', 'It rained.'];
      final (story, error) = fresh().play(
        uid: 'ana',
        branchIndex: 1,
        branchOptions: options,
      );
      expect(error, isNull);
      expect(story!.turns.single.text, 'A dragon arrived.');
    });

    test('refuses a branch index that was not offered', () {
      final (_, error) = fresh().play(
        uid: 'ana',
        branchIndex: 5,
        branchOptions: const ['a', 'b', 'c'],
      );
      expect(error, StoryTurnError.badBranch);
    });

    test('completes after eight turns and refuses more', () {
      var story = fresh();
      for (var i = 0; i < storyBuilderTurnCount; i++) {
        final uid = story.currentTurnUid!;
        final (next, error) = story.play(uid: uid, sentence: 'Line $i.');
        expect(error, isNull);
        story = next!;
      }
      expect(story.isComplete, isTrue);
      expect(story.currentTurnUid, isNull);
      expect(
        story.play(uid: 'ana', sentence: 'More.').$2,
        StoryTurnError.storyComplete,
      );
    });

    test('a played turn does not change the previous state', () {
      final before = fresh()..play(uid: 'ana', sentence: 'Hi.');
      expect(before.turns, isEmpty);
    });
  });

  group('Same Brain', () {
    test('a lobby invite stays open for five minutes', () {
      final invited = DateTime(2026, 12, 8, 12);
      expect(
        isInsideLobbyWindow(
          invitedAt: invited,
          now: invited.add(const Duration(minutes: 5)),
        ),
        isTrue,
      );
      expect(
        isInsideLobbyWindow(
          invitedAt: invited,
          now: invited.add(const Duration(minutes: 5, seconds: 1)),
        ),
        isFalse,
      );
    });

    test('a timed-out question never counts as a match', () {
      expect(isSameBrainMatch(null, 1), isFalse);
      expect(isSameBrainMatch(1, null), isFalse);
      expect(isSameBrainMatch(1, 1), isTrue);
      expect(isSameBrainMatch(0, 1), isFalse);
    });

    test('counts matches across a round', () {
      final mine = <int?>[0, 1, null, 1, 0, 1, 0, 0, 1, 1];
      final theirs = <int?>[0, 0, 1, 1, 0, 1, 1, 0, 1, null];
      // Matches at positions 0, 3, 4, 5, 7 and 8.
      expect(countSameBrainMatches(mine, theirs), 6);
    });

    test('percent uses the full round as the denominator', () {
      expect(sameBrainPercent(5), 50);
      expect(sameBrainPercent(10), 100);
      expect(sameBrainPercent(0), 0);
      expect(sameBrainPercent(99), 100);
    });
  });
}
