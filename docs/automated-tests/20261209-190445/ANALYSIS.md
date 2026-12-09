# Analysis — 20261209-190445

- **Addon:** MultiMeters 1.2.0
- **Verdict:** green
- **Commit:** defc707 (feat/2026-12-09-addon-polish)
- **Previous run:** 20261104-042118

## Headline

All four suites pass on a clean tree at `defc707`, 148 commits after the previous record ([`manifest.json`](manifest.json)). Lint is 0/0 over 202 files. The headless suite passes 2746 of 2747 cases, with 1 skip and none failed. Perf API calls per iteration did not change. One thing needs action before the next tag. `lizard` warns on **3 functions above CCN 15** (max 18), and all three crossed since the previous run. The two from last time (`WindowProto.ApplyMinimized`, `HeaderControls.Apply`) were peeled by MM-3 and are gone. Complexity warnings gate neither this run nor a commit. The tag gate (automated-tests-§3) still refuses a release while any function stays above CCN 15.

## Suites

| Suite | Status | Result | Artifact | Moved since 20261104-042118 |
|---|---|---|---|---|
| lint | pass | 0 warnings / 0 errors in 202 files | [`lint.txt`](lint.txt) | files 190 → 202; still 0/0 |
| tests | pass | 2746 passed, 1 skipped, 0 failed, 2747 total | [`tests.txt`](tests.txt) · [`test-cases.md`](test-cases.md) | total 2580 → 2747 (+167); skips 1 → 1 |
| perf | pass | 18 scenarios | [`perf.txt`](perf.txt) · [`perf.json`](perf.json) | same 18 scenarios; API calls per iteration unchanged in all 18 |
| complexity | pass | see below | [`complexity.txt`](complexity.txt) | warnings 2 → 3, max CCN 16 → 18 |

This run used the Retail kit profile only. The roster lists MultiMeters as `retail` (`roster_clients.py`), so no Forever pass is owed (clients-§6).

| Metric | Value |
|---|---|
| Total NLOC | 58893 |
| Functions | 6401 |
| Avg NLOC / function | 8.4 |
| Avg CCN | 2.5 |
| Max CCN | 18 |
| Avg tokens / function | 69.9 |
| Warnings (CCN > 15) | 3 |
| Warning rate (`Fun Rt` / `nloc Rt`) | 0.00 / 0.00 |
| Files in the 1000–1500 band | 28 |
| Files over the 1500 cap | 0 |
| Blind files (parity mismatch) | 0 |
| Crashed files (lizard raised) | 0 |

Every value above comes from `suites.complexity` in [`manifest.json`](manifest.json). `blindFiles` and `crashedFiles` are both 0, so the run is sighted and measured every function. NLOC grew 55482 → 58893 and functions 6039 → 6401. The averages barely moved: avg CCN stayed at 2.5, avg NLOC went 8.3 → 8.4 and avg tokens 69.0 → 69.9. So the addon grew without getting denser. Each of the three warnings comes from one branch added to one function since the previous run (see the watch list).

**tests, 1 skip.** The skipped case is the kit's `diagnostics contract` opt-out case ([`tests.txt`](tests.txt), line 2699): `SKIP diagnostics contract: an addon that opts out lands the report and leaves logging off — this addon keeps the default ...`. It was skipped in the previous run too. MultiMeters does not opt out of `Kit.diagnostics.enablesLogging`, so the case has nothing to test here. It is counted as neither passed nor failed. At the release gate it is NOT EVALUATED, which is not a pass.

**complexity, 3 warnings.** All three are new since the previous run, and each was caused by one added branch. They do not fail the run (performance-§10), but they block the next tag (automated-tests-§3).

## What moved

