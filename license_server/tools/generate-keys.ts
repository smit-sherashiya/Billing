import { chmod, mkdir, writeFile } from "node:fs/promises";
import path from "node:path";
import { webcrypto } from "node:crypto";

const outputDirectory = path.resolve(process.argv[2] ?? "generated_secrets");
const keyId = process.argv[3] ?? `dreamt-billing-${new Date().toISOString().slice(0, 10)}`;

await mkdir(outputDirectory, { recursive: true, mode: 0o700 });
const pair = await webcrypto.subtle.generateKey(
  { name: "ECDSA", namedCurve: "P-256" },
  true,
  ["sign", "verify"],
);
const privateJwk = await webcrypto.subtle.exportKey("jwk", pair.privateKey) as JsonWebKey & { kid?: string };
const publicJwk = await webcrypto.subtle.exportKey("jwk", pair.publicKey) as JsonWebKey & { kid?: string };
privateJwk.kid = keyId;
publicJwk.kid = keyId;
privateJwk.alg = "ES256";
publicJwk.alg = "ES256";
privateJwk.use = "sig";
publicJwk.use = "sig";

const privatePath = path.join(outputDirectory, `${keyId}.private.jwk`);
const publicPath = path.join(outputDirectory, `${keyId}.public.jwk`);
await writeFile(privatePath, `${JSON.stringify(privateJwk)}\n`, { mode: 0o600, flag: "wx" });
await writeFile(publicPath, `${JSON.stringify(publicJwk)}\n`, { mode: 0o644, flag: "wx" });
await chmod(privatePath, 0o600);

console.log(`Private signing key written to ignored local file: ${privatePath}`);
console.log(`Public verification key written to: ${publicPath}`);
console.log("The private key value was not printed. Store it as LICENSE_SIGNING_PRIVATE_JWK.");
