# 05 — Summary (MultiMeters, LibKa0s v1.129.0 -> v1.130.0)

## The tag

v1.129.0 -> **v1.130.0** (commit `b59690cd`), base from the `CLAUDE.md` provenance line (3a), confirmed by
the last payload commit `29f350f` and a clean payload diff against v1.129.0. Kit revision 72 -> **73**.
Eleven files move a minor: Options 40 -> 41, OptionsWidgets 47 -> 48, OptionsFlow 3 -> 4,
OptionsHeader 1 -> 2, OptionsCompose 21 -> 22, OptionsComposeMaster 1 -> 2, Sim 7 -> 8, SimPanel 12 -> 13,
SimPanelRender 5 -> 6, Callout 7 -> 8 and WaypointArrow 3 -> 4 (table in `01_DELTA.md` 3c). No file is added
or removed, no `NEEDS_*` floor rises, and there is no cross-major skew. Step 0 printed `ok` for all 21 roster
addons. No base correction is owed, and 3h found every vendored tag recorded, so no span bundle was written.

## The copy

Both payloads copied whole from the tag in `2f87daa`. Before the prune, the content and byte diffs were
empty in both directions on both payloads. After it, `libs/LibKa0s` differs from the tag only by
`Only in <tag>/…/media/icons` lines (the undeclared icons) and `Only in <tag>/LibKa0s/media/sounds: callout`
(no `LibKa0s sounds:` line, so no sound ships). `tests/_kit` matches the tag exactly. The provenance line
moved to v1.130.0, and the `LibKa0s icons:` line under it was **kept** (23 names, unchanged). The tag's
`tools/prune-icons.lua` re-ran: `kept 26 file(s), removed 5816` icons (4180 Game-icons, 1433 Phosphor,
203 Open Iconic) and `removed 362` sounds, which is exactly the set the addon already shipped, so git sees
no media change. No provenance split, no README provenance line, no credit change: Open Iconic and Phosphor
still ship and Game-icons still does not. No dead stub mirror (`__releaseChrome` absent).

## Class A — delivered by the copy

LG-05 (the composed skin tooltips name "the General page > Skin"), LG-13 (the kit's prose gate skips
`docs/test-sim/` and `docs/settings-rework/`, both kept here; the Documentation map already names them as
frozen stores, `docs/ARCHITECTURE.md:342-345`), LG-09 (the stray-row report, with no stray on any page),
LG-01 (the Sim document's corrected host contract, restated nowhere here) and LG-REL.

## Contract blocker

**One, resolved in the re-vendor commit `2f87daa`.** Options minor 41's new public member
`O.RefuseInCombat` (`LibKa0s/Options.lua:549`; Options doc v41 `:2752`) was missing from the library-absent
Helpers stub. `tests/test_surface_parity.lua` went red on it in the trial gate. `settings/OptionsSetup.lua`
now carries `Helpers.RefuseInCombat`, which answers `false`. OptionsFlow minor 4's stray-row report is a
behavior change under an unchanged surface. It was checked on every page and none fired, so it is not a
blocker. No suite pinned a minor or `KIT_VERSION`, so there was nothing to re-pin.

## Adopted

| Candidate | Commit | What changed |
|---|---|---|
| B1 — `O.RefuseInCombat` (LG-07, G-37) | `e27bc1b` | `MULTIMETERS_RESET_ALL` and `MULTIMETERS_DELETE_WINDOW` refuse at `OnAccept` in combat through `H.RefuseInCombat`. New `tests/test_confirm_combat.lua` (four cases), smoke PANEL-63 with `Result:` blank, and `docs/settings-panel.md`'s combat section updated |
| B2 — drop `defaults.testMode` (LG-03, G-11) | `fbdc559` | The Master-controls spec hands in only the console's default. `tests/test_schema.lua` pins the composer's own `default = false` |

**One departure from `04_EXECUTION_PLAN.md`, in B1.** The plan put a host guard on each press as well as
each accept. The characterization case showed both presses already refused in combat: both openers are
library buttons (`InlineButtonPair` and Master controls' closing pair), and their click asks the same
function `O.RefuseInCombat` publishes (`libs/LibKa0s/OptionsWidgets.lua`, `refused` -> `O.__combatRefused`).
A host guard on the press could never run and no test could tell it was there, so none was added. The
press case stays in the suite, so moving either opener off a library button without a refusal goes red.

## Declined

No GitHub issue was filed: this run makes no GitHub writes.

| Candidate | Decision | Why | Recorded |
|---|---|---|---|
| B3 — `needs` (LG-04, G-29) | not now | A SHOULD, and the dependency covers the whole Header page, hand rows included, so it wants one wording pass | side-findings row `MM-RV130-1` (low), Ka0sAddonsCommonTasks `docs/2026-12-09-ADDON_POLISH/plan-data/side-findings/MultiMeters.md` |
| B4 — `panel.close = "session"` (LG-02) | never | Sim mode is the step panel's shown state (R7-SIM), and closing the panel is how a player leaves it | bundle only |
| B5 — `PageHeader{ layout }`, `Section{ parent }` (LG-06, LG-08) | never | Nothing here for either to replace | bundle only |
| B6 — kit secret installers (LG-12) | never | The runner's own `tests/mock_secrets.lua` has no workaround for them to retire | bundle only |

Nothing was skipped or left unreached.

## Gates

Every gate ran in the foreground, Retail only (`CLAUDE.md` names no `KA0S_KIT_CLIENT=forever` run). Every
changed file stays under 1500 lines. Line endings are CRLF per `git check-attr eol`, CR count equal to line
count on every touched text file.

| Point | luacheck | tests |
|---|---|---|
| Trial copy, before the stub fix (throwaway) | — | 2741 passed, 1 failed (the blocker), 1 skipped |
| `2f87daa` re-vendor | 0/0 in 201 files | 2742 passed, 0 failed, 1 skipped (kit's new prose self-test: `docs/test-cases.md` and badge 2741 -> 2742) |
| B1 red-first | — | the two accept cases failed (the window deleted, the reset run mid-combat); the press and out-of-combat cases passed |
| `e27bc1b` B1 | 0/0 in 202 files | 2746 passed, 0 failed, 1 skipped (`docs/test-cases.md` and badge -> 2746) |
| `fbdc559` B2 | 0/0 in 202 files | 2746 passed, 0 failed, 1 skipped (count unchanged) |

The owner's in-client smoke is still owed: PANEL-63 (new), plus the usual backstop for the icon
declaration. A pruned icon still resolves to a path and draws blank, which no gate can see.
