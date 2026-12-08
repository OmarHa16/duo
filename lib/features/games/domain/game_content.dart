import 'dart:math';

/// How a Guess My Day question is answered.
enum GuessType {
  /// Four text options.
  choice,

  /// Four emoji options.
  emoji,

  /// A 1 to 5 slider.
  slider;

  /// Parses the `type` value used in the content files.
  static GuessType parse(String value) => switch (value) {
    'choice' => GuessType.choice,
    'emoji' => GuessType.emoji,
    'slider' => GuessType.slider,
    _ => throw FormatException('Unknown guess type: $value'),
  };
}

/// One Guess My Day question. Options are empty for slider questions.
class GuessQuestion {
  /// Creates a question.
  const GuessQuestion({
    required this.id,
    required this.category,
    required this.type,
    required this.prompt,
    this.options = const [],
  });

  /// Parses one entry of `guess_my_day.json`.
  factory GuessQuestion.fromJson(Map<String, Object?> json) {
    final type = GuessType.parse(json['type']! as String);
    final options = (json['options'] as List<Object?>? ?? const [])
        .cast<String>()
        .toList(growable: false);
    if (type != GuessType.slider && options.length != 4) {
      throw FormatException('Question ${json['id']} needs 4 options');
    }
    return GuessQuestion(
      id: json['id']! as String,
      category: json['category']! as String,
      type: type,
      prompt: json['prompt']! as String,
      options: options,
    );
  }

  /// Stable id shared across languages, such as `gmd_001`.
  final String id;

  /// Category key, such as `food`.
  final String category;

  /// Answer style.
  final GuessType type;

  /// The question text.
  final String prompt;

  /// Options for choice and emoji questions.
  final List<String> options;
}

/// One Would You Rather prompt.
class WyrPrompt {
  /// Creates a prompt.
  const WyrPrompt({required this.id, required this.a, required this.b});

  /// Parses one entry of `would_you_rather.json`.
  factory WyrPrompt.fromJson(Map<String, Object?> json) => WyrPrompt(
    id: json['id']! as String,
    a: json['a']! as String,
    b: json['b']! as String,
  );

  /// Stable id shared across languages, such as `wyr_001`.
  final String id;

  /// Option A text.
  final String a;

  /// Option B text.
  final String b;
}

/// Picks [count] distinct items in random order. Returns fewer when the pool
/// is smaller than [count].
List<T> pickRound<T>(List<T> pool, int count, Random random) {
  final copy = [...pool]..shuffle(random);
  return copy.take(count).toList(growable: false);
}
