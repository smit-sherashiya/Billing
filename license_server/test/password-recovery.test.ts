import { env } from "cloudflare:workers";
import { beforeAll, beforeEach, describe, expect, it } from "vitest";

import worker from "../src/index";
import {
  isPasswordRecoveryGrantClaims,
  isSignedEntitlementClaims,
  recoveryAuthorizationEntropyBits,
  verifyEnvelope,
} from "../src/crypto";
import type { Env, SignedEnvelope } from "../src/types";

let privateJwk = "";
let publicJwk: JsonWebKey;
const adminToken = "synthetic-admin-token-for-recovery-tests-only";
const activationPepper = "synthetic-activation-pepper-for-recovery-tests-only";
const recoveryPepper = "synthetic-recovery-pepper-for-recovery-tests-only";
const deviceOne = "1".repeat(64);
const deviceTwo = "2".repeat(64);
const usernameBinding = "u".repeat(43);
const alternateUsernameBinding = "v".repeat(43);
const requestNonce = "n".repeat(43);
const alternateNonce = "m".repeat(43);
const applicationVersion = "1.0.0+1";
const testBindings = env as unknown as Pick<
  Env,
  "DB" | "PRODUCT_ID" | "SIGNING_KEY_ID" | "MINIMUM_SUPPORTED_APP_VERSION"
>;

beforeAll(async () => {
  const pair = await crypto.subtle.generateKey(
    { name: "ECDSA", namedCurve: "P-256" },
    true,
    ["sign", "verify"],
  );
  privateJwk = JSON.stringify(await crypto.subtle.exportKey("jwk", pair.privateKey));
  publicJwk = await crypto.subtle.exportKey("jwk", pair.publicKey);
});

beforeEach(async () => {
  await testBindings.DB.batch([
    testBindings.DB.prepare("DELETE FROM request_rate_limits"),
    testBindings.DB.prepare("DELETE FROM administrative_audit_events"),
    testBindings.DB.prepare("DELETE FROM password_recovery_requests"),
    testBindings.DB.prepare("DELETE FROM device_activations"),
    testBindings.DB.prepare("DELETE FROM licences"),
  ]);
});

