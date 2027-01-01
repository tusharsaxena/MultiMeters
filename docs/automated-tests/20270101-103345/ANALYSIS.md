# Analysis — 20270101-103345

- **Addon:** MultiMeters 2.2.0 → 2.3.0 (release run, `release: "2.3.0"`; `addonVersion` reads 2.2.0 because the run comes before the bump)
- **Verdict:** amber
- **Commit:** 24ffbaf (feat/2026-12-30-pre-release)
- **Previous run:** 20261226-134104 (the 2.2.0 release run)

## Headline

**This bundle does not cover a release.** Lint, tests and complexity pass, but perf fails one of its 56 frame-budget checks ([`manifest.json`](manifest.json)): `windowsTab_frame2` allocated 254307 bytes against a ceiling of 254200, 107 over ([`perf.txt`](perf.txt)). It is a byte ceiling and not a time budget, and it repeats, so the run was not made again. The ceiling needs the owner's answer, asked as `PERF:ceiling:windowsTab_frame2` in `docs/pre-release-checklist/attempt.json`.

RELEASE GATE FAILED — 2.3.0 is not covered

| Gate | Result | Detail |
|---|---|---|
| Lint | PASS | 0 warnings / 0 errors in 212 files |
| Tests | PASS | 0 failed of 2953, 1 skipped |
| Perf | **FAIL** | 20 scenarios, budgets 55/56: `windowsTab_frame2` bytes 254307/254200 |
| Complexity | PASS | ran; lizard 1.24.0 |
| CCN <= 15 | PASS | 0 functions over 15, max CCN 15 |
| Sighted | PASS | blindFiles 0, crashedFiles 0 |

## Suites

| Suite | Status | Result | Artifact | Moved since 20261226-134104 |
|---|---|---|---|---|
| lint | pass | 0 warnings / 0 errors in 212 files | [`lint.txt`](lint.txt) | 210 → 212 files |
| tests | pass | 2952 passed, 1 skipped, 0 failed, 2953 total | [`tests.txt`](tests.txt) · [`test-cases.md`](test-cases.md) | 2848 → 2953 cases |
| perf | **fail** | 20 scenarios, budgets 55/56 | [`perf.txt`](perf.txt) · [`perf.json`](perf.json) | 56/56 → 55/56 |
| complexity | pass | see below | [`complexity.txt`](complexity.txt) | grew with the addon; averages steady |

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

**perf, 1 check over.** `windowsTab_frame2` is the click on the second tab of Windows > Frame. Only its bytes are over; its time (1.067 of 32 ms), API calls (63/65), frames (1/2) and widgets (15/16) are inside. The trial made on the same commit just before this run passed 56 of 56. The difference is how the check is started. Outside this bundle, `tests/perf.lua` was run ten more times on this tree: 249219 bytes in all four runs with no arguments, and 254307 in all five with `--out` and the one with `--label`. The runner passes `--out` only when it records. So a trial passes this check and a recorded run fails it, every time, until the ceiling or the check changes.

This also explains the same question on 2026-12-31. It was closed at `9c57773` without raising the ceiling, because the check then read 249219. That commit credited the removal of the Window name save box; the runs above show the same two figures on one tree, so the way the check was started is the likelier cause. The note beside the ceiling in `tests/perf_budgets.lua` records an earlier jump of this same check as one table growing inside it. Which table grows here was not traced.

**tests, 1 skip.** The kit's `diagnostics contract` opt-out case, skipped in every recent run. It is counted as neither passed nor failed.

## What moved

- **lint**: 210 → 212 files, still 0/0.
- **tests**: 105 more cases, 2848 → 2953. None failed; the one skip is unchanged.
- **perf**: the same 20 scenarios and 56 checks, one now over. In the scenario table `api/iter` and `bytes/iter` are identical to the previous run in all twenty; `ms/iter` is lower in all twenty, which is host load and not a measured gain. In the budget table several settings pages and the Insights checks cost more bytes or calls, inside ceilings re-pinned since 2.2.0. The largest first open is `meterWindowFirstBuild` at 14.824 of 100 ms.
- **complexity**: 62631 → 64675 NLOC and 6844 → 7071 functions. Average CCN stays 2.5 and average NLOC 8.3, so the addon grew without getting denser. Average tokens moved 69.9 → 70.0. No function is above 15.

