import {
  activationLookup,
  generateActivationCode,
  normalizeActivationCode,
  randomIdentifier,
  signClaims,
} from "./crypto";
import type {
  DeviceActivationRow,
  EntitlementStatus,
  Env,
  LicenceRow,
  LicenceStatus,
  SignedEntitlementClaims,
} from "./types";

const maxBodyBytes = 8 * 1024;
const offlineGraceMilliseconds = 7 * 24 * 60 * 60 * 1000;
const supportedCriticalClaims = [
  "alg",
  "product_id",
  "device_hash",
  "status",
  "offline_valid_until",
  "token_version",
  "request_nonce",
  "signing_key_id",
];

interface ActivationRequest {
  activation_code: string;
  product_id: string;
  device_hash: string;
  application_version: string;
  request_nonce: string;
}

interface ValidationRequest {
  licence_id: string;
  product_id: string;
  device_hash: string;
  application_version: string;
  request_nonce: string;
}

interface AdminCreateRequest {
  support_note?: string;
  administrator_identifier?: string;
}

interface AdminActionRequest {
  reason?: string;
  administrator_identifier?: string;
}

interface AdminRoute {
  licenceId: string;
  action?: "suspend" | "reactivate" | "revoke" | "transfer" | "rotate-code";
}

class ApiProblem extends Error {
  constructor(
    readonly status: number,
    readonly code: string,
    message: string,
  ) {
    super(message);
  }
}

export default {
  async fetch(request: Request, env: Env): Promise<Response> {
    const requestId = randomIdentifier("req");
    try {
      const url = new URL(request.url);
      if (request.method === "GET" && url.pathname === "/v1/health") {
        return json({ status: "ok", product_id: env.PRODUCT_ID, request_id: requestId }, 200, requestId);
      }
      if (request.method === "POST" && url.pathname === "/v1/licenses/activate") {
        return await activate(request, env, requestId);
      }
      if (request.method === "POST" && url.pathname === "/v1/licenses/validate") {
        return await validate(request, env, requestId);
      }
      if (url.pathname.startsWith("/v1/admin/")) {
        await requireAdmin(request, env);
        return await handleAdmin(request, env, url, requestId);
      }
      throw new ApiProblem(404, "not_found", "The requested endpoint does not exist.");
    } catch (error) {
      if (error instanceof ApiProblem) {
        return json(
          { error: error.code, message: error.message, request_id: requestId },
          error.status,
          requestId,
        );
      }
      return json(
        {
          error: "server_error",
          message: "The licence service could not complete the request.",
          request_id: requestId,
        },
        500,
        requestId,
      );
    }
  },
};

async function activate(request: Request, env: Env, requestId: string): Promise<Response> {
  const body = await readJson<ActivationRequest>(request);
  validateClientRequest(body, true);
  if (body.product_id !== env.PRODUCT_ID) {
    throw invalidLicence();
  }
  const normalizedCode = normalizeActivationCode(body.activation_code);
  const rateInput = normalizedCode ?? body.activation_code.slice(0, 64).toUpperCase();
  await enforceRateLimit(env, `activate:${await activationLookup(rateInput, env.ACTIVATION_CODE_PEPPER)}`, 12);
  if (normalizedCode === null) throw invalidLicence();

  const lookup = await activationLookup(normalizedCode, env.ACTIVATION_CODE_PEPPER);
  const licence = await env.DB.prepare(
    "SELECT * FROM licences WHERE activation_code_lookup = ? AND product_id = ? LIMIT 1",
  ).bind(lookup, env.PRODUCT_ID).first<LicenceRow>();
  if (licence === null) throw invalidLicence();

  const now = new Date();
  const existing = await activeDevice(env, licence.id);
  if (licence.status !== "active") {
    return signedStatus(env, licence, body.device_hash, body.request_nonce, licence.status, now, requestId, 403);
  }
  if (existing !== null && existing.device_hash !== body.device_hash) {
    return signedStatus(env, licence, body.device_hash, body.request_nonce, "device_mismatch", now, requestId, 409);
  }

  if (existing === null) {
    const activationId = randomIdentifier("act");
    const timestamp = now.toISOString();
    try {
      await env.DB.batch([
        env.DB.prepare(
          "INSERT INTO device_activations " +
            "(id, licence_id, device_hash, first_activation_at, last_successful_validation_at, active, application_version) " +
            "VALUES (?, ?, ?, ?, ?, 1, ?)",
        ).bind(activationId, licence.id, body.device_hash, timestamp, timestamp, body.application_version),
        env.DB.prepare("UPDATE licences SET updated_at = ? WHERE id = ?").bind(timestamp, licence.id),
        auditStatement(env, licence.id, "activate", licence.status, licence.status, timestamp, null, null),
      ]);
    } catch {
      const competing = await activeDevice(env, licence.id);
      if (competing === null || competing.device_hash !== body.device_hash) {
        return signedStatus(env, licence, body.device_hash, body.request_nonce, "device_mismatch", now, requestId, 409);
      }
    }
  } else {
    await env.DB.prepare(
      "UPDATE device_activations SET last_successful_validation_at = ?, application_version = ? WHERE id = ?",
    ).bind(now.toISOString(), body.application_version, existing.id).run();
  }
  return signedStatus(env, licence, body.device_hash, body.request_nonce, "active", now, requestId, 200);
}

