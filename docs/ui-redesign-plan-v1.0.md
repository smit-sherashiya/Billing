# SpeedyBill UI Redesign Plan — v1.0

## Purpose

This file is an implementation tracker only. It does not override:
- `product-specification-v1.0.md`
- `.agents/skills/speedybill-design-system/SKILL.md`
- the future `development-specification-v1.0.md`

Do not begin production UI refactoring until the read-only repository audit is complete
and the Development Specification has been approved.

## Stage 0 — Documentation and Audit

- [x] Product decisions frozen for v1.0
- [x] Product Specification v1.0 created
- [x] Design System updated to v1.1
- [x] Design System skill installed under `.agents/skills/speedybill-design-system/`
- [ ] Add Product Specification Markdown to `docs/`
- [ ] Run Codex read-only repository audit
- [ ] Create Development Specification v1.0
- [ ] Resolve Product Spec ↔ Design System ↔ actual-code conflicts
- [ ] Create pre-redesign Git checkpoint

## Stage 1 — Foundation

- [ ] Audit current theme and shared presentation widgets
- [ ] Lock design tokens in code
- [ ] Bundle/use Inter consistently
- [ ] Build/refine persistent application shell
- [ ] Build/refine global header
- [ ] Build/refine sidebar
- [ ] Build/refine PageHeader
- [ ] Build/refine SectionCard
- [ ] Build shared button/input/dropdown/search patterns
- [ ] Build snackbar/dialog/tooltip/inline-validation patterns
- [ ] Preserve or improve debug-only UI preview entry point

## Stage 2 — Shared Desktop Components

- [ ] `DocumentEditFab` — floating Edit/Done control
- [ ] `AppRecordTable`
- [ ] `AppEditableGrid`
- [ ] Status badges
- [ ] Empty/loading/error states
- [ ] Unsaved Changes guard UX
- [ ] PDF Pending/Failed + Retry PDF UX
- [ ] System Status indicator

## Stage 3 — Setup and Masters

- [ ] Business Profile
- [ ] Document Header Preview
- [ ] User Profile
- [ ] Party Master
- [ ] Party Details → Create Challan path
- [ ] Broker Master
- [ ] Quality Master

## Stage 4 — Core Documents

- [ ] New Challan workflow
- [ ] Party snapshot summary
- [ ] Default Quality behavior
- [ ] Broker selection
- [ ] Shipping override
- [ ] 1–48 Taka keyboard-entry grid
- [ ] Remarks area
- [ ] Save/PDF/Print state handling
- [ ] Local draft recovery UX
- [ ] Generate/Open Bill workflow
- [ ] Bill editor/details
- [ ] Shared-field synchronization
- [ ] Bill calculations and whole-rupee final amount
- [ ] Revision creation UX
- [ ] Cancellation under secondary More action

## Stage 5 — Transactions and History

- [ ] Transactions current-FY default
- [ ] FY viewing filter
- [ ] One logical current row per Challan/Bill pair
- [ ] Bill Pending state/action
- [ ] Cancelled state
- [ ] Transaction Details
- [ ] History search/filter
- [ ] Revision History
- [ ] CURRENT vs OLD VERSION presentation
- [ ] Historical read-only document view

## Stage 6 — Outputs

- [ ] Challan PDF visual pass
- [ ] Two-copy A4 layout preservation
- [ ] Bill PDF visual pass
- [ ] Logo header layout
- [ ] No-logo centered business-name layout
- [ ] Always-visible printable Remarks space
- [ ] Cancelled PDF treatment
- [ ] Sales Register updated to canonical 14 columns
- [ ] Sales Register Status column
- [ ] Sales Register internal Remark
- [ ] GST percentages shown once in workbook header
- [ ] Whole-rupee Bill Amount consistency

## Stage 7 — Safety and Polish

- [ ] Keyboard-flow audit
- [ ] Focus/tab-order audit
- [ ] Window resize audit
- [ ] Empty/error/loading-state audit
- [ ] Backup/restore UI audit
- [ ] Licence/offline-grace UI audit
- [ ] Crash/draft-recovery audit
- [ ] PDF failure audit
- [ ] Excel failure audit
- [ ] Motion pass only after behavior is stable
- [ ] Full regression test pass
- [ ] Windows 10 release-machine test

## Rule for New Ideas

Do not silently add new v1.0 scope during redesign.

If a new idea appears:
1. record it as a future/v1.x candidate,
2. decide whether it changes product behavior,
3. update Product Specification first if it is approved,
4. only then implement it.
