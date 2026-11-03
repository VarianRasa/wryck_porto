# DESIGN.md

## Immersive Editorial Motorsport Website --- Design System & Implementation Brief

> **Purpose:** Use this document as the visual, interaction, and
> implementation specification for building an original website inspired
> by the supplied Lando Norris website screen recording. Recreate the
> *design language and experience patterns*, not the original identity,
> copyrighted assets, wording, or brand marks.

------------------------------------------------------------------------

## 1. Design intent

Create a premium, immersive personal-brand website for an athlete,
creator, team, or public figure. The experience should feel like a blend
of:

-   **Editorial magazine:** oversized typography, confident whitespace,
    carefully art-directed photography, asymmetric compositions.
-   **Motorsport/performance culture:** dark surfaces, technical data,
    race-inspired graphics, precision lines, high-contrast fluorescent
    accents.
-   **Personal portfolio:** human stories, interests beyond the sport,
    projects, social channels, and selected achievements.
-   **Interactive brand experience:** purposeful transitions, image-led
    storytelling, a distinctive navigation overlay, and a few memorable
    motion moments.

The result must feel bold and art-directed rather than like a generic
portfolio template, SaaS dashboard, or sports statistics website.

### Core design principles

1.  **Image first, interface second.** Use a small number of strong
    photographs with deliberate crops and scale. Avoid filling every
    section with cards.
2.  **Editorial asymmetry.** Compose images, text, and whitespace in an
    intentional, slightly unexpected arrangement. Do not force every
    section into an identical grid.
3.  **Extreme typographic hierarchy.** Use large uppercase display type
    for section statements and compact typography for metadata.
4.  **Controlled contrast.** Alternate near-black technical sections
    with warm off-white editorial sections. Use acid lime as a precise
    signal, not as a background for everything.
5.  **Motion with purpose.** Animation should reveal, connect, or
    emphasize content. It must never make reading or navigation
    difficult.
6.  **Distinctive but usable.** Visual experimentation must not
    compromise navigation, legibility, accessibility, or mobile
    usability.
7.  **Real content only.** Do not invent biography, achievements, race
    results, sponsors, dates, or statistics. Use supplied data or
    clearly marked placeholders.

------------------------------------------------------------------------

## 2. Reference interpretation and boundaries

The supplied recording is a desktop screen capture at approximately
**1280 × 720** and about **3 minutes** long. It visibly demonstrates:

-   A light hero with a large centered portrait, compact wordmark, small
    central brand mark, store CTA, and menu control.
-   A dark manifesto/story moment with oversized type and a
    signature-like graphic.
-   Editorial photo collages with varied image sizes and generous
    negative space.
-   A prominent **On Track / Off Track** choice.
-   A dark helmet/archive gallery with outlined image tiles.
-   A split merchandise/store feature.
-   A social section with overlapping, tilted portrait cards.
-   A bright lime-framed closing panel with a central portrait and
    navigation/social links.
-   A full-screen dark navigation overlay with a photo collage on the
    left and large stacked links on the right.
-   A data-led On Track experience with a glowing circuit illustration,
    large performance statistics, race results, and a calendar.
-   A lighter Off Track editorial area for personal projects and
    interests.

The recording does **not** reveal the original source code, DOM, exact
font files, exact design tokens, backend, responsive breakpoints, or the
technology used for its animation. Treat all values below as an informed
starting system, not as claims about the original implementation.

### Originality and asset rules

-   Do not reuse the Lando Norris wordmark, L7 mark, official F1 marks,
    sponsor logos, photographs, helmet artwork, or other protected
    assets unless the project owner has the rights to use them.
-   Replace the reference identity with the target project's own name,
    logo, imagery, content, and data.
-   Use licensed, owned, or otherwise approved photography. Do not
    scrape images from the reference website.
-   Do not reproduce the reference site's copy verbatim. Write original
    copy with a similar concise editorial tone.
-   The goal is **a comparable visual experience**, not an impersonation
    of the original site.

------------------------------------------------------------------------

## 3. Visual system

### 3.1 Color palette

