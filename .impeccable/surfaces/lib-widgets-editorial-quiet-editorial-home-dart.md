---
version: 2
slug: "lib-widgets-editorial-quiet-editorial-home-dart"
primary_target: "lib/widgets/editorial/quiet_editorial_home.dart"
related_targets: ["lib/screens/home_screen.dart","lib/screens/detail_screen.dart","lib/widgets/entry_detail_view.dart","lib/screens/edit_panel_screen.dart"]
---

# Benji.org-aligned Flutter portfolio redesign

## Scope

Public portfolio home (`QuietEditorialHome`), project & background detail routes (`DetailScreen`, `EntryDetailView`), and `/admin` (`EditPanelScreen`) styling in Flutter Web. Mode: Experience for public portfolio; Operate for `/admin`.

## Audience and success

Recruiters, hiring managers, and collaborators evaluating Muhammad Varian Warrick's background, real projects, and contact/CV options. Success means visitors immediately scan experience, projects, skills, and links in one calm editorial index, inspect project screenshots and details, and reach contact/CV actions without friction.

## Product truth and constraints

Keep all CV-backed facts, real project records, existing slugs, named routes (`/`, `/projects/:slug`, `/detail/:slug`, `/admin`), `PortfolioController` / Firebase contracts, search/filter, ID/EN switching, light/dark/system themes, contact form + CV PDF preview, attachment previews, and `/admin` workflows. Preserve all pre-existing dirty/untracked files. Do not modify Firestore data, deploy, or commit.

## Direction contract

- **THESIS:** Replace card chrome, floating sidebars, and stacked section clutter with the live 2026 `benji.org` two-column editorial index: a quiet name + hairline rule + doodle header, left-rail category labels (`96px`), and scannable single-line/wrapped rows where typography and spacing establish all hierarchy.
- **OWN-WORLD:** Near-white `#FDFDFC` / charcoal `#151515` paper grounds, `#111111` / `#F4F4F2` primary ink, `#5E5E5E` / `#A8A8A4` muted secondary ink, `#EBEBEA` / `#343431` 1px hairline rules, `#315DDB` / `#9AB8FF` keyboard focus rings, and local `Inter` variable font (`14px/20px` body, tabular numerals).
- **STORY:** Visitors arrive at a calm index showing Muhammad Varian Warrick's bio, `Work`, `Projects` (with live web screenshots inside details), `Skills`, and `Elsewhere` contact links, filter/search projects quietly when needed, and read each project like an editorial article with `← Index` and section TOC.
- **FIRST VIEWPORT:** Desktop (`1440px`): centered `550px` reading column starting `80px` from top; name on left, quiet ID/EN/theme/search triggers on right, `1px` hairline rule with `WarrickDoodle` resting on the right edge, concise 1-2 paragraph bio, then the `Work` and `Projects` 2-column index grid visible immediately above the fold. Mobile (`390px`): `24px` horizontal padding, single-column stacked category headings, wrapped descriptions and right-aligned dates with zero horizontal overflow.
- **FORM:** Code-led Flutter implementation pinned directly to live `https://benji.org/` (1 of 1 pinned direction; `seed:96a93ba6d1de9672`; user explicitly requested: `"terinspirasi dari website berikut https://benji.org/ kalau bisa disamakan desainnya boleh diredesain agar sama"` and confirmed `"(Recommended) Redesign to match the latest live benji.org layout (2-column index grid, minimal hairline header + doodle, crisp detail pages) while preserving all features"`).
- **FINISH:** unreviewed and undocumented is unfinished; this build ends with the finish review, the verdict, DESIGN.md, and every shipping raster carrying its provenance
