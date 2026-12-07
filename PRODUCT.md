# Product

<!-- impeccable:product-schema 1 -->

## Platform

adaptive

## Users

The primary visitors are recruiters and potential collaborators evaluating Muhammad Varian Warrick's profile and work. They need to understand the owner's background, scan selected projects, open relevant project details, and reach contact or CV actions.

## Product Purpose

A personal portfolio website that presents the owner's profile, education, skills, experience, selected projects, and ways to make contact. Success means visitors can quickly understand the owner's capabilities, inspect relevant work, and reach the appropriate contact or CV action.

## Positioning

The portfolio combines owner-provided CV content, project records, and editable portfolio entries in one Flutter web application. Its content and integrations belong to the owner and must not be replaced by invented case studies or claims.

## Operating Context

Visitors browse the public single-page portfolio, use project search and filters, choose Indonesian or English and a light or dark theme, open project detail routes, preview linked media, and use contact or CV actions. The owner uses a separate admin route to manage portfolio entries and media.

## Capabilities and Constraints

- Keep the existing Flutter web stack, route names and project slugs, shared portfolio controller, and Firebase contracts.
- Preserve project search/filter, deep links, Indonesian/English, light/dark themes, contact/CV actions, attachment previews, and the admin editor.
- Do not alter Firestore schema/data or write to live Firebase without explicit review and approval.
- Keep the admin workflow functional while changing its presentation only.
- Do not deploy or commit without a separate request.
- Factual CV and project content must use supplied/repository evidence; do not fabricate testimonials, metrics, projects, responsibilities, or outcomes.

## Brand Commitments

- Portfolio owner name: Muhammad Varian Warrick.
- Use the owner's actual portrait and existing local assets where relevant; do not copy another site's identity, text, photos, or code.
- The user selected the minimal Benji-inspired editorial mockup as the target direction for this redesign. The reference contributes design principles only, not copied identity or content.

## Evidence on Hand

- Existing Flutter source, portfolio model/controller, local project data and CV-backed content.
- Existing Benji-inspired research and design-system notes under `docs/benji-designsystem/`.
- Approved browser mockup at `.superpowers/brainstorm/1142-1794450901/content/portfolio-hover-toc-typography-v7.html`, with the simpler detail prototype v6 beside it.
- Existing local portfolio portrait and editorial asset studies.
- Do not invent portfolio evidence or treat example text from the design research as owner content.

## Product Principles

- Visitors should reach real portfolio content, projects, and contact/CV actions without ambiguity.
- Existing routes, search/filter, language, themes, previews, and editing workflows remain usable.
- Owner-provided facts and media are the source of truth.
- Public content should remain readable and keyboard/touch accessible across supported viewport widths.

## Accessibility & Inclusion

Preserve visible keyboard focus, semantic controls and links, reduced-motion support, contrast appropriate to both themes, and responsive layouts for narrow screens and enlarged text.
