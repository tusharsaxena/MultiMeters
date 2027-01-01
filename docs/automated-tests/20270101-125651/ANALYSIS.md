# Analysis — 20270101-125651

- **Addon:** MultiMeters 2.2.0 → 2.3.0 (release run, `release: "2.3.0"`; `addonVersion` reads 2.2.0 because the run comes before the bump)
- **Verdict:** green
- **Commit:** 8b78e60 (feat/2026-12-30-pre-release)
- **Previous run:** 20270101-103345 (the first 2.3.0 release run, amber)

## Headline

**This bundle covers 2.3.0.** All four suites pass and no function is above CCN 15 ([`manifest.json`](manifest.json)). The one check that refused the previous run, `windowsTab_frame2`, now passes because its byte ceiling was raised in `8b78e60`. The addon's own code did not change between the two runs. Nothing here blocks the release.

RELEASE GATE PASSED — 2.3.0

| Gate | Result | Detail |
|---|---|---|
| Lint | PASS | 0 warnings / 0 errors in 212 files |
| Tests | PASS | 0 failed of 2953, 1 skipped |
| Perf | PASS | 20 scenarios, budgets 56/56 |
| Complexity | PASS | ran; lizard 1.24.0 |
| CCN <= 15 | PASS | 0 functions over 15, max CCN 15 |
| Sighted | PASS | blindFiles 0, crashedFiles 0 |

## Suites

| Suite | Status | Result | Artifact | Moved since 20270101-103345 |
|---|---|---|---|---|
| lint | pass | 0 warnings / 0 errors in 212 files | [`lint.txt`](lint.txt) | unchanged |
| tests | pass | 2952 passed, 1 skipped, 0 failed, 2953 total | [`tests.txt`](tests.txt) · [`test-cases.md`](test-cases.md) | unchanged |
| perf | pass | 20 scenarios, budgets 56/56 | [`perf.txt`](perf.txt) · [`perf.json`](perf.json) | 55/56 → 56/56, by a raised ceiling |
| complexity | pass | see below | [`complexity.txt`](complexity.txt) | unchanged |

This run used the Retail kit profile only. The roster lists MultiMeters as Retail, so no Forever pass is owed (clients-§6).

| Metric | Value |
|---|---|
| Total NLOC | 64675 |
| Functions | 7071 |
| Avg NLOC / function | 8.3 |
| Avg CCN | 2.5 |
| Max CCN | 15 |
| Avg tokens / function | 70.0 |
| Warnings (CCN > 15) | 0 |
| Warning rate (`Fun Rt` / `nloc Rt`) | 0.00 / 0.00 |
| Files in the 1000–1500 band | 31 |
| Files over the 1500 cap | 0 |
| Blind files (parity mismatch) | 0 |
| Crashed files (lizard raised) | 0 |

Every value above comes from `suites.complexity` in [`manifest.json`](manifest.json). The run is sighted: `blindFiles` and `crashedFiles` are both 0.

**tests, 1 skip.** The kit's `diagnostics contract` opt-out case, as in the previous run. It is counted as neither passed nor failed.

## What moved

- **lint**: nothing, 212 files at 0/0.
- **tests**: nothing. The list of cases is identical to the previous run's.
- **perf**: `windowsTab_frame2` still allocates 254307 bytes, the same figure as before. Its ceiling went from 254200 to 259400, so the pass comes from the ceiling and not from less work. Every other check reads the same bytes, calls, frames and widgets against the same ceilings. In the scenario table `api/iter` and `bytes/iter` are identical in all twenty rows; `ms/iter` moved both ways, which is host load. The closest check to its time budget is `insightsRebuild` at 9.105 of 32 ms, and the largest first open is `meterWindowFirstBuild` at 21.256 of 100 ms ([`perf.txt`](perf.txt)). The headless mocks understate what a frame costs in the client, so the counts are what these checks protect.
- **complexity**: nothing, every figure is the same.

The growth since the 2.2.0 release run is written up in the [previous run's analysis](../20270101-103345/ANALYSIS.md) and still holds.

## Complexity watch list

**Functions `lizard` warned on:**

| Function | CCN | Location | Disposition |
|---|---|---|---|

None.

**Files by `layout-§1` band:** nothing newly crossed. The 31 files and their dispositions are carried forward in [`../RESULTS.md`](../RESULTS.md). These five owe a peel or sit closest to the cap:

| Band | File | LOC | Disposition |
|---|---|---|---|
| 1000–1500 (on notice) | `settings/Schema_Compose.lua` | 1488 | 12 lines under the cap. Peel owed before it takes another line |
| 1000–1500 (on notice) | `tests/test_window_header.lua` | 1487 | 13 lines under the cap. Peel the fold and marker cases before anything else lands |
| 1000–1500 (on notice) | `tests/test_schema.lua` | 1484 | 16 lines under the cap. Peel owed before another case lands |
| 1000–1500 (on notice) | `modules/Window_Header.lua` | 1461 | 39 lines under the cap. The column-header seam is owed |
| 1000–1500 (on notice) | `locales/enUS.lua` | 1399 | Past its 1300 re-check. Split owed |

No entry carries an **Accepted** disposition, so none has reached three consecutive release runs.

## Preview and simulation data

- **Answer:** Current
- **Asked:** 2027-01-01, by `/dev-copilot:wow-pre-release`. The bundle is `docs/test-sim/2027-01-01/`, made for this release by an earlier pass of the chain today; it still holds on this tree.
- **Files reviewed:** the newest inventory and the earlier ones it cites.
  - Test-mode data: `modules/Aggregator_Preview.lua`, `core/SkinSetup.lua`, `modules/Provider.lua`, `core/LifecycleSetup.lua`, `modules/WindowManager.lua`, `modules/Insights_View.lua`, `modules/Export.lua`
  - Simulator: `core/SimSetup.lua`, `modules/Sim.lua`, `modules/SimDrivers.lua`, `modules/SimScenario.lua`, `modules/SimWorld.lua`, `core/Diagnostics_Runtime.lua`
  - Suites: `tests/sim_support.lua`, `tests/test_aggregator_preview.lua`, `tests/test_sample_names.lua`, `tests/test_sim_checkbox.lua`, `tests/test_sim_drivers.lua`, `tests/test_sim_e2e.lua`, `tests/test_sim_sample_you.lua`, `tests/test_sim_seam.lua`, `tests/test_sim_session.lua`, `tests/test_sim_start_panel.lua`, `tests/test_sim_world.lua`, `tests/test_window_simstrip.lua`, `tests/test_disabled.lua`, `tests/test_window_titles.lua`, `tests/test_insights.lua`
- **Commits since `2.2.0-release` touching them:** 16
- **Note:** the newest look found no data or scenario to change; its one fix, TS-37, corrected the smoke row INSIGHTS-11. Earlier looks for this release did change scenarios: `66aad73` added the delve and raid night (TS-32, TS-33) and `580cd3a` gave the raid night fifteen deaths (TS-35). TS-36, the one P1, was closed by `a68ca82` (MM-A-53). TS-18, the restricted mid-pull view, stays declined from 2026-12-09.

## Actions

1. The five files in the watch list above still owe the peels their dispositions name. Carried from the 2.2.0 run; it does not block the release.
