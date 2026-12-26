import { test } from "node:test";
import assert from "node:assert/strict";
import {
  WYR_CARD_COUNT,
  isValidWyrCardIds,
  isValidWyrChoice,
  isValidWyrIndex,
  isWyrComplete,
} from "./wyr_logic";

function cardIds(count = WYR_CARD_COUNT): string[] {
  return Array.from({ length: count }, (_, i) => `wyr_${String(i + 1).padStart(3, "0")}`);
}

test("accepts exactly ten distinct card ids", () => {
  assert.equal(isValidWyrCardIds(cardIds()), true);
});

test("rejects wrong length, repeats, bad format and non-arrays", () => {
  assert.equal(isValidWyrCardIds(cardIds(9)), false);
  assert.equal(isValidWyrCardIds(cardIds(11)), false);
  const repeated = cardIds();
  repeated[1] = repeated[0];
  assert.equal(isValidWyrCardIds(repeated), false);
  const bad = cardIds();
  bad[0] = "../etc";
  assert.equal(isValidWyrCardIds(bad), false);
  assert.equal(isValidWyrCardIds("wyr_001"), false);
});

test("index must be an integer inside the round", () => {
  assert.equal(isValidWyrIndex(0), true);
  assert.equal(isValidWyrIndex(9), true);
  assert.equal(isValidWyrIndex(10), false);
  assert.equal(isValidWyrIndex(-1), false);
  assert.equal(isValidWyrIndex(1.5), false);
});

test("choice is only A (0) or B (1)", () => {
  assert.equal(isValidWyrChoice(0), true);
  assert.equal(isValidWyrChoice(1), true);
  assert.equal(isValidWyrChoice(2), false);
  assert.equal(isValidWyrChoice(null), false);
});

test("complete only when every joined member picked every card", () => {
  const all = Object.fromEntries(
    Array.from({ length: WYR_CARD_COUNT }, (_, i) => [String(i), 0]),
  );
  const almost = { ...all };
  delete (almost as Record<string, unknown>)["9"];
  assert.equal(isWyrComplete(["a", "b"], { a: all, b: all }), true);
  assert.equal(isWyrComplete(["a", "b"], { a: all, b: almost }), false);
  assert.equal(isWyrComplete(["a", "b"], { a: all }), false);
});
