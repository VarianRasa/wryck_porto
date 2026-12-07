# Execution ledger: editorial portfolio

Plan: `2026-10-27-editorial-portfolio-redesign.md`.
Spec approved and inline execution chosen by user.

## Setup

- Branch `redesign/editorial-portfolio` created without commit; all existing user changes retained.
- Baseline: `flutter analyze --no-pub`, exit 0, no issues; `flutter test --no-pub`, exit 0, 66 passed.
- No isolated checkout: current dirty working tree contains essential user work and prototype assets. New branch isolates future history without stashing/copying user files. Cost: files remain in the same working directory.
- No commits, workspace deletion or scripted Bash task wrappers: explicit project constraints and Windows PowerShell take precedence. This durable ledger tracks the approved plan instead.
- Shared interfaces: theme scope feeds home/detail; shell defaults preserve admin; hero widget feeds editorial home; controller getters remain unchanged. No conflicting signatures found.

## Implementation status

Approved public scope is implemented: editorial home, all public tabs and detail, contact/CV/preview flows, search/filter, ID/EN, light/dark themes, local portrait renderer, and a Moru-styled admin route. Existing portfolio data, Firebase contracts, deep-link shapes and working-tree changes were preserved. No package was added, no contact was submitted, no admin login/save/upload was attempted, and no external attachment was opened.

QA found and fixed two issues:

- Returning to Home from Career left the visible portrait's liquid canvas hidden as `offscreen` until reload. The renderer and liquid overlay now share viewport visibility, with a bounds check during resize. A desktop route cycle after that code change returned `data-liquid="active"` with the canvas visible.
- Light-theme control outlines were `#8b9c94` on `#F3F0E7` (2.53:1). The light outline token is now `#73837B` (3.50:1); dark `#637B75` on `#172321` is 3.56:1. The theme test asserts both outline tokens.

## Latest automated verification

- `flutter test --no-pub`: exit 0, 87 passed.
- `flutter analyze --no-pub`: exit 0, no issues.
- `dart format --output=none --set-exit-if-changed lib/theme/editorial_theme.dart test/editorial_theme_test.dart`: exit 0, no changes.
- `node --check web/portrait/renderer.js` and `node --check web/portrait/liquid.js`: exit 0.
- `flutter build web --release --no-pub --output build/editorial-validation`: exit 0.
- Earlier `git diff --check`: exit 0 with only existing LF/CRLF warnings. Rerun after this ledger edit.

## Browser evidence

Local release smoke ran at 1904×929 before the final outline-token-only rebuild. The page title was `Muhammad Varian Warrick Portfolio`; the renderer reported WebGL and active liquid. After switching Career → Home twice, the portrait canvas remained visible and reported `data-liquid="active"`. Clicking Career also removed the home renderer while that tab was active.

Recorded interactions on that build:

- Menu opens/closes; Home, Skills, Work, About and Career tabs render.
- Light/dark and ID/EN toggles change theme/copy.
- Search with a no-match query, clear/reset, and UI/UX project filter were exercised.
- A project opened its detail view and Back returned to the portfolio.
- CV preview modal and contact dialog opened/closed. Neither original attachment links nor external destinations were followed; the contact form was not submitted.
- Panel Admin opened `#/admin` in the existing Moru login screen; Back returned Home. No credentials were entered.

The last build completed, but the browser automation session then returned `SessionManager not initialized`. Therefore the final outline-token build did not get a second browser click-through. Browser console/network inspection was unavailable throughout. No browser keyboard-only pass was recorded; Escape/focus behavior is covered by Flutter widget tests.

The loopback server log showed local app/runtime assets returning HTTP 200 or 304. This confirms those local requests only; it is not a browser DevTools audit and says nothing about external requests or JavaScript console errors.

Mobile browser QA remains unverified. Flutter widget tests passed at 320×568, 390×844, 760×667, 1024×600 and 1440×900, plus 200% text scale. Maestro listed only a disconnected Chromium target; the separate browser launch attempts timed out. No screen-reader, Safari/iOS, physical-device or context-loss browser pass was recorded.

Follow-up browser recovery attempt on 2026-10-27:

- `browser-use` accepted navigation to `about:blank` and the loopback build URL, but state, screenshot and HTML requests failed with `SessionManager not initialized`; its tab list was empty.
- Camoufox could not fetch the loopback build (`fetch failed`). Windows desktop inspection returned `USER_CONTROL`; `ControlStatus` reported strict policy with the user owning control, so no further desktop interaction was attempted.
- A temporary Python server served the built files on `127.0.0.1:8765` (PID 42320) and was stopped after the attempt. No screenshot, route cycle, mobile, keyboard, console or browser network evidence was obtained. Delivery Gate remains not passed.

## One-page revision verification

