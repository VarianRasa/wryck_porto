# Moru Design System Migration Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use `superpowers:subagent-driven-development` (recommended) or `superpowers:executing-plans` to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Migrate all active Flutter UI in `wryck_porto` to the user-approved Moru design tokens while preserving app behavior.

**Architecture:** Create a typed Dart token registry and a `MoruTheme.build(Brightness)` factory. Connect shared theme, neumorphic surfaces, active screens, and PWA metadata to that registry; retain existing widget structure and business logic.

**Tech Stack:** Flutter/Dart 3.11+, Material 3, `google_fonts` ^8.0.2, existing `flutter_neumorphic_studio` 1.0.1. No new dependency.

**Spec:** `docs/superpowers/specs/2026-10-22-moru-design-system-migration-design.md`

## Global Constraints

- Apply design system to all Flutter platforms; do not create a web-only theme branch.
- Default accent is Moru rose; retain current light/dark mode behavior.
- Use Nunito UI/display and JetBrains Mono for code.
- Use the 4, 8, 12, 16, 24, 32, 48, 64 spacing scale; radii 14/20/22/28; controls 36/44 px; choice rows 48 px.
- Use breakpoints 320/600/840/1200/1600 px and outer container max 1280 px; preserve 980 px reading width.
- Use motion durations 150/220/280 ms; respect reduced motion and avoid system-control bounce/overshoot.
- Preserve route/content/Firebase/PostHog behavior and existing local edits; no commit or deploy.

## Review Focus

1. Light/dark palette and semantic status text/surface/border roles: `test/moru_tokens_test.dart`, `colorsFor exposes Moru light semantic roles`, `colorsFor exposes Moru dark semantic roles`, and `status roles stay distinct`.
2. Font family and type scale: `test/moru_theme_test.dart`, `MoruTheme uses Moru typography and component roles`.
3. Viewport thresholds and overflow at 390, 600, 840, 1200, and 1600 px: `test/moru_responsive_test.dart`, `active layouts fit Moru breakpoints`.
4. Reduced-motion state on the shared shell: `test/document_shell_test.dart`, `reduced motion disables shell transitions`.
5. Browser/PWA palette drift: `test/web_metadata_test.dart`, `web metadata uses Moru light defaults`.

---

### Task 1: Add Typed Moru Tokens

**Files:**
- Create: `lib/theme/moru_tokens.dart`
- Test: `test/moru_tokens_test.dart`

**Interfaces:**
- Produce `MoruStatusTokens` with `text`, `surface`, and `border` colors.
- Produce `MoruColorTokens` with `canvas`, `surface`, `subtle`, `textPrimary`, `textSecondary`, `border`, `controlBorder`, `brand`, `onBrand`, `brandSoft`, `brandHover`, `brandPressed`, `success`, `warning`, `danger`, and `info` as `MoruStatusTokens`, plus `shadowLight`, `shadowShade`, `insetLight`, `insetShade`, and `rim`.
- Produce `MoruTokens.colorsFor(Brightness brightness) -> MoruColorTokens` and typed spacing, radius, control-size, breakpoint, duration, and easing constants.

- [ ] **Step 1: Write failing token tests**
  - `colorsFor exposes Moru light semantic roles`: assert canvas `#EDECEF`, surface `#F3F2F4`, text `#20232A`, brand `#A82F60`, and success text/surface/border `#216447`/`#E4F1E9`/`#6C9C80`.
  - `colorsFor exposes Moru dark semantic roles`: assert canvas `#202024`, surface `#29292F`, text `#F2F4F7`, brand `#F1B2CA`, and success text/surface/border `#9BD8B4`/`#20362B`/`#5A8E6B`.
  - `status roles stay distinct`: assert exact light/dark text/surface/border triples: success (`#216447`/`#E4F1E9`/`#6C9C80`; `#9BD8B4`/`#20362B`/`#5A8E6B`), warning (`#795011`/`#F5ECD9`/`#AC8A4B`; `#EBCD91`/`#3B311F`/`#A58C57`), danger (`#AB2F45`/`#F8E6EB`/`#C17587`; `#F2A9B7`/`#3B252E`/`#A4687B`), and info (`#245B9B`/`#E4EDF8`/`#7093BC`; `#A9CAFA`/`#233248`/`#607FA8`).
  - `geometry and motion constants match Moru`: assert spacing 4–64, radii 14/20/22/28, control sizes 36/44, row 48, breakpoints 320/600/840/1200/1600, durations 150/220/280, and documented cubic easing values.
