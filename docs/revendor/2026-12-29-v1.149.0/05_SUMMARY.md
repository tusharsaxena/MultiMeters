# Summary: LibKa0s v1.148.0 -> v1.149.0

- **Base:** v1.148.0, from the provenance line. Per-file minors are in `01_DELTA.md`. Test kit 83, unchanged.
- **For free:** nothing the player sees.
- **Blockers:** none.
- **Declarations:** icons and forever lines kept; the prune left no file more or fewer than before.
- **Adopted:** the scale tooltip names six windows and Master scale (LibKa0s#179).
- **Declined:** nothing.
- **Owed in game:** PANEL-71, not run yet.
- **Gate:** `lua tests/run.lua --jobs 3` 2857 passed, 0 failed, 1 skipped on Retail, its one client. `luacheck` 0/0.
- **Offline perf:** no figure moved. `insightsFirstSections`, `insightsRebuild`, `insightsPick` and `insightsReopen` are over
  their API or byte ceilings with the same figures at the commit before this one, so this item leaves them.
