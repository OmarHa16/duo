// Long-distance Guess My Day. One round document per couple:
// couples/{id}/guessRounds/current. The inviter answers five questions; the
// partner guesses them from their own phone. Answers live in a subcollection
// that only the answerer can read until the round is done.

import { FieldValue } from "firebase-admin/firestore";
import { HttpsError, onCall } from "firebase-functions/v2/https";
import { db, coupleFor, requireUid } from "./games";
import {
  GUESS_QUESTION_COUNT,
  isValidGuessQuestionIds,
  isValidGuessValues,
} from "./guess_logic";
import { notifyGuessInvite } from "./push";

const REGION = "us-central1";

function guessRoundRef(coupleId: string) {
  return db()
    .collection("couples")
    .doc(coupleId)
    .collection("guessRounds")
    .doc("current");
}

/** Statuses of an open round. A round in any of these blocks a new invite. */
const OPEN_STATUSES = ["lobby", "answering", "guessing"];

/**
 * Starts a long-distance round and tells the partner. The inviter is the
 * answerer. Refused while another round is still open.
 */
export const inviteGuessRound = onCall({ region: REGION }, async (request) => {
  const uid = requireUid(request);
  const questionIds = request.data?.questionIds;
  if (!isValidGuessQuestionIds(questionIds)) {
    throw new HttpsError("invalid-argument", "invalidQuestions");
  }
  const coupleId = await coupleFor(uid);
  const roundRef = guessRoundRef(coupleId);

  await db().runTransaction(async (tx) => {
    const snap = await tx.get(roundRef);
    const status = snap.get("status") as string | undefined;
    if (snap.exists && OPEN_STATUSES.includes(status ?? "")) {
      throw new HttpsError("failed-precondition", "roundInProgress");
    }
    tx.set(roundRef, {
      status: "lobby",
      invitedBy: uid,
      invitedAt: FieldValue.serverTimestamp(),
      joined: [uid],
      questionIds,
      guesses: null,
    });
  });

  await notifyGuessInvite(coupleId, uid);
  return {};
});

/** Joins the partner's open invite. The partner becomes the guesser. */
export const joinGuessRound = onCall({ region: REGION }, async (request) => {
  const uid = requireUid(request);
  const coupleId = await coupleFor(uid);
  const roundRef = guessRoundRef(coupleId);

  await db().runTransaction(async (tx) => {
    const snap = await tx.get(roundRef);
    if (!snap.exists) throw new HttpsError("failed-precondition", "noInvite");
    if (snap.get("status") !== "lobby") {
      throw new HttpsError("failed-precondition", "notInLobby");
    }
    if (snap.get("invitedBy") === uid) {
      throw new HttpsError("failed-precondition", "ownInvite");
    }
    tx.update(roundRef, {
      status: "answering",
      joined: FieldValue.arrayUnion(uid),
    });
  });

  return {};
});

/**
 * The answerer submits all answers at once. Only the answerer can write them,
 * and only while the round is waiting for answers.
 */
export const submitGuessAnswers = onCall({ region: REGION }, async (request) => {
  const uid = requireUid(request);
  const values = request.data?.values;
  if (!isValidGuessValues(values)) {
    throw new HttpsError("invalid-argument", "invalidAnswers");
  }
  const coupleId = await coupleFor(uid);
  const roundRef = guessRoundRef(coupleId);
  const answersRef = roundRef.collection("answers").doc(uid);

  await db().runTransaction(async (tx) => {
    const snap = await tx.get(roundRef);
    if (!snap.exists || snap.get("status") !== "answering") {
      throw new HttpsError("failed-precondition", "notAnswering");
    }
    if (snap.get("invitedBy") !== uid) {
      throw new HttpsError("permission-denied", "notAnswerer");
    }
    tx.set(answersRef, { values, submittedAt: FieldValue.serverTimestamp() });
    tx.update(roundRef, { status: "guessing" });
  });

  return {};
});

/**
 * The guesser submits all five guesses. The round is then done and both
 * partners can see the answers.
 */
export const submitGuesses = onCall({ region: REGION }, async (request) => {
  const uid = requireUid(request);
  const values = request.data?.values;
  if (!isValidGuessValues(values) || values.length !== GUESS_QUESTION_COUNT) {
    throw new HttpsError("invalid-argument", "invalidGuesses");
  }
  const coupleId = await coupleFor(uid);
  const roundRef = guessRoundRef(coupleId);

  await db().runTransaction(async (tx) => {
    const snap = await tx.get(roundRef);
    if (!snap.exists || snap.get("status") !== "guessing") {
      throw new HttpsError("failed-precondition", "notGuessing");
    }
    const joined = (snap.get("joined") as string[] | undefined) ?? [];
    if (snap.get("invitedBy") === uid || !joined.includes(uid)) {
      throw new HttpsError("permission-denied", "notGuesser");
    }
    tx.update(roundRef, { status: "done", guesses: values });
  });

  return {};
});
