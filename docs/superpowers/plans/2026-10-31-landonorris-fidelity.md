# Portfolio Visual-Fidelity Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Continue adapting the existing portfolio’s visual system toward the approved landonorris.com reference while preserving owner identity, portfolio content, interactions, and current worktree.

**Architecture:** Keep the current Flutter single-page composition, local assets, theme tokens, anchors, renderer, and existing controllers. Make small, independently tested changes only where comparison of current source, the approved fidelity spec, and local screenshots proves a mismatch; do not rebuild already implemented sections or treat every spec proposal as an approved requirement.

**Tech Stack:** Existing Flutter/Dart app, Flutter widget tests, current local assets and portrait renderer; no added packages or external assets.

**Spec:** `docs/superpowers/specs/2026-10-28-landonorris-fidelity-redesign-design.md`; current acceptance/evidence limits in `TASKS.md` and `docs/superpowers/plans/2026-10-27-editorial-portfolio-progress.md`.

## Global Constraints

- Adapt visual principles only; do not copy Lando Norris’s identity, photography, logo, Brier font, production code, or site copy.
- Preserve all existing modified and untracked worktree content; inspect each target and its current diff before editing.
- Do not change Firebase configuration/data/authentication, add dependencies/assets, contact/admin flows, or analytics behavior.
- Do not submit forms, upload files, log into admin, write app data, navigate externally, deploy, or commit.
- Preserve one-page anchors, project search/filter, deep links, ID/EN, themes, CV/contact actions, previews, keyboard behavior, reduced motion, and portrait fallback.
- No invented copy, statistics, dates, projects, or media; use portfolio source data only.
- Run focused tests first; after code edits run full `flutter test --no-pub`, `flutter analyze --no-pub`, `git diff --check`, and for renderer/web changes JS syntax checks plus Firebase-off local release build in a new output directory.
- Treat browser/native/device gaps as unverified; do not close QA-03, QA-04, or GATE-01 without evidence for their full acceptance.

## Review Focus

- Long Indonesian/English copy or 200% text scale can collide with hero portrait or header actions; test 280/320 px and text scale 2 without overflow or overlap.
- Narrow/short viewports may clip navigation, portrait controls, or featured work while preserving vertical scroll and ≥44×44 targets; test 320×568 and 760×667.
- Dark theme and translucent/image-backed copy may lose contrast despite correct light-theme tokens; assert rendered foreground/background tokens and retain exact-build browser spot checks where raster evidence is reliable.
- User-owned images may fail or decode slowly; retain readable content, static portrait fallback, and layout dimensions on image/renderer failure.
- Reduced motion, keyboard operation, focus return, route changes, and filters can regress during visual changes; keep existing interaction tests and add tests only for changed behavior.

---

## Repository Map

- `lib/widgets/editorial/editorial_home.dart`: current hero overlay, header/menu, featured work, public one-page composition, anchors, and footer.
- `lib/widgets/editorial/editorial_hero.dart`: local portrait, renderer lifecycle, controls, pointer/keyboard interaction, reduced motion, and fallback.
- `lib/widgets/editorial/editorial_chapters.dart`: marquee, manifesto, gallery, gateways, statistics, CTA, and reusable editorial treatments.
- `lib/widgets/editorial/editorial_social.dart`: portfolio-owned image collage and social actions.
- `lib/theme/editorial_theme.dart`: local editorial palette, typography, and theme helpers.
- `lib/screens/home_screen.dart` and `lib/data/portfolio_content.dart`: existing real content, project filters, callbacks, and route contracts; modify only if a confirmed presentation gap cannot be fixed inside the editorial widgets.
- `test/editorial_home_test.dart`, `test/mobile_layout_test.dart`, and section/hero tests: existing regressions; preserve and extend narrowly.
- `TASKS.md`: QA ledger; only append evidence after a fresh check, never mark unresolved acceptance complete.

## Execution Tasks

### Task 1: Establish a reproducible visual comparison

**Files:**
- Read: approved fidelity spec, current editorial source, existing related tests, latest source-backed screenshots under `build/qa04-contrast-final-20261031/` and `assets/redesign/`.
- Modify: none unless a specifically owned evidence entry is approved for update; do not overwrite existing screenshots.

