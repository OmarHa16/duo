// AI problem fixer (Section 6). The client never calls Gemini: this callable
// checks the caller, applies the session rule, screens the message and holds
// the key in Secret Manager (spec §2.10).
//
// Both partners share one active session per couple. Every partner message is
// labelled with the author's name, so the mediator sees both sides. The model
// can also leave a short note for the partner who did not write the latest
// message; that note waits in the couple's aiAdvice collection until it is read.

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
import { labelUserTurn, newestVisibleSession, otherMember } from "./ai_context";
import {
  buildGeminiRequest,
  readMediation,
  type Mediation,
} from "./ai_gemini";

const REGION = "us-central1";
const MAX_MESSAGE_CHARS = 1000;
const HISTORY_LIMIT = 12;
const SESSION_SCAN_LIMIT = 10;
const TRANSCRIPT_LIMIT = 60;
const MAX_ADVICE_WORDS = 60;

const geminiApiKey = defineSecret("GEMINI_API_KEY");

type Role = "user" | "ai";
type Turn = { role: Role; text: string };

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

interface CoupleContext {
  coupleId: string;
  isPremium: boolean;
  members: string[];
}

/** The couple for [uid], its premium flag and its members. */
async function coupleFor(uid: string): Promise<CoupleContext> {
  const me = await db().collection("users").doc(uid).get();
  const coupleId = me.get("coupleId") as string | null | undefined;
  if (!coupleId) throw new HttpsError("failed-precondition", "notPaired");
  const couple = await db().collection("couples").doc(coupleId).get();
  const members = (couple.get("members") as string[] | undefined) ?? [uid];
  return {
    coupleId,
    isPremium: couple.get("premium") === true,
    members,
  };
}

/** Display names for the couple's members, keyed by uid. */
async function namesFor(members: readonly string[]): Promise<Map<string, string>> {
  const snaps = await Promise.all(
    members.map((member) => db().collection("users").doc(member).get()),
  );
  const names = new Map<string, string>();
  members.forEach((member, index) => {
    const name = snaps[index].get("displayName") as string | undefined;
    names.set(member, name ?? "");
  });
  return names;
}

function sessionsRef(coupleId: string) {
  return db().collection("couples").doc(coupleId).collection("aiSessions");
}

async function startSessionIfAllowed(
  coupleId: string,
  isPremium: boolean,
): Promise<string> {
  const sessions = sessionsRef(coupleId);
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
  await sessionsRef(coupleId).doc(sessionId).delete();
}

async function requireActiveSession(
  coupleId: string,
  sessionId: string,
): Promise<void> {
  const snap = await sessionsRef(coupleId).doc(sessionId).get();
  if (!snap.exists || snap.get("status") !== "active") {
    throw new HttpsError("failed-precondition", "sessionNotActive");
  }
}

function messagesRef(coupleId: string, sessionId: string) {
  return sessionsRef(coupleId).doc(sessionId).collection("messages");
}

/**
 * Last few messages, oldest first. Partner messages carry the author's name
 * so the model can tell the two people apart.
 */
async function recentHistory(
  coupleId: string,
  sessionId: string,
  names: Map<string, string>,
): Promise<Turn[]> {
  const snap = await messagesRef(coupleId, sessionId)
    .orderBy("createdAt", "desc")
    .limit(HISTORY_LIMIT)
    .get();
  return snap.docs
    .map((doc) => toTurn(doc.data(), names))
    .reverse();
}

function toTurn(data: FirebaseFirestore.DocumentData, names: Map<string, string>): Turn {
  const role = data.role as Role;
  const text = data.text as string;
  if (role === "ai") return { role, text };
  const author = (data.authorUid as string | undefined) ?? "";
  return { role, text: labelUserTurn(names.get(author) ?? "", text) };
}