- [ ] **Step 2: Run `flutter test test/moru_tokens_test.dart` and confirm expected missing-symbol failures.**
- [ ] **Step 3: Implement `MoruStatusTokens`, `MoruColorTokens`, `MoruTokens.colorsFor`, and typed constants in `lib/theme/moru_tokens.dart`.** Store exact design-source values from the spec as light/dark pairs; use rose as default accent.**
- [ ] **Step 4: Run `flutter test test/moru_tokens_test.dart` and confirm all token tests pass.**

### Task 2: Build Moru Theme and Connect App Root

**Files:**
- Create: `lib/theme/moru_theme.dart`
- Modify: `lib/main.dart`
- Modify: `lib/widgets/neumorphic_theme_extension.dart`
- Create: `test/moru_theme_test.dart`
- Modify: `test/widget_test.dart`

**Interfaces:**
- Consume `MoruTokens.colorsFor(Brightness)` from Task 1.
- Produce `MoruTheme.build(Brightness brightness) -> ThemeData`.
- Keep `NeumorphicThemeExtension` as the existing surface integration point; populate it from Moru semantic colors rather than local literals.

- [ ] **Step 1: Write failing theme tests**
  - `MoruTheme uses Moru typography and component roles`: assert light/dark scaffold, `ColorScheme` primary/on-primary/surface/error roles, Nunito family, and display/heading/body/label/caption font size, weight, and line-height.
  - Update `portfolio theme exposes neumorphic surfaces for both modes` in `test/widget_test.dart` to expect Moru light/dark canvas and rose primary.
- [ ] **Step 2: Run `flutter test test/moru_theme_test.dart` and confirm missing-symbol failures; run the existing palette test by name and confirm Moru expectations fail.**
- [ ] **Step 3: Implement `MoruTheme.build(Brightness)` in `lib/theme/moru_theme.dart`; use `GoogleFonts.nunitoTextTheme`, Moru type roles, semantic `ColorScheme`, and existing component themes. Move theme construction out of `_MyAppState._buildTheme` and make `MyApp` use `MoruTheme.build(Brightness.light/dark)`. Use JetBrains Mono for any active code-styled text.**
- [ ] **Step 4: Run `flutter test test/moru_theme_test.dart` and `flutter test test/widget_test.dart --plain-name "portfolio theme exposes neumorphic surfaces for both modes"`; confirm light/dark switching still works.**

### Task 3: Migrate Shared Surfaces, Controls, and Responsive Shell

**Files:**
- Modify: `lib/widgets/neumorphic_theme_extension.dart`
- Modify: `lib/widgets/neumorphic_surface.dart`
- Modify: `lib/widgets/neumorphic_controls.dart`
- Modify: `lib/widgets/document_shell.dart`
- Modify: `lib/widgets/glass_container.dart`
- Modify: `lib/widgets/scroll_portrait_intro.dart`
- Create: `test/document_shell_test.dart`
- Create: `test/moru_responsive_test.dart`

**Interfaces:**
- Consume `MoruTokens` and `MoruTheme.build` from Tasks 1–2.
- Keep existing public widget constructors where possible; shared widgets resolve colors/geometry/motion from the active theme/token API.

- [ ] **Step 1: Add `reduced motion disables shell transitions` in `test/document_shell_test.dart` and `active layouts fit Moru breakpoints` in `test/moru_responsive_test.dart`. Cover 390, 600, 840, 1200, and 1600 px without overflow; include panel transition checks with animations disabled.**
- [ ] **Step 2: Run `flutter test test/document_shell_test.dart test/moru_responsive_test.dart` and confirm expected failures before migration.**
- [ ] **Step 3: Update shared surfaces and controls to use semantic Moru colors, geometry, and soft shadow/rim tokens. Replace ratio-derived shadow blur with explicit control/panel/floating/inset token pairs. Keep `GlassContainer` as a compatibility wrapper.**
- [ ] **Step 4: Replace shared breakpoints: `DocumentShell` 640→600 and 900→840; keep desktop at 1200. Use 1280 for outer shell and retain 980 reading width. Use 150/220/280 ms tokens and documented enter/exit curves; use standard easing for scroll-driven transitions. `disableAnimationsOf` produces immediate or opacity-only transitions.**
- [ ] **Step 5: Run the new responsive/shell tests plus `flutter test test/mobile_layout_test.dart`; confirm no overflow and unchanged panel behavior.**

