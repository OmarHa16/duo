// Game callables (Section 3). The server decides whether a round is allowed:
// clients never write game state or ad progress directly.

import { FieldValue, getFirestore } from "firebase-admin/firestore";
import { randomUUID } from "node:crypto";
import { notifySameBrainInvite, notifyWyrInvite } from "./push";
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
import {
  isValidWyrCardIds,
  isValidWyrChoice,
  isValidWyrIndex,
  isWyrComplete,
} from "./wyr_logic";
import {
  STORY_OPTION_COUNT,
  isStoryComplete,
  isValidStoryBranchIndex,
  isValidStoryGenre,
  isValidStoryOptions,
  isValidStorySentence,
  storyTurnUid,
} from "./story_logic";
import {
  isTnlCorrect,
  isValidTnlIndex,
  isValidTnlStatements,
} from "./tnl_logic";

const REGION = "us-central1";

export function db() {
  return getFirestore();
}

export function requireUid(request: CallableRequest<unknown>): string {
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
export async function coupleFor(uid: string): Promise<string> {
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

// ---- Would You Rather, long distance -----------------------------------------
// One round document per couple: couples/{id}/wyrRounds/current. Each partner's
// picks live in couples/{id}/wyrAnswers/{roundId}_{uid}, readable only by that
// partner, so nobody sees the other's picks until the round is done. At done,
// both partners' picks are copied onto the round for the reveal.

function wyrRoundRef(coupleId: string) {
  return db().collection("couples").doc(coupleId).collection("wyrRounds").doc("current");
}

function wyrAnswerRef(coupleId: string, roundId: string, uid: string) {
  return db()
    .collection("couples")
    .doc(coupleId)
    .collection("wyrAnswers")
    .doc(`${roundId}_${uid}`);
}

/** Sends a Would You Rather invite. Refused while another round is still open. */
export const inviteWyr = onCall({ region: REGION }, async (request) => {
  const uid = requireUid(request);
  const cardIds = request.data?.cardIds;
  if (!isValidWyrCardIds(cardIds)) {
    throw new HttpsError("invalid-argument", "invalidCards");
  }
  const coupleId = await coupleFor(uid);
  const roundRef = wyrRoundRef(coupleId);
  const roundId = randomUUID();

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
      roundId,
      invitedBy: uid,
      invitedAt: FieldValue.serverTimestamp(),
      joined: [uid],
      cardIds,
      picks: {},
    });
  });

  await notifyWyrInvite(coupleId, uid);
  return {};
});

