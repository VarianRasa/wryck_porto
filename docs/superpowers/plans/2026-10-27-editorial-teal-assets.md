# Editorial Teal Assets Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use `executing-plans` for native production, or `subagent-driven-development` if the user explicitly chooses delegated execution. Track each step below.

**Goal:** Produce the approved editorial-teal asset pack without editing application UI/code.

**Architecture:** Derive photographic assets from the existing portrait through local Photocraft operations. Produce reusable vector elements in a separate Figcraft document and a separate Effectcraft motion preview; preserve editable sources and export files to an isolated asset folder.

**Tech Stack:** Photocraft MCP, Figcraft MCP, Effectcraft MCP, existing local image assets. No dependency installation or external generative service.

**Spec:** `docs/superpowers/specs/2026-10-27-editorial-teal-assets-design.md`

## Global Constraints

- Output root: `assets/redesign/editorial_teal/`.
- Palette: charcoal `#172321`, off-white `#F3F0E7`, teal `#0F766E`, mint `#5EEAD4` on dark surfaces.
- Preserve facial identity, hair, clothing, proportions, and original files.
- No changes to application code, dependency manifests, Firebase, or deployment.
- No invented logo/signature, project covers, or 3D face.
- Do not overwrite other open design documents or compositions.
- Keep sources editable; record actual formats/dimensions in the manifest.
- No commits unless separately requested.

## Review Focus

1. White shirt/skin near a white background: remove the background without erasing subject pixels.
2. Fine dark hair: inspect edges against both chosen backgrounds rather than only on transparency.
3. Aligned layers: color, monochrome, and line art must share registration and natural proportions.
4. Motion-disabled presentation: ship a static final composition alongside the motion reference.
5. Future reuse: verify output files and editable sources exist; label drafts and deferred assets honestly.

---

### Task 1: Portrait assets

**Files:**
- Read only: `assets/images/profile_portrait.png`, `assets/images/profile_line_art.png`.
- Create under `assets/redesign/editorial_teal/portraits/` and `sources/`.
- Create verification previews under `assets/redesign/editorial_teal/previews/`.

**Interfaces:**
- Consumes: original portrait and approved palette.
- Produces: registered transparent color/monochrome portraits; light/dark line-art variants; desktop/mobile crops; editable local photographic source.

- [ ] Inspect the relevant Photocraft command schemas for opening, masking, adjustments, resizing/cropping, previewing, saving, and exporting.
- [ ] Open the original as a new working document, preserve a source layer, and create a non-destructive subject mask.
- [ ] Preview the mask against charcoal and off-white; correct hair/shirt/edge defects before accepting the cutout.
- [ ] Derive monochrome and cleaned line art without changing identity or registration. Treat unusable output as a draft rather than claiming success.
- [ ] Export the registered assets plus separate desktop/mobile crops; retain the editable source and record dimensions without claiming upscale adds detail.
- [ ] Inspect actual image exports and confirm original file hashes remain unchanged.

### Task 2: Vector elements and asset sheet

**Files:**
- Create under `assets/redesign/editorial_teal/vectors/`, `sources/`, and `previews/`.

**Interfaces:**
- Consumes: approved palette and verified portrait exports.
- Produces: landscape/portrait gallery frames, reveal mask, underline/loop accents, an editable vector asset sheet and a raster overview.

- [ ] Inspect Figcraft commands for a separate document, vector nodes, text, image placement, save, and export.
- [ ] Create a separate named document; do not modify another user's design.
- [ ] Build minimal content-specific frames/masks and abstract accents; use no fake personal signature or new logo.
- [ ] Compose an asset sheet showing real exports on light/dark backgrounds, dimensions, intended use, and draft status if needed.
- [ ] Export SVG elements and the overview, save the editable source, and inspect the rendered output and SVG geometry.

### Task 3: Motion reference and handoff

**Files:**
- Create under `assets/redesign/editorial_teal/motion/`, `sources/`, and `previews/`.
- Create `assets/redesign/editorial_teal/manifest.json` and `README.md`.

**Interfaces:**
- Consumes: registered portrait/line-art exports and approved palette.
- Produces: short rendered motion reference, static fallback, editable motion source, timing notes, file manifest and usage guide.

- [ ] Inspect Effectcraft project/command/render schemas; create a separate project without discarding existing work.
- [ ] Compose a short line-art-to-portrait transition with aligned layers; use deliberate easing and no scroll-interactivity claim.
- [ ] Save the editable motion project, render a supported web preview format, and export a final static frame.
- [ ] Inspect early/middle/late frames and playback when available; verify timing, final hold, framing, and no flashing.
- [ ] Record actual file paths, formats, dimensions, timing, source provenance, and deferred cover/3D work in the manifest and README.
- [ ] Verify all manifest paths, media metadata, source hashes, and repository diff. Do not run Flutter tests for this isolated asset-only change or claim runtime integration has been tested.
- [ ] Request one bounded independent review of the asset pack if native execution is chosen; resolve actionable findings before handoff.

## Execution recommendation

Native execution is recommended: the tasks share graphic-editor session state and tightly coupled image alignment. Keep one writer and avoid multiple agents controlling the same editor.
