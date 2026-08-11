# SpeedyBill

SpeedyBill is a Windows desktop billing application. Phase 7
adds a production-oriented lifetime-licence service while preserving the
verified authentication, master-data, document, export, backup, profile, and
local-data foundation.
Payments, receipts, balances, purchase registers, cloud export, and automatic
workbook synchronisation are intentionally not implemented.

## Current capabilities

- Guarded startup flow: licence check -> login -> profile setup -> Yearly Transactions.
- Lifetime licence activation and startup validation through a separate
  Cloudflare Worker/D1 service using signed ES256 responses, one active
  computer, manual transfers, suspension/revocation, and a server-issued
  seven-day offline allowance.
- Debug-only fake licence service. Release mode selects the real HTTPS service
  only when every compile-time value is valid; otherwise it remains fail-closed
  and can never silently use the fake.
- One device-local client login with PBKDF2-HMAC-SHA256 password hashing,
  repeated-failure throttling, per-launch sessions, logout, and a ten-minute
  inactivity lock.
- One-time local credential enrollment after successful licence activation.
  There is no default password, public registration, role system, or recovery
  backdoor.
- Guided business-profile setup with local drafts, field validation, managed
  company-logo import, and final review.
- Non-destructive business-profile history. Every settings save creates a new
  active version after local password confirmation.
- Centralized SpeedyBill branding with the supplied transparent wordmark. The
  developer/app placeholders, client company logo, and operator profile photo
  remain four explicitly separate identities.
- PNG/JPEG client logos and operator photos are decoded and validated locally,
  limited to 5 MB and safe dimensions, checksummed, and stored as SQLite BLOBs.
  The app never depends on the originally selected external file.
- The dedicated Profile screen supports display name, optional phone/email,
  operator photo, immutable revision history, restore-as-new-revision, and a
  separate current-password-protected password-change action. Login username
  remains read-only.
- Material 3 Windows shell with Party Master, Yearly Transactions, Broker
  Master, and History navigation.
- Local Party Master with validation, duplicate warnings, active/inactive
  records, search, details, and non-destructive updates.
- Local Broker Master with validation, duplicate warnings, active/inactive
  records, search, details, and non-destructive updates.
- Settings-based Quality Master with local search, validation, duplicate
  warnings, active/inactive records, and a seed-once editable default.
- Challan creation exclusively from Party Details, with immutable company,
  party, broker, and quality snapshots.
- Exact taka metre storage in integer hundredths, one to 48 taka lines,
  duplicate checks, and live exact totals.
- Atomic and idempotent financial-year Challan number allocation. Editing and
  cancellation preserve the allocated number and all historical revisions.
- Current-year Challans projected directly into Transactions and all-year
  Challans projected into History; no duplicated transaction/history tables.
- A Bill Pending handoff that reserves the shared future Bill number without
  creating a Bill record.
- Locally generated one-page A4 Challan PDFs containing two identical copies.
  Each copy displays only the one to four taka blocks required by the saved
  line count, with at most 12 lines per equal-width block. The approved
  four-block layout remains unchanged for 37 to 48 lines.
- Drift/SQLite schema version 3 with explicit, non-destructive migrations from
  versions 1 and 2.
- One persistent Bill per non-cancelled Challan, using the same financial year
  and immutable document number.
- Resumable Bill Drafts with manual Rate, Bill/Supply dates, Due Days, derived
  Due Date, Place of Supply, and an independently editable Bill Remark.
- Exact integer calculations for taxable value, configurable GST, pre-round
  total, signed Round-Off, whole-rupee final amount, Indian amount in words,
  and display-only Sale Average Rate.
- Draft, Finalised, and Cancelled Bill lifecycles with immutable revisions,
  audit events, preserved PDFs, and no hard-delete path.
- Linked Challan edits refresh shared Bill snapshots/totals while retaining
  Rate, Bill dates, Due Days, and Bill Remark.
- One logical Transactions/History row per Challan/Bill pair.
- Full-page, one-page A4 Tax Invoice PDFs using only the client Business
  Profile branding, bank details, terms, and signature.
- Drift/SQLite schema version 4 with a non-destructive migration from version 3.
- On-demand yearly Sales Register `.xlsx` export from current Bill rows.
- Exactly one visible `Sales Register` worksheet with the approved 14 columns,
  typed date/numeric/text cells, frozen/filterable headers, readable widths,
  wrapped long text, and a subtle Cancelled-row treatment.
