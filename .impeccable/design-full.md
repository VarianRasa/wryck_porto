---
name: "Muhammad Varian Warrick Portfolio"
description: "Quiet editorial two-column index portfolio system built with Inter variable typography and paper-and-ink minimalism."
colors:
  focus: "#315ddb"
  focus-dark: "#9ab8ff"
  canvas: "#fdfdfc"
  canvas-dark: "#151515"
  surface: "#ffffff"
  surface-dark: "#202020"
  text-primary: "#111111"
  text-primary-dark: "#f4f4f2"
  text-secondary: "#5e5e5e"
  text-secondary-dark: "#c6c6c2"
  text-muted: "#737373"
  text-muted-dark: "#b1b1ad"
  border-subtle: "#ebebea"
  border-subtle-dark: "#555550"
  border-strong: "#737373"
  border-strong-dark: "#b1b1ad"
  hover: "#f3f3f1"
  hover-dark: "#292927"
  selection: "#e8e8e4"
  selection-dark: "#474742"
  code-surface: "#f4f4f2"
  code-surface-dark: "#242422"
  success-text: "#216447"
  success-surface: "#e4f1e9"
  success-border: "#6c9c80"
  warning-text: "#795011"
  warning-surface: "#f5ecd9"
  warning-border: "#ac8a4b"
  danger-text: "#ab2f45"
  danger-surface: "#f8e6eb"
  danger-border: "#c17587"
  info-text: "#245b9b"
  info-surface: "#e4edf8"
  info-border: "#7093bc"
typography:
  display:
    fontFamily: "Inter, -apple-system, BlinkMacSystemFont, sans-serif"
    fontSize: "1.875rem"
    fontWeight: 600
    lineHeight: 1.2
    letterSpacing: "-0.8px"
    fontVariation: "'opsz' 30, 'wght' 600"
  headline:
    fontFamily: "Inter, -apple-system, BlinkMacSystemFont, sans-serif"
    fontSize: "1.25rem"
    fontWeight: 600
    lineHeight: 1.35
    letterSpacing: "0px"
    fontVariation: "'opsz' 20, 'wght' 600"
  detail-title:
    fontFamily: "Inter, -apple-system, BlinkMacSystemFont, sans-serif"
    fontSize: "1.25rem"
    fontWeight: 500
    lineHeight: 1.3
    letterSpacing: "-0.15px"
    fontVariation: "'opsz' 20, 'wght' 500"
  title:
    fontFamily: "Inter, -apple-system, BlinkMacSystemFont, sans-serif"
    fontSize: "0.875rem"
    fontWeight: 500
    lineHeight: 1.43
    letterSpacing: "-0.09px"
    fontVariation: "'opsz' 14, 'wght' 500"
  body:
    fontFamily: "Inter, -apple-system, BlinkMacSystemFont, sans-serif"
    fontSize: "0.875rem"
    fontWeight: 400
    lineHeight: 1.43
    letterSpacing: "0px"
    fontVariation: "'opsz' 14, 'wght' 400"
  body-sm:
    fontFamily: "Inter, -apple-system, BlinkMacSystemFont, sans-serif"
    fontSize: "0.75rem"
    fontWeight: 400
    lineHeight: 1.5
    letterSpacing: "0px"
    fontVariation: "'opsz' 14, 'wght' 400"
  label:
    fontFamily: "Inter, -apple-system, BlinkMacSystemFont, sans-serif"
    fontSize: "0.75rem"
    fontWeight: 500
    lineHeight: 1.42
    letterSpacing: "0px"
    fontVariation: "'opsz' 14, 'wght' 500"
rounded:
  none: "0px"
  xs: "2px"
  focus: "3px"
  sm: "6px"
  md: "8px"
spacing:
  xs: "4px"
  sm: "8px"
  md: "12px"
  lg: "16px"
  xl: "24px"
  2xl: "28px"
  3xl: "36px"
  4xl: "80px"
