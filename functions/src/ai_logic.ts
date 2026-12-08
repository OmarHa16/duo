/** Free users get this many AI sessions; premium users are unlimited. */
export const FREE_SESSION_LIMIT = 1;

/** Replies stay short so the mediator never lectures (spec §2.10). */
export const MAX_REPLY_WORDS = 150;

export type SessionDecision =
  | { allowed: true }
  | { allowed: false; reason: "upgradeRequired" };

/** Escapes characters that have a meaning inside a regular expression. */
function escapeRegExp(value: string): string {
  return value.replace(/[.*+?^${}()|[\]\\]/g, "\\$&");
}

/**
 * True when [text] contains any keyword as a whole word, ignoring case.
 * Whole-word matching keeps "diet" from matching "die".
 */
export function containsFlaggedKeyword(
  text: string,
  keywords: readonly string[],
): boolean {
  return keywords.some((keyword) => {
    const pattern = new RegExp(`\\b${escapeRegExp(keyword)}\\b`, "i");
    return pattern.test(text);
  });
}

/** Cuts [text] down to at most [maxWords] whitespace-separated words. */
export function limitWords(text: string, maxWords: number): string {
  const words = text.trim().split(/\s+/);
  if (words.length <= maxWords) return text;
  return words.slice(0, maxWords).join(" ");
}

/** Decides whether the caller may start another AI session. */
export function canStartSession(input: {
  isPremium: boolean;
  sessionsUsed: number;
}): SessionDecision {
  if (input.isPremium) return { allowed: true };
  if (input.sessionsUsed < FREE_SESSION_LIMIT) return { allowed: true };
  return { allowed: false, reason: "upgradeRequired" };
}

/** Words that mean someone may be at risk: the AI stops and shows help. */
export const CRISIS_KEYWORDS: readonly string[] = [
  "suicide",
  "kill myself",
  "end my life",
  "self harm",
  "self-harm",
];

/** Abuse, threats and violence: the AI does not mediate these. */
export const SAFETY_KEYWORDS: readonly string[] = [
  "abuse",
  "abusive",
  "threaten",
  "hit you",
  "beat you",
  "rape",
  "stalk",
];

export type AiFlag = "crisis" | "safety";

/** Classifies a message before any model call. Crisis wins over safety. */
export function classifyMessage(text: string): AiFlag | null {
  if (containsFlaggedKeyword(text, CRISIS_KEYWORDS)) return "crisis";
  if (containsFlaggedKeyword(text, SAFETY_KEYWORDS)) return "safety";
  return null;
}

/** An apology letter must say something real (spec §2.4). */
export const MIN_LETTER_CHARS = 80;
export const MAX_LETTER_CHARS = 2000;

/** True when [text] is long enough to count as an apology letter. */
export function isValidLetter(text: string): boolean {
  const length = text.trim().length;
  return length >= MIN_LETTER_CHARS && length <= MAX_LETTER_CHARS;
}

/** True when every member of the couple has a truthy entry in [values]. */
export function everyMemberHas(
  members: readonly string[],
  values: Record<string, unknown>,
): boolean {
  return (
    members.length === 2 && members.every((member) => Boolean(values[member]))
  );
}
