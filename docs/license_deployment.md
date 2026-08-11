# Licence Service Deployment Runbook

No deployment is authorized or performed by Phase 7. Complete these steps only
after the user has authenticated Wrangler, approved Worker names and domains,
and supplied all user-owned Cloudflare identifiers.

The public/private input boundary, domain policy, minimum-version policy, and
release gate are authoritative in
[`production_license_configuration.md`](production_license_configuration.md).

## Prerequisites

1. A user-owned Cloudflare account with Workers and D1 enabled.
2. Node.js 24 or another Wrangler-supported release.
3. Wrangler authentication through `npx wrangler login`.
4. Approved staging and production Worker names.
5. An approved staging `workers.dev` address and production custom HTTPS
   domain. Do not use `workers.dev` as the production endpoint.
6. Separate staging and production D1 databases and secrets.

## Prepare configuration

Copy `license_server/wrangler.deploy.example.jsonc` to the ignored
`license_server/wrangler.deploy.jsonc`. The approved Worker and D1 deployment
name is `speedybill`; replace the remaining `REPLACE_WITH_...` values with
approved user-owned values. Create D1 with Wrangler and copy its returned
database ID; no example ID or placeholder is valid. Do not apply production
migrations until deployment approval. When approved, confirm both migrations
are discovered before applying them in order:

```powershell
npx wrangler d1 create speedybill
npx wrangler d1 migrations list speedybill --remote --config wrangler.deploy.jsonc
npx wrangler d1 migrations apply speedybill --remote --config wrangler.deploy.jsonc
```

For staging only, use an approved staging config with `workers_dev: true`. For
production, retain `workers_dev: false` and configure the approved custom
domain route.

## Generate and configure secrets

Run the utilities in a private workstation directory:

```powershell
npm run generate:keys -- generated_secrets <approved-production-key-id>
npm run generate:admin-token
```

Use key generation only for an explicitly approved initial key when no
production key already exists. If an approved production key exists, use its
escrowed public/private pair; do not regenerate or rotate it as part of this
runbook.

They write ignored files with restrictive permissions and never print the
private value. Generate independent cryptographically random activation-code
and recovery-code peppers. Set all four secrets interactively; do not put
values in source, documentation, shell history, Flutter configuration, the
release preflight, or the Wrangler file:

```powershell
npx wrangler secret put LICENSE_SIGNING_PRIVATE_JWK --config wrangler.deploy.jsonc
npx wrangler secret put ACTIVATION_CODE_PEPPER --config wrangler.deploy.jsonc
npx wrangler secret put RECOVERY_CODE_PEPPER --config wrangler.deploy.jsonc
npx wrangler secret put ADMIN_API_TOKEN --config wrangler.deploy.jsonc
```

Cloudflare documents Worker secrets as encrypted bindings and supports
declaring required secret names so upload/deploy fails when they are missing.

## Verify and deploy

```powershell
npm ci
npm run typecheck
npm test
npm run lint
npx wrangler deploy --dry-run --config wrangler.deploy.jsonc
```

The dry run must show the production `DB` binding, `PRODUCT_ID=speedybill`, the
approved production signing key ID, the explicitly approved minimum version,
all four required secret names, `workers_dev=false`, and the approved custom
domain. It must not show secret values.

After explicit deployment approval, deploy staging, run the full activation,
validation, offline, suspension, reactivation, revocation, transfer, and
password-recovery checks, then separately approve production deployment.
Cloudflare Access must protect `/v1/admin/*` in addition to the bearer token.

## Flutter release configuration

Build only after the custom HTTPS endpoint, public JWK, production key ID, and
tracked public policy are approved. Create the ignored four-field define file
as described in `windows_release.md`, run preflight, then build:

```powershell
dart run tool/release_license_preflight.dart `
  --defines installer/windows/release-license-defines.json `
  --policy installer/windows/release-license-policy.json

flutter build windows --release `
  --build-name 1.0.0 `
  --build-number <approved-build-number> `
  --dart-define-from-file=installer/windows/release-license-defines.json
```

The public JWK is not secret, but the build must never receive a private `d`
parameter, signing key, either pepper, administrator token, D1 identifier, or
other Worker-only value.

## Key rotation and loss

For planned rotation, generate a new P-256 pair and key ID, configure the new
private key on the Worker, and ship a Flutter build whose public JWK set trusts
both old and new key IDs before issuing new tokens. After all supported clients
trust the new key, switch signing and retain the old public key through the
maximum seven-day entitlement window plus rollout safety time.

If the active signing private key is lost, it cannot be recovered from D1 or
the client. Generate a new pair, securely update the Worker, and release a
client that trusts the new public key. Existing clients that do not trust it
will fail closed. Preserve protected offline backups of signing keys according
to the developer's security policy.

## Monitoring, rollback, and recovery

Monitor health, error counts, response latency, D1 failures, and rate-limit
events without request bodies, activation codes, signed payloads, device hashes,
or client data. Use correlation IDs for support.

For a bad Worker release, use Cloudflare's version rollback to the last tested
version while preserving D1 and secrets. Database migrations are forward-only;
test them on staging and use D1 Time Travel/backups under the account's approved
recovery procedure. Never roll back by deleting licence tables.

The administration CLI supports creation, suspension, reactivation, revocation,
manual transfer, code rotation, detail/list views, and audit history. A previous
offline computer may continue only until its already-issued signed deadline.