async function saveTurn(
  coupleId: string,
  sessionId: string,
  uid: string,
  userText: string,
  aiText: string | null,
): Promise<void> {
  const messages = messagesRef(coupleId, sessionId);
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

/** Asks Gemini for a reply and an optional note. Throws when the call fails. */
async function askGemini(apiKey: string, history: Turn[]): Promise<Mediation> {
  const request = buildGeminiRequest(apiKey, history);
  const response = await fetch(request.url, {
    method: "POST",
    headers: request.headers,
    body: JSON.stringify(request.body),
  });
  if (!response.ok) throw new HttpsError("internal", "aiUnavailable");
  return readMediation(await response.json());
}

/** Output screening: the model's text must not contain a safety keyword. */
function screenText(text: string | null): AiFlag | null {
  if (text === null) return "safety";
  return containsFlaggedKeyword(text, SAFETY_KEYWORDS) ? "safety" : null;
}

/** Saves a note for the partner who did not write the message. */
async function saveAdvice(
  coupleId: string,
  sessionId: string,
  forUid: string,
  text: string,
): Promise<void> {
  await db().collection("couples").doc(coupleId).collection("aiAdvice").add({
    forUid,
    sessionId,
    text,
    delivered: false,
    createdAt: FieldValue.serverTimestamp(),
  });
}

export const aiMediate = onCall(
  { region: REGION, secrets: [geminiApiKey], timeoutSeconds: 60 },
  async (request) => {
    const uid = requireUid(request);
    const text = requireMessage(request.data?.message);
    const { coupleId, isPremium, members } = await coupleFor(uid);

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

    const names = await namesFor(members);
    const history = await recentHistory(coupleId, sessionId, names);
    let mediation: Mediation;
    try {
      mediation = await askGemini(geminiApiKey.value(), [
        ...history,
        { role: "user", text: labelUserTurn(names.get(uid) ?? "", text) },
      ]);
    } catch (error: unknown) {
      if (isNewSession) await discardSession(coupleId, sessionId);
      throw error;
    }

    const outputFlag = screenText(mediation.reply);
    const reply =
      outputFlag === null && mediation.reply
        ? limitWords(mediation.reply, MAX_REPLY_WORDS)
        : null;
    await saveTurn(coupleId, sessionId, uid, text, reply);

    const partner = otherMember(members, uid);
    const advice = mediation.partnerAdvice;
    if (outputFlag === null && partner !== null && advice !== null) {
      if (screenText(advice) === null) {
        await saveAdvice(coupleId, sessionId, partner, limitWords(advice, MAX_ADVICE_WORDS));
      }
    }
    return { sessionId, reply, flag: outputFlag };
  },
);

/** The newest active session as both partners see it, with its messages. */
export const aiCurrentSession = onCall({ region: REGION }, async (request) => {
  const uid = requireUid(request);
  const { coupleId, members } = await coupleFor(uid);
  const names = await namesFor(members);

  const recent = await sessionsRef(coupleId)
    .orderBy("createdAt", "desc")
    .limit(SESSION_SCAN_LIMIT)
    .get();
  const candidates = recent.docs.map((doc) => ({
    id: doc.id,
    status: doc.get("status") as string,
    createdAtMs: (doc.get("createdAt")?.toMillis?.() as number | undefined) ?? 0,
  }));
  const active = newestVisibleSession(candidates);

  const messages =
    active === null
      ? []
      : (
          await messagesRef(coupleId, active.id)
            .orderBy("createdAt", "asc")
            .limit(TRANSCRIPT_LIMIT)
            .get()
        ).docs.map((doc) => {
          const data = doc.data();
          const authorUid = (data.authorUid as string | undefined) ?? "";
          return {
            role: data.role as Role,
            text: data.text as string,
            authorName: data.role === "user" ? names.get(authorUid) ?? "" : "",
            isMine: data.role === "user" && authorUid === uid,
          };
        });

  const pending = await db()
    .collection("couples")
    .doc(coupleId)
    .collection("aiAdvice")
    .where("forUid", "==", uid)
    .where("delivered", "==", false)
    .get();
  const advice = pending.docs.map((doc) => doc.get("text") as string);
  if (!pending.empty) {
    const batch = db().batch();
    for (const doc of pending.docs) batch.update(doc.ref, { delivered: true });
    await batch.commit();
  }

  return { sessionId: active?.id ?? null, messages, advice };
});
