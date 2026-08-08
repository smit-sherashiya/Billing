# SpeedyBill Development Specification - v1.0

**Status:** Approved implementation baseline after repository audit and product-decision reconciliation  
**Audit baseline:** commit `2d70ba1821eb2ff0b776bf3aba5fd878ae78b2a6` on `master`  
**Product:** SpeedyBill - Flutter Windows desktop textile billing application  
**Application version at audit:** `0.7.0+1`

## 1. Purpose and authority

This specification defines how SpeedyBill v1.0 is to be developed from the audited repository. It is not a rewrite plan. Existing working business, persistence, security, backup, licensing, PDF, Excel and compatibility behavior must be preserved unless this specification explicitly changes it.

Normative source priority for implementation decisions:

1. This Development Specification v1.0, where it explicitly reconciles an audited implementation gap with an approved product decision.
2. Product Specification v1.0 for business behavior and scope.
3. SpeedyBill Design System v1.2 for presentation and interaction behavior.
4. Current audited implementation for technical invariants and compatibility behavior not contradicted above.

When Codex finds a conflict not covered here, it must stop and report the conflict rather than silently choosing a behavior.

## 2. Supported platform and toolchain

- Primary platform: Windows desktop.
- Audited Flutter: 3.41.5 stable.
- Audited Dart: 3.11.3, package constraint `^3.11.3`.
- State/dependency framework: Riverpod.
- Routing: go_router.
- Database: Drift + SQLite.
- PDF: `pdf` + `printing`.
- Excel: `excel_community`.
- Licensing backend: Cloudflare Worker + D1 with ES256 signed entitlements.
- Product-facing executable and window title remain `SpeedyBill`.
- Legacy internal names, database locations and compatibility fallbacks must not be renamed merely for cosmetic cleanup.

## 3. Repository and architecture rules

The current feature-first architecture is approved and must be evolved, not replaced.

Preserve these rules:

- Features normally separate `domain`, `data`, `application` and `presentation` responsibilities.
- Repository interfaces remain in domain; Drift/network/filesystem implementations remain in data.
- Business saves use transactions, constraints and immutable document identities.
- Monetary and measurement persistence uses scaled integers, never floating-point authoritative values.
- Saved documents use snapshots so later master/profile changes do not silently rewrite history.
- Deactivation and cancellation replace destructive deletion.
- PDF generation occurs after authoritative database persistence.
- File publication remains atomic where practical.
- Failures must preserve business data and expose retry/recovery paths.
- Transactions, History and Sales Register remain projections, not new authoritative tables.
- Release licensing remains fail-closed.
- UI code must use repository/service abstractions rather than direct SQL/network calls.

Do not perform a broad architecture rewrite during the UI redesign.

## 4. Presentation-layer evolution

The redesign may gradually strengthen `shared/presentation` with reusable categories such as layout, forms, actions, data display, feedback and branding. Existing feature forms should retain feature-specific business logic while using shared visual primitives.

The single current theme may be evolved into centralized tokens for color, typography, spacing, radius, motion and breakpoints. Do not move files merely to satisfy a target folder diagram; extract shared primitives when they have real reuse.

Potential hotspots such as `app/providers.dart`, plural screen files, Transactions/History row duplication and Challan/Bill linked-update hooks must be inspected before refactoring. They are not automatic refactor requirements.

## 5. Debug-only UI Preview

A preview environment is required early in the redesign.

Create a separate `lib/main_preview.dart` entry point and keep preview-only implementation under `lib/app/preview/`. It must run with:

`flutter run -d windows -t lib/main_preview.dart`

Preview mode must:

- be unavailable in release mode and fail immediately if started in release;
- never weaken or add bypass flags to production `main.dart`;
- bypass licence activation, login, first-user setup, startup routing, automatic backup, password confirmation and inactivity lock only inside the preview app;
- use fake/in-memory Riverpod overrides and realistic sample data;
- perform no real database writes, licence-server calls, backup/restore operations or production filesystem mutation;
- provide direct previews for shell, Personal Profile, Business Profile, Party Master, Broker Master, Challan, Bill, Transactions, History, Settings and shared components;
- expose normal, hover, focus, disabled, loading, empty, validation-error, PDF-failed and saved-success states.

