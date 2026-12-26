import { test } from "node:test";
import assert from "node:assert/strict";
import {
  GUESS_MAX_VALUE,
  GUESS_QUESTION_COUNT,
  guessScore,
  isValidGuessQuestionIds,
  isValidGuessValues,
} from "./guess_logic";
import { guessInviteCopy, GUESS_PUSH_TYPE } from "./push_logic";

test("a round uses five distinct non-negative question indices", () => {
  assert.equal(GUESS_QUESTION_COUNT, 5);
  assert.equal(isValidGuessQuestionIds([0, 1, 2, 3, 4]), true);
  assert.equal(isValidGuessQuestionIds([0, 1, 2, 3]), false);
  assert.equal(isValidGuessQuestionIds([0, 1, 2, 3, 3]), false);
  assert.equal(isValidGuessQuestionIds([0, 1, 2, 3, -1]), false);
  assert.equal(isValidGuessQuestionIds([0, 1, 2, 3, 1.5]), false);
  assert.equal(isValidGuessQuestionIds("01234"), false);
});

test("answers and guesses are five whole numbers in range", () => {
  assert.equal(isValidGuessValues([0, 1, 2, 3, 4]), true);
  assert.equal(isValidGuessValues([1, 2, 3, 4, GUESS_MAX_VALUE]), true);
  assert.equal(isValidGuessValues([0, 1, 2, 3]), false);
  assert.equal(isValidGuessValues([0, 1, 2, 3, GUESS_MAX_VALUE + 1]), false);
  assert.equal(isValidGuessValues([0, 1, 2, 3, -1]), false);
  assert.equal(isValidGuessValues([0, 1, 2, 3, "4"]), false);
});

test("score counts matching answers and guesses by position", () => {
  assert.equal(guessScore([1, 2, 3, 4, 0], [1, 2, 0, 4, 0]), 4);
  assert.equal(guessScore([1, 1, 1, 1, 1], [2, 2, 2, 2, 2]), 0);
});

test("guess invite copy names the inviter in the partner's language", () => {
  assert.equal(GUESS_PUSH_TYPE, "guess_my_day_invite");
  const en = guessInviteCopy("en", "Omar");
  assert.equal(en.title, "Guess My Day");
  assert.match(en.body, /Omar invited you/);
  const fr = guessInviteCopy("fr", "Omar");
  assert.equal(fr.title, "Devine ma journée");
});

test("guess invite copy falls back to English and a generic name", () => {
  const copy = guessInviteCopy("xx", "   ");
  assert.equal(copy.title, "Guess My Day");
  assert.match(copy.body, /^Your partner invited you/);
});
