# Execution plan — Ka0s Multi Meters review of 2026-12-08

The plan covers six findings (F-001 to F-006) and six changes (C-01 to C-06). There is no upstream milestone, because nothing lands in `libs/` or `tests/_kit/`. Work goes on the current branch `feat/2026-12-08-collection-sweep` unless the owner directs otherwise (versioning-git). Never auto-commit: each commit below waits for the owner's go-ahead.

## Milestones

### M1 — Evidence that can go red (F-001, F-003)

- **Done when:** `Disabled 6` asserts per-event reach and goes red under a planted survivor in scratch. `RESTRICTED_BYTES_CEILING` is within 3.5% of a three-run measurement. `docs/performance.md`'s two figures match. `lua tests/run.lua` and `tests/perf.lua` are green.

| Task | Role | Implements | Files |
|---|---|---|---|
| T1 | test-author | C-01 / F-001 | `tests/test_disabled.lua` |
| T2 | test-author | C-03 / F-003 | `tests/perf.lua`, `docs/performance.md` |

### M2 — Release gate clear (F-002)

- **Done when:** the sighted complexity run reports `0 warnings`. `refresh20x7` bytes/iter is not above 297216.1. The suite is green, and any new characterization case is reflected in `docs/test-cases.md` and the README badge in the same commit.

| Task | Role | Implements | Files |
|---|---|---|---|
| T3 | lua-refactorer | C-02: `besideBlind` | `modules/Tooltip.lua` (+ `tests/test_tooltip_place.lua` if a characterization case is added) |
| T4 | lua-refactorer | C-02: `lineStyle` | `modules/Tooltip_Lines.lua` |
| T5 | lua-refactorer | C-02: `barColor` | `modules/Row.lua` |
| T6 | lua-refactorer | C-02: `loadInstance` | `tests/run.lua` |
| T7 | lua-refactorer | C-02: `ApplyMinimized` | `modules/Window_Header.lua` |
| T8 | lua-refactorer | C-02: `HeaderControls.Apply` | `modules/HeaderControls.lua` |

### M3 — One name per fact (F-004, F-005, F-006)

- **Done when:** one `NS.Constants.BRAND` is read by all eight brand sites, and the binding test compares against the launcher label. All 22 verb descriptions are routed, and no dead `L[...]` keys remain. The three `modules/Row.lua` comments match the code. Lint and the suite are green.

| Task | Role | Implements | Files |
|---|---|---|---|
| T9 | ux-cleanup | C-04 / F-004 | `core/Constants.lua`, `core/LauncherSetup.lua`, `core/DebugLogSetup.lua`, `core/SkinSetup.lua`, `core/PerfSetup.lua`, `settings/OptionsSetup.lua`, `settings/Slash.lua`, `locales/enUS.lua`, `tests/test_launchersetup.lua` |
| T10 | ux-cleanup | C-05 / F-005 | `settings/Slash.lua`, `locales/enUS.lua` |
| T11 | ux-cleanup | C-06 / F-006 | `modules/Row.lua` |

## Critical path and concurrency map

- **T5 and T11** both touch `modules/Row.lua`, so they **must serialize**. Run T5 first, because T11's line numbers move after the peel.
- **T9 and T10** both touch `settings/Slash.lua` and `locales/enUS.lua`, so they **must serialize** (T9 first).
- **T1 and T2** have disjoint files and are **parallelizable**.
- **T3, T4, T6, T7 and T8** have disjoint files and are **parallelizable** with each other. T3 and T4 are both tooltip modules but different files. Each must re-run `tests/perf.lua` before its commit.
- **T6** (`tests/run.lua`) changes the runner every suite uses. Land it alone and run the full suite after it before any parallel branch rebases onto it.
- Any task that adds a case moves `docs/test-cases.md` and the README badge. Only one task at a time may regenerate them (`lua tests/run.lua --list > docs/test-cases.md`), so a counting task serializes against any other counting task at commit time.

## Checkpoints

1. **After M1.** The owner reviews that `Disabled 6`'s new assertion is red under a planted survivor (03, C-01 step 2) before anything else relies on it.
2. **After M2, before M3.** Re-run the four headless suites. Confirm `0 warnings` and no rise in `refresh20x7` bytes/iter. Do in-client smoke C-02.
3. **After M3.** Do in-client smoke C-04 and C-05, then the regression suite and the sign-off table.

## Incremental commit strategy

One commit per task, the project's `<ID>: <summary>` shape:

- `RV1208-01: Disabled 6 asserts each fire reached a handler (F-001)`
- `RV1208-02: Re-derive the restricted-pass byte ceiling at +3.5% (F-003)`
- `RV1208-03: Peel besideBlind's screen read and side choice (F-002)`
- `RV1208-04: Peel lineStyle's border and color resolution (F-002)`
- `RV1208-05: barColor dispatches on a load-time mode table (F-002)`
- `RV1208-06: Lift loadInstance's option defaulting (F-002)`
- `RV1208-07: Peel collapsedHeight out of ApplyMinimized (F-002)`
- `RV1208-08: Peel stripAnchor out of HeaderControls.Apply (F-002)`
- `RV1208-09: One brand constant for every surface and the binding header (F-004)`
- `RV1208-10: Route the slash verb descriptions through NS.L (F-005)`
- `RV1208-11: Correct three stale comments in Row.lua (F-006)`

Each commit message ends with the session's attribution lines.
