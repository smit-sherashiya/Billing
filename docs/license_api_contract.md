# SpeedyBill Lifetime Licence API Contract

Status: implemented locally for Phase 7; external deployment is not approved.

## Privacy boundary

The service accepts only an activation code or canonical licence identifier,
product ID, namespaced SHA-256 device hash, application version, and random
request nonce. It does not accept business profiles, GSTINs, PANs, Parties,
Brokers, Qualities, Challans, Bills, taka entries, PDFs, spreadsheets, operator
profiles, password hashes, database files, or raw Windows MachineGuid values.

## Client endpoints

- `POST /v1/licenses/activate`
- `POST /v1/licenses/validate`
- `GET /v1/health`

Activation JSON contains exactly:

```json
{
  "activation_code": "SPBL-XXXXX-XXXXX-XXXXX-XXXXX",
  "product_id": "speedybill",
  "device_hash": "64 lowercase hexadecimal characters",
  "application_version": "1.0.0+1",
  "request_nonce": "base64url random value"
}
```

`speedybill` is the licence product identifier. It was finalized before any
production licence records or activation codes were created.

Validation replaces `activation_code` with `licence_id`. Requests are HTTPS
JSON, capped at 8 KiB, strictly shaped, and processed through prepared D1
statements. Known licence states are signed. Unknown codes and identifiers use
a generic response that does not disclose which input failed.

## Signed envelope

```json
{
  "payload": "base64url exact UTF-8 JSON bytes",
  "signature": "base64url raw P-256 ECDSA signature",
  "key_id": "<approved-production-key-id>"
}
```

The exact decoded payload bytes are signed with ECDSA P-256/SHA-256 (`ES256`).
The client verifies the signature before parsing JSON. Claims are:

- `alg`, fixed to `ES256`;
- `token_id`;
- `licence_id`;
- `product_id`;
- `device_hash`;
- `status`: `active`, `suspended`, `revoked`, `device_mismatch`, or `invalid`;
- `issued_at` and `server_validated_at` in UTC ISO-8601;
- `offline_valid_until`, issued by the server and never extended locally;
- `minimum_app_version`;
- positive `token_version`;
- echoed `request_nonce`;
- `signing_key_id`;
- `critical`, listing security-critical claims understood by the client.

Unknown key IDs, algorithms, critical claims, malformed payloads, signature
failures, wrong product/device/nonce, invalid time claims, and unsupported
minimum versions fail closed.

## Behaviour

The first valid activation atomically occupies the licence's single active
device slot. Repeating activation for the same device is idempotent. A second
device is rejected until a developer-approved transfer deactivates the old
registration and increments `token_version`.

Validation is attempted on every startup. A verified active response replaces
the local signed entitlement. If and only if the endpoint cannot be reached,
the client may accept an already verified active entitlement through its exact
`offline_valid_until` instant. A verified suspended, revoked, invalid, or
device-mismatch response always overrides cached grace. Material backward
clock movement requires an online validation and never extends the deadline.

The old transferred computer can use only its already-issued entitlement until
that deadline; transfer cannot remotely erase a signed token from an offline
computer. Local business data is never deleted or modified by licence state.

## Administrator endpoints

- `POST /v1/admin/licenses`
- `GET /v1/admin/licenses`
- `GET /v1/admin/licenses/{id}`
- `POST /v1/admin/licenses/{id}/suspend`
- `POST /v1/admin/licenses/{id}/reactivate`
- `POST /v1/admin/licenses/{id}/revoke`
- `POST /v1/admin/licenses/{id}/transfer`
- `POST /v1/admin/licenses/{id}/rotate-code`
- `GET /v1/admin/audit`

All require the `ADMIN_API_TOKEN` Worker secret as a bearer token. Production
should add Cloudflare Access as another control. List endpoints have bounded
pagination. Activation codes are high-entropy, case-insensitive, shown once,
stored only as an HMAC-SHA256 lookup using `ACTIVATION_CODE_PEPPER`, and never
logged. Revoke, transfer, and rotation require explicit CLI confirmation.

Licence state transitions are `active -> suspended`, `suspended -> active`,
and `active|suspended -> revoked`. Revocation is terminal: every subsequent
licence lifecycle mutation is rejected with `409 licence_state_conflict`.
Validation and activation continue to return a signed revoked entitlement and
never create or restore a device binding for a revoked licence.

## Server secrets and public configuration

Worker secrets:

- `LICENSE_SIGNING_PRIVATE_JWK`
- `ACTIVATION_CODE_PEPPER`
- `RECOVERY_CODE_PEPPER`
- `ADMIN_API_TOKEN`

Flutter may contain only the HTTPS API base URL, product ID, signing key IDs,
and public verification JWKs. It never contains a private signing key or
administrator credential.