async function validate(request: Request, env: Env, requestId: string): Promise<Response> {
  const body = await readJson<ValidationRequest>(request);
  validateClientRequest(body, false);
  if (body.product_id !== env.PRODUCT_ID) throw invalidLicence();
  await enforceRateLimit(env, `validate:${body.licence_id.slice(0, 96)}`, 60);

  const licence = await env.DB.prepare(
    "SELECT * FROM licences WHERE public_id = ? AND product_id = ? LIMIT 1",
  ).bind(body.licence_id, env.PRODUCT_ID).first<LicenceRow>();
  if (licence === null) throw invalidLicence();

  const now = new Date();
  const device = await activeDevice(env, licence.id);
  let status: EntitlementStatus = licence.status;
  if (licence.status === "active" && (device === null || device.device_hash !== body.device_hash)) {
    status = "device_mismatch";
  }
  if (status === "active" && device !== null) {
    await env.DB.prepare(
      "UPDATE device_activations SET last_successful_validation_at = ?, application_version = ? WHERE id = ?",
    ).bind(now.toISOString(), body.application_version, device.id).run();
  }
  return signedStatus(env, licence, body.device_hash, body.request_nonce, status, now, requestId, 200);
}

async function signedStatus(
  env: Env,
  licence: LicenceRow,
  deviceHash: string,
  nonce: string,
  status: EntitlementStatus,
  now: Date,
  requestId: string,
  httpStatus: number,
): Promise<Response> {
  const offlineDeadline = status === "active"
    ? new Date(now.getTime() + offlineGraceMilliseconds)
    : now;
  const claims: SignedEntitlementClaims = {
    alg: "ES256",
    token_id: randomIdentifier("tok"),
    licence_id: licence.public_id,
    product_id: licence.product_id,
    device_hash: deviceHash,
    status,
    issued_at: now.toISOString(),
    server_validated_at: now.toISOString(),
    offline_valid_until: offlineDeadline.toISOString(),
    minimum_app_version: env.MINIMUM_SUPPORTED_APP_VERSION,
    token_version: licence.token_version,
    request_nonce: nonce,
    signing_key_id: env.SIGNING_KEY_ID,
    critical: supportedCriticalClaims,
  };
  const envelope = await signClaims(claims, env.LICENSE_SIGNING_PRIVATE_JWK);
  return json(envelope, httpStatus, requestId);
}

