---
name: speedybill-design-system
description: >
  Apply SpeedyBill's finalized desktop UI/UX design system when creating, editing,
  reviewing, or refactoring Flutter presentation code. Use for app shell, navigation,
  forms, tables, editable grids, dialogs, document actions, keyboard behavior, motion,
  and PDF visual consistency. This skill governs how SpeedyBill looks and behaves,
  not business rules or implementation architecture.
---

# SpeedyBill Design System — v1.2

## Role of this skill

This skill is the UI/UX source of truth for SpeedyBill, a Flutter Windows desktop
billing application for textile businesses.

Use it whenever work affects:
- Flutter screens or widgets
- app shell, sidebar, page headers, forms, tables, grids, dialogs, or action bars
- keyboard navigation and focus behavior
- UI spacing, typography, colors, density, or motion
- Challan/Bill presentation
- PDF/print visual consistency

This skill is one part of a three-document system:

1. **Product Specification** — what features exist and the business rules they obey.
2. **Design System** — this skill; how the product looks and behaves.
3. **Development Specification** — how code is structured and implemented.

Never use this skill to override a confirmed Product Specification business rule.
When implementation details conflict with this skill, consult the Development
Specification rather than inventing a new architecture.

## v1.2 navigation and preview decisions

### Final sidebar structure

The persistent sidebar contains only the four core work destinations, in this order:
1. Party Master
2. Yearly Transactions
3. Broker Master
4. History

Do not place Settings or My Profile as normal sidebar navigation items.

Anchor a compact signed-in user card at the bottom-left of the sidebar. It shows the
user profile photo when available, otherwise initials, plus the user's display name.
Clicking the user card opens an upward anchored account popover containing:
- My Profile
- Change Password
- Settings
- About SpeedyBill
- Log out

The account popover closes on outside click or Escape. Keep its motion subtle (roughly
120–150 ms). Settings remains the route through which secondary configuration such as
Quality Master is accessed.

The global page header should therefore focus on page/work context, current FY and
compact System Status rather than duplicating the user profile control.

### Debug-only UI preview contract

SpeedyBill should have a separate developer preview entry point for UI redesign work:
`lib/main_preview.dart`, with preview-only support code under `lib/app/preview/`.

Production `lib/main.dart` must not depend on preview code and must retain all normal
licensing, authentication, startup, backup and security behavior. Preview mode must fail
immediately in release mode (for example via `kReleaseMode`). Do not implement a normal
application flag such as `SKIP_LOGIN=true`.

Preview mode may bypass, only for preview execution:
- licence activation/validation and real licence-server calls,
- login and first-user setup,
- normal startup routing,
- automatic backup,
- password confirmation,
- inactivity lock,
- real database writes.

Use Riverpod overrides/fakes and realistic in-memory sample data where the actual
architecture permits. The repository audit/Development Specification must determine the
exact providers and interfaces before implementation.

The preview home should provide direct access to major screens including Application
Shell, User Profile, Business Profile, Party Master, Broker Master, Challan, Bill,
Transactions, History, Settings, and a shared component gallery. Include useful states
such as populated, empty, loading, validation error, disabled, saved-success and relevant
document statuses.

Expected developer command: `flutter run -d windows -t lib/main_preview.dart`.

### Presentation refactor guardrails

The current feature-based data/domain/application architecture is not to be rewritten
merely for the visual redesign. Strengthen the shared presentation layer incrementally.
Likely shared categories include layout, forms, actions, data display, feedback and
branding; theme tokens may be split into focused files as useful. Do not create folders
or abstractions merely to match an ideal tree. Extract a shared component when repeated
behavior or design consistency justifies it.

Potential hotspots such as `app/providers.dart`, multi-screen presentation files,
Transaction/History row duplication, ambiguous form naming, and Challan/Bill linked-update
hooks must be inspected in the repository audit before any structural refactor. Do not
change domain/business architecture based only on the Design System.

## v1.1 alignment note

This revision is aligned to SpeedyBill Product Specification v1.0.

The following product decisions are now reflected explicitly in UI behavior:
- Edit/Done is a floating contextual mode control, not part of the document action bar.
- Done exits edit mode; it does not save or generate a PDF.
- Save persists the current document and generates/stores the current PDF.
- Print is enabled only when the current PDF is successfully generated.
- Challan Save enables Generate Bill; after a Bill exists the action becomes Open Bill.
- Transactions shows one logical current row per Challan/Bill pair; old revisions never
  appear as normal transaction rows.
