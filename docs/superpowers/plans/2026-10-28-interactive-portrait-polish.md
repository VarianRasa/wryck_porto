# Interactive portrait polish implementation plan

**Goal:** Create a smooth splash-to-portrait opening with a liquid silhouette that responds to pointer and touch and moves gently when idle.

**Architecture:** Extend the existing Flutter splash and portrait renderer rather than adding another rendering stack. The portrait remains visible through a static fallback when WebGL or motion is unavailable. Adapt the established editorial design system rather than copying the reference site's assets or implementation.

**Tech stack:** Flutter, Dart, existing JavaScript and WebGL portrait renderer.

**Spec:** `docs/superpowers/specs/2026-10-28-landonorris-fidelity-redesign-design.md`, with the user's subsequently approved interaction: pointer and touch reshape the silhouette; idle liquid gradually reveals it.

## Global constraints

- Preserve the working tree and all portfolio features, content, routes, themes, languages and admin access.
- Use existing owner photographs and assets; do not copy reference branding, assets or code.
- No new dependencies, Firebase changes, deploy or commit without approval.
- Respect reduced motion and preserve a usable static fallback.

## Review focus

- Touch interaction does not prevent normal page scrolling.
- The portrait remains visible when WebGL fails or animations are disabled.
- Idle motion stops when the page is hidden or the portrait is offscreen.
- Splash dismissal and keyboard access remain available during loading and failure.
- Large text and narrow screens retain readable content and controls.

## Task 1: Establish the existing behavior

**Files:** `web/portrait/liquid.js`, `web/portrait/renderer.js`, `lib/widgets/editorial/editorial_hero.dart`, `lib/widgets/editorial/editorial_home.dart`, existing portrait tests.

- [ ] Inspect existing state, coordinate mapping, pointer and touch handlers, splash timing, and fallback behavior.
- [ ] Run the existing portrait and splash tests. Capture desktop and mobile baseline screenshots and record any browser or WebGL limitations.
- [ ] Identify the smallest change that produces silhouette deformation rather than only a decorative overlay.

## Task 2: Liquid silhouette interaction

**Files:** `web/portrait/liquid.js`, `web/portrait/renderer.js`, relevant portrait tests.

- [ ] Add a failing behavioral test for idle reveal and pointer or touch deformation, with reduced motion and failure fallback cases.
- [ ] Implement the shared field and mask changes with bounded deformation. Preserve the existing portrait, outfit controls and fallback.
- [ ] Run the focused tests and verify mouse, touch, idle and offscreen behavior in a browser.

## Task 3: Splash and coordinated entry

**Files:** `lib/widgets/editorial/editorial_home.dart`, `lib/widgets/editorial/editorial_hero.dart`, `test/editorial_home_test.dart`.

- [ ] Add failing tests for splash dismissal, reduced motion, and the hero remaining accessible after entry.
- [ ] Refine the existing splash and hero transition. Keep the skip control and static reduced-motion behavior.
- [ ] Run the focused widget tests and verify the opening visually on desktop and mobile.

## Task 4: Design and accessibility polish

**Files:** affected editorial widgets and theme, existing layout tests, `lib/widgets/link_preview_dialog.dart` if the previously observed low-contrast preview is confirmed.

- [ ] Audit typography, color contrast, spacing and motion across the existing page against the stored reference study. Keep distinct section compositions and existing functionality.
- [ ] Add focused regression tests before each behavioral or contrast fix. Correct the reported dark preview text if reproduced.
- [ ] Verify desktop and mobile layouts, mouse, touch, keyboard focus, reduced motion, loading and failure states.
- [ ] Run `flutter analyze --no-pub` and `flutter test --no-pub`. Report any checks that cannot be completed.
