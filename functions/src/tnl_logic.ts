// Two Truths & a Lie, long distance: validation rules shared by the callables.

/** Statements in one submission: two true and one lie. */
export const TNL_STATEMENT_COUNT = 3;

/** Longest statement, in characters. Matches the single-phone game. */
export const TNL_STATEMENT_MAX_LENGTH = 280;

/** True when [value] is exactly three non-blank statements within the limit. */
export function isValidTnlStatements(value: unknown): value is string[] {
  if (!Array.isArray(value) || value.length !== TNL_STATEMENT_COUNT) return false;
  return value.every(
    (item) =>
      typeof item === "string" &&
      item.trim().length > 0 &&
      item.trim().length <= TNL_STATEMENT_MAX_LENGTH,
  );
}

/** True when [value] is the index of one of the statements. */
export function isValidTnlIndex(value: unknown): value is number {
  return (
    typeof value === "number" &&
    Number.isInteger(value) &&
    value >= 0 &&
    value < TNL_STATEMENT_COUNT
  );
}

/** Whether [guess] names the lie. */
export function isTnlCorrect(lieIndex: number, guess: number): boolean {
  return lieIndex === guess;
}