async function handleAdmin(request: Request, env: Env, url: URL, requestId: string): Promise<Response> {
  if (request.method === "POST" && url.pathname === "/v1/admin/licenses") {
    const body = await readJson<AdminCreateRequest>(request);
    const now = new Date().toISOString();
    const code = generateActivationCode();
    const lookup = await activationLookup(code, env.ACTIVATION_CODE_PEPPER);
    const licence: LicenceRow = {
      id: crypto.randomUUID(),
      public_id: `SPBL-${randomIdentifier("lic").slice(4).toUpperCase()}`,
      product_id: env.PRODUCT_ID,
      activation_code_lookup: lookup,
      status: "active",
      lifetime: 1,
      max_active_devices: 1,
      created_at: now,
      updated_at: now,
      token_version: 1,
      support_note: cleanOptional(body.support_note, 500),
      status_reason: null,
    };
    await env.DB.batch([
      env.DB.prepare(
        "INSERT INTO licences " +
          "(id, public_id, product_id, activation_code_lookup, status, lifetime, max_active_devices, created_at, updated_at, token_version, support_note) " +
          "VALUES (?, ?, ?, ?, 'active', 1, 1, ?, ?, 1, ?)",
      ).bind(
        licence.id,
        licence.public_id,
        licence.product_id,
        licence.activation_code_lookup,
        now,
        now,
        licence.support_note,
      ),
      auditStatement(
        env,
        licence.id,
        "create",
        null,
        "active",
        now,
        null,
        cleanOptional(body.administrator_identifier, 100),
      ),
    ]);
    return json(
      { licence: publicLicence(licence, null), activation_code: code, activation_code_shown_once: true },
      201,
      requestId,
    );
  }

  if (request.method === "GET" && url.pathname === "/v1/admin/licenses") {
    const limit = boundedInteger(url.searchParams.get("limit"), 1, 100, 50);
    const offset = boundedInteger(url.searchParams.get("offset"), 0, 10000, 0);
    const result = await env.DB.prepare(
      "SELECT * FROM licences ORDER BY created_at DESC, id DESC LIMIT ? OFFSET ?",
    ).bind(limit, offset).all<LicenceRow>();
    return json(
      { licences: result.results.map((row) => publicLicence(row, null)), limit, offset },
      200,
      requestId,
    );
  }

  if (request.method === "GET" && url.pathname === "/v1/admin/audit") {
    const limit = boundedInteger(url.searchParams.get("limit"), 1, 100, 50);
    const result = await env.DB.prepare(
      "SELECT id, licence_id, action, previous_status, new_status, event_time, reason, administrator_identifier " +
        "FROM administrative_audit_events ORDER BY event_time DESC LIMIT ?",
    ).bind(limit).all();
    return json({ events: result.results, limit }, 200, requestId);
  }

  const route = parseAdminRoute(url.pathname);
  if (route === null) throw new ApiProblem(404, "not_found", "The requested endpoint does not exist.");
  const licence = await env.DB.prepare("SELECT * FROM licences WHERE public_id = ? LIMIT 1")
    .bind(route.licenceId).first<LicenceRow>();
  if (licence === null) throw new ApiProblem(404, "not_found", "The licence was not found.");
  const device = await activeDevice(env, licence.id);

  if (request.method === "GET" && route.action === undefined) {
    return json({ licence: publicLicence(licence, device) }, 200, requestId);
  }
  if (request.method !== "POST" || route.action === undefined) {
    throw new ApiProblem(405, "method_not_allowed", "The request method is not allowed.");
  }
  const body = await readJson<AdminActionRequest>(request);
  const reason = cleanOptional(body.reason, 500);
  const administrator = cleanOptional(body.administrator_identifier, 100);
  const now = new Date().toISOString();

  if (route.action === "rotate-code") {
    const code = generateActivationCode();
    const lookup = await activationLookup(code, env.ACTIVATION_CODE_PEPPER);
    await env.DB.batch([
      env.DB.prepare(
        "UPDATE licences SET activation_code_lookup = ?, token_version = token_version + 1, updated_at = ? WHERE id = ?",
      ).bind(lookup, now, licence.id),
      auditStatement(env, licence.id, "rotate_code", licence.status, licence.status, now, reason, administrator),
    ]);
    return json({ activation_code: code, activation_code_shown_once: true }, 200, requestId);
  }

  if (route.action === "transfer") {
    await env.DB.batch([
      env.DB.prepare(
        "UPDATE device_activations SET active = 0, transfer_or_revoked_at = ? WHERE licence_id = ? AND active = 1",
      ).bind(now, licence.id),
      env.DB.prepare(
        "UPDATE licences SET token_version = token_version + 1, updated_at = ? WHERE id = ?",
      ).bind(now, licence.id),
      auditStatement(env, licence.id, "transfer", licence.status, licence.status, now, reason, administrator),
    ]);
    return json({ licence_id: licence.public_id, transferred: true }, 200, requestId);
  }

  const nextStatus: LicenceStatus = route.action === "reactivate"
    ? "active"
    : route.action === "suspend"
      ? "suspended"
      : "revoked";
  const previousStatus = licence.status;
  await env.DB.batch([
    env.DB.prepare(
      "UPDATE licences SET status = ?, status_reason = ?, token_version = token_version + 1, updated_at = ? WHERE id = ?",
    ).bind(nextStatus, reason, now, licence.id),
    auditStatement(env, licence.id, route.action, previousStatus, nextStatus, now, reason, administrator),
  ]);
  return json(
    { licence_id: licence.public_id, previous_status: previousStatus, status: nextStatus },
    200,
    requestId,
  );
}

