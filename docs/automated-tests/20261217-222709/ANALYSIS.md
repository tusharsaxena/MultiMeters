# Analysis — 20261217-222709

- **Addon:** MultiMeters 2.0.0 → 2.1.0 (release run, `release: "2.1.0"`)
- **Verdict:** green
- **Commit:** 80ea5ee (feat/2026-12-17-release-2.1.0)
- **Previous run:** 20261210-233553

## Headline

The 2.1.0 release run passes all four suites on a clean tree at `80ea5ee` ([`manifest.json`](manifest.json)): lint 0/0, 2834 tests passed with 0 failed, 20 perf scenarios, and `lizard` warns on 0 functions (max CCN 15) with `blindFiles` 0 and `crashedFiles` 0. All six release-gate conditions hold (automated-tests-§3), so `/dev-copilot:bump-version` bumped 2.0.0 → 2.1.0 on this bundle. The first gate run on 2026-12-17, at 0558612, was refused on two functions above CCN 15. Its record is in Ka0sAddonsCommonTasks `docs/2026-12-17-RELEASE_2_1_0/inputs/gate-run-1-refused/MultiMeters/`, and REL-FIX 80ea5ee cleared it. Three files newly entered the 1000–1500 band and four more are past their re-check line; all are ruled below.

## Suites

| Suite | Status | Result | Artifact | Moved since 20261210-233553 |
|---|---|---|---|---|
| lint | pass | 0 warnings / 0 errors in 209 files | [`lint.txt`](lint.txt) | 202 → 209 files, still 0/0 |
| tests | pass | 2834 passed, 1 skipped, 0 failed, 2835 total | [`tests.txt`](tests.txt) · [`test-cases.md`](test-cases.md) | 2754 → 2835 cases |
| perf | pass | 20 scenarios | [`perf.txt`](perf.txt) · [`perf.json`](perf.json) | 18 → 20 scenarios; `api/iter` identical in the 18 shared ones, `bytes/iter` up in three |
| complexity | pass | see below | [`complexity.txt`](complexity.txt) | warnings 0 → 0, max CCN 15 → 15 |

This run used the Retail kit profile only. The roster lists MultiMeters as Retail, so no Forever pass is owed (clients-§6).

| Metric | Value |
|---|---|
| Total NLOC | 62177 |
| Functions | 6749 |
| Avg NLOC / function | 8.4 |
| Avg CCN | 2.5 |
| Max CCN | 15 |
| Avg tokens / function | 70.4 |
| Warnings (CCN > 15) | 0 |
| Warning rate (`Fun Rt` / `nloc Rt`) | 0.00 / 0.00 |
| Files in the 1000–1500 band | 32 |
| Files over the 1500 cap | 0 |
| Blind files (parity mismatch) | 0 |
| Crashed files (lizard raised) | 0 |

Every value above comes from `suites.complexity` in [`manifest.json`](manifest.json). `blindFiles` and `crashedFiles` are both 0, so the run is sighted and measured every function. NLOC 59049 → 62177 and functions 6420 → 6749 come mostly from Insights (`modules/Insights.lua`, `modules/Insights_View.lua`), the row animations (`modules/Row_Anim.lua`) and their suites. Avg NLOC (8.4) and avg CCN (2.5) did not move; avg tokens went 69.9 → 70.4.

**tests, 1 skip.** The skipped case is the kit's `diagnostics contract` opt-out case ([`tests.txt`](tests.txt), line 2787), skipped in every recent run: MultiMeters does not opt out of `Kit.diagnostics.enablesLogging`, so the case has nothing to test here. It is counted as neither passed nor failed. The release gate reads `suites.tests.status == "pass"` and `failed == 0`, both true.

### The refused first run

The first `--release 2.1.0` run on 2026-12-17 measured 0558612. Lint, tests and perf passed there, but complexity listed two functions above CCN 15 (max CCN 17, 2 warnings over 6746 functions):

- `WindowProto.ApplyTitle` in `modules/Window_Header.lua`, CCN 17
- `WindowProto.AnimateRows` in `modules/Row_Anim.lua`, CCN 16

The commit that cleared the gate:

- 80ea5ee REL-FIX: split CCN>15 functions (ApplyTitle, AnimateRows) for the 2.1.0 gate

That run wrote no bundle in this repo. Its manifest, `lizard` warnings and perf output are kept in Ka0sAddonsCommonTasks `docs/2026-12-17-RELEASE_2_1_0/inputs/gate-run-1-refused/MultiMeters/`.

## What moved