describe("support-authorized password recovery", () => {
  it("creates only a pending, device-bound request with a safe public response", async () => {
    const licence = await activatedLicence();
    const created = await createRecovery(licence.licenceId);

    expect(created.response.status).toBe(201);
    expect(Object.keys(created.body).sort()).toEqual([
      "recovery_request_id",
      "request_expires_at",
      "support_reference",
    ]);
    expect(created.body.recovery_request_id).toMatch(/^recovery_[A-Za-z0-9_-]+$/);
    expect(created.body.support_reference).toMatch(/^RCV-(?:[A-HJ-NP-Z2-9]{5}-){2}[A-HJ-NP-Z2-9]{5}$/);
    const expires = Date.parse(String(created.body.request_expires_at));
    expect(expires - Date.now()).toBeGreaterThan(23 * 60 * 60 * 1000);
    expect(expires - Date.now()).toBeLessThanOrEqual(24 * 60 * 60 * 1000);

    const stored = await recoveryRow(String(created.body.support_reference));
    expect(stored).toMatchObject({
      state: "pending",
      device_hash: deviceOne,
      username_binding: usernameBinding,
      request_nonce: requestNonce,
      licence_token_version: 1,
      authorization_code_hmac: null,
    });
  });

  it("rejects unknown, suspended, revoked, wrong-device and invalid-product requests", async () => {
    const unknown = await createRecovery("SPBL-NOT-A-LICENCE");
    expect(unknown.response.status).toBe(404);

    const wrongDeviceLicence = await activatedLicence();
    expect((await createRecovery(wrongDeviceLicence.licenceId, {
      device_hash: deviceTwo,
    })).response.status).toBe(404);
    expect((await createRecovery(wrongDeviceLicence.licenceId, {
      product_id: "other_product",
    })).response.status).toBe(404);

    const suspended = await activatedLicence();
    await admin("POST", `/v1/admin/licenses/${suspended.licenceId}/suspend`, {
      reason: "support hold",
    });
    expect((await createRecovery(suspended.licenceId)).response.status).toBe(404);

    const revoked = await activatedLicence();
    await admin("POST", `/v1/admin/licenses/${revoked.licenceId}/revoke`, {
      reason: "developer approval",
    });
    expect((await createRecovery(revoked.licenceId)).response.status).toBe(404);
  });

  it("rejects malformed, unsupported-version and oversized recovery requests", async () => {
    const licence = await activatedLicence();
    expect((await createRecovery(licence.licenceId, {
      username_binding: "short",
    })).response.status).toBe(400);
    expect((await createRecovery(licence.licenceId, {
      application_version: "0.1.0+1",
    })).response.status).toBe(422);
    expect((await createRecovery(licence.licenceId, {
      unexpected: "field",
    })).response.status).toBe(400);

    const oversized = await request(
      "POST",
      "/v1/password-recovery/requests",
      { value: "x".repeat(9000) },
      false,
    );
    expect(oversized.response.status).toBe(413);
  });

  it("rate limits repeated recovery-request creation without storing raw dimensions", async () => {
    const licence = await activatedLicence();
    const results = [];
    for (let index = 0; index < 7; index += 1) {
      results.push(await createRecovery(licence.licenceId, {
        request_nonce: base64Binding(index),
      }));
    }
    expect(results.slice(0, 6).every((result) => result.response.status === 201)).toBe(true);
    expect(results[6]!.response.status).toBe(429);
    const rateRows = await testBindings.DB.prepare(
      "SELECT rate_key FROM request_rate_limits WHERE rate_key LIKE 'recovery:%'",
    ).all<{ rate_key: string }>();
    const serialized = JSON.stringify(rateRows.results);
    expect(serialized).not.toContain(licence.licenceId);
    expect(serialized).not.toContain(deviceOne);
  });

  it("protects admin endpoints and exposes only a safe request summary", async () => {
    const licence = await activatedLicence();
    const created = await createRecovery(licence.licenceId);
    const reference = String(created.body.support_reference);
    const denied = await request(
      "GET",
      `/v1/admin/password-recovery/${reference}`,
      undefined,
      false,
    );
    expect(denied.response.status).toBe(401);

    const viewed = await admin("GET", `/v1/admin/password-recovery/${reference}`);
    expect(viewed.response.status).toBe(200);
    expect(viewed.body.request).toMatchObject({
      support_reference: reference,
      state: "pending",
      licence_id: licence.licenceId,
      device_binding_status: "current",
      application_version: applicationVersion,
    });
    const serialized = JSON.stringify(viewed.body);
    expect(serialized).not.toContain(deviceOne);
    expect(serialized).not.toContain(usernameBinding);
    expect(serialized).not.toContain(requestNonce);
    expect(serialized).not.toContain("authorization_code_hmac");

    const listed = await admin("GET", "/v1/admin/password-recovery?state=pending&limit=10");
    expect(listed.body.requests).toHaveLength(1);
  });

  it("authorizes one pending request and stores only a >=100-bit code HMAC", async () => {
    const recovery = await authorizedRecovery();
    expect(recovery.authorization.response.status).toBe(200);
    expect(recovery.code).toMatch(/^SBRC-(?:[A-HJ-NP-Z2-9]{5}-){3}[A-HJ-NP-Z2-9]{5}$/);
    expect(recoveryAuthorizationEntropyBits).toBeGreaterThanOrEqual(100);
    const stored = await recoveryRow(recovery.reference);
    expect(stored?.state).toBe("authorized");
    expect(stored?.authorization_code_hmac).toHaveLength(43);
    expect(stored?.authorization_code_hmac).not.toContain(recovery.code);
    expect(JSON.stringify(stored)).not.toContain(recovery.code);
    expect(
      Date.parse(String(stored?.authorization_expires_at)) -
        Date.parse(String(stored?.authorized_at)),
    ).toBe(15 * 60 * 1000);

    const viewed = await admin("GET", `/v1/admin/password-recovery/${recovery.reference}`);
    expect(JSON.stringify(viewed.body)).not.toContain(recovery.code);
    expect(JSON.stringify(viewed.body)).not.toContain(String(stored?.authorization_code_hmac));
    expect((await authorizeRecovery(recovery.reference)).response.status).toBe(409);
  });

  it("cancels pending or authorized requests and never authorizes terminal states", async () => {
    const licence = await activatedLicence();
    const pending = await createRecovery(licence.licenceId);
    const pendingReference = String(pending.body.support_reference);
    expect((await cancelRecovery(pendingReference)).response.status).toBe(200);
    expect((await authorizeRecovery(pendingReference)).response.status).toBe(409);
    const cancellationAudit = await testBindings.DB.prepare(
      "SELECT action, reason FROM administrative_audit_events " +
        "WHERE action = 'recovery_cancelled' LIMIT 1",
    ).first<{ action: string; reason: string }>();
    expect(cancellationAudit?.action).toBe("recovery_cancelled");
    expect(cancellationAudit?.reason).toContain(pendingReference);

    const authorized = await authorizedRecovery();
    expect((await cancelRecovery(authorized.reference)).response.status).toBe(200);
    expect((await redeem(authorized)).response.status).toBe(404);
    expect((await authorizeRecovery(authorized.reference)).response.status).toBe(409);

    const expired = await createRecovery(licence.licenceId, {
      request_nonce: alternateNonce,
    });
    const expiredReference = String(expired.body.support_reference);
    await testBindings.DB.prepare(
      "UPDATE password_recovery_requests SET request_expires_at = ? WHERE support_reference = ?",
    ).bind("2000-01-01T00:00:00.000Z", expiredReference).run();
    expect((await authorizeRecovery(expiredReference)).response.status).toBe(409);
    expect((await recoveryRow(expiredReference))?.state).toBe("expired");
  });

  it("increments wrong-code attempts, fails generically, and locks at five", async () => {
    const recovery = await authorizedRecovery();
    const errors = [];
    for (let index = 0; index < 5; index += 1) {
      errors.push(await redeem(recovery, { authorization_code: "SBRC-AAAAA-AAAAA-AAAAA-AAAAA" }));
    }
    expect(errors.every((result) => result.response.status === 404)).toBe(true);
    expect(new Set(errors.map((result) => String(result.body.error))).size).toBe(1);
    const stored = await recoveryRow(recovery.reference);
    expect(stored).toMatchObject({
      state: "expired",
      failed_code_attempts: 5,
      authorization_code_hmac: null,
    });
    expect((await redeem(recovery)).response.status).toBe(404);
  });

  it("redeems once and returns a domain-separated 60-second ES256 grant", async () => {
    const recovery = await authorizedRecovery();
    const result = await redeem(recovery);
    expect(result.response.status).toBe(200);
    const envelope = result.body as unknown as SignedEnvelope;
    expect(await verifyEnvelope(envelope, publicJwk)).toBe(true);
    const claims = decodeEnvelope(envelope);
    expect(isPasswordRecoveryGrantClaims(claims)).toBe(true);
    expect(isSignedEntitlementClaims(claims)).toBe(false);
    expect(claims).toMatchObject({
      typ: "speedybill-password-recovery-grant-v1",
      recovery_request_id: recovery.requestId,
      product_id: "speedybill",
      licence_id: recovery.licenceId,
      device_hash: deviceOne,
      username_binding: usernameBinding,
      request_nonce: requestNonce,
      licence_token_version: 1,
      one_time: true,
      signing_key_id: testBindings.SIGNING_KEY_ID,
    });
    expect(Date.parse(String(claims.expires_at)) - Date.parse(String(claims.issued_at))).toBe(60_000);
    expect((await recoveryRow(recovery.reference))).toMatchObject({
      state: "consumed",
      authorization_code_hmac: null,
    });

    const normalEntitlement = await activate(recovery.activationCode, deviceOne);
    const normalClaims = decodeEnvelope(normalEntitlement.body as unknown as SignedEnvelope);
    expect(isPasswordRecoveryGrantClaims(normalClaims)).toBe(false);
    expect(isSignedEntitlementClaims(normalClaims)).toBe(true);
    expect(isPasswordRecoveryGrantClaims({ ...claims, typ: "wrong-purpose" })).toBe(false);

    const otherPair = await crypto.subtle.generateKey(
      { name: "ECDSA", namedCurve: "P-256" },
      true,
      ["sign", "verify"],
    );
    const otherPublic = await crypto.subtle.exportKey("jwk", otherPair.publicKey);
    expect(await verifyEnvelope(envelope, otherPublic)).toBe(false);
  });

  it("rejects every continuity-binding mismatch without consuming the request", async () => {
    const recovery = await authorizedRecovery();
    const otherLicence = await activatedLicence();
    const attempts = [
      { recovery_request_id: `recovery_${"x".repeat(24)}` },
      { product_id: "other_product" },
      { licence_id: otherLicence.licenceId },
      { device_hash: deviceTwo },
      { username_binding: alternateUsernameBinding },
      { request_nonce: alternateNonce },
      { application_version: "1.0.1+1" },
    ];
    for (const override of attempts) {
      expect((await redeem(recovery, override)).response.status).toBe(404);
    }
    expect((await recoveryRow(recovery.reference))).toMatchObject({
      state: "authorized",
      failed_code_attempts: 0,
    });
    expect((await redeem(recovery)).response.status).toBe(200);
  });

  it("invalidates authorization after token change, transfer, suspension or revocation", async () => {
    const tokenChanged = await authorizedRecovery();
    await testBindings.DB.prepare(
      "UPDATE licences SET token_version = token_version + 1 WHERE public_id = ?",
    ).bind(tokenChanged.licenceId).run();
    expect((await redeem(tokenChanged)).response.status).toBe(404);

    const transferred = await authorizedRecovery();
    await admin("POST", `/v1/admin/licenses/${transferred.licenceId}/transfer`, {
      reason: "replacement device",
    });
    expect((await redeem(transferred)).response.status).toBe(404);

    const suspended = await authorizedRecovery();
    await admin("POST", `/v1/admin/licenses/${suspended.licenceId}/suspend`, {
      reason: "support hold",
    });
    expect((await redeem(suspended)).response.status).toBe(404);

    const revoked = await authorizedRecovery();
    await admin("POST", `/v1/admin/licenses/${revoked.licenceId}/revoke`, {
      reason: "developer approval",
    });
    expect((await redeem(revoked)).response.status).toBe(404);
  });

  it("rejects expired requests and expired authorization codes", async () => {
    const requestExpired = await authorizedRecovery();
    await testBindings.DB.prepare(
      "UPDATE password_recovery_requests SET request_expires_at = ? WHERE request_id = ?",
    ).bind("2000-01-01T00:00:00.000Z", requestExpired.requestId).run();
    expect((await redeem(requestExpired)).response.status).toBe(404);
    expect((await recoveryRow(requestExpired.reference))?.state).toBe("expired");

    const authorizationExpired = await authorizedRecovery();
    await testBindings.DB.prepare(
      "UPDATE password_recovery_requests SET authorization_expires_at = ? WHERE request_id = ?",
    ).bind("2000-01-01T00:00:00.000Z", authorizationExpired.requestId).run();
    expect((await redeem(authorizationExpired)).response.status).toBe(404);
    expect((await recoveryRow(authorizationExpired.reference))?.state).toBe("expired");
  });

  it("allows exactly one concurrent redemption and rejects all replay", async () => {
    const recovery = await authorizedRecovery();
    const results = await Promise.all([redeem(recovery), redeem(recovery)]);
    expect(results.map((result) => result.response.status).sort()).toEqual([200, 404]);
    expect((await redeem(recovery)).response.status).toBe(404);
    expect((await authorizeRecovery(recovery.reference)).response.status).toBe(409);
    expect((await recoveryRow(recovery.reference))?.state).toBe("consumed");
  });

  it("audits state changes without codes, HMACs, passwords or binding secrets", async () => {
    const recovery = await authorizedRecovery();
    const storedBefore = await recoveryRow(recovery.reference);
    await redeem(recovery);
    const events = await testBindings.DB.prepare(
      "SELECT action, previous_status, new_status, reason, administrator_identifier " +
        "FROM administrative_audit_events WHERE action LIKE 'recovery_%' ORDER BY event_time",
    ).all();
    expect(events.results.map((event) => event.action)).toEqual([
      "recovery_request_created",
      "recovery_authorized",
      "recovery_consumed",
    ]);
    const serialized = JSON.stringify(events.results);
    for (const forbidden of [
      recovery.code,
      String(storedBefore?.authorization_code_hmac),
      deviceOne,
      usernameBinding,
      requestNonce,
      "password_hash",
      "old_password",
      "new_password",
    ]) {
      expect(serialized).not.toContain(forbidden);
    }
    expect(serialized).toContain(recovery.reference);
  });
});

