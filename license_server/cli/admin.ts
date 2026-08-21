import { resolve } from "node:path";
import { createInterface } from "node:readline/promises";
import { stdin, stdout } from "node:process";
import { pathToFileURL } from "node:url";

const productionAdminOrigin = "https://license.speedybill.in";

type AdminCall = (method: string, path: string, body?: object) => Promise<unknown>;

export interface AdminClient {
  call: AdminCall;
}

interface AccessCredentials {
  clientId: string;
  clientSecret: string;
}

export function createAdminClient(
  environment: NodeJS.ProcessEnv = process.env,
  fetcher: typeof fetch = fetch,
): AdminClient {
  const configuredApiUrl = requiredEnvironment(environment, "LICENSE_ADMIN_API_URL");
  const apiUrl = configuredApiUrl.replace(/\/$/, "");
  const token = requiredEnvironment(environment, "LICENSE_ADMIN_TOKEN");
  const accessCredentials = resolveAccessCredentials(environment, configuredApiUrl);

  return {
    call: (method, path, body) => callAdmin(
      fetcher,
      apiUrl,
      token,
      accessCredentials,
      method,
      path,
      body,
    ),
  };
}

async function main(): Promise<void> {
  const client = createAdminClient();
  const [command, licenceId] = process.argv.slice(2);

  if (command === undefined) {
    usage();
    process.exitCode = 2;
  } else {
    await run(command, licenceId, client.call);
  }
}

async function run(
  command: string,
  licenceId: string | undefined,
  call: AdminCall,
): Promise<void> {
  switch (command) {
    case "create":
      print(await call("POST", "/v1/admin/licenses", {}), true);
      return;
    case "list":
      print(await call("GET", "/v1/admin/licenses?limit=100"));
      return;
    case "audit":
      print(await call("GET", "/v1/admin/audit?limit=100"));
      return;
    case "recovery-list":
      print(await call("GET", "/v1/admin/password-recovery?limit=100"));
      return;
    case "recovery-view":
      requireSupportReference(licenceId);
      print(await call(
        "GET",
        `/v1/admin/password-recovery/${encodeURIComponent(licenceId!)}`,
      ));
      return;
    case "recovery-authorize": {
      requireSupportReference(licenceId);
      const path = `/v1/admin/password-recovery/${encodeURIComponent(licenceId!)}`;
      const detail = await call("GET", path);
      print(detail);
      const body = await requiredRecoveryReasonBody();
      await requireExactConfirmation(`AUTHORIZE RECOVERY ${licenceId!}`);
      printRecoveryAuthorization(await call("POST", `${path}/authorize`, body));
      return;
    }
    case "recovery-cancel": {
      requireSupportReference(licenceId);
      const path = `/v1/admin/password-recovery/${encodeURIComponent(licenceId!)}`;
      print(await call("GET", path));
      const body = await requiredRecoveryReasonBody();
      await requireExactConfirmation(`CANCEL RECOVERY ${licenceId!}`);
      print(await call("POST", `${path}/cancel`, body));
      return;
    }
    case "view":
      requireLicenceId(licenceId);
      print(await call("GET", `/v1/admin/licenses/${encodeURIComponent(licenceId!)}`));
      return;
    case "suspend":
    case "reactivate":
      requireLicenceId(licenceId);
      print(await call("POST", `/v1/admin/licenses/${encodeURIComponent(licenceId!)}/${command}`, await reasonBody()));
      return;
    case "revoke":
    case "transfer":
    case "rotate-code":
      requireLicenceId(licenceId);
      await requireConfirmation(command, licenceId!);
      print(
        await call("POST", `/v1/admin/licenses/${encodeURIComponent(licenceId!)}/${command}`, await reasonBody()),
        command === "rotate-code",
      );
      return;
    default:
      usage();
      process.exitCode = 2;
  }
}

async function callAdmin(
  fetcher: typeof fetch,
  apiUrl: string,
  token: string,
  accessCredentials: AccessCredentials | undefined,
  method: string,
  path: string,
  body?: object,
): Promise<unknown> {
  const headers: Record<string, string> = {
    authorization: `Bearer ${token}`,
    ...(body === undefined ? {} : { "content-type": "application/json" }),
  };
  if (accessCredentials !== undefined) {
    headers["CF-Access-Client-Id"] = accessCredentials.clientId;
    headers["CF-Access-Client-Secret"] = accessCredentials.clientSecret;
  }

  let response: Response;
  try {
    response = await fetcher(`${apiUrl}${path}`, {
      method,
      headers,
      body: body === undefined ? undefined : JSON.stringify(body),
    });
  } catch (error) {
    throw new Error("Administrator request could not be completed.", { cause: error });
  }

  const responseBody = await response.text();
  let parsed: unknown;
  let isJson = true;
  try {
    parsed = JSON.parse(responseBody) as unknown;
  } catch {
    isJson = false;
  }

  if (!isJson) {
    if (isCloudflareAccessDenial(response)) {
      throw new Error("Cloudflare Access denied the request.");
    }
    throw new Error(
      response.ok
        ? "Administrator response was not valid JSON."
        : "Administrator request failed.",
    );
  }
  if (!response.ok) {
    const record = parsed as { message?: unknown; request_id?: unknown };
    throw new Error(
      `${typeof record.message === "string" ? record.message : "Administrator request failed."}` +
      `${typeof record.request_id === "string" ? ` Reference: ${record.request_id}` : ""}`,
    );
  }
  return parsed;
}