- [ ] Confirm no existing plan with this scope and read latest screenshots before comparing.
- [ ] Map each spec acceptance item to an existing widget/test or explicit remaining gap. Verify every proposed statistic against `lib/data/portfolio_content.dart` and controller data before discussing its use.
- [ ] Record only gaps visible in current source/artifact; discard stale screenshots or claims not bound to current source.
- [ ] Select one high-impact, source-grounded, non-content change for Task 2; if no mismatch is demonstrated, stop rather than invent work.

**Acceptance:** Comparison cites current source and screenshot/build identity; no visual change proceeds on assumptions alone.

### Task 2: Apply one verified visual refinement

**Files:**
- Modify: one existing file in `lib/widgets/editorial/` or `lib/theme/`, selected from Task 1.
- Test: the existing owning widget test file; use `test/mobile_layout_test.dart` only for responsive behavior.

**Interfaces:**
- Consumes: current `EditorialStyle`, controller data, callbacks, and established layout/state contracts.
- Produces: a small visual adjustment with unchanged data, routing, persistence, and interaction contracts.

- [ ] Write a focused widget regression first; assert the intended rendered layout/token/target behavior, not implementation-only details.
- [ ] Run that test and confirm it fails for the demonstrated mismatch.
- [ ] Make the smallest change in the selected existing widget/theme; preserve actual content and accessible labels.
- [ ] Re-run the focused test and relevant existing responsive, contrast, hero, and menu regressions.
- [ ] Review exact file diff to confirm no unrelated user change was replaced.

**Acceptance:** Focused regression passes; no unsupported content, assets, dependencies, or behavior changes.

### Task 3: Validate the complete local source state

**Files:**
- Test: existing Flutter and portrait renderer suites.
- Build: `build/landonorris-fidelity-validation-20261031` (use a new unique directory if it exists).
- Evidence: append a dated, source-bound note to `TASKS.md` only if all recorded values are freshly verified.

- [ ] Run formatter check on changed Dart files; expected 0 changes.
- [ ] Run full `flutter test --no-pub`; report exact pass/failure counts.
- [ ] Run `flutter analyze --no-pub`; expected `No issues found`.
- [ ] Run `node --check` for each changed portrait/runtime JS file and existing portrait browser helpers when applicable.
- [ ] Run `git diff --check`; distinguish existing line-ending warnings from errors.
- [ ] If web or renderer source changed, build a local release artifact with all Firebase defines empty into a new output directory; verify expected bundle files exist and record `main.dart.js` SHA-256.
- [ ] Run read-only localhost browser QA against that exact artifact only when a local server can be safely bound and verified. Capture desktop/mobile screenshot, console/network observations, menu/anchor/search/language/theme basics, and no external or write action.
- [ ] Stop only processes started for this verification after confirming their PID, command, root, and port; leave pre-existing servers untouched.

**Acceptance:** Exact commands and outputs recorded; Firebase remains inactive; no commit/deploy/data write; browser/device limitations remain explicit.

### Task 4: Review and handoff

**Files:**
- Review: only the intended target diff from Task 2, tests, and any exact evidence appended to `TASKS.md`.

- [ ] Compare target diff against pre-existing worktree state and verify unrelated paths remain untouched.
- [ ] Request a read-only independent code review of the scoped diff and verify any finding against source/tests.
- [ ] Re-run affected tests after fixes; do not check off any QA gate whose acceptance remains incomplete.
- [ ] Report concrete visual changes, exact fresh verification, failures, and unresolved photo/canvas/native/Safari/touch gaps.

**Acceptance:** Findings resolved or listed; no claim of “pixel-perfect” or cross-device completion without corresponding evidence.

## Self-review

- Spec coverage: existing splash/hero, marquee, manifesto, gallery, gateways, featured work, project collection, stats, toolkit, career, CTA/footer, motion, accessibility, and performance are checked in Task 1 rather than presumed missing. Task 2 is intentionally limited to a demonstrated gap. Task 3 validates local behavior and records evidence; Task 4 reviews and keeps unverified browser/native criteria open.
- Step scan: each task has an observable deliverable; no task authorizes broad redesign, speculative copy, or unrelated refactoring.
- Type consistency: no new APIs or data types are introduced; existing Flutter widget/controller contracts remain unchanged.
- Review focus: responsive, theme/contrast, media failure, and motion/focus risks are named; add a test only for a risk touched by Task 2, retain all existing regressions for the others.
- Proportion: plan scopes only incremental verified refinements because substantial design implementation already exists and worktree contains extensive user-owned changes.