Production code must not import preview startup code.

## 6. Application shell and navigation

The final primary sidebar contains only these work destinations, in this order:

1. Party Master
2. Yearly Transactions
3. Broker Master
4. History

Settings and My Profile are not normal sidebar destinations.

A compact signed-in user card is anchored at the bottom-left of the sidebar. Activating it opens an upward anchored account popover containing:

- My Profile
- Change Password
- Settings
- About SpeedyBill
- Log out

The global header should emphasize page context, the active/current FY and a compact System Status control. It must not duplicate the account card unnecessarily.

## 7. System Status

System Status is a compact global indicator. Healthy states stay quiet. Opening it may show user-relevant information such as:

- last successful backup;
- licence/online state;
- current backup/PDF-related issue requiring attention.

Provide actions such as Backup Now or Retry only where relevant. Do not expose tokens, checksums, database paths or other implementation details to normal users.

## 8. Startup, authentication and session safety

Preserve the audited startup state machine: licence -> authentication/enrollment -> Business Profile completion -> protected application.

Preserve:

- PBKDF2-HMAC-SHA256 password hashing at the audited strength;
- no default password or recovery backdoor;
- generic invalid-credential errors;
- five-failure lock behavior as currently implemented unless separately approved;
- in-memory session only, no Remember Me;
- ten-minute inactivity lock;
- logout/detach session clearing;
- automatic backup after successful login/enrollment.

UI redesign must not bypass router guards or coordinator state.

## 9. Business Profile and branding

Business Profile edits create new profile versions. Changes to business name, address, GSTIN, PAN, phone, logo or other profile data affect future documents only.

Existing saved Challans/Bills retain their snapshotted business identity and immutable document-logo snapshot even when regenerated later.

Add a Document Header Preview to Business Profile so the user can see the approximate logo/no-logo document header before saving changes.

If a logo exists, use a balanced logo + business identity header. If no logo exists, do not reserve an empty logo box; center/use the full available header width for the business identity.

## 10. User Profile

User Profile remains separate from Business Profile. The login username is not the display/profile name and remains immutable through normal profile editing. Profile photo is an app/user identity image, never a business-document logo.

Profile access moves through the bottom-left user-card popover.

## 11. Party, Broker and Quality masters

### Party

Preserve validation, active/inactive behavior and snapshot semantics. Party Details retains Create Challan for active Parties. Yearly Transactions also gains a `+ New Challan` flow that begins with Party selection.

If a user notices wrong Party details before the first Challan Save, make correction simple: allow them to correct Party Master and refresh the unsaved Challan data without creating a document revision.

After first Save, users may still correct permitted Party/document details through normal document editing. SpeedyBill handles revisions/snapshots internally. A correction may optionally update Party Master for future documents, but master edits must never silently rewrite an already-saved document.

### Broker

Preserve manual Broker selection and Direct/No Broker. Broker snapshots continue flowing into documents.

### Quality

For v1.0, keep current behavior: when exactly one active Quality exists, auto-select it; otherwise the user selects one. Do not add a persisted default-Quality setting in v1.0.

## 12. Financial year and numbering

Use Indian financial years. Current FY is determined automatically from the relevant document/current date behavior already used by the application.

Challan numbering starts at 1 for each FY and is allocated transactionally. Bill number/FY is the linked Challan number/FY. Document number and FY identity are immutable after allocation.

Yearly Transactions defaults to the current FY but allows viewing any available prior FY. Selecting an old FY is a view/export filter only; it must not mutate the application's current FY or numbering sequence.

No manual financial-year closing workflow is required for v1.0.

## 13. Challan workflow

A Challan is created for a Party and supports 1-48 Taka rows. Preserve leading zeros, duplicate prevention within the Challan, exact metre storage and efficient keyboard entry.

The UI should remain simple for the operator. Saved Challans remain editable; the user does not need to understand snapshots or revisions.

Immutable after first save:

- financial year identity;
- Challan/document number.

Other permitted business fields may be edited. Each post-save Save creates a new revision while preserving old versions.

### 13.1 Challan Declaration and Remark