components:
  button-primary:
    backgroundColor: "{colors.text-primary}"
    textColor: "{colors.canvas}"
    typography: "{typography.label}"
    rounded: "{rounded.xs}"
    padding: "4px 4px"
  button-primary-hover:
    backgroundColor: "{colors.text-primary}"
    textColor: "{colors.canvas}"
  button-link:
    backgroundColor: "transparent"
    textColor: "{colors.text-secondary}"
    typography: "{typography.body-sm}"
    rounded: "{rounded.xs}"
    padding: "0px"
  button-link-hover:
    textColor: "{colors.text-primary}"
  chip-tag:
    backgroundColor: "{colors.surface}"
    textColor: "{colors.text-primary}"
    typography: "{typography.label}"
    rounded: "{rounded.xs}"
    padding: "4px 8px"
  card-surface:
    backgroundColor: "{colors.surface}"
    textColor: "{colors.text-primary}"
    rounded: "{rounded.xs}"
    padding: "16px"
  input-underline:
    backgroundColor: "transparent"
    textColor: "{colors.text-primary}"
    typography: "{typography.body}"
    rounded: "{rounded.none}"
    padding: "10px 0px"
  index-row:
    backgroundColor: "transparent"
    textColor: "{colors.text-primary}"
    typography: "{typography.body}"
    rounded: "{rounded.focus}"
    padding: "5px 2px"
---

# Design System: Muhammad Varian Warrick Portfolio

## Overview

**Creative North Star: "The Quiet Editorial Index"**

This system strips away card chrome, decorative containers, and multi-panel clutter in favor of a calm, ink-on-paper reading surface. Inspired by the structural restraint of live `benji.org`, all hierarchy on the public portfolio (`QuietEditorialHome`) and detail articles (`DetailScreen` / `EntryDetailView`) is carried by Inter variable typography, a narrow `550px`–`580px` reading measure, hairline `1px` rules, and generous breathing room.

Interactive elements announce themselves through ink-weight shifts, hairline underlines (`0.55px`), and sibling dimming (`0.45` opacity) rather than background fills or drop shadows. The same monochrome paper-and-ink token foundation (`QuietEditorialTokens`) extends cleanly into the `/admin` workspace (`EditPanelScreen`), pairing operational clarity with zero decorative noise.

**Key Characteristics:**
- Warm near-white paper canvas (`#fdfdfc`) and charcoal dark canvas (`#151515`) paired with deep ink (`#111111` / `#f4f4f2`).
- Single keyboard-focus cobalt/periwinkle accent (`#315ddb` light / `#9ab8ff` dark) reserved strictly for focus outlines and text selection handles.
- Variable `Inter` typography with clamped optical sizing (`opsz` 14–32) and tabular numerals for dates and clocks.
- Two-column category-rail index (`108px` left label + `Expanded` rows) on wide screens, collapsing to stacked sections below `520px`.
- Zero-elevation flat surfaces with `1px` hairline dividers and `2px`–`3px` micro-radii on controls and focus frames.

## Colors

The palette is an achromatic paper-and-ink scale tuned for crisp reading contrast across light and dark modes, with a single cobalt/periwinkle focus accent and low-saturation semantic status pairs for feedback.

### Primary
- **Focus Cobalt** (`#315ddb` light) / **Focus Periwinkle** (`#9ab8ff` dark): Keyboard focus borders (`1.5px`–`2px`) on buttons, inputs, segmented controls, index rows, media rows, and text-selection drag handles. Never used as a decorative brand fill.

### Neutral
- **Warm Paper** (`#fdfdfc` light) / **Charcoal Paper** (`#151515` dark): Primary `Scaffold` background (`canvas`) across home, detail, and admin views.
- **Pure Paper** (`#ffffff` light) / **Elevated Charcoal** (`#202020` dark): Elevated container and dialog surface (`surface`), used for dialogs, filter menus, and `/admin` cards.
- **Carbon Ink** (`#111111` light) / **Warm Alabaster Ink** (`#f4f4f2` dark): Primary headings, index row titles, filled primary buttons, and active hover/focus link states (`textPrimary`).
- **Graphite Ink** (`#5e5e5e` light) / **Soft Ash Ink** (`#c6c6c2` dark): Bio paragraphs, default link text, and secondary metadata (`textSecondary`). Note: dark-mode `#c6c6c2` is contrast-tuned in the build beyond the direction brief's `#A8A8A4`.
- **Muted Slate Ink** (`#737373` light) / **Muted Ash Ink** (`#b1b1ad` dark): Left-rail category labels, inline row descriptions at rest, timestamps, and placeholders (`textMuted`).
- **Hairline Mist** (`#ebebea` light) / **Dark Hairline Rule** (`#555550` dark): `1px` structural dividers, header rule, search divider, media row bottom borders, and admin card outlines (`borderSubtle`). Note: dark-mode `#555550` is contrast-tuned in the build beyond the direction brief's `#343431`.
- **Rule Slate** (`#737373` light) / **Strong Ash Rule** (`#b1b1ad` dark): Resting underline input borders and selected segmented-button borders (`borderStrong`).
- **Paper Hover** (`#f3f3f1` light) / **Charcoal Hover** (`#292927` dark): Highest surface container tint and disabled/subtle fills (`hover`).
- **Paper Selection** (`#e8e8e4` light) / **Charcoal Selection** (`#474742` dark): Text selection highlight and selected segmented/chip states (`selection`).
- **Tonal Code Paper** (`#f4f4f2` light) / **Dark Code Paper** (`#242422` dark): Tonal backing for code/reference blocks (`codeSurface`).

