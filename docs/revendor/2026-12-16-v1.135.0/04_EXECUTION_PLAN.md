# 04 — Execution plan (MultiMeters, LibKa0s v1.134.0 -> v1.135.0)

Gate before each commit: `~/.claude/dev-copilot/bin/ka0s-bounded luacheck .` at 0/0 and
`~/.claude/dev-copilot/bin/ka0s-bounded lua tests/run.lua` with 0 failed (Retail only; the roster lists no
Forever client for this addon).

## Commit R8B-RV1 — the re-vendor (Step 4)

Both payloads copied whole from the tag, the provenance line rolled to v1.135.0, the `LibKa0s icons:`
declaration kept, the tag's prune re-run (the same 23 icons; the 362 sound files removed again),
`docs/testing.md`'s kit line, the standard's quirks block restamped v2.134.0 (content unchanged), and this
bundle.

## Commit R8B-GRIP — the lock-aware grip

Characterization cases first (the grip answers the lock through the library, `SyncResizeGrips` hides it,
the fold keeps it hidden on expand while locked, a lock while hidden stays hidden on show, a press refused),
then the migration: `isLocked` passed, `canResize` dropped, `ApplyLock` syncs, the fold's `gripShown`
deleted. Smoke row, docs.