interface AuthorizedRecovery {
  licenceId: string;
  activationCode: string;
  requestId: string;
  reference: string;
  code: string;
  authorization: Awaited<ReturnType<typeof admin>>;
}

function testEnv(): Env {
  return {
    ...testBindings,
    LICENSE_SIGNING_PRIVATE_JWK: privateJwk,
    ACTIVATION_CODE_PEPPER: activationPepper,
    RECOVERY_CODE_PEPPER: recoveryPepper,
    ADMIN_API_TOKEN: adminToken,
  };
}

async function activatedLicence(): Promise<{ licenceId: string; activationCode: string }> {
  const created = await admin("POST", "/v1/admin/licenses", {});
  const licenceId = String((created.body.licence as Record<string, unknown>).licence_id);
  const activationCode = String(created.body.activation_code);
  expect((await activate(activationCode, deviceOne)).response.status).toBe(200);
  return { licenceId, activationCode };
}

async function activate(code: string, device: string) {
  return post("/v1/licenses/activate", {
    activation_code: code,
    product_id: "speedybill",
    device_hash: device,
    application_version: applicationVersion,
    request_nonce: "a".repeat(43),
  });
}

function recoveryBody(licenceId: string): Record<string, unknown> {
  return {
    protocol_version: 1,
    product_id: "speedybill",
    licence_id: licenceId,
    device_hash: deviceOne,
    username_binding: usernameBinding,
    application_version: applicationVersion,
    request_nonce: requestNonce,
  };
}

