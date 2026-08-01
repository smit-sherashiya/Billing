import path from "node:path";
import { cloudflareTest, readD1Migrations } from "@cloudflare/vitest-pool-workers";
import { defineConfig } from "vitest/config";

export default defineConfig(async () => {
  const migrations = await readD1Migrations(path.join(import.meta.dirname, "migrations"));
  return {
    plugins: [
      cloudflareTest({
        wrangler: { configPath: "./wrangler.test.jsonc" },
        miniflare: {
          d1Databases: ["DB"],
          bindings: {
            PRODUCT_ID: "dreamt_billing",
            SIGNING_KEY_ID: "test-key-1",
            MINIMUM_SUPPORTED_APP_VERSION: "0.6.2",
            TEST_MIGRATIONS: migrations,
          },
        },
      }),
    ],
    test: {
      globals: false,
      restoreMocks: true,
      setupFiles: ["./test/apply-migrations.ts"],
    },
  };
});
