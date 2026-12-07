# Editorial Teal Asset Pack

Status: exported for design review. Not integrated into Flutter.

Approved specification: `docs/superpowers/specs/2026-10-27-editorial-teal-assets-design.md`.

Original profile images are read-only sources. Output files and editable documents belong under this folder. This pack is not registered in the Flutter app.

## Files

- `portraits/portrait-color.png` and `portrait-monochrome.png`: registered 1086 × 1448 transparent PNGs.
- `portraits/line-art-dark.png`: charcoal contour for light surfaces. `line-art-light.png`: off-white contour for charcoal surfaces. Both share the full portrait canvas.
- `portraits/portrait-desktop.png`: 1086 × 1288, cropped at `(0,160)`.
- `portraits/portrait-mobile.png`: 840 × 1260, cropped at `(123,160)`. Neither crop is upscaled.
- `vectors/`: 960 × 600 landscape frame, 600 × 800 portrait frame, 960 × 900 reveal shape, underline and loop accents. Frames have transparent centers. The white reveal SVG is mask geometry, not a ready-made Flutter clip or animation.
- `motion/portrait-reveal.webm`: silent VP9 reference, 1440 × 900, 24 fps, 6 seconds. Hold line art until 0.7 s, ease the aligned opacity crossfade until 2.3 s, then hold the photograph until 6 s. This is not a scroll-linked implementation; do not loop by default.
- `motion/static-fallback.png`: final composition for reduced motion, loading failure, or static use.
- `previews/asset-sheet.png`: overview. `verification-contact-sheet.png`: crops, monochrome, contour and early/middle/late motion frames.
- `previews/encoded-*.png`: frames decoded from the exported WebM, not merely the source timeline.
- `sources/`: native `.pcraft`, `.figcraft`, and `.ecproj` documents. `portrait-master.pcraft` retains its subject mask; `portrait-color.pcraft` includes the defringed export layer. `portrait-master-draft.pcraft` is superseded, not a separate accepted asset.
- `manifest.json`: file sizes, hashes, dimensions, provenance, crop coordinates and verification limits.

## Provenance and limits

All photographic and contour exports derive locally from `assets/images/profile_portrait.png`. The original line-art file was inspected as reference, but the cleaner contour was derived from the photograph using 2 px Gaussian blur, Find Edges and threshold 220. No external generative service received the photograph. No face, clothing, or body reconstruction was used.

The cutout uses a background selection with manual collar protection, a 2 px contraction, 0.6 px feather and a 2 px defringe on the export copy. Bright strands at the crown remain source highlights. Reinspect at the intended display size before integration.

The motion project references the portrait PNGs on disk. When moving the pack to another machine, relink missing footage to `portraits/`. Georgia is used for readable editorial labels, not as a newly licensed or bundled font.

## Verification

- Both original SHA256 hashes match the recorded values.
- All six portrait variants contain transparent and opaque samples. Color and monochrome have matching sampled alpha coverage; dark/light contour coverage matches.
- Central facial rectangle `(400,450,250,330)`: all 82,500 pixels match the original color photograph exactly. This check does not assert that antialiased silhouette pixels are unchanged.
- Color cutout inspected on charcoal and off-white; crops and monochrome inspected in the contact sheet.
- WebM rendered successfully and reimported as 1440 × 900, 6-second video. Decoded frames at 0, 1.5 and 5.5 seconds were exported. Video-player playback was attempted, but browser launch timed out; smooth playback is not certified.
- FigCraft source reopened without warnings. EffectCraft source reopened with five layers and no missing-media warnings.
- PhotoCraft files saved without warnings. Reopening was blocked by its source-only read root; no permissions were expanded to bypass this. Native reopening remains unverified.
- Flutter tests/build were not run because application code and `pubspec.yaml` were not changed.

## Design checks

Reading: editorial portfolio asset studies for portfolio visitors, with a photograph-led focal point. ENERGY 3 / RHYTHM 3 / MOTION 2 applies to the intended redesign direction, not an assertion that these static files implement a responsive UI.

- Hard gate PASS for asset scope: explicit production approval, real source photograph and name, no invented projects, logos, signatures, testimonials or statistics. UI interactions, keyboard states and responsive app behavior are not part of this pack and remain untested.
- Purpose gate PASS: the charcoal/off-white pairing tests silhouette edges; teal frames organize future real project images; abstract marks support editorial emphasis, not personal authentication.
- Visual hierarchy PASS: the source portrait remains the focal point; the asset sheet separates photographic, contour and vector studies with whitespace. Georgia gives labels an editorial voice; no decorative grid, glow or fake product screenshot is used.
- Motion scope PASS: one registered line-art-to-photo transition, fixed framing, a 3.7-second final hold and a separate static fallback. Source-frame inspection is recorded separately from video-player playback.

Project covers remain deferred until real screenshots are selected. A 3D facial model, application redesign, dependency changes, deployment and commits are not included.
