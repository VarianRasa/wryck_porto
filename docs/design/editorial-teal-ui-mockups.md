# Editorial teal UI mockups

Date: 2026-10-27.
Status: static visual drafts awaiting user feedback, not an approved implementation specification.

## Follow-up: studi portrait 2.5D

Pengguna menyetujui eksekusi versi 2.5D terlebih dahulu. Prototipe interaktif terpisah tersedia di `assets/redesign/editorial_teal/depth-study/`; lihat README di folder tersebut untuk menjalankan preview, sumber editable, batas teknik, dan bukti verifikasi.

Studi ini memakai cutout asli dan depth map SVG artistik lokal, bukan model kepala penuh atau hasil pemindaian wajah. Tidak ada unggahan foto, instalasi paket, perluasan izin MCP, perubahan kode Flutter, atau deploy. Persetujuan memulai prototipe bukan persetujuan final atas mockup v2 maupun integrasi aplikasi.

## Current revision

Revision 01 was not accepted as sufficiently close to the studied Lando composition. The user requested a closer visual relationship rather than proceeding to the full specification.

Revision 02 is the current proposal:

- Portrait centered and enlarged to dominate the opening viewport, matching the reference's hierarchy rather than the earlier two-column introduction.
- Compact identity/CV/menu controls and side metadata defer to the portrait. On mobile, the face occupies the opening composition without gesture locking.
- Oversized `VARIAN WARRICK` follows the hero as a separate identity moment. It is not hidden behind the photograph.
- Bold sans takes the primary role in the identity, menu, project names and headings; serif is now a supporting editorial voice.
- Teal/charcoal project panels retain explicitly labeled screenshot placeholders. They do not claim to reproduce actual product screens.
- No copied topographic background, racing metadata, signature or fake 3D wireframe was added. The reference's non-portfolio content is not transplanted.

Revision 02 files use `ui-v2-` instead of `ui-`; the original draft exports remain available for comparison. Current review board: `assets/redesign/editorial_teal/previews/ui-v2-review-board.png`. Current editable source: `assets/redesign/editorial_teal/sources/ui-redesign-v2.figcraft`.

The v2 preview inventory has the same eleven screens as v1, plus its own comparison board. Mobile hero metadata was moved below the portrait to avoid overlaying the face. The large desktop image is a UI framing/scaling choice, not a higher-resolution photographic source.

Revision 02 checks: 168 visible text layers inspected; no text bounds outside their containing frames. Hero and full desktop export inspected visually, including the review board's mobile hero. Runtime interaction/motion remains unimplemented. The original v1 geometry result below is historical, not the current count.

## Direction and provenance

The user requested a complete Flutter portfolio redesign using the studied Lando Norris site's visual language, adapted to their own content and assets. This replaces the old tab-first presentation rather than merely recoloring it. Preserve existing capabilities, not necessarily their current placement.

Audience: recruiters and prospective clients. The latest user-provided CV, `CV_UI_UX_Product Designer_Muhammad Varian Warrick.pdf`, supplies the proposed UI/UX and Product Design emphasis. The PDF was read locally, not uploaded or copied into the public app. Phone/email and other CV contact details are not reproduced in these drafts.

Palette: charcoal #172321, off-white #F3F0E7, teal #0F766E, mint #5EEAD4 on dark surfaces.

Design read: photograph-led editorial portfolio, ENERGY 3 / RHYTHM 3 / MOTION 2. These are proposed design values, not proof of implemented motion.

Lando-derived principles: dominant portrait, strong scale contrasts, sans/serif interplay, fullscreen navigation, varied work compositions, deliberate whitespace and coordinated motion. No Lando photograph, wordmark, signature, font file, helmet, race data or code is reused.

## Preview inventory

Root: `assets/redesign/editorial_teal/previews/`.

| File | Size | Purpose |
|---|---|---|
| ui-review-board.png | 1500 × 980 | Desktop/mobile hero comparison |
| ui-hero-desktop.png | 1440 × 900 | Light hero |
| ui-hero-dark.png | 1440 × 900 | Dark hero study |
| ui-home-desktop.png | 1440 × 3480 | Full editorial homepage draft |
| ui-home-mobile.png | 390 × 3300 | Vertical mobile homepage draft |
| ui-menu-desktop.png | 1440 × 900 | Fullscreen navigation with owned contour art |
| ui-menu-mobile.png | 390 × 844 | Touch-oriented fullscreen navigation |
| ui-projects-desktop.png | 1440 × 1600 | Project index, search and categories |
| ui-projects-mobile.png | 390 × 1840 | Mobile project index |
| ui-project-desktop.png | 1440 × 2200 | Smart Employee case-study hierarchy |
| ui-project-mobile.png | 390 × 2450 | Mobile case-study hierarchy |
| ui-admin-desktop.png | 1440 × 1000 | Functional editorial admin styling |

