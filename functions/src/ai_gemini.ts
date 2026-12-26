// Gemini request and response shaping (Section 6). Pure functions so they can
// be tested without network access. The API key is passed in, never stored.

export const GEMINI_MODEL = "gemini-3.5-flash-lite";
const GEMINI_BASE = "https://generativelanguage.googleapis.com/v1beta";
const MAX_OUTPUT_TOKENS = 600;

/**
 * How the mediator thinks (spec §2.10, love-first). Both partners are equal and
 * loved. Every user turn is labelled with the author's name.
 */
export const MEDIATOR_PROMPT = [
  "You are a warm mediator for a couple who are apart. Both partners are equal and loved. Never take sides.",
  "Always start by finding the positive: name what each partner cares about and what is good in their relationship, sincerely and specifically.",
  "Then help solve the problem with love: suggest one or two small, concrete steps both can take. Frame them kindly, never as blame.",
  "Remind both partners, briefly and genuinely, of their love for each other. Do not be cheesy.",
  "Every user message starts with the author's name. Speak to both partners and use their names where it helps.",
  "Never diagnose either person or name a mental health condition.",
  "Reply in the language the partners write in. Keep the reply under 150 words.",
  "Also write partnerAdvice: a short, kind note (under 60 words) from the mediator to the partner who did NOT write the latest message. It should help them respond with love and remind them of their love. Use null when no note is needed.",
  'Respond only with JSON: {"reply": string, "partnerAdvice": string or null}.',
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
      generationConfig: {
        maxOutputTokens: MAX_OUTPUT_TOKENS,
        temperature: 0.6,
        responseMimeType: "application/json",
        responseSchema: {
          type: "OBJECT",
          properties: {
            reply: { type: "STRING" },
            partnerAdvice: { type: "STRING", nullable: true },
          },
          required: ["reply"],
        },
      },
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

/** One mediation result: the reply to the writer and an optional note for the other partner. */
export interface Mediation {
  reply: string | null;
  partnerAdvice: string | null;
}

/**
 * Reads the JSON the model was asked for. If the text is not JSON, the whole
 * text is the reply, so an unexpected answer still reaches the partner.
 */
export function readMediation(response: unknown): Mediation {
  const text = readGeminiText(response);
  if (text === null) return { reply: null, partnerAdvice: null };
  let parsed: unknown;
  try {
    parsed = JSON.parse(text);
  } catch {
    return { reply: text, partnerAdvice: null };
  }
  if (typeof parsed !== "object" || parsed === null) {
    return { reply: text, partnerAdvice: null };
  }
  const body = parsed as { reply?: unknown; partnerAdvice?: unknown };
  return {
    reply: nonEmpty(body.reply),
    partnerAdvice: nonEmpty(body.partnerAdvice),
  };
}

function nonEmpty(value: unknown): string | null {
  if (typeof value !== "string") return null;
  const trimmed = value.trim();
  return trimmed.length > 0 ? trimmed : null;
}
