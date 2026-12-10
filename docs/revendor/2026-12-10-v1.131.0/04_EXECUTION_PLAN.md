# 04 — Execution plan (MultiMeters, LibKa0s v1.130.1 -> v1.131.0)

Gate before the commit, in the foreground: `~/.claude/dev-copilot/bin/ka0s-bounded luacheck .` at 0/0,
and `~/.claude/dev-copilot/bin/ka0s-bounded lua tests/run.lua` with 0 failed. Every changed file stays under
layout-§1's 1500 lines. `.luacheckrc` excludes `libs/` and `tests/_kit/`; the host seam this tag touches,
`core/SkinSetup.lua`, and the new test are inside the checked set.

## Commit — the re-vendor (Step 4), `PF-RV-MM: re-vendor LibKa0s v1.131.0`

Both payloads copied whole from the tag (four library files differ in git), the provenance line rolled to
v1.131.0, the `LibKa0s icons:` declaration kept, the tag's prune re-run (the same undeclared set the addon
already shipped without). No 3g or 3j blocker, no dead stub mirror, no README credit change. One
characterization case in `tests/test_skin_picker.lua` pins the PF-LK-04 close default on both clients
(behavior unchanged for this addon, so it is green before and after). Bundle files 01-05 go in with it.

## Candidates

None (`03_DECISIONS.md`), so no candidate commits.