- History/Revision History clearly separates CURRENT and OLD read-only versions.
- Party Master supports a direct Create Challan path without duplicating the Challan workflow.
- Shipping defaults from Party data and may be overridden per Challan.
- Quality defaults automatically; Broker is selected on the Challan and flows into the Bill.
- Challan and Bill Remarks are always visible and the printed document reserves a blank
  Remarks area even when no digital remark exists.
- Cancellation is deliberately separated from normal Save/Print flow.
- Business-document headers have intentional logo and no-logo layouts.

## Product context

- Users include textile traders, wholesalers, commission agents, and staff who may
  not be highly computer-comfortable.
- Core workflow: open app → create Challan → generate Bill → print.
- Users spend substantial time in data-entry tables, especially Taka entry.
- Optimize for speed, predictability, compact density, and keyboard operation over
  visual flourish.
- Guiding principle: **Professional desktop billing software that feels as simple as WhatsApp.**
- Daily workhorse screens should be compact and information-dense.
- Setup/profile/settings screens may use more whitespace.
- Do not copy airy SaaS/marketing-page spacing into dense billing workflows.

# Design tokens

## Colors

Centralize colors in `AppColors` or an equivalent `ThemeExtension`.
Never hardcode unrelated color values inside feature widgets.

```dart
class AppColors {
  static const primary = Color(0xFF2F5D9E);
  static const primaryHover = Color(0xFF264C82);

  static const background = Color(0xFFF5F6F8);
  static const surface = Color(0xFFFFFFFF);
  static const surfaceAlt = Color(0xFFF0F1F3);

  static const border = Color(0xFFE1E3E7);

  static const textPrimary = Color(0xFF1A1D21);
  static const textSecondary = Color(0xFF6B7280);
  static const textDisabled = Color(0xFFA0A4AB);

  static const success = Color(0xFF16A34A);
  static const warning = Color(0xFFD97706);
  static const danger = Color(0xFFDC2626);
  static const info = Color(0xFF2563EB);
}
```

Rules:
- One primary brand color.
- Status colors are reserved for status meaning.
- No gradients.
- No decorative color blocks.
- Do not introduce a new accent color for one screen.

## Typography

Use **Inter**, bundled as a Flutter asset.

Use four main working-screen roles:

| Role | Size | Weight | Use |
|---|---:|---:|---|
| `pageTitle` | 22 | 700 | Page heading |
| `sectionTitle` | 16 | 600 | Section/card heading |
| `body` | 14 | 400 | Forms, table cells, normal text |
| `helper` | 12 | 400 | Hints and secondary metadata |

Rules:
- Do not mix fonts between screens.
- Use tabular numerals where useful for quantities, rates, GST amounts, totals,
  document numbers, and other aligned numeric columns.
- Keep hierarchy restrained; avoid many one-off font sizes.

## Spacing

Use a 4px base scale:

`4, 8, 12, 16, 24, 32`

Defaults:
- Card internal padding: 16
- Form field gap: 12
- Section gap: 24
- Sidebar item padding: 12 vertical / 16 horizontal
- Record/editable-grid row height: usually 36–40

Avoid arbitrary spacing values unless a documented layout constraint requires one.

## Shape and elevation

- Card/input/button radius: 8px
- Small chip/tag radius: 6px
- Prefer 1px borders over shadows.
- Shadows are reserved for floating layers such as dialogs/popovers.
- No heavy shadows, glassmorphism, skeuomorphism, or decorative depth.

# Application shell

The shell is persistent and must feel stable.

```text
┌────────────────────────────────────────────────────────────────┐
│                     Windows Title Bar                          │
├────────────────────────────────────────────────────────────────┤
│              SpeedyBill Header — 52–56 px                     │
├──────────────┬─────────────────────────────────────────────────┤
│ Sidebar      │ PageHeader                                      │
│ fixed        ├─────────────────────────────────────────────────┤
│              │                                                 │
│              │ Main content / SectionCards / tables / forms    │
│              │                                                 │
│              ├─────────────────────────────────────────────────┤
│              │ FixedActionBar when applicable                  │
└──────────────┴─────────────────────────────────────────────────┘
```

Requirements:
- Sidebar and global header remain stable across route changes.
- Only the page content changes.
- Preserve vertical workspace for tables and document entry.
- SpeedyBill currently uses `go_router`; this skill specifies behavior, not the
  routing implementation. Do not replace navigation architecture merely to satisfy
  a visual preference.

## Global header

Exact conceptual arrangement:

