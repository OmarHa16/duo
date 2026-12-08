import 'dart:convert';

import 'package:duo/features/games/domain/game_content.dart';
import 'package:duo/features/games/domain/same_brain_question.dart';
import 'package:flutter/services.dart';

/// Both content banks for one language.
class GamesContent {
  /// Creates a content bundle.
  const GamesContent({required this.guessQuestions, required this.prompts});

  /// Guess My Day questions.
  final List<GuessQuestion> guessQuestions;

  /// Would You Rather prompts.
  final List<WyrPrompt> prompts;
}

/// Parses one `guess_my_day.json` document.
List<GuessQuestion> parseGuessQuestions(String source) {
  final root = jsonDecode(source)! as Map<String, Object?>;
  return (root['questions']! as List<Object?>)
      .cast<Map<String, Object?>>()
      .map(GuessQuestion.fromJson)
      .toList(growable: false);
}

/// Parses one `would_you_rather.json` document.
List<WyrPrompt> parseWyrPrompts(String source) {
  final root = jsonDecode(source)! as Map<String, Object?>;
  return (root['prompts']! as List<Object?>)
      .cast<Map<String, Object?>>()
      .map(WyrPrompt.fromJson)
      .toList(growable: false);
}

/// Parses one `same_brain.json` document.
List<SameBrainQuestion> parseSameBrainQuestions(String source) {
  final root = jsonDecode(source)! as Map<String, Object?>;
  return (root['questions']! as List<Object?>)
      .cast<Map<String, Object?>>()
      .map(SameBrainQuestion.fromJson)
      .toList(growable: false);
}

/// Loads the Same Brain question bank for [languageCode], falling back to
/// English like the other banks. Ids and order match across languages, so a
/// question index means the same question on both phones.
Future<List<SameBrainQuestion>> loadSameBrainQuestions(
  AssetBundle bundle,
  String languageCode,
) async {
  final folder = contentLanguages.contains(languageCode) ? languageCode : 'en';
  final source = await bundle.loadString(
    'assets/content/$folder/same_brain.json',
  );
  return parseSameBrainQuestions(source);
}

/// Languages that have their own content bank. Any other language falls back
/// to English.
const Set<String> contentLanguages = {'en', 'es', 'fr', 'hi', 'zh', 'ar'};

/// Loads both banks for [languageCode]. Languages without a bank of their own
/// fall back to English, so the games still work while translations are
/// pending.
Future<GamesContent> loadGamesContent(
  AssetBundle bundle,
  String languageCode,
) async {
  final folder = contentLanguages.contains(languageCode) ? languageCode : 'en';
  final guess = await bundle.loadString(
    'assets/content/$folder/guess_my_day.json',
  );
  final wyr = await bundle.loadString(
    'assets/content/$folder/would_you_rather.json',
  );
  return GamesContent(
    guessQuestions: parseGuessQuestions(guess),
    prompts: parseWyrPrompts(wyr),
  );
}
