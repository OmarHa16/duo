// Game callables (Section 3). The server decides whether a round is allowed:
// clients never write game state or ad progress directly.

import { FieldValue, getFirestore } from "firebase-admin/firestore";
import { notifySameBrainInvite } from "./push";
import { HttpsError, onCall, type CallableRequest } from "firebase-functions/v2/https";
import {
  ADS_TO_UNLOCK_DAY,
  isDayNear,
  isGameKey,
  isLobbyOpen,
  isSameBrainComplete,
  isValidSameBrainIndex,
  isValidSameBrainPick,
  isValidSameBrainQuestionIds,
  nextAdCount,
  roundAccess,
} from "./games_logic";

const REGION = "us-central1";

function db() {
  return getFirestore();
}

function requireUid(request: CallableRequest<unknown>): string {
  const uid = request.auth?.uid;
  if (!uid) throw new HttpsError("unauthenticated", "signInRequired");
  return uid;
}

function requireDay(value: unknown): string {
  if (!isDayNear(value, Date.now())) {
    throw new HttpsError("invalid-argument", "invalidDay");
  }
  return value;
}

/** Returns the couple id for [uid], or throws if the user is not paired. */
async function coupleFor(uid: string): Promise<string> {
  const me = await db().collection("users").doc(uid).get();
  const coupleId = me.get("coupleId") as string | null | undefined;
  if (!coupleId) throw new HttpsError("failed-precondition", "notPaired");
  return coupleId;
}

/**
 * Starts a round. Free rounds are one per game per couple, for life. After
 * that the day must be unlocked by rewarded ads, or the couple must be premium.
 */
export const startGameRound = onCall({ region: REGION }, async (request) => {
  const uid = requireUid(request);
  const game = request.data?.game;
  if (!isGameKey(game)) throw new HttpsError("invalid-argument", "invalidGame");
  const day = requireDay(request.data?.day);
  const coupleId = await coupleFor(uid);

  const coupleRef = db().collection("couples").doc(coupleId);
  const gameRef = coupleRef.collection("gameStates").doc(game);
  const adRef = coupleRef.collection("adProgress").doc(day);

  const access = await db().runTransaction(async (tx) => {
    const [coupleSnap, gameSnap, adSnap] = await Promise.all([
      tx.get(coupleRef),
      tx.get(gameRef),
      tx.get(adRef),
    ]);
    if (!coupleSnap.exists) throw new HttpsError("failed-precondition", "notPaired");
    const members = (coupleSnap.get("members") as string[] | undefined) ?? [];
    if (!members.includes(uid)) {
      throw new HttpsError("permission-denied", "notMember");
    }

    const result = roundAccess({
      freeRoundUsed: gameSnap.get("freeRoundUsed") === true,
      adCount: (adSnap.get("adCount") as number | undefined) ?? 0,
      premium: coupleSnap.get("premium") === true,
    });
    if (result === "needsUnlock") {
      throw new HttpsError("failed-precondition", "roundLocked");
    }
    if (result === "free") {
      tx.set(
        gameRef,
        { freeRoundUsed: true, updatedAt: FieldValue.serverTimestamp() },
        { merge: true },
      );
    }
    return result;
  });

  return { access };
});

/**
 * Records one rewarded ad for [day]. Real ad verification is not wired yet, so
 * this only runs when DUO_MOCK_ADS=true (development). In production it is
 * refused until ad-network verification exists.
 */
export const recordRewardedAd = onCall({ region: REGION }, async (request) => {
  const uid = requireUid(request);
  if (process.env.DUO_MOCK_ADS !== "true") {
    throw new HttpsError("failed-precondition", "adsNotConfigured");
  }
  const day = requireDay(request.data?.day);
  const coupleId = await coupleFor(uid);

  const coupleRef = db().collection("couples").doc(coupleId);
  const adRef = coupleRef.collection("adProgress").doc(day);

  const adCount = await db().runTransaction(async (tx) => {
    const adSnap = await tx.get(adRef);
    const current = (adSnap.get("adCount") as number | undefined) ?? 0;
    const next = nextAdCount(current);
    tx.set(
      adRef,
      { adCount: next, updatedAt: FieldValue.serverTimestamp() },
      { merge: true },
    );
    return next;
  });

  return { adCount, unlocked: adCount >= ADS_TO_UNLOCK_DAY };
});

// ---- Same Brain (Section 4) -------------------------------------------------
// One round document per couple: couples/{id}/sameBrainRounds/current. Clients
// read it; these callables are the only writers.