- Finalised and Cancelled Bills are exported; Draft Bills are excluded.
  Cancelled values remain unchanged.
- Export is blocked, with affected Bill numbers, when a Bill uses IGST,
  a GST rate other than 5%, or incompatible CGST/SGST values because the
  approved register has only 2.5% CGST and 2.5% SGST columns.
- Financial-year selection, eligible-Bill count, explicit overwrite handling,
  saved-path feedback, and a Windows Open Folder action in Yearly Transactions.
- Excel generation is read-only: schema version remains 4 and no export table,
  revision, audit event, cloud upload, or continuously maintained workbook is
  created.
- Challan and Bill editors use a fixed, responsive bottom action bar so the
  Edit/Done, Save, Print, and Generate/Open Bill actions remain available while
  long forms and all 48 taka rows scroll independently.
- New documents open in Edit mode. Done validates a read-only preview; editing
  a saved document immediately disables Print and Bill handoff until Save
  commits the data and updates the latest local PDF.
- `Ctrl+S`, `Ctrl+P`, and `Ctrl+E` provide Save, enabled Print, and Edit/Done
  shortcuts. Unsaved navigation always offers Save Changes, Discard Changes,
  and Stay Here.
- The PDF root folder is configurable in Settings. Latest user-facing PDFs are
  written atomically while immutable revision files and database metadata are
  preserved.
- A validated, local SQLite snapshot is created automatically after the first
  successful login on each Asia/Kolkata calendar day. `Backup Now` uses the
  same consistent snapshot, checksum, integrity-check, and atomic-write path.
- The Home page shows a compact, non-blocking backup status without exposing
  internal filenames or locations. Backup failures never block billing work or
  modify business data.
- Settings provides password-protected restore from validated local restore
  points. Restore creates a new Before Restore safety backup, atomically
  replaces the database, validates integrity and foreign keys, and requires an
  application restart and a fresh login.
- The latest 30 valid managed backups are retained. Temporary and old managed
  backup files are handled through exact validated paths; unrelated files are
  never selected for pruning.
- Client company logos and operator photos survive the same database-only
  Backup/Restore process. A new Challan clones the active company logo into an
  immutable document-logo snapshot; linked Bills reuse that snapshot, and old
  document regeneration never consults the current Business Profile logo.
- The authenticated dashboard shows the client company identity separately
  from the SpeedyBill application mark and the operator avatar.

## Technology and architecture

The project uses Flutter/Dart, Riverpod, `go_router`, Drift, SQLite,
`cryptography`, `path_provider`, `file_selector`, `pdf`, `printing`,
`excel_community`, `archive`, `image`, and `win32_registry`. Features are
separated into domain interfaces/models, data implementations, application
coordination, and presentation. UI code depends on repository and service
abstractions rather than issuing SQL or network requests.

`ChallanApplicationService` coordinates validation, transactional
persistence, immutable snapshot capture, audit/revision recording, and
post-commit PDF generation. `BillApplicationService` applies the same
save-before-PDF rule to Bills. `BillLinkedUpdateHook` synchronises shared
snapshots and recalculates an existing Bill after a linked Challan edit.

Transactions and History are projections over Challans and their optional
one-to-one Bills. They do not have independent business-data tables.

The Sales Register is also a projection. `DriftSalesRegisterRepository` reads
the current Bill row for the selected financial year on every export.
`SalesRegisterValidator` checks the approved intrastate tax structure before a
save location is requested. `XlsxSalesRegisterWorkbookService` converts scaled
integer values into typed Excel cells without recalculating accounting values.
`SalesRegisterExportService` coordinates the local save workflow without
writing to the database.

`DocumentPdfStorageService` resolves the configured PDF root, creates
financial-year/document folders, preserves revision files, and atomically
replaces only the latest user-facing PDF. The Challan and Bill application
services still commit database changes before invoking PDF generation. A PDF
failure therefore leaves the saved business record and immutable number
intact; Retry PDF regenerates without another save or number allocation.

`BackupService` coordinates a SQLite `VACUUM INTO` snapshot, SQLite integrity
and foreign-key checks, SHA-256 manifest validation, package round-trip
validation, and atomic publication in the private managed store.
`BackupOperationGate` serializes backup and restore work.
`RestoreService` revalidates the chosen restore point, requires the current
password and an explicit warning confirmation, creates a Before Restore
backup, closes the Drift lifecycle, replaces the database atomically, and
rolls back to the exact original database if final validation fails.

