# Analysis — 20261210-233553

- **Addon:** MultiMeters 1.2.0 → 2.0.0 (release run, `release: "2.0.0"`)
- **Verdict:** green
- **Commit:** 74ed759 (feat/2026-12-10-release-2.0.0)
- **Previous run:** 20261209-220754

## Headline

The 2.0.0 release run passes all four suites on a clean tree at `74ed759` ([`manifest.json`](manifest.json)): lint 0/0, 2753 tests passed with 0 failed, 18 perf scenarios, and `lizard` warns on 0 functions (max CCN 15) with `blindFiles` 0 and `crashedFiles` 0. All six release-gate conditions hold (automated-tests-§3), so `/dev-copilot:bump-version` bumped 1.2.0 → 2.0.0 on this bundle. One test file, `tests/test_visibility.lua`, newly entered the 1000–1500 band and is ruled below.

## Suites

| Suite | Status | Result | Artifact | Moved since 20261209-220754 |
|---|---|---|---|---|
| lint | pass | 0 warnings / 0 errors in 202 files | [`lint.txt`](lint.txt) | unchanged |
| tests | pass | 2753 passed, 1 skipped, 0 failed, 2754 total | [`tests.txt`](tests.txt) · [`test-cases.md`](test-cases.md) | 2747 → 2754 cases |
| perf | pass | 18 scenarios | [`perf.txt`](perf.txt) · [`perf.json`](perf.json) | same 18 scenarios; `api/iter` and `bytes/iter` identical in all 18 |
| complexity | pass | see below | [`complexity.txt`](complexity.txt) | warnings 0 → 0, max CCN 15 → 15 |

This run used the Retail kit profile only. The roster lists MultiMeters as `retail` (`roster_clients.py`), so no Forever pass is owed (clients-§6). The TOC reads `## Interface: 120107`, the current Retail Live value.

| Metric | Value |
|---|---|
| Total NLOC | 59049 |
| Functions | 6420 |
| Avg NLOC / function | 8.4 |
| Avg CCN | 2.5 |
| Max CCN | 15 |
| Avg tokens / function | 69.9 |
| Warnings (CCN > 15) | 0 |
| Warning rate (`Fun Rt` / `nloc Rt`) | 0.00 / 0.00 |
| Files in the 1000–1500 band | 29 |
| Files over the 1500 cap | 0 |
| Blind files (parity mismatch) | 0 |
| Crashed files (lizard raised) | 0 |

Every value above comes from `suites.complexity` in [`manifest.json`](manifest.json). `blindFiles` and `crashedFiles` are both 0, so the run is sighted and measured every function. NLOC 58904 → 59049 and functions 6405 → 6420 come mostly from the PF-MM-01 commits (forced-show reporting in the visibility debug line and the diagnostics report); avg CCN stayed 2.5 and avg tokens went 69.8 → 69.9.

**tests, 1 skip.** The skipped case is the kit's `diagnostics contract` opt-out case ([`tests.txt`](tests.txt), line 2706), skipped in every recent run: MultiMeters does not opt out of `Kit.diagnostics.enablesLogging`, so the case has nothing to test here. It is counted as neither passed nor failed. The release gate reads `suites.tests.status == "pass"` and `failed == 0`, both true.

## What moved

