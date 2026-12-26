// Pure rules for long-distance Guess My Day. No Firebase imports, so they can
// be unit tested. Must match guessRoundLength in the Flutter app (5).

/** Questions in one long-distance round. */
export const GUESS_QUESTION_COUNT = 5;

/** Largest answer value a question can take (choice index or slider 1 to 5). */
export const GUESS_MAX_VALUE = 5;

/** The five distinct, non-negative question indices a round is built from. */
export function isValidGuessQuestionIds(value: unknown): value is number[] {
  if (!Array.isArray(value) || value.length !== GUESS_QUESTION_COUNT) {
    return false;
  }
  const seen = new Set<number>();
  for (const item of value) {
    if (!Number.isInteger(item) || item < 0 || seen.has(item)) return false;
    seen.add(item);
  }
  return true;
}

/** One answer or guess per question, each a whole number in range. */
export function isValidGuessValues(value: unknown): value is number[] {
  if (!Array.isArray(value) || value.length !== GUESS_QUESTION_COUNT) {
    return false;
  }
  return value.every(
    (item) => Number.isInteger(item) && item >= 0 && item <= GUESS_MAX_VALUE,
  );
}

/** Number of matching answers between the answerer and the guesser. */
export function guessScore(answers: number[], guesses: number[]): number {
  let score = 0;
  for (let i = 0; i < answers.length; i++) {
    if (answers[i] === guesses[i]) score++;
  }
  return score;
}
