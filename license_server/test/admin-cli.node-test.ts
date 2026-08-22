import assert from "node:assert/strict";
import test from "node:test";

import { createAdminClient } from "../cli/admin";

const productionOrigin = "https://license.speedybill.in";
const stagingOrigin = "https://speedybill-staging.example.com";
const workerToken = "worker-token-test-value";
const accessClientId = "access-client-id-test-value";
const accessClientSecret = "access-client-secret-test-value";

test("production supports Worker bearer authentication without Access credentials", async () => {
  const requests: Array<{ input: string | URL | Request; init?: RequestInit }> = [];
  const client = createAdminClient(
    environment(productionOrigin),
    recordingFetch(requests, jsonResponse({ licences: [] })),
  );

  await client.call("GET", "/v1/admin/licenses");

  assert.equal(requests.length, 1);
  const headers = new Headers(requests[0]?.init?.headers);
  assert.equal(headers.get("Authorization"), `Bearer ${workerToken}`);
  assert.equal(headers.get("CF-Access-Client-Id"), null);
  assert.equal(headers.get("CF-Access-Client-Secret"), null);
});

test("Worker bearer token remains required", () => {
  const withoutToken = environment(productionOrigin);
  delete withoutToken.LICENSE_ADMIN_TOKEN;

  assert.throws(
    () => createAdminClient(withoutToken),
    /LICENSE_ADMIN_TOKEN must be set in the developer environment/,
  );
});

test("production with only the Access client ID fails before HTTP", () => {
  assert.throws(
    () => createAdminClient(environment(productionOrigin, {
      CF_ACCESS_CLIENT_ID: accessClientId,
    })),
    /must be configured together/,
  );
});

test("production with only the Access client secret fails before HTTP", () => {
  assert.throws(
    () => createAdminClient(environment(productionOrigin, {
      CF_ACCESS_CLIENT_SECRET: accessClientSecret,
    })),
    /must be configured together/,
  );
});

test("production sends both Access headers and the Worker bearer token", async () => {
  const requests: Array<{ input: string | URL | Request; init?: RequestInit }> = [];
  const fetcher = recordingFetch(requests, jsonResponse({ licences: [] }));
  const client = createAdminClient(environment(productionOrigin, {
    CF_ACCESS_CLIENT_ID: accessClientId,
    CF_ACCESS_CLIENT_SECRET: accessClientSecret,
  }), fetcher);

  await client.call("GET", "/v1/admin/licenses");

  assert.equal(requests.length, 1);
  const headers = new Headers(requests[0]?.init?.headers);
  assert.equal(headers.get("CF-Access-Client-Id"), accessClientId);
  assert.equal(headers.get("CF-Access-Client-Secret"), accessClientSecret);
  assert.equal(headers.get("Authorization"), `Bearer ${workerToken}`);
});

test("staging without Access credentials preserves bearer-only behavior", async () => {
  const requests: Array<{ input: string | URL | Request; init?: RequestInit }> = [];
  const client = createAdminClient(
    environment(stagingOrigin),
    recordingFetch(requests, jsonResponse({ licences: [] })),
  );

  await client.call("GET", "/v1/admin/licenses");

  const headers = new Headers(requests[0]?.init?.headers);
  assert.equal(headers.get("Authorization"), `Bearer ${workerToken}`);
  assert.equal(headers.get("CF-Access-Client-Id"), null);
  assert.equal(headers.get("CF-Access-Client-Secret"), null);
});

test("staging sends Access headers when both credentials are configured", async () => {
  const requests: Array<{ input: string | URL | Request; init?: RequestInit }> = [];
  const client = createAdminClient(environment(stagingOrigin, {
    CF_ACCESS_CLIENT_ID: accessClientId,
    CF_ACCESS_CLIENT_SECRET: accessClientSecret,
  }), recordingFetch(requests, jsonResponse({ licences: [] })));

  await client.call("GET", "/v1/admin/licenses");

  const headers = new Headers(requests[0]?.init?.headers);
  assert.equal(headers.get("CF-Access-Client-Id"), accessClientId);
  assert.equal(headers.get("CF-Access-Client-Secret"), accessClientSecret);
  assert.equal(headers.get("Authorization"), `Bearer ${workerToken}`);
});

test("Access-style HTML denial is reported without response content", async () => {
  const responseBody = `<html>${workerToken}${accessClientId}${accessClientSecret}</html>`;
  const client = createAdminClient(environment(productionOrigin, {
    CF_ACCESS_CLIENT_ID: accessClientId,
    CF_ACCESS_CLIENT_SECRET: accessClientSecret,
  }), recordingFetch([], new Response(responseBody, {
    status: 403,
    headers: { "content-type": "text/html" },
  })));

  await assert.rejects(
    client.call("GET", "/v1/admin/licenses"),
    { message: "Cloudflare Access denied the request." },
  );
});

test("credential values are not included in transport error output", async () => {
  const fetcher = (async () => {
    throw new Error(`${workerToken}${accessClientId}${accessClientSecret}`);
  }) as typeof fetch;
  const client = createAdminClient(environment(productionOrigin, {
    CF_ACCESS_CLIENT_ID: accessClientId,
    CF_ACCESS_CLIENT_SECRET: accessClientSecret,
  }), fetcher);

  await assert.rejects(
    client.call("GET", "/v1/admin/licenses"),
    (error: unknown) => {
      assert.ok(error instanceof Error);
      assert.equal(error.message, "Administrator request could not be completed.");
      assert.equal(error.message.includes(workerToken), false);
      assert.equal(error.message.includes(accessClientId), false);
      assert.equal(error.message.includes(accessClientSecret), false);
      return true;
    },
  );
});

function environment(
  apiUrl: string,
  overrides: NodeJS.ProcessEnv = {},
): NodeJS.ProcessEnv {
  return {
    LICENSE_ADMIN_API_URL: apiUrl,
    LICENSE_ADMIN_TOKEN: workerToken,
    ...overrides,
  };
}

function recordingFetch(
  requests: Array<{ input: string | URL | Request; init?: RequestInit }>,
  response: Response,
): typeof fetch {
  return (async (input: string | URL | Request, init?: RequestInit) => {
    requests.push({ input, init });
    return response;
  }) as typeof fetch;
}

function jsonResponse(value: unknown): Response {
  return new Response(JSON.stringify(value), {
    status: 200,
    headers: { "content-type": "application/json" },
  });
}
