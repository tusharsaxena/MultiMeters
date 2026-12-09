# Analysis — 20261209-220754

- **Addon:** MultiMeters 1.2.0
- **Verdict:** green
- **Commit:** 80a1623 (feat/2026-12-09-addon-polish)
- **Previous run:** 20261209-190445

## Headline

All four suites pass on a clean tree at `80a1623` ([`manifest.json`](manifest.json)), and `lizard` now warns on **0 functions** (max CCN 15, down from 18). This is the release-gate re-run after the RG peel (80a1623) of the three functions `20261209-190445` flagged (MM-AT-1). By the release gate's own terms (automated-tests-§3: all four suites `pass`, `suites.complexity.warnings == 0`, `blindFiles` and `crashedFiles` 0) nothing in this bundle would refuse the next tag. It is labeled `release gate` and is **not** a `--release` record (`release: null`): no version was bumped, so `/dev-copilot:bump-version` still produces the stamped release run before any tag.

## Suites

| Suite | Status | Result | Artifact | Moved since 20261209-190445 |
|---|---|---|---|---|
| lint | pass | 0 warnings / 0 errors in 202 files | [`lint.txt`](lint.txt) | unchanged |
| tests | pass | 2746 passed, 1 skipped, 0 failed, 2747 total | [`tests.txt`](tests.txt) · [`test-cases.md`](test-cases.md) | unchanged |
| perf | pass | 18 scenarios | [`perf.txt`](perf.txt) · [`perf.json`](perf.json) | same 18 scenarios; `api/iter` and `bytes/iter` identical in all 18 |
| complexity | pass | see below | [`complexity.txt`](complexity.txt) | warnings 3 → 0, max CCN 18 → 15 |

This run used the Retail kit profile only. The roster lists MultiMeters as `retail` (`roster_clients.py`), so no Forever pass is owed (clients-§6).

| Metric | Value |
|---|---|
| Total NLOC | 58904 |
| Functions | 6405 |
| Avg NLOC / function | 8.4 |
| Avg CCN | 2.5 |
| Max CCN | 15 |
| Avg tokens / function | 69.8 |
| Warnings (CCN > 15) | 0 |
| Warning rate (`Fun Rt` / `nloc Rt`) | 0.00 / 0.00 |
| Files in the 1000–1500 band | 28 |
| Files over the 1500 cap | 0 |
| Blind files (parity mismatch) | 0 |
| Crashed files (lizard raised) | 0 |

Every value above comes from `suites.complexity` in [`manifest.json`](manifest.json). `blindFiles` and `crashedFiles` are both 0, so the run is sighted and measured every function. NLOC 58893 → 58904 and functions 6401 → 6405: the four new functions are the hoisted helpers (`inTestMode`, `printTestMode`, `memberDetail`, `checkFightPacing`). Avg CCN stayed 2.5 and avg tokens went 69.9 → 69.8.

**tests, 1 skip.** The skipped case is the kit's `diagnostics contract` opt-out case ([`tests.txt`](tests.txt), line 2699), skipped in every recent run: MultiMeters does not opt out of `Kit.diagnostics.enablesLogging`, so the case has nothing to test here. It is counted as neither passed nor failed, and at the release gate it is NOT EVALUATED, which is not a pass.

## What moved

- **lint**: unchanged, 0/0 over 202 files; `.luacheckrc` excludes the same paths (see the *Lint* section of `RESULTS.md`).
- **tests**: unchanged at 2747 cases, 1 skip. The peel added no case: the behavior it moved is already pinned by `tests/test_export.lua` (the `[test]` lines), `tests/test_sim_world.lua` and `tests/test_targets.lua` (source and enemy breakdowns) and `tests/test_sim_e2e.lua` itself (the pacing asserts, now in `checkFightPacing`).
- **perf**: the same 18 scenarios. `api/iter` and `bytes/iter` are identical to the previous bundle in all 18 ([`perf.json`](perf.json)). `ms/iter` fell in most scenarios (`refresh20x7` 1.19987 → 1.08768, `throttleBurst` 23.341 → 17.670); none of the peeled code is on a perf path, so this is host load, not a code change.
- **complexity**: warnings 3 → 0, max CCN 18 → 15 ([`complexity.txt`](complexity.txt)). `Export.Send` 18 → 14, `World.SourceDetail` 17 → 5 (with `memberDetail` at 13), and the R4-MM1 test body 16 → 11 (with `checkFightPacing` at 6). Band files unchanged at 28; `modules/Export.lua` 1010 → 1020 from the two helpers' doc comments, still in the 1000–1500 band. No file over the cap.

## Complexity watch list

**Functions `lizard` warned on:**

None.

**Files by `layout-§1` band.** No file entered or left the band. Their dispositions are in [`../RESULTS.md`](../RESULTS.md); two were corrected this run:

| Band | File | LOC | Disposition |
|---|---|---|---|
| 1000–1500 (on notice) | `modules/Export.lua` | 1020 | On notice, crossed by growth (993 → 1010, MM-1 and TS-1; 1010 → 1020 with the RG peel's two helpers). The send queue is the next seam. Re-check at 1300. |
| 1000–1500 (on notice) | `tests/test_headercontrols.lua` | 1324 | On notice, never peeled. The module it mirrors, `modules/HeaderControls.lua`, is now 1007 (the carried disposition said 756; action 3 of `20261209-190445`). Re-check at 1400. |

## Actions

1. Preview and simulation data. This is not a `--release` run (`release: null` in [`manifest.json`](manifest.json)), so this file has no `## Preview and simulation data` section. The preview-mode re-look (*Kept current at every release*) is owed at the next `/dev-copilot:bump-version`. 28 commits since `1.2.0-release` touch the files it reviews (`modules/Aggregator_Preview.lua`, `modules/Sim.lua`, `modules/SimWorld.lua`, `modules/SimDrivers.lua`, `modules/SimScenario.lua`, `core/SimSetup.lua`), one more than at `20261209-190445` (the RG peel of `World.SourceDetail`), so expect **Refreshed**. Carried from the previous run.