- **lint**: unchanged, 0/0 over 202 files; `.luacheckrc` excludes the same paths (see the *Lint* section of `RESULTS.md`).
- **tests**: 2747 → 2754 cases ([`test-cases.md`](test-cases.md)). Six came with PF-MM-01: three in `tests/test_visibility.lua` (the forced-show override suffix on `Evaluate`'s line), two in `tests/test_diagnostics.lua` and one in `tests/test_diagnostics_runtime.lua`. One came with the LibKa0s v1.131.0 re-vendor (61ae476) in `tests/test_skin_picker.lua`. The one skip is unchanged.
- **perf**: the same 18 scenarios. `api/iter` and `bytes/iter` are identical to the previous bundle in all 18 ([`perf.json`](perf.json)). `ms/iter` rose in most scenarios (`refresh20x7` 1.08768 → 1.34866, `feignTraceAbsent` 0.18915 → 0.29324, `throttleBurst` 17.670 → 18.805), including scenarios no commit since `80a1623` touched. The run queued for a bounded slot behind eight other runs, so the machine was loaded; with allocation and API counts unchanged this reads as host load, not a code change.
- **complexity**: warnings 0 → 0, max CCN 15 → 15 ([`complexity.txt`](complexity.txt)). Band files 28 → 29: `tests/test_visibility.lua` crossed (986 → 1054). `core/Diagnostics.lua` grew 1033 → 1048 inside the band, under its re-check line of 1300. No file over the cap.

## Complexity watch list

**Functions `lizard` warned on:**

| Function | CCN | Location | Disposition |
|---|---|---|---|

None.

**Files by `layout-§1` band.** One file newly crossed; every other disposition is carried in [`../RESULTS.md`](../RESULTS.md).

| Band | File | LOC | Disposition |
|---|---|---|---|
| 1000–1500 (on notice) | `tests/test_visibility.lua` | 1054 | **Newly crossed.** On notice, crossed by growth: 986 → 1054 with PF-MM-01 (8fb7196, c6d11e9), three cases pinning the forced-show override suffix on `Evaluate`'s debug line. The forced-show cases are the seam for a sibling file if it grows again. Re-check at 1300. |

No watch-list entry has carried an **Accepted** disposition across three consecutive release runs.

## Preview and simulation data

- **Answer:** Refreshed
- **Asked:** 2026-12-10, by `/dev-copilot:bump-version` (owner answer given in conversation)
- **Files reviewed:**
  - Test-mode data: `modules/Aggregator_Preview.lua`, `core/SkinSetup.lua` (its skin-picker `PREVIEW` table), `modules/Provider.lua` (a heuristic match on `*_SAMPLE_ROWS`), `modules/SimWorld.lua`, `tests/test_aggregator_preview.lua`, `tests/test_sample_names.lua`
  - Simulator: `core/SimSetup.lua`, `modules/Sim.lua`, `modules/SimDrivers.lua`, `modules/SimScenario.lua`, `modules/SimWorld.lua`, plus `core/Diagnostics_Runtime.lua` and `modules/Aggregator_Preview.lua` (both call `LibStub("LibKa0s-Sim-1.0"`)
  - Suites: `tests/sim_support.lua`, `tests/test_aggregator_preview.lua`, `tests/test_sim_checkbox.lua`, `tests/test_sim_drivers.lua`, `tests/test_sim_e2e.lua`, `tests/test_sim_seam.lua`, `tests/test_sim_session.lua`, `tests/test_sim_start_panel.lua`, `tests/test_sim_world.lua`, `tests/test_window_simstrip.lua`
- **Commits since the previous release touching them:** 78 since `1.2.0-release`, against 150 that touched `core/`, `modules/` or `settings/`
- **Note:** refreshed by the 2026-12-09 test and sim re-look (`docs/test-sim/2026-12-09/`). Its fix commits that touched the files above: 17b87c4 (TS-3, the simulator's zones and bosses are the current season's), 759fea9 (TS-4, the test breakdown and recap), 37afd21 (TS-5, Targets in test mode and sim), a7e1e19 (TS-6, deaths read minutes ago), 55a30b9 (TS-7, a contexts scenario walks all seven visibility contexts), 2c793df (TS-8, the local player is the last test row), 40e29e4 (TS-9, the Hunter's pet for Merge pets), 7c55c12 (TS-10, cross-realm test people), 9e06b50 (TS-13, test mode's segment picker), 4ea0d56 (TS-16, a mate leaves mid-scenario). TS-1 (fd9b452) and TS-2 (0afdab5) fixed test-mode behavior in `modules/Export.lua` and `modules/DrillDown.lua`, outside the discovered files.

## Actions

None.
