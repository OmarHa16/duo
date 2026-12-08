// Two Truths & a Lie: Memory Bank rules (Section 4). Pure Dart.

/// Statements in one submission: two true and one lie.
const int twoTruthsStatementCount = 3;

/// Longest story a partner may attach to a truth, in characters.
const int twoTruthsStoryMaxLength = 280;

/// Why a Two Truths submission was refused.
enum TwoTruthsError {
  /// The submission does not have exactly [twoTruthsStatementCount] items.
  wrongCount,

  /// A statement is blank after trimming.
  emptyStatement,

  /// The lie index is outside the statements.
  badLieIndex,
}

/// A validated set of statements. [lieIndex] points at the false one.
class TwoTruthsSubmission {
  /// Creates a submission. Use [validateTwoTruths] before constructing.
  TwoTruthsSubmission({
    required List<String> statements,
    required this.lieIndex,
  }) : statements = List.unmodifiable(statements);

  /// The three statements, in the order shown to the guesser.
  final List<String> statements;

  /// Index of the lie within [statements].
  final int lieIndex;
}

/// Returns the first problem with a submission, or null when it is valid.
/// Statements are trimmed before the check.
TwoTruthsError? validateTwoTruths({
  required List<String> statements,
  required int lieIndex,
}) {
  if (statements.length != twoTruthsStatementCount) {
    return TwoTruthsError.wrongCount;
  }
  if (statements.any((s) => s.trim().isEmpty)) {
    return TwoTruthsError.emptyStatement;
  }
  if (lieIndex < 0 || lieIndex >= twoTruthsStatementCount) {
    return TwoTruthsError.badLieIndex;
  }
  return null;
}

/// Whether [guessIndex] names the lie.
bool isTwoTruthsGuessCorrect(TwoTruthsSubmission submission, int guessIndex) {
  return guessIndex == submission.lieIndex;
}

/// True when [story] is non-blank and within [twoTruthsStoryMaxLength].
bool isValidTwoTruthsStory(String story) {
  final trimmed = story.trim();
  return trimmed.isNotEmpty && trimmed.length <= twoTruthsStoryMaxLength;
}