async function createRecovery(
  licenceId: string,
  overrides: Record<string, unknown> = {},
) {
  return post("/v1/password-recovery/requests", {
    ...recoveryBody(licenceId),
    ...overrides,
  });
}

async function authorizedRecovery(): Promise<AuthorizedRecovery> {
  const licence = await activatedLicence();
  const created = await createRecovery(licence.licenceId);
  const reference = String(created.body.support_reference);
  const authorization = await authorizeRecovery(reference);
  return {
    ...licence,
    requestId: String(created.body.recovery_request_id),
    reference,
    code: String(authorization.body.authorization_code),
    authorization,
  };
}

async function authorizeRecovery(reference: string) {
  return admin("POST", `/v1/admin/password-recovery/${reference}/authorize`, {
    support_reason: "Customer verified through the approved test process",
    administrator_identifier: "test-admin",
  });
}

async function cancelRecovery(reference: string) {
  return admin("POST", `/v1/admin/password-recovery/${reference}/cancel`, {
    support_reason: "Customer requested cancellation",
    administrator_identifier: "test-admin",
  });
}

async function redeem(
  recovery: AuthorizedRecovery,
  overrides: Record<string, unknown> = {},
) {
  return post("/v1/password-recovery/redeem", {
    protocol_version: 1,
    recovery_request_id: recovery.requestId,
    product_id: "speedybill",
    licence_id: recovery.licenceId,
    device_hash: deviceOne,
    username_binding: usernameBinding,
    request_nonce: requestNonce,
    application_version: applicationVersion,
    authorization_code: recovery.code,
    ...overrides,
  });
}

