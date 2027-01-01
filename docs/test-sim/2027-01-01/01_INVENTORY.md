# Test and sim mode re-look, 2027-01-01: the inventory

Run by `/dev-copilot:wow-test-sim-mode-data release` (dev-copilot 3.2.0), as the `sim` step of
`/dev-copilot:wow-pre-release`, on `feat/2026-12-30-pre-release` at `7a18298`. A whole-addon look.
What has not moved since an earlier inventory (2026-12-09 to 2026-12-31, third run) is cited there, not repeated.

## What changed since the last re-look

`b6856a1..HEAD` on `core/ modules/ settings/ locales/ defaults/ libs/` and the TOC is two commits:

| Commit | Player-visible change | Reaches test or sim mode? |
|---|---|---|
| `a68ca82` MM-A-53 | Turning the addon back on, or releasing a performance capture, during a fight ends test mode first | Yes, test mode: it closes TS-36. See row N9 |
| `4b03cfa` MM-A-52 | The Insights and Export windows name the addon in their title bars | Yes: both windows open in test mode and the dungeon scenario opens Insights. See row N11 |

The test mode rows, the simulator, its world, drivers and scenarios are the ones the last re-look read.

## Inputs read

| Input | What was read |
|---|---|
| The standard | v2.154.0. The sibling checkout is clean, and its HEAD `e0d5927` equals `git ls-remote origin master`. That is the commit the last re-look used, so its reading of `preview-mode` and the neighboring sections carries over |
| The Sim document | LibKa0s v1.152.0, `Sim.lua` minor 9, as before |
| Clients | `roster_clients.py MultiMeters` prints `retail`: one column per source |

## 1.1 What the addon draws: the rows this re-look adds or moves

| Row | State | Source |
|---|---|---|
| N9 | Test mode left on while the addon is off or held by a capture, and the addon stood up during a fight | `standUp` in `core/LifecycleSetup.lua`, `EndTestModeIfFighting` in `modules/WindowManager.lua` |
| N11 | The titles *Multi Meters · Insights* and *Multi Meters · Export* beside either mode's strip | `makeTitleBar` in `modules/Insights_View.lua`, `WINDOW_TITLE` in `modules/Export.lua` |

## 1.2 The inventory of test and sim data

- **A to E.** Data unchanged: ten deterministic test mode rows, no separate unlock preview, eight scenarios, the skin
  picker's preview, and sample people from the library only. Test mode has one more thing that turns it off: a
  stand-up during a fight (N9).
- **F. Suites.** New: three cases in `tests/test_disabled.lua` ("Disabled 13: ..."), for the two holds in a fight
  and for both out of one, and two in `tests/test_window_titles.lua` for the titles. The strip case in
  `tests/test_insights.lua` now asserts the new title.
- **G. Smoke rows.** STATE-15 is new, for N9. INSIGHTS-11, the strips on Insights, still told the reader the old
  title (TS-37). SIM-27 to SIM-29 and STATE-14 are still not run.
- **H. Docs.** `docs/disabled-state.md` states N9. The rest is unchanged for both modes.

## 1.4 Currency

`## Interface: 120107`. The newest Retail build on wago.tools is still **12.1.7.71586**, the one every id was read
at on 2026-12-30, and no id was added since. Current.

## 1.5 Secret values and combat

The secret paths are unchanged. The hole the last re-look recorded in the combat transition, N9, is closed: the
stand-up asks the same combat check that refuses a start. A simulation needs no such step, because the stand-down
itself stops it.

## 1.7 The baseline

`ka0s-bounded luacheck .`: 0 warnings, 0 errors in 212 files. `lua tests/run.lua`, with `--jobs 4` and `--jobs 1`:
2952 passed, 0 failed, 1 skipped. `lua tests/perf.lua` exits clean. Green.
