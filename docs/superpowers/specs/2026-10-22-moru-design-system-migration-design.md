# Moru Design System Migration

Date: 2026-10-22
Status: Draft for approval

## Intent

Align every active Flutter UI surface in `wryck_porto` with the user-confirmed `designSystem.pen` Moru library. Use one token source for all Flutter targets, keep portfolio content and interaction behavior intact, and make web/PWA browser colors agree with the app.

## Current state and evidence

- One Flutter package; `web/` bootstraps the same Dart screens used by Android and iOS. No separate HTML/CSS UI.
- `lib/main.dart` currently builds light/dark `ThemeData` with Space Grotesk, green primary `#148a70`, custom surface colors, and local typography/component styles.
- `NeumorphicThemeExtension` and `NeumorphicTokens` cover a subset of surface, inset, outline, shadow, and radius values. Screen-level overrides remain in home, detail, admin, dialogs, links, and section widgets.
- `web/index.html` and `web/manifest.json` use browser colors unrelated to the app palette.
- Source is the active `designSystem.pen` canvas, confirmed by the user. Its registry reports 2,054 variables, 130/130 component alias coverage, and 25 boards. It is a visual/token source, not a Flutter runtime package; selected tokens need a Dart implementation.
- The repository already has many tracked and untracked local changes. Treat them as user work, preserve unrelated changes, and inspect each relevant diff before editing.

## Goals

1. Add a typed Dart token layer mirroring Moru semantic, typography, geometry, responsive, material, and motion tokens without new dependencies.
2. Drive `ThemeData`, the existing neumorphic theme extension, shared controls, and all active screen/widget overrides from that layer.
3. Apply the system to home, profile/detail/project routes, admin editor and preview, navigation/filter controls, cards, links, contact/link dialogs, and browser/PWA metadata.
4. Preserve light/dark switching, language, routes, search/filter behavior, Firebase saves, contact submission, and analytics.
5. Keep portfolio composition and content; change visual values only where needed for token consistency and responsive contracts.

## Token contract

### Semantic color roles

Values below are light/dark. Rose is the app's default accent, selected from the six accent themes in the design source.

| Role | Light | Dark |
| --- | --- | --- |
| Canvas / `bg` | `#EDECEF` | `#202024` |
| Surface | `#F3F2F4` | `#29292F` |
| Subtle / sunken surface | `#E5E3E8` | `#1B1B20` |
| Primary text | `#20232A` | `#F2F4F7` |
| Secondary text | `#5D6470` | `#B3BAC5` |
| Border | `#D3D8E0` | `#3D444F` |
| Control border | `#7E8693` | `#8993A2` |
| Brand rose | `#A82F60` | `#F1B2CA` |
| On brand | `#FFFFFF` | `#30131F` |
| Brand soft | `#FCE8F0` | `#34252E` |
| Brand hover | `#8F254F` | `#F9D0E0` |
| Brand pressed | `#74203F` | `#DA95B4` |
| Success text | `#216447` | `#9BD8B4` |
| Warning text | `#795011` | `#EBCD91` |
| Danger text | `#AB2F45` | `#F2A9B7` |
| Info text | `#245B9B` | `#A9CAFA` |

Use semantic roles instead of raw colors. Use rose theme values for `brand`/`on-brand`/soft/hover/pressed. Keep status colors distinct and pair status color with text or icon.

### Typography

- Nunito for UI and display; JetBrains Mono for code. Existing `google_fonts` dependency is sufficient.
- Display 48/700/1.2; heading 32/700/1.3; subheading 24/700/1.3; title 18/600/1.4; body 16/400/1.5; label 13/600/1.5; caption 12/500/1.5.
- Replace conflicting local type overrides while preserving text hierarchy and content.

### Geometry and responsive behavior

- Core spacing scale: 4, 8, 12, 16, 24, 32, 48, 64.
- Radius: control 14, floating 20, panel 22, feature/modal 28.
- Compact/touch controls: 36/44 px; choice row: 48 px.
- Breakpoints: min 320, medium 600, expanded 840, wide 1200, XL 1600 px; max outer container 1280 px.
- Map current thresholds to token roles: 420/430/640 px narrow/mobile checks → 600; 700/900 px expanded layouts → 840; 1000/1180/1200 px wide/split layouts → 1200. Keep `moru-container-max` for the outer shell; retain the existing narrower 980 px reading column as a composition constraint, not a conflicting max-container token.