/** Joins the partner's open Would You Rather invite within the lobby window. */
export const joinWyr = onCall({ region: REGION }, async (request) => {
  const uid = requireUid(request);
  const coupleId = await coupleFor(uid);
  const roundRef = wyrRoundRef(coupleId);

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
 * Records one pick (0 = A, 1 = B) for card [index]. Each card can be answered
 * once per member. When every member has picked every card, the round is done
 * and all picks are copied onto the round.
 */
export const submitWyrPick = onCall({ region: REGION }, async (request) => {
  const uid = requireUid(request);
  const index = request.data?.index;
  const choice = request.data?.choice;
  if (!isValidWyrIndex(index)) {
    throw new HttpsError("invalid-argument", "invalidIndex");
  }
  if (!isValidWyrChoice(choice)) {
    throw new HttpsError("invalid-argument", "invalidChoice");
  }
  const coupleId = await coupleFor(uid);
  const roundRef = wyrRoundRef(coupleId);

  await db().runTransaction(async (tx) => {
    const snap = await tx.get(roundRef);
    if (!snap.exists || snap.get("status") !== "playing") {
      throw new HttpsError("failed-precondition", "notPlaying");
    }
    const joined = (snap.get("joined") as string[] | undefined) ?? [];
    if (!joined.includes(uid)) {
      throw new HttpsError("permission-denied", "notMember");
    }
    const roundId = snap.get("roundId") as string;

    // Read every member's answers before writing anything.
    const answerRefs = joined.map((member) => wyrAnswerRef(coupleId, roundId, member));
    const answerSnaps = await Promise.all(answerRefs.map((ref) => tx.get(ref)));
    const picksByUid: Record<string, Record<string, unknown>> = {};
    joined.forEach((member, i) => {
      picksByUid[member] = (answerSnaps[i].data() as Record<string, unknown>) ?? {};
    });
    if (String(index) in picksByUid[uid]) {
      throw new HttpsError("failed-precondition", "alreadyAnswered");
    }

    const myRef = wyrAnswerRef(coupleId, roundId, uid);
    tx.set(
      myRef,
      { uid, roundId, [String(index)]: choice },
      { merge: true },
    );

    picksByUid[uid] = { ...picksByUid[uid], [String(index)]: choice };
    if (isWyrComplete(joined, picksByUid)) {
      tx.update(roundRef, { status: "done", picks: picksByUid });
    }
  });

  return {};
});

// ---- Two Truths & a Lie, long distance ---------------------------------------
// One round document per couple: couples/{id}/tnlRounds/current, readable by
// both partners. The lie's index is kept in couples/{id}/tnlSecrets/current,
// which no client can read. The guess callable copies it onto the round once
// the guess is in, so the reveal can show it.

function tnlRoundRef(coupleId: string) {
  return db().collection("couples").doc(coupleId).collection("tnlRounds").doc("current");
}

function tnlSecretRef(coupleId: string) {
  return db().collection("couples").doc(coupleId).collection("tnlSecrets").doc("current");
}

/** Writes a new round: three statements and the index of the lie. Refused while a round is waiting for its guess. */
export const submitTnlRound = onCall({ region: REGION }, async (request) => {
  const uid = requireUid(request);
  const statements = request.data?.statements;
  const lieIndex = request.data?.lieIndex;
  if (!isValidTnlStatements(statements)) {
    throw new HttpsError("invalid-argument", "invalidStatements");
  }
  if (!isValidTnlIndex(lieIndex)) {
    throw new HttpsError("invalid-argument", "invalidLie");
  }
  const coupleId = await coupleFor(uid);
  const roundRef = tnlRoundRef(coupleId);
  const secretRef = tnlSecretRef(coupleId);
  const roundId = randomUUID();

  await db().runTransaction(async (tx) => {
    const snap = await tx.get(roundRef);
    if (snap.exists && snap.get("status") === "guessing") {
      throw new HttpsError("failed-precondition", "roundInProgress");
    }
    tx.set(roundRef, {
      roundId,
      status: "guessing",
      writerUid: uid,
      statements: statements.map((s) => s.trim()),
      createdAt: FieldValue.serverTimestamp(),
    });
    tx.set(secretRef, { roundId, lieIndex });
  });
  return {};
});

/** Records the guesser's pick. Only the partner who did not write the round may guess. */
export const guessTnl = onCall({ region: REGION }, async (request) => {
  const uid = requireUid(request);
  const guess = request.data?.index;
  if (!isValidTnlIndex(guess)) {
    throw new HttpsError("invalid-argument", "invalidIndex");
  }
  const coupleId = await coupleFor(uid);
  const roundRef = tnlRoundRef(coupleId);
  const secretRef = tnlSecretRef(coupleId);

  await db().runTransaction(async (tx) => {
    const [roundSnap, secretSnap] = await Promise.all([
      tx.get(roundRef),
      tx.get(secretRef),
    ]);
    if (!roundSnap.exists || roundSnap.get("status") !== "guessing") {
      throw new HttpsError("failed-precondition", "notGuessing");
    }
    if (roundSnap.get("writerUid") === uid) {
      throw new HttpsError("failed-precondition", "ownRound");
    }
    const lieIndex = secretSnap.get("lieIndex") as number | undefined;
    if (
      lieIndex === undefined ||
      secretSnap.get("roundId") !== roundSnap.get("roundId")
    ) {
      throw new HttpsError("failed-precondition", "notGuessing");
    }
    tx.update(roundRef, {
      status: "done",
      guessedIndex: guess,
      lieIndex,
      correct: isTnlCorrect(lieIndex, guess),
    });
  });
  return {};
});

// ---- Story Builder, long distance -------------------------------------------
// One round document per couple: couples/{id}/storyRounds/current, readable by
// both partners. Turns alternate between the two members, starting with the
// partner who started the round. The offered options for the next turn are
// stored on the round so both phones show the same choices.

function storyRoundRef(coupleId: string) {
  return db().collection("couples").doc(coupleId).collection("storyRounds").doc("current");
}

/** Starts a story. Refused while a story is still being written. */
export const startStoryRound = onCall({ region: REGION }, async (request) => {
  const uid = requireUid(request);
  const seedText = request.data?.seedText;
  const genre = request.data?.genre;
  const options = request.data?.options;
  if (!isValidStorySentence(seedText)) {
    throw new HttpsError("invalid-argument", "invalidSeed");
  }
  if (!isValidStoryGenre(genre)) {
    throw new HttpsError("invalid-argument", "invalidGenre");
  }
  if (!isValidStoryOptions(options)) {
    throw new HttpsError("invalid-argument", "invalidOptions");
  }
  const coupleId = await coupleFor(uid);
  const coupleSnap = await db().collection("couples").doc(coupleId).get();
  const members = (coupleSnap.get("members") as string[] | undefined) ?? [];
  if (members.length !== 2 || !members.includes(uid)) {
    throw new HttpsError("failed-precondition", "notPaired");
  }
  const partner = members.find((m) => m !== uid) as string;
  const roundRef = storyRoundRef(coupleId);

  await db().runTransaction(async (tx) => {
    const snap = await tx.get(roundRef);
    if (snap.exists && snap.get("status") === "playing") {
      throw new HttpsError("failed-precondition", "roundInProgress");
    }
    tx.set(roundRef, {
      roundId: randomUUID(),
      status: "playing",
      players: [uid, partner],
      genre,
      seedText: seedText.trim(),
      options,
      turns: [],
      createdAt: FieldValue.serverTimestamp(),
    });
  });
  return {};
});

/**
 * Plays the current turn. Pass [sentence] to write one, or [branchIndex] to
 * take one of the stored options. Every turn except the last also stores the
 * next turn's options.
 */
export const playStoryTurn = onCall({ region: REGION }, async (request) => {
  const uid = requireUid(request);
  const sentence = request.data?.sentence;
  const branchIndex = request.data?.branchIndex;
  const nextOptions = request.data?.nextOptions;
  const usesBranch = branchIndex !== undefined && branchIndex !== null;
  if (usesBranch ? !isValidStoryBranchIndex(branchIndex) : !isValidStorySentence(sentence)) {
    throw new HttpsError("invalid-argument", "invalidTurn");
  }
  const coupleId = await coupleFor(uid);
  const roundRef = storyRoundRef(coupleId);

  await db().runTransaction(async (tx) => {
    const snap = await tx.get(roundRef);
    if (!snap.exists || snap.get("status") !== "playing") {
      throw new HttpsError("failed-precondition", "notPlaying");
    }
    const players = snap.get("players") as string[];
    const turns = (snap.get("turns") as { uid: string; text: string }[] | undefined) ?? [];
    if (storyTurnUid(players, turns.length) !== uid) {
      throw new HttpsError("failed-precondition", "notYourTurn");
    }
    const offered = snap.get("options") as string[];
    let text: string;
    if (usesBranch) {
      if (!isValidStoryBranchIndex(branchIndex) || branchIndex >= offered.length) {
        throw new HttpsError("invalid-argument", "badBranch");
      }
      text = offered[branchIndex];
    } else {
      text = (sentence as string).trim();
    }
    const newTurns = [...turns, { uid, text }];
    if (isStoryComplete(newTurns.length)) {
      tx.update(roundRef, { turns: newTurns, status: "done", options: [] });
      return;
    }
    if (!isValidStoryOptions(nextOptions)) {
      throw new HttpsError("invalid-argument", "invalidOptions");
    }
    tx.update(roundRef, { turns: newTurns, options: nextOptions });
  });
  return {};
});
