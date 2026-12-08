import 'dart:convert';

import 'package:duo/features/games/domain/story_builder.dart';

/// An opening line for a story.
class StorySeed {
  /// Creates a seed.
  const StorySeed({required this.id, required this.genre, required this.text});

  /// Stable id, for example `sb_romance_01`.
  final String id;

  /// The genre the seed belongs to.
  final StoryGenre genre;

  /// The opening sentence.
  final String text;
}

/// Seeds plus the three-option branch sets offered during a turn.
class StoryBank {
  /// Creates a bank.
  const StoryBank({required this.seeds, required this.branches});

  /// Opening lines, in file order.
  final List<StorySeed> seeds;

  /// Each entry is three pre-written options for one turn.
  final List<List<String>> branches;
}

/// Parses a Story Builder content file. Throws [FormatException] when the
/// file is malformed or a branch set does not have exactly three options.
StoryBank parseStoryBank(String source) {
  final root = jsonDecode(source);
  if (root is! Map<String, dynamic>) {
    throw const FormatException('Story bank must be a JSON object.');
  }
  final rawSeeds = root['seeds'];
  final rawBranches = root['branches'];
  if (rawSeeds is! List<dynamic> || rawBranches is! List<dynamic>) {
    throw const FormatException('Story bank needs "seeds" and "branches".');
  }

  final seeds = rawSeeds.map(_seedFrom).toList(growable: false);
  final branches = rawBranches.map(_branchSetFrom).toList(growable: false);
  return StoryBank(seeds: seeds, branches: branches);
}

StorySeed _seedFrom(dynamic raw) {
  if (raw is! Map<String, dynamic>) {
    throw const FormatException('Each seed must be an object.');
  }
  final genre = _genreFrom(raw['genre'] as String?);
  return StorySeed(
    id: raw['id'] as String? ?? '',
    genre: genre,
    text: raw['text'] as String? ?? '',
  );
}

StoryGenre _genreFrom(String? key) {
  for (final genre in StoryGenre.values) {
    if (genre.key == key) return genre;
  }
  throw FormatException('Unknown story genre: $key');
}

List<String> _branchSetFrom(dynamic raw) {
  if (raw is! List<dynamic> || raw.length != 3) {
    throw const FormatException('Each branch set must have three options.');
  }
  return raw.map((option) => option as String).toList(growable: false);
}
