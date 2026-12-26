import assert from "node:assert/strict";
import { createSign, generateKeyPairSync } from "node:crypto";
import { describe, it } from "node:test";
import {
  findVerifierKey,
  parseSignedQuery,
  verifyRewardSignature,
} from "./ad_reward_logic";

function sign(message: string, privatePem: string): string {
  // Matches what Google does: ECDSA over SHA-256, DER-encoded, base64url.
  const signer = createSign("SHA256");
  signer.update(message);
  signer.end();
  return signer.sign(privatePem).toString("base64url");
}

describe("parseSignedQuery", () => {
  it("returns the signed message without the signature, and its key id", () => {
    const raw =
      "ad_network=5450213213286189855&user_id=uid-1&custom_data=2026-12-24" +
      "&key_id=3335741209&signature=AbC_-1";
    const parsed = parseSignedQuery(raw);
    assert.ok(parsed);
    assert.equal(
      parsed.message,
      "ad_network=5450213213286189855&user_id=uid-1&custom_data=2026-12-24" +
        "&key_id=3335741209",
    );
    assert.equal(parsed.signature, "AbC_-1");
    assert.equal(parsed.keyId, "3335741209");
    assert.equal(parsed.params["user_id"], "uid-1");
  });

  it("returns null when there is no signature", () => {
    assert.equal(parseSignedQuery("user_id=uid-1&key_id=1"), null);
  });

  it("returns null when there is no key id", () => {
    assert.equal(parseSignedQuery("user_id=uid-1&signature=AbC"), null);
  });
});

describe("verifyRewardSignature", () => {
  const pair = generateKeyPairSync("ec", { namedCurve: "P-256" });
  const privatePem = pair.privateKey.export({ type: "pkcs8", format: "pem" });
  const publicPem = pair.publicKey.export({ type: "spki", format: "pem" });
  const message = "user_id=uid-1&custom_data=2026-12-24&key_id=7";

  it("accepts a signature made with the matching key", () => {
    const signature = sign(message, privatePem.toString());
    assert.equal(
      verifyRewardSignature(message, signature, publicPem.toString()),
      true,
    );
  });

  it("rejects when the signed text was changed", () => {
    const signature = sign(message, privatePem.toString());
    const tampered = message.replace("uid-1", "uid-2");
    assert.equal(
      verifyRewardSignature(tampered, signature, publicPem.toString()),
      false,
    );
  });

  it("rejects a signature from a different key", () => {
    const other = generateKeyPairSync("ec", { namedCurve: "P-256" });
    const signature = sign(
      message,
      other.privateKey.export({ type: "pkcs8", format: "pem" }).toString(),
    );
    assert.equal(
      verifyRewardSignature(message, signature, publicPem.toString()),
      false,
    );
  });

  it("rejects garbage without throwing", () => {
    assert.equal(
      verifyRewardSignature(message, "not-a-signature", publicPem.toString()),
      false,
    );
  });
});

describe("findVerifierKey", () => {
  it("finds the key with the matching id", () => {
    const keys = [
      { keyId: 1, pem: "a" },
      { keyId: 2, pem: "b" },
    ];
    assert.deepEqual(findVerifierKey(keys, "2"), { keyId: 2, pem: "b" });
  });

  it("returns null for an unknown key id", () => {
    assert.equal(findVerifierKey([{ keyId: 1, pem: "a" }], "9"), null);
  });
});