- The public portfolio now uses a single scroll page with menu anchor navigation and an animated supplied logo splash. The responsive dropdown width issue was fixed with `isExpanded: true`; the home-screen exploration chips wrap to two lines and ellipsize.
- `flutter test --no-pub --reporter compact`: exit 0, 89 passed.
- `flutter analyze --no-pub`: exit 0, no issues.
- `dart format --output=none --set-exit-if-changed lib/widgets/editorial/editorial_home.dart lib/screens/home_screen.dart test/editorial_home_test.dart test/widget_test.dart test/mobile_layout_test.dart`: exit 0, 5 files checked, 0 changed.
- `git diff --check`: exit 0. Git emitted only existing LF-to-CRLF working-copy warnings.
- `flutter build web --release --no-pub --output build/editorial-validation-final-1`: exit 0. Flutter's Wasm dry-run notice was informational; the standard release build completed.
- Browser click-through, console/network inspection, all-control keyboard/touch review, and mobile browser QA were not run for this revision. Widget tests are not a substitute for those checks. Delivery Gate remains **NOT PASSED**.
- The original EffectCraft prototype was an in-memory 1920×1080 shape draft, not integrated. It was replaced by the saved and integrated logo animation documented below.

## EffectCraft logo animation integration

- Added the approved local EffectCraft write root at `assets/animations` in `C:\Users\MP2N2\.factory\mcp.json`; created that directory. Existing unrelated MCP roots were left unchanged.
- Saved an editable `assets/animations/warrick_logo_splash.ecproj` composition using the supplied `assets/images/portfolio-mark.jpeg`: 1024×1024, 30 fps, 1.43 seconds, white background. Scale eases from 70% to 78%; opacity reveals from 0% to 100%.
- Rendered and inspected the composition at 512×512. Exported `assets/animations/warrick_logo_splash.gif` at 512×512, 43 frames, 1.43 seconds, approximately 990 KB. The GIF is infinite-looping, but the Flutter splash removes it after 1.45 seconds.
- `lib/widgets/editorial/editorial_home.dart` now displays the exported GIF at a width-responsive size (up to 320 px), keeps the app-level exit fade, skip action, semantic label, fallback, and reduced-motion bypass.
- `pubspec.yaml` registers the GIF. `test/editorial_home_test.dart` asserts the splash points to that asset.
- Latest `flutter test --no-pub --reporter compact`: exit 0, 89 passed. Targeted `test/editorial_home_test.dart`: exit 0, all 12 tests passed.
- Latest `flutter analyze --no-pub`: exit 0, no issues. `dart format --output=none --set-exit-if-changed lib/widgets/editorial/editorial_home.dart test/editorial_home_test.dart`: exit 0, 0 changed.
- Latest `git diff --check`: exit 0 with existing LF-to-CRLF warnings. Latest `flutter build web --release --no-pub --output build/editorial-effectcraft-final-1`: exit 0; the Wasm dry-run notice was informational.
- EffectCraft layer properties were re-read at 0 and 0.633 seconds to confirm scale and opacity keyframes persisted. Browser click-through, console/network inspection, and mobile browser QA remain outstanding; Delivery Gate remains **NOT PASSED**.

## PostHog startup fallback

- Missing `POSTHOG_PROJECT_TOKEN` or `POSTHOG_HOST` previously threw from `setupPostHog()` in debug builds before `runApp()`, producing the white screen reported during `flutter run -d chrome`.
- `lib/posthog/posthog.dart` now logs that analytics is disabled and returns when either define is empty; configured PostHog startup remains unchanged.
- Added `test/posthog_setup_test.dart` to cover the missing-configuration startup path.
- Latest `flutter test --no-pub --reporter compact`: exit 0, 90 passed. Targeted PostHog test: exit 0.
- Latest `flutter analyze --no-pub`: exit 0, no issues. Format check and `git diff --check`: exit 0.
- Latest `flutter build web --release --no-pub --output build/editorial-posthog-fix-1`: exit 0. The Wasm dry-run notice was informational.
- Browser runtime was not launched from this session. After restarting the existing run, the console may show one informational PostHog-disabled line; it should no longer throw before rendering.

## Contrast and antislop evidence

- Theme-token ratios measured with the WCAG 2.x luminance formula: `#172321` on `#F3F0E7` 14.19:1; `#0F766E` on `#F3F0E7` 4.80:1; `#5EEAD4` on `#172321` 10.93:1; `#73837B` outline on `#F3F0E7` 3.50:1; `#637B75` outline on `#172321` 3.56:1.
- Source scan of `lib/widgets/editorial/` found no em dash, decorative arrow glyphs or the listed generic sparkle/star/bolt/diamond icons. This is a scoped scan, not a whole-repository copy audit.
- Design direction and dials are in the approved spec: ENERGY 3 / RHYTHM 3 / MOTION 2. Desktop screenshots show the portrait-led composition and the restrained liquid treatment; tab and detail layouts differ by content type.
- **Delivery Gate: NOT PASSED.** R-35 is still incomplete because final-build browser click-through, mobile browser QA, browser console/network review, and all-control keyboard/touch inspection were not available. The measured theme tokens pass, but this is not evidence that every text/control pairing and every state was audited. Do not describe this as a complete cross-device accessibility or browser certification.

