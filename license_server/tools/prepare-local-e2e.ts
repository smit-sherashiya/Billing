import { randomBytes, webcrypto } from "node:crypto";
import { chmod, mkdir, writeFile } from "node:fs/promises";
import path from "node:path";

const root = path.resolve(import.meta.dirname, "..");
const generated = path.join(root, "generated_secrets");
await mkdir(generated, { recursive: true, mode: 0o700 });

const pair = await webcrypto.subtle.generateKey(
  { name: "ECDSA", namedCurve: "P-256" },
  true,
  ["sign", "verify"],
);
const privateJwk = await webcrypto.subtle.exportKey("jwk", pair.privateKey) as JsonWebKey & { kid?: string };
const publicJwk = await webcrypto.subtle.exportKey("jwk", pair.publicKey) as JsonWebKey & { kid?: string };
privateJwk.kid = "local-development-key";
publicJwk.kid = "local-development-key";
privateJwk.alg = publicJwk.alg = "ES256";
privateJwk.use = publicJwk.use = "sig";
const adminToken = randomBytes(48).toString("base64url");
const pepper = randomBytes(48).toString("base64url");
const recoveryPepper = randomBytes(48).toString("base64url");

const devVarsPath = path.join(root, ".dev.vars");
const publicPath = path.join(generated, "local-e2e-public.jwk");
const tokenPath = path.join(generated, "local-e2e-admin-token.txt");
await writeFile(
  devVarsPath,
  `LICENSE_SIGNING_PRIVATE_JWK='${JSON.stringify(privateJwk)}'\n` +
    `ACTIVATION_CODE_PEPPER='${pepper}'\n` +
    `RECOVERY_CODE_PEPPER='${recoveryPepper}'\n` +
    `ADMIN_API_TOKEN='${adminToken}'\n`,
  { mode: 0o600, flag: "w" },
);
await writeFile(publicPath, `${JSON.stringify(publicJwk)}\n`, { mode: 0o644, flag: "w" });
await writeFile(tokenPath, `${adminToken}\n`, { mode: 0o600, flag: "w" });
await chmod(devVarsPath, 0o600);
await chmod(tokenPath, 0o600);

console.log("Ignored local end-to-end secrets and public key were generated without printing secret values.");
