// Pure Would You Rather long-distance rules (Section 3). Mirrors
// lib/features/games/domain/wyr_round.dart. Free of Firebase imports so it can
// be unit tested.

/** Cards in one long-distance Would You Rather round. Mirrors Dart. */
export const WYR_CARD_COUNT = 10;

const WYR_CARD_ID = /^wyr_\d{3}$/;

/** True for a round's card list: exactly [WYR_CARD_COUNT] distinct card ids. */
export function isValidWyrCardIds(value: unknown): value is string[] {
  if (!Array.isArray(value) || value.length !== WYR_CARD_COUNT) return false;
  const seen = new Set<string>();
  for (const item of value) {
    if (typeof item !== "string" || !WYR_CARD_ID.test(item) || seen.has(item)) {
      return false;
    }
    seen.add(item);
  }
  return true;
}

/** A card index inside one round. */
export function isValidWyrIndex(value: unknown): value is number {
  return Number.isInteger(value) && (value as number) >= 0 && (value as number) < WYR_CARD_COUNT;
}

/** A choice is option 0 (A) or option 1 (B). */
export function isValidWyrChoice(value: unknown): value is 0 | 1 {
  return value === 0 || value === 1;
}

/**
 * True when every joined member has picked every card. [picksByUid] maps each
 * uid to its picks keyed by card index, as stored in their answers document.
 */
export function isWyrComplete(
  joined: readonly string[],
  picksByUid: Record<string, Record<string, unknown>>,
): boolean {
  return joined.every((uid) => {
    const picks = picksByUid[uid] ?? {};
    for (let i = 0; i < WYR_CARD_COUNT; i++) {
      if (!(String(i) in picks)) return false;
    }
    return true;
  });
}
