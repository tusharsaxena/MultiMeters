# Test and sim mode re-look, 2026-12-31, third run: the inventory

Run by `/dev-copilot:wow-test-sim-mode-data release` (dev-copilot 3.2.0), as the `sim` step of
`/dev-copilot:wow-pre-release`, on `feat/2026-12-30-pre-release` at `7cfc9ce`. A whole-addon look.
What has not moved since an earlier inventory (2026-12-09 to 2026-12-31, second run) is cited there, not repeated.

## What changed since the last re-look

`3532627..HEAD` on `core/ modules/ settings/ locales/ defaults/ libs/` and the TOC is one commit:

| Commit | Player-visible change | Reaches test or sim mode? |
|---|---|---|
| `fd8fd0a` DC-1 | Copy on the Windows page with no source window picked says "Pick a source window first." in chat and in the log | No. It is a settings page button; no window draws anything new |

Nothing changed in `core/`, `modules/`, `defaults/`, `libs/` or the TOC, so the test mode rows, the simulator, its world,
drivers and scenarios are the ones the last re-look read.

The day's third standards audit (`docs/audits/2026-12-31-3/`) is new too. Its MM-A-53 is about test mode; see row N9.

## Inputs read

| Input | What was read |
|---|---|
| The standard | v2.154.0. The sibling checkout is clean, and its HEAD `e0d5927` equals `git ls-remote origin master`. That is the commit the last re-look used, so its reading of `preview-mode` and the neighboring sections carries over |
| The Sim document | LibKa0s v1.152.0, `Sim.lua` minor 9, as before |
| Clients | `roster_clients.py MultiMeters` prints `retail`: one column per source |

## 1.1 What the addon draws: the rows this re-look adds

| Row | State | Source |
|---|---|---|
| N9 | Test mode left on while the addon is off, and the addon turned back on during a fight | `core/LifecycleSetup.lua:180` `standUp`, which has no test mode step |
| N10 | Copy refused with no source window picked | `settings/Windows.lua` `doCopy` |

## 1.2 The inventory of test and sim data

- **A to E.** Unchanged: ten deterministic test mode rows, no separate unlock preview, eight scenarios, the skin
  picker's preview, and sample people from the library only.
- **F. Suites.** New: `tests/test_trace_coverage.lua`, "Trace: Copy with no source window picked says so in chat and in
  the log, and copies nothing". It is for N10 and exercises neither mode.
- **G. Smoke rows.** DIAG-59 is new, for N10. SIM-27 to SIM-29 and STATE-14 are still not run.
- **H. Docs.** Unchanged for both modes.

## 1.4 Currency

`## Interface: 120107`. The newest Retail build on wago.tools is still **12.1.7.71586**, the one every id was read
at on 2026-12-30, and no id was added since. Current.

## 1.5 Secret values and combat

The secret paths are unchanged. The combat transition has one hole, N9: test mode ends when combat starts and refuses to
start in combat, but nothing ends it when the addon comes back in the middle of a fight.

## 1.7 The baseline

`ka0s-bounded luacheck .`: 0 warnings, 0 errors in 212 files. `lua tests/run.lua`, with `--jobs 4` and `--jobs 1`:
2947 passed, 0 failed, 1 skipped. `lua tests/perf.lua` exits clean. Green.