Use a restrained palette. The values below approximate the visual
character seen in the recording and should be tuned against the
project's actual assets.

  -----------------------------------------------------------------------
  Token                   Suggested value         Usage
  ----------------------- ----------------------- -----------------------
  `--color-ink`           `#080908`               Main dark background

  `--color-ink-soft`      `#1D2017`               Olive-charcoal panels
                                                  and navigation overlay

  `--color-paper`         `#F2F2EB`               Warm off-white
                                                  editorial background

  `--color-paper-muted`   `#D9DAD1`               Muted light sections or
                                                  image-collage field

  `--color-lime`          `#D8FF00`               Primary accent, CTA,
                                                  active states, key data

  `--color-white`         `#FAFAF6`               Text on dark
                                                  backgrounds

  `--color-muted`         `#A5A89A`               Secondary text on dark
                                                  backgrounds

  `--color-line-dark`     `#34372D`               Hairline borders on
                                                  dark surfaces

  `--color-line-light`    `#C8C9C0`               Hairline borders on
                                                  light surfaces
  -----------------------------------------------------------------------

**Color rules**

-   Use near-black and warm off-white as the two main section surfaces.
-   Reserve lime for the store button, active navigation, small rules,
    selected rows, chart highlights, and concise calls to action.
-   Avoid large lime text paragraphs or lime body copy.
-   Keep text contrast high. Never use muted gray for essential
    information.
-   Use the olive-charcoal tone for the navigation overlay or special
    feature panels to create depth between pure black and paper
    sections.

### 3.2 Typography

Use a deliberate three-role type system. If the project already has
licensed brand fonts, use those first.

  -----------------------------------------------------------------------
  Role                    Direction               Suggested fallbacks
  ----------------------- ----------------------- -----------------------
  Display                 Heavy, condensed or     Anton, Oswald, Barlow
                          tightly set grotesk;    Condensed, Impact
                          uppercase               

  UI/body                 Neutral, clean          Inter, Helvetica Neue,
                          sans-serif              Arial

  Editorial accent        Restrained serif for    DM Serif Display,
                          selected words, labels, Cormorant Garamond,
                          or brand details        Georgia
  -----------------------------------------------------------------------

**Type behavior**

-   Hero and section headlines: large, uppercase, tight line-height
    (`0.82–0.95`), negative tracking.
-   Display size on desktop: fluid, approximately
    `clamp(3.5rem, 9vw, 10rem)` depending on composition.
-   Body copy: short, readable, generally `0.9–1.05rem` with comfortable
    line-height.
-   Metadata: compact uppercase labels with moderate tracking.
-   Mix sans-serif and serif selectively. The contrast should feel
    intentional, not decorative.
-   Do not use more than three type families.
-   Avoid making every heading huge; reserve the largest scale for a few
    high-impact moments.

### 3.3 Layout and spacing

-   Use a responsive 12-column grid on desktop.
-   Desktop content gutters: approximately `3vw–5vw`; allow full-bleed
    photography where it strengthens the composition.
-   Use a consistent spacing scale based on 4px or 8px increments.
-   Let some sections use the full viewport width; use a readable
    max-width for text-heavy content.
-   Prefer square corners and thin borders. Use rounded corners only
    where a specific visual element calls for them, such as the framed
    closing panel or social media mock cards.
-   Use large negative space as a design element.
-   Avoid repetitive rows of identical cards.

Suggested CSS foundation:

``` css
:root {
  --color-ink: #080908;
  --color-ink-soft: #1D2017;
  --color-paper: #F2F2EB;
  --color-paper-muted: #D9DAD1;
  --color-lime: #D8FF00;
  --color-white: #FAFAF6;
  --color-muted: #A5A89A;
  --color-line-dark: #34372D;
  --color-line-light: #C8C9C0;

  --font-display: "Barlow Condensed", "Arial Narrow", sans-serif;
  --font-body: "Inter", "Helvetica Neue", Arial, sans-serif;
  --font-editorial: "DM Serif Display", Georgia, serif;

  --page-gutter: clamp(1.1rem, 4vw, 4.5rem);
  --section-space: clamp(5rem, 10vw, 10rem);
  --header-height: 4.5rem;
}
```

------------------------------------------------------------------------

## 4. Global shell and navigation

### 4.1 Persistent header

Build a compact header that remains visually light and unobtrusive over
the content.

**Desktop arrangement**

-   Left: project wordmark, small and carefully typeset.
-   Center: optional monogram or compact symbol. It should not compete
    with the wordmark.
-   Right: high-contrast lime store/action CTA and a small square menu
    button.
-   Header sits above the page content and may adapt its foreground
    color to the current section.
-   Use a subtle transition when the header changes between light and
    dark surfaces.

**Controls**

-   The primary CTA must lead to a real store, booking page, or relevant
    destination. If no destination exists, do not render a fake button.
-   The menu control must open the navigation overlay.
-   Use an accessible button with a descriptive label; do not rely on an
    icon alone.