### Task 4: Migrate Public Portfolio and Detail Surfaces

**Files:**
- Modify: `lib/screens/home_screen.dart`
- Modify: `lib/screens/detail_screen.dart`
- Modify: `lib/widgets/portfolio_section_view.dart`
- Modify: `lib/widgets/section_heading.dart`
- Modify: `lib/widgets/entry_detail_view.dart`
- Modify: `lib/widgets/contact_form_dialog.dart`
- Modify: `lib/widgets/link_preview_dialog.dart`
- Modify: `lib/widgets/entry_link.dart`
- Modify: `lib/widgets/external_action_link.dart`
- Modify: `lib/widgets/contact_bar.dart`
- Modify: `lib/widgets/animated_gradient_text.dart`
- Modify: `lib/widgets/futuristic_background.dart`
- Modify: `lib/widgets/fade_in_widget.dart`
- Modify: `lib/widgets/tilt_card.dart`
- Modify: `test/widget_test.dart`
- Modify: `test/mobile_layout_test.dart`

**Interfaces:**
- Consume `MoruTokens`, `MoruTheme`, and shared surface/control behavior from Tasks 1–3.
- Preserve current public route, contact, link-preview, language, and portfolio component interfaces.

- [ ] **Step 1: Replace active public-surface style literals and motion values, including `FadeInSlide`, `StaggeredFadeInList`, and `TiltCard`, with theme/token roles. Map headings/body/labels to Moru text roles; map custom gradients/backgrounds to Moru material/brand tokens; map true status states to their text/surface/border tokens and preserve a text or icon cue. Map non-status categories to neutral or brand-soft styling, not status colors. Preserve stagger delays and existing reduced-motion handling. Do not alter interaction or business logic.**
- [ ] **Step 2: Map public responsive thresholds: 420/430/640→600; 700→840; 1180→1200. Preserve page structure and content.**
- [ ] **Step 3: Run `flutter test test/widget_test.dart test/mobile_layout_test.dart test/link_preview_dialog_test.dart`; confirm home, language, routes, project detail, dialogs, and mobile layout remain correct.**

### Task 5: Migrate Admin Editor and Web/PWA Metadata

**Files:**
- Modify: `lib/screens/edit_panel_screen.dart`
- Modify: `web/index.html`
- Modify: `web/manifest.json`
- Create: `test/web_metadata_test.dart`

**Interfaces:**
- Consume `MoruTokens`, `MoruTheme`, and shared controls from Tasks 1–3.
- Preserve current admin form/editor interfaces and Firebase save behavior.

- [ ] **Step 1: Add `web metadata uses Moru light defaults` in `test/web_metadata_test.dart`; parse `web/manifest.json` and assert `theme_color` is `#A82F60` and `background_color` is `#EDECEF`; assert `web/index.html` has matching `theme-color`.**
- [ ] **Step 2: Run `flutter test test/web_metadata_test.dart` and confirm current metadata fails.**
- [ ] **Step 3: Replace admin-local style literals and motion values with Moru theme/token roles. Map editor split threshold 1000→1200. Preserve editor state, login, save, and live-preview behavior.**
- [ ] **Step 4: Set HTML `theme-color` and manifest `theme_color` to `#A82F60`; set manifest `background_color` to `#EDECEF`.**
- [ ] **Step 5: Run `flutter test test/web_metadata_test.dart` and `flutter test test/widget_test.dart --plain-name "admin route shows email login and editable CV fields"`; confirm metadata and admin editor behavior.**

### Task 6: Full Validation and Diff Review

**Files:**
- Verify all migration files and existing local changes; no additional code file planned.

- [ ] **Step 1: Run `flutter test` and confirm the complete suite passes, including token, theme, responsive, metadata, widget, mobile, and link-preview tests.**
- [ ] **Step 2: Run `flutter analyze` and confirm no analyzer issues.**
- [ ] **Step 3: Run `flutter build web --release --no-pub --output build/web` and confirm release build succeeds.**
- [ ] **Step 4: Run `git diff --check`; review `git status --short` and the full intended diff. Confirm existing changes remain intact and no unrelated/generated files entered the diff. Do not commit.**

## Execution recommendation

Use the **Native** approach: the shared theme and screen overrides are tightly coupled, and the worktree already contains extensive user edits in several target files. One integrator can inspect each dirty diff and preserve unrelated hunks more safely than parallel writers. Use `superpowers:executing-plans` for task-by-task implementation after approval.
