import 'dart:io';

import 'package:duo/features/games/data/content_repository.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final languages = contentLanguages.toList()..sort();

  test('every language bank has the same Guess My Day ids as English', () {
    final english = parseGuessQuestions(
      File('assets/content/en/guess_my_day.json').readAsStringSync(),
    ).map((q) => q.id).toList();
    for (final lang in languages) {
      final ids = parseGuessQuestions(
        File('assets/content/$lang/guess_my_day.json').readAsStringSync(),
      ).map((q) => q.id).toList();
      expect(ids, english, reason: lang);
    }
  });

  test('every language bank has the same Would You Rather ids as English', () {
    final english = parseWyrPrompts(
      File('assets/content/en/would_you_rather.json').readAsStringSync(),
    ).map((p) => p.id).toList();
    for (final lang in languages) {
      final ids = parseWyrPrompts(
        File('assets/content/$lang/would_you_rather.json').readAsStringSync(),
      ).map((p) => p.id).toList();
      expect(ids, english, reason: lang);
    }
  });

  test('every language keeps the same question types per id', () {
    final english = parseGuessQuestions(
      File('assets/content/en/guess_my_day.json').readAsStringSync(),
    );
    for (final lang in languages) {
      final questions = parseGuessQuestions(
        File('assets/content/$lang/guess_my_day.json').readAsStringSync(),
      );
      for (var i = 0; i < english.length; i++) {
        expect(
          questions[i].type,
          english[i].type,
          reason: '$lang ${english[i].id}',
        );
      }
    }
  });

  test('every language has at least 60 questions and 150 prompts', () {
    for (final lang in languages) {
      final guess = parseGuessQuestions(
        File('assets/content/$lang/guess_my_day.json').readAsStringSync(),
      );
      final prompts = parseWyrPrompts(
        File('assets/content/$lang/would_you_rather.json').readAsStringSync(),
      );
      expect(guess.length, greaterThanOrEqualTo(60), reason: lang);
      expect(prompts.length, greaterThanOrEqualTo(150), reason: lang);
    }
  });
}