These are separate concepts.

**Challan Declaration**
- Default text for every new Challan: `NO DYEING GUARANTEE`.
- Always printed.
- Editable for an individual Challan.
- The per-Challan value is snapshotted.
- Provide a business-level default setting so changing the default affects new Challans only.

**Challan Remark**
- Optional.
- Starts empty on every new Challan.
- Never carries forward from the previous Challan.
- The PDF reserves a blank writable remark area even when no remark is entered; do not print `-` as the empty value.

### 13.2 Shipping

Do not add a per-Challan shipping-override workflow in v1.0. Party shipping data may continue to be snapshotted and used by the Bill. If no separate Party shipping address exists, Bill shipping uses billing details.

### 13.3 Save and action semantics

- Edit: enter edit mode.
- Done: validate enough to exit editing, but do not persist and do not generate PDF.
- Save: validate, persist authoritative data/revision, then generate/store the PDF for that exact revision.
- Print: enabled only when a valid PDF for the current revision exists.
- Generate Bill: enabled only after the Challan's current Save/PDF succeeds.
- Once a Bill exists, Generate Bill becomes Open Bill.

Use the approved floating/contextual Edit/Done pattern rather than keeping it as an ordinary action-bar peer.

## 14. Bill workflow

Exactly one Bill belongs to one Challan. The Bill shares the Challan FY and document number, which remain immutable.

Shared transaction fields include Party/document snapshot data, Broker, Quality, Taka/metre totals and relevant company snapshot data. Bill-owned fields include Bill Date, Supply Date, Due Days/Due Date, Rate, calculations and Bill Remark.

When shared data is edited, SpeedyBill should synchronize the linked non-cancelled Bill automatically rather than making the user repeat the same edit. Bill-only fields remain independent.

### 14.1 Bill Remark

Bill Remark is optional, starts empty when the Bill is first generated, and is independent from Challan Remark. Do not copy Challan Remark into a newly generated Bill.

### 14.2 GST policy

SpeedyBill v1.0 does not support IGST in the product workflow.

The supported tax model is 5% GST split as:

- CGST 2.5%
- SGST 2.5%

IGST must not appear as a selectable/displayed Bill option, PDF tax row, Settings option or Sales Register workflow. Product validation must prevent creation/finalisation of unsupported interstate/IGST Bills. Do not delete dormant calculation code merely for cleanup unless Codex verifies that removal is migration/test safe.

Preserve exact scaled-integer calculations and whole-rupee final rounding.

## 15. Cancellation

Cancellation never deletes data or reuses document numbers.

If a Challan exists without a Bill, it may be cancelled alone.

If a linked Bill exists, cancelling the transaction cancels both the Bill and Challan together. The pair remains visible as Cancelled in Transactions and History, with revisions/audit information preserved.

Cancellation is a secondary consequential action under `More ...`, not beside everyday Save/Print actions. Confirmation must clearly state the affected linked documents and request a short cancellation reason. For the redesigned v1.0 flow, treat the reason as required by the UI.

Cancelled transactions cannot be edited into active documents or generate a replacement Bill from the same cancelled pair.

Implementation must change the audited behavior where Bill cancellation currently leaves the Challan in `billed`.

## 16. Revisions and historical views

Every saved edit after initial persistence creates a new revision. Old snapshots are immutable.

Revision History must distinguish:

- CURRENT
- OLD VERSION

Users can open an old version read-only and inspect the data that existed at that revision. Old versions must display a clear historical/read-only warning.

Do not add Restore Old Version for Challan/Bill in v1.0. To correct the current document, the user edits the current version and saves a new revision.

Historical snapshots must never be printed or treated as the current document unless a future explicit feature is approved.

## 17. Revision-aware PDF safety - mandatory correctness fix

A generated PDF belongs to a specific document revision.

`getCurrentPdf()` or its replacement must require that the resolved PDF record corresponds to the document's current revision. An older PDF must never be silently treated as current after a newer revision has been saved.

If database Save succeeds but current-revision PDF generation fails:

- preserve the saved business data;
- show PDF Failed / Retry PDF;
- disable Print for that revision;
- disable Generate Bill where the Challan requires a current PDF;
- reopening Details must still recognize that the current revision has no valid PDF;
- old PDFs may remain stored for history/audit but are not current-print candidates.

