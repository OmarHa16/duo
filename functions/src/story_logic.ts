// Long-distance Story Builder: validation rules shared by the callables.

/** Turns before a long-distance story is complete. Matches the single-phone game. */
export const STORY_TURN_COUNT = 8;

/** Longest single sentence, in characters. */
export const STORY_SENTENCE_MAX_LENGTH = 200;

/** Pre-written choices offered on each turn. */
export const STORY_OPTION_COUNT = 3;

const STORY_GENRES = ["romance", "funny", "sci_fi", "future_us", "worst_date"];

/** True when [value] is a non-blank sentence within the length limit. */
export function isValidStorySentence(value: unknown): value is string {
  if (typeof value !== "string") return false;
  const trimmed = value.trim();
  return trimmed.length > 0 && trimmed.length <= STORY_SENTENCE_MAX_LENGTH;
}

/** True when [value] is exactly the three offered options, each a valid sentence. */
export function isValidStoryOptions(value: unknown): value is string[] {
  return (
    Array.isArray(value) &&
    value.length === STORY_OPTION_COUNT &&
    value.every(isValidStorySentence)
  );
}

/** True when [value] is one of the known genre keys. */
export function isValidStoryGenre(value: unknown): value is string {
  return typeof value === "string" && STORY_GENRES.includes(value);
}

/** True when [value] is a whole index into the offered options. */
export function isValidStoryBranchIndex(value: unknown): value is number {
  return (
    typeof value === "number" &&
    Number.isInteger(value) &&
    value >= 0 &&
    value < STORY_OPTION_COUNT
  );
}

/** The uid whose turn it is after [turnCount] turns have been played. */
export function storyTurnUid(players: string[], turnCount: number): string {
  return players[turnCount % players.length];
}

/** Whether the story has all its turns. */
export function isStoryComplete(turnCount: number): boolean {
  return turnCount >= STORY_TURN_COUNT;
}
