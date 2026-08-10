import type {
  PasswordRecoveryGrantClaims,
  SignedEntitlementClaims,
  SignedEnvelope,
} from "./types";

const encoder = new TextEncoder();
const activationAlphabet = "ABCDEFGHJKLMNPQRSTUVWXYZ23456789";
const activationPattern = /^SPBL-[A-HJ-NP-Z2-9]{5}(?:-[A-HJ-NP-Z2-9]{5}){3}$/;
const recoveryCodePattern = /^SBRC-[A-HJ-NP-Z2-9]{5}(?:-[A-HJ-NP-Z2-9]{5}){3}$/;
const recoveryGrantCriticalClaims = [
  "typ",
  "product_id",
  "licence_id",
  "device_hash",
  "username_binding",
  "request_nonce",
  "licence_token_version",
  "expires_at",
  "one_time",
  "signing_key_id",
];

export const recoveryAuthorizationEntropyBits = 100;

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
  return secretLookup(code, pepper);
}

export async function recoveryCodeLookup(code: string, pepper: string): Promise<string> {
  return secretLookup(code, pepper);
}

async function secretLookup(value: string, pepper: string): Promise<string> {
  const key = await crypto.subtle.importKey(
    "raw",
    encoder.encode(pepper),
    { name: "HMAC", hash: "SHA-256" },
    false,
    ["sign"],
  );
  return base64Url(new Uint8Array(await crypto.subtle.sign("HMAC", key, encoder.encode(value))));
}

export function generateRecoveryAuthorizationCode(
  random = crypto.getRandomValues.bind(crypto),
): string {
  const bytes = new Uint8Array(20);
  random(bytes);
  const characters = [...bytes].map((value) => activationAlphabet[value & 31]!);
  return `SBRC-${characters.slice(0, 5).join("")}-${characters.slice(5, 10).join("")}-${characters.slice(10, 15).join("")}-${characters.slice(15, 20).join("")}`;
}

export function normalizeRecoveryAuthorizationCode(input: string): string | null {
  const compact = input.trim().toUpperCase().replace(/[ -]/g, "");
  if (!/^SBRC[A-HJ-NP-Z2-9]{20}$/.test(compact)) return null;
  const formatted = `SBRC-${compact.slice(4, 9)}-${compact.slice(9, 14)}-${compact.slice(14, 19)}-${compact.slice(19, 24)}`;
  return recoveryCodePattern.test(formatted) ? formatted : null;
}

export async function signClaims(
  claims: SignedEntitlementClaims,
  privateJwkJson: string,
): Promise<SignedEnvelope> {
  return signPayload(claims, privateJwkJson);
}

export async function signRecoveryGrant(
  claims: PasswordRecoveryGrantClaims,
  privateJwkJson: string,
): Promise<SignedEnvelope> {
  return signPayload(claims, privateJwkJson);
}

async function signPayload(
  claims: SignedEntitlementClaims | PasswordRecoveryGrantClaims,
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

export function isPasswordRecoveryGrantClaims(
  value: unknown,
): value is PasswordRecoveryGrantClaims {
  if (value === null || typeof value !== "object" || Array.isArray(value)) return false;
  const claims = value as Record<string, unknown>;
  const exactKeys = [
    "alg",
    "typ",
    "grant_id",
    "recovery_request_id",
    "product_id",
    "licence_id",
    "device_hash",
    "username_binding",
    "request_nonce",
    "licence_token_version",
    "issued_at",
    "expires_at",
    "one_time",
    "signing_key_id",
    "critical",
  ];
  const issuedAt = typeof claims.issued_at === "string"
    ? Date.parse(claims.issued_at)
    : Number.NaN;
  const expiresAt = typeof claims.expires_at === "string"
    ? Date.parse(claims.expires_at)
    : Number.NaN;
  const critical = Array.isArray(claims.critical) ? claims.critical : null;
  return Object.keys(claims).length === exactKeys.length &&
    exactKeys.every((key) => Object.hasOwn(claims, key)) &&
    claims.alg === "ES256" &&
    claims.typ === "speedybill-password-recovery-grant-v1" &&
    claims.one_time === true &&
    typeof claims.grant_id === "string" && claims.grant_id.startsWith("recovery_grant_") &&
    typeof claims.recovery_request_id === "string" && claims.recovery_request_id.startsWith("recovery_") &&
    typeof claims.product_id === "string" && /^[a-z0-9_]{1,64}$/.test(claims.product_id) &&
    typeof claims.licence_id === "string" && /^[A-Z0-9_-]{8,128}$/.test(claims.licence_id) &&
    typeof claims.device_hash === "string" && /^[a-f0-9]{64}$/.test(claims.device_hash) &&
    typeof claims.username_binding === "string" && /^[A-Za-z0-9_-]{43}$/.test(claims.username_binding) &&
    typeof claims.request_nonce === "string" && /^[A-Za-z0-9_-]{43}$/.test(claims.request_nonce) &&
    typeof claims.licence_token_version === "number" &&
    Number.isInteger(claims.licence_token_version) &&
    claims.licence_token_version > 0 &&
    typeof claims.issued_at === "string" && claims.issued_at.endsWith("Z") &&
    Number.isFinite(issuedAt) &&
    typeof claims.expires_at === "string" && claims.expires_at.endsWith("Z") &&
    Number.isFinite(expiresAt) && expiresAt > issuedAt &&
    typeof claims.signing_key_id === "string" && claims.signing_key_id !== "" &&
    critical !== null &&
    critical.length === recoveryGrantCriticalClaims.length &&
    recoveryGrantCriticalClaims.every((claim) => critical.includes(claim));
}

export function isSignedEntitlementClaims(value: unknown): value is SignedEntitlementClaims {
  if (value === null || typeof value !== "object" || Array.isArray(value)) return false;
  const claims = value as Record<string, unknown>;
  const exactKeys = [
    "alg",
    "token_id",
    "licence_id",
    "product_id",
    "device_hash",
    "status",
    "issued_at",
    "server_validated_at",
    "offline_valid_until",
    "minimum_app_version",
    "token_version",
    "request_nonce",
    "signing_key_id",
    "critical",
  ];
  return Object.keys(claims).length === exactKeys.length &&
    exactKeys.every((key) => Object.hasOwn(claims, key)) &&
    claims.alg === "ES256" &&
    !Object.hasOwn(claims, "typ") &&
    typeof claims.token_id === "string" &&
    typeof claims.status === "string" &&
    typeof claims.offline_valid_until === "string" &&
    typeof claims.server_validated_at === "string";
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
