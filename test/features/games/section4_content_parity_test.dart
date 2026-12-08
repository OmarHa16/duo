import 'dart:convert';
import 'dart:io';

import 'package:duo/features/games/data/content_repository.dart';
import 'package:duo/features/games/data/story_bank.dart';
import 'package:duo/features/games/presentation/story_builder_screen.dart';
import 'package:flutter_test/flutter_test.dart';

Map<String, dynamic> _json(String lang, String file) {
  final source = File('assets/content/$lang/$file').readAsStringSync();
  return jsonDecode(source) as Map<String, dynamic>;
}

List<Map<String, dynamic>> _items(String lang, String file, String key) {
  final list = _json(lang, file)[key] as List<dynamic>;
  return [for (final item in list) item as Map<String, dynamic>];
}

void main() {
  final languages = contentLanguages.toList()..sort();

  test('every language parses as a story bank', () {
    for (final lang in languages) {
      final bank = parseStoryBank(
        File('assets/content/$lang/story_builder.json').readAsStringSync(),
      );
      expect(bank.seeds, isNotEmpty, reason: lang);
      expect(bank.branches, isNotEmpty, reason: lang);
    }
  });

  test('story seeds keep the same ids and genres as English', () {
    final english = _items('en', 'story_builder.json', 'seeds');
    for (final lang in languages) {
      final seeds = _items(lang, 'story_builder.json', 'seeds');
      expect(
        [for (final s in seeds) s['id']],
        [for (final s in english) s['id']],
        reason: lang,
      );
      for (var i = 0; i < english.length; i++) {
        expect(
          seeds[i]['genre'],
          english[i]['genre'],
          reason: '$lang ${english[i]['id']}',
        );
      }
    }
  });

  test('story branch sets keep the same count and three options each', () {
    final english =
        _json('en', 'story_builder.json')['branches'] as List<dynamic>;
    for (final lang in languages) {
      final branches =
          _json(lang, 'story_builder.json')['branches'] as List<dynamic>;
      expect(branches.length, english.length, reason: lang);
      for (final set in branches) {
        expect((set as List<dynamic>).length, 3, reason: lang);
      }
    }
  });

  test(
    'same brain question ids, categories and option counts match English',
    () {
      final english = _items('en', 'same_brain.json', 'questions');
      for (final lang in languages) {
        final questions = _items(lang, 'same_brain.json', 'questions');
        expect(
          [for (final q in questions) q['id']],
          [for (final q in english) q['id']],
          reason: lang,
        );
        for (var i = 0; i < english.length; i++) {
          final id = english[i]['id'];
          expect(
            questions[i]['category'],
            english[i]['category'],
            reason: '$lang $id',
          );
          expect(
            (questions[i]['options'] as List<dynamic>).length,
            2,
            reason: '$lang $id',
          );
        }
      }
    },
  );

  test('two truths template ids and categories match English', () {
    final english = _items('en', 'two_truths.json', 'templates');
    for (final lang in languages) {
      final templates = _items(lang, 'two_truths.json', 'templates');
      expect(
        [for (final t in templates) t['id']],
        [for (final t in english) t['id']],
        reason: lang,
      );
      for (var i = 0; i < english.length; i++) {
        expect(
          templates[i]['category'],
          english[i]['category'],
          reason: '$lang ${english[i]['id']}',
        );
      }
    }
  });

  test('every language meets the content minimums', () {
    for (final lang in languages) {
      expect(
        _items(lang, 'story_builder.json', 'seeds').length,
        greaterThanOrEqualTo(80),
        reason: lang,
      );
      expect(
        _items(lang, 'same_brain.json', 'questions').length,
        greaterThanOrEqualTo(100),
        reason: lang,
      );
      expect(
        _items(lang, 'two_truths.json', 'templates').length,
        greaterThanOrEqualTo(20),
        reason: lang,
      );
    }
  });

  test('storyBankAssetFor falls back to English for unknown languages', () {
    expect(storyBankAssetFor('fr'), 'assets/content/fr/story_builder.json');
    expect(storyBankAssetFor('ar'), 'assets/content/ar/story_builder.json');
    expect(storyBankAssetFor('de'), 'assets/content/en/story_builder.json');
  });
}
