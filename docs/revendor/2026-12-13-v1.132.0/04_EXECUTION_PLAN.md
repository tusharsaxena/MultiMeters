# 04 — Execution plan (MultiMeters, LibKa0s v1.131.1 -> v1.132.0)

Gate before each commit, in the foreground: `~/.claude/dev-copilot/bin/ka0s-bounded luacheck .` at 0/0,
and `~/.claude/dev-copilot/bin/ka0s-bounded lua tests/run.lua` with 0 failed. Every changed file stays under
layout-§1's 1500 lines (`settings/Schema_Compose.lua` is the largest touched, about 1410). `.luacheckrc`
excludes `libs/` and `tests/_kit/`; `modules/Sim.lua`, `settings/` and the new tests are inside the checked
set.

## Commit 1 — the re-vendor (Step 4) and LibKa0s#138

Both payloads copied whole from the tag, the provenance line rolled to v1.132.0, the `LibKa0s icons:`
declaration kept, the tag's prune re-run (the same 23 icons; the 362 sound files the copy brought removed
again). No 3g or 3j blocker, no dead stub mirror, no README credit change. This bundle and the v1.131.1
span bundle go in with it. `docs/testing.md`'s kit line names revision 75.

LibKa0s#138, test first: `tests/test_sim_sample_you.lua` (new, two cases) was run red against the HEAD
`modules/Sim.lua` in a scratch copy (the player read *Mock1*, and the sentinel name reached the player's
row), then `realPlayer` draws `Sim.SampleYouAs(nil, classFile, specID).name`. The assertion is the
bytes: the world's player name equals `Sim.SampleYou().name`, its GUID equals `UnitGUID("player")`, its
class the real one, and under `T.assertNoRealName` no built row of a whole dungeon run carries the
sentinel.

## Commit 2 — LibKa0s#135 MM-RV130-1

Every Header row but Show title bar ends its tooltip with options-ui-§21's tail: *Needs Show title bar.*
on the Title bar tab, *Needs Show title bar (Header > Title bar).* on Text and Controls. Hand-written and
dressed rows through `needsTitleBar` (`settings/Schema_Compose.lua`), composed rows through the
FontGroup's `needs`. Test first: a new case in `tests/test_settings_layout.lua` over every shown Header
row; `Layout: the relabels of the pass` re-pins the font row's sentence. Smoke rows, the README test badge
and `docs/test-cases.md` go in with it.