- **lint**: still 0/0. Files in scope went 190 → 202, from new modules and suites in the TS-* simulator work and the MM-* fixes. `.luacheckrc` excludes the same five paths as before (`libs/`, `tests/_kit/`, `docs/audits/`, `docs/reviews/`, `_dev/`); see the *Lint* section of `RESULTS.md`.
- **tests**: 2580 → 2747 cases (+167), still with one skip. The new cases come from the 148 commits since `8f63e8a`: mostly the TS-1 to TS-16 test-mode and simulator work, the MM-1/MM-2 stand-down cases and the LibKa0s v1.130.0 re-vendor ([`test-cases.md`](test-cases.md)).
- **perf**: the same 18 scenarios. `api/iter` is identical in all 18. `bytes/iter` is flat except for two drops, both read from [`perf.json`](perf.json) against the previous bundle's: `refresh20x7Restricted` 406173.3 → 360212.1 and `throttleBurst` 317269.0 → 316764.0. `ms/iter` rose in nearly every scenario, by about 10–40%. The rise includes code that did not change (`rosterCached` 0.78 → 0.99, `suspended` 0.0001 → 0.0002). A rise that even across the board most likely reflects host load: several repos were running in the shared bounded pool. The figures that do not depend on timing (API calls and allocation) show no regression.
- **complexity**: warnings 2 → 3, max CCN 16 → 18. MM-3 (309f900) peeled the previous two. Three new functions crossed: `Export.Send` 12 → 18, `World.SourceDetail` 13 → 17, and an anonymous R4-MM1 case in `tests/test_sim_e2e.lua` 15 → 16 ([`complexity.txt`](complexity.txt)). Band files went 24 → 28. All four new ones crossed by growth: `core/Diagnostics.lua` 1033, `modules/Export.lua` 1010, `modules/HeaderControls.lua` 1007, `tests/test_disabled.lua` 1125. No file is over the cap. `modules/Window_Header.lua` shrank 1476 → 1459.

## Complexity watch list

**Functions `lizard` warned on:**

| Function | CCN | Location | Disposition |
|---|---|---|---|
| `Export.Send` | 18 | `modules/Export.lua` | **Peel next, newly crossed** (12 at `20261104-042118`). TS-1 (fd9b452) added the test-mode `[test]` print branch. The function is guarding, not tangled: a ladder of early returns plus `and`/`or` defaulting. Seam: hoist the test-mode early return into a local function. |
| `World.SourceDetail` | 17 | `modules/SimWorld.lua` | **Peel next, newly crossed** (13). TS-5 (37afd21) added the `EnemyDamageTaken` branch. The body is a chain of `and` guards that return nil. Seam: move the spell-split loop into a local function, or dispatch the enemy branch before the guard. |
| `(anonymous)` | 16 | `tests/test_sim_e2e.lua` | **Peel next, newly crossed** (15). TS-7 (55a30b9) added `or name == "contexts"` to the R4-MM1 timing case (lines 623–676). Seam: hoist the per-scenario body into a named local function. |

**Files by `layout-§1` band.** Only the new entries are listed here. The other 24 keep their existing dispositions in [`../RESULTS.md`](../RESULTS.md).

| Band | File | LOC | Disposition |
|---|---|---|---|
| 1000–1500 (on notice) | `core/Diagnostics.lua` | 1033 | On notice, newly crossed by growth (998 → 1033, AD-79-MM). Re-check at 1300. |
| 1000–1500 (on notice) | `modules/Export.lua` | 1010 | On notice, newly crossed by growth (993 → 1010, MM-1 and TS-1). The send queue is the next seam. Re-check at 1300. |
| 1000–1500 (on notice) | `modules/HeaderControls.lua` | 1007 | On notice, newly crossed by growth (804 → 1007, AD-86-MM and SR-MM). Re-check at 1300. |
| 1000–1500 (on notice) | `tests/test_disabled.lua` | 1125 | On notice, newly crossed by growth (940 → 1125). The size is case count, not tangle. Re-check at 1300. |

## Actions

1. Peel the three functions above CCN 15 in `modules/Export.lua`, `modules/SimWorld.lua` and `tests/test_sim_e2e.lua` before the next tag. The release gate (automated-tests-§3) refuses a tag while any function is warned. Each needs only one hoist (performance-§11). This action is new here and is filed as side-finding MM-AT-1.
2. Update `## Complexity register` in `docs/ARCHITECTURE.md` (around line 509). It still says the suite reads "0 warnings, max CCN 15" after MM-3, but this run measured 3 warnings and max CCN 18. Fix it now or when the peels land. New here, filed with MM-AT-1.
3. In `docs/automated-tests/RESULTS.md`, the carried disposition for `tests/test_headercontrols.lua` gives `modules/HeaderControls.lua` as 756 lines; the module is now 1007. The disposition still holds; only that line count is stale. Correct it at the next disposition pass. New here.
4. Preview and simulation data. This is not a release run (`release: null` in [`manifest.json`](manifest.json)), so this file has no `## Preview and simulation data` section; automated-tests-§5 says "a non-release run omits it". The preview-mode re-look (*Kept current at every release*) is owed at the next `/dev-copilot:bump-version`. Since `1.2.0-release`, 27 commits have touched the files it reviews (`modules/Aggregator_Preview.lua`, `modules/Sim.lua`, `modules/SimWorld.lua`, `modules/SimDrivers.lua`, `modules/SimScenario.lua`, `core/SimSetup.lua`). The TS-1 to TS-16 work on this branch is most of that material, so the next re-look should expect **Refreshed** rather than **Current**.