Editable source: `assets/redesign/editorial_teal/sources/ui-redesign-draft.figcraft`. It is a separate document from the asset sheet. The source was saved and reopened successfully.

## Composition decisions

- Full name in the header supplies unambiguous identity. The enlarged first name beneath the portrait is a secondary editorial element; overlap with the portrait is intentional.
- Bold sans makes professional focus immediately scannable; serif provides contrast in the identity, narrative and project titles. Arial and Georgia are mockup font choices, not approval to download or redistribute new fonts. Final Flutter typography and fallback behavior require a separate decision.
- The homepage moves from identity to approach, selected work, profile/experience summary and contact. Full details remain available through navigation and the project index.
- Smart Employee, Varian and Var are proposed first-story projects, based on the latest CV. This is not a change to saved featured-project configuration.
- Project-image panels explicitly say the real screenshot has not been selected. They are composition placeholders, not fabricated product UI or final cover art. Public-safe screenshots and case-study artifacts are still needed.
- The project index uses rows because visitors need to scan titles and categories. It does not turn every project into an identical decorative card.
- Mobile is vertically composed; it has no horizontal scroll capture, hover-only information or gesture lock.
- Admin prioritizes bilingual fields, featured ordering, saving and preview rather than ornamental motion or invented dashboard statistics. The displayed state is a mockup, not an authenticated session or successful save.

## Behavior to specify after visual feedback

No interaction in a PNG is implemented or tested.

- Keep `/projects/<slug>`, `/detail/<slug>` and `/admin` compatible. Reorganize navigation without changing identity keys or data serialization.
- Preserve search/filter semantics and every existing project, including those not pictured in the selected-work draft.
- Preserve ID/EN fallback content and system/light/dark theme selection. Full English and dark-mode screens are not all drawn yet.
- Preserve CV preview, contact form, email copy, LinkedIn and attachment preview with external-open fallback.
- Preserve admin authentication, all editing modes, upload validation, confirmations and message loading/error/empty states. Do not claim the existing no-op “mark all read” action works.
- Preserve content absent from the short mockup: skills, currently exploring, certifications, qualifications, education, volunteering, career details, attachments and quote behavior. Final placement and reduced-motion treatment must be specified, not silently removed.
- Hero: use the owned registered contour/portrait layers, not a looping video as the only content. A one-shot reveal and optional restrained pointer response are proposals. Keep readable content independent of animation.
- Menu: propose a bounded reveal, focus containment, Escape dismissal, focus return and no hidden focus targets.
- Work gallery: varied desktop composition; any scroll-linked horizontal treatment remains an implementation proposal and needs a focused prototype. Mobile stays vertical.
- Reduced motion: static portrait, no scroll/pointer choreography, immediate state changes where needed. The existing motion helper is the starting point; incomplete coverage is not a reason to omit it.
- Loading/error/empty states, contact/CV preview, admin mobile, complete theme/localization variants and 200% zoom require detailed design before implementation.

## Scope and unresolved content

The CV and bundled portfolio differ in educational start month and in Var naming/role emphasis. Use the latest CV as the proposed public-facing source, but preserve project slugs and ask before replacing published data or the served CV PDF.

For Var and Varian, describe product definition, user flows and direction/evaluation of AI-assisted implementation accurately. Do not imply all code was written manually or invent usability metrics.

No application code, pubspec.yaml, Firebase data/rules, deployed CV, dependencies, deployment or commits were changed.

## Static-design delivery checks

- Hard gate PASS for mockup scope: owned portrait and real project names; explicit media placeholders; no invented metrics, logos, signatures or testimonials.
- Purpose gate PASS: written reasons for color, typography, portrait overlap, spacing, work hierarchy and admin form layout.
- Liveliness PASS for static composition: one portrait-led focal point, contrasted typography, deliberate accent, structural whitespace and varied work presentation. Motion is a proposal, not a verified property of a PNG.
- Geometry PASS: inspected 169 text layers in the final FigCraft document; no text bounds outside their containing frames after corrections. Intentional subject-image clipping is not text overflow.
- Runtime checks NOT APPLICABLE to static mockups: buttons, keyboard behavior, semantics, scrolling, theme changes and reduced motion must be implemented and tested later. No Flutter build or test was run for these design-only files.

Next step: user feedback on the visual direction, then a full written design specification for approval. Mockup approval does not authorize deployment, backend changes or overwriting unrelated work.
