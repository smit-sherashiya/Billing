SpeedyBill
Product Specification v1.0
Frozen product scope and business rules for the Windows desktop billing application


# 1. Product Purpose and Scope
SpeedyBill is a local-first Windows desktop billing application designed for fast textile billing. The authoritative business data remains on the client PC. The primary outputs are Challan PDFs, Bill/Tax Invoice PDFs, and a yearly Sales Register Excel workbook.
- Windows desktop application; current target client uses Windows 10.
- Business data is local-only. Cloud services are used only for licence activation/validation.
- One local user in v1.0; no multi-user roles or permissions.
- Core workflow: Party -> Challan -> Bill -> Transactions/History -> yearly Sales Register.
- v1.0 intentionally excludes a dedicated bad-goods/returns/replacement workflow.
# 2. Product Identity Model
- SpeedyBill identity: the software/product brand.
- Business Profile identity: the company issuing Challans and Bills.
- User Profile identity: the person operating SpeedyBill.
- These identities must remain visually and logically separate. User profile photos never appear on business documents.
# 3. Main Navigation and Desktop UX
- Primary navigation order: Party Master, Yearly Transactions, Broker Master, History.
- Yearly Transactions is the default daily working screen after login.
- The top application header stays thin and focused: compact business identity, current Financial Year, logged-in user, and combined System Status.
- Global search, notification bell, and duplicated quick actions are excluded from the v1.0 global header.
- Inter is the application UI font. Dense financial tables should use tabular figures where supported.
- Primary page actions belong in the page header, e.g. '+ New Challan' on Transactions and '+ Add Party' on Party Master.
- Floating controls are reserved for contextual Edit/Done mode, not for every action.
# 4. Interaction Rules
- Keyboard shortcuts: Ctrl+S Save, Ctrl+P Print, Ctrl+E Edit/Done; Esc closes temporary UI where appropriate.
- Animations should be subtle and fast (roughly 120-150 ms for small transitions).
- Single-click selects a table row; double-click opens details. Do not overload double-click to create a new business document.
- With a Party selected, a contextual Create Challan action and keyboard path may be provided.
# 5. Financial Year and Numbering
- Indian financial year is April-March.
- Challan numbering starts at 1 independently for every financial year.
- Bill and linked Challan share the same financial year and document number.
- Numbers are immutable, never manually editable, never deleted, and never reused.
- A Bill may be generated later for an older Bill-Pending Challan even after newer documents exist.
- Before first Save, document date determines the FY and the number is allocated safely on successful save.
- After first Save, the document FY is fixed. Date edits that cross into another FY are blocked.
- On 1 April, the current FY changes automatically; no manual 'Start New FY' action is required.
- Allowed backdated entries use the next available number in the FY determined by their document date and do not alter another FY's sequence.
# 6. Party Master
- Party Master supports add, edit, view, search, active/inactive status, and duplicate warnings.
- Core party identity used on documents includes Party Name, GSTIN, PAN, billing address, shipping address, State and State Code.
- Address entry should be structured (address lines, city/town/district as appropriate, state, state code, PIN). Country is not required in the normal India-only form.
- Shipping may differ from billing. A Challan initially loads the Party's saved shipping address; the user may change it for that Challan without changing Party Master.
- Invalid mandatory GSTIN/PAN formats block saving the Party.
- Inactive Parties remain available to History/old documents but are hidden from normal New Challan selection until reactivated.
## 6.1 Snapshot Rule
Editing Party Master affects future documents only. Existing Challans/Bills retain the Party snapshot that was stored with them. If an existing document itself is wrong, the user explicitly edits that document, creating a revision.
## 6.2 Fixing Party Details During New Challan
- Before first Challan Save: correcting Party Master may refresh the current unsaved Challan.
- After Challan Save: Party Master changes do not alter the saved Challan; the document must be explicitly edited if it also needs correction.
# 7. Broker Master
- Broker fields in v1.0: Name and mandatory Mobile Number.
- Only Broker Name is printed on Challan/Bill.
- Broker is selected on the Challan and automatically flows into the linked Bill.
- Direct / No Broker is supported.
- Inactive brokers are not offered for new documents; historical document snapshots remain intact.
# 8. Quality Master and HSN
- Quality Master is editable and supports exactly one default active Quality.
- New Challans automatically use the default Quality so the operator normally does not need to choose it.
- The user may change Quality when required.
- HSN information associated with the transaction is carried into the Bill as required.
- The default Quality cannot be deactivated until another active Quality becomes default.
- Master changes affect new documents only; old document snapshots remain unchanged.
# 9. Challan Workflow
A Challan can be started through two entry paths that converge on the same editor:
- Transactions -> + New Challan -> select Party.
- Party Master -> open/select Party -> Create Challan, with Party preselected.
## 9.1 New Challan Defaults
- Party snapshot is loaded after Party selection.
- Default Quality is automatically filled.
- Broker is selected by the user.
- Shipping destination is automatically loaded from Party data; the user can change it for this Challan.
- Remarks are optional digitally but always have a visible/printable area.
## 9.2 Taka Entry
- 1 to 48 Taka rows per Challan.
- Each row contains Taka No. and Metres.
- Leading zeros in Taka numbers are preserved.
- Duplicate Taka numbers are blocked only within the same Challan. The same Taka number may appear in another Challan.
- Keyboard flow should optimize repetitive entry: Taka No. -> Enter/Tab -> Metres -> Enter -> next row.
- Total Taka and Total Metres update automatically.
## 9.3 Edit, Done, Save, Print
- If edits create unsaved changes, the UI must not allow the user to unknowingly print an older PDF while viewing newer data.
- Successful Save shows non-blocking confirmation such as a snackbar.
- If PDF generation fails after database persistence, keep the business data saved, show PDF Pending/Failed, disable dependent actions, and provide Retry PDF.
## 9.4 Draft Recovery
- Unfinished Challan/edit state is periodically preserved locally for crash/power-loss recovery.
- On next login after abnormal termination, offer Resume or Discard.
- Recovery data is not an official document: it does not appear in Transactions, create a PDF, enter Excel, create a Bill, or count as a revision.
- A recovery draft should not permanently consume a Challan number before official Save succeeds.
# 10. Bill Workflow
- Exactly one Bill may exist per Challan.
- Generate Bill creates/opens a Draft Bill using the Challan's FY and document number.
- Shared transaction data is inherited from the latest Challan revision: Party snapshot, addresses, Quality/HSN, Broker, Taka/metres and linked identity fields.
- Bill-owned fields include Rate, Bill Date, Supply Date, Due Days and Bill Remark.
- Bill Date defaults to today and may differ from Challan Date.
- Supply Date remains separately editable.
- Due Date is derived automatically from Bill Date + Due Days.
- If the Bill already exists, the Challan action is Open Bill rather than creating another Bill.
## 10.1 Bill Calculation
- Taxable amount is calculated from Total Metres x Rate using exact decimal arithmetic.
- GST setting is one total GST percentage; for the current 5% case it is split equally as CGST 2.5% and SGST 2.5%.
- No IGST is used in v1.0.
- Taxable Amount, CGST Amount and SGST Amount retain decimal precision for display/export as specified.
- Final Bill Amount is rounded to the nearest whole rupee: e.g. 6208.47 -> 6208; 6208.56 -> 6209.
- The Bill shows only the final whole-rupee Bill Amount; a separate Round Off line is not printed.
# 11. Shared vs Bill-Owned Editing
- Shared transaction fields are corrected from the Challan and flow forward to the linked Bill.
- Party cannot be independently changed from the Bill in a way that makes Challan and Bill inconsistent.
- If a shared Challan field changes after a Bill exists, warn the user that the linked Bill will also be updated/recalculated.
- Taka/metres changes after Bill creation recalculate taxable amount, GST and final Bill Amount using the Bill's existing Rate.
- Bill-owned changes (Rate, Bill Date, Supply Date, Due Days, Bill Remark) create a Bill revision only and never flow backward into the Challan.
# 12. Revisions and History
- Document numbers never change during correction.
- A meaningful edit to a saved document creates a new immutable revision.
- Transactions shows only the latest/current logical version.
- History provides all-year access and revision history.
- Revision History shows current revision first and clearly labels old versions as OLD VERSION.
- Opening an old revision must clearly state that a newer version exists and provide an Open Current Version action.
- Where practical, revision history should summarize changed fields (old -> new).
- Challan and Bill maintain their own revision histories.
- Normal Print prints the current version. Historical printing, if allowed, must be clearly marked as historical/old.
# 13. Document Status and Cancellation
- Bill lifecycle terminology for v1.0: Draft -> Saved -> Cancelled.
- Draft exists before successful Bill Save/PDF generation and is excluded from the yearly Sales Register.
- Saved means the current data/PDF is stored and printable; Saved Bills remain editable through the revision system.
- Cancellation is for a transaction that should no longer count (e.g. duplicate or created by mistake), not for ordinary data corrections.
- Bad goods/replacement is not treated as cancellation in v1.0.
- Cancel is a secondary action under More, not a prominent daily action.
- Cancellation requires confirmation and a reason.
- A Challan with no Bill may be cancelled alone.
- If a Bill exists, cancellation applies to the linked Challan + Bill transaction together.
- Cancelled numbers remain permanently occupied and visible; they are never deleted or reused.
- Cancelled historical PDFs opened/printed for reference must be clearly marked CANCELLED.
# 14. Transactions
- Transactions is the main daily working screen and defaults to the current FY.
- One logical row represents the current Challan/Bill transaction.
- Bill-Pending Challans remain visible and can be billed later.
- Only the latest/current document version is shown.
- Cancelled transactions remain visible with a clear Cancelled status so numbering remains understandable.
- Previous financial years are accessible through an FY filter rather than cluttering the default current-year view.
# 15. History
- History covers all financial years and supports search/filtering.
- History is for understanding what happened; it should not duplicate every revision as separate top-level transaction rows.
- Opening a transaction/document provides its Revision History and linked Challan/Bill actions.
# 16. Remarks and Notes
- Challan and Bill PDFs always print the Remarks label/area even when the digital remark is empty, leaving physical space for handwritten notes.
- Handwritten notes on paper are not digital revisions.
- Editing Sales Register Remark does not change Challan/Bill data, PDFs or document revision history.
# 17. PDF Rules
- Challan PDF: A4 single page containing two identical copies.
- Challan Taka layout adapts to the saved row count while supporting up to 48 rows.
- Bill PDF: A4 full-page Tax Invoice.
- Business document PDFs do not show SpeedyBill product branding.
- Documents use the business identity/logo snapshot stored for that document.
- Regenerating an old/current document must not silently read today's Business Profile and change historical identity.
- PDF design should remain professional and print-friendly, including monochrome compatibility.
## 17.1 Logo / No-Logo Header
- If a business logo exists: use a compact logo + business identity header.
- If no logo exists: do not show an empty logo box or SpeedyBill logo; switch to a centered business-name identity layout.
- Business Name becomes the primary visual identity in no-logo mode, with address/GSTIN/PAN beneath it.
- Challan uses a compact version of the same principle because two copies share one A4 page.
- Business Profile includes a Document Header Preview showing the actual logo/no-logo behavior.
# 18. Business Profile
- Recommended mandatory fields: Business Name, address, State, State Code, GSTIN, PAN and Mobile.
- Email is optional. Business Logo is optional.
- Business Profile changes affect new documents only; old Challans/Bills keep their stored business snapshot.
- Changing/removing the current logo never changes the logo snapshot of previously saved documents.
- Sensitive business identity changes should require current-password confirmation.
- Document Header Preview should reveal logo sizing, long-name wrapping and address layout before real document creation.
# 19. Login and User Profile
- First run after licence activation creates the first local user; there is no default password.
- Username is for login and is read-only after setup in v1.0.
- No Remember Me; fresh app launch requires login.
- Five failed login attempts trigger the configured lock behavior.
- Inactivity lock occurs after 10 minutes.
- Inactivity lock overlays the session and, after successful password entry, returns the user to the same work state where safely possible.
- My Profile contains display name, mobile, email and optional profile photo; it is separate from login identity and Business Profile.
- Changing password requires the current password.
# 20. Backup and Restore
- Automatic backup runs after successful login/database initialization at most once per Asia/Kolkata calendar day.
- Backup Now performs the same validated backup process without asking for a folder each time.
- Backups contain authoritative business database data only; generated PDFs, Excel exports, logs, caches and temporary files are excluded.
- UI shows backup health/last successful backup through Settings and System Status.
- Backup failure does not block billing; previous valid backups remain untouched and Retry is available.
- Restore validates the backup before replacing live data, requires current password and explicit replacement confirmation, and creates a safety backup first.
- Restore failure must not leave a half-restored database; recover to the pre-restore state where possible.
- Successful restore returns to a safe startup/login state.
## 20.1 v1.0 Retention Defaults
- Keep up to 30 daily automatic backups.
- Keep up to 12 monthly recovery points.
- Manual backups and restore-safety backups are retained separately from normal daily cleanup.
- Never delete the only valid recovery point.
# 21. Sales Register Excel
The yearly Sales Register exports only the current/latest logical version of eligible Bills. Draft Bills and old revisions are excluded. Saved and Cancelled Bills are included; cancelled rows retain their values and are explicitly marked Cancelled.
- GST percentages are not repeated on every row. Show the GST rate once in the sheet header, e.g. GST 5% (CGST 2.5% + SGST 2.5%).
- There is no separate Unit column because Total Metres already identifies the quantity unit used by this product.
- Bill Amount is exported as the final whole-rupee amount; taxable/CGST/SGST amounts retain two-decimal numeric formatting.
- Status is authoritative; styling may additionally distinguish Cancelled rows.
- Sales Register Remark is independent of Challan Remark and Bill Remark.
- Excel export failure never changes Bills or Transactions; the user can retry.
# 22. Licensing
- Lifetime licence, one active device at a time.
- Online activation/validation binds the licence to a hashed device identity; business data is never uploaded for licensing.
- Seven-day offline grace is allowed when the server is unreachable after prior valid online verification.
- Temporary internet loss should not interrupt normal work; System Status may show remaining offline grace.
- When internet returns, validation resumes and the warning clears.
- Explicit Suspended/Revoked licence states do not receive another offline grace period.
- Licence transfer supports moving to a replacement PC; business data migration is handled separately through backup/restore.
- Release builds fail closed if required production licence configuration is absent.
- Production Worker/domain, D1, signing-key handling and release public verification configuration must be finalized and tested before client release.
# 23. Failure-Safety Principles
- Database/business data is the source of truth; PDF and Excel are outputs.
- PDF failure must not lose successfully persisted business data.
- Excel export failure must not alter business data.
- Backup failure must not corrupt or replace the live database.
- Restore must validate first and use a safety backup.
- Internet/licence-server problems must never silently delete or alter local business records.
- Unsaved work is protected by normal navigation guards plus local crash-recovery drafts.
# 24. v1.0 Scope Freeze
The above rules define the frozen SpeedyBill v1.0 product behavior. New ideas discovered during implementation should not silently expand v1.0. Implementation details may be refined in the Development Specification, but changes that alter business behavior must be reviewed against this Product Specification.
- Future ideas should be recorded under a v1.x/Future section rather than inserted into v1.0 without review.
- The Design System defines presentation and interaction consistency.
- The Development Specification must describe the real codebase/architecture and implementation contracts.
- Where the three documents conflict, the conflict must be resolved explicitly before implementation.
# 25. Next Documentation Step
After this Product Specification is reviewed and approved, inspect the actual Flutter codebase and create the Development Specification. That document should map these product rules to the existing Riverpod, go_router, Drift/SQLite, PDF, Excel, backup, licensing and Windows implementation rather than inventing a parallel architecture.

