// Account deletion (Play policy: users must be able to delete their account
// and data from inside the app). Runs with admin rights because clients may
// never write couples or other users' profiles.

import { getAuth } from "firebase-admin/auth";
import { getFirestore } from "firebase-admin/firestore";
import { HttpsError, onCall, type CallableRequest } from "firebase-functions/v2/https";

const REGION = "us-central1";

function requireUid(request: CallableRequest<unknown>): string {
  const uid = request.auth?.uid;
  if (!uid) throw new HttpsError("unauthenticated", "signInRequired");
  return uid;
}

/**
 * Deletes the caller's account: their couple (with its shared data, which the
 * partner also loses), their pairing codes, their profile and private data,
 * and their sign-in. Order matters: data first, the sign-in last, so a retry
 * after a partial failure still finds the account.
 */
export const deleteAccount = onCall({ region: REGION }, async (request) => {
  const uid = requireUid(request);
  const db = getFirestore();
  const meRef = db.collection("users").doc(uid);
  const coupleId = (await meRef.get()).get("coupleId") as string | undefined;

  if (coupleId) {
    const coupleRef = db.collection("couples").doc(coupleId);
    const couple = await coupleRef.get();
    const members = (couple.get("members") as string[] | undefined) ?? [uid];
    await db.recursiveDelete(coupleRef);
    for (const member of members) {
      if (member === uid) continue;
      await db
        .collection("users")
        .doc(member)
        .set({ coupleId: null }, { merge: true });
    }
  }

  const codes = await db
    .collection("pairing_codes")
    .where("ownerUid", "==", uid)
    .get();
  for (const doc of codes.docs) {
    await doc.ref.delete();
  }

  await db.recursiveDelete(meRef);
  await getAuth().deleteUser(uid);
  return {};
});
