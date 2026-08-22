import { env } from "cloudflare:workers";
import { beforeAll, beforeEach, describe, expect, it } from "vitest";

import worker from "../src/index";
import {
  activationLookup,
  generateActivationCode,
  normalizeActivationCode,
  verifyEnvelope,
} from "../src/crypto";
import type { Env, SignedEnvelope } from "../src/types";

let privateJwk = "";
let publicJwk: JsonWebKey;
const adminToken = "synthetic-admin-token-for-tests-only";
const pepper = "synthetic-activation-pepper-for-tests-only";
const recoveryPepper = "synthetic-recovery-pepper-for-tests-only";
const deviceOne = "1".repeat(64);
const deviceTwo = "2".repeat(64);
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

describe("production licence Worker", () => {
  it("creates a lifetime licence without storing the plaintext activation code", async () => {
    const created = await admin("POST", "/v1/admin/licenses", {});
    expect(created.response.status).toBe(201);
    expect(created.body.activation_code).toMatch(/^SPBL-(?:[A-HJ-NP-Z2-9]{5}-){3}[A-HJ-NP-Z2-9]{5}$/);
    expect(created.body.licence).toMatchObject({ lifetime: true, max_active_devices: 1, status: "active" });
    expect((created.body.licence as Record<string, unknown>).licence_id).toMatch(/^SPBL-/);

    const row = await testBindings.DB.prepare("SELECT activation_code_lookup FROM licences LIMIT 1")
      .first<{ activation_code_lookup: string }>();
    expect(row?.activation_code_lookup).not.toContain(String(created.body.activation_code));
    expect(row?.activation_code_lookup).toHaveLength(43);
  });

  it("activation codes use the approved alphabet and normalize only approved separators", () => {
    const codes = new Set(Array.from({ length: 100 }, () => generateActivationCode()));
    expect(codes.size).toBe(100);
    const code = [...codes][0]!;
    expect(normalizeActivationCode(code.toLowerCase().replaceAll("-", " "))).toBe(code);
    expect(normalizeActivationCode(`${code}!`)).toBeNull();
    expect(code.slice(5).replaceAll("-", "")).toMatch(/^[A-HJ-NP-Z2-9]{20}$/);
  });

  it("first activation succeeds, is signed, and same-device activation is idempotent", async () => {
    const licence = await createLicence();
    const first = await activate(licence.activationCode, deviceOne);
    expect(first.response.status).toBe(200);
    expect(await verifyEnvelope(first.body as unknown as SignedEnvelope, publicJwk)).toBe(true);
    const second = await activate(licence.activationCode.toLowerCase(), deviceOne);
    expect(second.response.status).toBe(200);
    const count = await testBindings.DB.prepare("SELECT COUNT(*) AS count FROM device_activations")
      .first<{ count: number }>();
    expect(count?.count).toBe(1);
  });

  it("rejects a second device while allowing same-device reinstall", async () => {
    const licence = await createLicence();
    await activate(licence.activationCode, deviceOne, "0.6.2+1");
    expect((await activate(licence.activationCode, deviceTwo)).response.status).toBe(409);
    expect((await activate(licence.activationCode, deviceOne, "0.7.0+4")).response.status).toBe(200);
  });

  it("validates active, suspended, reactivated and revoked states", async () => {
    const licence = await createLicence();
    await activate(licence.activationCode, deviceOne);
    expect(await entitlementStatus(await validate(licence.licenceId, deviceOne))).toBe("active");
    await admin("POST", `/v1/admin/licenses/${licence.licenceId}/suspend`, { reason: "support hold" });
    expect(await entitlementStatus(await validate(licence.licenceId, deviceOne))).toBe("suspended");
    await admin("POST", `/v1/admin/licenses/${licence.licenceId}/reactivate`, {});
    expect(await entitlementStatus(await validate(licence.licenceId, deviceOne))).toBe("active");
    await admin("POST", `/v1/admin/licenses/${licence.licenceId}/revoke`, { reason: "developer approval" });
    expect(await entitlementStatus(await validate(licence.licenceId, deviceOne))).toBe("revoked");
  });

  it("keeps revoked licences terminal without state, device or audit mutation", async () => {
    const licence = await createLicence();
    await activate(licence.activationCode, deviceOne);
    await admin("POST", `/v1/admin/licenses/${licence.licenceId}/revoke`, {
      reason: "terminal test",
    });
    const before = await admin("GET", `/v1/admin/licenses/${licence.licenceId}`);
    const beforeLicence = before.body.licence as Record<string, unknown>;
    const beforeDeviceCount = await testBindings.DB.prepare(
      "SELECT COUNT(*) AS count FROM device_activations WHERE licence_id = " +
        "(SELECT id FROM licences WHERE public_id = ?)",
    ).bind(licence.licenceId).first<{ count: number }>();
    const beforeAuditCount = await testBindings.DB.prepare(
      "SELECT COUNT(*) AS count FROM administrative_audit_events WHERE licence_id = " +
        "(SELECT id FROM licences WHERE public_id = ?)",
    ).bind(licence.licenceId).first<{ count: number }>();

    for (const action of ["reactivate", "suspend", "transfer", "rotate-code", "revoke"]) {
      const rejected = await admin(
        "POST",
        `/v1/admin/licenses/${licence.licenceId}/${action}`,
        {},
      );
      expect(rejected.response.status).toBe(409);
      expect(rejected.body.error).toBe("licence_state_conflict");
    }

    const validation = await validate(licence.licenceId, deviceOne);
    expect(validation.response.status).toBe(200);
    expect(await verifyEnvelope(validation.body as unknown as SignedEnvelope, publicJwk)).toBe(true);
    expect(await entitlementStatus(validation)).toBe("revoked");
    for (const device of [deviceOne, deviceTwo]) {
      const activation = await activate(licence.activationCode, device);
      expect(activation.response.status).toBe(403);
      expect(await verifyEnvelope(activation.body as unknown as SignedEnvelope, publicJwk)).toBe(true);
      expect(await entitlementStatus(activation)).toBe("revoked");
    }

    const after = await admin("GET", `/v1/admin/licenses/${licence.licenceId}`);
    const afterLicence = after.body.licence as Record<string, unknown>;
    expect(afterLicence).toMatchObject({
      status: "revoked",
      token_version: beforeLicence.token_version,
      active_device: beforeLicence.active_device,
    });
    const afterDeviceCount = await testBindings.DB.prepare(
      "SELECT COUNT(*) AS count FROM device_activations WHERE licence_id = " +
        "(SELECT id FROM licences WHERE public_id = ?)",
    ).bind(licence.licenceId).first<{ count: number }>();
    const afterAuditCount = await testBindings.DB.prepare(
      "SELECT COUNT(*) AS count FROM administrative_audit_events WHERE licence_id = " +
        "(SELECT id FROM licences WHERE public_id = ?)",
    ).bind(licence.licenceId).first<{ count: number }>();
    expect(afterDeviceCount?.count).toBe(beforeDeviceCount?.count);
    expect(afterAuditCount?.count).toBe(beforeAuditCount?.count);
  });

  it("manual transfer deactivates the old device and increments token version", async () => {
    const licence = await createLicence();
    await activate(licence.activationCode, deviceOne);
    await admin("POST", `/v1/admin/licenses/${licence.licenceId}/transfer`, { reason: "replacement computer" });
    const detail = await admin("GET", `/v1/admin/licenses/${licence.licenceId}`);
    expect((detail.body.licence as Record<string, unknown>).token_version).toBe(2);
    expect((detail.body.licence as Record<string, unknown>).active_device).toBeNull();
    expect((await activate(licence.activationCode, deviceTwo)).response.status).toBe(200);
    expect(await entitlementStatus(await validate(licence.licenceId, deviceOne))).toBe("device_mismatch");
  });

  it("rotating a code rejects the old code and returns the replacement once", async () => {
    const licence = await createLicence();
    const rotated = await admin("POST", `/v1/admin/licenses/${licence.licenceId}/rotate-code`, {});
    expect(rotated.body.activation_code).toMatch(/^SPBL-/);
    expect((await activate(licence.activationCode, deviceOne)).response.status).toBe(404);
    expect((await activate(String(rotated.body.activation_code), deviceOne)).response.status).toBe(200);
  });

  it("detects modified payloads, signatures and unknown verification keys", async () => {
    const licence = await createLicence();
    const activated = await activate(licence.activationCode, deviceOne);
    const envelope = activated.body as unknown as SignedEnvelope;
    expect(await verifyEnvelope(envelope, publicJwk)).toBe(true);
    expect(await verifyEnvelope({ ...envelope, payload: `${envelope.payload.slice(0, -1)}A` }, publicJwk)).toBe(false);
    const changedSignature = `${envelope.signature[0] === "A" ? "B" : "A"}${envelope.signature.slice(1)}`;
    expect(await verifyEnvelope({ ...envelope, signature: changedSignature }, publicJwk)).toBe(false);
    const other = await crypto.subtle.generateKey({ name: "ECDSA", namedCurve: "P-256" }, true, ["sign", "verify"]);
    const otherPublic = await crypto.subtle.exportKey("jwk", other.publicKey);
    expect(await verifyEnvelope(envelope, otherPublic)).toBe(false);
  });

  it("rejects wrong product, wrong device, malformed, oversized and non-JSON requests", async () => {
    const licence = await createLicence();
    await activate(licence.activationCode, deviceOne);
    expect((await validate(licence.licenceId, deviceTwo)).response.status).toBe(200);
    expect(await entitlementStatus(await validate(licence.licenceId, deviceTwo))).toBe("device_mismatch");
    const wrongProduct = await post("/v1/licenses/validate", {
      ...validationBody(licence.licenceId, deviceOne),
      product_id: "other_product",
    });
    expect(wrongProduct.response.status).toBe(404);
    const malformed = await worker.fetch(new Request("https://test/v1/licenses/validate", {
      method: "POST",
      headers: { "content-type": "application/json" },
      body: "{",
    }), testEnv());
    expect(malformed.status).toBe(400);
    const oversized = await post("/v1/licenses/validate", { value: "x".repeat(9000) });
    expect(oversized.response.status).toBe(413);
    const text = await worker.fetch(new Request("https://test/v1/licenses/validate", {
      method: "POST",
      headers: { "content-type": "text/plain" },
      body: "no",
    }), testEnv());
    expect(text.status).toBe(415);
  });

  it("requires administrator authentication and limits enumeration", async () => {
    const denied = await worker.fetch(new Request("https://test/v1/admin/licenses"), testEnv());
    expect(denied.status).toBe(401);
    const overLimit = await admin("GET", "/v1/admin/licenses?limit=101");
    expect(overLimit.response.status).toBe(400);
  });

  it("records non-sensitive administrative and activation audit events", async () => {
    const licence = await createLicence();
    await activate(licence.activationCode, deviceOne);
    await admin("POST", `/v1/admin/licenses/${licence.licenceId}/suspend`, { reason: "test reason" });
    const result = await admin("GET", "/v1/admin/audit?limit=100");
    const events = result.body.events as Array<Record<string, unknown>>;
    expect(events.map((event) => event.action)).toEqual(expect.arrayContaining(["create", "activate", "suspend"]));
    expect(JSON.stringify(events)).not.toContain(licence.activationCode);
  });

  it("D1 contains no business, billing, profile or password fields", async () => {
    const schema = await testBindings.DB.prepare(
      "SELECT sql FROM sqlite_schema WHERE type IN ('table', 'index') AND sql IS NOT NULL",
    ).all<{ sql: string }>();
    const text = schema.results.map((row) => row.sql.toLowerCase()).join("\n");
    for (const forbidden of ["party", "broker", "quality", "challan", "bill", "gstin", "profile", "password_hash", "machineguid"]) {
      expect(text).not.toContain(forbidden);
    }
  });

  it("migration initializes an empty D1 and accepts representative populated records", async () => {
    const tables = await testBindings.DB.prepare("SELECT name FROM sqlite_schema WHERE type = 'table'").all<{ name: string }>();
    expect(tables.results.map((row) => row.name)).toEqual(expect.arrayContaining([
      "licences",
      "device_activations",
      "administrative_audit_events",
      "password_recovery_requests",
    ]));
    const licence = await createLicence();
    await activate(licence.activationCode, deviceOne);
    expect((await testBindings.DB.prepare("SELECT COUNT(*) AS count FROM licences").first<{ count: number }>())?.count).toBe(1);
  });

  it("uses HMAC-SHA256 activation lookup deterministically without plaintext", async () => {
    const code = "SPBL-ABCDE-FGHJK-MNPQR-STUVW";
    const first = await activationLookup(code, pepper);
    expect(await activationLookup(code, pepper)).toBe(first);
    expect(first).not.toContain(code);
  });
});