function parseAdminRoute(pathname: string): AdminRoute | null {
  const match = /^\/v1\/admin\/licenses\/([^/]+)(?:\/(suspend|reactivate|revoke|transfer|rotate-code))?$/.exec(pathname);
  if (match === null) return null;
  return {
    licenceId: decodeURIComponent(match[1]!),
    action: match[2] as AdminRoute["action"],
  };
}

async function activeDevice(env: Env, licenceId: string): Promise<DeviceActivationRow | null> {
  return env.DB.prepare(
    "SELECT * FROM device_activations WHERE licence_id = ? AND active = 1 LIMIT 1",
  ).bind(licenceId).first<DeviceActivationRow>();
}

function auditStatement(
  env: Env,
  licenceId: string | null,
  action: string,
  previousStatus: string | null,
  newStatus: string | null,
  time: string,
  reason: string | null,
  administrator: string | null,
): D1PreparedStatement {
  return env.DB.prepare(
    "INSERT INTO administrative_audit_events " +
      "(id, licence_id, action, previous_status, new_status, event_time, reason, administrator_identifier) " +
      "VALUES (?, ?, ?, ?, ?, ?, ?, ?)",
  ).bind(randomIdentifier("audit"), licenceId, action, previousStatus, newStatus, time, reason, administrator);
}

async function enforceRateLimit(env: Env, key: string, maximum: number): Promise<void> {
  const now = Math.floor(Date.now() / 1000);
  const windowStart = now - (now % 60);
  await env.DB.prepare(
    "INSERT INTO request_rate_limits (rate_key, window_started_at, request_count) VALUES (?, ?, 1) " +
      "ON CONFLICT(rate_key) DO UPDATE SET " +
      "request_count = CASE WHEN window_started_at = excluded.window_started_at THEN request_count + 1 ELSE 1 END, " +
      "window_started_at = excluded.window_started_at",
  ).bind(key, windowStart).run();
  const row = await env.DB.prepare(
    "SELECT request_count FROM request_rate_limits WHERE rate_key = ? LIMIT 1",
  ).bind(key).first<{ request_count: number }>();
  if ((row?.request_count ?? 0) > maximum) {
    throw new ApiProblem(429, "rate_limited", "Too many requests. Try again later.");
  }
}

async function requireAdmin(request: Request, env: Env): Promise<void> {
  const header = request.headers.get("authorization") ?? "";
  const candidate = header.startsWith("Bearer ") ? header.slice(7) : "";
  if (!constantTimeEqual(candidate, env.ADMIN_API_TOKEN)) {
    throw new ApiProblem(401, "unauthorized", "Administrator authentication is required.");
  }
}

function constantTimeEqual(left: string, right: string): boolean {
  const a = new TextEncoder().encode(left);
  const b = new TextEncoder().encode(right);
  let difference = a.length ^ b.length;
  const length = Math.max(a.length, b.length);
  for (let index = 0; index < length; index += 1) {
    difference |= (a[index] ?? 0) ^ (b[index] ?? 0);
  }
  return difference === 0;
}

async function readJson<T>(request: Request): Promise<T> {
  const contentType = request.headers.get("content-type")?.split(";", 1)[0]?.trim().toLowerCase();
  if (contentType !== "application/json") {
    throw new ApiProblem(415, "unsupported_media_type", "Content-Type must be application/json.");
  }
  const declaredLength = Number(request.headers.get("content-length") ?? "0");
  if (declaredLength > maxBodyBytes) {
    throw new ApiProblem(413, "request_too_large", "The request body is too large.");
  }
  const bytes = new Uint8Array(await request.arrayBuffer());
  if (bytes.byteLength === 0 || bytes.byteLength > maxBodyBytes) {
    throw new ApiProblem(bytes.byteLength === 0 ? 400 : 413, "invalid_request", "The request body is invalid.");
  }
  try {
    const parsed: unknown = JSON.parse(new TextDecoder("utf-8", { fatal: true }).decode(bytes));
    if (parsed === null || typeof parsed !== "object" || Array.isArray(parsed)) throw new Error("shape");
    return parsed as T;
  } catch {
    throw new ApiProblem(400, "invalid_request", "The request body is invalid.");
  }
}

