// Gemini request and response shaping (Section 6). Pure functions so they can
// be tested without network access. The API key is passed in, never stored.

export const GEMINI_MODEL = "gemini-3.5-flash-lite";
const GEMINI_BASE = "https://generativelanguage.googleapis.com/v1beta";
const MAX_OUTPUT_TOKENS = 300;

/** Spec §2.10: neutral, brief, never diagnosing, never picking a side. */
export const MEDIATOR_PROMPT = [
  "You help a couple resolve a disagreement. Never take sides.",
  "Never diagnose either person or name a mental health condition.",
  "Keep every reply under 150 words.",
  "Acknowledge both feelings, then suggest one small next step.",
].join(" ");

/** Categories screened at BLOCK_MEDIUM_AND_ABOVE (spec §2.10). */
const SAFETY_CATEGORIES = [
  "HARM_CATEGORY_HARASSMENT",
  "HARM_CATEGORY_HATE_SPEECH",
  "HARM_CATEGORY_SEXUALLY_EXPLICIT",
  "HARM_CATEGORY_DANGEROUS_CONTENT",
];

export type ChatTurn = { role: "user" | "ai"; text: string };

export interface GeminiRequest {
  url: string;
  headers: Record<string, string>;
  body: unknown;
}

/** Builds the HTTP request for one generateContent call. */
export function buildGeminiRequest(
  apiKey: string,
  history: readonly ChatTurn[] = [],
): GeminiRequest {
  return {
    url: `${GEMINI_BASE}/models/${GEMINI_MODEL}:generateContent`,
    headers: {
      "Content-Type": "application/json",
      "x-goog-api-key": apiKey,
    },
    body: {
      systemInstruction: { parts: [{ text: MEDIATOR_PROMPT }] },
      contents: history.map((turn) => ({
        role: turn.role === "ai" ? "model" : "user",
        parts: [{ text: turn.text }],
      })),
      generationConfig: { maxOutputTokens: MAX_OUTPUT_TOKENS, temperature: 0.6 },
      safetySettings: SAFETY_CATEGORIES.map((category) => ({
        category,
        threshold: "BLOCK_MEDIUM_AND_ABOVE",
      })),
    },
  };
}

/**
 * Returns the reply text, or null when the model blocked the prompt or sent
 * no text. Anything unexpected in the shape counts as no reply.
 */
export function readGeminiText(response: unknown): string | null {
  if (typeof response !== "object" || response === null) return null;
  const body = response as {
    promptFeedback?: { blockReason?: string };
    candidates?: { content?: { parts?: { text?: unknown }[] } }[];
  };
  if (body.promptFeedback?.blockReason) return null;
  const parts = body.candidates?.[0]?.content?.parts ?? [];
  const text = parts
    .map((part) => (typeof part.text === "string" ? part.text : ""))
    .join("")
    .trim();
  return text.length > 0 ? text : null;
}
