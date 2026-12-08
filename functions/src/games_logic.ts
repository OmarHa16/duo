// Pure game rules (Section 3). Mirrors lib/features/games/domain/round_access.dart.
// Kept free of Firebase imports so it can be unit tested.

export const GAME_KEYS = [
  "guess_my_day",
  "would_you_rather",
  "two_truths",
  "story_builder",
  "same_brain",
] as const;
export type GameKey = (typeof GAME_KEYS)[number];

/** Rewarded ads that unlock all games for one calendar day. */
export const ADS_TO_UNLOCK_DAY = 3;

/** How a couple may start a round right now. */
export type RoundAccess = "free" | "unlockedToday" | "premium" | "needsUnlock";

export interface PlayState {
  freeRoundUsed: boolean;
  adCount: number;
  premium: boolean;
}

export function roundAccess(state: PlayState): RoundAccess {
  if (state.premium) return "premium";
  if (!state.freeRoundUsed) return "free";
  if (state.adCount >= ADS_TO_UNLOCK_DAY) return "unlockedToday";
  return "needsUnlock";
}

/** Ad count after one more rewarded ad, capped at ADS_TO_UNLOCK_DAY. */
export function nextAdCount(current: number): number {
  return Math.min(current + 1, ADS_TO_UNLOCK_DAY);
}

export function isGameKey(value: unknown): value is GameKey {
  return typeof value === "string" && (GAME_KEYS as readonly string[]).includes(value);
}

const DAY_PATTERN = /^\d{4}-\d{2}-\d{2}$/;
const MS_PER_DAY = 24 * 60 * 60 * 1000;

/**
 * True for a `YYYY-MM-DD` day within one day either side of [nowMs] (UTC).
 * Stops a client from unlocking or counting ads for arbitrary days, while
 * allowing for timezones.
 */
export function isDayNear(value: unknown, nowMs: number): value is string {
  if (typeof value !== "string" || !DAY_PATTERN.test(value)) return false;
  const dayMs = Date.parse(`${value}T00:00:00Z`);
  if (Number.isNaN(dayMs)) return false;
  const todayMs = Date.UTC(
    new Date(nowMs).getUTCFullYear(),
    new Date(nowMs).getUTCMonth(),
    new Date(nowMs).getUTCDate(),
  );
  return Math.abs(dayMs - todayMs) <= MS_PER_DAY;
}

/** Questions in one Same Brain round. Mirrors sameBrainQuestionCount in Dart. */
export const SAME_BRAIN_QUESTION_COUNT = 10;

/** How long after an invite the partner may still join. Mirrors Dart. */
export const SAME_BRAIN_LOBBY_MS = 5 * 60 * 1000;

/** True while the lobby invited at [invitedAtMs] can still be joined. */
export function isLobbyOpen(invitedAtMs: number, nowMs: number): boolean {
  return nowMs <= invitedAtMs + SAME_BRAIN_LOBBY_MS;
}

/** A question index inside one round. */
export function isValidSameBrainIndex(value: unknown): value is number {
  return (
    Number.isInteger(value) &&
    (value as number) >= 0 &&
    (value as number) < SAME_BRAIN_QUESTION_COUNT
  );
}

/** A pick is option 0, option 1, or null for a timed-out question. */
export function isValidSameBrainPick(value: unknown): value is 0 | 1 | null {
  return value === null || value === 0 || value === 1;
}

/**
 * True for a round's question list: exactly one index per question, each a
 * non-negative integer, with no repeats.
 */
export function isValidSameBrainQuestionIds(value: unknown): value is number[] {
  if (!Array.isArray(value) || value.length !== SAME_BRAIN_QUESTION_COUNT) {
    return false;
  }
  const seen = new Set<number>();
  for (const item of value) {
    if (!Number.isInteger(item) || item < 0 || seen.has(item)) return false;
    seen.add(item);
  }
  return true;
}

/**
 * True when every joined member has answered every question. [answers] maps
 * each uid to its picks keyed by question index, as stored on the round.
 */
export function isSameBrainComplete(
  joined: readonly string[],
  answers: Record<string, Record<string, unknown>>,
): boolean {
  return joined.every((uid) => {
    const picks = answers[uid] ?? {};
    for (let i = 0; i < SAME_BRAIN_QUESTION_COUNT; i++) {
      if (!(String(i) in picks)) return false;
    }
    return true;
  });
}
