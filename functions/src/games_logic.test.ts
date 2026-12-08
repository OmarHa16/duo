import { test } from "node:test";
import assert from "node:assert/strict";
import {
  ADS_TO_UNLOCK_DAY,
  SAME_BRAIN_LOBBY_MS,
  isDayNear,
  isGameKey,
  isLobbyOpen,
  isSameBrainComplete,
  isValidSameBrainIndex,
  isValidSameBrainPick,
  isValidSameBrainQuestionIds,
  nextAdCount,
  roundAccess,
} from "./games_logic";

test("a Same Brain lobby stays open for five minutes after the invite", () => {
  const invitedAt = Date.parse("2026-12-08T12:00:00Z");
  assert.equal(isLobbyOpen(invitedAt, invitedAt), true);
  assert.equal(isLobbyOpen(invitedAt, invitedAt + SAME_BRAIN_LOBBY_MS), true);
  assert.equal(isLobbyOpen(invitedAt, invitedAt + SAME_BRAIN_LOBBY_MS + 1), false);
});

test("Same Brain indices must be inside the ten-question round", () => {
  assert.equal(isValidSameBrainIndex(0), true);
  assert.equal(isValidSameBrainIndex(9), true);
  assert.equal(isValidSameBrainIndex(10), false);
  assert.equal(isValidSameBrainIndex(-1), false);
  assert.equal(isValidSameBrainIndex(1.5), false);
  assert.equal(isValidSameBrainIndex("3"), false);
});

test("Same Brain picks are option 0, option 1, or a timeout (null)", () => {
  assert.equal(isValidSameBrainPick(0), true);
  assert.equal(isValidSameBrainPick(1), true);
  assert.equal(isValidSameBrainPick(null), true);
  assert.equal(isValidSameBrainPick(2), false);
  assert.equal(isValidSameBrainPick("0"), false);
});

test("a Same Brain round needs ten distinct question indices", () => {
  assert.equal(isValidSameBrainQuestionIds([0, 1, 2, 3, 4, 5, 6, 7, 8, 9]), true);
  assert.equal(isValidSameBrainQuestionIds([0, 1, 2]), false);
  assert.equal(isValidSameBrainQuestionIds([0, 0, 2, 3, 4, 5, 6, 7, 8, 9]), false);
  assert.equal(isValidSameBrainQuestionIds([-1, 1, 2, 3, 4, 5, 6, 7, 8, 9]), false);
});

test("a Same Brain round is complete only when every member answered all ten", () => {
  const full: Record<string, unknown> = {};
  for (let i = 0; i < 10; i++) full[String(i)] = null;
  const joined = ["a", "b"];
  assert.equal(isSameBrainComplete(joined, { a: full, b: full }), true);
  assert.equal(isSameBrainComplete(joined, { a: full }), false);
  const partial = { ...full };
  delete partial["9"];
  assert.equal(isSameBrainComplete(joined, { a: full, b: partial }), false);
});

test("the first round of a game is free", () => {
  assert.equal(roundAccess({ freeRoundUsed: false, adCount: 0, premium: false }), "free");
});

test("a used free round needs the day unlocked", () => {
  assert.equal(roundAccess({ freeRoundUsed: true, adCount: 0, premium: false }), "needsUnlock");
  assert.equal(roundAccess({ freeRoundUsed: true, adCount: 2, premium: false }), "needsUnlock");
});

test("three ads unlock the day", () => {
  assert.equal(
    roundAccess({ freeRoundUsed: true, adCount: ADS_TO_UNLOCK_DAY, premium: false }),
    "unlockedToday",
  );
});

test("premium plays without limits", () => {
  assert.equal(roundAccess({ freeRoundUsed: true, adCount: 0, premium: true }), "premium");
});

test("ad count is capped at the unlock threshold", () => {
  let count = 0;
  for (let i = 0; i < 5; i++) count = nextAdCount(count);
  assert.equal(count, ADS_TO_UNLOCK_DAY);
});

test("only known game keys are accepted", () => {
  assert.equal(isGameKey("guess_my_day"), true);
  assert.equal(isGameKey("would_you_rather"), true);
  assert.equal(isGameKey("two_truths"), true);
  assert.equal(isGameKey("story_builder"), true);
  assert.equal(isGameKey("same_brain"), true);
  assert.equal(isGameKey("dragons"), false);
  assert.equal(isGameKey(42), false);
});

test("days within a day either side of now are accepted", () => {
  const now = Date.parse("2026-12-08T12:00:00Z");
  assert.equal(isDayNear("2026-12-08", now), true);
  assert.equal(isDayNear("2026-12-07", now), true);
  assert.equal(isDayNear("2026-12-09", now), true);
});

test("days further away and malformed values are rejected", () => {
  const now = Date.parse("2026-12-08T12:00:00Z");
  assert.equal(isDayNear("2026-12-05", now), false);
  assert.equal(isDayNear("2027-01-01", now), false);
  assert.equal(isDayNear("08/12/2026", now), false);
  assert.equal(isDayNear("2026-02-30", now), false);
  assert.equal(isDayNear(null, now), false);
});
