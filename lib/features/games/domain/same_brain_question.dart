/// One rapid-fire Same Brain question with exactly two options (Section 4).
class SameBrainQuestion {
  /// Creates a question.
  const SameBrainQuestion({
    required this.id,
    required this.category,
    required this.question,
    required this.options,
  });

  /// Reads one entry of `same_brain.json`.
  factory SameBrainQuestion.fromJson(Map<String, Object?> json) {
    final options = (json['options']! as List<Object?>).cast<String>();
    if (options.length != 2) {
      throw FormatException(
        'Same Brain question ${json['id']} needs 2 options',
      );
    }
    return SameBrainQuestion(
      id: json['id']! as String,
      category: json['category']! as String,
      question: json['question']! as String,
      options: List.unmodifiable(options),
    );
  }

  /// Stable id shared across languages, for example `sbr_001`.
  final String id;

  /// Mix category: playful, values, future, intimacy, travel or silly.
  final String category;

  /// The question text in the active language.
  final String question;

  /// Exactly two options. Index 0 is the first option, index 1 the second.
  final List<String> options;
}