```text
Business Name                         FY 2026–27   System Status   User
```

Rules:
- Business name on the left.
- Right side: Financial Year → System Status → logged-in user.
- Financial Year is always visible and correct.
- Financial Year is display-only in the header; do not make it a casual switch.
- `System Status` combines backup/licence health in one compact indicator.
- Clicking System Status may open details.
- Do not add global search, notification bells, or duplicate page quick-actions
  without a demonstrated product need.

## Sidebar

Final order:

1. Party Master
2. Yearly Transactions
3. Broker Master
4. History
5. Divider
6. Settings
7. My Profile

Rules:
- Keep width fixed and stable; approximately 240px is a reasonable baseline.
- Selected item: subtle primary-tinted background plus left accent indicator.
- Selection transition: quick color fade around 120ms.
- Never bounce or slide navigation items.
- Do not mix the operator profile photo with the business logo.

# Reusable UI foundations

Prefer reusable UI primitives rather than screen-specific styling.

Core foundations should include concepts equivalent to:
- `AppShell`
- `Sidebar`
- `PageHeader`
- `SectionCard`
- shared buttons
- shared text fields/dropdowns/search controls
- `FixedActionBar`
- `AppRecordTable`
- `AppEditableGrid`
- dialogs
- status badges
- loading/error/empty states

Do not create a universal abstraction merely for reuse. Feature-specific forms and
workflows may remain in their feature when their behavior is genuinely different.

## PageHeader

Every primary feature page starts with a clear page header containing:
- title
- short context/subtitle where useful
- page-level primary action where applicable

Never start a main page with an unexplained bare table.

## SectionCard

Use sections to group related information rather than rendering a flat form with
many unrelated fields.

Example Business Profile grouping:
- Business Identity
- Contact Information
- Business Address
- Tax Information
- Document Preview

## Interaction model

Use the correct UI mechanism for each kind of user feedback or action:

| Need | UI mechanism |
|---|---|
| Primary/normal action | Visible button/action |
| Successful non-blocking feedback | Snackbar |
| Field/cell input error | Inline validation |
| Consequential or destructive decision | Confirmation dialog |
| Icon explanation | Tooltip |
| Edit/view mode toggle | Floating `DocumentEditFab` |
| Unsaved navigation | Unsaved Changes dialog |

Rules:
- Do not use dialogs for routine validation errors.
- Do not use snackbars for decisions that require user consent.
- Do not hide essential actions behind hover-only behavior.
- Tooltips supplement obvious controls; they do not replace labels for critical actions.
- Use motion only to clarify state change, never as decoration.

## Buttons

- Primary: filled primary color, white text, radius 8.
- Prefer one dominant primary action per view/section.
- Secondary: outlined/neutral.
- Destructive actions use danger semantics and confirmation.
- Hover transition: subtle color change around 100–150ms.
- No bounce or scale animation.

## Inputs

- Standard form control height around 40px.
- Dense editable-grid controls may be smaller when needed for efficient entry.
- Label above the field.
- Helper/error text below.
- Focus state must be obvious.
- Tab order must be logical: left-to-right, top-to-bottom.
- Immutable document-number fields must not behave like editable input fields.

# Tables

Do not force record browsing and high-speed editing into one universal table.

## AppRecordTable

For:
- Party Master
- Broker Master
- Transactions
- History
- Quality Master
- similar record lists

Provide where relevant:
- search
- filters
- sticky header
- status badges
- clear row selection/focus
- always-discoverable row actions

Use context-appropriate row actions such as:
- view
- edit
- activate/deactivate
- print
- cancel
- open linked document

Do **not** assume every entity supports Delete.

Zebra striping is optional. Use it only when it materially improves scanning.

## AppEditableGrid

For:
- Challan Taka entry
- future high-speed entry grids

Requirements:
- Dense row height, typically 36–40px.
- Keyboard operation is mandatory.
- Arrow keys move between appropriate cells.
- Tab moves logically left-to-right.
- Enter on the completed row validates/commits it and proceeds to the next row.
- No hover-dependent essential action.
- Sticky header where scrolling requires it.
- Totals should update promptly as valid entry data changes.

# Keyboard-first behavior

Keyboard flow is a first-class requirement.

Global/document expectations:
- `Tab` → next logical field/control
- `Shift+Tab` → previous logical field/control
- `Ctrl+S` → Save
- `Ctrl+P` → Print where printing is available
- `Ctrl+E` → Edit/Done mode where applicable
- `Esc` → close/dismiss transient UI such as dialogs; never silently discard saved
  or unsaved business documents
