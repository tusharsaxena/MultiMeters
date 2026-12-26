# Analysis — 20261226-111525

- **Addon:** MultiMeters 2.1.0 → 2.1.1 (release run, `release: "2.1.1"`)
- **Verdict:** green
- **Commit:** e2f4027 (master)
- **Previous run:** 20261217-222709

## Headline

The 2.1.1 release run passes all four suites on a clean tree at `e2f4027` ([`manifest.json`](manifest.json)): lint 0/0, 2847 tests passed with 0 failed, 20 perf scenarios with 56 of 56 frame-budget checks within, and `lizard` warns on 0 functions (max CCN 15) with `blindFiles` 0 and `crashedFiles` 0. All six release-gate conditions hold (automated-tests-§3), so `/dev-copilot:bump-version` bumped 2.1.0 → 2.1.1 on this bundle. The first gate run, at 6182e7a, was refused on one function above CCN 15; REL e2f4027 cleared it. Nothing newly crossed the 1000–1500 band.

## Suites

| Suite | Status | Result | Artifact | Moved since 20261217-222709 |
|---|---|---|---|---|
| lint | pass | 0 warnings / 0 errors in 210 files | [`lint.txt`](lint.txt) | 209 → 210 files, still 0/0 |
| tests | pass | 2847 passed, 1 skipped, 0 failed, 2848 total | [`tests.txt`](tests.txt) · [`test-cases.md`](test-cases.md) | 2835 → 2848 cases |
| perf | pass | 20 scenarios, budgets 56/56 | [`perf.txt`](perf.txt) · [`perf.json`](perf.json) | 20 → 20 scenarios; frame budgets new since the previous run (0 → 56 checks, 0 over) |
| complexity | pass | see below | [`complexity.txt`](complexity.txt) | warnings 0 → 0, max CCN 15 → 15 |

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

Every value above comes from `suites.complexity` in [`manifest.json`](manifest.json). `blindFiles` and `crashedFiles` are both 0, so the run is sighted and measured every function. NLOC 62177 → 62631 and functions 6749 → 6844; avg NLOC 8.4 → 8.3, avg CCN 2.5 unchanged, avg tokens 70.4 → 69.9.

**tests, 1 skip.** The skipped case is the kit's `diagnostics contract` opt-out case ([`tests.txt`](tests.txt), line 2797), skipped in every recent run: MultiMeters keeps `Kit.diagnostics.enablesLogging`, so the case has nothing to test here. It is counted as neither passed nor failed.

### The refused first run

The first `--release 2.1.1` run on 2026-12-26 measured 6182e7a. Lint, tests and perf passed there, but complexity listed one function above CCN 15 (max CCN 19, 1 warning over 6842 functions):

- `bindRow` in `settings/ColumnBlocks.lua`, CCN 19 (grown by IR-R-MultiMeters #161, the Columns block editor on the pooled reorder list)

The commit that cleared the gate:

- e2f4027 REL: complexity: split bindRow (CCN 19) for the 2.1.1 gate (the label paint and the rule moved into `paintLabel` and `paintRule`)

That run's bundle was not kept in this repo, as at 2.1.0; this paragraph is its record.

## What moved

- **lint**: 209 → 210 files, still 0/0.
- **tests**: 2835 → 2848 cases ([`test-cases.md`](test-cases.md)), 2834 → 2847 passed: the PL-R perf-and-loads cases (stepped login windows, Insights caches and paging), IR-R's pooled reorder list and export serializer cases, FU-MM-EXPORT's library export window and TS3-31's Insights cache across the modes. The one skip is unchanged.
- **perf**: the same 20 scenarios. `api/iter` is identical in all twenty; `bytes/iter` moved by about 2 bytes in eleven (for example `refresh20x7` 297224.2 → 297226.3, `rerank20` 304576.1 → 304578.2). The PL-R work added frame budgets (performance-§13): 56 checks, 0 over; the largest ms against its budget is `meterWindowFirstBuild` at 38.235 of 100 ms, holding frames 127/130 and api 3373/3428, and `insightsRefresh` holds api 3/4 at 0.034 ms. Each check also holds a deterministic count (frames, api, columns, recaps), so none passes on ms alone. `ms/iter` rose in most scenarios against a run that was queued differently; host load, not a code change.
- **complexity**: warnings 0 → 0, max CCN 15 → 15. Band files 32 → 30: `modules/Export.lua` and `tests/test_export.lua` left the band with FU-MM-EXPORT (the modal moved onto the library's window). Nothing newly crossed; every carried disposition is in [`../RESULTS.md`](../RESULTS.md).

## Complexity watch list

**Functions `lizard` warned on:**

| Function | CCN | Location | Disposition |
|---|---|---|---|

None.

**Files by `layout-§1` band.** Nothing newly crossed and no new blank disposition; the 30 entries and their dispositions are carried in [`../RESULTS.md`](../RESULTS.md). The ones closest to the cap: `tests/test_window_header.lua` 1487, `tests/test_schema.lua` 1472, `modules/Window_Header.lua` 1461 and `settings/Schema_Compose.lua` 1407, each with a peel already owed in its disposition.

| Band | File | LOC | Disposition |
|---|---|---|---|

None newly crossed.

No watch-list entry carries an **Accepted** disposition, so none has reached three consecutive release runs.

## Preview and simulation data

- **Answer:** Refreshed
- **Asked:** 2026-12-26, by `/dev-copilot:bump-version` (the owner delegated the answer to the lead; recorded from the release table)
- **Files reviewed:**
  - Test-mode data: `modules/Aggregator_Preview.lua`, `core/SkinSetup.lua`, `modules/Provider.lua`, `modules/SimWorld.lua`, `tests/test_aggregator_preview.lua`, `tests/test_sample_names.lua`, `tests/test_sim_sample_you.lua` (`media/screenshots/showcase/social-preview.png` dropped, a name match)
  - Simulator: `core/SimSetup.lua`, `modules/Sim.lua`, `modules/SimDrivers.lua`, `modules/SimScenario.lua`, `modules/SimWorld.lua`, `core/Diagnostics_Runtime.lua`, `modules/Aggregator_Preview.lua`
  - Suites: `tests/sim_support.lua`, `tests/test_aggregator_preview.lua`, `tests/test_sim_checkbox.lua`, `tests/test_sim_drivers.lua`, `tests/test_sim_e2e.lua`, `tests/test_sim_sample_you.lua`, `tests/test_sim_seam.lua`, `tests/test_sim_session.lua`, `tests/test_sim_start_panel.lua`, `tests/test_sim_world.lua`, `tests/test_window_simstrip.lua`
- **Commits since `2.1.0-release` touching them:** 1, against 18 that touched `core/`, `modules/` or `settings/`
- **Note:** refreshed by the 2026-12-26 re-look (`docs/test-sim/2026-12-26/`): df8202d (TS3-31, the Insights model cache pinned across test mode, a session and live, in `tests/test_insights.lua`). TS-30, the export window's test/sim marker, is deferred to LibKa0s#171.

## Showcase

Showcase: captured at cebff71 (2026-12-13), 42 UI commits since

Re-run /dev-copilot:wow-screenshot-showcase to refresh the screenshots.

## Actions

1. The showcase predates 42 UI commits, among them the library export window and the Columns editor's divider line. Re-run `/dev-copilot:wow-screenshot-showcase`. Carried from the 2.1.0 run.
2. `tests/test_window_header.lua` (1487), `tests/test_schema.lua` (1472), `locales/enUS.lua` and `settings/Schema_Compose.lua` still owe the peels their dispositions name. Carried from the 2.1.0 run.