### 4.2 Full-screen navigation overlay

The overlay is one of the strongest visual moments in the reference.

**Composition**

-   Full viewport, dark olive-charcoal background.
-   Left area: a 2 × 2 or asymmetric collage of project-related images.
    Mix monochrome and color images.
-   Right area: large stacked navigation links, aligned as a strong
    typographic block.
-   Active or hovered link changes to lime.
-   Top-right: close control and persistent store/action CTA.
-   Bottom: compact social links and secondary legal links if required.

**Behavior**

-   Open from the menu button; close from the close button, Escape key,
    or successful navigation.
-   Prevent background scrolling while open.
-   Move keyboard focus into the overlay on open and return focus to the
    trigger on close.
-   Support keyboard navigation and visible focus states.
-   Animate the image collage and menu links with a short stagger. Keep
    the transition fast and reversible.
-   Do not make the overlay depend on hover; it must work on touch
    devices.

------------------------------------------------------------------------

## 5. Page and section architecture

Use the following as the recommended information architecture. Adapt
section names and content to the actual project rather than copying the
reference's brand-specific content.

### 5.1 Home / landing page

#### A. Hero portrait

**Visual direction**

-   Warm off-white background.
-   One dominant portrait, centered or slightly offset, cropped large
    enough to anchor the viewport.
-   Portrait should feel like a cut-out or editorial studio image rather
    than a small profile card.
-   Add a very subtle abstract contour, technical line, or oversized
    watermark graphic in the background.
-   Keep the top navigation minimal.
-   Optional small brand mark centered near the top.

**Motion**

-   On initial load, reveal the portrait with a restrained opacity/scale
    transition or a subtle mask reveal.
-   Background linework may drift or draw in slowly.
-   Avoid aggressive face distortion or effects that make the subject
    look artificial.

#### B. Manifesto / personal statement

-   Switch to a near-black or olive-charcoal surface.
-   Use one oversized statement, broken into deliberate lines.
-   Highlight one or two words in lime or a contrasting serif.
-   A signature-like graphic may overlap the statement if the project
    has an original approved signature asset.
-   Keep the copy concise. Do not create a long biography paragraph
    here.

#### C. Editorial image collage

-   Use an off-white, pale gray, or muted olive surface.
-   Arrange a small number of photographs at different sizes and
    positions.
-   Allow controlled overlaps and generous negative space.
-   Mix portrait, landscape, detail, and monochrome imagery.
-   Use short captions or tiny metadata only where they add context.
-   On scroll, reveal images with subtle staggered movement; do not make
    the layout jump.

#### D. On Track / Off Track gateway

-   Treat this as a clear choice between two content worlds.
-   Use a large typographic title with a deliberate split or overlap.
-   Pair it with one strong image or a helmet/equipment detail on one
    side and a portrait on the other.
-   Provide two obvious, keyboard-accessible CTA links.
-   Make the difference between the two destinations clear in the
    supporting copy.

#### E. Archive / collection gallery

-   Dark background.
-   Large title and a short explanatory label.
-   Use a structured grid of image tiles with thin borders.
-   Images should be centered and consistently cropped or contained
    according to their subject.
-   Hover/focus: border or small accent line turns lime; image may scale
    very slightly.
-   If a tile opens a detail view, provide a proper link or dialog with
    title, description, and close behavior.
-   Avoid decorative cards that appear clickable but do nothing.

#### F. Store / featured product

-   Use a split composition: large editorial typography on the paper
    side, product/lifestyle image on the other.
-   Product imagery should dominate over interface decoration.
-   A small label can identify the collection or campaign.
-   Use one clear CTA. Product name, availability, and price must come
    from real project data.
-   Keep commerce functionality outside the visual mock if no store
    integration exists.

#### G. Social section

-   Use either a dark or warm off-white background; the reference uses
    both variations.
-   Center a short, oversized heading.
-   Present a fan of overlapping portrait/social cards with slight
    rotations and varied depth.
-   Include a concise follow prompt and compact social platform links.
-   On mobile, convert the fan into a horizontal swipe carousel or a
    clean vertical stack.
-   Cards must link to actual social destinations and expose accessible
    labels.

#### H. Closing brand panel / footer

-   Create a high-impact final section with a lime outer field or frame
    and a dark inner panel.
-   Use a large central portrait or project image.
-   Place a short brand statement above or around the image.
-   Put primary navigation on one side and social links on the other.
-   Keep partner/sponsor logos only when the project has permission and
    the logos are relevant.