function resolveAccessCredentials(
  environment: NodeJS.ProcessEnv,
  apiUrl: string,
): AccessCredentials | undefined {
  let origin: string;
  try {
    origin = new URL(apiUrl).origin;
  } catch (error) {
    throw new Error("LICENSE_ADMIN_API_URL must be a valid URL.", { cause: error });
  }

  const clientId = optionalEnvironment(environment, "CF_ACCESS_CLIENT_ID");
  const clientSecret = optionalEnvironment(environment, "CF_ACCESS_CLIENT_SECRET");
  if ((clientId === undefined) !== (clientSecret === undefined)) {
    throw new Error(
      "CF_ACCESS_CLIENT_ID and CF_ACCESS_CLIENT_SECRET must be configured together.",
    );
  }
  if (origin === productionAdminOrigin && clientId === undefined) {
    throw new Error(
      "Cloudflare Access service-token credentials are required for the production admin origin.",
    );
  }
  return clientId === undefined || clientSecret === undefined
    ? undefined
    : { clientId, clientSecret };
}

function isCloudflareAccessDenial(response: Response): boolean {
  const responseUrl = response.url.toLowerCase();
  return response.status === 401 ||
    response.status === 403 ||
    responseUrl.includes("cloudflareaccess.com");
}

async function reasonBody(): Promise<object> {
  const prompt = createInterface({ input: stdin, output: stdout });
  try {
    const reason = (await prompt.question("Non-sensitive reason (optional): ")).trim();
    const administrator = (process.env.LICENSE_ADMIN_IDENTIFIER ?? "").trim();
    return {
      ...(reason === "" ? {} : { reason }),
      ...(administrator === "" ? {} : { administrator_identifier: administrator }),
    };
  } finally {
    prompt.close();
  }
}

async function requireConfirmation(action: string, licenceId: string): Promise<void> {
  const prompt = createInterface({ input: stdin, output: stdout });
  try {
    const answer = await prompt.question(`Type ${action.toUpperCase()} ${licenceId} to continue: `);
    if (answer.trim() !== `${action.toUpperCase()} ${licenceId}`) {
      throw new Error("Confirmation did not match; no change was made.");
    }
  } finally {
    prompt.close();
  }
}

async function requiredRecoveryReasonBody(): Promise<object> {
  const prompt = createInterface({ input: stdin, output: stdout });
  try {
    const reason = (await prompt.question("Non-sensitive verified support reason (required): ")).trim();
    if (reason === "") {
      throw new Error("A non-sensitive support reason is required.");
    }
    const administrator = (process.env.LICENSE_ADMIN_IDENTIFIER ?? "").trim();
    return {
      support_reason: reason,
      ...(administrator === "" ? {} : { administrator_identifier: administrator }),
    };
  } finally {
    prompt.close();
  }
}

async function requireExactConfirmation(expected: string): Promise<void> {
  const prompt = createInterface({ input: stdin, output: stdout });
  try {
    const answer = await prompt.question(`Type ${expected} to continue: `);
    if (answer.trim() !== expected) {
      throw new Error("Confirmation did not match; no change was made.");
    }
  } finally {
    prompt.close();
  }
}

function print(value: unknown, containsOneTimeCode = false): void {
  console.log(JSON.stringify(value, null, 2));
  if (containsOneTimeCode) {
    console.log("Store the activation code securely now; the service never stores or shows it again.");
  }
}

function printRecoveryAuthorization(value: unknown): void {
  if (value === null || typeof value !== "object" || Array.isArray(value)) {
    throw new Error("The recovery authorization response was invalid.");
  }
  const response = value as Record<string, unknown>;
  const code = response.authorization_code;
  if (typeof code !== "string" || code === "") {
    throw new Error("The recovery authorization code was not returned.");
  }
  const safe = { ...response };
  delete safe.authorization_code;
  console.log(JSON.stringify(safe, null, 2));
  console.log(`One-time recovery authorization code: ${code}`);
  console.log("Valid for 15 minutes. It cannot be retrieved again.");
  console.log("Do not store it in tickets or logs unless the approved support process requires it.");
}

function requiredEnvironment(environment: NodeJS.ProcessEnv, name: string): string {
  const value = environment[name]?.trim();
  if (!value) throw new Error(`${name} must be set in the developer environment.`);
  return value;
}

function optionalEnvironment(
  environment: NodeJS.ProcessEnv,
  name: string,
): string | undefined {
  const value = environment[name]?.trim();
  return value === "" || value === undefined ? undefined : value;
}

function requireLicenceId(value: string | undefined): asserts value is string {
  if (!value) throw new Error("A SpeedyBill licence identifier (SPBL-...) is required.");
}

function requireSupportReference(value: string | undefined): asserts value is string {
  if (!value || !/^RCV-[A-HJ-NP-Z2-9]{5}(?:-[A-HJ-NP-Z2-9]{5}){2}$/.test(value)) {
    throw new Error("A SpeedyBill recovery support reference (RCV-...) is required.");
  }
}

function usage(): void {
  console.error(
    "SpeedyBill licence administration\n" +
    "Usage: npm run admin -- <create|list|view|suspend|reactivate|revoke|transfer|rotate-code|audit|" +
    "recovery-list|recovery-view|recovery-authorize|recovery-cancel> [SPBL-licence-id|RCV-support-reference]",
  );
}

function isDirectExecution(): boolean {
  const entryPoint = process.argv[1];
  return entryPoint !== undefined && import.meta.url === pathToFileURL(resolve(entryPoint)).href;
}

if (isDirectExecution()) {
  try {
    await main();
  } catch (error) {
    console.error(error instanceof Error ? error.message : "Administrator request failed.");
    process.exitCode = 1;
  }
}
