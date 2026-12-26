// Pure checks for AdMob server-side reward callbacks. Google signs each
// callback's query string with an ECDSA key; we verify that signature against
// Google's published verifier keys before a reward can count.

import { createVerify } from "node:crypto";

export interface SignedRewardQuery {
  /** The exact text that was signed: everything before "&signature=". */
  message: string;
  /** The signature, still base64url-encoded as Google sent it. */
  signature: string;
  /** The id of the verifier key that made the signature. */
  keyId: string;
  /** Decoded query parameters, for reading user_id, custom_data and so on. */
  params: Record<string, string>;
}

/**
 * Splits a raw query string (without the leading "?") into the signed message,
 * the signature and the key id. Returns null when the signature is missing.
 */
export function parseSignedQuery(rawQuery: string): SignedRewardQuery | null {
  const marker = "&signature=";
  const at = rawQuery.indexOf(marker);
  if (at < 0) return null;
  const message = rawQuery.slice(0, at);
  const rest = rawQuery.slice(at + marker.length);
  const end = rest.indexOf("&");
  const signature = end < 0 ? rest : rest.slice(0, end);
  if (signature.length === 0) return null;

  const params: Record<string, string> = {};
  for (const pair of rawQuery.split("&")) {
    const eq = pair.indexOf("=");
    if (eq < 0) continue;
    params[decodeURIComponent(pair.slice(0, eq))] = decodeURIComponent(
      pair.slice(eq + 1).replace(/\+/g, " "),
    );
  }
  const keyId = params["key_id"];
  if (!keyId) return null;
  return { message, signature, keyId, params };
}

/** One verifier key as published by Google. */
export interface VerifierKey {
  keyId: number;
  pem: string;
}

/**
 * True when [signature] (base64url, DER-encoded ECDSA over SHA-256) is valid
 * for [message] under the PEM public key [pem].
 */
export function verifyRewardSignature(
  message: string,
  signature: string,
  pem: string,
): boolean {
  try {
    const verifier = createVerify("SHA256");
    verifier.update(message);
    verifier.end();
    const der = Buffer.from(signature, "base64url");
    return verifier.verify(pem, der);
  } catch {
    return false;
  }
}

/** Finds the key whose id matches [keyId], or null if Google did not publish it. */
export function findVerifierKey(
  keys: readonly VerifierKey[],
  keyId: string,
): VerifierKey | null {
  const wanted = Number(keyId);
  return keys.find((key) => key.keyId === wanted) ?? null;
}