-   Add legal and privacy links in a small, readable footer row.
-   Do not let the footer become a wall of logos.

### 5.2 On Track page

This area should feel technical, precise, and data-led while remaining
visually expressive.

**Hero / circuit visualization**

-   Near-black background with a fine lime outline framing the main
    visualization.
-   Feature a glowing circuit map or track outline as the central
    visual.
-   Prefer an SVG path with layered strokes and glow filters for a
    lightweight implementation.
-   Use WebGL/Three.js only if the project genuinely needs 3D depth and
    the existing stack supports it.
-   Provide a static SVG fallback for reduced-motion preferences and
    low-powered devices.
-   Add small labels or metadata around the circuit; keep them
    secondary.

**Performance statistics**

-   Use large display numerals with compact labels.
-   Highlight the most important metric in lime.
-   Keep units and definitions visible.
-   Do not fabricate statistics. If the data is unavailable, show a
    deliberate empty state or omit the metric.

**Race results**

-   Use a compact editorial table/list rather than generic dashboard
    cards.
-   Columns may include event, location/country, date, finish, and
    relevant performance indicator.
-   Use thin separators, condensed typography, and lime for
    selected/highlighted results.
-   Ensure the table remains readable on narrow screens; use stacked
    rows or horizontal scrolling only when necessary.

**Schedule**

-   Show upcoming events as a clearly ordered list.
-   Make the next event visually prominent.
-   Include date, location, and status from a real data source.
-   If the schedule is not connected to live data, show an explicit
    "last updated" date and avoid implying real-time accuracy.

### 5.3 Off Track page

-   Use the warm off-white editorial surface as the primary canvas.
-   Treat personal projects and interests as magazine features, not a
    directory of equal cards.
-   Use large photography, concise headlines, short copy, and varied
    image proportions.
-   Possible content types: personal projects, hobbies, creative work,
    community initiatives, travel, or behind-the-scenes stories.
-   Give each feature its own composition while keeping the same
    typography and spacing system.
-   Use a restrained mix of serif editorial details and bold sans-serif
    display headings.

### 5.4 Calendar / results page

-   Dark background with high-contrast table/list typography.
-   Large section heading with an editorial accent.
-   Use a compact, scannable list of events and results.
-   Country flags may be used only when the event data provides a valid
    country code; provide accessible text labels.
-   Selected/current rows may use a lime background or left-edge
    indicator.
-   Do not rely on color alone to communicate status.
-   Provide filters only if they are functional and supported by actual
    data.

------------------------------------------------------------------------

## 6. Motion and interaction language

Motion should feel precise, fast, and cinematic---not playful or
excessive.

  -----------------------------------------------------------------------
  Element                             Recommended behavior
  ----------------------------------- -----------------------------------
  Hero portrait                       Gentle reveal or mask animation on
                                      first load

  Section headings                    Short upward fade/clip reveal as
                                      they enter the viewport

  Editorial collage                   Staggered reveal with subtle
                                      translate and opacity

  Image hover                         Small scale increase, approximately
                                      `1.02–1.04`

  Lime accent rules                   Draw or expand horizontally

  Navigation overlay                  Fade background, then stagger links
                                      and images

  Circuit illustration                Draw the SVG path; optional
                                      restrained glow pulse

  Statistics                          Count up only when meaningful and
                                      when the true value is known

  Social card fan                     Slight stagger/rotation on entry;
                                      touch-friendly carousel on mobile

  Section transitions                 Smooth but restrained; never delay
                                      access to content
  -----------------------------------------------------------------------

**Implementation guidance**

-   Prefer CSS transitions and keyframes for simple motion.
-   Use the animation library already present in the project if one
    exists. Do not add GSAP, Framer Motion, Three.js, or another
    dependency just for decoration without a clear need.
-   Use transforms and opacity for performant animation.
-   Avoid animating layout properties such as `top`, `left`, `width`, or
    `height` continuously.
-   Respect `prefers-reduced-motion: reduce`. Replace complex motion
    with simple fades or static states.
-   Do not hijack scrolling or trap the user in long scroll-controlled
    sequences.
-   Keep interaction feedback immediate.

------------------------------------------------------------------------

## 7. Responsive behavior

The recording primarily shows desktop. Mobile and tablet behavior must
be designed deliberately rather than assumed.

### Desktop: 1024px and wider

-   Preserve the 12-column editorial grid.
-   Allow full-bleed imagery and controlled overlaps.
-   Keep the hero portrait large.
-   Use the full navigation overlay composition.
-   Keep data tables spacious and aligned.

