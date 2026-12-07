# Muhammad Varian Warrick Portfolio

Flutter web portfolio based on Muhammad Varian Warrick's CV.

## Highlights

- The public editorial home is one scrollable page with menu-based navigation for home, projects, about, skills, career, and contact.
- The menu keeps project search, filters, locale, theme, CV, contact, and admin access available without replacing the page with tabs.
- Featured projects, project search, project filters, and readable project deep links.
- The legacy embedded composition retains its side control panel; public routes use the editorial navigation menu.
- Editorial light and dark themes on public routes; the `/admin` editor keeps its Moru theme.
- Quick actions for copying email, opening LinkedIn, contacting by email, and opening the CV PDF.
- Link attachments and CV links open responsive previews for Figma, PDFs, public documents, images, videos, and websites. Providers may block iframe embedding; the preview keeps an open-in-new-tab fallback.
- `/admin` edit panel for updating homepage copy, section titles, CV entries,
  featured projects, currently-exploring items, media/link attachments, and
  contact/action links.
- Advanced edit panel modes for homepage settings, detail entries, and contact
  data.

## Notes

The CV PDF is available at `web/cv_muhammad_varian_warrick.pdf`.

## Design direction

The public portfolio uses a restrained, text-first editorial system adapted
from observed Benji.org patterns: a centered 550 px reading column, the local
Inter variable font at 14/20 for body text, near-white and charcoal colors,
fine dividers, and compact year-grouped indexes. Links brighten through text
color and gain a very thin underline only on hover or keyboard focus, without a
colored hover surface. Project rows keep to titles, with a `New` label for the
most recent project; category labels stay with each project's detail. Project
details show attachment previews inline when providers allow embedding, with a
source-link fallback. The footer shows the current Jakarta time with a small,
reduced-motion-aware portrait doodle.
Cupertino line icons keep controls visually quiet. Portfolio identity, content,
photo, portrait treatment, routes, and Firebase contracts remain the owner's.
No Benji.org text, brand, code, or media is used in production.

The [Benji.org UI/UX study](docs/design/benji-org-ui-ux-study.md) records the
observed pages and responsive patterns. The earlier [Lando Norris UI/UX
study](docs/design/landonorris-ui-ux-study.md) remains separate research, not
the active visual direction. The previous implementation scope is in the
[design spec](docs/superpowers/specs/2026-10-27-editorial-portfolio-redesign-design.md);
the [progress ledger](docs/superpowers/plans/2026-10-27-editorial-portfolio-progress.md)
records earlier QA evidence.

### Local validation

```bash
flutter test --no-pub
flutter analyze --no-pub
flutter build web --release --no-pub --output build/editorial-validation
```

The current QA record includes a desktop browser smoke at 1904 × 929 and widget
layout tests at 320, 390, 760, 1024, and 1440 px, plus 200% text scale. This was
not a complete browser click-through. Mobile browser, screen reader, and browser
console/network inspection were not available for that run. See the progress
ledger for exact coverage and remaining checks.

## Firebase Hosting Release

Build into the Hosting public directory configured in `firebase.json` before deploying:

```bash
flutter build web --release --no-pub --output build/hosting
firebase deploy --only hosting --project wryck-porto
```

The build output must match the Hosting public directory in `firebase.json`:
`build/hosting`. Hosting deploys only the contents of that directory.

## Firebase Setup

The edit panel is connected to the Firebase project `wryck-porto` by default.
The web Firebase configuration is stored in
`lib/services/firebase_portfolio_backend.dart`, and can still be overridden with
compile-time values when needed.

Default Firebase project:

```text
projectId: wryck-porto
authDomain: wryck-porto.firebaseapp.com
storageBucket: wryck-porto.firebasestorage.app
admin email: m.varianwarrick04@gmail.com
```

If you ever need to point the app to another Firebase project, run with:

```bash
flutter run -d chrome \
  --dart-define=FIREBASE_API_KEY=... \
  --dart-define=FIREBASE_APP_ID=... \
  --dart-define=FIREBASE_MESSAGING_SENDER_ID=... \
  --dart-define=FIREBASE_PROJECT_ID=... \
  --dart-define=FIREBASE_AUTH_DOMAIN=... \
  --dart-define=FIREBASE_STORAGE_BUCKET=...
```

Firebase Console checklist:

1. Enable Authentication -> Sign-in method -> Email/Password.
2. Create an Authentication user with `m.varianwarrick04@gmail.com`.
3. Enable Cloud Firestore.
4. Enable Firebase Storage.
5. Publish the rules from `firebase/firestore.rules` and
   `firebase/storage.rules`, or copy them into the
   Firebase Console rules editor.
6. Open `/admin`, sign in with the admin email, edit content, then save.

The Firestore document is `portfolio/content`. The app saves edited CV entries
under `entries`, contact/action links under `contacts`, editable section titles
under `sections`, homepage settings under `pageSettings`, and `updatedAt` as a
server timestamp. Uploaded images, GIFs, videos, and documents are stored in
Firebase Storage under `portfolio-media/<entry-slug>/...`; their public download
URLs are saved inside each entry's `mediaItems` field.

## License

The source code is released under the MIT License. See `LICENSE`.

The personal CV content, profile photo, CV PDF, and other personal media in this
repository remain the property of Muhammad Varian Warrick and are not licensed
for reuse unless explicitly permitted.
