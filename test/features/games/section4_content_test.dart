import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

Map<String, Object?> _load(String path) {
  return jsonDecode(File(path).readAsStringSync()) as Map<String, Object?>;
}

void main() {
  test(
    'Story Builder has 80+ seeds with unique ids and three branches each',
    () {
      final json = _load('assets/content/en/story_builder.json');
      final seeds = (json['seeds']! as List<Object?>)
          .cast<Map<String, Object?>>();
      final ids = seeds.map((s) => s['id']! as String).toSet();
      expect(seeds.length, greaterThanOrEqualTo(80));
      expect(ids.length, seeds.length, reason: 'seed ids must be unique');
      final branches = json['branches']! as List<Object?>;
      expect(branches.length, greaterThanOrEqualTo(20));
      for (final set in branches.cast<List<Object?>>()) {
        expect(set.length, 3);
      }
    },
  );

  test('Story Builder covers all five genres', () {
    final json = _load('assets/content/en/story_builder.json');
    final seeds = (json['seeds']! as List<Object?>)
        .cast<Map<String, Object?>>();
    final genres = seeds.map((s) => s['genre']).toSet();
    expect(genres, {'romance', 'funny', 'sci_fi', 'future_us', 'worst_date'});
  });

  test('Same Brain has 100+ questions, each with exactly two options', () {
    final json = _load('assets/content/en/same_brain.json');
    final questions = (json['questions']! as List<Object?>)
        .cast<Map<String, Object?>>();
    final ids = questions.map((q) => q['id']! as String).toSet();
    expect(questions.length, greaterThanOrEqualTo(100));
    expect(ids.length, questions.length, reason: 'question ids must be unique');
    for (final q in questions) {
      expect((q['options']! as List<Object?>).length, 2, reason: '${q['id']}');
    }
  });

  test('Two Truths has prompt templates with unique ids', () {
    final json = _load('assets/content/en/two_truths.json');
    final templates = (json['templates']! as List<Object?>)
        .cast<Map<String, Object?>>();
    final ids = templates.map((t) => t['id']! as String).toSet();
    expect(templates.length, greaterThanOrEqualTo(20));
    expect(ids.length, templates.length);
  });
}