- Enter behavior must be contextual:
  - normal single-line forms: advance/submit only when that behavior is unambiguous
  - multiline Remarks: Enter inserts a line break
  - Taka grid: commit completed row and advance/create next row

Do not break the established keyboard flow to add mouse-first visual interactions.

# Dialogs and feedback

Dialogs:
- clear title
- clear message
- primary action
- cancel/dismiss where appropriate
- fade + slight scale around 150ms
- no bounce/edge-slide

Confirmation is required before destructive or irreversible actions, including
context-appropriate cancellation/deactivation/discard operations.

Do not invent Delete semantics for records whose Product Specification preserves
history through cancellation/deactivation/revisions.

# Challan and Bill

These are core workflows and must prioritize speed, clarity, and data safety.

General vertical structure:
1. Document header
2. Compact Party / document identity
3. Quality, Broker and shipping summary
4. Main entry/content area
5. Totals
6. Remarks
7. Fixed document action bar

Remarks are always visible in the UI. Do not hide them behind an expander by default.

## Document edit mode — floating control

`Edit/Done` is **not** part of the fixed action bar.

Use one reusable floating contextual control such as `DocumentEditFab`:
- Saved/view mode: pencil icon + tooltip `Edit (Ctrl+E)`
- Edit mode: check icon + tooltip `Done (Ctrl+E)`
- The control stays in the same lower-right content position when its icon changes.
- Use only a subtle 120–150ms icon/state transition. No bounce, scale-pop, or movement.
- `Done` means **finish editing / return to view mode**.
- `Done` does **not** persist the document and does **not** generate a PDF.
- If there are unsaved changes after Done, the screen must still make that state obvious.

Do not create floating buttons for Save, Print, Generate Bill, Delete, or Cancel.

## Save/PDF action semantics

`Save` has a product-specific meaning:
1. validate current document data,
2. persist the current data/revision,
3. generate the current PDF,
4. store the PDF in SpeedyBill's managed document folder.

Rules:
- `Print` is enabled only after the **current** PDF has been successfully generated.
- A stale PDF must never be printable while the screen shows newer unsaved data.
- If database persistence succeeds but PDF generation fails, preserve the business data,
  show `PDF Pending`/`PDF Failed`, disable dependent actions, and offer `Retry PDF`.
- Successful Save/PDF completion uses a short snackbar such as `Challan #42 saved`.
- Save must never be visually confused with Done.

## Challan

Taka entry uses `AppEditableGrid`.

Optimize for repeated entry:
- no mouse required for the common path
- Enter commits a completed valid row and proceeds
- totals update as data changes
- preserve the documented maximum-row and business constraints from Product Specification
- duplicate Taka values are blocked only inside the current Challan
- preserve leading zeros in Taka values

New Challan defaults:
- Party selected by the current workflow
- default Quality auto-filled
- Broker selected manually on the Challan
- shipping destination auto-filled from Party data
- user may change shipping for this Challan without changing Party Master
- Remarks visible even when empty

Fixed action bar:
`Save | Print | Generate/Open Bill`

State rules:
- Before successful Save/PDF: Print disabled, Generate Bill disabled.
- After successful Save/PDF: Print enabled, Generate Bill enabled.
- Once a linked Bill exists: `Generate Bill` becomes `Open Bill`.

Cancellation is never placed beside these primary actions.

## Bill

The Bill inherits shared transaction information from the Challan.
Bill-owned fields are edited on the Bill.

Fixed action bar:
`Save | Print`

Rules:
- Print is enabled only when the current Bill PDF is successfully generated.
- Rate/financial edits recalculate the Bill according to Product Specification.
- Shared transaction fields must not be independently edited in a way that makes the
  Bill disagree with its linked Challan.
- Cancellation is a deliberately separated controlled action, not a normal action-bar button.

## Cancellation placement

Cancellation belongs under a deliberately separated secondary control such as `More (…)`.

The cancellation flow must:
- clearly state what will be cancelled,
- require confirmation,
- require or collect a cancellation reason as defined by Product Specification,
- never look equivalent to Save/Print,
- never physically delete a numbered document.

# Party Master → Challan UX

Party Master serves both record maintenance and a contextual path into the billing workflow.

Recommended desktop interactions:
- Single click selects a Party row.
- Double-click opens Party Details.
- Enter on a selected row opens Party Details.
- When a Party is selected, expose a clear contextual `Create Challan` action without
  filling every row with buttons.
