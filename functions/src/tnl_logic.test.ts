import { test } from "node:test";
import assert from "node:assert/strict";
import {
  TNL_STATEMENT_MAX_LENGTH,
  isTnlCorrect,
  isValidTnlIndex,
  isValidTnlStatements,
} from "./tnl_logic";

test("accepts exactly three non-blank statements", () => {
  assert.equal(isValidTnlStatements(["a", "b", "c"]), true);
});

test("rejects the wrong number of statements", () => {
  assert.equal(isValidTnlStatements(["a", "b"]), false);
  assert.equal(isValidTnlStatements(["a", "b", "c", "d"]), false);
  assert.equal(isValidTnlStatements("abc"), false);
});

test("rejects blank and non-string statements", () => {
  assert.equal(isValidTnlStatements(["a", "   ", "c"]), false);
  assert.equal(isValidTnlStatements(["a", 2, "c"]), false);
});

test("rejects a statement over the length limit", () => {
  const long = "x".repeat(TNL_STATEMENT_MAX_LENGTH + 1);
  assert.equal(isValidTnlStatements(["a", long, "c"]), false);
  assert.equal(isValidTnlStatements(["a", "x".repeat(TNL_STATEMENT_MAX_LENGTH), "c"]), true);
});

test("accepts only whole indexes 0 to 2", () => {
  assert.equal(isValidTnlIndex(0), true);
  assert.equal(isValidTnlIndex(2), true);
  assert.equal(isValidTnlIndex(3), false);
  assert.equal(isValidTnlIndex(-1), false);
  assert.equal(isValidTnlIndex(1.5), false);
  assert.equal(isValidTnlIndex("1"), false);
});

test("a guess is correct only when it matches the lie", () => {
  assert.equal(isTnlCorrect(1, 1), true);
  assert.equal(isTnlCorrect(1, 0), false);
});
