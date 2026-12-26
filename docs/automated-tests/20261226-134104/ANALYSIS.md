# Analysis — 20261226-134104

- **Addon:** MultiMeters 2.1.1 → 2.2.0 (release run, `release: "2.2.0"`; `addonVersion` reads 2.1.1 because the run gates the tree before the re-version is written)
- **Verdict:** green
- **Commit:** 6bdc384 (master)
- **Previous run:** 20261226-111525 (the 2.1.1 release run, earlier today)

## Headline

The 2.2.0 release run passes all four suites on a clean tree at `6bdc384` ([`manifest.json`](manifest.json)): lint 0/0, 2847 tests passed with 0 failed, 20 perf scenarios with 56 of 56 frame-budget checks within, and `lizard` warns on 0 functions (max CCN 15) with `blindFiles` 0 and `crashedFiles` 0. All six release-gate conditions hold (automated-tests-§3). The owner ruled on 2026-12-26 that every addon ships as 2.2.0, a minor increase over 2.1.0, so the 2.1.1 released this morning (never tagged) is re-versioned to 2.2.0 on this bundle. No addon code changed since the 2.1.1 run: the three commits between them are the 2.1.1 bump itself and two pre-release record commits.

## Suites

| Suite | Status | Result | Artifact | Moved since 20261226-111525 |
|---|---|---|---|---|
| lint | pass | 0 warnings / 0 errors in 210 files | [`lint.txt`](lint.txt) | unchanged, 210 files, 0/0 |
| tests | pass | 2847 passed, 1 skipped, 0 failed, 2848 total | [`tests.txt`](tests.txt) · [`test-cases.md`](test-cases.md) | unchanged, 2848 cases |
| perf | pass | 20 scenarios, budgets 56/56 | [`perf.txt`](perf.txt) · [`perf.json`](perf.json) | same 20 scenarios, same 56 checks, 0 over |
| complexity | pass | see below | [`complexity.txt`](complexity.txt) | identical figures |

This run used the Retail kit profile only. The roster lists MultiMeters as Retail, so no Forever pass is owed (clients-§6).

| Metric | Value |
|---|---|
| Total NLOC | 62631 |
| Functions | 6844 |
| Avg NLOC / function | 8.3 |
| Avg CCN | 2.5 |
| Max CCN | 15 |
| Avg tokens / function | 69.9 |
| Warnings (CCN > 15) | 0 |
| Warning rate (`Fun Rt` / `nloc Rt`) | 0.00 / 0.00 |
| Files in the 1000–1500 band | 30 |
| Files over the 1500 cap | 0 |
| Blind files (parity mismatch) | 0 |
| Crashed files (lizard raised) | 0 |

Every value above comes from `suites.complexity` in [`manifest.json`](manifest.json). `blindFiles` and `crashedFiles` are both 0, so the run is sighted and measured every function.

**tests, 1 skip.** The skipped case is the kit's `diagnostics contract` opt-out case, skipped in every recent run: MultiMeters keeps `Kit.diagnostics.enablesLogging`, so the case has nothing to test here. It is counted as neither passed nor failed.

## What moved

- **lint**: nothing; 210 files, 0/0.
- **tests**: nothing; 2848 cases, 2847 passed, the one skip unchanged.
- **perf**: the same 20 scenarios. `api/iter` and `bytes/iter` are identical in all twenty. `ms/iter` moved both ways against a run queued differently (for example `refresh20x7` 0.89045 → 1.25155, `drillOpenClose` 0.05215 → 0.04737); host load, not a code change, since no code changed. Frame budgets 56/56 within; `meterWindowFirstBuild` 38.235 → 28.618 of 100 ms with frames 127/130 and api 3373/3428 held, `insightsRefresh` 0.034 → 0.028 ms with api 3/4 held.
- **complexity**: identical to the 2.1.1 run (62631 NLOC, 6844 functions, max CCN 15, 0 warnings, 30 band files). Nothing newly crossed.

## Complexity watch list

**Functions `lizard` warned on:**

| Function | CCN | Location | Disposition |
|---|---|---|---|

None.

**Files by `layout-§1` band.** Nothing newly crossed and no new blank disposition; the 30 entries and their dispositions are carried in [`../RESULTS.md`](../RESULTS.md). The ones closest to the cap are unchanged: `tests/test_window_header.lua` 1487, `tests/test_schema.lua` 1472, `modules/Window_Header.lua` 1461 and `settings/Schema_Compose.lua` 1407, each with a peel already owed in its disposition.

| Band | File | LOC | Disposition |
|---|---|---|---|

None newly crossed.

No watch-list entry carries an **Accepted** disposition, so none has reached three consecutive release runs.

## Preview and simulation data

- **Answer:** Refreshed (carried from the 2.1.1 run; no file reviewed has changed since)
- **Asked:** 2026-12-26, by `/dev-copilot:bump-version` for 2.1.1 (the owner delegated the answer to the lead); carried to this 2.2.0 re-version run the same day
- **Files reviewed:**
  - Test-mode data: `modules/Aggregator_Preview.lua`, `core/SkinSetup.lua`, `modules/Provider.lua`, `modules/SimWorld.lua`, `tests/test_aggregator_preview.lua`, `tests/test_sample_names.lua`, `tests/test_sim_sample_you.lua`
  - Simulator: `core/SimSetup.lua`, `modules/Sim.lua`, `modules/SimDrivers.lua`, `modules/SimScenario.lua`, `modules/SimWorld.lua`, `core/Diagnostics_Runtime.lua`, `modules/Aggregator_Preview.lua`
  - Suites: `tests/sim_support.lua`, `tests/test_aggregator_preview.lua`, `tests/test_sim_checkbox.lua`, `tests/test_sim_drivers.lua`, `tests/test_sim_e2e.lua`, `tests/test_sim_sample_you.lua`, `tests/test_sim_seam.lua`, `tests/test_sim_session.lua`, `tests/test_sim_start_panel.lua`, `tests/test_sim_world.lua`, `tests/test_window_simstrip.lua`
- **Commits since `2.1.0-release` touching them:** 1 (unchanged; none since the 2.1.1 run)
- **Note:** refreshed by the 2026-12-26 re-look (`docs/test-sim/2026-12-26/`): df8202d (TS3-31, the Insights model cache pinned across test mode, a session and live, in `tests/test_insights.lua`). TS-30, the export window's test/sim marker, is deferred to LibKa0s#171.

## Showcase

Showcase: captured at cebff71 (2026-12-13), 42 UI commits since

Re-run /dev-copilot:wow-screenshot-showcase to refresh the screenshots.

## Actions

1. The showcase predates 42 UI commits, among them the library export window and the Columns editor's divider line. Re-run `/dev-copilot:wow-screenshot-showcase`. Carried from the 2.1.1 run.
2. `tests/test_window_header.lua` (1487), `tests/test_schema.lua` (1472), `locales/enUS.lua` and `settings/Schema_Compose.lua` still owe the peels their dispositions name. Carried from the 2.1.1 run.
