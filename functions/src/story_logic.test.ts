import { test } from "node:test";
import assert from "node:assert/strict";
import {
  STORY_SENTENCE_MAX_LENGTH,
  STORY_TURN_COUNT,
  isStoryComplete,
  isValidStoryBranchIndex,
  isValidStoryGenre,
  isValidStoryOptions,
  isValidStorySentence,
  storyTurnUid,
} from "./story_logic";

test("accepts a non-blank sentence within the limit", () => {
  assert.equal(isValidStorySentence("We met in the rain."), true);
  assert.equal(isValidStorySentence("x".repeat(STORY_SENTENCE_MAX_LENGTH)), true);
});

test("rejects blank, too long, and non-string sentences", () => {
  assert.equal(isValidStorySentence("   "), false);
  assert.equal(isValidStorySentence("x".repeat(STORY_SENTENCE_MAX_LENGTH + 1)), false);
  assert.equal(isValidStorySentence(7), false);
});

test("options must be exactly three valid sentences", () => {
  assert.equal(isValidStoryOptions(["a", "b", "c"]), true);
  assert.equal(isValidStoryOptions(["a", "b"]), false);
  assert.equal(isValidStoryOptions(["a", "", "c"]), false);
});

test("accepts only known genres", () => {
  assert.equal(isValidStoryGenre("sci_fi"), true);
  assert.equal(isValidStoryGenre("horror"), false);
});

test("branch index must be 0 to 2", () => {
  assert.equal(isValidStoryBranchIndex(2), true);
  assert.equal(isValidStoryBranchIndex(3), false);
  assert.equal(isValidStoryBranchIndex(0.5), false);
});

test("turns alternate between the two players, starting with the first", () => {
  const players = ["a", "b"];
  assert.equal(storyTurnUid(players, 0), "a");
  assert.equal(storyTurnUid(players, 1), "b");
  assert.equal(storyTurnUid(players, 2), "a");
});

test("the story completes at the turn count", () => {
  assert.equal(isStoryComplete(STORY_TURN_COUNT - 1), false);
  assert.equal(isStoryComplete(STORY_TURN_COUNT), true);
});