### Semantic Status
- **Success** (`#216447` text / `#e4f1e9` surface / `#6c9c80` border light; `#9bd8b4` / `#20362b` / `#5a8e6b` dark): Confirmation snackbars in `/admin`.
- **Warning** (`#795011` text / `#f5ecd9` surface / `#ac8a4b` border light; `#ebcd91` / `#3b311f` / `#a58c57` dark): Caution notices.
- **Danger** (`#ab2f45` text / `#f8e6eb` surface / `#c17587` border light; `#f2a9b7` / `#3b252e` / `#a4687b` dark): Validation errors, error input underlines, and failed-save snackbars.
- **Info** (`#245b9b` text / `#e4edf8` surface / `#7093bc` border light; `#a9cafa` / `#233248` / `#607fa8` dark): Neutral informational snackbars.

### Named Rules
**The Monochrome Ink Rule.** Interactive links and filled buttons rely on foreground/background ink inversion (`#111111` / `#fdfdfc` light; `#f4f4f2` / `#151515` dark) rather than chromatic fills. Accent color (`#315ddb` / `#9ab8ff`) appears solely for keyboard focus rings and selection handles.

## Typography

**Display Font:** `Inter` (local variable TTF `assets/fonts/inter/Inter.ttf`, sans-serif fallback)
**Body Font:** `Inter` (local variable TTF with dynamic `opsz` 14–32 and `wght` axes)
**Label/Mono Font:** `Inter` with `FontFeature.tabularFigures()` for numerals, years, and timestamps

**Character:** Quietly authoritative, Swiss-inspired sans-serif precision where subtle weight shifts (`400` vs `500`) and optical sizing (`opsz`) separate titles from descriptions without dramatic scale jumps on the index.

### Hierarchy
- **Display** (`600` weight, `30px` / `1.875rem`, `1.2` line-height, `-0.8px` tracking; also `24px` and `18px` display steps): Large editorial display headlines (`displayLarge` / `displayMedium` / `displaySmall`).
- **Headline** (`600` weight, `20px` / `1.25rem`, `1.35` line-height): Admin preview and general section headlines (`headlineMedium`).
- **Detail Article Title** (`500` weight, `20px` desktop / `18px` `<460px`, `1.3` line-height, `-0.15px` tracking): Entry titles at the top of `DetailScreen` / `EntryDetailView`.
- **Title** (`500` weight, `14px` / `0.875rem`, `20px` / `1.43` line-height, `-0.09px` tracking): Detail `SectionHeading` (sentence-cased) and index row titles (`titleMedium` / `bodyMedium` at `w500`).
- **Body** (`400` weight, `14px` / `0.875rem`, `20px` / `1.43` line-height; `15px` / `24px` for detail lead summaries): Bio paragraphs, inline index descriptions, and article prose constrained to a `550px`–`580px` measure (~65–75ch).
- **Body Small** (`400` weight, `12px` / `0.75rem`, `18px` / `1.5` line-height; `13px` override in search/filter and wrapped 2-column descriptions): Footer clock, secondary metadata lines, and quiet action links.
- **Label** (`500` weight, `12px`–`13px`, `17px`–`18px` line-height): Language toggles (`ID`/`EN` toggle `600` active vs `400` muted), `"On this page"` TOC header, and media kind tags (`11px` override on `"New"`/`"Baru"` index badges).

