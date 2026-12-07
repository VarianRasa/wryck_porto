# Quiet Editorial Portfolio Redesign Implementation Plan

> **For agentic workers:** Implement this plan task by task with
> `superpowers:executing-plans`. Steps use checkbox syntax.

**Goal:** Replace the public portfolio and admin visual system with an accessible, content-first editorial system inspired by the supplied Benji.org study, and align portfolio facts with the supplied current CV.

**Architecture:** Keep Flutter and the current route/controller/data contracts. Add one semantic theme for public pages and admin, a compact identity-and-work index for the public home, article-like project detail pages, and a flat, restrained editor UI. Bundle the Inter font locally. Keep Firestore schema and existing project slugs; prepare a field-level data update separately and do not write it until the owner approves the exact diff.

**Tech Stack:** Existing Flutter/Dart app, Material 3, Flutter widget tests, local font assets, existing Firebase portfolio backend. No new runtime UI or font-fetch dependencies.

**Spec:** `docs/benji-designsystem/DESIGN.md`; `docs/benji-designsystem/DESIGN_SYSTEM.md`; user-approved scope and decisions in the 2026-11-12 conversation.

## Global Constraints

- Keep the Flutter stack and existing route, controller, auth, storage, analytics, and Firestore schema contracts.
- Apply the quiet editorial system to public routes and `/admin`; preserve the admin editor's workflows.
- Preserve ID/EN, light/dark themes, project search/filter, deep links, contact/CV actions, attachment previews, and admin access.
- Keep existing portfolio-only projects; update CV-backed facts from the attached PDF and retain existing slugs.
- Use Benji.org as design research only. Do not copy its identity, content, photos, or code.
- Treat Inter and the listed token values as researched/recommended, not verified official CSS; do not claim a pixel-identical reproduction.
- Bundle fonts and their license locally; do not fetch fonts at runtime.
- Preserve all pre-existing modified and untracked files. Do not commit or deploy.
- No Firestore write until the exact proposed document diff has been reviewed and the user confirms.

## Review Focus

- Long Indonesian/English copy and 200% text scaling must wrap without clipping at 320–390 px.
- Project titles and metadata must remain readable with search/filter active and at 320 px.
- Both light and dark surfaces must meet contrast targets; focus must remain visible.
- Reduced motion must not hide content or leave motion running.
- Admin loading, error, empty, upload-pending, and save states must remain distinguishable and usable.

---

### Task 1: Establish the Quiet Editorial Theme

**Files:**
- Create: `lib/theme/quiet_editorial_theme.dart`
- Modify: `lib/theme/moru_theme.dart`, `lib/theme/moru_tokens.dart`, `pubspec.yaml`, `lib/main.dart`
- Add: bundled Inter font and its OFL license under `assets/fonts/inter/`
- Test: `test/quiet_editorial_theme_test.dart`, `test/moru_theme_test.dart`

**Interfaces:**
- Produce `QuietEditorialTokens extends ThemeExtension<QuietEditorialTokens>` with semantic color roles and asserting `of(context)`.
- Produce `QuietEditorialTheme.build(Brightness) -> ThemeData` with hand-authored light/dark schemes, Inter typography, component themes, and token extensions.
- Keep `MoruTheme.build` as a compatibility entry point for admin, delegating to the quiet system and preserving the neumorphic extension API while removing raised shadows.

- [ ] Add failing tests for light/dark semantic colors, typography, contrast, and reduced-motion-ready theme configuration.
- [ ] Run the focused theme tests and confirm the new expectations fail.
- [ ] Implement the theme, bundled-font registration, palette bridge, and flat shared component styling.
- [ ] Run focused theme tests and confirm they pass.

### Task 2: Replace the Public Home and Project Detail Presentation

**Files:**
- Create: `lib/widgets/editorial/quiet_editorial_home.dart`
- Modify: `lib/screens/home_screen.dart`, `lib/screens/detail_screen.dart`, `lib/widgets/entry_detail_view.dart`, `lib/main.dart`
- Test: `test/quiet_editorial_home_test.dart`, `test/editorial_detail_test.dart`, relevant tests in `test/widget_test.dart` and `test/mobile_layout_test.dart`

**Interfaces:**
- Consume `QuietEditorialTokens`, the existing `PortfolioController`, existing callbacks, and existing project widgets/data.
- Preserve the project route and readable slugs; use a narrow identity/bio column, a compact work index, existing search/filter controls, and an article-like detail layout.

- [ ] Add failing route/widget tests for the identity, work index, contact/CV actions, project navigation, language/theme controls, and narrow-width wrapping.
- [ ] Run those tests and confirm the redesigned route expectations fail.
- [ ] Implement the quiet home and detail presentation without removing existing actions, project data, or preview fallbacks.
- [ ] Run the focused public, deep-link, search/filter, preview, and responsive tests.

### Task 3: Restyle the Admin Editor

**Files:**
- Modify only as required: `lib/screens/edit_panel_screen.dart`, `lib/widgets/neumorphic_surface.dart`, `lib/widgets/neumorphic_controls.dart`, `lib/widgets/neumorphic_theme_extension.dart`
- Test: existing admin and editor tests in `test/widget_test.dart`, `test/edit_panel_*_test.dart`, and reduced-motion tests

**Interfaces:**
- Consume `QuietEditorialTheme` through the existing `MoruTheme` compatibility entry point.
- Preserve forms, login, uploads, manual save behavior, pending states, and Firebase calls; change presentation only.

- [ ] Add or update failing tests for the flat admin theme while asserting existing editor and upload behavior remains available.
- [ ] Run the focused admin tests and confirm the visual assertions fail.
- [ ] Apply the shared editorial tokens to editor surfaces, forms, focus, errors, and status feedback.
- [ ] Run the focused admin and reduced-motion tests.

### Task 4: Align Local Portfolio Data and CV Asset

**Files:**
- Modify: `lib/data/portfolio_content.dart`
- Modify: `test/portfolio_content_test.dart`
- Replace: `web/cv_muhammad_varian_warrick.pdf` with the supplied CV PDF

- [ ] Add failing assertions for the CV-backed dates, education, English proficiency, skills/tools, certificates, and five listed projects.
- [ ] Run `flutter test test/portfolio_content_test.dart` and confirm the stale values fail.
- [ ] Update Indonesian/English CV-backed content, align Var/Varian display names while preserving slugs, and retain existing non-CV projects.
- [ ] Replace the hosted CV PDF with the supplied attachment and verify file size/hash differs from the old asset.
- [ ] Run the focused content tests.

### Task 5: Prepare and Apply the Firestore Content Update

**Files / service:**
- Read current `portfolio/content` through the existing Firebase connection.
- Update only after user approval; do not change schema, auth, rules, storage, or unrelated records.

- [ ] Compare the remote record with the reviewed CV-backed local values, keeping extra projects and media intact.
- [ ] Present the exact field-level diff and request final approval.
- [ ] After approval, apply the bounded update and read the document back to verify the result.

### Task 6: Full Verification and Review

- [ ] Run `flutter test --no-pub`, `flutter analyze --no-pub`, and `git diff --check`.
- [ ] Run `flutter build web --release --no-pub --output build/benji-editorial-validation`.
- [ ] Verify supported widths, 200% text scaling, keyboard/focus, reduced motion, both themes, project filtering/deep links, previews, and admin empty/error/pending states.
- [ ] Review the complete diff against the starting dirty worktree and confirm unrelated user changes remain untouched.
- [ ] Report exact checks, unresolved browser/device coverage, and whether Firestore was approved and updated.
