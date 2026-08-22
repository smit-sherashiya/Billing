# Production Licensing Configuration Contract

This document is the operational source of truth for SpeedyBill v1 production
licensing. The Dart client configuration class, Worker `Env` type, and D1
migrations remain the code authorities for their respective formats. No
production deployment is authorized by this document.

## Approved production policy

Production uses one dedicated custom HTTPS domain. A `workers.dev` hostname,
staging or development hostname, localhost, IP loopback address, insecure HTTP
URL, debug service, and `FakeLicenseService` are not production endpoints.

The approved hostname and signing key ID belong in the public tracked policy
file `installer/windows/release-license-policy.json`. Release preflight must
fail if the release inputs do not exactly match that policy.

Approval record:

- approved production host: `license.speedybill.in`;
- authoritative signing key ID: `speedybill-production-2026-01`;
- approved initial minimum supported application version: `1.0.0`;
- authoritative public-key thumbprint:
  `Hwu8krLxQwCxXwSGUFFDIkugxyqSLZE12LeQYLdPoHs`;
- bootstrap public key with thumbprint
  `0Xe9IIZwQCGwuqLwoDPfYn2XzxIasOcx4YAzcwiOB08` is stale/archival and must not
  be used.

## Public client contract

`installer/windows/release-license-defines.json` is ignored by Git and contains
exactly these four public values:

- `LICENSE_API_BASE_URL`: the approved custom HTTPS origin, with no path,
  query, fragment, credentials, or non-standard port;
- `LICENSE_PRODUCT_ID`: exactly `speedybill`;
- `LICENSE_KEY_ID`: the approved production signing key ID;
- `LICENSE_VERIFY_PUBLIC_KEY`: a JSON string containing a public P-256/ES256
  JWK or JWK set. Every key is verification-only and contains no private `d`.

No private or Worker-only value is a Flutter, installer, or release-preflight
input.

## Worker and D1 contract

Required plain Worker/environment values:

- D1 binding `DB`, pointing at the approved production D1 database;
- `PRODUCT_ID=speedybill`;
- `SIGNING_KEY_ID`, exactly matching the approved client key ID;
- `MINIMUM_SUPPORTED_APP_VERSION`, approved separately before deployment;
- `workers_dev=false` and the approved custom-domain route;
- Cloudflare Access protection for `/v1/admin/*`, in addition to the bearer
  token checked by the Worker.

Required encrypted Worker secrets:

- `LICENSE_SIGNING_PRIVATE_JWK`;
- `ACTIVATION_CODE_PEPPER`;
- `RECOVERY_CODE_PEPPER`;
- `ADMIN_API_TOKEN`.

Set secrets interactively. Never place their values in Git, Wrangler JSON,
Flutter defines, installer inputs, tests, logs, documentation, or command-line
arguments. Keep the signing private JWK in protected offline escrow as well as
the Worker secret store; losing it requires a coordinated key/client rollout.

## D1 migration and feature checklist

The production database must apply, in order:

1. `license_server/migrations/0001_initial.sql` for lifetime licences,
   one-active-device enforcement, activation records, audit events, and rate
   limits;
2. `license_server/migrations/0002_password_recovery.sql` for recovery
   requests, state, continuity bindings, expiries, failed-attempt counts, and
   one-time consumption.

The Worker and automated tests cover activation, validation, the seven-day
offline entitlement, suspend, reactivate, revoke, manual transfer, code
rotation, administrator authorization, and rate limiting. Recovery is
support-authorized and requires the recovery pepper, an ES256 signed grant,
licence/device/username/nonce/token-version binding, request and authorization
expiry, five-attempt enforcement, atomic one-time consumption, and replay
rejection.

Do not apply either migration to production until the production D1 database
and deployment are explicitly approved.

## Minimum supported version

The approved initial v1 value is `1.0.0`, matching the current `1.0.0+1`
Windows release. Production deployments must keep
`MINIMUM_SUPPORTED_APP_VERSION=1.0.0` unless the release owner separately
approves a later minimum.

Each signed entitlement carries the configured minimum. A client below it
rejects the signed response and fails closed; recovery requests and redemption
below it are also rejected by the Worker. To raise the minimum later, first
publish and verify the replacement client, communicate the update, and allow a
rollout window before changing the Worker value. Lifetime ownership must not be
confused with support for indefinitely old binaries: an abrupt increase can
strand legitimate users once their existing seven-day offline entitlement can
no longer be refreshed.

## Release and packaging gate

Run preflight before every release build:

```powershell
dart run tool/release_license_preflight.dart `
  --defines installer/windows/release-license-defines.json `
  --policy installer/windows/release-license-policy.json
```

It accepts public configuration only and fails on unresolved policy values,
HTTP, localhost, `workers.dev`, staging/development/test/fake identifiers,
wrong product, unapproved host/key, unexpected fields, malformed JWKs,
non-P-256/ES256 keys, signing-capable key operations, or private `d` material.

After preflight passes, build with:

```powershell
flutter build windows --release `
  --build-name 1.0.0 `
  --build-number <approved-build-number> `
  --dart-define-from-file=installer/windows/release-license-defines.json
```

Package only through `installer/windows/package-release.ps1 -BuildNumber
<approved-build-number>`; it reruns the same preflight, rebuilds Windows from
the validated define file, and invokes Inno Setup only after that build
succeeds. A failed preflight cannot reuse or package an earlier staging bundle.

## Inputs still requiring approval

- production Worker name/account and D1 database ID;
- signing private JWK and protected escrow procedure;
- independent activation and recovery peppers;
- administrator token;
- Cloudflare Access policy and authorized operators;
- Windows release build number.