## Local data

On Windows, `path_provider` resolves the roaming application-support directory
from the SpeedyBill executable metadata. Upgrades explicitly discover and
reuse an existing database at the legacy location:

```text
%APPDATA%\com.jaytex\Dreamt Billing\
```

New installations use the SpeedyBill application-support location returned by
`path_provider`. The legacy folder and database filename are intentionally not
renamed in place, so an upgrade cannot strand existing users, profiles,
licences, settings, or transactions.

The application-support folder contains:

- `dreamt_billing.sqlite` - users, licence cache, profile versions, settings,
  redacted audit events, parties, brokers, qualities, Challans, immutable taka
  revisions, Bills, Bill revisions, document sequences, and generated-PDF
  metadata. It also contains managed company-logo, operator-photo, and
  immutable document-logo BLOB assets plus profile revision history.
- `profile_assets\` - legacy path-based imports and managed signature images.
  New company logos and operator photos do not depend on this folder.

By default, user-facing and revision PDFs are stored under the Windows
Documents folder:

```text
Documents\SpeedyBill\
  <financial-year>\
    Challans\
      Challan_<number>.pdf
      Challan_<number>_r<revision>.pdf
    Bills\
      Bill_<number>.pdf
      Bill_<number>_r<revision>.pdf
```

Settings -> PDF Folder can change only this root. Missing folders are created
safely. The latest stable filename is replaced atomically after generation;
revision PDFs and generated-document database metadata are never deleted.
If the legacy `Documents\Dreamt Billing` folder already exists and the new
folder does not, an upgrade continues using the legacy folder.

Sales Register workbooks are written only to the local path selected in the
Windows save dialog. Their paths are not stored in SQLite. Re-exporting queries
the database again and therefore reflects the latest saved Bill edits.

Validated data backups remain managed privately under this legacy internal
location so upgrades continue discovering existing restore points:

```text
%LOCALAPPDATA%\com.jaytex\Dreamt Billing Backup Store\
```

The store has `Daily`, `Before Restore`, and `Temporary` areas. A completed
`.dbbackup` package contains exactly the consistent SQLite snapshot and a
versioned JSON manifest with schema/application versions, creation time, backup
type, database payload size, and SHA-256 checksum. Challan PDFs, Bill PDFs,
PDF revision files, Excel exports, logs, caches, executables, installers,
temporary files, and test data are not included.

The application does not expose the store path, filenames, deletion, sharing,
export, or location controls in the normal UI. Windows per-user storage limits
ordinary cross-account access, but it is not encryption and cannot prevent a
Windows administrator from accessing local files. Normal logout and application
updates do not target this separate store.

The database is local SQLite and is not advertised as encrypted at rest.
Passwords are never stored in plaintext; only the slow password-hash encoding
is stored. Access to the Windows account and application-support folder remains
part of the workstation security boundary. Back up this directory before
repairing or moving a client installation. Startup failures do not
automatically delete or recreate a damaged database.

No business profile, GST data, PAN, bank details, images, Challans, Bills, or
PDFs are uploaded. Remote licensing is limited to the fields in
[`docs/license_api_contract.md`](docs/license_api_contract.md).

## Development setup

Validated toolchain:

- Flutter 3.41.5 stable
- Dart 3.11.3
- Visual Studio 2022 with Desktop development with C++
- Windows 10/11 SDK

Install packages and generate Drift code:

```powershell
flutter pub get
dart run build_runner build
```

Run the Windows debug app:

```powershell
flutter run -d windows
```

The debug-only fake accepts this synthetic activation code:

```text
SPBL-ABCDE-FGHJK-MNPQR-STUVW
```

That identifier is a development fixture, not a release bypass. Constructing
the fake service in release mode throws, and the normal release dependency
selection uses `HttpLicenseService` only with complete valid configuration.

## Application flow

1. Activate the computer.
2. When no local user exists, create the single username and password. The
   password must contain at least 8 characters.
3. Complete the guided business profile.
4. On later starts, validate the licence and log in again.
5. After login and profile completion, open Yearly Transactions for the current
   financial year.
6. Create a Challan only from Party Details. After its atomic save and PDF
   generation, the app opens the Bill Pending handoff.
7. Create or resume the single linked Bill Draft, enter its Bill-specific
   inputs, and finalise it when ready.
8. From Yearly Transactions, select a financial year and use `Export Excel`.
   Only Finalised and Cancelled Bills with the approved 2.5% CGST plus 2.5%
   SGST structure are eligible.
9. In Challan or Bill entry, use Done to validate a preview, then Save to
   persist and generate the latest PDF. Print and Generate/Open Bill remain
   disabled until that save and PDF generation succeed.
10. After a successful login, the app checks for an Automatic backup for the
    current Asia/Kolkata date. If none exists, it creates one in the background.
    `Backup Now` is available from the Home-page status section.
11. Restore Data is available under Settings. It requires the current password,
    restore-point selection, explicit replacement confirmation, a validated
    Before Restore backup, and then an application restart and fresh login.
12. Use the top-right operator avatar to open Profile. Company-logo changes are
    made under Settings -> Business Profile and require the current password.

There is no Remember Me option. Closing the process clears the in-memory
session; inactivity clears it after ten minutes.

## Quality commands

```powershell
dart format .
flutter analyze
flutter test
flutter build windows --release
```

For the production-licence x64 bundle and client installer procedure, see
[`docs/windows_release.md`](docs/windows_release.md).

Tests use in-memory databases and fake repositories/services. They do not call
a real network.

## Database migrations

Schema version 3 adds `qualities`, `financial_year_document_sequences`,
`challans`, `challan_taka_lines`, `challan_revisions`, and
`generated_documents`, plus lookup and uniqueness indexes. The version-2 to
version-3 migration only creates new objects; it does not drop, rename,
truncate, or rewrite Phase 1/2 tables. The Challan table uniquely constrains
financial year plus document number, and allocation occurs inside the same
SQLite transaction as the document save.

Migration tests create representative version-2 users, licence/profile data,
parties, and brokers, upgrade to version 3, then verify that earlier records
remain. The default Quality is inserted only when the Quality table is empty,
so an edited or deactivated record is never overwritten or recreated.

Schema version 4 adds `bills` and `bill_revisions`. The Bill table has a unique
foreign key to its Challan and a separate unique financial-year/document-number
constraint. Rate and every authoritative monetary result use scaled integers;
dates use Drift date columns. The version-3 migration creates only these new
objects and leaves every earlier row and generated-document record untouched.

Phases 5 and 5.1 do not change the schema. Sales Register exports are generated
from a read-only query over `bills`; the PDF root uses the existing
`app_settings` table. There are no Excel, export-job, payment, or balance
tables.

Phase 6 also leaves the schema at version 4. Backup history is derived by
validating package manifests in the private managed backup store, so no backup
metadata table or migration is needed. Backup creation is read-only with
respect to authoritative business rows and creates no document revision or
audit event.

Phase 6.1 is a rendering-only change. It leaves schema version 4, persisted
Challans, Bills, document numbering, calculations, revisions, and generated
document metadata unchanged.

Schema version 5 adds `managed_assets`, `user_profile_revisions`, and a nullable
managed-logo reference on `business_profile_versions`. The v4-to-v5 migration
only creates these structures and adds the nullable column. Existing records
remain in place. A readable legacy path-based company logo is validated and
imported into SQLite; a missing or invalid old file leaves the profile intact
and uses the normal business-name fallback. Existing users receive an initial
operator-profile revision without changing their username or password hash.

Schema version 6 adds only nullable signed-entitlement and trusted-clock fields
to `licence_cache`. The v5-to-v6 migration does not drop, rename, truncate, or
rewrite any business table. A pre-Phase-7 cache remains usable for online
validation but receives no offline allowance until a signed response is saved.

## Backup and restore behaviour

- Automatic timing: after database initialization and successful login, at
  most once per Asia/Kolkata local calendar day. A failure is retried on the
  next application start or by `Backup Now`.
- Consistency: the working WAL database remains usable while SQLite prepares
  the snapshot. No active database file is copied directly.
- Completion: the temporary package is reopened, checksummed, integrity
  checked, and only then atomically renamed to its final managed name. A native
  Windows close guard prevents application termination during the critical
  final rename/database replacement window.
- Retention: pruning begins only after the new package passes final validation.
  The newest 30 valid backups are retained. A pruning failure keeps the new
  backup and becomes a non-blocking warning.
- Restore: only managed and validated restore points with schema version 6 or
  earlier are eligible. Future schema versions are rejected. A failed
  replacement restores and validates the original working database; the
  emergency Before Restore package remains available.
- Security: restore uses the normal local password verifier and does not add a
  bypass. Restored licence cache data still passes through the unchanged
  device-identity and release fail-closed startup checks. No active in-memory
  session is restored.

## Bill calculation convention

- Metres are stored in hundredths and Rate in paise per metre.
- Taxable paise is rounded half-up after exact scaled multiplication.
- Same-state CGST and SGST halves are each rounded half-up to paise; displayed
  total tax is their exact sum. Interstate IGST is rounded once to paise.
- Final payable value is rounded half-up to the nearest whole rupee.
- Signed Round-Off is `Final Amount - Pre-Round Total`.
- Sale Average Rate is display-only and rounded half-up to at most three
  decimal places.

GST percentages and state configuration remain client-configurable. The
application does not claim formal tax or legal certification; final production
configuration and invoice wording should be confirmed by the business's
accountant.

## Challan PDF verification

The test suite generates adaptive reference fixtures in
`output/pdf/adaptive` for 1, 5, 12, 13, 18, 24, 25, 30, 36, 37, 47, and 48
taka lines, plus a long-content fixture with large exact metre values.
`tool/verify_challan_pdf.py` reopens every PDF and checks the one-page A4
structure, two-copy parity, expected adaptive block count, sequential
leading-zero entries, totals, content bounds, and significant text overlap.
Fixtures are rendered at 240 DPI under `output/pdf/adaptive/rendered` for
visual inspection. The 48-line result is also pixel-compared with the approved
pre-Phase-6.1 reference and is unchanged. These files are development
artifacts, not runtime business records.

Phase 4 Bill fixtures are written under `output/pdf/bills`.
`tool/verify_bill_pdf.py` checks page count/size, expected exact values,
same-state versus interstate tax layout, profile branding, and content bounds.
The reference and long-content fixtures are also rendered to PNG for visual QA.

Phase 6.2 logo fixtures are written under `output/pdf/phase62`. They cover a
transparent client logo, business-name fallback, maximum/adaptive Challan
layouts, and normal/long-content Bills. Each file is independently checked as
one A4 page and rendered with Poppler for visual inspection.

## Sales Register workbook verification

The test suite writes a representative workbook to:

```text
output\excel\SpeedyBill_Sales_Register_2026-27.xlsx
```

It contains a Finalised Bill, a Cancelled Bill with retained values, a GSTIN,
decimal metres/rates, a long Party name, and a long Remark.
`tool/verify_sales_register_xlsx.py` independently reopens the file and checks
the exact sheet/columns, cell types, values, freeze pane, autofilter, visibility,
and absence of formulas. The sheet is also rendered to PNG for visual QA.

`excel_community` 1.0.10 is used because it is compatible with the installed
Dart 3.11.3 and the existing PDF/XML dependency line. Newer releases require
an incompatible XML major version. The library provides typed XLSX cells and
styling; the exporter adds the standard OOXML freeze-pane and autofilter
elements and verifies them through round-trip tests.

## Production licence configuration

The deployable Worker, D1 migration, administration CLI, tests, and key tools
live under `license_server/`. No Cloudflare deployment has been performed.
Release builds require these compile-time values:

```text
LICENSE_API_BASE_URL
LICENSE_PRODUCT_ID=speedybill
LICENSE_VERIFY_PUBLIC_KEY
LICENSE_KEY_ID=<approved-production-key-id>
```

The licence namespace was finalized as `speedybill` before the first server,
licence, or activation code was deployed. This does not change the legacy Dart
package name, local database filename, or existing backup/PDF discovery paths.

`LICENSE_VERIFY_PUBLIC_KEY` is a public P-256 JWK or JWK set. Private signing
keys, the activation-code pepper, recovery-code pepper, and administrator token
are Worker secrets and are rejected as Flutter public-key configuration.
Production uses the approved custom HTTPS domain; `workers.dev`, staging,
localhost, debug, and fake endpoints are rejected by release preflight. See the
authoritative
[`docs/production_license_configuration.md`](docs/production_license_configuration.md),
[`docs/license_deployment.md`](docs/license_deployment.md), and
[`docs/license_api_contract.md`](docs/license_api_contract.md).

The Flutter client uses `pointycastle` only for local ES256/P-256 signature
verification on Dart VM/Windows. The signing private key remains exclusively
in the Worker secret store and is never a client dependency or build input.
