import { test } from "node:test";
import assert from "node:assert/strict";
import { inviteCopy, SAME_BRAIN_PUSH_TYPE } from "./push_logic";

test("the invite push names the inviter in the partner's language", () => {
  const copy = inviteCopy("fr", "Ana");
  assert.equal(copy.title, "Même cerveau");
  assert.match(copy.body, /^Ana vous invite/);
});

test("an unknown or missing language falls back to English", () => {
  assert.equal(inviteCopy(undefined, "Ana").title, "Same Brain");
  assert.equal(inviteCopy("de", "Ana").title, "Same Brain");
});

test("a missing inviter name uses the partner wording instead", () => {
  assert.match(inviteCopy("en", "   ").body, /^Your partner invited you/);
  assert.match(inviteCopy("es", "").body, /^Tu pareja te invitó/);
});

test("the push type is stable", () => {
  assert.equal(SAME_BRAIN_PUSH_TYPE, "same_brain_invite");
});
