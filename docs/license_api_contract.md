# Lifetime Licence API Contract

Status: proposed Phase 1 contract; no hosted provider or production endpoint is
approved or integrated.

## Purpose and boundaries

The API validates one lifetime licence for one client and one registered
computer. A licence has no expiry date. The server can mark it `active` or
`revoked`; revocation never authorizes deletion or mutation of local client
data.

The remote service may store only:

- licence identifier;
- active or revoked status;
- registered device identifier;
- registered mobile number;
- activation date;
- last validation date.

It must not accept or store business profiles, GST information, PAN, parties,
bank details, images, challans, bills, invoices, payments, PDFs, spreadsheets,
or database files.

All endpoints must use HTTPS with normal certificate validation. The desktop
client must not contain an administrator password, server secret, signing
private key, or licence bypass. Any client authentication design must be safe
for distribution in an inspectable desktop binary.

## Domain results

The client maps every outcome to one of:

| Client result | Meaning |
|---|---|
| `notActivated` | No local activation exists. This is normally local state, not a server response. |
| `active` | The licence is active and registered to the supplied device. |
| `revoked` | The server has revoked the lifetime licence. |
| `deviceMismatch` | The licence is registered to another device. |
| `networkUnavailable` | DNS, connection, TLS transport, or timeout failure prevented a response. |
| `invalid` | Identifier/activation input is unknown, malformed, or not valid for activation. |
| `serverError` | Configuration, protocol, authentication, rate-limit, or 5xx failure. |

`networkUnavailable` and `serverError` are client-derived outcomes; they must
not be disguised as `active`. Phase 1 validates on every application startup
and fails closed to the transparent restricted screen when a fresh validation
does not return `active`. An offline grace policy requires explicit approval.

## Proposed endpoints

Final paths may change when the backend is approved, but an implementation must
preserve these semantics.

### `POST /v1/licences/activate`

Registers an unused/eligible lifetime licence to the supplied computer. The
operation must be idempotent for the same licence and device.

Request:

```json
{
  "licenceIdentifier": "string",
  "registeredMobileNumber": "string",
  "deviceIdentifier": "lowercase SHA-256 hex string",
  "client": {
    "application": "dreamt_billing",
    "version": "0.1.0",
    "platform": "windows"
  }
}
```

The current `DeviceIdentityService` derives the identifier by hashing a
namespaced, normalized Windows MachineGuid. The raw MachineGuid is never sent.
The `client` object is operational metadata and must not be persisted as
licence data unless separately approved.

Successful response:

```json
{
  "licenceIdentifier": "server canonical identifier",
  "status": "active",
  "registeredDeviceIdentifier": "lowercase SHA-256 hex string",
  "registeredMobileNumber": "9876543210",
  "activationDate": "2026-07-30T10:30:00Z",
  "lastValidationDate": "2026-07-30T10:30:00Z"
}
```

Expected domain failures:

```json
{
  "status": "invalid",
  "errorCode": "invalid_activation",
  "message": "The licence details could not be verified."
}
```

or:

```json
{
  "status": "deviceMismatch",
  "errorCode": "already_registered",
  "message": "This licence is registered to another computer."
}
```

### `POST /v1/licences/validate`

Checks current server status and device registration. It must not extend an
expiry because lifetime licences do not expire.

Request:

```json
{
  "licenceIdentifier": "server canonical identifier",
  "deviceIdentifier": "lowercase SHA-256 hex string",
  "client": {
    "application": "dreamt_billing",
    "version": "0.1.0",
    "platform": "windows"
  }
}
```

Active response uses the same response shape as activation with
`status: "active"` and an updated `lastValidationDate`.

Revoked response:

```json
{
  "licenceIdentifier": "server canonical identifier",
  "status": "revoked",
  "registeredDeviceIdentifier": "lowercase SHA-256 hex string",
  "registeredMobileNumber": "9876543210",
  "activationDate": "2026-07-30T10:30:00Z",
  "lastValidationDate": "2026-08-05T09:00:00Z",
  "errorCode": "licence_revoked",
  "message": "This lifetime licence has been revoked."
}
```

## HTTP behavior

Proposed mappings:

| HTTP status | Required interpretation |
|---|---|
| `200` | Parse the typed licence status. |
| `400` / `422` | `invalid` for invalid request/activation input. |
| `401` / `403` | `serverError`; client/API configuration must be corrected. |
| `404` | `invalid` without revealing whether mobile or identifier was wrong. |
| `409` | `deviceMismatch` when already registered elsewhere. |
| `429` | `serverError` with retry metadata; do not retry in a tight loop. |
| `500`–`599` | `serverError`; preserve all local data. |
| No valid HTTP response | `networkUnavailable`. |

Responses must use `Content-Type: application/json`, UTF-8, UTC ISO-8601
timestamps, stable machine-readable error codes, and generic user-safe
messages. The client must cap response size, validate every field, use bounded
timeouts, and avoid logging request bodies or sensitive identifiers.

## Local cache behavior

The client stores the last minimal response in `licence_cache`. A validation
result updates the cached status and validation date. Transient errors do not
delete activation details. Revocation or mismatch never deletes, corrupts, or
remotely wipes the local database or profile assets.

Local login remains a separate control. A valid local password cannot override
licence failure, and an active licence cannot bypass local login.

## Backend information required before implementation

Provide and approve:

- staging and production base URLs;
- final paths, schema, maximum lengths, and casing/spelling (`licence` versus
  `license`);
- safe client authentication and activation proof;
- canonical licence identifier versus user-entered activation code;
- device transfer/re-registration rules;
- complete status and error-code catalog;
- connect/read timeout, retry, backoff, and rate-limit rules;
- TLS/certificate requirements;
- offline grace decision;
- revocation/support workflow and user-facing contact details;
- data retention, access control, monitoring, and privacy approval;
- test credentials and deterministic staging cases for active, revoked,
  mismatch, invalid, rate-limited, and server-error results.

Only after approval should a real `LicenseService` be added and selected for
release builds.