# Appendix A — Canonical Interaction Semantics

| Need | UI mechanism |
|---|---|
| Normal action | Visible button/action |
| Successful non-blocking feedback | Snackbar |
| Input error | Inline validation |
| Consequential decision | Confirmation dialog |
| Icon explanation | Tooltip |
| Saved-record editing | Floating pencil (Edit) → check (Done) |
| Unsaved navigation | Unsaved Changes dialog |

# Appendix B — Canonical Document Actions

| Action | Meaning |
|---|---|
| Edit | Enter edit mode |
| Done | Exit edit mode; does not save or generate PDF |
| Save | Validate, persist current document/revision, generate and store current PDF |
| Print | Enabled only after the current PDF exists successfully |
| Generate Bill | Enabled after Challan Save/PDF succeeds; becomes Open Bill after Bill exists |

# Appendix C — Sales Register v1.0 Columns

| # | Column |
|---:|---|
| 1 | Sr. No. |
| 2 | Bill No. |
| 3 | Bill Date |
| 4 | Party Name |
| 5 | Party GSTIN |
| 6 | Total Taka |
| 7 | Total Metres |
| 8 | Unit |
| 9 | Rate |
| 10 | Taxable Amount |
| 11 | CGST Amount |
| 12 | SGST Amount |
| 13 | Bill Amount |
| 14 | Remark |

The worksheet shows `GST: CGST 2.5% + SGST 2.5%` once above the
column header. GST percentage columns are not repeated in transaction rows.
