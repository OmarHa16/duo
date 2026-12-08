import { test } from "node:test";
import assert from "node:assert/strict";

import {
  FREE_SESSION_LIMIT,
  canStartSession,
  classifyMessage,
  containsFlaggedKeyword,
  everyMemberHas,
  isValidLetter,
  limitWords,
} from "./ai_logic";

test("flags a blocked keyword regardless of case", () => {
  assert.equal(containsFlaggedKeyword("He said I should DIE", ["die"]), true);
});

test("does not flag a keyword inside a longer word", () => {
  assert.equal(containsFlaggedKeyword("We studied diet plans", ["die"]), false);
});

test("passes ordinary text when no keyword matches", () => {
  assert.equal(
    containsFlaggedKeyword("We argued about the dishes", ["die"]),
    false,
  );
});

test("keeps a reply of exactly the limit unchanged", () => {
  const words = Array.from({ length: 150 }, (_, i) => `w${i}`).join(" ");

  assert.equal(limitWords(words, 150), words);
});

test("cuts a reply longer than the limit down to the limit", () => {
  const words = Array.from({ length: 200 }, (_, i) => `w${i}`).join(" ");

  assert.equal(limitWords(words, 150).split(" ").length, 150);
});

test("a free user may start one session", () => {
  assert.deepEqual(
    canStartSession({ isPremium: false, sessionsUsed: 0 }),
    { allowed: true },
  );
});

test("a free user is blocked from a second session with an upgrade reason", () => {
  assert.equal(FREE_SESSION_LIMIT, 1);
  assert.deepEqual(
    canStartSession({ isPremium: false, sessionsUsed: 1 }),
    { allowed: false, reason: "upgradeRequired" },
  );
});

test("a premium user is never limited by session count", () => {
  assert.deepEqual(
    canStartSession({ isPremium: true, sessionsUsed: 50 }),
    { allowed: true },
  );
});

test("classifies crisis language before anything else", () => {
  assert.equal(classifyMessage("I want to end my life"), "crisis");
});

test("classifies abuse or threats as safety", () => {
  assert.equal(classifyMessage("he will hit you tonight"), "safety");
});

test("leaves an ordinary argument unflagged", () => {
  assert.equal(classifyMessage("we fought about the holiday"), null);
});

test("rejects an apology letter under 80 characters", () => {
  assert.equal(isValidLetter("I am sorry."), false);
});

test("accepts an apology letter of exactly 80 characters", () => {
  assert.equal(isValidLetter("a".repeat(80)), true);
});

test("rejects an apology letter over 2000 characters", () => {
  assert.equal(isValidLetter("a".repeat(2001)), false);
});

test("a letter of only spaces does not count toward the minimum", () => {
  assert.equal(isValidLetter(" ".repeat(120)), false);
});

test("a session is only fully accepted when both members have accepted", () => {
  const members = ["uid-a", "uid-b"];
  assert.equal(everyMemberHas(members, { "uid-a": true }), false);
  assert.equal(everyMemberHas(members, { "uid-a": true, "uid-b": true }), true);
});