## Final browser QA — 2026-11-03

- Rebuilt the current source into the isolated `build/editorial-validation` output and served it only on loopback (`127.0.0.1:8778`). The browser loaded the page title `Muhammad Varian Warrick Portfolio`; settled requests returned no failed resources, console errors, or warnings.
- Checked widths 320, 375, 390, 640, 768, 1024, and 1440 px. `document.documentElement.scrollWidth` matched viewport width at each check; no horizontal page overflow observed. Desktop and mobile screenshots, including mobile menu, were captured under the isolated build output.
- Emulated light/dark color schemes and reduced motion. Reduced-motion preference was reflected in the portrait motion control; content and controls remained available. No physical device was used.
- Enabled Flutter web semantics, confirmed labeled portrait, project, and switch nodes in the accessibility tree. Keyboard flow: Tab to header controls, Enter opens menu, Tab reaches close control, Escape closes menu, and focus returns to the `Menu` trigger. This is browser semantics/keyboard evidence, not a screen-reader certification.
- **Delivery Gate remains PARTIAL.** A real screen reader and physical-device pass remain unverified. Browser checks do not establish performance on physical devices or exhaustive accessibility. Earlier browser resource failure was from a stopped QA server; fresh QA run had zero failed resource requests.
- No commit, deploy, contact submission, admin login, save, or upload. Existing dirty and untracked work retained. Temporary loopback QA server and browser tabs stopped.

## Handoff constraints

- No commit or deploy. Keep all unrelated and pre-existing dirty/untracked files.
- Previously used QA server PID 38340 is stopped. Follow-up loopback server PID 42320 is also stopped.
- Final QA loopback server on port 8778 is stopped.

## Visual/motion design audit — 2026-11-03

Rendered current release output on loopback; captured before/after screenshots at 1440×900 and 390×844, plus full-page and mobile-menu states. Browser settled without failed resources, console errors, or warnings. Responsive widths, reduced-motion emulation, visible semantic tree, menu open/close, Escape and focus return were exercised.

| Area | Before | After | Evidence |
|---|---:|---:|---|
| Hierarchy | 4/5 | 4/5 | Desktop first view presents name, portrait, CV and menu; mobile portrait-led hero preserves name and featured project. |
| Typography | 4/5 | 4/5 | Mona Sans display with Instrument Serif accent; scale remains distinctive at both viewports. |
| Color | 4/5 | 4/5 | Paper/ink surfaces and selective lime remain coherent; dark/light and reduced-motion images checked. |
| Spacing | 3/5 | 4/5 | Before: mobile hero dock sat across forehead/eye band. After: dock removed below 900px and settings stay in menu; verified 320×568, 390×844, 640×360 and 1440×900 widget sizes. |
| States | 3/5 | 4/5 | Menu/keyboard states, empty project filtering, loading/error behaviors and reduced-motion behavior are covered by widgets; browser exercised menu and keyboard. Not every network failure state was injected in browser. |
| Accessibility | 3/5 | 4/5 | Portrait controls no longer overlay face on compact screens; menu semantics and focus return verified, widget contrast/touch tests pass. Real screen reader and physical device remain untested. |
| Copy | 4/5 | 4/5 | Portfolio content and actual project data preserved; no new factual copy introduced. |

Highest-impact defect fixed: remove compact portrait control dock that visibly covered face at 390×844. Desktop controls remain; equivalent compact controls remain accessible in menu. Regression test first failed with dock bottom at y=540.16 crossing computed face band, then passed after change. Tests: `compact hero controls stay below the face focal area` was replaced with observable compact-control/menu behavior and short-viewport tests; relevant tests pass.

Audit-only findings not changed: the selected editorial brief intentionally uses acid lime and image-led portrait layout, so no generic gradient/card defaults were found or altered. No full-screen rebuild or new dependencies. Broader chapter-level browser audit is still partial: browser rendered top/hero and menu, while section details are supported by Flutter tests/screenshots rather than a fresh full interaction matrix. Real screen-reader and physical-device passes remain outstanding. Do not claim all DESIGN.md visual/motion criteria certified.

Validation after fix: `flutter analyze --no-pub` clean; full `flutter test --no-pub --reporter compact` 170 passed; release build created at `build/editorial-audit-final-20261103`; `node --check` passed for both portrait scripts; `git diff --check` reports only existing CRLF conversion warnings. Temporary audit servers and browser tabs stopped; no commit/deploy.
