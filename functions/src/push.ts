// Sends push messages (Section 4). The token lives in users/{uid}/private/push,
// which only its owner can read, so the server reads it with admin rights.

import { getFirestore } from "firebase-admin/firestore";
import { getMessaging } from "firebase-admin/messaging";
import * as logger from "firebase-functions/logger";
import { inviteCopy, SAME_BRAIN_PUSH_TYPE } from "./push_logic";

/** FCM error for a token the device no longer uses. */
const TOKEN_GONE = "messaging/registration-token-not-registered";

/**
 * Tells the partner about a Same Brain invite from [inviterUid]. Failures are
 * logged, not thrown: the invite is already saved and the partner can still
 * open the game.
 */
export async function notifySameBrainInvite(
  coupleId: string,
  inviterUid: string,
): Promise<void> {
  const db = getFirestore();
  const couple = await db.collection("couples").doc(coupleId).get();
  const members = (couple.get("members") as string[] | undefined) ?? [];
  const partnerUid = members.find((member) => member !== inviterUid);
  if (!partnerUid) return;

  const partnerRef = db.collection("users").doc(partnerUid);
  const tokenRef = partnerRef.collection("private").doc("push");
  const [inviter, partner, tokenSnap] = await Promise.all([
    db.collection("users").doc(inviterUid).get(),
    partnerRef.get(),
    tokenRef.get(),
  ]);

  const token = tokenSnap.get("fcmToken") as string | undefined;
  if (!token) return; // The partner has not allowed notifications yet.

  const copy = inviteCopy(partner.get("language"), inviter.get("displayName"));
  try {
    await getMessaging().send({
      token,
      notification: { title: copy.title, body: copy.body },
      data: { type: SAME_BRAIN_PUSH_TYPE, coupleId },
      android: { priority: "high" },
    });
  } catch (error: unknown) {
    const code = (error as { code?: string }).code;
    if (code === TOKEN_GONE) {
      await tokenRef.delete();
    }
    logger.warn("Same Brain invite push failed", { coupleId, code: code ?? "unknown" });
  }
}