function validateClientRequest(
  body: ActivationRequest | ValidationRequest,
  activation: boolean,
): void {
  const required = activation
    ? ["activation_code", "product_id", "device_hash", "application_version", "request_nonce"]
    : ["licence_id", "product_id", "device_hash", "application_version", "request_nonce"];
  const keys = Object.keys(body);
  if (keys.some((key) => !required.includes(key)) || required.some((key) => !keys.includes(key))) {
    throw new ApiProblem(400, "invalid_request", "The request body is invalid.");
  }
  if (!/^[a-z0-9_]{1,64}$/.test(body.product_id) ||
      !/^[a-f0-9]{64}$/.test(body.device_hash) ||
      !/^\d+\.\d+\.\d+(?:\+[0-9]+)?$/.test(body.application_version) ||
      !/^[A-Za-z0-9_-]{22,128}$/.test(body.request_nonce)) {
    throw new ApiProblem(400, "invalid_request", "The request body is invalid.");
  }
  if (activation) {
    if (typeof (body as ActivationRequest).activation_code !== "string" ||
        (body as ActivationRequest).activation_code.length > 64) {
      throw new ApiProblem(400, "invalid_request", "The request body is invalid.");
    }
  } else if (!/^[A-Z0-9_-]{8,128}$/.test((body as ValidationRequest).licence_id)) {
    throw new ApiProblem(400, "invalid_request", "The request body is invalid.");
  }
}

function publicLicence(licence: LicenceRow, device: DeviceActivationRow | null): object {
  return {
    licence_id: licence.public_id,
    product_id: licence.product_id,
    status: licence.status,
    lifetime: licence.lifetime === 1,
    max_active_devices: licence.max_active_devices,
    created_at: licence.created_at,
    updated_at: licence.updated_at,
    token_version: licence.token_version,
    support_note: licence.support_note,
    status_reason: licence.status_reason,
    active_device: device === null ? null : {
      device_hash: device.device_hash,
      first_activation_at: device.first_activation_at,
      last_successful_validation_at: device.last_successful_validation_at,
      application_version: device.application_version,
    },
  };
}

function cleanOptional(value: unknown, maximum: number): string | null {
  if (value === undefined || value === null) return null;
  if (typeof value !== "string") throw new ApiProblem(400, "invalid_request", "The request body is invalid.");
  const cleaned = [...value.trim()]
    .filter((character) => character.charCodeAt(0) > 31 && character.charCodeAt(0) !== 127)
    .join("");
  if (cleaned.length > maximum) throw new ApiProblem(400, "invalid_request", "The request body is invalid.");
  return cleaned.length === 0 ? null : cleaned;
}

function boundedInteger(value: string | null, minimum: number, maximum: number, fallback: number): number {
  if (value === null) return fallback;
  const parsed = Number(value);
  if (!Number.isInteger(parsed) || parsed < minimum || parsed > maximum) {
    throw new ApiProblem(400, "invalid_request", "The query parameters are invalid.");
  }
  return parsed;
}

function invalidLicence(): ApiProblem {
  return new ApiProblem(404, "invalid_licence", "The licence details could not be verified.");
}

function json(body: object, status: number, requestId: string): Response {
  return new Response(JSON.stringify(body), {
    status,
    headers: {
      "content-type": "application/json; charset=utf-8",
      "cache-control": "no-store",
      "content-security-policy": "default-src 'none'; frame-ancestors 'none'",
      "permissions-policy": "camera=(), microphone=(), geolocation=()",
      "referrer-policy": "no-referrer",
      "x-content-type-options": "nosniff",
      "x-frame-options": "DENY",
      "x-request-id": requestId,
    },
  });
}

export const testing = {
  offlineGraceMilliseconds,
  supportedCriticalClaims,
  constantTimeEqual,
  validateClientRequest,
};