## Complexity watch list

**Functions `lizard` warned on:**

| Function | CCN | Location | Disposition |
|---|---|---|---|

None.

**Files by `layout-§1` band**, the one new entry and the four whose disposition changed. All 31 are in [`../RESULTS.md`](../RESULTS.md).

| Band | File | LOC | Disposition |
|---|---|---|---|
| 1000–1500 (on notice) | `tests/test_export_modal.lua` | 1028 | **Newly crossed.** 945 → 1028 with MM-171's sample-export mark. Case count, not tangle. Re-check at 1300 |
| 1000–1500 (on notice) | `settings/Schema_Compose.lua` | 1488 | 12 lines under the cap. Peel still owed, before it takes another line |
| 1000–1500 (on notice) | `tests/test_schema.lua` | 1484 | 16 lines under the cap. Peel still owed, before another case lands |
| 1000–1500 (on notice) | `locales/enUS.lua` | 1399 | Past its 1300 re-check. Split still owed |
| 1000–1500 (on notice) | `tests/test_disabled.lua` | 1387 | Newly past its 1300 re-check. Case count on one subject. Re-check at 1450 |

No entry carries an **Accepted** disposition, so none has reached three consecutive release runs.

## Preview and simulation data

- **Answer:** Current
- **Asked:** 2027-01-01, by `/dev-copilot:wow-pre-release`. The bundle is `docs/test-sim/2027-01-01/`, made for this release by the chain's sim step.
- **Files reviewed:** the newest inventory and the earlier ones it cites.
  - Test-mode data: `modules/Aggregator_Preview.lua`, `core/SkinSetup.lua`, `modules/Provider.lua`, `core/LifecycleSetup.lua`, `modules/WindowManager.lua`, `modules/Insights_View.lua`, `modules/Export.lua`
  - Simulator: `core/SimSetup.lua`, `modules/Sim.lua`, `modules/SimDrivers.lua`, `modules/SimScenario.lua`, `modules/SimWorld.lua`, `core/Diagnostics_Runtime.lua`
  - Suites: `tests/sim_support.lua`, `tests/test_aggregator_preview.lua`, `tests/test_sample_names.lua`, `tests/test_sim_checkbox.lua`, `tests/test_sim_drivers.lua`, `tests/test_sim_e2e.lua`, `tests/test_sim_sample_you.lua`, `tests/test_sim_seam.lua`, `tests/test_sim_session.lua`, `tests/test_sim_start_panel.lua`, `tests/test_sim_world.lua`, `tests/test_window_simstrip.lua`, `tests/test_disabled.lua`, `tests/test_window_titles.lua`, `tests/test_insights.lua`
- **Commits since `2.2.0-release` touching them:** 16
- **Note:** the newest look found no data or scenario to change; its one fix, TS-37, corrected the smoke row INSIGHTS-11. Earlier looks for this release did change scenarios: `66aad73` added the delve and raid night (TS-32, TS-33) and `580cd3a` gave the raid night fifteen deaths (TS-35). TS-36, the one P1, was closed by `a68ca82` (MM-A-53). No P1 or P2 row is open.

## Actions

1. `tests/perf_budgets.lua:87`: raise the `windowsTab_frame2` byte ceiling from 254200 to 259400, and note beside it that the figure is measured with `--out`, as the runner does. Waiting on the owner as `PERF:ceiling:windowsTab_frame2`. Then run the release battery again. This blocks 2.3.0.
2. `settings/Schema_Compose.lua` (1488), `tests/test_window_header.lua` (1487), `tests/test_schema.lua` (1484), `modules/Window_Header.lua` (1461) and `locales/enUS.lua` (1399) still owe the peels their dispositions name. Carried from the 2.2.0 run; it does not block the release.