### Named Rules
**The Quiet Weight Rule.** Avoid heavy `700`/`800` weights and all-caps kickers on public surfaces; establish contrast between title and description using `500` (`textPrimary`) against `400` (`textMuted`), and normalize detail `SectionHeading` labels to sentence case.

**The Tabular Numeral Rule.** Every date range (`2024 – 2025`, `2022 – 2026`, `2026 – Present` / `2026 – Kini`) and live clock timestamp (`JakartaRealtimeFooter`) uses `FontFeature.tabularFigures()` so right-aligned columns remain vertically aligned.

## Layout

The public portfolio centers a narrow reading column (`maxWidth: 550px` on Home; `580px` on desktop Detail) with generous top air (`80px` desktop, `32px` mobile) and a `28px` vertical rhythm between sections (`36px` after the intro bio).

- **Home Index (`QuietEditorialHome`):**
  - Container `maxWidth: 550px`, centered with `24px` horizontal padding (`20px` when `< 350px`).
  - Vertical padding: `80px` top / `72px` bottom at `>= 640px`; `32px` top / `48px` bottom at `< 640px`.
  - **Two-Column Index Breakpoint (`>= 520px`):** Fixed `108px` left rail for category labels (`Work`, `Selected work`, `Skills`, `Elsewhere`) optically aligned with `6px` top padding, paired with an `Expanded` right content column. Below `520px`, category labels stack `8px` above the rows.
  - **Elsewhere Section:** Houses `Email`, `LinkedIn`, `Curriculum Vitae` / `CV`, and `Admin` index rows, followed by `quiet-contact-phone-actions` (`ContactBar`, `4px` top gap) when phone actions exist, keeping the intro bio action strip compact.
  - **Search & Filter Row:** Inline `TextField` + `MenuAnchor` filter sit side by side with a `12px` gap; below `330px` or when `14px` text scales past `20px`, they stack vertically.
- **Detail Article (`DetailScreen`):**
  - Below `1200px` (or when no TOC entries exist): centered `550px` column (`32px` horizontal padding, `24px` below `480px`), `← Index` link and horizontal wrapping `On this page` TOC above the article.
  - Desktop (`>= 1200px` with TOC): centered `580px` article column (`80px` top, `64px` bottom) paired with a fixed-left `200px` aside (`top: 70px`, `left: clamp(24px, viewportWidth - 1280px, 80px)`) containing `← Index` and a vertical anchor TOC.
- **Admin Workspace (`/admin`):**
  - Signed-out login screen mirrors the public centered `550px` column (`80px` top desktop, `32px` top / `24px` horizontal mobile).
  - Signed-in desktop (`>= 1200px`): `600px` left editor pane separated by a `1px` `borderSubtle` vertical rule + `Expanded` right Live Preview pane (`maxWidth: 800px` inside `48px` padding). Below `1200px`, editor fills viewport width.

## Elevation & Depth

This system is **flat by default**. `ThemeData`, `AppBarTheme`, `CardThemeData`, `DialogThemeData`, `PopupMenuThemeData`, `SnackBarThemeData`, and `ButtonStyle` all set `elevation: 0`, `shadowColor: Colors.transparent`, and `surfaceTintColor: Colors.transparent`.

Depth and hierarchy are communicated through three non-shadow mechanisms:
1. **Hairline Boundaries (`1px`):** `borderSubtle` (`#ebebea` / `#555550`) divides the header, search bar, media attachment rows, and admin panes.
2. **Paper-to-Surface Stepping:** Dialogs, filter menus, and `/admin` cards step one lightness level from `canvas` (`#fdfdfc` / `#151515`) to `surface` (`#ffffff` / `#202020`).
3. **Focus-Opacity Dimming:** Hovering or focusing a row in an index section keeps the active row at `1.0` opacity while dimming sibling rows in the same group to `0.45` opacity (`160ms easeOutCubic`, `Duration.zero` under `disableAnimations`).

### Shadow Vocabulary
- **Filter Popover Menu (`_ProjectsColumn` `MenuAnchor`):** `elevation: 6`, `shadowColor: textPrimary @ 12%` (`rgba(17, 17, 17, 0.12)`), `8px` radius, `1px` `borderSubtle` border — the sole elevated surface in the system, lifting filter options cleanly above project rows.

