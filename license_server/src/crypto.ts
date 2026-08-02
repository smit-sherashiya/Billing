import type { SignedEntitlementClaims, SignedEnvelope } from "./types";

const encoder = new TextEncoder();
const activationAlphabet = "ABCDEFGHJKLMNPQRSTUVWXYZ23456789";
const activationPattern = /^SPBL-[A-HJ-NP-Z2-9]{5}(?:-[A-HJ-NP-Z2-9]{5}){3}$/;

export function base64Url(bytes: Uint8Array): string {
  let binary = "";
  for (const byte of bytes) binary += String.fromCharCode(byte);
  return btoa(binary).replace(/\+/g, "-").replace(/\//g, "_").replace(/=+$/g, "");
}

export function generateActivationCode(random = crypto.getRandomValues.bind(crypto)): string {
  const chars: string[] = [];
  while (chars.length < 20) {
    const bytes = new Uint8Array(32);
    random(bytes);
    for (const value of bytes) {
      if (value >= 224) continue;
      chars.push(activationAlphabet[value % activationAlphabet.length]!);
      if (chars.length === 20) break;
    }
  }
  return `SPBL-${chars.slice(0, 5).join("")}-${chars.slice(5, 10).join("")}-${chars.slice(10, 15).join("")}-${chars.slice(15, 20).join("")}`;
}

export function normalizeActivationCode(input: string): string | null {
  const compact = input.trim().toUpperCase().replace(/[ -]/g, "");
  if (!/^SPBL[A-HJ-NP-Z2-9]{20}$/.test(compact)) return null;
  const formatted = `SPBL-${compact.slice(4, 9)}-${compact.slice(9, 14)}-${compact.slice(14, 19)}-${compact.slice(19, 24)}`;
  return activationPattern.test(formatted) ? formatted : null;
}

export async function activationLookup(code: string, pepper: string): Promise<string> {
  const key = await crypto.subtle.importKey(
    "raw",
    encoder.encode(pepper),
    { name: "HMAC", hash: "SHA-256" },
    false,
    ["sign"],
  );
  return base64Url(new Uint8Array(await crypto.subtle.sign("HMAC", key, encoder.encode(code))));
}

export async function signClaims(
  claims: SignedEntitlementClaims,
  privateJwkJson: string,
): Promise<SignedEnvelope> {
  const payloadBytes = encoder.encode(JSON.stringify(claims));
  const jwk = JSON.parse(privateJwkJson) as JsonWebKey;
  const key = await crypto.subtle.importKey(
    "jwk",
    jwk,
    { name: "ECDSA", namedCurve: "P-256" },
    false,
    ["sign"],
  );
  const signature = await crypto.subtle.sign(
    { name: "ECDSA", hash: "SHA-256" },
    key,
    payloadBytes,
  );
  return {
    payload: base64Url(payloadBytes),
    signature: base64Url(new Uint8Array(signature)),
    key_id: claims.signing_key_id,
  };
}

export async function verifyEnvelope(envelope: SignedEnvelope, publicJwk: JsonWebKey): Promise<boolean> {
  const decode = (value: string): Uint8Array => {
    const padded = value.replace(/-/g, "+").replace(/_/g, "/").padEnd(Math.ceil(value.length / 4) * 4, "=");
    return Uint8Array.from(atob(padded), (character) => character.charCodeAt(0));
  };
  const key = await crypto.subtle.importKey(
    "jwk",
    publicJwk,
    { name: "ECDSA", namedCurve: "P-256" },
    false,
    ["verify"],
  );
  const payload = decode(envelope.payload);
  const signature = decode(envelope.signature);
  return crypto.subtle.verify(
    { name: "ECDSA", hash: "SHA-256" },
    key,
    copyBuffer(signature),
    copyBuffer(payload),
  );
}

function copyBuffer(bytes: Uint8Array): ArrayBuffer {
  const copy = new Uint8Array(bytes.byteLength);
  copy.set(bytes);
  return copy.buffer;
}

export function randomIdentifier(prefix: string): string {
  return `${prefix}_${base64Url(crypto.getRandomValues(new Uint8Array(18)))}`;
}
