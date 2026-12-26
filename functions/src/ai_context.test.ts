import { test } from "node:test";
import assert from "node:assert/strict";

import { labelUserTurn, newestVisibleSession, otherMember } from "./ai_context";

test("labels a partner's message with their name", () => {
  assert.equal(labelUserTurn("Omar", "I felt ignored"), "Omar: I felt ignored");
});

test("falls back to a generic label when the name is blank", () => {
  assert.equal(labelUserTurn("   ", "hi"), "Partner: hi");
});

test("finds the other member of the couple", () => {
  assert.equal(otherMember(["a", "b"], "a"), "b");
  assert.equal(otherMember(["a", "b"], "b"), "a");
  assert.equal(otherMember(["a"], "a"), null);
});

test("picks the newest open session and ignores resolved ones", () => {
  const picked = newestVisibleSession([
    { id: "old", status: "active", createdAtMs: 1 },
    { id: "done", status: "resolved", createdAtMs: 9 },
    { id: "new", status: "active", createdAtMs: 5 },
  ]);
  assert.equal(picked?.id, "new");
});

test("keeps a session visible while partners write apology letters", () => {
  const picked = newestVisibleSession([
    { id: "apology", status: "apology", createdAtMs: 7 },
    { id: "older", status: "active", createdAtMs: 2 },
  ]);
  assert.equal(picked?.id, "apology");
});

test("returns null when no session is open", () => {
  assert.equal(
    newestVisibleSession([{ id: "x", status: "resolved", createdAtMs: 1 }]),
    null,
  );
});
