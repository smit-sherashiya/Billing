# SpeedyBill Licence Server

Production-oriented Cloudflare Worker and D1 implementation for the
`speedybill` lifetime licence. This directory is operationally separate from
Flutter and is never packaged into the Windows client.

Before the first deployment, its namespace was finalized with Worker and D1
name `speedybill` and activation-code/public-licence prefix `SPBL-`. Staging
uses a separate staging key ID. The production key ID and custom HTTPS domain
remain approval-owned public inputs; do not copy staging values into production.
The Flutter package and local data identifiers remain unchanged because they
are separate compatibility concerns.

## Local verification

```powershell
npm ci
npm run typecheck
npm test
npm run lint
npm run deploy:dry-run
```

Tests run in Cloudflare's Workers Vitest runtime with a local D1 binding and
apply all migrations in `migrations/`, currently `0001_initial.sql` and
`0002_password_recovery.sql`. They generate temporary signing keys in memory
and contain no deployable secret.

For an interactive local Worker, generate ignored local values first:

```powershell
npm run generate:keys
npm run generate:admin-token
```

Create `license_server/.dev.vars` locally with the four required Worker secret
names: signing private JWK, activation pepper, recovery pepper, and admin token.
Never commit that file. Apply and start local D1:

```powershell
npm run migrate:local
npm run dev
```

`wrangler.local.jsonc` has `workers_dev: false`, a local-only name, and a local
D1 identifier. It is not a deploy configuration.

## Local end-to-end exercise

The ignored test-value helper and the real Dart HTTP client can exercise the
complete local Worker/D1 flow without a Cloudflare deployment:

```powershell
npm run prepare:e2e
npm run migrate:local
npm run dev
```

With the local Worker still running, use another PowerShell session:

```powershell
$env:LICENSE_E2E_API_URL='http://127.0.0.1:8787'
$env:LICENSE_E2E_ADMIN_TOKEN_FILE="$PWD\generated_secrets\local-e2e-admin-token.txt"
$env:LICENSE_E2E_PUBLIC_JWK_FILE="$PWD\generated_secrets\local-e2e-public.jwk"
dart run ..\tool\license_local_e2e.dart
```

The generated `.dev.vars`, administrator token, and private key material are
ignored by Git. The exercise covers activation, validation, offline grace and
expiry, suspend/reactivate/revoke, transfer, and the request privacy boundary.
`prepare:e2e` also generates a distinct ignored `RECOVERY_CODE_PEPPER`; neither
pepper value is printed or written to tracked configuration.

## Administrator CLI

Set `LICENSE_ADMIN_API_URL` and `LICENSE_ADMIN_TOKEN` only in the developer
environment, optionally set `LICENSE_ADMIN_IDENTIFIER`, then run:

```powershell
npm run admin -- create
npm run admin -- list
npm run admin -- view <licence-id>
npm run admin -- suspend <licence-id>
npm run admin -- reactivate <licence-id>
npm run admin -- revoke <licence-id>
npm run admin -- transfer <licence-id>
npm run admin -- rotate-code <licence-id>
npm run admin -- audit
npm run admin -- recovery-list
npm run admin -- recovery-view <support-reference>
npm run admin -- recovery-authorize <support-reference>
npm run admin -- recovery-cancel <support-reference>
```

The plaintext activation code is returned only by `create` and `rotate-code`.
The CLI never stores the administrator token and requires typed confirmation
before revoke, transfer, or rotation.

Administrator requests always require the Worker's bearer-token authentication:

- `LICENSE_ADMIN_TOKEN` authenticates the request to the Worker;
- `CF_ACCESS_CLIENT_ID` and `CF_ACCESS_CLIENT_SECRET` are optional and
  authenticate the request to Cloudflare Access when Access is deployed and
  configured for the admin origin.

The current production deployment at `https://license.speedybill.in` supports
bearer-token-only administration and does not require Cloudflare Access. The
Access credential pair remains supported for future Access-enabled deployments;
if either value is configured then both are required. Store all credential
values only in an approved secret store or the operator's environment. Never
place them in tracked files or print them in logs.

Password recovery is online-only and support-authorized. The authorize command
requires a non-sensitive verified support reason and exact typed confirmation,
then displays a 15-minute one-time authorization code once. The server stores
only its HMAC and never accepts or stores a local account password or hash.

See `../docs/production_license_configuration.md` for the authoritative
production contract and `../docs/license_deployment.md` for user-owned
deployment steps.
