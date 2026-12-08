// Apology letter phase and session history for the AI problem fixer (spec
// §2.4). Letters are revealed only when both are in, and a session resolves
// only when both partners accept.

import { getFirestore } from "firebase-admin/firestore";
import { HttpsError, onCall, type CallableRequest } from "firebase-functions/v2/https";
import { everyMemberHas, isValidLetter } from "./ai_logic";
import { requireUid } from "./ai";

const REGION = "us-central1";
const HISTORY_LIMIT = 50;

type Phase = "active" | "apology" | "resolved";

function db() {
  return getFirestore();
}

/** The caller's couple and its members; rejects anyone outside the couple. */
async function memberContext(
  uid: string,
): Promise<{ coupleId: string; members: string[] }> {
  const me = await db().collection("users").doc(uid).get();
  const coupleId = me.get("coupleId") as string | null | undefined;
  if (!coupleId) throw new HttpsError("failed-precondition", "notPaired");
  const couple = await db().collection("couples").doc(coupleId).get();
  const members = (couple.get("members") as string[] | undefined) ?? [];
  if (!members.includes(uid)) {
    throw new HttpsError("permission-denied", "notMember");
  }
  return { coupleId, members };
}

function requireSessionId(value: unknown): string {
  if (typeof value !== "string" || value.length === 0) {
    throw new HttpsError("invalid-argument", "invalidSession");
  }
  return value;
}

function sessionRef(coupleId: string, sessionId: string) {
  return db()
    .collection("couples")
    .doc(coupleId)
    .collection("aiSessions")
    .doc(sessionId);
}

function requirePhase(status: unknown, phase: Phase): void {
  if (status !== phase) {
    throw new HttpsError("failed-precondition", "wrongPhase");
  }
}

function lettersOf(data: Record<string, unknown> | undefined): Record<string, unknown> {
  return (data?.letters as Record<string, unknown> | undefined) ?? {};
}

function acceptedOf(data: Record<string, unknown> | undefined): Record<string, unknown> {
  return (data?.accepted as Record<string, unknown> | undefined) ?? {};
}

export const aiStartApology = onCall(
  { region: REGION, timeoutSeconds: 30 },
  async (request: CallableRequest<Record<string, unknown>>) => {
    const uid = requireUid(request);
    const { coupleId } = await memberContext(uid);
    const sessionId = requireSessionId(request.data?.sessionId);
    const ref = sessionRef(coupleId, sessionId);
    const snap = await ref.get();
    if (!snap.exists) throw new HttpsError("not-found", "sessionNotFound");
    requirePhase(snap.get("status"), "active");

    const replies = await ref
      .collection("messages")
      .where("role", "==", "ai")
      .limit(1)
      .get();
    if (replies.empty) {
      throw new HttpsError("failed-precondition", "noResolution");
    }
    await ref.update({ status: "apology" });
    return { phase: "apology" };
  },
);

export const aiSubmitLetter = onCall(
  { region: REGION, timeoutSeconds: 30 },
  async (request: CallableRequest<Record<string, unknown>>) => {
    const uid = requireUid(request);
    const { coupleId } = await memberContext(uid);
    const sessionId = requireSessionId(request.data?.sessionId);
    const letter = request.data?.letter;
    if (typeof letter !== "string" || !isValidLetter(letter)) {
      throw new HttpsError("invalid-argument", "invalidLetter");
    }
    const ref = sessionRef(coupleId, sessionId);
    const snap = await ref.get();
    if (!snap.exists) throw new HttpsError("not-found", "sessionNotFound");
    requirePhase(snap.get("status"), "apology");
    if (lettersOf(snap.data())[uid] !== undefined) {
      throw new HttpsError("failed-precondition", "letterAlreadySent");
    }
    await ref.update({ [`letters.${uid}`]: letter.trim() });
    return { submitted: true };
  },
);

export const aiAcceptApology = onCall(
  { region: REGION, timeoutSeconds: 30 },
  async (request: CallableRequest<Record<string, unknown>>) => {
    const uid = requireUid(request);
    const { coupleId, members } = await memberContext(uid);
    const sessionId = requireSessionId(request.data?.sessionId);
    const ref = sessionRef(coupleId, sessionId);

    return db().runTransaction(async (tx) => {
      const snap = await tx.get(ref);
      if (!snap.exists) throw new HttpsError("not-found", "sessionNotFound");
      requirePhase(snap.get("status"), "apology");
      const data = snap.data() as Record<string, unknown>;
      if (!everyMemberHas(members, lettersOf(data))) {
        throw new HttpsError("failed-precondition", "lettersIncomplete");
      }
      const accepted = { ...acceptedOf(data), [uid]: true };
      const phase: Phase = everyMemberHas(members, accepted)
        ? "resolved"
        : "apology";
      tx.update(ref, { [`accepted.${uid}`]: true, status: phase });
      return { phase };
    });
  },
);

export const aiSessionView = onCall(
  { region: REGION, timeoutSeconds: 30 },
  async (request: CallableRequest<Record<string, unknown>>) => {
    const uid = requireUid(request);
    const { coupleId, members } = await memberContext(uid);
    const sessionId = requireSessionId(request.data?.sessionId);
    const snap = await sessionRef(coupleId, sessionId).get();
    if (!snap.exists) throw new HttpsError("not-found", "sessionNotFound");

    const data = snap.data() as Record<string, unknown>;
    const letters = lettersOf(data);
    const accepted = acceptedOf(data);
    const partner = members.find((member) => member !== uid) ?? "";
    const bothLetters = everyMemberHas(members, letters);
    return {
      phase: snap.get("status") as Phase,
      myLetter: (letters[uid] as string | undefined) ?? null,
      // Letters are revealed together, so the partner's stays hidden until
      // both are in.
      partnerLetter: bothLetters ? (letters[partner] as string) : null,
      myAccepted: accepted[uid] === true,
      partnerAccepted: accepted[partner] === true,
    };
  },
);

export const aiSessionHistory = onCall(
  { region: REGION, timeoutSeconds: 30 },
  async (request: CallableRequest<Record<string, unknown>>) => {
    const uid = requireUid(request);
    const { coupleId } = await memberContext(uid);
    const snap = await db()
      .collection("couples")
      .doc(coupleId)
      .collection("aiSessions")
      .orderBy("createdAt", "desc")
      .limit(HISTORY_LIMIT)
      .get();
    return {
      sessions: snap.docs.map((doc) => ({
        sessionId: doc.id,
        phase: doc.get("status") as Phase,
        createdAtMs: (doc.get("createdAt") as { toMillis(): number } | undefined)?.toMillis() ?? null,
      })),
    };
  },
);
