import { createInterface } from "node:readline/promises";
import { stdin, stdout } from "node:process";

const apiUrl = requiredEnvironment("LICENSE_ADMIN_API_URL").replace(/\/$/, "");
const token = requiredEnvironment("LICENSE_ADMIN_TOKEN");
const [command, licenceId] = process.argv.slice(2);

if (command === undefined) {
  usage();
  process.exitCode = 2;
} else {
  await run(command, licenceId);
}

async function run(command: string, licenceId?: string): Promise<void> {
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

async function call(method: string, path: string, body?: object): Promise<unknown> {
  const response = await fetch(`${apiUrl}${path}`, {
    method,
    headers: {
      authorization: `Bearer ${token}`,
      ...(body === undefined ? {} : { "content-type": "application/json" }),
    },
    body: body === undefined ? undefined : JSON.stringify(body),
  });
  const parsed: unknown = await response.json();
  if (!response.ok) {
    const record = parsed as { message?: unknown; request_id?: unknown };
    throw new Error(
      `${typeof record.message === "string" ? record.message : "Administrator request failed."}` +
      `${typeof record.request_id === "string" ? ` Reference: ${record.request_id}` : ""}`,
    );
  }
  return parsed;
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

function print(value: unknown, containsOneTimeCode = false): void {
  console.log(JSON.stringify(value, null, 2));
  if (containsOneTimeCode) {
    console.log("Store the activation code securely now; the service never stores or shows it again.");
  }
}

function requiredEnvironment(name: string): string {
  const value = process.env[name]?.trim();
  if (!value) throw new Error(`${name} must be set in the developer environment.`);
  return value;
}

function requireLicenceId(value: string | undefined): asserts value is string {
  if (!value) throw new Error("A SpeedyBill licence identifier (SPBL-...) is required.");
}

function usage(): void {
  console.error(
    "SpeedyBill licence administration\n" +
    "Usage: npm run admin -- <create|list|view|suspend|reactivate|revoke|transfer|rotate-code|audit> [SPBL-licence-id]",
  );
}