### Material and motion

- Preserve the tactile surface language using Moru tokens, not the old ad hoc shadow palette: control ±3/6 blur, panel ±6/14, floating ±8/20, inset ±2/5; raised surfaces use two soft outer shadows and a 1 px rim. Use `neo-soft-light`, `neo-soft-shade`, `neo-soft-inset-light`, `neo-soft-inset-shade`, and `neo-rim` by theme. Use flat surfaces where no elevation role applies.
- Motion durations: fast 150 ms, base 220 ms, entrance 280 ms. Enter easing `cubic-bezier(0.16, 1, 0.3, 1)`; exit easing `cubic-bezier(0.4, 0, 1, 1)`; standard easing `cubic-bezier(0.2, 0, 0, 1)`.
- Respect `MediaQuery.disableAnimationsOf`; system controls must not bounce/overshoot. Reduced motion uses opacity-only or immediate state changes.

### Browser/PWA colors

Use light brand rose `#A82F60` for HTML `theme-color` and manifest `theme_color`; use light canvas `#EDECEF` for manifest `background_color`. This is the builder's semantic mapping call because the design source defines app roles, not PWA-specific fields.

## Scope and non-goals

- Scope is all active UI on all Flutter platforms, as chosen by the user. Shared routes/widgets stay shared; no web-only theme branch.
- Migrate components actually used by the app. Do not port every unused Pen component/variant; the 130 aliases are not a Flutter package and the app does not need a second unused widget catalog.
- Do not change route contracts, content/data models, Firebase/PostHog behavior, auth, or product functionality.
- Do not add an accent picker or new feature. Use Moru rose by default while retaining current light/dark mode behavior.
- Do not deploy, commit, or modify unrelated user changes.

## Approaches considered

1. **Full migration of active components (selected):** add a Dart token/theme bridge, migrate global theme and all in-use component overrides, and align PWA colors. Preserves app structure and behavior while giving every active surface shared token ownership.
2. **Theme-only mapping:** update `ThemeData` but leave screen-local styles. Smaller diff, but explicit local fonts, colors, radii, and motion would continue to conflict, so it does not meet the request.
3. **Port the complete Pen component library:** recreate all 130 reusable components/variants in Flutter. More code and maintenance with no runtime package/API; most variants are unused, so this is not warranted.

## Implementation guidance

- Create a small typed Dart token/theme layer under `lib/theme/`; reuse the existing `google_fonts` and neumorphic dependencies.
- Map colors and text roles centrally, then replace direct style literals in active screens/widgets with `ThemeData`, the Moru token extension, or existing shared controls. Add shared widgets only where a repeated active pattern lacks a component.
- Preserve neumorphic interactions where compatible, but map surfaces to Moru palette, material, radius, border, and motion tokens.
- Check dirty diffs before editing `lib/main.dart`, `lib/screens/home_screen.dart`, `lib/screens/edit_panel_screen.dart`, and other modified UI files. Do not reset or rewrite unrelated hunks.
- Update palette-dependent tests and add focused light/dark token and active component coverage. Run widget/mobile tests, `flutter analyze`, and the documented web release build.

## Acceptance criteria

- Active UI uses Moru tokens for color, typography, component geometry, responsive thresholds, material, and motion; no conflicting ad hoc style overrides remain in scope.
- Light/dark themes resolve the same semantic roles, with rose as default accent and distinct status colors.
- Browser/PWA metadata matches the Moru light palette.
- Existing route, language, theme switching, search/filter, admin-save, contact-submit, and analytics behavior remains unchanged.
- Focused tests, analysis, and web build pass; existing mobile layout test remains valid.
- Final diff contains migration files plus this design/implementation plan, with all pre-existing user changes preserved.

## Calls left to the builder

- Choose Dart class/file names; decide whether to expand `NeumorphicThemeExtension` or add a Moru extension.
- Use the outer 1280 px container token while retaining the 980 px reading column.
- Apply only semantic exceptions for data-driven category/status labels that have no corresponding token.