### Named Rules
**The Flat-By-Default Rule.** Surfaces never carry ambient drop shadows or Material surface tinting at rest; structural separation comes strictly from `1px` `borderSubtle` rules and tonal `canvas`/`surface` contrast.

## Shapes

Corner geometry is intentionally razor-minimal so rectangular typography and hairline rules dominate the page:
- **Sharp / Micro-Rounded Controls (`2px`):** All `FilledButton`, `ElevatedButton`, `OutlinedButton`, `TextButton`, `IconButton`, `Card`, `Chip`, `Dialog`, `SnackBar`, `Tooltip`, and admin `_editorialSurface` / `_editorialTag` containers use a `2px` border radius.
- **Focus Frame Radius (`3px`):** `_BenjiIndexRow` and `_MediaCard` render a `1.5px` `focus` (`#315ddb` / `#9ab8ff`) outline with a `3px` border radius when keyboard-focused.
- **Zero-Radius Rules & Modals (`0px`):** Underline text fields, `PopupMenuTheme` dropdowns, `ContactFormDialog` surface and fields, and `_MediaCard` image previews use `0px` sharp corners at rest.
- **Media & Popover Exceptions (`6px` / `8px`):** Project hero preview screenshots (`EntryDetailView`) use a `6px` radius with a `1px` `borderSubtle` frame; the project filter `MenuAnchor` uses an `8px` radius.

## Components

Every interactive control enforces a `44×44px` minimum hit target (`36×44px` on compact header `ID`/`EN` switches), disables Material splash/hover overlays (`NoSplash.splashFactory`, `Colors.transparent`), and uses `CupertinoIcons` mapped in `QuietEditorialIcons` (`13px`–`18px` line weight).

### Buttons
- **Shape:** Micro-rounded (`2px` radius) with zero elevation and zero splash.
- **Primary (`FilledButton` / `ElevatedButton`):** Inverted ink fill (`textPrimary` background, `canvas` text, `600` weight `13px`), `4px` base padding (`44×44px` min size), `borderSubtle` background when disabled.
- **Hover / Focus:** `1.5px` (`ButtonStyle`) to `2px` (`IconButton`, `SegmentedButton`) solid `focus` (`#315ddb` / `#9ab8ff`) border on focus.
- **Quiet Text Link (`QuietEditorialTheme.textLinkStyle`):** Transparent background, `textSecondary` at rest shifting to `textPrimary` with a `0.55px` underline on hover, focus, or press; left-aligned with `0px` padding inside a `44×44px` hit box.

### Chips
- **Style:** Minimal `2px` radius tag (`_editorialTag` in admin, `ChipThemeData` globally) with `surface` fill, `1px` `borderSubtle` outline, `4px 8px` padding, and `labelSmall` text. On public `EntryDetailView` details, tags render as plain `#tag` inline text without box borders.
- **State:** `selection` (`#e8e8e4` / `#474742`) background when selected in `ChipThemeData` or segmented controls.

### Cards / Containers
- **Corner Style:** `2px` radius (`_editorialSurface`, `CardThemeData`), `0px` (`ContactFormDialog`), or `3px` on focused `_MediaCard` rows.
- **Background:** `surface` (`#ffffff` / `#202020`), or `transparent` on `_MediaCard` attachment rows.
- **Shadow Strategy:** Flat (`elevation: 0`), framed by a `1px` `borderSubtle` border (or bottom `1px` rule on `_MediaCard` at rest, switching to a `1.5px` `focus` border when focused).
- **Media Deduplication:** `_MediaCard` suppresses remote `http`/`https` image thumbnails when `suppressNetworkImagePreview` is active alongside a local `previewAssetPath` screenshot.
- **Internal Padding:** `16px` (`MoruSpacing.lg`) on admin surfaces; `32px` (`MoruSpacing.xxl`) on modal dialogs; `10px` vertical padding on `_MediaCard` rows.

### Inputs / Fields
- **Style:** Public & theme default uses `UnderlineInputBorder` (`borderStrong` at rest, `10px` vertical padding); inline project search uses a borderless `13px` field over a shared `1px` `borderSubtle` section divider; `ContactFormDialog` uses `0px`-radius `1px` `borderSubtle` `OutlineInputBorder` without prefix icons.
- **Focus:** `2px` `focus` (`#315ddb` / `#9ab8ff`) underline or outline border.
- **Error / Disabled:** `danger.text` (`#ab2f45` / `#f2a9b7`) `1px`–`2px` underline border on validation error.