function testEnv(): Env {
  return {
    ...testBindings,
    LICENSE_SIGNING_PRIVATE_JWK: privateJwk,
    ACTIVATION_CODE_PEPPER: pepper,
    RECOVERY_CODE_PEPPER: recoveryPepper,
    ADMIN_API_TOKEN: adminToken,
  };
}

async function createLicence(): Promise<{ licenceId: string; activationCode: string }> {
  const result = await admin("POST", "/v1/admin/licenses", {});
  return {
    licenceId: String((result.body.licence as Record<string, unknown>).licence_id),
    activationCode: String(result.body.activation_code),
  };
}

async function activate(code: string, device: string, version = "0.6.2+1") {
  return post("/v1/licenses/activate", {
    activation_code: code,
    product_id: "speedybill",
    device_hash: device,
    application_version: version,
    request_nonce: "activation_request_nonce_1234",
  });
}

async function validate(licenceId: string, device: string) {
  return post("/v1/licenses/validate", validationBody(licenceId, device));
}

function validationBody(licenceId: string, device: string): object {
  return {
    licence_id: licenceId,
    product_id: "speedybill",
    device_hash: device,
    application_version: "0.6.2+1",
    request_nonce: "validation_request_nonce_123",
  };
}

async function entitlementStatus(result: Awaited<ReturnType<typeof validate>>): Promise<string> {
  const envelope = result.body as unknown as SignedEnvelope;
  const payload = envelope.payload.replace(/-/g, "+").replace(/_/g, "/");
  return (JSON.parse(atob(payload.padEnd(Math.ceil(payload.length / 4) * 4, "="))) as { status: string }).status;
}

async function post(path: string, body: object) {
  return request("POST", path, body, false);
}

async function admin(method: string, path: string, body?: object) {
  return request(method, path, body, true);
}

async function request(method: string, path: string, body: object | undefined, administrator: boolean) {
  const response = await worker.fetch(new Request(`https://test${path}`, {
    method,
    headers: {
      ...(administrator ? { authorization: `Bearer ${adminToken}` } : {}),
      ...(body === undefined ? {} : { "content-type": "application/json" }),
    },
    body: body === undefined ? undefined : JSON.stringify(body),
  }), testEnv());
  const parsed = await response.json() as Record<string, unknown>;
  return { response, body: parsed };
}