### Tablet: 768px--1023px

-   Reduce collage complexity and overlap.
-   Reduce display type fluidly.
-   Keep navigation links large and touch-friendly.
-   Convert multi-column grids to two columns where needed.
-   Avoid placing essential copy over busy photography.

### Mobile: below 768px

-   Use a single-column flow for most content.
-   Keep the wordmark, store/action CTA, and menu control compact.
-   Use a portrait crop designed specifically for mobile; do not merely
    shrink the desktop crop.
-   Convert asymmetric collages into a deliberate stacked layout or
    horizontal swipe sequence.
-   Keep large headings expressive but prevent clipping and horizontal
    overflow.
-   Make On Track / Off Track choices easy to tap.
-   Convert archive grids to two columns or a single-column feature
    layout.
-   Convert social card fans to a swipe carousel or vertical stack.
-   Stack footer navigation and social links.
-   Use minimum touch target dimensions of approximately `44 × 44px`.
-   Avoid fixed viewport heights that hide content behind mobile browser
    chrome.

**Responsive acceptance rule:** no horizontal page overflow at 320px,
375px, 390px, 768px, 1024px, and 1440px viewport widths.

------------------------------------------------------------------------

## 8. Component architecture

Build reusable components around the visual system. Adapt names to the
framework and conventions already present in the repository.

Suggested component map:

``` text
App
├── SiteHeader
├── NavigationOverlay
├── HomePage
│   ├── HeroPortrait
│   ├── ManifestoSection
│   ├── EditorialCollage
│   ├── TrackGateway
│   ├── ArchiveGallery
│   ├── FeaturedStoreSection
│   ├── SocialFan
│   └── ClosingBrandPanel
├── OnTrackPage
│   ├── CircuitHero
│   ├── PerformanceStats
│   ├── RaceResults
│   └── UpcomingSchedule
├── OffTrackPage
│   └── EditorialFeature
├── CalendarPage
│   └── CalendarResultsList
└── SiteFooter
```

**Component rules**

-   Keep content separate from presentation. Use data objects/arrays for
    galleries, social links, race results, and schedule items.
-   Use semantic HTML: `header`, `nav`, `main`, `section`, `article`,
    `figure`, `footer`, and real `button`/`a` elements.
-   Reuse components when structure and behavior are genuinely shared;
    do not over-generalize visually distinct editorial sections.
-   Avoid a single enormous page component.
-   Keep animation logic close to the component it affects.
-   Do not introduce global state for interactions that can remain
    local.
-   Do not add placeholder buttons, dead links, or controls without
    behavior.

### Suggested content models

Use the project's existing data model if one exists. Otherwise, simple
typed structures are sufficient.

``` ts
type GalleryItem = {
  id: string;
  title: string;
  image: string;
  alt: string;
  category?: string;
  href?: string;
};

type SocialLink = {
  platform: string;
  label: string;
  href: string;
};

type RaceResult = {
  id: string;
  event: string;
  countryCode?: string;
  date: string;
  result: string;
  note?: string;
};

type ScheduleItem = {
  id: string;
  event: string;
  location: string;
  startDate: string;
  endDate?: string;
  status?: "upcoming" | "completed";
};
```

------------------------------------------------------------------------

## 9. Accessibility and usability requirements

-   All navigation and interactive controls must work with a keyboard.
-   Provide visible focus indicators; use lime or a high-contrast
    outline that works on both light and dark surfaces.
-   Provide meaningful alternative text for informative images. Use
    empty alt text for purely decorative images.
-   Do not place essential text inside images.
-   Maintain WCAG-conscious contrast for body text, labels, and
    controls.
-   Do not communicate active, selected, or completed states through
    color alone.
-   Use descriptive accessible names for icon-only controls.
-   Ensure the menu overlay has correct focus management and Escape
    behavior.
-   Avoid flashing, rapid strobing, or large parallax movement.
-   Respect reduced-motion preferences.
-   Ensure all content remains available if animation fails or
    JavaScript is disabled where practical.

------------------------------------------------------------------------

## 10. Performance and implementation constraints

-   First inspect the repository and preserve its current framework,
    routing, package manager, linting, and styling conventions.
-   Do not assume the reference website's tech stack. The recording
    cannot establish whether it uses React, Next.js, GSAP, Three.js,
    WebGL, or another technology.
-   Do not replace the project's stack or rewrite unrelated parts of the
    application.
