import 'dart:io';
import 'dart:math';

import 'package:duo/features/games/data/content_repository.dart';
import 'package:duo/features/games/domain/game_content.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final guess = parseGuessQuestions(
    File('assets/content/en/guess_my_day.json').readAsStringSync(),
  );
  final prompts = parseWyrPrompts(
    File('assets/content/en/would_you_rather.json').readAsStringSync(),
  );

  group('Guess My Day bank', () {
    test('has at least 60 questions across 8 categories', () {
      expect(guess.length, greaterThanOrEqualTo(60));
      expect(guess.map((q) => q.category).toSet().length, 8);
    });

    test('ids are unique and follow the gmd_NNN pattern', () {
      final ids = guess.map((q) => q.id).toList();
      expect(ids.toSet().length, ids.length);
      expect(ids.every((id) => RegExp(r'^gmd_\d{3}$').hasMatch(id)), isTrue);
    });

    test('choice and emoji questions have exactly four options', () {
      for (final q in guess.where((q) => q.type != GuessType.slider)) {
        expect(q.options.length, 4, reason: q.id);
      }
    });

    test('slider questions carry no options', () {
      for (final q in guess.where((q) => q.type == GuessType.slider)) {
        expect(q.options, isEmpty, reason: q.id);
      }
    });
  });

  group('Would You Rather bank', () {
    test('has at least 150 prompts with both sides filled', () {
      expect(prompts.length, greaterThanOrEqualTo(150));
      for (final p in prompts) {
        expect(p.a.trim(), isNotEmpty, reason: p.id);
        expect(p.b.trim(), isNotEmpty, reason: p.id);
      }
    });

    test('ids are unique', () {
      final ids = prompts.map((p) => p.id).toSet();
      expect(ids.length, prompts.length);
    });
  });

  group('GuessQuestion.fromJson', () {
    test('rejects a choice question without four options', () {
      expect(
        () => GuessQuestion.fromJson({
          'id': 'x',
          'category': 'food',
          'type': 'choice',
          'prompt': 'p',
          'options': ['a', 'b'],
        }),
        throwsFormatException,
      );
    });

    test('rejects an unknown type', () {
      expect(() => GuessType.parse('dragon'), throwsFormatException);
    });
  });

  group('pickRound', () {
    test('returns distinct items from the pool', () {
      final picked = pickRound(List.generate(20, (i) => i), 5, Random(7));
      expect(picked.length, 5);
      expect(picked.toSet().length, 5);
    });

    test('returns the whole pool when it is smaller than the count', () {
      expect(pickRound([1, 2], 5, Random(1)).length, 2);
    });
  });
}