- Party Details uses `Create Challan` as a visible primary action.
- A keyboard shortcut such as `Ctrl+N` may create a Challan for the currently selected
  Party when the context is unambiguous.

Both entry paths must open the **same Challan workflow**:
- Transactions → `+ New Challan` → select Party
- Party Master/Details → `Create Challan` → Party already selected

Do not implement two separate Challan editors.

If Party Master details are corrected before the new Challan's first official Save,
the unsaved Challan may refresh those corrected details. After official Save, historical
snapshot rules apply and the document must be explicitly edited to change.

# Transactions UX

Transactions is the daily working document browser.

Required behavior:
- Current FY is selected by default.
- Provide a clear FY selector for previous years.
- Viewing another FY must not change the app's current/active FY identity.
- Show **one logical row per Challan/Bill pair**.
- Show only the latest/current revision.
- Bill-Pending Challans remain visible.
- Cancelled transactions remain visible and clearly labelled.
- Search should support practical identifiers such as Party and document number.
- Useful status filters include All, Bill Pending, Billed/Saved, Cancelled.
- Date filters may be available without dominating the screen.

Do not add separate Challan No. and Bill No. columns when the Product Specification
guarantees they share the same number. Prefer one clear document-number column.

Row interaction:
- single click selects,
- double-click opens Transaction Details,
- Transaction Details is a summary/navigation screen, not another editable form,
- Bill Pending may expose a clear `Generate Bill` action,
- other document actions can live in Transaction Details or a compact `More` menu.

# Transaction Details UX

Transaction Details answers four questions quickly:
1. Which transaction is this?
2. Which Party is it for?
3. What is the Challan state/summary?
4. What is the Bill state/amount?

Use separate Challan and Bill summary cards with:
- document number,
- key dates,
- Taka/metres summary,
- Bill amount/status where applicable,
- Open,
- Print when current PDF is ready.

If no Bill exists, show an intentional empty/pending Bill card with `Generate Bill`.

Do not duplicate the full Party address, all Taka rows, and full GST calculations here.

# History and Revision History UX

History is audit-focused, not a duplicate Transactions screen.

Rules:
- History can search/filter across years.
- Top-level results still represent logical documents/transactions.
- Revisions are accessed inside the selected document's Revision History.
- Current revision appears first and is unmistakably labelled `CURRENT`.
- Previous revisions are labelled `OLD VERSION` and are read-only.
- Opening an old revision shows a persistent warning/banner:
  `OLD VERSION — a newer version exists`, plus `Open Current Version`.
- Where practical, revision lists summarize meaningful field changes.
- Large Taka edits may summarize as `Taka entries modified` with details available on open.
- Challan and Bill keep separate revision histories.
- Normal Print always prints the current revision.
- Historical print, if supported, must be visibly marked as old/historical.

# Shipping UX

Do not ask the user to re-enter shipping details on every Challan.

Default flow:
- Load the Party's saved/default shipping destination automatically.
- If no separate shipping address exists, use Billing Address.
- Show the selected shipping address as a compact read-only summary.
- Provide `Change` for exceptions.

When `Change` is used, offer the relevant choices defined by Product Specification,
including a one-time different address for this Challan.

A one-time shipping override must not silently update Party Master.
The linked Bill inherits the shipping destination saved on the Challan.

# Quality and Broker UX

Quality:
- New Challans automatically use the single default active Quality.
- Do not force the user to choose Quality for every normal Challan.
- Keep a visible Change/select affordance for exceptions.

Broker:
- Broker is selected on the Challan.
- Only Broker Name is shown/printed on documents.
- Broker selection flows into the linked Bill.
- `Direct / No Broker` is available.

# Print and PDF design

PDF/print is a separate, customer-facing design workstream.

Principles:
- optimize for physical printing first
- clear black/white and grayscale hierarchy
- do not rely on app status colors for meaning
- preserve business identity and required tax/document information
- use strong alignment for quantities, rates, taxes, and totals
- typography hierarchy may conceptually match the app without literally copying all
  screen colors and spacing

Challan:
- has its own dedicated two-copy single-A4 layout
- do not treat it as a Bill template with a flag
- preserve its adaptive Taka layout and business rules from the Product Specification

Bill:
- full-page invoice layout
- prioritize legibility, business/legal clarity, and monochrome printing

## Remarks on printed documents

Challan and Bill PDFs always include a visible `Remarks:` label/area.
If the digital remark is empty, still reserve blank writable space so the user can
write on the physical print with a pen.

Do not treat handwritten notes as digital revision data.