Add regression tests specifically for reopening Details after failed PDF regeneration for both Challan and Bill.

## 18. Draft recovery

Implement automatic local recovery for unfinished Challan entry/editing. It is a temporary recovery mechanism, not an official document and not a separate business status.

Requirements:

- quiet background persistence of the working draft;
- no official Challan number consumed by draft recovery;
- after an unexpected close/crash, offer Continue Draft or Discard Draft;
- clear the temporary recovery draft after successful official Save or explicit discard;
- no extra Save Draft button is required.

Preview mode must use a fake recovery store, not the production one.

## 19. Yearly Transactions

Yearly Transactions is one of the four primary sidebar destinations.

Default view: current FY. Provide an FY selector for older years.

One row represents one logical Challan/Bill pair. Revisions do not become separate normal rows.

Provide, at minimum:

- search by Party/document number;
- status filter;
- FY selector;
- `+ New Challan`;
- clear Bill Pending, Draft/Finalised and Cancelled states as appropriate.

`+ New Challan` starts with Party selection. Party Details may also create a Challan.

Opening a row shows Transaction Details with both document sides and relevant dates/status/amount/current-PDF actions.

## 20. History

History remains the cross-year/audit-oriented destination. It may search/filter across FY/status and expose document/revision actions.

Do not duplicate revision rows into the ordinary transaction list. Revision History is opened from the logical document/transaction context.

Large-dataset N+1 query risk identified by the audit should be measured before optimization; do not prematurely replace repository boundaries.

## 21. Challan PDF

Use the approved SpeedyBill visual reference while preserving the client's real workflow.

Required behavior:

- A4, one page;
- two identical Challan copies;
- adaptive 1-4 Taka blocks, up to 12 rows per block and 48 total;
- business identity/header;
- Party details;
- Challan No./Date;
- Quality and Broker;
- Taka/metre rows and totals;
- always-printed Challan Declaration;
- optional Remark with blank writing area when empty;
- signature areas.

Do not hard-code the old sample's visual style. `NO DYEING GUARANTEE` is a default editable declaration, not the Remark.

No-logo layout uses the full centered business identity rather than reserving an empty logo box.

## 22. Bill PDF

Use the approved Tax Invoice visual reference.

Required hierarchy:

- business identity and TAX INVOICE;
- Billed To and Shipped To blocks;
- Bill/Challan/date/broker metadata;
- goods summary;
- taxable amount;
- CGST 2.5%;
- SGST 2.5%;
- pre-round total;
- round-off;
- final whole-rupee Bill Amount;
- amount in words;
- optional Bill Remark;
- bank details/terms/signature.

No IGST row is shown.

Billed To and Shipped To remain separate invoice blocks. For v1.0, they come from Party snapshots; if no separate shipping details exist, Shipped To uses billing details. No Challan shipping-override UI is added.

## 23. Sales Register Excel

Sales Register belongs to Yearly Transactions and exports the currently selected FY.

The database is the source of truth. Every export rebuilds the complete eligible Sales Register for the selected FY at that moment; it is not an incremental 'since last export' file.

The user may export as often as desired (for example every 10 days or monthly).

Use Save As so the user may choose Desktop, Documents, CA folder, removable media or another location. After success, show actions such as Open File and Open Folder. Do not build an in-app spreadsheet viewer for v1.0.

Suggested filename includes FY and export date, for example:

`SpeedyBill_Sales_Register_2026-27_2026-08-08.xlsx`

If the user intentionally selects an existing path, preserve explicit overwrite confirmation and atomic replacement behavior.

Canonical v1.0 columns:

1. Sr. No.
2. Bill No.
3. Bill Date
4. Party Name
5. Party GSTIN
6. Total Taka
7. Total Metres
8. Rate
9. Taxable Amount
10. CGST Amount
11. SGST Amount
12. Bill Amount
13. Status
14. Remark

Do not repeat Unit as a separate column in the canonical v1.0 export. GST percentages are fixed by product policy and should be shown once in workbook context/header rather than repeated as row columns.

