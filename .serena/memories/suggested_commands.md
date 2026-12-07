# Suggested commands
- From repo root on Windows, use PowerShell syntax, not Bash (`&&` is unsupported in Windows PowerShell 5.1); the same individual Flutter commands work in either shell.
- Baseline/tests: `flutter test --no-pub`; static analysis: `flutter analyze --no-pub`.
- Web release validation without deployment: `flutter build web --release --no-pub --output build/<new-unique-dir>`; don't overwrite pre-existing validation directories.
- README's Hosting production sequence (`flutter build ... --output build/web`, `firebase deploy --only hosting --project wryck-porto`) is explicitly production-facing; do not run without direct release authorization.
- git status is essential before edit; preserve pre-existing modifications/untracked files. Do not commit unless requested.