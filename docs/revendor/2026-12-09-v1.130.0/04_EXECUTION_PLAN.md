# 04 — Execution plan (MultiMeters, LibKa0s v1.129.0 -> v1.130.0)

Gate before every commit, in the foreground: `~/.claude/dev-copilot/bin/ka0s-bounded luacheck .` at 0/0,
and `~/.claude/dev-copilot/bin/ka0s-bounded lua tests/run.lua` green. MultiMeters is Retail-only (its
`CLAUDE.md` names no `KA0S_KIT_CLIENT=forever` run). Every changed file stays under layout-§1's 1500 lines,
`docs/test-cases.md` and the README badge move when the count does, and line endings follow
`git check-attr eol` (CRLF here). `.luacheckrc` excludes `libs/` and `tests/_kit/`. Every host file this
plan touches (`settings/`, `tests/test_*.lua`) is inside the checked set.

## Commit 0 — the re-vendor (Step 4)

Both payloads from the tag, the provenance line rolled to v1.130.0, the declaration kept, the prune re-run
(5816 icons and 362 sounds removed, the state the addon already shipped). The 3g blocker is fixed
(`Helpers.RefuseInCombat` in the Options stub, `settings/OptionsSetup.lua`). `docs/testing.md`'s kit note
names revision 73. `docs/test-cases.md` and the badge go 2741 -> 2742 (the kit's new prose self-test).
Bundle files 01-04 go in with it.

## Commit 1 — B1, `O.RefuseInCombat` on the two confirmations

- **Characterization first** (new `tests/test_confirm_combat.lua`, registered in `tests/run.lua`). Before
  the change, these cases fail because the act runs:
  1. *Reset all's accept is refused in combat:* open nothing, set combat, call
     `StaticPopupDialogs.MULTIMETERS_RESET_ALL.OnAccept()`. `H.RestoreAllDefaults` is not called, exactly
     one gray `settings are locked during combat` line is printed, and a second accept in the same combat
     prints nothing more.
  2. *Delete window's accept is refused in combat:* with two windows and the second active, set combat
     and call `MULTIMETERS_DELETE_WINDOW.OnAccept()`. Both windows remain.
  3. *Reset all's settings press is refused in combat:* the composed *Reset all settings* row's
     `onResetAll` (the Master-controls spec in `settings/Schema_Compose.lua`) shows no popup in combat.
  4. *Out of combat both acts still run:* the accept deletes the window, and Reset all's accept reaches
     `RestoreAllDefaults`.
- **The assertion that proves it:** the stored state (the window count and registry, the
  `RestoreAllDefaults` call), not merely that the handler ran. The printed line is checked against the
  library's own `STRINGS.COMBAT_LOCKED_NOTICE`, never a copy of it, so the host prints no sentence of its own.
- **Code:** `if H.RefuseInCombat and H.RefuseInCombat("<kind>", "<subject>") then return end` at the top
  of each `OnAccept` (`settings/General.lua`, `settings/Windows.lua`), on the Delete window press before
  `StaticPopup_Show`, and in `onResetAll` before `NS.ShowResetAll` (`settings/Schema_Compose.lua`). The
  `H.RefuseInCombat and` guard covers a copy older than Options minor 41 that wins LibStub
  (Opt41:46, "feature-detect"). `NS.ShowResetAll` itself stays unguarded, because `/mm resetall` shares it
  and a slash verb keeps the addon's own combat rule (options-ui-§2). The shared accept refuses for both
  openers, since a popup that sits open into a pull is the same hazard whoever opened it.
- **Docs:** `docs/settings-panel.md` (or wherever the confirmations are described), and smoke rows for the
  in-client half (a popup opened out of combat, accepted in combat), with the `Result:` lines left blank.

## Commit 2 — B2, drop `defaults.testMode`

- **Characterization first** (`tests/test_schema.lua`): the composed `state.testMode` row's `default` is
  `false` with no host override in the spec, and *Reset all settings* still ends the mode. The existing
  cases at `tests/test_schema.lua:1432` and `tests/test_options_tabs.lua:574` already hold the reset. The new
  assertion pins where the default comes from, the composer.
- **Code:** `defaults = { debugConsole = false }` in `settings/Schema_Compose.lua`, with the comment rewritten
  to say the composer declares Test mode's default from OptionsComposeMaster minor 2 and the console's is
  still the host's. The test comment at `tests/test_schema.lua:437` stops listing `defaults.testMode`.

## Bundle close — `05_SUMMARY.md`

Written last, in its own commit, with every commit's sha and each gate's figures.