Include Finalised and Cancelled Bills; exclude Drafts. Cancelled values remain unchanged and are identified by Status. The Excel Remark is an internal Sales Register remark and is distinct from Challan Remark and Bill Remark.

Export validation must continue to block unsupported tax data, including IGST and non-5% GST.

## 24. Backup and restore

Preserve the audited `.dbbackup` architecture, checksum/integrity validation, automatic once-per-Asia/Kolkata-day backup, manual Backup Now, managed retention, Before Restore safety backup, atomic database replacement and restart requirement.

Do not expose or let normal users change the managed backup location.

PDFs and Excel exports remain outside database backups. Managed database-backed logos/photos remain included through SQLite; signature-path handling is a known compatibility limitation and must not be silently worsened during UI work.

## 25. Licensing

Preserve current security and privacy behavior:

- one active device per licence;
- hashed Windows MachineGuid-derived device identity;
- ES256 signed entitlements;
- startup validation;
- seven-day server-issued offline grace only for eligible network failure;
- clock rollback protection;
- suspend/reactivate/revoke/transfer support;
- release configuration fails closed;
- no business data sent to the licence server.

Never put signing private keys, admin tokens or activation-code pepper into Flutter source or documentation artifacts.

Production deployment remains a separate operational step; repository audit did not verify a live production deployment.

## 26. Error handling and user feedback

Use consistent feedback primitives:

- inline validation for field errors;
- snackbar for successful non-blocking feedback;
- confirmation dialogs for consequential decisions;
- tooltip for icon explanation;
- explicit empty/loading/error states;
- Retry PDF for post-save PDF failure;
- Unsaved Changes guard for navigation.

A successful Save should provide consistent success feedback. Technical details should be logged/reported appropriately but not dumped into normal user-facing messages.

## 27. Keyboard and desktop interaction

Preserve existing Ctrl+S, Ctrl+P and Ctrl+E document shortcuts where applicable.

The redesigned Taka entry may introduce a shared editable-grid abstraction, but it must preserve:

- 1-48 rows;
- leading-zero Taka values;
- duplicate normalization rules;
- exact metres;
- Enter flow from Taka to metres and onward;
- predictable Tab/focus behavior.

Arrow navigation may be added if it does not regress existing entry speed or validation.

## 28. Required database/model changes

Codex must determine the smallest safe migrations needed. Expected new persisted concepts include at least:

- Challan Declaration snapshot/default if not representable safely with existing fields;
- automatic unfinished-Challan recovery storage, if persistence is implemented in SQLite rather than a safe local recovery file/store;
- any revision-aware PDF metadata/query correction needed to enforce current-revision readiness.

Do not add a database migration merely for UI state. Prefer existing snapshot/revision fields when they can represent the approved behavior without ambiguity.

Any schema change increments Drift schema version and includes forward migration tests from all supported prior versions.

## 29. Testing requirements

Before release, add or update tests for:

- Bill cancellation cancels linked Challan and preserves both records/numbers/history;
- Challan-only cancellation;
- no-IGST validation/UI/product path;
- CGST/SGST 2.5% + 2.5% calculations and whole-rupee final amount;
- initial Bill Remark is empty and independent from Challan Remark;
- Challan Declaration default/edit/snapshot behavior;
- empty Challan Remark renders blank writing area, not `-`;
- revision-aware PDF lookup after failed regeneration and app/screen reopen;
- Print/Generate Bill disabled when current revision lacks a valid PDF;
- old revision read-only viewing and CURRENT/OLD labeling;
- draft recovery Continue/Discard and no number consumption;
- FY selector does not mutate current FY/numbering;
- old-FY Transactions display;
- Transactions search/status filters and `+ New Challan` flow;
- repeated full-FY Excel exports and dated suggested filename;
- canonical 14-column Sales Register;
- preview mode fails in release and never invokes production licence/backup/database writes;
- no-logo centered PDF header;
- Business Profile Document Header Preview;
- bottom-left account popover navigation;
- existing backup/restore/licensing/authentication/migration regression suite.

Also perform packaged-Windows manual checks for printing, file selectors, close guard/restart and real filesystem behavior because automated coverage is limited there.

