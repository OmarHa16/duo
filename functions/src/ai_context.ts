// Pure helpers for the shared partner chat (spec §2.10). Kept free of Firebase
// so they can be tested directly.

/** Prefixes a partner's message with their name, so the model knows who said it. */
export function labelUserTurn(authorName: string, text: string): string {
  const name = authorName.trim() || "Partner";
  return `${name}: ${text}`;
}

/** The partner who is not [uid], or null when the couple has no second member. */
export function otherMember(
  members: readonly string[],
  uid: string,
): string | null {
  return members.find((member) => member !== uid) ?? null;
}

/** Statuses the shared chat still shows: chatting, or writing apology letters. */
const VISIBLE_STATUSES: readonly string[] = ["active", "apology"];

/** The newest session still open in the shared chat, or null when there is none. */
export function newestVisibleSession<T extends { status: string; createdAtMs: number }>(
  sessions: readonly T[],
): T | null {
  let best: T | null = null;
  for (const session of sessions) {
    if (!VISIBLE_STATUSES.includes(session.status)) continue;
    if (best === null || session.createdAtMs > best.createdAtMs) best = session;
  }
  return best;
}
