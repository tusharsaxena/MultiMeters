# Test and sim mode re-look, 2026-12-31, second run: the inventory

Run by `/dev-copilot:wow-test-sim-mode-data release` (dev-copilot 3.2.0), as the `sim` step of
`/dev-copilot:wow-pre-release`, on `feat/2026-12-30-pre-release` at `a4a02a2`. A whole-addon look.
What has not moved since an earlier inventory (2026-12-09 to 2026-12-31) is cited there, not repeated.

## What changed since the last re-look

`580cd3a..HEAD` on `core/ modules/ settings/ locales/ defaults/ libs/` and the TOC:

| Commit | Player-visible change | Reaches test or sim mode? |
|---|---|---|
| `3fdc715` MM-A-50 | The export window, its copy window and the simulator's window close when the addon is turned off or held by a performance capture, an idle simulator window included | Yes: the simulator's window. No new content is drawn |
| `f1d1c9a` DC-1, DC-2 | A refused menu click, key press, Insights open or settings action also writes a log line | Log only |
| `0ef1221` | Window name is a plain settings box again; LibKa0s v1.152.0 | No. The library's delta is the save box and its settings half |

`modules/Sim.lua`, `SimWorld.lua`, `SimDrivers.lua`, `SimScenario.lua`, `Aggregator_Preview.lua`,
`core/SimSetup.lua`, `locales/`, `defaults/` and the TOC had no change since `580cd3a`.

## Inputs read

| Input | What was read |
|---|---|
| The standard | `STANDARDS.md` **v2.154.0**, the sibling checkout, clean, HEAD `e0d5927` equal to `git ls-remote origin master`. Compared with `2a41941` (v2.153.1), which the last re-look used: `preview-mode` is unchanged. Of the sections it leans on, only `standalone-windows`, `options-ui`, `library-stack` and `anti-patterns` changed, all for the save box |
| The Sim document | LibKa0s v1.152.0: `Sim.lua` is still minor 9, and no Sim file changed from v1.151.1 |
| Deviations | `docs/ARCHITECTURE.md`, `## Documented deviations`: no row about test mode or the simulator |
| Last release answer | `docs/automated-tests/20261226-134104/ANALYSIS.md`: **Refreshed** |
| Clients | `roster_clients.py MultiMeters` prints `retail`: one column per source |

## 1.1 What the addon draws: the row this re-look adds

| Row | State | Source |
|---|---|---|
| N8 | The simulator's and the export's windows closing with the addon, and staying closed when it comes back | `core/LifecycleSetup.lua` `standDown`, `modules/Export.lua` `Export.Hide` |

## 1.2 The inventory of test and sim data

- **A to E.** Unchanged from `docs/test-sim/2026-12-31/`: ten deterministic test mode rows, no separate unlock
  preview, eight scenarios, the skin picker's preview, and sample people from the library only.
- **F. Suites.** New since: `tests/test_disabled.lua`, "Disabled 5b", "5c" and "5d", for N8.
- **G. Smoke rows.** STATE-14 is new and not run yet. SIM-27 to SIM-29 are not run yet either.
- **H. Docs.** `docs/disabled-state.md` describes N8.

## 1.4 Currency

`## Interface: 120107`. The newest Retail build on wago.tools is still **12.1.7.71586**, the one every id was read
at on 2026-12-30, and no id was added since. Current.

## 1.5 Secret values and combat

Unchanged. Neither mode can show a restricted pull; the secret paths are covered by the headless cases and the
COMBAT smoke rows.

## 1.7 The baseline

`ka0s-bounded luacheck .`: 0 warnings, 0 errors in 212 files. `lua tests/run.lua`, with `--jobs 4` and `--jobs 1`:
2946 passed, 0 failed, 1 skipped. `lua tests/perf.lua` passes. Green.
