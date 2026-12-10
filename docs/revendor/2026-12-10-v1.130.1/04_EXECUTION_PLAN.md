# 04 — Execution plan (MultiMeters, LibKa0s v1.130.0 -> v1.130.1)

Gate before every commit, in the foreground: `~/.claude/dev-copilot/bin/ka0s-bounded luacheck .` at 0/0,
and `~/.claude/dev-copilot/bin/ka0s-bounded lua tests/run.lua` green. MultiMeters is Retail-only (its
`CLAUDE.md` names no `KA0S_KIT_CLIENT=forever` run). Every changed file stays under layout-§1's 1500 lines,
`docs/test-cases.md` and the README badge move only if the count does, and line endings follow
`git check-attr eol` (CRLF here). `.luacheckrc` excludes `libs/` and `tests/_kit/`; this tag changes no host
file the checked set would need to cover.

## Commit 0 — the re-vendor (Step 4)

Both payloads copied whole from the tag (only the three kit files differ in git), the provenance line
rolled to v1.130.1, the `LibKa0s icons:` declaration kept, the tag's prune re-run (the same undeclared set
the addon already shipped without, so no media change in git). `docs/testing.md`'s kit note names revision
74 with LibKa0s v1.130.1. No 3g or 3j blocker, no dead stub mirror, no README credit change. Bundle files
01-04 go in with it. Subject: `SF-RV: re-vendor LibKa0s v1.130.1 (kit 74)`.

## Candidates

None (`03_DECISIONS.md`), so no candidate commits.

## Bundle close — `05_SUMMARY.md`

Written last, in its own commit, with the re-vendor sha and the gate's figures.
