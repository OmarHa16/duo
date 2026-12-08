import { test } from "node:test";
import assert from "node:assert/strict";

import {
  GEMINI_MODEL,
  buildGeminiRequest,
  readGeminiText,
} from "./ai_gemini";

test("sends the key in a header, never in the URL", () => {
  const request = buildGeminiRequest("secret-key");

  assert.equal(request.headers["x-goog-api-key"], "secret-key");
  assert.equal(request.url.includes("secret-key"), false);
  assert.ok(request.url.includes(GEMINI_MODEL));
});

test("maps the app's ai turns to model turns", () => {
  const request = buildGeminiRequest("k", [
    { role: "user", text: "hi" },
    { role: "ai", text: "hello" },
  ]);
  const body = request.body as { contents: { role: string }[] };

  assert.deepEqual(
    body.contents.map((turn) => turn.role),
    ["user", "model"],
  );
});

test("screens all four harm categories at medium and above", () => {
  const body = buildGeminiRequest("k").body as {
    safetySettings: { threshold: string }[];
  };

  assert.equal(body.safetySettings.length, 4);
  for (const setting of body.safetySettings) {
    assert.equal(setting.threshold, "BLOCK_MEDIUM_AND_ABOVE");
  }
});

test("reads the reply text from the first candidate", () => {
  const reply = readGeminiText({
    candidates: [{ content: { parts: [{ text: "Try this." }] } }],
  });

  assert.equal(reply, "Try this.");
});

test("returns null when the prompt was blocked", () => {
  assert.equal(
    readGeminiText({ promptFeedback: { blockReason: "SAFETY" } }),
    null,
  );
});

test("returns null for an empty or malformed response", () => {
  assert.equal(readGeminiText({ candidates: [] }), null);
  assert.equal(readGeminiText(null), null);
  assert.equal(readGeminiText("not json"), null);
});