## Business header — logo and no-logo variants

The PDF renderer must intentionally support two header layouts.

**Logo present**
- compact business logo + business identity layout
- business name, address, GSTIN/PAN/state details remain readable
- logo must not crowd document data

**Logo absent**
- do not leave an empty logo box
- do not substitute the SpeedyBill product logo
- center/emphasize the Business Name as the primary identity
- place address and tax identity beneath it in a balanced layout

Business Profile should include a Document Header Preview that demonstrates both layouts.

The Challan uses a more compact variant because two copies share one A4 page.
The Bill may use the fuller header layout.

# Draft recovery UX

SpeedyBill v1.0 protects unfinished Challan work against crash/power loss.

Recovery draft behavior:
- preserve unfinished form state locally at safe intervals,
- recovery data is not an official document,
- it does not appear in Transactions, create PDFs, enter Excel, create a Bill, or count
  as an official revision,
- it should not permanently consume a Challan number before official Save succeeds.

After abnormal termination, the next suitable login/startup may show:

`Unfinished Challan found`
- Party / basic context
- amount of work recovered where useful
- `Resume`
- `Discard`

Use a clear dialog/card; do not silently restore or silently discard.

# System feedback

Use `System Status` for compact backup/licence health.

Examples:
- normal: healthy/quiet
- backup failure: warning with details/retry
- offline licence grace: warning with remaining valid period
- blocked licence condition: clear action required

Do not let routine healthy status consume large permanent header text.

# Motion

Allowed:
- button hover color shift
- sidebar selection fade
- dialog fade/scale
- small chevron rotation for expandable sections

Typical duration: <=150ms.
Core page transitions should not exceed about 200ms.

Not allowed:
- bounce/elastic motion
- decorative idle animation
- long page slides
- motion that slows data entry or delays user feedback

# Implementation sequence for UI redesign

When asked to redesign SpeedyBill UI, work in this order unless the user explicitly
changes priorities:

1. Audit existing presentation code and theme before editing.
2. Establish design tokens.
3. Establish persistent shell/header/sidebar.
4. Establish shared PageHeader, SectionCard, buttons, inputs, dialogs, snackbars,
   tooltips, inline validation and feedback states.
5. Add/preserve a debug-only UI preview environment.
6. Implement the shared floating `DocumentEditFab` behavior.
7. Redesign Business Profile and User Profile, including Document Header Preview.
8. Redesign Party Master and Broker Master, including the contextual Create Challan path.
9. Establish/refine `AppRecordTable`.
10. Establish/refine `AppEditableGrid`.
11. Redesign Challan and Bill using the final Save/PDF action semantics.
12. Redesign Transactions, Transaction Details, History and Revision History.
13. Review PDFs independently, including Remarks and logo/no-logo header variants.
14. Add/polish motion only after layout, feedback and keyboard behavior are stable.

Do not rewrite working domain/data/licensing/backup architecture merely because the
presentation layer is being redesigned.

# Non-negotiable review checklist

Before completing UI work, verify:

- [ ] No unnecessary hardcoded color/spacing values outside the design token system.
- [ ] Inter is used consistently.
- [ ] Main pages use PageHeader.
- [ ] Forms are grouped logically.
- [ ] Important actions remain visible and discoverable.
- [ ] Record tables and editable grids are not incorrectly forced into one abstraction.
- [ ] Data-entry grids support full keyboard flow.
- [ ] Edit/Done uses the floating contextual control and is not duplicated in the action bar.
- [ ] Done changes edit mode only; Save persists and generates the current PDF.
- [ ] Print never targets a stale PDF after unsaved edits.
- [ ] Challan and Bill action bars match their documented actions.
- [ ] Party Master and Transactions both lead into the same Challan workflow.
- [ ] Transactions shows one logical current row; old revisions do not appear as normal rows.
- [ ] Revision History makes CURRENT vs OLD VERSION unmistakable.
- [ ] Challan/Bill PDFs reserve a Remarks area even when the digital remark is empty.
- [ ] Logo and no-logo document header layouts both look intentional.
- [ ] Destructive/cancellation behavior requires deliberate confirmation and is separated from primary actions.
- [ ] Sidebar/header remain visually stable across navigation.
- [ ] FY remains visible and not casually editable in the global header.
- [ ] Motion follows the restrained motion rules.
- [ ] PDF changes preserve print-first requirements and the dedicated two-copy Challan layout.
- [ ] No confirmed Product Specification business rule was changed merely for UI convenience.
