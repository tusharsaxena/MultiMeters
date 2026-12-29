# Summary: LibKa0s v1.145.0 -> v1.148.0

- **Base:** v1.145.0, from the provenance line. Per-file minors are in `01_DELTA.md`. Test kit 82 -> 83.
- **For free:** composed rows say their default at the hover.
- **Blockers:** none.
- **Declarations:** icons and forever lines kept. No TOC line and no README credit changed.
- **Adopted:** Tool window scale (`general.toolScale`), in the re-vendor's own commit.
- **Later item:** MM-171 (export marker). Nothing declined, so no issue was filed.
- **Owed in game:** PANEL-69 and PANEL-70, not run yet.
- **Gate:** `lua tests/run.lua` 2851 passed, 0 failed, 1 skipped on Retail, its one client; the same with `--jobs`. `luacheck`
  0/0. Complexity: none over CCN 15.
- **Offline perf:** `generalTab4` re-pinned for the new row. `insightsFirstSections`, `insightsRebuild`, `insightsPick` and
  `insightsReopen` are over their API or byte ceilings with the same figures on `master`, so this item leaves them.
