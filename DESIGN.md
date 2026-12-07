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

<!-- impeccable:design-map -->
Name: Muhammad Varian Warrick Portfolio
Colors: primary: focus #315ddb; neutral: canvas #fdfdfc; status: success-text #216447; primary: focus-dark #9ab8ff; neutral: canvas-dark #151515; neutral: surface #ffffff (+28 more in the sidecar)
Fonts: Inter (display, headline, detail-title, title, body, body-sm, label)
Spacing: xs 4px, sm 8px, md 12px, lg 16px, xl 24px, 2xl 28px, 3xl 36px, 4xl 80px
Radius: none 0px, xs 2px, focus 3px, sm 6px, md 8px
North Star: "The Quiet Editorial Index"
Rules:
- The Monochrome Ink Rule. Interactive links and filled buttons rely on foreground/background ink inversion (`#111111` / `#fdfdfc` light; `#f4f4f2` / `#151515` dark) rather than chromatic fills.
- The Quiet Weight Rule. Avoid heavy `700`/`800` weights and all-caps kickers on public surfaces; establish contrast between title and description using `500` (`textPrimary`) against `400` (`textMuted`), and normalize detail `SectionHeading` labels to sentence case.
- The Tabular Numeral Rule. Every date range (`2024 – 2025`, `2022 – 2026`, `2026 – Present` / `2026 – Kini`) and live clock timestamp (`JakartaRealtimeFooter`) uses `FontFeature.tabularFigures()` so right-aligned columns remain vertically aligned.
- The Flat-By-Default Rule. Surfaces never carry ambient drop shadows or Material surface tinting at rest; structural separation comes strictly from `1px` `borderSubtle` rules and tonal `canvas`/`surface` contrast.
Elevation:
- Filter Popover Menu (`_ProjectsColumn` `MenuAnchor`): elevation: 6
Don't:
- Don't wrap public index rows in cards, borders, pill chips, or drop shadows; let spacing, `500`/`400` weights, and `0.45` sibling dimming create hierarchy.
- Don't apply `#315ddb` / `#9ab8ff` as a decorative background, button fill, or badge color; reserve it strictly for keyboard focus and selection handles.
- Don't introduce heavy `700`/`800` display weights, all-caps eyebrows, or high-radius (`14px`–`28px`) legacy Moru/Material containers onto Quiet Editorial views.
- Don't render raw Material `Icons.*` on public editorial surfaces when an equivalent exists in `QuietEditorialIcons` (`CupertinoIcons`).
Map: assets/fonts/inter/Inter.ttf
Full: .impeccable/design-full.md (read a section when you need its detail)
