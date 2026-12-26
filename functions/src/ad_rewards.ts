// AdMob server-side reward callback. Google calls this URL after a user
// finishes a rewarded ad. The reward counts only when the signature checks out
// and the transaction has not been counted before.

import { getFirestore } from "firebase-admin/firestore";
import { onRequest } from "firebase-functions/v2/https";
import {
  findVerifierKey,
  parseSignedQuery,
  verifyRewardSignature,
  type VerifierKey,
} from "./ad_reward_logic";
import { isDayNear, nextAdCount } from "./games_logic";

const REGION = "us-central1";
const VERIFIER_KEYS_URL =
  "https://www.gstatic.com/admob/reward/verifier-keys.json";

let cachedKeys: VerifierKey[] | null = null;

/** Google's published verifier keys, fetched once per instance. */
async function verifierKeys(): Promise<VerifierKey[]> {
  if (cachedKeys) return cachedKeys;
  const response = await fetch(VERIFIER_KEYS_URL);
  if (!response.ok) throw new Error(`verifier keys HTTP ${response.status}`);
  const body = (await response.json()) as {
    keys?: { keyId?: unknown; pem?: unknown }[];
  };
  const keys: VerifierKey[] = [];
  for (const key of body.keys ?? []) {
    if (typeof key.keyId === "number" && typeof key.pem === "string") {
      keys.push({ keyId: key.keyId, pem: key.pem });
    }
  }
  cachedKeys = keys;
  return keys;
}

/**
 * Counts one verified reward for the couple of [uid] on [day], once per
 * AdMob transaction id. Returns false when the user is not paired.
 */
async function recordVerifiedReward(
  uid: string,
  day: string,
  transactionId: string,
): Promise<"counted" | "duplicate" | "notPaired"> {
  const db = getFirestore();
  const userSnap = await db.collection("users").doc(uid).get();
  const coupleId = userSnap.get("coupleId") as string | null | undefined;
  if (!coupleId) return "notPaired";

  const rewardRef = db.collection("admobRewards").doc(transactionId);
  const adRef = db
    .collection("couples")
    .doc(coupleId)
    .collection("adProgress")
    .doc(day);

  return db.runTransaction(async (tx) => {
    const seen = await tx.get(rewardRef);
    if (seen.exists) return "duplicate" as const;
    const adSnap = await tx.get(adRef);
    const current = (adSnap.get("adCount") as number | undefined) ?? 0;
    tx.set(rewardRef, { uid, day, createdAt: new Date() });
    tx.set(
      adRef,
      { adCount: nextAdCount(current), updatedAt: new Date() },
      { merge: true },
    );
    return "counted" as const;
  });
}

/**
 * Receives AdMob's signed reward callback. Query parameters: user_id (the
 * Duo uid we set on the ad), custom_data (the day, YYYY-MM-DD) and
 * transaction_id, plus the signature fields.
 */
export const admobRewardCallback = onRequest(
  { region: REGION },
  async (req, res) => {
    const rawQuery = (req.originalUrl ?? req.url ?? "").split("?")[1] ?? "";
    const parsed = parseSignedQuery(rawQuery);
    if (!parsed) {
      res.status(400).send("missing signature");
      return;
    }

    let key: VerifierKey | null;
    try {
      key = findVerifierKey(await verifierKeys(), parsed.keyId);
    } catch (error) {
      console.error("admob verifier keys unavailable", error);
      res.status(503).send("keys unavailable");
      return;
    }
    if (!key || !verifyRewardSignature(parsed.message, parsed.signature, key.pem)) {
      res.status(403).send("bad signature");
      return;
    }

    const uid = parsed.params["user_id"];
    const day = parsed.params["custom_data"];
    const transactionId = parsed.params["transaction_id"];
    // AdMob's URL verification sends a validly signed test callback with no
    // user_id or custom_data. Accept it so the URL can be saved; record nothing.
    if (!uid && !day) {
      res.status(200).send("verified; no reward recorded");
      return;
    }
    if (!uid || !transactionId || !isDayNear(day, Date.now())) {
      res.status(400).send("bad parameters");
      return;
    }

    const outcome = await recordVerifiedReward(uid, day, transactionId);
    res.status(200).send(outcome);
  },
);
