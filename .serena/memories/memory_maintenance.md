# Memory Maintenance

- Progressive discovery: use `mem:core` as the project root and link major domains; narrower memories are linked from their domain. Use topic paths for modules/concerns; references are backtick-wrapped and `mem:`-prefixed with context.
- Store only stable, non-obvious, reusable project facts, accepted decisions and conventions. Do not store generic framework knowledge, quick-read facts, volatile line details, source docs verbatim, session transcripts, or one-off plans.
- Keep dense and terse. Include rationale only to prevent likely mistakes. Memories do not explain when to read themselves; referring memories provide that cue.
- Update stale facts instead of duplicating. Use Serena rename to preserve links. Run `serena memories check` to validate references when useful.