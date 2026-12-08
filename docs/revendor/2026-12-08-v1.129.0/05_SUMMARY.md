# 05 — Summary: LibKa0s v1.124.1 -> v1.129.0 (MultiMeters)

Item RV-MultiMeters of Ka0sAddonsCommonTasks `docs/2026-12-08-COLLECTION_SWEEP/` (milestone M6).

- **Tag:** v1.124.1 -> v1.129.0, base taken from the provenance line (3a). Kit revision 68 -> 72. 40 files
  moved a minor and 6 are new (Recipes, RecipesForever, GatherNodes, Export, ExportWindow,
  IconBrowserLease); none removed, no skew. Per-file table in `01_DELTA.md` 3c.
- **Span bundle / base correction:** none.
- **Arrived for free (class A):** the LKA-7 receiver renames across fourteen majors (no behavior change);
  LKA-25's three secret-number readers; the Feed and Toast fixes (LKA-22 to LKA-24), the TooltipBlock
  font read (LIB-IS-43) and the ForeverDB combat refusal (LKA-21), none on a MultiMeters path; the
  IconBrowser peel (ISS-LK128), which keeps every member.
- **Blockers (3g), fixed in the re-vendor commit:** three new public members missing from the
  library-absent stubs, caught by the surface-parity suites: `S.Escape` on the degraded Skin facade
  (`core/SkinSetup.lua`), `SkinNoticeArm` on the Options Helpers stub (`settings/OptionsSetup.lua`) and
  `PerfHeldLine` on the Slash stub (`settings/Slash.lua`, with one new `locales/enUS.lua` key).
- **Docs re-pinned:** `CLAUDE.md:62` provenance line and `docs/testing.md:235` kit note, both to v1.129.0.
  No test pins a moved minor or the kit revision; the library file list is derived from `LibKa0s.xml`.
- **Icons:** the `LibKa0s icons:` line is kept unchanged. The prune removed 5816 undeclared icon files and
  362 sound files the copy brought back, and kept the 26 files of the 23 declared names. README credits
  unchanged (the shipped sets did not change).
- **Dead stub mirrors:** none.
- **Candidates and decisions:** `02_CANDIDATES.md`, `03_DECISIONS.md` and `04_EXECUTION_PLAN.md`.
- **Adopted:** `O.SkinNoticeArm` for the skin notice's combat retry (`f11e8f2`, LIB-PCS-25); `TextRow`
  `gapBelow` at the Columns explanatory line, and the host gap above the Statistic colors note dropped
  (`35e4e97`, ISS-LK127, smoke PANEL-61 owed); the Sim panel's `onShown` in place of the ShowPanel wrapper
  and frame hook (`78b038e`, LIB-ABT-13).
- **Declined:** thirteen surfaces (B4 to B14, C1, C2 in `02_CANDIDATES.md`), each a row in the run register
  Ka0sAddonsCommonTasks `docs/2026-12-08-COLLECTION_SWEEP/plan-data/declines/MultiMeters.md` for the
  owner's `DECLINES.md` review; no GitHub issue (owner ruling).
- **Skipped or unreached:** none.
- **Gate at the last adoption:** luacheck 0/0 in 201 files; tests 2718 passed, 0 failed, 1 skipped.
- **Gate at the re-vendor commit:** `ka0s-bounded luacheck .` 0 warnings / 0 errors in 201 files;
  `ka0s-bounded lua tests/run.lua` 2712 passed, 0 failed, 1 skipped (2713 total), the count unchanged, so
  `docs/test-cases.md` and the README badge stay. No addon Lua file over the 1500-line cap (largest
  `modules/Window_Header.lua`, 1459). Retail-only TOC: no second client run.