async function recoveryRow(reference: string) {
  return testBindings.DB.prepare(
    "SELECT * FROM password_recovery_requests WHERE support_reference = ? LIMIT 1",
  ).bind(reference).first<Record<string, unknown>>();
}

function decodeEnvelope(envelope: SignedEnvelope): Record<string, unknown> {
  const payload = envelope.payload.replace(/-/g, "+").replace(/_/g, "/");
  return JSON.parse(
    atob(payload.padEnd(Math.ceil(payload.length / 4) * 4, "=")),
  ) as Record<string, unknown>;
}

function base64Binding(index: number): string {
  const character = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789-_"[index]!;
  return `${character}${"n".repeat(42)}`;
}

async function post(path: string, body: object) {
  return request("POST", path, body, false);
}

async function admin(method: string, path: string, body?: object) {
  return request(method, path, body, true);
}

async function request(
  method: string,
  path: string,
  body: object | undefined,
  administrator: boolean,
) {
  const response = await worker.fetch(new Request(`https://test${path}`, {
    method,
    headers: {
      ...(administrator ? { authorization: `Bearer ${adminToken}` } : {}),
      ...(body === undefined ? {} : { "content-type": "application/json" }),
      "cf-connecting-ip": "203.0.113.42",
    },
    body: body === undefined ? undefined : JSON.stringify(body),
  }), testEnv());
  const parsed = await response.json() as Record<string, unknown>;
  return { response, body: parsed };
}
