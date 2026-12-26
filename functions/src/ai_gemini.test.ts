import { test } from "node:test";
import assert from "node:assert/strict";

import {
  GEMINI_MODEL,
  buildGeminiRequest,
  readGeminiText,
  readMediation,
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

test("the prompt asks for positives first and love in every reply", () => {
  const body = buildGeminiRequest("k").body as {
    systemInstruction: { parts: { text: string }[] };
  };
  const prompt = body.systemInstruction.parts[0].text;

  assert.ok(prompt.includes("Always start by finding the positive"));
  assert.ok(prompt.includes("Remind both partners"));
  assert.ok(prompt.includes("partnerAdvice"));
});

test("asks the model for JSON with a reply and an optional partner note", () => {
  const body = buildGeminiRequest("k").body as {
    generationConfig: {
      responseMimeType: string;
      responseSchema: { required: string[] };
    };
  };

  assert.equal(body.generationConfig.responseMimeType, "application/json");
  assert.deepEqual(body.generationConfig.responseSchema.required, ["reply"]);
});

test("reads the reply and the partner note from JSON", () => {
  const result = readMediation({
    candidates: [
      {
        content: {
          parts: [
            { text: '{"reply":"You both care.","partnerAdvice":"Call them tonight."}' },
          ],
        },
      },
    ],
  });

  assert.deepEqual(result, {
    reply: "You both care.",
    partnerAdvice: "Call them tonight.",
  });
});

test("a null partner note is read as no note", () => {
  const result = readMediation({
    candidates: [{ content: { parts: [{ text: '{"reply":"Hi","partnerAdvice":null}' }] } }],
  });

  assert.deepEqual(result, { reply: "Hi", partnerAdvice: null });
});

test("plain text that is not JSON becomes the reply", () => {
  const result = readMediation({
    candidates: [{ content: { parts: [{ text: "Just talk gently." }] } }],
  });

  assert.deepEqual(result, { reply: "Just talk gently.", partnerAdvice: null });
});

test("a blocked prompt gives no reply and no note", () => {
  assert.deepEqual(
    readMediation({ promptFeedback: { blockReason: "SAFETY" } }),
    { reply: null, partnerAdvice: null },
  );
});