## 30. Implementation sequence

Implement in controlled stages:

### Stage A - correctness before visual movement
1. Add regression test reproducing stale-PDF reopening bug.
2. Make PDF readiness revision-aware for Challan and Bill.
3. Implement linked Bill+Challan cancellation rule and tests.
4. Enforce no-IGST v1.0 product validation.
5. Correct initial Bill Remark behavior.

### Stage B - development foundation
6. Implement debug-only Preview Mode.
7. Centralize approved design tokens without rewriting feature architecture.
8. Build/refine shared PageHeader, SectionCard, buttons, inputs, feedback, record-table and contextual Edit/Done primitives as actual reuse demands.

### Stage C - shell and low-risk screens
9. Redesign persistent shell/header/sidebar and bottom-left account popover.
10. Add System Status.
11. Redesign Business Profile + Document Header Preview.
12. Redesign User Profile, Party Master, Broker Master and Quality Master.

### Stage D - core workflow
13. Redesign Challan editor/details, declaration/remark behavior and Taka grid.
14. Implement automatic Challan draft recovery.
15. Redesign Bill editor/details with no-IGST presentation.
16. Add approved cancellation More-menu flow.

### Stage E - records and outputs
17. Redesign Yearly Transactions, old-FY selector, search/status filters and `+ New Challan`.
18. Expand Transaction Details.
19. Implement Revision History CURRENT/OLD read-only views.
20. Redesign History.
21. Refine Challan/Bill PDFs to approved visual references.
22. Update Sales Register to canonical v1.0 behavior and dated export filename.

### Stage F - regression and release readiness
23. Full Dart/Flutter test suite.
24. Worker/licensing tests.
25. PDF fixture review.
26. Excel fixture review.
27. Windows packaged-app manual tests.
28. Backup/restore destructive-path verification on test data.
29. Release configuration/deployment verification separately from UI work.

## 31. Prohibited shortcuts

Codex must not:

- rewrite the architecture wholesale for the redesign;
- bypass `ChallanApplicationService`/`BillApplicationService` from new UI code;
- allocate document numbers in UI code;
- use floating-point authoritative money/metre persistence;
- make master edits silently rewrite saved documents;
- print an older revision PDF as current;
- expose IGST in v1.0 product UI;
- delete cancelled documents;
- reuse cancelled document numbers;
- make old revisions editable;
- use production repositories/services in Preview Mode;
- weaken production login/licensing to speed up UI work;
- rename legacy database/app-data compatibility paths merely for branding cleanup;
- silence failing tests just because approved UI placement changed.

## 32. v1.0 acceptance criteria

SpeedyBill v1.0 is ready when:

- the four-destination shell and bottom-left account model are implemented consistently;
- the UI can be developed/reviewed through safe debug Preview Mode;
- current-revision PDF safety is enforced everywhere;
- linked Bill cancellation cancels the Challan too;
- IGST cannot be created through the v1.0 workflow;
- Challan Declaration and optional Remarks behave exactly as specified;
- saved documents remain simply editable while immutable number/FY identity and revision history are preserved;
- old revisions are viewable read-only;
- unfinished Challan work can be recovered without consuming a number;
- current and old FY transactions can be viewed without changing numbering state;
- Excel can be exported repeatedly as a complete selected-FY snapshot with the canonical 14 columns;
- Challan and Bill PDFs match the approved information hierarchy and no-logo behavior;
- existing backup, restore, authentication, licensing, snapshots, calculations and legacy-data compatibility continue to pass regression tests;
- no known correctness defect is hidden by the visual redesign.

## 33. Known deferred items

Not required for v1.0 unless separately approved:

- persisted Default Quality designation;
- per-Challan shipping-address override;
- restoring an old Challan/Bill revision as current;
- in-app Excel viewer;
- advanced Transactions date filtering/pagination;
- broad provider/router/domain architecture rewrite;
- stock, purchase, ledger, expenses, users or other future modules.

---

**Implementation handoff rule:** Codex should work from small, reviewable stages and report any newly discovered product conflict before modifying behavior. The repository audit was read-only; this specification is the approved bridge between that audited codebase and the v1.0 product/design decisions.