### Navigation
- **Header & Controls (`_BenjiHeader`):** Single-row identity name (`14px`, `500` weight) on the left; `ID` / `EN` language text buttons (`12px`, `600` selected vs `400` `textMuted`) and `16px` theme menu icon (`CupertinoIcons.circle_lefthalf_fill`) on the right. Seated above a `30px` stack containing a full-width `1px` `borderSubtle` divider and `WarrickDoodle`.
- **Detail Back & Anchor TOC (`_QuietDetailPage`):** `← Index` (`CupertinoIcons.chevron_left`) + `"On this page"` anchor links (`44×44px` min target, `textMuted` shifting to `textPrimary` on hover/focus, `180ms easeOutCubic` smooth scroll) positioned in a `200px` left aside on `>= 1200px` or stacked horizontally on narrower screens. TOC labels match `EntryDetailView` section headings verbatim (`Media, dokumen dan link`, `Hasil / outcomes`, `Skill / tools terkait` in ID; `Media, documents and links`, `Outcomes`, `Related skills / tools` in EN).

### Signature Components
- **Two-Column Index Row (`_BenjiIndexRow`):** Single-stop `InkWell` focus target (`5px` vertical, `2px` horizontal padding) wrapped in a `3px`-radius `1.5px` border that highlights with `tokens.focus` (`#315ddb` / `#9ab8ff`) on keyboard focus. Measures `trailingWidth + 12` before calling `fitsInline()` so `Title, description` renders inline (`500` title + `400` muted description) only when it cleanly fits beside the trailing year, and automatically wraps into a stacked layout when narrow. Supports `└ ` tree indentation for nested sub-items, an `11px` muted `"New"`/`"Baru"` text badge, and right-aligned tabular-numeral dates (formatting `- Present` periods as `2026 – Present` / `2026 – Kini`, and stacking below `< 260px` or `< 360px` at large text scale). Sibling rows dim to `0.45` opacity (`160ms easeOutCubic`) when another row in the section is hovered or focused.
- **`WarrickDoodle`:** `32×34px` `CustomPaint` line-art character (`1.15px` rounded stroke in `textPrimary`, `canvas` fill) standing flush on the header's bottom hairline rule (`right: 0, bottom: 0`), playing a `1600ms` single-cycle entrance sway and blink disabled when `MediaQuery.disableAnimationsOf` is true.
- **`JakartaRealtimeFooter`:** `48px` × `1px` `borderSubtle` short rule followed by a `12px` `textMuted` tabular-numeral clock (`Asia/Jakarta` UTC+7, updated every minute, `am/pm` in EN and `WIB` in ID).

## Do's and Don'ts

### Do:
- **Do** use `QuietEditorialTokens.of(context)` and `QuietEditorialTheme.withWeight(...)` so typography optical sizing (`opsz`) and dark/light tokens stay synchronized.
- **Do** keep public portfolio content within the `550px` (`QuietEditorialHome`) or `580px` (`_QuietDetailPage`) reading column with `28px` section spacing.
- **Do** enforce `44×44px` minimum interactive targets (`36×44px` compact language switches) and `NoSplash.splashFactory` on all buttons and links.
- **Do** apply `FontFeature.tabularFigures()` to every year range, date column, and live clock readout.
- **Do** respect `MediaQuery.disableAnimationsOf(context)` on all transitions, rotations, opacity fades, and `WarrickDoodle` painting.

### Don't:
- **Don't** wrap public index rows in cards, borders, pill chips, or drop shadows; let spacing, `500`/`400` weights, and `0.45` sibling dimming create hierarchy.
- **Don't** apply `#315ddb` / `#9ab8ff` as a decorative background, button fill, or badge color; reserve it strictly for keyboard focus and selection handles.
- **Don't** introduce heavy `700`/`800` display weights, all-caps eyebrows, or high-radius (`14px`–`28px`) legacy Moru/Material containers onto Quiet Editorial views.
- **Don't** render raw Material `Icons.*` on public editorial surfaces when an equivalent exists in `QuietEditorialIcons` (`CupertinoIcons`).
