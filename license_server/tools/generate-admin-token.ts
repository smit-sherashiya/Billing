import { randomBytes } from "node:crypto";
import { chmod, mkdir, writeFile } from "node:fs/promises";
import path from "node:path";

const outputDirectory = path.resolve(process.argv[2] ?? "generated_secrets");
await mkdir(outputDirectory, { recursive: true, mode: 0o700 });
const outputPath = path.join(outputDirectory, "admin-token.txt");
const token = randomBytes(48).toString("base64url");
await writeFile(outputPath, `${token}\n`, { mode: 0o600, flag: "wx" });
await chmod(outputPath, 0o600);
console.log(`Administrator token written to ignored local file: ${outputPath}`);
console.log("The token value was not printed. Store it as ADMIN_API_TOKEN.");