- **lint**: 202 → 209 files, still 0/0. The seven new files are `modules/Insights.lua`, `modules/Insights_View.lua`, `modules/Row_Anim.lua`, `tests/test_fade.lua`, `tests/test_insights.lua`, `tests/test_row_anim.lua` and `tests/test_sim_sample_you.lua`.
- **tests**: 2754 → 2835 cases ([`test-cases.md`](test-cases.md)), 2753 → 2834 passed. The new suites carry most of them: Insights (MM-61), the row animations (MM-62), the fade (FF-2) and the sample "you" in the sim (LibKa0s#138), plus the TS and TS2 cases. The one skip is unchanged.
- **perf**: two new scenarios, `rerank20` and `rerank20NoAnim` (MM-62), both at 8.00 api/iter and 304576.1 bytes/iter, so the animations cost no bytes over the no-animation run. In the 18 shared scenarios `api/iter` is identical. `bytes/iter` rose in three: `applyConfig` 26668.0 → 26804.0 (+136, still under the 27100 ceiling `tests/perf.lua` holds it to), `refresh20x7` 297216.1 → 297224.2 and `feignTraceAbsent` 65344.1 → 65349.9. The other fifteen did not move. `ms/iter` fell in most scenarios (`refresh20x7` 1.34866 → 0.89183, `throttleBurst` 18.805 → 13.862); the previous run was queued behind eight others, so this is host load, not a code change.
- **complexity**: warnings 0 → 0, max CCN 15 → 15 ([`complexity.txt`](complexity.txt)). Band files 29 → 32: `settings/Slash.lua` (987 → 1018), `tests/perf.lua` (942 → 1044) and `tests/test_window_placement.lua` (993 → 1121) crossed. Four files are past their re-check line: `locales/enUS.lua` 1386 (re-check 1300), `settings/Schema_Compose.lua` 1407 (1400), `tests/test_schema.lua` 1472 (1400) and `tests/test_window_header.lua` 1487 (1400, 13 under the cap). No file over the cap.

## Complexity watch list

**Functions `lizard` warned on:**

| Function | CCN | Location | Disposition |
|---|---|---|---|

None.

**Files by `layout-§1` band.** The three newly crossed files and the ones past their re-check are below; every other disposition is carried in [`../RESULTS.md`](../RESULTS.md).

| Band | File | LOC | Disposition |
|---|---|---|---|
| 1000–1500 (on notice) | `settings/Slash.lua` | 1018 | **Newly crossed.** 987 → 1018 with MM-61's `/mm insights` verb. Verb breadth; the seam is a per-family file. Re-check at 1300. |
| 1000–1500 (on notice) | `tests/perf.lua` | 1044 | **Newly crossed.** 942 → 1044 with MM-62's rerank scenarios and MM-137's mark check. The seam is a `tests/perf_*.lua` split by subject. Re-check at 1300. |
| 1000–1500 (on notice) | `tests/test_window_placement.lua` | 1121 | **Newly crossed.** 993 → 1121 with R8B-GRIP's lock-and-grip cases. Case count; the grip and fold cases are the seam. Re-check at 1300. |
| 1000–1500 (on notice) | `locales/enUS.lua` | 1386 | Past its 1300 re-check (1311 → 1386). Flat table; the diagnostics-strings split is owed before the next release. |
| 1000–1500 (on notice) | `settings/Schema_Compose.lua` | 1407 | Past its 1400 re-check (1391 → 1407). A peel is owed before it takes another control kind. |
| 1000–1500 (on notice) | `tests/test_schema.lua` | 1472 | Past its 1400 re-check (1466 → 1472), 28 under the cap. A peel along `settings/Schema.lua`'s page boundary is owed before the next release. |
| 1000–1500 (on notice) | `tests/test_window_header.lua` | 1487 | Past its 1400 re-check (1385 → 1487), 13 under the cap. Peel the fold and marker cases before anything else lands here. |
| 1000–1500 (on notice) | `modules/Window_Header.lua` | 1461 | Past its 1400 re-check since 20261104-042118 (1459 → 1461), 39 under the cap. The column-header seam is still owed. |

No watch-list entry carries an **Accepted** disposition, so none has reached three consecutive release runs.

## Preview and simulation data

- **Answer:** Refreshed
- **Asked:** 2026-12-17, by `/dev-copilot:bump-version` (owner answer given in conversation, for all 21 addons)
- **Files reviewed:**
  - Test-mode data: `modules/Aggregator_Preview.lua`, `core/SkinSetup.lua` (its skin-picker `PREVIEW` table), `modules/Provider.lua` (a heuristic match on `*_SAMPLE_ROWS`), `modules/SimWorld.lua`, `tests/test_aggregator_preview.lua`, `tests/test_sample_names.lua`, `tests/test_sim_sample_you.lua`
  - Simulator: `core/SimSetup.lua`, `modules/Sim.lua`, `modules/SimDrivers.lua`, `modules/SimScenario.lua`, `modules/SimWorld.lua`, plus `core/Diagnostics_Runtime.lua` and `modules/Aggregator_Preview.lua` (both call `LibStub("LibKa0s-Sim-1.0"`)
  - Suites: `tests/sim_support.lua`, `tests/test_aggregator_preview.lua`, `tests/test_sim_checkbox.lua`, `tests/test_sim_drivers.lua`, `tests/test_sim_e2e.lua`, `tests/test_sim_sample_you.lua`, `tests/test_sim_seam.lua`, `tests/test_sim_session.lua`, `tests/test_sim_start_panel.lua`, `tests/test_sim_world.lua`, `tests/test_window_simstrip.lua`
- **Commits since `2.0.0-release` touching them:** 10, against 24 that touched `core/`, `modules/` or `settings/`
- **Note:** refreshed by the 2026-12-16 pre-release TS2 pass (`docs/test-sim/2026-12-16/`): 2308a9a (TS2-0, the re-look), 3427573 (TS2-1, TS-27, a running session pins the sim step panel), 9bb494d (TS2-2, TS-28, test mode's and a simulated zone's edges fade the windows) and 3f2850a (TS2-3, TS-29, the folded mode word's placement pinned by alignment). The 2026-12-14 TS pass (`docs/test-sim/2026-12-14/`, TS-19 to TS-26) brought Insights and the row animations into test mode and the scenarios.

## Showcase

Showcase: captured at cebff71 (2026-12-13), 24 UI commits since

Re-run /dev-copilot:wow-screenshot-showcase to refresh the screenshots.

## Actions

1. `tests/test_window_header.lua` is 13 lines under the 1500 cap. Peel the fold and marker cases before the next change lands in it. New here.
2. `locales/enUS.lua`, `settings/Schema_Compose.lua` and `tests/test_schema.lua` are past their re-check lines; each is owed a peel before the next release. New here.
3. The showcase predates 24 UI commits, among them the Insights window, the row animations and the always-shown title bar. Re-run `/dev-copilot:wow-screenshot-showcase`. New here.
