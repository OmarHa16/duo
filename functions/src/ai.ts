// AI problem fixer (Section 6). The client never calls Gemini: this callable
// checks the caller, applies the session rule, screens the message and holds
// the key in Secret Manager (spec §2.10).

import { FieldValue, getFirestore } from "firebase-admin/firestore";
import { defineSecret } from "firebase-functions/params";
import {
  HttpsError,
  onCall,
  type CallableRequest,
} from "firebase-functions/v2/https";
import {
  MAX_REPLY_WORDS,
  canStartSession,
  classifyMessage,
  containsFlaggedKeyword,
  limitWords,
  SAFETY_KEYWORDS,
  type AiFlag,
} from "./ai_logic";
import { buildGeminiRequest, readGeminiText } from "./ai_gemini";

const REGION = "us-central1";
const MAX_MESSAGE_CHARS = 1000;
const HISTORY_LIMIT = 12;

const geminiApiKey = defineSecret("GEMINI_API_KEY");

function db() {
  return getFirestore();
}

export function requireUid(request: CallableRequest<unknown>): string {
  const uid = request.auth?.uid;
  if (!uid) throw new HttpsError("unauthenticated", "signInRequired");
  return uid;
}

function requireMessage(value: unknown): string {
  if (typeof value !== "string") {
    throw new HttpsError("invalid-argument", "invalidMessage");
  }
  const text = value.trim();
  if (text.length === 0 || text.length > MAX_MESSAGE_CHARS) {
    throw new HttpsError("invalid-argument", "invalidMessage");
  }
  return text;
}

/** Returns the couple id for [uid] and whether the couple is premium. */
async function coupleFor(
  uid: string,
): Promise<{ coupleId: string; isPremium: boolean }> {
  const me = await db().collection("users").doc(uid).get();
  const coupleId = me.get("coupleId") as string | null | undefined;
  if (!coupleId) throw new HttpsError("failed-precondition", "notPaired");
  const couple = await db().collection("couples").doc(coupleId).get();
  return { coupleId, isPremium: couple.get("premium") === true };
}

async function startSessionIfAllowed(
  coupleId: string,
  isPremium: boolean,
): Promise<string> {
  const sessions = db().collection("couples").doc(coupleId).collection("aiSessions");
  const count = (await sessions.count().get()).data().count;
  const decision = canStartSession({ isPremium, sessionsUsed: count });
  if (!decision.allowed) {
    throw new HttpsError("resource-exhausted", "upgradeRequired");
  }
  const ref = sessions.doc();
  await ref.set({ status: "active", createdAt: FieldValue.serverTimestamp() });
  return ref.id;
}

/** Removes a session that never got a reply, so a failed call costs nothing. */
async function discardSession(coupleId: string, sessionId: string): Promise<void> {
  await db()
    .collection("couples")
    .doc(coupleId)
    .collection("aiSessions")
    .doc(sessionId)
    .delete();
}

async function requireActiveSession(
  coupleId: string,
  sessionId: string,
): Promise<void> {
  const ref = db()
    .collection("couples")
    .doc(coupleId)
    .collection("aiSessions")
    .doc(sessionId);
  const snap = await ref.get();
  if (!snap.exists || snap.get("status") !== "active") {
    throw new HttpsError("failed-precondition", "sessionNotActive");
  }
}

/** Last few messages, oldest first, for the model's context. */
async function recentHistory(
  coupleId: string,
  sessionId: string,
): Promise<{ role: "user" | "ai"; text: string }[]> {
  const snap = await db()
    .collection("couples")
    .doc(coupleId)
    .collection("aiSessions")
    .doc(sessionId)
    .collection("messages")
    .orderBy("createdAt", "desc")
    .limit(HISTORY_LIMIT)
    .get();
  return snap.docs
    .map((doc) => ({
      role: doc.get("role") as "user" | "ai",
      text: doc.get("text") as string,
    }))
    .reverse();
}

async function saveTurn(
  coupleId: string,
  sessionId: string,
  uid: string,
  userText: string,
  aiText: string | null,
): Promise<void> {
  const messages = db()
    .collection("couples")
    .doc(coupleId)
    .collection("aiSessions")
    .doc(sessionId)
    .collection("messages");
  const batch = db().batch();
  batch.set(messages.doc(), {
    role: "user",
    authorUid: uid,
    text: userText,
    createdAt: FieldValue.serverTimestamp(),
  });
  if (aiText !== null) {
    batch.set(messages.doc(), {
      role: "ai",
      text: aiText,
      createdAt: FieldValue.serverTimestamp(),
    });
  }
  await batch.commit();
}

/** Asks Gemini for a reply. Returns null when the model refuses or is empty. */
async function askGemini(
  apiKey: string,
  history: { role: "user" | "ai"; text: string }[],
): Promise<string | null> {
  const request = buildGeminiRequest(apiKey, history);
  const response = await fetch(request.url, {
    method: "POST",
    headers: request.headers,
    body: JSON.stringify(request.body),
  });
  if (!response.ok) throw new HttpsError("internal", "aiUnavailable");
  return readGeminiText(await response.json());
}

/** Output screening: the model's reply must not contain a safety keyword. */
function screenReply(reply: string | null): AiFlag | null {
  if (reply === null) return "safety";
  return containsFlaggedKeyword(reply, SAFETY_KEYWORDS) ? "safety" : null;
}

export const aiMediate = onCall(
  { region: REGION, secrets: [geminiApiKey], timeoutSeconds: 60 },
  async (request) => {
    const uid = requireUid(request);
    const text = requireMessage(request.data?.message);
    const { coupleId, isPremium } = await coupleFor(uid);

    const requested = request.data?.sessionId;
    const isNewSession = typeof requested !== "string";
    let sessionId: string;
    if (typeof requested === "string") {
      await requireActiveSession(coupleId, requested);
      sessionId = requested;
    } else {
      sessionId = await startSessionIfAllowed(coupleId, isPremium);
    }

    const inputFlag = classifyMessage(text);
    if (inputFlag !== null) {
      await saveTurn(coupleId, sessionId, uid, text, null);
      return { sessionId, reply: null, flag: inputFlag };
    }

    const history = await recentHistory(coupleId, sessionId);
    let raw: string | null;
    try {
      raw = await askGemini(geminiApiKey.value(), [
        ...history,
        { role: "user", text },
      ]);
    } catch (error: unknown) {
      if (isNewSession) await discardSession(coupleId, sessionId);
      throw error;
    }
    const outputFlag = screenReply(raw);
    const reply = outputFlag === null && raw ? limitWords(raw, MAX_REPLY_WORDS) : null;
    await saveTurn(coupleId, sessionId, uid, text, reply);
    return { sessionId, reply, flag: outputFlag };
  },
);
