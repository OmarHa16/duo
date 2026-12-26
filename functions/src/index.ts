// Cloud Functions for Duo (Section 1). Deploy after the Blaze plan is enabled:
// `firebase deploy --only functions`

import { initializeApp } from "firebase-admin/app";
import { FieldValue, Timestamp, getFirestore } from "firebase-admin/firestore";
import * as functionsV1 from "firebase-functions/v1";
import {
  HttpsError,
  onCall,
  type CallableRequest,
} from "firebase-functions/v2/https";

initializeApp();
const db = getFirestore();
const REGION = "us-central1";

export { aiCurrentSession, aiMediate } from "./ai";

export { deleteAccount } from "./account";

export { admobRewardCallback } from "./ad_rewards";

export {
  inviteGuessRound,
  joinGuessRound,
  submitGuessAnswers,
  submitGuesses,
} from "./guess";

export {
  inviteSameBrain,
  inviteWyr,
  joinSameBrain,
  joinWyr,
  recordRewardedAd,
  startGameRound,
  submitSameBrainPick,
  submitWyrPick,
  submitTnlRound,
  guessTnl,
  startStoryRound,
  playStoryTurn,
} from "./games";

/** Creates the user's profile document the first time they sign in. */
export const onUserCreate = functionsV1
  .region(REGION)
  .auth.user()
  .onCreate(async (user) => {
    const ref = db.collection("users").doc(user.uid);
    const snapshot = await ref.get();
    if (snapshot.exists) return;
    await ref.set({
      uid: user.uid,
      displayName: user.displayName ?? "",
      photoPath: user.photoURL ?? null,
      onboarded: false,
      coupleId: null,
      createdAt: FieldValue.serverTimestamp(),
    });
  });

/** Error keys match PairingErrorKind names in the Flutter app. */
function pairingError(key: string): HttpsError {
  return new HttpsError("failed-precondition", key);
}

function requireUid(request: CallableRequest<unknown>): string {
  const uid = request.auth?.uid;
  if (!uid) throw new HttpsError("unauthenticated", "signInRequired");
  return uid;
}

function codeFrom(request: CallableRequest<{ code?: unknown }>): string {
  const raw = request.data?.code;
  if (typeof raw !== "string" || raw.trim() === "") {
    throw new HttpsError("invalid-argument", "invalidCode");
  }
  return raw.trim().toUpperCase();
}

/** Looks up a live code and applies the rules shared by lookup and confirm. */
function checkLiveCode(
  data: FirebaseFirestore.DocumentData,
  uid: string,
): string {
  const expiresAt = data.expiresAt as Timestamp;
  if (Timestamp.now().toMillis() >= expiresAt.toMillis()) {
    throw pairingError("expired");
  }
  const ownerUid = data.ownerUid as string;
  if (ownerUid === uid) throw pairingError("ownCode");
  return ownerUid;
}

/** Returns the partner who owns [code], for the confirmation step. */
export const lookupPairingCode = onCall({ region: REGION }, async (request) => {
  const uid = requireUid(request);
  const code = codeFrom(request);
  const snapshot = await db.collection("pairing_codes").doc(code).get();
  if (!snapshot.exists) throw new HttpsError("not-found", "notFound");
  const ownerUid = checkLiveCode(snapshot.data()!, uid);
  const owner = await db.collection("users").doc(ownerUid).get();
  if (owner.get("coupleId") || (await isPaired(uid))) {
    throw pairingError("alreadyPaired");
  }
  return {
    code,
    ownerUid,
    ownerName: (owner.get("displayName") as string | undefined) ?? "",
  };
});

async function isPaired(uid: string): Promise<boolean> {
  const me = await db.collection("users").doc(uid).get();
  return Boolean(me.get("coupleId"));
}

/** Creates the couple, links both profiles and deletes the code. */
export const confirmPairing = onCall({ region: REGION }, async (request) => {
  const uid = requireUid(request);
  const code = codeFrom(request);
  const codeRef = db.collection("pairing_codes").doc(code);
  const coupleRef = db.collection("couples").doc();

  await db.runTransaction(async (tx) => {
    const codeSnap = await tx.get(codeRef);
    if (!codeSnap.exists) throw new HttpsError("not-found", "notFound");
    const ownerUid = checkLiveCode(codeSnap.data()!, uid);

    const meRef = db.collection("users").doc(uid);
    const ownerRef = db.collection("users").doc(ownerUid);
    const [meSnap, ownerSnap] = await Promise.all([
      tx.get(meRef),
      tx.get(ownerRef),
    ]);
    if (meSnap.get("coupleId") || ownerSnap.get("coupleId")) {
      throw pairingError("alreadyPaired");
    }

    tx.set(coupleRef, {
      members: [ownerUid, uid],
      createdAt: FieldValue.serverTimestamp(),
    });
    tx.set(meRef, { coupleId: coupleRef.id }, { merge: true });
    tx.set(ownerRef, { coupleId: coupleRef.id }, { merge: true });
    tx.delete(codeRef);
  });

  return { coupleId: coupleRef.id };
});

/** Removes the couple for both members and clears their links. */
export const unpair = onCall({ region: REGION }, async (request) => {
  const uid = requireUid(request);
  const meRef = db.collection("users").doc(uid);
  const coupleId = (await meRef.get()).get("coupleId") as string | undefined;
  if (!coupleId) return {};

  await db.runTransaction(async (tx) => {
    const coupleRef = db.collection("couples").doc(coupleId);
    const couple = await tx.get(coupleRef);
    const members = (couple.get("members") as string[] | undefined) ?? [uid];
    if (!members.includes(uid)) {
      throw new HttpsError("permission-denied", "notMember");
    }
    tx.delete(coupleRef);
    for (const member of members) {
      tx.set(
        db.collection("users").doc(member),
        { coupleId: null },
        { merge: true },
      );
    }
  });
  return {};
});
export {
  aiAcceptApology,
  aiSessionHistory,
  aiSessionView,
  aiStartApology,
  aiSubmitLetter,
} from "./ai_apology";