-   Prefer the existing icon, animation, and component libraries.
-   Use responsive image sources (`srcset`/framework equivalent), modern
    formats such as WebP/AVIF where supported, and explicit image
    dimensions.
-   Lazy-load below-the-fold images. Prioritize the hero image.
-   Use `object-position` per image to preserve the intended crop.
-   Avoid loading large video or 3D assets unless they materially
    improve the experience.
-   Prevent layout shift by reserving image/media aspect ratios.
-   Keep animation GPU-friendly and avoid unnecessary scroll listeners.
-   Ensure the site remains usable on mid-range mobile devices.
-   Do not add dependencies without explaining why they are needed.

------------------------------------------------------------------------

## 11. AI agent implementation protocol

Before changing code, the coding agent must:

1.  Inspect the repository structure, framework, routing, existing
    design system, installed dependencies, and available assets.
2.  Identify which existing components and styles can be reused.
3.  Check whether real project photography, logo assets, fonts, and
    content data are available.
4.  Identify missing content and use clearly named placeholders rather
    than invented facts.
5.  Present a concise implementation plan if the work affects multiple
    pages or shared components.
6.  Implement the design in the existing stack. Do not rewrite unrelated
    features.
7.  Test the actual rendered page at desktop, tablet, and mobile sizes.
8.  Fix overflow, broken links, console errors, layout shifts, and
    inaccessible interactions before handoff.

### Required implementation order

1.  Establish design tokens, typography, global layout, and header.
2.  Build the responsive navigation overlay.
3.  Build the home page sections in order, using real assets where
    available.
4.  Build the On Track, Off Track, and Calendar content areas.
5.  Add motion progressively after static layouts are correct.
6.  Add accessibility and responsive refinements.
7.  Run the project's existing lint, type-check, and build commands.
8.  Verify all visible controls and links.

### Do not

-   Do not start by adding random animation libraries.
-   Do not create a generic card-based template.
-   Do not use gradients, glassmorphism, excessive rounded corners, or
    shadows as default styling.
-   Do not make every section use the same layout.
-   Do not use emoji as a substitute for real brand graphics or icons.
-   Do not invent statistics, event dates, sponsors, testimonials, or
    social URLs.
-   Do not leave visible controls non-functional.
-   Do not sacrifice mobile readability to preserve desktop composition.
-   Do not claim pixel-perfect fidelity to the source recording; the
    source code and original assets are unavailable.

------------------------------------------------------------------------

## 12. Quality assurance and acceptance criteria

The implementation is ready for review only when the following are true.

### Visual quality

-   [ ] The page has a clear editorial identity and does not look like a
    generic template.
-   [ ] Near-black and warm off-white sections create a deliberate
    visual rhythm.
-   [ ] Lime is used selectively for emphasis and interaction.
-   [ ] Display typography has strong scale contrast and controlled line
    breaks.
-   [ ] Photography is high quality, correctly cropped, and visually
    varied.
-   [ ] Asymmetric layouts feel intentional and remain balanced.
-   [ ] The header and navigation overlay are consistent across pages.
-   [ ] The footer provides a memorable final visual moment.

### Interaction

-   [ ] Menu opens and closes correctly, including Escape key behavior.
-   [ ] All links and CTAs have real destinations.
-   [ ] Hover, focus, active, and selected states are visible.
-   [ ] Gallery and social interactions work with mouse, keyboard, and
    touch.
-   [ ] Motion does not block reading or navigation.
-   [ ] Reduced-motion mode is supported.

### Responsive and technical

-   [ ] No horizontal overflow at the required viewport widths.
-   [ ] Images do not cause major layout shifts.
-   [ ] Hero and below-the-fold image loading are prioritized
    appropriately.
-   [ ] Tables and data lists remain readable on mobile.
-   [ ] No broken images, dead buttons, or placeholder links remain.
-   [ ] No new console errors or avoidable warnings.
-   [ ] Existing lint, type-check, and production build pass.

------------------------------------------------------------------------

## 13. Final creative direction

The most important quality to preserve is the **tension between a
minimal interface and expressive content**:

-   Let photography carry emotion.
-   Let typography carry attitude.
-   Let the lime accent carry energy.
-   Let the dark sections carry technical authority.
-   Let the light sections carry personal storytelling.
-   Let motion connect the experience without becoming the experience
    itself.

When in doubt, remove unnecessary UI, strengthen the image and
typography, and give the content more space. The finished website should
feel like a carefully art-directed digital identity---not a collection
of widgets.