function sameBrainRoundRef(coupleId: string) {
  return db()
    .collection("couples")
    .doc(coupleId)
    .collection("sameBrainRounds")
    .doc("current");
}

/** Millis of an invite timestamp, or null while the server timestamp is pending. */
function invitedAtMs(value: unknown): number | null {
  if (value && typeof (value as { toMillis?: unknown }).toMillis === "function") {
    return (value as { toMillis(): number }).toMillis();
  }
  return null;
}

/**
 * Sends a Same Brain invite. The inviter joins at once; the partner has five
 * minutes to join. Refused while another round is still open.
 */
export const inviteSameBrain = onCall({ region: REGION }, async (request) => {
  const uid = requireUid(request);
  const questionIds = request.data?.questionIds;
  if (!isValidSameBrainQuestionIds(questionIds)) {
    throw new HttpsError("invalid-argument", "invalidQuestions");
  }
  const coupleId = await coupleFor(uid);
  const roundRef = sameBrainRoundRef(coupleId);

  await db().runTransaction(async (tx) => {
    const snap = await tx.get(roundRef);
    const status = snap.get("status") as string | undefined;
    if (snap.exists && status !== "done") {
      const openedAt = invitedAtMs(snap.get("invitedAt"));
      const lobbyStillOpen = openedAt !== null && isLobbyOpen(openedAt, Date.now());
      if (status === "playing" || lobbyStillOpen) {
        throw new HttpsError("failed-precondition", "roundInProgress");
      }
    }
    tx.set(roundRef, {
      status: "lobby",
      invitedBy: uid,
      invitedAt: FieldValue.serverTimestamp(),
      joined: [uid],
      questionIds,
      answers: {},
    });
  });

  await notifySameBrainInvite(coupleId, uid);
  return {};
});

/** Joins the partner's open Same Brain invite within the lobby window. */
export const joinSameBrain = onCall({ region: REGION }, async (request) => {
  const uid = requireUid(request);
  const coupleId = await coupleFor(uid);
  const roundRef = sameBrainRoundRef(coupleId);

  await db().runTransaction(async (tx) => {
    const snap = await tx.get(roundRef);
    if (!snap.exists) throw new HttpsError("failed-precondition", "noInvite");
    if (snap.get("status") !== "lobby") {
      throw new HttpsError("failed-precondition", "notInLobby");
    }
    if (snap.get("invitedBy") === uid) {
      throw new HttpsError("failed-precondition", "ownInvite");
    }
    const joined = (snap.get("joined") as string[] | undefined) ?? [];
    if (joined.includes(uid)) {
      throw new HttpsError("failed-precondition", "alreadyJoined");
    }
    const openedAt = invitedAtMs(snap.get("invitedAt"));
    if (openedAt === null || !isLobbyOpen(openedAt, Date.now())) {
      throw new HttpsError("failed-precondition", "lobbyExpired");
    }
    tx.update(roundRef, {
      status: "playing",
      joined: FieldValue.arrayUnion(uid),
    });
  });

  return {};
});

/**
 * Records one pick. A null pick is a timed-out question. Each question can be
 * answered once per member; the round is marked done when everyone finished.
 */
export const submitSameBrainPick = onCall({ region: REGION }, async (request) => {
  const uid = requireUid(request);
  const index = request.data?.index;
  const pick = request.data?.pick;
  if (!isValidSameBrainIndex(index)) {
    throw new HttpsError("invalid-argument", "invalidIndex");
  }
  if (!isValidSameBrainPick(pick)) {
    throw new HttpsError("invalid-argument", "invalidPick");
  }
  const coupleId = await coupleFor(uid);
  const roundRef = sameBrainRoundRef(coupleId);

  await db().runTransaction(async (tx) => {
    const snap = await tx.get(roundRef);
    if (!snap.exists || snap.get("status") !== "playing") {
      throw new HttpsError("failed-precondition", "notPlaying");
    }
    const joined = (snap.get("joined") as string[] | undefined) ?? [];
    if (!joined.includes(uid)) {
      throw new HttpsError("permission-denied", "notMember");
    }
    const answers = (snap.get("answers") as Record<string, Record<string, unknown>> | undefined) ?? {};
    const mine = answers[uid] ?? {};
    if (String(index) in mine) {
      throw new HttpsError("failed-precondition", "alreadyAnswered");
    }

    const next = {
      ...answers,
      [uid]: { ...mine, [String(index)]: pick },
    };
    const update: Record<string, unknown> = {
      [`answers.${uid}.${index}`]: pick,
    };
    if (isSameBrainComplete(joined, next)) update.status = "done";
    tx.update(roundRef, update);
  });

  return {};
});
